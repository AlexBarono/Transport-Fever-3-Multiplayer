--- Lookups in the running game: existing nodes, edges and constructions by position.
-- Entity ids differ between two games, so a line names existing things by where they are; these
-- functions turn such a position back into this game's entity. Every engine call is guarded,
-- because the TF3 API is only partly known (see docs/tf2mp-reference.md and docs/phase1-bridge.md).
-- @module mp_probe.world
local build = require("/mp_probe/build.lua")

local world = {}

--- Horizontal search radius for an existing node (TF2 multiplayer mod: 1.5 m).
world.NODE_RADIUS = 1.5
--- Search radius for a construction of the same file (TF2 multiplayer mod: 2 m).
world.CONSTRUCTION_RADIUS = 2

local function component(env, id, name)
	local ok, value = pcall(function()
		return env.api.engine.getComponent(id, env.api.type.ComponentType[name])
	end)
	if ok then return value end
	return nil
end

--- Calls fn(id) for every entity with the component `name`. TF3 refuses some component types in
-- forEachEntityWithComponent ("Cannot loop over this component type", run 13: BASE_NODE), so the
-- list function is tried next.
local function each_with(env, name, fn)
	local engine = env.api.engine
	local ct = env.api.type.ComponentType[name]
	local errors = {}
	if engine.forEachEntityWithComponent then
		local list = {}
		local ok, err = pcall(engine.forEachEntityWithComponent, function(id) list[#list + 1] = id end, ct)
		if ok then
			for i = 1, #list do fn(list[i]) end
			return
		end
		errors[#errors + 1] = tostring(err)
	end
	local ok, ids = pcall(engine.getEntitiesWithComponent, ct)
	if ok and type(ids) == "table" then
		for i = 1, #ids do fn(ids[i]) end
		return
	end
	errors[#errors + 1] = tostring(ids)
	error("cannot list " .. name .. ": " .. table.concat(errors, " / "), 0)
end

--- Node ids from the street system's node-to-segment map (BASE_NODE cannot be looped over).
local function each_node(env, fn)
	local ok, map = pcall(function() return env.api.engine.system.streetSystem.getNode2SegmentMap() end)
	if ok and map ~= nil then
		local found = 0
		local ok_pairs = pcall(function()
			for id in pairs(map) do
				found = found + 1
				fn(id)
			end
		end)
		if ok_pairs and found > 0 then return end
	end
	each_with(env, "BASE_NODE", fn)
end

--- Edge ids from the street system's node-to-segment map (BASE_EDGE cannot be looped over).
local function each_edge(env, fn)
	local seen = {}
	local ok, map = pcall(function() return env.api.engine.system.streetSystem.getNode2SegmentMap() end)
	if ok and map ~= nil then
		local ok_pairs = pcall(function()
			for _, edges in pairs(map) do
				for i = 1, #edges do
					local id = edges[i]
					if not seen[id] then
						seen[id] = true
						fn(id)
					end
				end
			end
		end)
		if ok_pairs and next(seen) then return end
	end
	each_with(env, "BASE_EDGE", function(id)
		if not seen[id] then fn(id) end
	end)
end

world.each_with = each_with
world.each_node = each_node
world.each_edge = each_edge

--- Position of a node entity as a plain table, or nil.
function world.node_position(env, id)
	local node = component(env, id, "BASE_NODE")
	if not node then return nil end
	local ok, p = pcall(function()
		local v = node.position
		return { x = v.x, y = v.y, z = v.z }
	end)
	if not ok then return nil end
	for _, key in ipairs({ "x", "y", "z" }) do
		local value = p[key]
		if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return nil end
	end
	return p
end

--- See build.read_transf.
world.read_transf = build.read_transf

--- Index of all nodes for repeated searches within one replay. Built on first use.
local function index_node(env, index, id)
	if index.ids[id] then return false end
	local p = world.node_position(env, id)
	if p then
		local key = math.floor(p.x / index.size) .. ":" .. math.floor(p.y / index.size)
		local cell = index.cells[key]
		if not cell then cell = {}; index.cells[key] = cell end
		cell[#cell + 1] = { id = id, p = p }
		index.ids[id] = true
		return true
	end
	return false
end

function world.node_index(env)
	local index = { cells = {}, ids = {}, size = 16 }
	each_node(env, function(id) index_node(env, index, id) end)
	return index
end

-- The street incidence map may lag a completed native command. Only on a
-- miss, supplement it once with directly readable BASE_NODE entities. Keep
-- the exact same spatial radius; never create or guess a missing junction.
function world.complete_node_index(env, index)
	if index.completed then return 0 end
	index.completed = true
	local added = 0
	pcall(function()
		local ids = build.list_items(env.api.engine.getEntitiesWithComponent(env.api.type.ComponentType.BASE_NODE))
		if #ids > 500000 then return end
		for _, id in ipairs(ids) do
			if type(id) == "number" and id >= 0 and id % 1 == 0 and index_node(env, index, id) then added = added + 1 end
		end
	end)
	return added
end

--- The node closest to `pos` within `radius` metres (horizontally), or nil. With several close
-- candidates the one nearest in height wins as tie breaker (bridges over roads).
function world.find_node(index, pos, radius)
	radius = radius or world.NODE_RADIUS
	local best, best_d = nil, nil
	local cx, cy = math.floor(pos.x / index.size), math.floor(pos.y / index.size)
	for x = cx - 1, cx + 1 do
		for y = cy - 1, cy + 1 do
			for _, n in ipairs(index.cells[x .. ":" .. y] or {}) do
				local dx, dy = n.p.x - pos.x, n.p.y - pos.y
				local d2 = dx * dx + dy * dy
				if d2 <= radius * radius then
					local d = d2 + (n.p.z - pos.z) * (n.p.z - pos.z) * 0.01
					if not best_d or d < best_d then best, best_d = n.id, d end
				end
			end
		end
	end
	return best
end

--- All nodes of a world.node_index within `radius` metres (horizontally) of pos, nearest first.
function world.nodes_near(index, pos, radius)
	local out = {}
	local cx, cy = math.floor(pos.x / index.size), math.floor(pos.y / index.size)
	local span = math.max(1, math.ceil(radius / index.size))
	for x = cx - span, cx + span do
		for y = cy - span, cy + span do
			for _, n in ipairs(index.cells[x .. ":" .. y] or {}) do
				local dx, dy = n.p.x - pos.x, n.p.y - pos.y
				local d2 = dx * dx + dy * dy
				if d2 <= radius * radius then out[#out + 1] = { id = n.id, p = n.p, d2 = d2 } end
			end
		end
	end
	table.sort(out, function(a, b)
		if a.d2 ~= b.d2 then return a.d2 < b.d2 end
		return a.id < b.id
	end)
	return out
end

--- Segment ids at a node (empty if unreadable).
function world.node_segments(env, node)
	local ok, list = pcall(function() return env.api.engine.system.streetSystem.getNodeSegments(node) end)
	if ok and list ~= nil then return build.list_items(list) end
	return {}
end

--- The two end nodes of an edge entity, or nil.
function world.edge_nodes(env, id)
	local edge = component(env, id, "BASE_EDGE")
	if not edge then return nil end
	local ok, a, b = pcall(function() return edge.node0, edge.node1 end)
	if ok and a ~= nil and b ~= nil then return a, b end
	return nil
end

--- Segments connecting the nodes at two positions (same height), for build.check_segments.
function world.count_segments(env, index, p0, p1)
	local function near(p)
		local out = {}
		for _, n in ipairs(world.nodes_near(index, p, 0.5)) do
			if math.abs((n.p.z or p.z) - p.z) <= 2 then out[n.id] = true end
		end
		return out
	end
	local from, to, seen, ids = near(p0), near(p1), {}, {}
	for node in pairs(from) do
		for _, edge in ipairs(world.node_segments(env, node)) do
			local a, b = world.edge_nodes(env, edge)
			if not seen[edge] and a and ((from[a] and to[b]) or (from[b] and to[a])) then
				seen[edge], ids[#ids + 1] = true, edge
			end
		end
	end
	table.sort(ids)
	return #ids, ids
end

--- Positions of the two end nodes of an edge entity, or nil.
function world.edge_ends(env, id)
	local a, b = world.edge_nodes(env, id)
	if not a then return nil end
	local p0, p1 = world.node_position(env, a), world.node_position(env, b)
	if p0 and p1 then return p0, p1 end
	return nil
end

--- Whether a node has a BaseNodeConfig (lane connections, run 20b).
function world.has_node_config(env, node)
	return component(env, node, "BASE_NODE_CONFIG") ~= nil
end

--- Edge entity joining nodes a and b (either direction), or nil.
function world.find_edge(env, a, b)
	local found = nil
	local ok_sys, list = pcall(function() return env.api.engine.system.streetSystem.getNodeSegments(a) end)
	if ok_sys and list ~= nil then
		local ok_n, n = pcall(function() return #list end)
		for i = 1, (ok_n and n or 0) do
			local edge = component(env, list[i], "BASE_EDGE")
			if edge and ((edge.node0 == a and edge.node1 == b) or (edge.node0 == b and edge.node1 == a)) then
				return list[i]
			end
		end
	end
	-- Fallback: look at every edge once.
	pcall(each_edge, env, function(id)
		if found then return end
		local edge = component(env, id, "BASE_EDGE")
		if edge and ((edge.node0 == a and edge.node1 == b) or (edge.node0 == b and edge.node1 == a)) then
			found = id
		end
	end)
	return found
end

--- Find a unique real edge when coincident gate/junction nodes defeat independent nearest-node
-- lookups. This is a fallback for removals, never a reason to invent a missing connection.
-- Both endpoint heights are bounded so a road below a bridge cannot replace its missing track.
-- @return edge entity, node at p0, node at p1, nil; or nil, nil, nil, diagnostic
world.EDGE_CANDIDATE_LIMIT = 64
function world.find_edge_at(env, index, p0, p1, segment_type)
	local radius, limit = world.NODE_RADIUS, world.EDGE_CANDIDATE_LIMIT
	local left, right = world.nodes_near(index, p0, radius), world.nodes_near(index, p1, radius)
	if #left > limit or #right > limit then return nil, nil, nil, "too many nearby edge endpoints" end
	local targets = {}
	for _, node in ipairs(right) do
		if math.abs(node.p.z - p1.z) <= radius then targets[node.id] = true end
	end
	local found, first, second, seen = nil, nil, nil, {}
	local expected = segment_type == 0 and 1 or segment_type == 1 and 0 or nil
	for _, node in ipairs(left) do
		if math.abs(node.p.z - p0.z) <= radius then
			local edges = world.node_segments(env, node.id)
			if #edges > limit then return nil, nil, nil, "too many segments at an edge endpoint" end
			for _, id in ipairs(edges) do
				if not seen[id] then
					local edge = component(env, id, "BASE_EDGE")
					local ok, a, b, road = pcall(function() return edge.node0, edge.node1, edge.roadType end)
					local other = ok and (a == node.id and b or b == node.id and a) or nil
					if other and other ~= node.id and targets[other] and (expected == nil or road == expected) then
						seen[id] = true
						if found then return nil, nil, nil, "ambiguous nearby road or track" end
						found, first, second = id, node.id, other
					end
				end
			end
		end
	end
	return found, first, second
end

--- File name and position of a construction entity, or nil.
function world.construction_info(env, id)
	local con = component(env, id, "CONSTRUCTION")
	if not con then return nil end
	local ok, file = pcall(function() return con.fileName end)
	local m = nil
	pcall(function() m = world.read_transf(con.transf) end)
	if not ok or type(file) ~= "string" or file == "" or not m then return nil end
	return { file = file, position = { x = m[13], y = m[14], z = m[15] } }
end

--- True if a player (not the game, -1) owns the entity.
function world.is_player_owned(env, id)
	local owner = component(env, id, "PLAYER_OWNED")
	local player = nil
	pcall(function() player = owner.player end)
	return type(player) == "number" and player >= 0
end

--- Constructions owned by a player, as { [id] = { file, position } }. Used once per savegame;
-- afterwards the list is kept up to date from build events. include_industries also remembers
-- the unowned constructions whose field modules a player build can replace automatically.
function world.player_constructions(env, include_industries)
	local list = {}
	each_with(env, "CONSTRUCTION", function(id)
		local info = world.construction_info(env, id)
		if info and (world.is_player_owned(env, id) or (include_industries and info.file:match("^::/industries/"))) then
			list[id] = info
		end
	end)
	return list
end

--- Bridge/tunnel resource names travel instead of per-process repository indexes.
function world.edge_structure(env, comp)
	local kind = comp.type
	local name = build.edge_kind(env.api, kind)
	if kind == nil or name == "NORMAL" then return nil end
	local rep
	if name == "BRIDGE" then rep = env.api.res.bridgeTypeRep
	elseif name == "TUNNEL" then rep = env.api.res.tunnelTypeRep
	else error("unknown bridge/tunnel edge type " .. tostring(kind), 0) end
	local resource = rep.getName(comp.typeIndex)
	assert(type(resource) == "string" and resource ~= "", "bridge/tunnel resource name unavailable")
	return { kind = name, resource = resource }
end

--- The construction of `file` closest to `pos` within `radius` metres, or nil.
function world.find_construction(env, file, pos, radius)
	radius = radius or world.CONSTRUCTION_RADIUS
	local best, best_d = nil, nil
	pcall(each_with, env, "CONSTRUCTION", function(id)
		local info = world.construction_info(env, id)
		if info and info.file == file then
			local dx, dy = info.position.x - pos.x, info.position.y - pos.y
			local d = dx * dx + dy * dy
			if d <= radius * radius and (not best_d or d < best_d) then best, best_d = id, d end
		end
	end)
	return best
end

--- What a stop/signal on an edge needs to travel: param along the edge, position, model
-- resource and name. The model is taken from the EDGE_OBJECT component (edgeObjectConstruction,
-- tealdef) or from the proposal's model instance via modelRep.
-- @param from_proposal table|nil { left, name, category, modelId } from edgeObjectsToAdd
-- @return table { param, position, model, name, left, oneWay, side_left, sources } or { problem }
function world.edge_object_info(env, id, from_proposal)
	local out = { sources = {} }
	local eo = component(env, id, "EDGE_OBJECT")
	if not eo then return { problem = "no EDGE_OBJECT component" } end
	pcall(function() out.param = eo.param end)
	local m = nil
	pcall(function() m = build.read_transf(eo.transf) end)
	if m then out.position = { x = m[13], y = m[14], z = m[15] } end
	pcall(function()
		local res = eo.edgeObjectConstruction
		if type(res) == "string" and res ~= "" then
			out.model = res
			out.sources[#out.sources + 1] = "edgeObjectConstruction"
		end
	end)
	from_proposal = from_proposal or {}
	if not out.model and from_proposal.modelId then
		pcall(function()
			local name = env.api.res.modelRep.getName(from_proposal.modelId)
			if type(name) == "string" and name ~= "" then
				out.model = name
				out.sources[#out.sources + 1] = "modelRep"
			end
		end)
	end
	if from_proposal.left ~= nil then out.left = from_proposal.left and true or false end
	out.name = from_proposal.name
	if not out.name then
		pcall(function() out.name = component(env, id, "NAME").name end)
	end
	if type(out.model) == "string" and out.model:find("one_way", 1, true) then out.oneWay = true end
	if not out.position then out.problem = "no position" elseif not out.model then out.problem = "no model" end
	return out
end

function world.describe_edge_object(o)
	o = o or {}
	local p = o.position
	return string.format("param=%s position=%s model=%s (%s) name=%s left=%s oneWay=%s problem=%s",
		tostring(o.param), p and string.format("%.1f,%.1f,%.1f", p.x, p.y, p.z) or "nil", tostring(o.model),
		table.concat(o.sources or {}, ","), tostring(o.name), tostring(o.left), tostring(o.oneWay), tostring(o.problem))
end

--- The construction an edge belongs to (a depot's or station's own segment), or nil.
function world.edge_construction(env, edge)
	local ok, id = pcall(function()
		return env.api.engine.system.streetConnectorSystem.getConstructionEntityForEdge(edge)
	end)
	if ok and type(id) == "number" and id >= 0 then return id end
	return nil
end

--- The construction a node belongs to (a frozen node) or joins (an end of one of its own
-- segments, like the road node a depot's entrance meets), or nil.
function world.node_construction(env, node)
	local ok, id = pcall(function()
		return env.api.engine.system.streetConnectorSystem.getConstructionEntityForNode(node)
	end)
	if ok and type(id) == "number" and id >= 0 then return id end
	for _, e in ipairs(world.node_segments(env, node)) do
		local c = world.edge_construction(env, e)
		if c then return c end
	end
	return nil
end

--- Stops/signals on an edge of this game: {{id, side, position}}.
function world.edge_objects_of(env, edge)
	local out = {}
	local comp = component(env, edge, "BASE_EDGE")
	if not comp then return out end
	for _, entry in ipairs(build.edge_objects_of(comp)) do
		local o = world.edge_object_info(env, entry[1])
		out[#out + 1] = { id = entry[1], side = entry[2], position = o.position }
	end
	return out
end

return world
