-- The money log: a line per change, loans on loan changes, a breakdown per checkpoint.
package.path = "mods/mp_probe/content/?.lua;" .. package.path
local lines = {}
local modules = {
	["/mp_probe/logger.lua"] = { info = function(text) lines[#lines + 1] = text end },
	["/mp_probe/actions.lua"] = { LOAN_SCRIPT = "loan" },
}
local real_require = require
local function load_module()
	_G.require = function(name) return modules[name] or real_require(name) end
	local m = dofile("mods/mp_probe/content/mp_probe/money_log.lua")
	_G.require = real_require
	return m
end
local money_log = load_module()

local account = { balance = 1000, loan = 0 }
local env = { api = { type = { ComponentType = { ACCOUNT = 1, GAME_SCRIPT = 2 }, JournalEntry = { Maintenance = { VEHICLE = 1 } } },
	engine = {
		getComponent = function(_, ct)
			if ct == 1 then return account end
			return { state = { obtainedLoans = { { id = 1, type = "Small", amount = 500, duration = 12, percentage = 0.1, timesPaid = 2 } } } }
		end,
		system = { gameScriptSystem = { getEntityForGameScript = function() return 9 end } },
		util = { getPlayer = function() return 7 end, finance = {
			calculateEarnings = function() return 40 end,
			calculateBalance = function(_, _, _, upkeep, kind) return kind and -3 or (upkeep and 12 or 20) end,
		} },
	} } }

local passed = 0
local function check(ok, message) assert(ok, message); passed = passed + 1 end
local function count(pattern)
	local n = 0
	for _, line in ipairs(lines) do if line:find(pattern) then n = n + 1 end end
	return n
end

local mem = {}
money_log.tick(env, mem, "host", 200, { seq = 0, busy = false, adj = 0 })
check(count("gt=200 bal=1000 d=start") == 1 and count("loans gt=200 id=1") == 1, "start line")
money_log.tick(env, mem, "host", 400, { seq = 0, busy = false, adj = 0 })
check(#lines == 2, "an unchanged account is not logged")
account.balance = 900
money_log.tick(env, mem, "host", 600, { seq = 3, busy = true, adj = 5 })
check(count("gt=600 bal=900 d=%-100 loan=0 dloan=0 seq=3 busy=1 adj=5") == 1, "change line")
money_log.checkpoint(env, mem, 1, 60000)
money_log.checkpoint(env, mem, 2, 120000)
check(count("ck=2 gt=120000 from=60000 bal=900 loan=0 earnings_year=40 period_all=20 period_upkeep_income=12 maintenance_VEHICLE=%-3") == 1,
	"checkpoint breakdown")

-- Unreadable engine values never stop the simulation script.
money_log.tick({ api = {} }, {}, "host", 1, {})
money_log.checkpoint({ api = {} }, {}, 1, 1)
check(true, "missing API")
print(passed .. " money log checks passed.")
