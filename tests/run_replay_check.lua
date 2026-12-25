-- Post-replay check of road/track builds: a segment left behind or missing is reported.
local real_require, loaded = require, {}
function require(name)
	if name:sub(1, 1) ~= "/" then return real_require(name) end
	if not loaded[name] then loaded[name] = assert(loadfile("mods/mp_probe/content" .. name))() end
	return loaded[name]
end
local build = require("/mp_probe/build.lua")
local world = require("/mp_probe/world.lua")
local passed, failures = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then passed = passed + 1 else failures = failures + 1; print("FAIL " .. name .. ": " .. tostring(err)) end
end
local function p(x, z) return { x = x, y = 0, z = z or 0 } end
-- A stop: the segment between two existing nodes is removed and added again.
local function stop()
	return { nodes = {}, positions_of = { [10] = p(0), [11] = p(90) },
		segments = { { node0 = 10, node1 = 11 } }, removed_segments = { { p0 = p(90), p1 = p(0) } } }
end
local function counts(n) return function() return n, {} end end

test("replaced segment present once", function() assert(build.check_segments(stop(), counts(1))) end)
test("old segment left behind", function()
	local ok, text = build.check_segments(stop(), counts(2))
	assert(not ok and text:find("expected 1, found 2 (replaced)", 1, true), text)
end)
test("new segment missing", function() assert(not build.check_segments(stop(), counts(0))) end)
test("split segment is gone and both halves exist", function()
	local data = { nodes = { { id = -1, position = p(45) } }, positions_of = { [10] = p(0), [11] = p(90) },
		segments = { { node0 = 10, node1 = -1 }, { node0 = -1, node1 = 11 } },
		removed_segments = { { p0 = p(0), p1 = p(90) } } }
	local seen = {}
	local ok, text, checked = build.check_segments(data, function(a, b)
		seen[#seen + 1] = true
		return math.abs(a.x - b.x) == 90 and 0 or 1
	end)
	assert(ok and checked == 3, text)
end)
test("builds with buildings are left alone", function()
	local data = stop(); data.constructions = { {} }
	local ok, _, checked = build.check_segments(data, counts(7))
	assert(ok and checked == 0)
end)
test("counting ignores other heights and counts each segment once", function()
	local nodes = { [10] = p(0), [11] = p(90), [12] = p(0, 8) }
	local edges = { [1] = { 10, 11 }, [2] = { 11, 10 }, [3] = { 12, 11 } }
	local engine = { system = { streetSystem = { getNodeSegments = function(node)
		local out = {}
		for id = 1, 3 do if edges[id][1] == node or edges[id][2] == node then out[#out + 1] = id end end
		return out
	end } } }
	local env = { api = { engine = engine, type = { ComponentType = { BASE_EDGE = "BASE_EDGE" } } } }
	engine.getComponent = function(id) return { node0 = edges[id][1], node1 = edges[id][2] } end
	local index = { cells = {}, ids = {}, size = 16 }
	for id, pos in pairs(nodes) do
		local key = math.floor(pos.x / 16) .. ":0"
		index.cells[key] = index.cells[key] or {}
		table.insert(index.cells[key], { id = id, p = pos })
	end
	local n, ids = world.count_segments(env, index, p(0), p(90))
	assert(n == 2 and ids[1] == 1 and ids[2] == 2, "found " .. n)
end)

print(string.format("replay check: %d passed, %d failed", passed, failures))
assert(failures == 0)
