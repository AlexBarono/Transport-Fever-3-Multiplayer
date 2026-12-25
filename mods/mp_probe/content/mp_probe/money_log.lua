--- Money log (read only), to find out why the two games' money drifts apart. Every line starts with
-- "money:". The game hands out no journal entries, so every change of the account is logged with its
-- game time: both games step through the same game times, so the first line that differs is where
-- the money parted (tools\money-compare.ps1). Each checkpoint adds a breakdown of the last period.
local logger = require("/mp_probe/logger.lua")
local actions = require("/mp_probe/actions.lua")

local money_log = {}

local function number(v)
	return type(v) == "number" and string.format("%.0f", v) or "?"
end

local function read(fn)
	local ok, v = pcall(fn)
	if ok then return v end
end

local function account(env)
	return read(function()
		local a = env.api.engine.getComponent(env.api.engine.util.getPlayer(), env.api.type.ComponentType.ACCOUNT)
		return { balance = a.balance, loan = a.loan }
	end)
end

--- The loans of the game's own loan script: the usual source of a monthly difference.
function money_log.loans(env)
	return read(function()
		local id = env.api.engine.system.gameScriptSystem.getEntityForGameScript(actions.LOAN_SCRIPT)
		local state = env.api.engine.getComponent(id, env.api.type.ComponentType.GAME_SCRIPT).state
		local out = {}
		for _, loan in ipairs(state.obtainedLoans) do
			out[#out + 1] = string.format("id=%s type=%s amount=%s duration=%s percentage=%s paid=%s",
				tostring(loan.id), tostring(loan.type), tostring(loan.amount), tostring(loan.duration),
				tostring(loan.percentage), tostring(loan.timesPaid))
		end
		return #out > 0 and table.concat(out, " | ") or "none"
	end)
end

--- Once per update: logs the account whenever it changed. context: seq (last shared action),
-- busy (an action is under way), adj (money this game booked to follow the host).
function money_log.tick(env, mem, role, gt, context)
	local now = account(env)
	if not now then return end
	local last = mem.money
	mem.money = { balance = now.balance, loan = now.loan }
	if last and last.balance == now.balance and last.loan == now.loan then return end
	logger.info(string.format("money: role=%s gt=%s bal=%s d=%s loan=%s dloan=%s seq=%s busy=%d adj=%s",
		role, number(gt), number(now.balance), last and number(now.balance - last.balance) or "start",
		number(now.loan), last and number(now.loan - last.loan) or "start",
		number(context.seq), context.busy and 1 or 0, number(context.adj)))
	if not last or last.loan ~= now.loan then
		logger.info("money: loans gt=" .. number(gt) .. " " .. tostring(money_log.loans(env) or "unreadable"))
	end
end

--- Once per checkpoint: what the game itself says about the period since the last one.
function money_log.checkpoint(env, mem, k, gt)
	local from = mem.money_gt
	mem.money_gt = gt
	local finance = read(function() return env.api.engine.util.finance end)
	local player = read(function() return env.api.engine.util.getPlayer() end)
	if not finance or not player then return end
	local parts = { "money: ck=" .. number(k), "gt=" .. number(gt), "from=" .. number(from) }
	local now = account(env)
	if now then parts[#parts + 1] = "bal=" .. number(now.balance); parts[#parts + 1] = "loan=" .. number(now.loan) end
	local function add(name, fn)
		local v = read(fn)
		if type(v) == "number" and v ~= 0 then parts[#parts + 1] = name .. "=" .. number(v) end
	end
	add("earnings_year", function() return finance.calculateEarnings(player) end)
	if from then
		add("period_all", function() return finance.calculateBalance({ player }, from, gt, false) end)
		add("period_upkeep_income", function() return finance.calculateBalance({ player }, from, gt, true) end)
		local kinds = read(function() return env.api.type.JournalEntry.Maintenance end)
		local names = {}
		pcall(function() for name in pairs(kinds) do if type(name) == "string" then names[#names + 1] = name end end end)
		table.sort(names)
		for _, name in ipairs(names) do
			add("maintenance_" .. name, function() return finance.calculateBalance({ player }, from, gt, true, kinds[name]) end)
		end
	end
	logger.info(table.concat(parts, " "))
	logger.info("money: loans gt=" .. number(gt) .. " " .. tostring(money_log.loans(env) or "unreadable"))
end

return money_log
