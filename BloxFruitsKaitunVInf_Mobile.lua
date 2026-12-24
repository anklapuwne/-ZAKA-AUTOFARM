--[[
	ULTIMATE BLOX FRUITS KAITUN V∞ — BẢN 1 FILE (MOBILE / EXECUTOR)
	Tất cả module đã được gộp vào 1 file duy nhất, không cần Roblox Studio.

	CÁCH DÙNG TRÊN ĐIỆN THOẠI:
	  - Android: mở game bằng executor (Delta / Fluxus / Codex / Arceus X ...),
	    dán toàn bộ file này vào rồi bấm Execute / Run.
	  - iOS: dùng executor iOS tương ứng, cũng dán cả file và chạy.
	  - Nếu executor có nút "Open file" / "Chọn file": chọn thẳng file
	    BloxFruitsKaitunVInf_Mobile.lua này là chạy.

	ĐIỀU KHIỂN TRÊN ĐIỆN THOẠI (không cần bàn phím):
	  - Thanh nổi "V∞" bên phải màn hình:
	      ☰  ẩn / hiện GUI
	      ⛔  Emergency Stop (dừng khẩn cấp mọi module)
	    Kéo thanh nổi để dời chỗ.
	  - Phím tắt PC vẫn giữ nguyên: RightControl ẩn/hiện, RightShift dừng khẩn cấp.

	GHI CHÚ: code gốc giữ nguyên logic; chỉ thay cơ chế require bằng bộ nạp nội bộ
	để chạy được trong 1 script duy nhất.
]]

local __req
local __mods = {}
local __cache = {}

local function __define(id, fn)
	__mods[id] = fn
end

__req = function(id)
	local cached = __cache[id]
	if cached == true then
		return {}
	end
	if cached ~= nil then
		return cached
	end

	local fn = __mods[id]
	if not fn then
		error("[Kaitun] Thiếu module: " .. tostring(id), 2)
	end

	__cache[id] = true
	local ok, result = pcall(fn)
	if not ok then
		__cache[id] = nil
		error("[Kaitun] Lỗi module (" .. tostring(id) .. "): " .. tostring(result), 2)
	end
	if result == nil then
		-- Main (LocalScript gốc) không cần return gì — coi như đã chạy xong
		result = {}
	end
	__cache[id] = result
	return result
end

-- ============ Core/Config.lua ============
__define("Core.Config", function()
--[[
	Config.lua
	Quản lý cấu hình: giá trị mặc định + gộp + lưu/đọc.
	Bộ lưu trữ hỗ trợ 2 chế độ:
	  1. Có API file (writefile/readfile) => lưu ra BloxFruitsKaitunVInf/config.json
	  2. Không có => chỉ lưu trong bộ nhớ phiên hiện tại (ghi log cảnh báo)
]]

local Util = __req("Core.Util")
local Logger = __req("Core.Logger")

local Config = {}

Config.VERSION = "1.0.0"
Config.FILE_PATH = "BloxFruitsKaitunVInf/config.json"
Config.data = {}
Config.loaded = false
Config.persisted = false

Config.DEFAULTS = {
	version = Config.VERSION,
	general = {
		master = false,
		safeMode = true,
		logLevel = "INFO",
		theme = "crimson",
		notify = true,
		soundNotify = true,
		manualSea = 0,
	},
	kaitun = {
		enabled = true,
		autoLevel = true,
		autoQuest = true,
		autoSea = true,
		levelCap = 2600,
		resumeAfterRespawn = true,
		saveProgress = true,
		questRetry = 3,
		sea2Level = 700,
		sea3Level = 1500,
	},
	farm = {
		radius = 260,
		attackRange = 14,
		chaseRange = 40,
		minLevelGap = 0,
		preferQuestMobs = true,
		walkSpeed = 20,
		tickInterval = 0.25,
	},
	combat = {
		autoCombat = true,
		autoHaki = true,
		autoEquip = true,
		autoSkill = true,
		autoHeal = true,
		healThreshold = 35,
		retreatWhenLow = true,
		dodgeMode = "strafe",
		attackInterval = 0.18,
		skillCooldown = 0.45,
		comboSpeed = 0.25,
		weaponPriority = { "sword", "fruit", "gun", "melee" },
		skillKeys = { "Z", "X", "C", "V" },
		tactics = {
			default = "balanced",
			boss = "burst",
			player = "evasive",
		},
	},
	remote = {
		haki = "Buso",
		ken = "Ken",
		questStart = "StartQuest",
		questCurrent = "GetCurrentQuest",
		questAbandon = "AbandonQuest",
		inventory = "GetInventory",
		stats = "GetStatInfo",
		fragments = "GetFragments",
	},
	boss = {
		enabled = true,
		priorityMissingItems = true,
		retryOnFail = true,
		maxAttempts = 4,
		scanInterval = 2,
		selected = {},
	},
	items = {
		autoCollect = true,
		collectRadius = 140,
		alertFull = true,
		inventoryLimit = 200,
	},
	shop = {
		autoFightingStyle = true,
		autoWeapon = false,
		autoItem = false,
		autoFruit = false,
		confirmBeforeBuy = true,
		reserveBeli = 100000,
		reserveFragments = 0,
		npcNames = {},
	},
	race = {
		track = true,
		autoQuest = false,
	},
	fruit = {
		trackAwakening = true,
		suggest = true,
	},
	mastery = {
		melee = false,
		sword = false,
		gun = false,
		fruit = false,
		lowThreshold = 50,
	},
	movement = {
		walkSpeed = 20,
		stuckTimeout = 2.5,
		maxRetries = 4,
		jumpOnStuck = true,
		waypointRadius = 8,
	},
	pvp = {
		enabled = false,
		practiceMode = true,
		attackPlayers = false,
		keepDistance = 30,
	},
	ai = {
		enabled = true,
		interval = 2.5,
		antiLoopThreshold = 6,
		antiLoopCooldown = 60,
		priorities = {
			{kaitun = 100},
			{boss = 60},
			{shop = 45},
			{collect = 40},
			{mastery = 35},
		},
	},
	gui = {
		scale = 1,
		minimized = false,
		positionX = 40,
		positionY = 60,
		showFps = true,
		showPing = true,
		soundVolume = 0.4,
		soundEnabled = {},
		hotkeys = {
			toggleGui = "RightControl",
			emergencyStop = "RightShift",
		},
	},
	stats = {
		totalBossKills = 0,
		totalItems = 0,
		totalQuests = 0,
		history = {},
	},
}

local function hasFileApi()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function jsonEncode(value)
	local ok, result = pcall(function()
		local httpService = game:GetService("HttpService")
		return httpService:JSONEncode(value)
	end)
	if ok then return result end
	return nil
end

local function jsonDecode(text)
	local ok, result = pcall(function()
		local httpService = game:GetService("HttpService")
		return httpService:JSONDecode(text)
	end)
	if ok then return result end
	return nil
end

function Config.load()
	Config.data = Util.deepCopy(Config.DEFAULTS)

	if hasFileApi() then
		local ok, exists = pcall(isfile, Config.FILE_PATH)
		if ok and exists then
			local readOk, content = pcall(readfile, Config.FILE_PATH)
			if readOk and type(content) == "string" and #content > 0 then
				local decoded = jsonDecode(content)
				if type(decoded) == "table" then
					Config.data = Util.deepMerge(Config.DEFAULTS, decoded)
					Config.persisted = true
					Logger.info("Config", "Đã nạp cấu hình từ file: " .. Config.FILE_PATH)
				else
					Logger.warn("Config", "File cấu hình hỏng, dùng mặc định.")
				end
			end
		end
	else
		Logger.warn("Config", "Môi trường không có API file: cấu hình chỉ lưu trong phiên này.")
	end

	Config.data.version = Config.VERSION
	Config.loaded = true
	return Config.data
end

function Config.save()
	if not Config.loaded then Config.load() end

	if hasFileApi() then
		local encoded = jsonEncode(Config.data)
		if encoded then
			local ok, err = pcall(writefile, Config.FILE_PATH, encoded)
			if ok then
				Config.persisted = true
				return true
			end
			Logger.warn("Config", "Không ghi được file cấu hình: " .. tostring(err))
			return false
		end
	end

	Config.persisted = false
	return false
end

function Config.reset()
	Config.data = Util.deepCopy(Config.DEFAULTS)
	return Config.data
end

function Config.get(path, fallback)
	if not Config.loaded then Config.load() end
	if type(path) ~= "string" then return fallback end

	local node = Config.data
	for piece in string.gmatch(path, "[^%.]+") do
		if type(node) ~= "table" then return fallback end
		node = node[piece]
		if node == nil then return fallback end
	end
	return node
end

function Config.set(path, value)
	if not Config.loaded then Config.load() end
	if type(path) ~= "string" then return false end

	local pieces = {}
	for piece in string.gmatch(path, "[^%.]+") do
		table.insert(pieces, piece)
	end
	if #pieces == 0 then return false end

	local node = Config.data
	for index = 1, #pieces - 1 do
		local key = pieces[index]
		if type(node[key]) ~= "table" then
			node[key] = {}
		end
		node = node[key]
	end
	node[pieces[#pieces]] = value
	return true
end

function Config.toggle(path)
	local current = Config.get(path, false)
	Config.set(path, not current)
	return not current
end

function Config.export()
	return jsonEncode(Config.data)
end

function Config.import(jsonText)
	if type(jsonText) ~= "string" then return false end
	local decoded = jsonDecode(jsonText)
	if type(decoded) ~= "table" then return false end
	Config.data = Util.deepMerge(Config.DEFAULTS, decoded)
	return true
end

return Config

end)

-- ============ Core/Logger.lua ============
__define("Core.Logger", function()
--[[
	Logger.lua
	Bộ ghi log vòng (ring buffer) + kênh phát sự kiện cho tab Console.
	Mọi module đều log qua đây để dễ truy lỗi trong game.
]]

local Logger = {}

Logger.LEVELS = { DEBUG = 1, INFO = 2, SUCCESS = 2, WARN = 3, ERROR = 4 }
Logger.level = Logger.LEVELS.INFO
Logger.maxEntries = 400
Logger.printEnabled = false
Logger.entries = {}
Logger.listeners = {}

local function push(levelName, tag, message)
	local entry = {
		level = levelName,
		tag = tostring(tag or "Zaka"),
		message = tostring(message),
		time = os.clock(),
		stamp = os.date("%H:%M:%S"),
	}
	table.insert(Logger.entries, entry)
	if #Logger.entries > Logger.maxEntries then
		table.remove(Logger.entries, 1)
	end

	for _, listener in ipairs(Logger.listeners) do
		local ok = pcall(listener, entry)
		if not ok then
			-- listener lỗi thì bỏ qua, không được làm sập logger
		end
	end

	if Logger.printEnabled then
		print(string.format("[KAITUN][%s][%s] %s", entry.stamp, entry.level, entry.tag .. ": " .. entry.message))
	end
end

local function shouldLog(levelName)
	local weight = Logger.LEVELS[levelName] or 2
	return weight >= Logger.level
end

function Logger.setLevel(levelName)
	if type(levelName) == "string" and Logger.LEVELS[string.upper(levelName)] then
		Logger.level = Logger.LEVELS[string.upper(levelName)]
		return true
	end
	return false
end

function Logger.debug(tag, message)
	if shouldLog("DEBUG") then push("DEBUG", tag, message) end
end

function Logger.info(tag, message)
	if shouldLog("INFO") then push("INFO", tag, message) end
end

function Logger.success(tag, message)
	if shouldLog("SUCCESS") then push("SUCCESS", tag, message) end
end

function Logger.warn(tag, message)
	if shouldLog("WARN") then push("WARN", tag, message) end
end

function Logger.error(tag, message)
	if shouldLog("ERROR") then push("ERROR", tag, message) end
end

function Logger.onEntry(callback)
	if type(callback) == "function" then
		table.insert(Logger.listeners, callback)
	end
end

function Logger.clear()
	Logger.entries = {}
end

function Logger.export(maxLines)
	local lines = {}
	local startIndex = math.max(1, #Logger.entries - (maxLines or 200) + 1)
	for index = startIndex, #Logger.entries do
		local entry = Logger.entries[index]
		table.insert(lines, string.format("[%s][%s][%s] %s", entry.stamp, entry.level, entry.tag, entry.message))
	end
	return table.concat(lines, "\n")
end

return Logger

end)

-- ============ Core/ModuleManager.lua ============
__define("Core.ModuleManager", function()
--[[
	ModuleManager.lua
	Bộ quản lý module trung tâm:
	  - Đăng ký module (id, nhãn, đường dẫn cấu hình bật/tắt, tick, trạng thái)
	  - Bật/tắt từng module (đồng bộ 2 chiều với Config)
	  - Chạy tick bằng Scheduler, tự chữa lỗi, chống lặp vô hạn
	  - Emergency Stop: dừng TOÀN BỘ, trả lại WalkSpeed, khoá khởi động lại
	  - Safe Mode: chỉ cho chạy các module được đánh dấu an toàn
]]

local Config = __req("Core.Config")
local Logger = __req("Core.Logger")
local Signal = __req("Core.Signal")
local Scheduler = __req("Core.Scheduler")

local ModuleManager = {}

ModuleManager.modules = {}
ModuleManager.order = {}
ModuleManager.scheduler = Scheduler.new("ModuleManager")
ModuleManager.stopped = false
ModuleManager.safeMode = false
ModuleManager.onChanged = Signal.new()
ModuleManager.jobs = {}

-- Đăng ký một module.
-- def = {
--   id, label, configPath (tuỳ chọn), defaultEnabled (bool),
--   interval (giây), tick = function(), status = function() -> string,
--   safe = bool (chạy được trong Safe Mode), priority = number,
-- }
function ModuleManager.register(def)
	if type(def) ~= "table" or type(def.id) ~= "string" then
		Logger.warn("ModuleManager", "Đăng ký module không hợp lệ.")
		return nil
	end
	if ModuleManager.modules[def.id] then
		Logger.warn("ModuleManager", "Module đã tồn tại: " .. def.id)
		return ModuleManager.modules[def.id]
	end

	def.interval = math.max(tonumber(def.interval) or 0.5, 0.05)
	def.enabled = false
	def.lastTick = 0
	def.lastError = nil
	def.errorCount = 0
	def.errorsTotal = 0

	ModuleManager.modules[def.id] = def
	table.insert(ModuleManager.order, def.id)

	local job = ModuleManager.scheduler:createJob("mod:" .. def.id, def.interval, function()
		ModuleManager._tick(def)
	end, { maxErrors = 12 })
	job.idle = true
	ModuleManager.jobs[def.id] = job

	ModuleManager.syncFromConfig(def.id)
	return def
end

function ModuleManager.get(id)
	return ModuleManager.modules[id]
end

function ModuleManager.isEnabled(id)
	local def = ModuleManager.modules[id]
	return def ~= nil and def.enabled == true
end

function ModuleManager.syncFromConfig(id)
	local def = ModuleManager.modules[id]
	if not def or not def.configPath then return end
	local value = Config.get(def.configPath, def.defaultEnabled == true)
	def.enabled = value == true
end

function ModuleManager.syncAll()
	for _, id in ipairs(ModuleManager.order) do
		ModuleManager.syncFromConfig(id)
	end
end

function ModuleManager.setEnabled(id, value, silent)
	local def = ModuleManager.modules[id]
	if not def then return false end
	if ModuleManager.stopped and value then
		Logger.warn("ModuleManager", "Đang Emergency Stop - hãy bấm Resume trước khi bật module.")
		return false
	end
	if ModuleManager.safeMode and value and not def.safe then
		Logger.warn("ModuleManager", string.format("Safe Mode: module '%s' không được phép chạy.", id))
		return false
	end

	def.enabled = value == true
	if def.configPath then Config.set(def.configPath, def.enabled) end

	local job = ModuleManager.jobs[id]
	if job then
		if def.enabled then
			if not job.running then ModuleManager.scheduler:startJob(job) end
		else
			ModuleManager.scheduler:stopJob(job)
		end
	end

	if def.enabled and type(def.onEnable) == "function" then
		pcall(def.onEnable)
	elseif not def.enabled and type(def.onDisable) == "function" then
		pcall(def.onDisable)
	end

	if not silent then
		Logger.info("ModuleManager", string.format("Module %s -> %s", id, def.enabled and "ON" or "OFF"))
		ModuleManager.onChanged:fire(id, def.enabled)
	end
	return true
end

function ModuleManager.toggle(id)
	local def = ModuleManager.modules[id]
	if not def then return false end
	return ModuleManager.setEnabled(id, not def.enabled)
end

function ModuleManager._tick(def)
	if ModuleManager.stopped then return end
	if not def.enabled then return end

	-- Chống lặp vô hạn: nếu tick chạy quá nhanh so với interval thì giãn ra
	local now = os.clock()
	if def.lastTick > 0 and (now - def.lastTick) < def.interval * 0.5 then
		task.wait(def.interval)
	end
	def.lastTick = os.clock()

	if type(def.tick) == "function" then
		def.tick()
	end
end

function ModuleManager.startAll()
	if ModuleManager.stopped then return end
	ModuleManager.syncAll()
	for _, id in ipairs(ModuleManager.order) do
		local def = ModuleManager.modules[id]
		if def.enabled then
			local job = ModuleManager.jobs[id]
			if job then ModuleManager.scheduler:startJob(job) end
		end
	end
	Logger.info("ModuleManager", "Đã khởi động các module đang bật.")
end

function ModuleManager.stopAll()
	for id, job in pairs(ModuleManager.jobs) do
		ModuleManager.scheduler:stopJob(job)
	end
end

-- Dừng khẩn cấp: tắt mọi module, huỷ đánh, trả lại tốc độ đi bộ.
function ModuleManager.emergencyStop(reason)
	ModuleManager.stopped = true
	for _, id in ipairs(ModuleManager.order) do
		local def = ModuleManager.modules[id]
		def.enabled = false
		local job = ModuleManager.jobs[id]
		if job then ModuleManager.scheduler:stopJob(job) end
		if type(def.onDisable) == "function" then
			pcall(def.onDisable)
		end
	end

	pcall(function()
		local humanoid = game:GetService("Players").LocalPlayer.Character
			and game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 16
			if humanoid.RootPart then
				humanoid:MoveTo(humanoid.RootPart.Position)
			end
		end
	end)

	Config.set("general.master", false)
	Config.save()
	Logger.error("ModuleManager", "EMERGENCY STOP: " .. tostring(reason or "người dùng yêu cầu"))
	ModuleManager.onChanged:fire("__emergency__", false)
	return true
end

function ModuleManager.resume()
	if not ModuleManager.stopped then return false end
	ModuleManager.stopped = false
	ModuleManager.syncAll()
	ModuleManager.startAll()
	Logger.success("ModuleManager", "Đã khôi phục hoạt động sau Emergency Stop.")
	return true
end

function ModuleManager.setSafeMode(enabled)
	ModuleManager.safeMode = enabled == true
	Config.set("general.safeMode", ModuleManager.safeMode)
	if ModuleManager.safeMode then
		for _, id in ipairs(ModuleManager.order) do
			local def = ModuleManager.modules[id]
			if def.enabled and not def.safe then
				ModuleManager.setEnabled(id, false, true)
			end
		end
	end
	Logger.info("ModuleManager", "Safe Mode: " .. (ModuleManager.safeMode and "ON" or "OFF"))
	return ModuleManager.safeMode
end

function ModuleManager.setMaster(enabled)
	if enabled then
		if ModuleManager.stopped then ModuleManager.resume() end
		Config.set("general.master", true)
		ModuleManager.startAll()
	else
		ModuleManager.emergencyStop("tắt công tắc tổng")
	end
end

-- Trạng thái gọn cho bảng Live Dashboard
function ModuleManager.statusList()
	local out = {}
	for _, id in ipairs(ModuleManager.order) do
		local def = ModuleManager.modules[id]
		local text = "OFF"
		if def.enabled then
			if type(def.status) == "function" then
				local ok, value = pcall(def.status)
				text = ok and tostring(value or "ON") or "ON"
			else
				text = "ON"
			end
		end
		table.insert(out, {
			id = id,
			label = def.label or id,
			enabled = def.enabled,
			status = text,
		})
	end
	return out
end

return ModuleManager

end)

-- ============ Core/Scheduler.lua ============
__define("Core.Scheduler", function()
--[[
	Scheduler.lua
	Bộ lập lịch chạy nền: mỗi job có interval riêng, tự bắt lỗi, tự giãn nhịp khi lỗi
	và tự tắt sau số lỗi liên tiếp để tránh vòng lặp chết.
]]

local Logger = __req("Core.Logger")

local Scheduler = {}
Scheduler.__index = Scheduler

function Scheduler.new(name)
	return setmetatable({
		name = name or "Scheduler",
		jobs = {},
	}, Scheduler)
end

function Scheduler:createJob(name, interval, callback, options)
	options = options or {}
	local job = {
		name = name,
		baseInterval = math.max(tonumber(interval) or 1, 0.05),
		interval = math.max(tonumber(interval) or 1, 0.05),
		callback = callback,
		running = false,
		thread = nil,
		errors = 0,
		maxErrors = options.maxErrors or 8,
		runs = 0,
		lastRun = 0,
		lastDuration = 0,
		owner = self,
	}
	table.insert(self.jobs, job)
	return job
end

function Scheduler:startJob(job)
	if not job or job.running then return end
	job.running = true
	job.errors = 0
	job.interval = job.baseInterval

	job.thread = task.spawn(function()
		while job.running do
			local started = os.clock()
			local ok, err = pcall(job.callback)
			job.lastDuration = os.clock() - started
			job.lastRun = os.clock()
			job.runs = job.runs + 1

			if ok then
				job.errors = 0
				job.interval = job.baseInterval
			else
				job.errors = job.errors + 1
				Logger.warn("Scheduler", string.format("job '%s' lỗi (%d/%d): %s", job.name, job.errors, job.maxErrors, tostring(err)))
				job.interval = math.min(job.interval * 1.5, 15)
				if job.errors >= job.maxErrors then
					Logger.error("Scheduler", string.format("job '%s' bị tắt sau %d lỗi liên tiếp.", job.name, job.errors))
					job.running = false
					break
				end
			end

			local waitTime = job.interval - (os.clock() - started)
			if waitTime < 0.03 then waitTime = 0.03 end
			task.wait(waitTime)
		end
		job.running = false
	end)
end

function Scheduler:stopJob(job)
	if not job then return end
	job.running = false
end

function Scheduler:startAll()
	for _, job in ipairs(self.jobs) do
		if not job.running then
			self:startJob(job)
		end
	end
end

function Scheduler:stopAll()
	for _, job in ipairs(self.jobs) do
		job.running = false
	end
end

function Scheduler:removeJob(job)
	job.running = false
	for index = #self.jobs, 1, -1 do
		if self.jobs[index] == job then
			table.remove(self.jobs, index)
			break
		end
	end
end

function Scheduler:getJob(name)
	for _, job in ipairs(self.jobs) do
		if job.name == name then return job end
	end
	return nil
end

return Scheduler

end)

-- ============ Core/Signal.lua ============
__define("Core.Signal", function()
--[[
	Signal.lua
	Bộ phát sự kiện siêu nhẹ (không dùng BindableEvent để tránh tốn tài nguyên).
	Dùng cho: State.onChanged, ModuleManager.onModuleChanged, Notify...
]]

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _handlers = {} }, Signal)
end

function Signal:connect(callback)
	if type(callback) ~= "function" then
		return { disconnect = function() end }
	end
	table.insert(self._handlers, callback)
	local handlers = self._handlers
	local connection = {}
	function connection.disconnect()
		for index = #handlers, 1, -1 do
			if handlers[index] == callback then
				table.remove(handlers, index)
				break
			end
		end
	end
	return connection
end

function Signal:fire(...)
	local snapshot = {}
	for index, handler in ipairs(self._handlers) do
		snapshot[index] = handler
	end
	for _, handler in ipairs(snapshot) do
		local ok = pcall(handler, ...)
		if not ok then
			-- handler lỗi thì bỏ qua, không làm sập bộ phát sự kiện
		end
	end
end

function Signal:destroy()
	self._handlers = {}
end

return Signal

end)

-- ============ Core/State.lua ============
__define("Core.State", function()
--[[
	State.lua
	Đọc dữ liệu người chơi theo thời gian thực và lưu vào một bảng duy nhất.
	Vì mỗi bản game có cách lưu dữ liệu khác nhau, mỗi trường được "dò" qua
	nhiều nguồn (attribute -> leaderstats -> remote -> nhãn GUI) và ghi lại
	nguồn nào đã thành công (State.sources) để tab Console hiển thị.

	Trường nào không dò được sẽ để nil và GUI hiển thị "—" — không bịa số.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Util = __req("Core.Util")
local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local RemoteBridge = __req("Net.RemoteBridge")

local State = {}

State.SEA_PLACES = {
	[2753915549] = 1, -- Sea 1
	[4442272183] = 2, -- Sea 2
	[7449423635] = 3, -- Sea 3
}

State.RACE_NAMES = { "Human", "Fishman", "Skypiea", "Cyborg", "Ghoul", "Mink", "Shark" }

State.values = {
	level = 1,
	exp = 0,
	beli = 0,
	fragments = nil,
	sea = 1,
	race = "?",
	fruit = "?",
	weapon = "?",
	mastery = 0,
	hp = 0,
	maxHp = 0,
	energy = 0,
	maxEnergy = 0,
	alive = true,
	placeId = game.PlaceId,
	pvp = false,
}

State.sources = {}
State.updated = 0
State.running = false
State.tickInterval = 0.5

local function readLeaderstat(name)
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if not leaderstats then return nil end
	local node = leaderstats:FindFirstChild(name)
	if not node then return nil end
	return tonumber(node.Value)
end

local function parseFirstNumber(text)
	if type(text) ~= "string" then return nil end
	local digits = string.match(text, "([%d][%d,]*)")
	if not digits then return nil end
	return tonumber((string.gsub(digits, ",", "")))
end

local function scanGuiNumber(options)
	options = options or {}
	local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then return nil, nil end

	local namePatterns = options.names or {}
	local textPatterns = options.texts or {}

	for _, descendant in ipairs(gui:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			local labelName = tostring(descendant.Name)
			local text = tostring(descendant.Text or "")

			for _, pattern in ipairs(namePatterns) do
				if string.find(string.lower(labelName), string.lower(pattern), 1, true) then
					local value = parseFirstNumber(text)
					if value then return value, "gui-name:" .. labelName end
				end
			end

			for _, pattern in ipairs(textPatterns) do
				if string.find(string.lower(text), string.lower(pattern), 1, true) then
					local value = parseFirstNumber(text)
					if value then return value, "gui-text:" .. labelName end
				end
			end
		end
	end
	return nil, nil
end

local function scanGuiString(patterns)
	local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then return nil, nil end
	for _, descendant in ipairs(gui:GetDescendants()) do
		if descendant:IsA("TextLabel") then
			local text = tostring(descendant.Text or "")
			for _, pattern in ipairs(patterns) do
				if string.find(string.lower(text), string.lower(pattern), 1, true) then
					return text, "gui-text:" .. tostring(descendant.Name)
				end
			end
		end
	end
	return nil, nil
end

function State.getCharacter()
	return LocalPlayer.Character
end

function State.getHumanoid()
	local character = LocalPlayer.Character
	if not character then return nil end
	return character:FindFirstChildOfClass("Humanoid")
end

function State.getRootPart()
	local character = LocalPlayer.Character
	if not character then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end

function State.getCharacterPosition()
	local root = State.getRootPart()
	if root then return root.Position end
	return nil
end

function State.isAlive()
	local humanoid = State.getHumanoid()
	if not humanoid then return false end
	return humanoid.Health > 0
end

function State.getEquippedTool()
	local character = LocalPlayer.Character
	if not character then return nil end
	return character:FindFirstChildOfClass("Tool")
end

-- Dò Sea: theo PlaceId, không khớp thì theo cài đặt thủ công, cuối cùng mặc định 1.
local function probeSea()
	local placeId = game.PlaceId
	local sea = State.SEA_PLACES[placeId]
	if sea then return sea, "placeid" end

	local manual = Config.get("general.manualSea", 0)
	if type(manual) == "number" and manual >= 1 and manual <= 3 then
		return manual, "manual"
	end

	-- thử đoán qua tên bản đồ trong workspace
	local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("Map1")
	if map then
		local name = string.lower(map.Name)
		if string.find(name, "third", 1, true) or string.find(name, "3", 1, true) then return 3, "map-name" end
		if string.find(name, "second", 1, true) or string.find(name, "2", 1, true) then return 2, "map-name" end
	end

	return 1, "default"
end

local function probeFragments()
	local attribute = LocalPlayer:GetAttribute("Fragments")
	if type(attribute) == "number" then return attribute, "attribute" end

	local leaderstat = readLeaderstat("Fragments")
	if leaderstat then return leaderstat, "leaderstats" end

	local value = scanGuiNumber({ names = { "Fragment" }, texts = { "Fragment" } })
	if value then return value, "gui" end

	local ok, result = RemoteBridge.invoke(Config.get("remote.fragments", "GetFragments"))
	if ok and type(result) == "number" then return result, "remote" end
	if ok and type(result) == "table" and tonumber(result.Fragments) then
		return tonumber(result.Fragments), "remote"
	end

	return nil, nil
end

local function probeRace()
	local attribute = LocalPlayer:GetAttribute("Race")
	if type(attribute) == "string" and #attribute > 0 then return attribute, "attribute" end
	if type(attribute) == "number" then return tostring(attribute), "attribute" end

	for _, raceName in ipairs(State.RACE_NAMES) do
		local text, source = scanGuiString({ raceName })
		if text then return raceName, source end
	end
	return nil, nil
end

local function probeMastery()
	local tool = State.getEquippedTool()
	if tool then
		local attribute = tool:GetAttribute("Mastery")
		if type(attribute) == "number" then return attribute, "tool-attribute" end

		local node = tool:FindFirstChild("Mastery")
		if node and tonumber(node.Value) then return tonumber(node.Value), "tool-value" end

		for _, descendant in ipairs(tool:GetDescendants()) do
			if descendant:IsA("NumberValue") and string.find(string.lower(descendant.Name), "mastery", 1, true) then
				return descendant.Value, "tool-value:" .. descendant.Name
			end
		end
	end

	local value = scanGuiNumber({ texts = { "Mastery" } })
	if value then return value, "gui" end
	return nil, nil
end

function State.refresh()
	local values = State.values
	local sources = State.sources

	values.placeId = game.PlaceId

	local level = readLeaderstat("Level")
	if level then values.level = level; sources.level = "leaderstats" end

	local exp = readLeaderstat("Exp")
	if exp then values.exp = exp; sources.exp = "leaderstats" end

	local beli = readLeaderstat("Beli")
	if beli then values.beli = beli; sources.beli = "leaderstats" end

	local fragments, fragmentSource = probeFragments()
	if fragments then values.fragments = fragments; sources.fragments = fragmentSource end

	local sea, seaSource = probeSea()
	values.sea = sea
	sources.sea = seaSource

	local race, raceSource = probeRace()
	if race then values.race = race; sources.race = raceSource end

	local humanoid = State.getHumanoid()
	if humanoid then
		values.hp = humanoid.Health
		values.maxHp = humanoid.MaxHealth
		values.alive = humanoid.Health > 0
	else
		values.alive = false
	end

	local tool = State.getEquippedTool()
	values.weapon = tool and tool.Name or "—"

	local mastery, masterySource = probeMastery()
	if mastery then values.mastery = mastery; sources.mastery = masterySource end

	State.updated = os.clock()
	return values
end

function State.start()
	if State.running then return end
	State.running = true
	task.spawn(function()
		while State.running do
			local ok, err = pcall(State.refresh)
			if not ok then
				Logger.debug("State", "refresh lỗi: " .. tostring(err))
			end
			task.wait(State.tickInterval)
		end
	end)
	Logger.info("State", "Bộ theo dõi trạng thái đã chạy.")
end

function State.stop()
	State.running = false
end

return State

end)

-- ============ Core/Util.lua ============
__define("Core.Util", function()
--[[
	Util.lua
	Hàm tiện ích dùng chung: copy bảng, gộp bảng, format số, tính khoảng cách...
	Không phụ thuộc module nào khác (được require đầu tiên).
]]

local Util = {}

function Util.isTable(value)
	return type(value) == "table"
end

function Util.clamp(value, minValue, maxValue)
	if value < minValue then return minValue end
	if value > maxValue then return maxValue end
	return value
end

function Util.round(value, digits)
	local mult = 10 ^ (digits or 0)
	return math.floor(value * mult + 0.5) / mult
end

function Util.deepCopy(value)
	if type(value) ~= "table" then return value end
	local out = {}
	for key, item in pairs(value) do
		out[key] = Util.deepCopy(item)
	end
	return out
end

function Util.deepMerge(base, override)
	local out = Util.deepCopy(base)
	if type(override) ~= "table" then return out end
	for key, item in pairs(override) do
		if type(item) == "table" and type(out[key]) == "table" then
			out[key] = Util.deepMerge(out[key], item)
		else
			out[key] = Util.deepCopy(item)
		end
	end
	return out
end

function Util.count(tbl)
	local n = 0
	for _ in pairs(tbl or {}) do n = n + 1 end
	return n
end

function Util.contains(list, value)
	for _, item in ipairs(list or {}) do
		if item == value then return true end
	end
	return false
end

function Util.indexOf(list, value)
	for index, item in ipairs(list or {}) do
		if item == value then return index end
	end
	return nil
end

function Util.split(text, separator)
	local out = {}
	separator = separator or "%s"
	local pattern = "([^" .. separator .. "]+)"
	for piece in string.gmatch(text, pattern) do
		table.insert(out, piece)
	end
	return out
end

function Util.trim(text)
	return (string.gsub(tostring(text), "^%s*(.-)%s*$", "%1"))
end

function Util.formatNumber(value)
	value = tonumber(value) or 0
	local absValue = math.abs(value)
	if absValue >= 1e12 then return string.format("%.2fT", value / 1e12) end
	if absValue >= 1e9 then return string.format("%.2fB", value / 1e9) end
	if absValue >= 1e6 then return string.format("%.2fM", value / 1e6) end
	if absValue >= 1e4 then return string.format("%.1fK", value / 1e3) end
	return tostring(math.floor(value))
end

function Util.formatTime(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60
	return string.format("%02d:%02d:%02d", hours, minutes, secs)
end

function Util.distance(a, b)
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then return math.huge end
	return (a - b).Magnitude
end

function Util.flatDistance(a, b)
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then return math.huge end
	local dx = a.X - b.X
	local dz = a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

function Util.sortedKeys(tbl)
	local keys = {}
	for key in pairs(tbl or {}) do table.insert(keys, key) end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
	return keys
end

function Util.shallowList(list)
	local out = {}
	for _, item in ipairs(list or {}) do table.insert(out, item) end
	return out
end

return Util

end)

-- ============ GUI/App.lua ============
__define("GUI.App", function()
--[[
	App.lua
	Cửa sổ GUI chính của ULTIMATE BLOX FRUITS KAITUN V∞:
	  - Dark mode, tông đỏ / tím / đen / vàng, glow, gradient, animation
	  - Kéo thả cửa sổ, thu nhỏ (minimize), phóng to (maximize), nút đóng
	  - Tab navigation 14 tab + ô tìm kiếm chức năng
	  - Thanh dashboard trực tiếp dưới cùng
	  - Hộp xác nhận cho hành động quan trọng (Emergency Stop, Reset, Mua)
	  - Trung tâm thông báo (toast) + âm thanh thông báo (nếu bật)
	  - Phím tắt: RightControl ẩn/hiện, RightShift Emergency Stop
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

local Theme = __req("GUI.Theme")
local Widgets = __req("GUI.Widgets")
local Tabs = __req("GUI.Tabs")

local Config = __req("Core.Config")
local Logger = __req("Core.Logger")
local Util = __req("Core.Util")
local ModuleManager = __req("Core.ModuleManager")
local State = __req("Core.State")
local Dashboard = __req("Modules.Dashboard")

local App = {}

App.WINDOW_SIZE = UDim2.new(0, 860, 0, 560)
App.gui = nil
App.window = nil
App.tabPanel = nil
App.content = nil
App.statusBar = nil
App.currentTab = "Home"
App.currentUpdater = nil
App.currentRows = {}
App.tabButtons = {}
App.notifications = {}
App.minimized = false
App.maximized = false
App.searchText = ""
App.needsRebuild = false
App.dock = nil
App.viewportConn = nil

local TAB_LIST = Tabs.LIST

----------------------------------------------------------------------
-- Tiện ích hàng (row) + tìm kiếm
----------------------------------------------------------------------

local function trackRow(row, text)
	row:SetAttribute("SearchText", string.lower(tostring(text or "")))
	table.insert(App.currentRows, row)
end

local function makeRow(parent, order, height, text)
	local row = Widgets.frame({
		parent = parent,
		name = "Row",
		size = UDim2.new(1, 0, 0, height or 34),
		color = Theme.C("row"),
		corner = 6,
		layoutOrder = order,
	})
	trackRow(row, text)
	return row
end

local function rowLabel(row, text, tip)
	local label = Widgets.label({
		parent = row,
		text = text,
		size = UDim2.new(1, -130, 1, 0),
		position = UDim2.new(0, 10, 0, 0),
		textSize = 13,
	})
	if tip then Widgets.attachTooltip(label, tip) end
	return label
end

----------------------------------------------------------------------
-- API helper truyền cho các tab
----------------------------------------------------------------------

local api = {}

function api.section(parent, text, order)
	return Widgets.section(parent, text, order)
end

function api.note(parent, text, order)
	local row = Widgets.frame({
		parent = parent,
		size = UDim2.new(1, 0, 0, 26),
		color = Theme.C("panel"),
		corner = 6,
		layoutOrder = order,
	})
	local label = Widgets.label({
		parent = row,
		text = text,
		size = UDim2.new(1, -16, 1, 0),
		position = UDim2.new(0, 8, 0, 0),
		textSize = 12,
		textColor = Theme.C("dim"),
		wrapped = true,
	})
	trackRow(row, text)
	return label
end

function api.toggle(parent, order, text, configPath, options)
	options = options or {}
	local row = makeRow(parent, order, 34, text)
	local label = rowLabel(row, text, options.tooltip)

	local initial = Config.get(configPath, options.default == true)
	if options.moduleId and ModuleManager.get(options.moduleId) then
		initial = ModuleManager.isEnabled(options.moduleId)
	end

	local toggle = Widgets.toggle({
		parent = row,
		value = initial == true,
		tooltip = options.tooltip,
		onChanged = function(value)
			if options.moduleId then
				ModuleManager.setEnabled(options.moduleId, value)
			end
			Config.set(configPath, value)
			if type(options.onChanged) == "function" then
				pcall(options.onChanged, value)
			end
		end,
	})

	table.insert(App.refreshers, function()
		local value
		if options.moduleId and ModuleManager.get(options.moduleId) then
			value = ModuleManager.isEnabled(options.moduleId)
		else
			value = Config.get(configPath, options.default == true) == true
		end
		if toggle.get() ~= value then toggle.set(value, true) end
	end)

	return toggle
end

function api.slider(parent, order, text, configPath, minValue, maxValue, step, options)
	options = options or {}
	local row = makeRow(parent, order, 34, text)
	rowLabel(row, text, options.tooltip)

	local slider = Widgets.slider({
		parent = row,
		width = 160,
		min = minValue,
		max = maxValue,
		step = step or 1,
		value = tonumber(Config.get(configPath, options.default or minValue)) or minValue,
		position = UDim2.new(1, -170, 0.5, -11),
		tooltip = options.tooltip,
		format = options.format,
		onChanged = function(value)
			Config.set(configPath, value)
			if type(options.onChanged) == "function" then
				pcall(options.onChanged, value)
			end
		end,
	})
	return slider
end

function api.button(parent, order, text, onClick, options)
	options = options or {}
	local row = makeRow(parent, order, 36, text)
	rowLabel(row, options.description or text, options.tooltip)

	local button = Widgets.button({
		parent = row,
		text = text,
		size = UDim2.new(0, options.width or 110, 0, 26),
		position = UDim2.new(1, -(options.width or 110) - 8, 0.5, -13),
		color = options.danger and Theme.C("danger") or (options.color or Theme.C("accent")),
		glow = options.glow == true,
		tooltip = options.tooltip,
		onClick = onClick,
	})
	return button
end

function api.value(parent, order, text, getter, options)
	options = options or {}
	local row = makeRow(parent, order, options.height or 30, text)
	local label = Widgets.label({
		parent = row,
		text = text,
		size = UDim2.new(1, -14, 1, 0),
		position = UDim2.new(0, 8, 0, 0),
		textSize = options.textSize or 13,
		textColor = options.textColor or Theme.C("text"),
		rich = options.rich == true,
	})
	if options.tooltip then Widgets.attachTooltip(label, options.tooltip) end

	local function refresh()
		local ok, value = pcall(getter)
		if ok then label.Text = tostring(value) end
	end
	refresh()
	table.insert(App.refreshers, refresh)
	return label
end

function api.progress(parent, order, text, getter, options)
	options = options or {}
	local row = makeRow(parent, order, 34, text)
	local label = Widgets.label({
		parent = row,
		text = text,
		size = UDim2.new(0.45, 0, 1, 0),
		position = UDim2.new(0, 10, 0, 0),
		textSize = 12,
	})
	local bar = Widgets.progress({
		parent = row,
		width = 180,
		position = UDim2.new(1, -190, 0.5, -9),
		height = 18,
	})
	if options.tooltip then Widgets.attachTooltip(label, options.tooltip) end

	local function refresh()
		local ok, percent, textValue = pcall(getter)
		if ok then
			bar.set(tonumber(percent) or 0, textValue or (string.format("%d%%", math.floor((tonumber(percent) or 0) * 100 + 0.5))))
		end
	end
	refresh()
	table.insert(App.refreshers, refresh)
	return bar
end

function api.dropdown(parent, order, text, configPath, optionsList, options)
	options = options or {}
	local row = makeRow(parent, order, 34, text)
	rowLabel(row, text, options.tooltip)
	local control = Widgets.cycle({
		parent = row,
		options = optionsList,
		value = Config.get(configPath, options.default),
		size = UDim2.new(0, 140, 0, 26),
		position = UDim2.new(1, -148, 0.5, -13),
		tooltip = options.tooltip,
		onChanged = function(value)
			Config.set(configPath, value)
			if type(options.onChanged) == "function" then pcall(options.onChanged, value) end
		end,
	})
	return control
end

function api.getSearch()
	return App.searchText or ""
end

function api.spacer(parent, order, height)
	return Widgets.frame({
		parent = parent,
		size = UDim2.new(1, 0, 0, height or 8),
		color = Theme.C("background"),
		transparency = 1,
		layoutOrder = order,
	})
end

----------------------------------------------------------------------
-- Thông báo + xác nhận
----------------------------------------------------------------------

function App.playSound()
	if Config.get("general.soundNotify", true) ~= true then return end
	local id = Config.get("gui.notificationSoundId", "")
	if type(id) ~= "string" or #id == 0 then return end
	local ok = pcall(function()
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Volume = tonumber(Config.get("gui.soundVolume", 0.4)) or 0.4
		sound.Parent = SoundService
		sound:Play()
		task.delay(2, function() sound:Destroy() end)
	end)
	return ok
end

function App.notify(title, text, kind)
	table.insert(App.notifications, { title = title, text = text, kind = kind or "info", at = os.clock() })
	if #App.notifications > 4 then table.remove(App.notifications, 1) end
	if App.notifyPanel then
		App.renderNotifications()
	end
	if kind == "success" or kind == "warn" or kind == "error" then
		App.playSound()
	end
end

function App.renderNotifications()
	if not App.notifyPanel then return end
	for _, child in ipairs(App.notifyPanel:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	for index, entry in ipairs(App.notifications) do
		local color = Theme.C("panelAlt")
		if entry.kind == "success" then color = Theme.C("success")
		elseif entry.kind == "warn" then color = Theme.C("warn")
		elseif entry.kind == "error" then color = Theme.C("danger") end
		local frame = Widgets.frame({
			parent = App.notifyPanel,
			size = UDim2.new(1, 0, 0, 40),
			color = Theme.C("panel"),
			corner = 6,
			layoutOrder = index,
			stroke = true,
			strokeColor = color,
		})
		Widgets.label({
			parent = frame,
			text = entry.title,
			size = UDim2.new(1, -12, 0, 18),
			position = UDim2.new(0, 8, 0, 2),
			textSize = 12,
			font = Enum.Font.GothamBold,
			textColor = color,
		})
		Widgets.label({
			parent = frame,
			text = entry.text or "",
			size = UDim2.new(1, -12, 0, 16),
			position = UDim2.new(0, 8, 0, 20),
			textSize = 11,
			textColor = Theme.C("dim"),
		})
	end
end

function App.confirm(title, text, onConfirm)
	if not App.gui then return end
	local overlay = Widgets.frame({
		parent = App.gui,
		name = "ConfirmOverlay",
		size = UDim2.new(1, 0, 1, 0),
		color = Color3.fromRGB(0, 0, 0),
		transparency = 0.45,
	})
	overlay.ZIndex = 50

	local box = Widgets.frame({
		parent = overlay,
		size = UDim2.new(0, 360, 0, 170),
		position = UDim2.new(0.5, -180, 0.5, -85),
		color = Theme.C("panel"),
		corner = 12,
		stroke = true,
		strokeColor = Theme.C("accent"),
	})
	box.ZIndex = 51
	Widgets.label({
		parent = box,
		text = title,
		size = UDim2.new(1, -20, 0, 34),
		position = UDim2.new(0, 10, 0, 10),
		textSize = 16,
		font = Enum.Font.GothamBold,
		textColor = Theme.C("gold"),
	})
	Widgets.label({
		parent = box,
		text = text,
		size = UDim2.new(1, -20, 0, 60),
		position = UDim2.new(0, 10, 0, 46),
		textSize = 13,
		textColor = Theme.C("text"),
		wrapped = true,
	})
	Widgets.button({
		parent = box,
		text = "Huỷ",
		size = UDim2.new(0, 120, 0, 32),
		position = UDim2.new(0, 70, 1, -46),
		color = Theme.C("panelAlt"),
		onClick = function() overlay:Destroy() end,
	})
	Widgets.button({
		parent = box,
		text = "Xác nhận",
		size = UDim2.new(0, 120, 0, 32),
		position = UDim2.new(1, -190, 1, -46),
		color = Theme.C("danger"),
		onClick = function()
			overlay:Destroy()
			if type(onConfirm) == "function" then pcall(onConfirm) end
		end,
	})
end

----------------------------------------------------------------------
-- Dựng cửa sổ
----------------------------------------------------------------------

local function buildTabList()
	if not App.tabPanel then return end
	for _, child in ipairs(App.tabPanel:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	App.tabButtons = {}
	for index, tab in ipairs(TAB_LIST) do
		local active = tab.id == App.currentTab
		local button = Widgets.button({
			parent = App.tabPanel,
			text = string.format("%s  %s", tab.icon or "•", tab.label),
			size = UDim2.new(1, -10, 0, 30),
			position = UDim2.new(0, 5, 0, (index - 1) * 34),
			color = active and Theme.C("accent") or Theme.C("panelAlt"),
			textColor = active and Color3.fromRGB(255, 255, 255) or Theme.C("text"),
			textSize = 12,
			layoutOrder = index,
			onClick = function() App.showTab(tab.id) end,
		})
		button.TextXAlignment = Enum.TextXAlignment.Left
		Theme.padding(button, 0, 0, 0, 8)
		button:SetAttribute("SearchText", string.lower(tab.label .. " " .. tostring(tab.keywords or "")))
		App.tabButtons[tab.id] = button
	end
end

local function applySearch()
	local query = string.lower(App.searchText or "")
	for _, row in ipairs(App.currentRows) do
		if row.Parent then
			local text = row:GetAttribute("SearchText") or ""
			row.Visible = (query == "" or string.find(text, query, 1, true) ~= nil)
		end
	end
	for _, button in pairs(App.tabButtons) do
		if button and button.Parent then
			local text = button:GetAttribute("SearchText") or ""
			button.Visible = (query == "" or string.find(text, query, 1, true) ~= nil)
		end
	end
end

function App.showTab(tabId)
	App.currentTab = tabId
	App.refreshers = {}
	App.currentRows = {}

	if App.content then
		for _, child in ipairs(App.content:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
	end

	local builder = Tabs.builders[tabId]
	local updater = nil
	if builder and App.content then
		local ok, result = pcall(builder, api, App.content)
		if ok then
			updater = result
		else
			Logger.error("GUI", "Tab " .. tostring(tabId) .. " lỗi: " .. tostring(result))
		end
	end
	App.currentUpdater = updater
	buildTabList()
	applySearch()

	if App.content then
		App.content.CanvasPosition = Vector2.new(0, 0)
	end
end

function App.tickRefreshers()
	for _, refresher in ipairs(App.refreshers or {}) do
		pcall(refresher)
	end
	if App.currentUpdater then
		pcall(App.currentUpdater)
	end
end

local function buildStatusBar(parent)
	local bar = Widgets.frame({
		parent = parent,
		name = "StatusBar",
		size = UDim2.new(1, 0, 0, 46),
		position = UDim2.new(0, 0, 1, -46),
		color = Theme.C("panel"),
	})
	Theme.stroke(bar, Theme.C("border"), 1, 0.4)
	App.statusBar = bar

	App.statusLabel = Widgets.label({
		parent = bar,
		text = "Đang tải...",
		size = UDim2.new(1, -260, 0, 20),
		position = UDim2.new(0, 12, 0, 4),
		textSize = 12,
		textColor = Theme.C("text"),
	})
	App.statusSubLabel = Widgets.label({
		parent = bar,
		text = "",
		size = UDim2.new(1, -260, 0, 16),
		position = UDim2.new(0, 12, 0, 24),
		textSize = 11,
		textColor = Theme.C("dim"),
	})

	App.statusProgress = Widgets.progress({
		parent = bar,
		width = 150,
		height = 16,
		position = UDim2.new(1, -252, 0.5, -8),
		text = "0%",
	})

	Widgets.button({
		parent = bar,
		text = "EMERGENCY STOP",
		size = UDim2.new(0, 100, 0, 30),
		position = UDim2.new(1, -106, 0.5, -15),
		color = Theme.C("danger"),
		glow = true,
		tooltip = "Dừng khẩn cấp toàn bộ module (hoặc RightShift)",
		onClick = function()
			App.confirm("DỪNG KHẨN CẤP", "Tắt toàn bộ module và trả lại tốc độ đi bộ?", function()
				ModuleManager.emergencyStop("người dùng bấm nút")
				App.notify("Emergency Stop", "Đã dừng toàn bộ module.", "error")
			end)
		end,
	})
end

function App.refreshStatusBar()
	if not App.statusLabel then return end
	local ok, dash = pcall(Dashboard.snapshot)
	if not ok or type(dash) ~= "table" then return end

	App.statusLabel.Text = string.format(
		"Lv %s  |  Sea %s  |  Beli %s  |  Frag %s  |  Race %s  |  Weapon %s",
		tostring(dash.level), tostring(dash.sea),
		Util.formatNumber(dash.beli or 0),
		dash.fragments ~= nil and Util.formatNumber(dash.fragments) or "—",
		tostring(dash.race), tostring(dash.weapon)
	)
	App.statusSubLabel.Text = string.format(
		"FPS %d  |  Ping %s  |  Boss %d  |  Item %d  |  Quest %s  |  Session %s",
		dash.fps or 0,
		dash.ping and (tostring(dash.ping) .. "ms") or "—",
		dash.bossKills or 0,
		dash.items or 0,
		tostring(dash.quest and dash.quest.title or "—"),
		tostring(dash.session and dash.session.timeText or "00:00:00")
	)

	local questPercent = dash.quest and dash.quest.percent or 0
	App.statusProgress.set(questPercent / 100, string.format("Quest %d%%", questPercent))
end

local function makeDraggable(frame, handle)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			Config.set("gui.positionX", frame.Position.X.Offset)
			Config.set("gui.positionY", frame.Position.Y.Offset)
		end
	end)
end

-- ------------------------------------------------------------------
-- Tự co giãn theo màn hình (điện thoại / tablet / PC)
-- ------------------------------------------------------------------

local function applyViewportFit(window, uiScale)
	local baseScale = math.clamp(tonumber(Config.get("gui.scale", 1)) or 1, 0.6, 1.4)

	local function apply()
		local camera = workspace.CurrentCamera
		local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
		local fitX = (vp.X - 16) / App.WINDOW_SIZE.X.Offset
		local fitY = (vp.Y - 32) / App.WINDOW_SIZE.Y.Offset
		local fit = math.min(1, fitX, fitY)
		uiScale.Scale = math.clamp(baseScale * fit, 0.42, 1.4)
		if not App.maximized then
			window.Position = UDim2.new(0.5, -App.WINDOW_SIZE.X.Offset / 2, 0.5, -App.WINDOW_SIZE.Y.Offset / 2)
		end
	end

	apply()

	if App.viewportConn then
		App.viewportConn:Disconnect()
		App.viewportConn = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		App.viewportConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(apply)
	end
end

-- ------------------------------------------------------------------
-- Thanh nút nổi: dùng được trên điện thoại (không cần bàn phím)
--   ☰  ẩn / hiện GUI      ⛔  Emergency Stop      kéo được để dời chỗ
-- ------------------------------------------------------------------

function App.buildDock()
	if App.dock then
		App.dock:Destroy()
		App.dock = nil
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end

	local dock = Instance.new("ScreenGui")
	dock.Name = "KaitunVInfDock"
	dock.ResetOnSpawn = false
	dock.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	dock.DisplayOrder = 999
	dock.Parent = playerGui
	App.dock = dock

	local bar = Instance.new("Frame")
	bar.Name = "Dock"
	bar.Size = UDim2.new(0, 52, 0, 104)
	bar.Position = UDim2.new(1, -62, 0.5, -52)
	bar.BackgroundColor3 = Theme.C("panel")
	bar.BackgroundTransparency = 0.08
	bar.BorderSizePixel = 0
	bar.Active = true
	bar.Parent = dock
	Theme.corner(bar, 12)
	Theme.stroke(bar, Theme.C("accent2"), 1.5, 0.2)

	local grip = Widgets.label({
		parent = bar,
		name = "Grip",
		text = "V∞",
		size = UDim2.new(1, 0, 0, 16),
		position = UDim2.new(0, 0, 0, 2),
		textSize = 11,
		textColor = Theme.C("gold"),
		font = Enum.Font.GothamBold,
	})
	grip.TextXAlignment = Enum.TextXAlignment.Center
	grip.ZIndex = 5

	Widgets.button({
		parent = bar,
		name = "ToggleGui",
		text = "☰",
		textSize = 18,
		size = UDim2.new(0, 44, 0, 34),
		position = UDim2.new(0, 4, 0, 22),
		color = Theme.C("panelAlt"),
		stroke = true,
		strokeColor = Theme.C("accent"),
		onClick = function()
			if App.gui then
				App.gui.Enabled = not App.gui.Enabled
			end
		end,
	})

	Widgets.button({
		parent = bar,
		name = "Emergency",
		text = "⛔",
		textSize = 18,
		size = UDim2.new(0, 44, 0, 34),
		position = UDim2.new(0, 4, 0, 62),
		color = Theme.C("danger"),
		onClick = function()
			ModuleManager.emergencyStop("nút nổi ⛔")
			App.notify("Emergency Stop", "Đã dừng khẩn cấp bằng nút nổi.", "error")
		end,
	})

	-- kéo thả thanh nút (chạm trên điện thoại cũng kéo được)
	local dragging = false
	local dragStart = nil
	local startPos = nil
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = bar.Position
		end
	end)
	bar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and dragStart and startPos
			and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			bar.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

function App.build()
	if App.gui then App.gui:Destroy() end

	-- Dựng thanh nút nổi TRƯỚC: nếu phần cửa sổ chính có lỗi gì thì trên điện thoại
	-- vẫn còn nút ☰ / ⛔ để bấm và xem thông báo lỗi.
	local dockOk, dockErr = pcall(App.buildDock)
	if not dockOk then
		Logger.error("GUI", "Không dựng được thanh nút nổi: " .. tostring(dockErr))
	end

	Theme.set(Config.get("general.theme", "crimson"))

	local gui = Instance.new("ScreenGui")
	gui.Name = "KaitunVInfGUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 100
	gui.IgnoreGuiInset = false
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	App.gui = gui

	-- lớp thông báo (góc trên phải)
	local notifyPanel = Widgets.frame({
		parent = gui,
		name = "NotifyPanel",
		size = UDim2.new(0, 260, 0, 200),
		position = UDim2.new(1, -270, 0, 12),
		color = Theme.C("background"),
		transparency = 1,
	})
	Widgets.list(notifyPanel, false, 4)
	App.notifyPanel = notifyPanel

	-- tooltip
	local tooltipLabel = Widgets.label({
		parent = gui,
		name = "TooltipLabel",
		text = "",
		size = UDim2.new(0, 260, 0, 26),
		position = UDim2.new(0, 0, 0, 0),
		background = true,
		color = Theme.C("panelAlt"),
		textSize = 12,
		textColor = Theme.C("text"),
		visible = false,
	})
	tooltipLabel.ZIndex = 200
	tooltipLabel.AutomaticSize = Enum.AutomaticSize.X
	Widgets.setTooltipRoot(tooltipLabel.Parent and gui)
	Widgets.tooltipLabel = tooltipLabel

	local scale = tonumber(Config.get("gui.scale", 1)) or 1
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = math.clamp(scale, 0.6, 1.4)

	local window = Widgets.frame({
		parent = gui,
		name = "Window",
		size = App.WINDOW_SIZE,
		position = UDim2.new(0.5, -430, 0.5, -280),
		color = Theme.C("background"),
		corner = 12,
		stroke = true,
		strokeColor = Theme.C("accent"),
		clipsDescendants = true,
	})
	uiScale.Parent = window
	App.window = window
	applyViewportFit(window, uiScale)
	Theme.gradient(window, Theme.C("panel"), Theme.C("background"), Color3.fromRGB(0, 0, 0), 90)

	-- tiêu đề
	local titleBar = Widgets.frame({
		parent = window,
		name = "TitleBar",
		size = UDim2.new(1, 0, 0, 38),
		color = Theme.C("panelAlt"),
	})
	Theme.gradient(titleBar, Theme.C("accent"), Theme.C("accent2"), Theme.C("panelAlt"), 0)

	Widgets.label({
		parent = titleBar,
		text = "⚡ ULTIMATE BLOX FRUITS KAITUN V∞",
		size = UDim2.new(0, 320, 1, 0),
		position = UDim2.new(0, 14, 0, 0),
		textSize = 15,
		font = Enum.Font.GothamBold,
		textColor = Color3.fromRGB(255, 255, 255),
	})

	App.searchBox = Widgets.textbox({
		parent = titleBar,
		size = UDim2.new(0, 170, 0, 24),
		position = UDim2.new(1, -330, 0.5, -12),
		placeholder = "🔍 Tìm chức năng...",
		text = "",
	})
	App.searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		App.searchText = App.searchBox.Text
		applySearch()
	end)

	Widgets.button({
		parent = titleBar,
		text = "—",
		size = UDim2.new(0, 30, 0, 24),
		position = UDim2.new(1, -152, 0.5, -12),
		color = Theme.C("panel"),
		tooltip = "Thu nhỏ / phóng to",
		onClick = function() App.toggleMinimize() end,
	})
	Widgets.button({
		parent = titleBar,
		text = "⤢",
		size = UDim2.new(0, 30, 0, 24),
		position = UDim2.new(1, -118, 0.5, -12),
		color = Theme.C("panel"),
		tooltip = "Phóng to / thu nhỏ cửa sổ",
		onClick = function() App.toggleMaximize() end,
	})
	Widgets.button({
		parent = titleBar,
		text = "✕",
		size = UDim2.new(0, 30, 0, 24),
		position = UDim2.new(1, -84, 0.5, -12),
		color = Theme.C("danger"),
		tooltip = "Ẩn giao diện (RightControl để mở lại)",
		onClick = function() gui.Enabled = false end,
	})

	makeDraggable(window, titleBar)

	-- thân: tab list + content
	local body = Widgets.frame({
		parent = window,
		name = "Body",
		size = UDim2.new(1, 0, 1, -84),
		position = UDim2.new(0, 0, 0, 38),
		color = Theme.C("background"),
		transparency = 1,
	})

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Name = "TabList"
	tabScroll.Size = UDim2.new(0, 168, 1, 0)
	tabScroll.Position = UDim2.new(0, 0, 0, 0)
	tabScroll.BackgroundColor3 = Theme.C("panel")
	tabScroll.BorderSizePixel = 0
	tabScroll.ScrollBarThickness = 4
	tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabScroll.CanvasSize = UDim2.new(0, 0, 0, #TAB_LIST * 34 + 10)
	tabScroll.Parent = body
	App.tabPanel = tabScroll

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -174, 1, 0)
	content.Position = UDim2.new(0, 170, 0, 0)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 5
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.Parent = body
	App.content = content

	local contentLayout = Widgets.list(content, false, 6)
	contentLayout.Padding = UDim.new(0, 6)
	Theme.padding(content, 0, 10, 0, 6)

	buildStatusBar(window)
	App.showTab(App.currentTab or "Home")
	App.renderNotifications()
end

function App.toggleMinimize()
	if not App.window then return end
	App.minimized = not App.minimized
	Config.set("gui.minimized", App.minimized)
	local height = App.minimized and 38 or App.WINDOW_SIZE.Y.Offset
	TweenService:Create(App.window, TweenInfo.new(0.2), { Size = UDim2.new(0, App.WINDOW_SIZE.X.Offset, 0, height) }):Play()
end

function App.toggleMaximize()
	if not App.window then return end
	App.maximized = not App.maximized
	local goal
	if App.maximized then
		goal = UDim2.new(1, -20, 1, -20)
	else
		goal = App.WINDOW_SIZE
	end
	TweenService:Create(App.window, TweenInfo.new(0.2), { Size = goal, Position = App.maximized and UDim2.new(0, 10, 0, 10) or UDim2.new(0.5, -430, 0.5, -280) }):Play()
end

function App.start()
	App.build()
	Dashboard.start()
	State.start()

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.RightControl then
			if App.gui then
				App.gui.Enabled = not App.gui.Enabled
			end
		elseif input.KeyCode == Enum.KeyCode.RightShift then
			ModuleManager.emergencyStop("phím tắt RightShift")
			App.notify("Emergency Stop", "Đã dừng khẩn cấp bằng phím tắt.", "error")
		end
	end)

	Logger.onEntry(function(entry)
		if entry.level == "ERROR" then
			App.notify("Lỗi: " .. entry.tag, entry.message, "error")
		elseif entry.level == "SUCCESS" then
			App.notify(entry.tag, entry.message, "success")
		end
	end)

	task.spawn(function()
		while true do
			App.tickRefreshers()
			App.refreshStatusBar()
			task.wait(0.5)
		end
	end)

	Logger.success("GUI", "ULTIMATE BLOX FRUITS KAITUN V∞ đã sẵn sàng.")
end

return App

end)

-- ============ GUI/Tabs.lua ============
__define("GUI.Tabs", function()
--[[
	Tabs.lua
	14 tab của GUI. Mỗi builder nhận (api, parent) và trả về hàm cập nhật
	(chạy mỗi 0.5s khi tab đang mở), hoặc nil.
	Mọi thay đổi đều ghi vào Config qua api.toggle / api.slider.
]]

local Config = __req("Core.Config")
local Logger = __req("Core.Logger")
local State = __req("Core.State")
local Util = __req("Core.Util")
local ModuleManager = __req("Core.ModuleManager")
local QuestDatabase = __req("Game.QuestDatabase")
local EnemyDatabase = __req("Game.EnemyDatabase")
local ItemDatabase = __req("Game.ItemDatabase")
local ShopDatabase = __req("Game.ShopDatabase")
local RaceDatabase = __req("Game.RaceDatabase")

local AutoLevel = __req("Modules.AutoLevel")
local AutoFarm = __req("Modules.AutoFarm")
local Combat = __req("Modules.Combat")
local QuestTracker = __req("Modules.QuestTracker")
local BossHunter = __req("Modules.BossHunter")
local ItemCollector = __req("Modules.ItemCollector")
local Shop = __req("Modules.Shop")
local Inventory = __req("Modules.Inventory")
local RaceMaster = __req("Modules.RaceMaster")
local FruitMaster = __req("Modules.FruitMaster")
local Mastery = __req("Modules.Mastery")
local AiBrain = __req("Modules.AiBrain")
local Pvp = __req("Modules.Pvp")
local Dashboard = __req("Modules.Dashboard")

local Tabs = {}

Tabs.LIST = {
	{ id = "Home",         label = "Home",          icon = "🏠", keywords = "tổng quan dashboard master" },
	{ id = "Kaitun",       label = "Kaitun",        icon = "⚔️", keywords = "auto level quest sea" },
	{ id = "AutoFarm",     label = "Auto Farm",     icon = "🌾", keywords = "farm quái npc bán kính" },
	{ id = "Combat",       label = "Combat",        icon = "🔥", keywords = "chiến đấu haki skill combo" },
	{ id = "BossHunter",   label = "Boss Hunter",   icon = "👹", keywords = "boss săn" },
	{ id = "ItemCollector",label = "Item Collector",icon = "💎", keywords = "nhặt vật phẩm item" },
	{ id = "Shop",         label = "Shop",          icon = "🛒", keywords = "mua beli cửa hàng" },
	{ id = "FightingStyle",label = "Fighting Style",icon = "🥊", keywords = "võ thuật style" },
	{ id = "RaceV4",       label = "Race V4",       icon = "🧬", keywords = "race v2 v3 v4 gear" },
	{ id = "FruitMastery", label = "Fruit Mastery", icon = "🍇", keywords = "trái cây thức tỉnh mastery" },
	{ id = "Inventory",    label = "Inventory",     icon = "🎒", keywords = "túi đồ inventory" },
	{ id = "Quest",        label = "Quest",         icon = "📜", keywords = "nhiệm vụ thành tựu" },
	{ id = "Settings",     label = "Settings",      icon = "⚙️", keywords = "cài đặt lưu tải theme" },
	{ id = "Console",      label = "Console",       icon = "🖥️", keywords = "log console nhật ký" },
}

Tabs.builders = {}

----------------------------------------------------------------------
-- 1. HOME
----------------------------------------------------------------------
Tabs.builders.Home = function(api, parent)
	local order = 0
	local function nextOrder() order = order + 1 return order end

	api.section(parent, "TỔNG QUAN", nextOrder())

	api.progress(parent, nextOrder(), "Tiến độ Level", function()
		local level = State.values.level or 1
		local cap = Config.get("kaitun.levelCap", 2600)
		local ratio = math.clamp(level / math.max(cap, 1), 0, 1)
		return ratio, string.format("Lv %d / %d", level, cap)
	end, { tooltip = "Level hiện tại so với mốc tối đa" })

	api.value(parent, nextOrder(), "Nhiệm vụ hiện tại", function()
		local quest = QuestTracker.summary()
		if quest.title == "—" then return "Chưa đọc được nhiệm vụ" end
		return string.format("%s (%s) %d/%d", quest.title, quest.mob, quest.progress, quest.goal)
	end)

	api.value(parent, nextOrder(), "Boss đã hạ", function() return tostring(BossHunter.totalKills or 0) end)
	api.value(parent, nextOrder(), "Vật phẩm đã thu thập", function()
		return tostring((ItemCollector.totalPicked or 0) + (Inventory.totalCollected or 0))
	end)
	api.value(parent, nextOrder(), "Thời gian phiên", function()
		return Util.formatTime(os.time() - Dashboard.startedAt)
	end)

	api.section(parent, "ĐIỀU KHIỂN", nextOrder())

	api.toggle(parent, nextOrder(), "Công tắc tổng (Master)", "general.master", {
		tooltip = "Bật: khởi động toàn bộ module đang chọn. Tắt: Emergency Stop.",
		onChanged = function(value)
			ModuleManager.setMaster(value)
		end,
	})
	api.toggle(parent, nextOrder(), "Safe Mode (chỉ module an toàn)", "general.safeMode", {
		tooltip = "Chỉ cho chạy các module được đánh dấu an toàn",
		onChanged = function(value)
			ModuleManager.setSafeMode(value)
		end,
	})

	api.button(parent, nextOrder(), "Khôi phục sau Emergency", function()
		ModuleManager.resume()
	end, { description = "Bỏ trạng thái Emergency Stop và chạy lại", color = Config.get("general.master", false) and Color3.fromRGB(60, 160, 100) or nil })

	api.section(parent, "TRẠNG THÁI MODULE", nextOrder())
	for _, id in ipairs(ModuleManager.order) do
		api.value(parent, nextOrder(), "", function()
			local def = ModuleManager.get(id)
			if not def then return "" end
			local status = "OFF"
			if def.enabled then
				if type(def.status) == "function" then
					local ok, value = pcall(def.status)
					status = ok and tostring(value or "ON") or "ON"
				else
					status = "ON"
				end
			end
			return string.format("%s — %s", def.label or id, status):gsub("^%s+", "")
		end, { textSize = 12 })
	end

	api.section(parent, "AI PLANNER", nextOrder())
	api.value(parent, nextOrder(), "", function()
		local plan = AiBrain.plan
		if not plan or #plan == 0 then return "AI: chưa có kế hoạch" end
		local parts = {}
		for index = 1, math.min(3, #plan) do
			table.insert(parts, string.format("%s(%d)", plan[index].name, plan[index].score))
		end
		return "AI: " .. table.concat(parts, " > ")
	end, { textSize = 12 })

	return nil
end

----------------------------------------------------------------------
-- 2. KAITUN
----------------------------------------------------------------------
Tabs.builders.Kaitun = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "AUTO KAITUN", n())
	api.toggle(parent, n(), "Bật Kaitun", "kaitun.enabled", { moduleId = "kaitun", default = true, tooltip = "Lõi tự động cày" })
	api.toggle(parent, n(), "Tự lên cấp (Auto Level)", "kaitun.autoLevel", { tooltip = "Đánh quái để lên cấp" })
	api.toggle(parent, n(), "Tự nhận nhiệm vụ (Auto Quest)", "kaitun.autoQuest", { default = true })
	api.toggle(parent, n(), "Tự chuyển Sea", "kaitun.autoSea", { default = true, tooltip = "Sea 1 → 2 → 3 khi đủ cấp" })
	api.toggle(parent, n(), "Tự tiếp tục sau hồi sinh", "kaitun.resumeAfterRespawn", { default = true })
	api.toggle(parent, n(), "Tự lưu tiến trình", "kaitun.saveProgress", { default = true })

	api.section(parent, "MỐC CẤP ĐỘ", n())
	api.slider(parent, n(), "Mốc Sea 2", "kaitun.sea2Level", 100, 2000, 50)
	api.slider(parent, n(), "Mốc Sea 3", "kaitun.sea3Level", 700, 2600, 50)
	api.slider(parent, n(), "Level tối đa muốn cày", "kaitun.levelCap", 100, 2600, 50)

	api.section(parent, "ĐIỀU KHIỂN NHANH", n())
	api.button(parent, n(), "Nhận nhiệm vụ ngay", function()
		local entry = AutoLevel.pickQuest()
		if entry then
			AutoLevel.startQuest(entry)
		else
			Logger.warn("Kaitun", "Không có nhiệm vụ phù hợp cấp/sea hiện tại.")
		end
	end, { description = "Thử nhận quest tốt nhất ngay lập tức" })

	api.button(parent, n(), "Lưu tiến trình", function()
		AutoLevel.saveProgress(true)
		Logger.success("Kaitun", "Đã lưu tiến trình.")
	end, { description = "Ghi cấp / sea / quest vào file cấu hình", width = 110 })

	api.value(parent, n(), "Trạng thái Kaitun", function() return AutoLevel.getStatus() end)
	api.value(parent, n(), "Quest đang chọn", function()
		local entry = AutoLevel.currentQuestEntry
		if not entry then return "—" end
		return string.format("%s (Lv %d, Sea %d)", tostring(entry.quest), entry.level, entry.sea)
	end)
	api.value(parent, n(), "Thống kê", function()
		return string.format("Quest xong: %d | Quái: %d | Lần thử nhận quest: %d",
			QuestTracker.completedCount or 0, QuestTracker.totalKillsSeen or 0, AutoLevel.questAttempts or 0)
	end)
	return nil
end

----------------------------------------------------------------------
-- 3. AUTO FARM
----------------------------------------------------------------------
Tabs.builders.AutoFarm = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "BÁN KÍNH & TỐC ĐỘ", n())
	api.toggle(parent, n(), "Ưu tiên quái nhiệm vụ", "farm.preferQuestMobs", { default = true })
	api.slider(parent, n(), "Bán kính quét", "farm.radius", 60, 600, 20)
	api.slider(parent, n(), "Tầm đánh", "farm.attackRange", 6, 40, 1)
	api.slider(parent, n(), "Tầm đuổi", "farm.chaseRange", 15, 120, 5)
	api.slider(parent, n(), "Tốc độ đi bộ", "farm.walkSpeed", 10, 32, 1, {
		onChanged = function(value)
			pcall(function()
				local humanoid = State.getHumanoid()
				if humanoid then humanoid.WalkSpeed = value end
			end)
		end,
	})
	api.slider(parent, n(), "Chu kỳ farm", "farm.tickInterval", 0.1, 1.0, 0.05, { format = "%.2fs" })

	api.section(parent, "TRẠNG THÁI", n())
	api.value(parent, n(), "Hoạt động", function()
		local status, target = AutoFarm.getStatus()
		return string.format("%s → %s", tostring(status), tostring(target))
	end)
	api.value(parent, n(), "Vị trí người chơi", function()
		local position = State.getCharacterPosition()
		if not position then return "—" end
		return string.format("%.0f, %.0f, %.0f", position.X, position.Y, position.Z)
	end)

	api.section(parent, "LỆNH NHANH", n())
	api.button(parent, n(), "Đánh quái gần nhất", function()
		local target = AutoFarm.acquireTarget()
		if target then
			Combat.setTarget(target)
			Logger.info("AutoFarm", "Mục tiêu: " .. target.Name)
		else
			Logger.warn("AutoFarm", "Không tìm thấy quái trong bán kính.")
		end
	end, { description = "Chọn mục tiêu thủ công" })
	return nil
end

----------------------------------------------------------------------
-- 4. COMBAT
----------------------------------------------------------------------
Tabs.builders.Combat = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "CHIẾN ĐẤU", n())
	api.toggle(parent, n(), "Auto Combat", "combat.autoCombat", { moduleId = "combat", default = true })
	api.toggle(parent, n(), "Auto Haki (Buso/Ken)", "combat.autoHaki", { default = true })
	api.toggle(parent, n(), "Tự trang bị vũ khí tốt nhất", "combat.autoEquip", { default = true })
	api.toggle(parent, n(), "Auto Skill / Combo", "combat.autoSkill", { default = true })
	api.toggle(parent, n(), "Tự hồi máu", "combat.autoHeal", { default = true })
	api.toggle(parent, n(), "Rút lui khi máu thấp", "combat.retreatWhenLow", { default = true })

	api.section(parent, "THÔNG SỐ AN TOÀN", n())
	api.slider(parent, n(), "Ngưỡng hồi máu (%)", "combat.healThreshold", 10, 90, 5)
	api.slider(parent, n(), "Tốc độ đánh (giây)", "combat.attackInterval", 10, 60, 2, { format = "%.2fs" })
	api.slider(parent, n(), "Cooldown skill (giây)", "combat.skillCooldown", 15, 120, 5, { format = "%.2fs" })

	api.section(parent, "CHIẾN THUẬT", n())
	api.dropdown(parent, n(), "Chiến thuật mặc định", "combat.tactics.default", {
		{ value = "balanced", label = "Cân bằng" },
		{ value = "burst", label = "Bùng nổ" },
		{ value = "evasive", label = "Né tránh" },
	}, { default = "balanced" })
	api.dropdown(parent, n(), "Chiến thuật với Boss", "combat.tactics.boss", {
		{ value = "burst", label = "Bùng nổ" },
		{ value = "balanced", label = "Cân bằng" },
		{ value = "evasive", label = "Né tránh" },
	}, { default = "burst" })
	api.dropdown(parent, n(), "Chiến thuật với người chơi", "combat.tactics.player", {
		{ value = "evasive", label = "Né tránh" },
		{ value = "balanced", label = "Cân bằng" },
	}, { default = "evasive" })

	api.section(parent, "TRẠNG THÁI", n())
	api.value(parent, n(), "Mục tiêu", function()
		local info = Combat.detectionSummary()
		return string.format("%s (%s)", info.targetName, info.targetKind)
	end)
	api.value(parent, n(), "Kỹ năng", function()
		local info = Combat.detectionSummary()
		return string.format("Đánh: %d | Skill: %d | Né: %d | Hồi máu: %d",
			info.stats.attacks, info.stats.skills, info.stats.dodges, info.stats.heals)
	end)
	api.value(parent, n(), "Cầu nối phím", function()
		local info = Combat.detectionSummary()
		if info.inputMode == "none" then return "Không có — dùng đánh thường (Activate)" end
		return info.inputMode
	end)
	return nil
end

----------------------------------------------------------------------
-- 5. BOSS HUNTER
----------------------------------------------------------------------
Tabs.builders.BossHunter = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "CÀI ĐẶT SĂN BOSS", n())
	api.toggle(parent, n(), "Bật Boss Hunter", "boss.enabled", { moduleId = "boss", default = true })
	api.toggle(parent, n(), "Ưu tiên Boss thiếu vật phẩm", "boss.priorityMissingItems", { default = true })
	api.toggle(parent, n(), "Săn lại khi thất bại", "boss.retryOnFail", { default = true })
	api.slider(parent, n(), "Chu kỳ quét (giây)", "boss.scanInterval", 1, 10, 1)

	api.section(parent, "ĐIỀU KHIỂN", n())
	api.button(parent, n(), "Quét Boss ngay", function()
		local list = BossHunter.scanBosses()
		Logger.info("BossHunter", string.format("Tìm thấy %d Boss ở Sea %d.", #list, State.values.sea or 1))
	end, { description = "Quét workspace theo danh sách Boss" })

	api.value(parent, n(), "Trạng thái", function() return BossHunter.getStatus() end)
	api.value(parent, n(), "Tổng Boss đã hạ", function() return tostring(BossHunter.totalKills or 0) end)

	api.section(parent, "DANH SÁCH BOSS (THEO SEA HIỆN TẠI)", n())
	local sea = State.values.sea or 1
	local bosses = EnemyDatabase.bossesForSea(sea)
	if #bosses == 0 then
		api.note(parent, "Chưa có dữ liệu Boss cho Sea này.", n())
	else
		for _, boss in ipairs(bosses) do
			api.value(parent, n(), "", function()
				local killed = BossHunter.killed[boss.name]
				local missing = BossHunter.isMissingDrop(boss)
				local dropText = (boss.drops and #boss.drops > 0) and table.concat(boss.drops, ", ") or "—"
				return string.format("%s  Lv%d  %s | %s%s", boss.name, boss.level,
					killed and "✔ đã hạ" or "○ chưa",
					dropText,
					missing and " | thiếu đồ" or "")
			end, { textSize = 12 })
		end
	end

	api.section(parent, "THỐNG KÊ PHẦN THƯỞNG", n())
	api.value(parent, n(), "", function()
		local lines = {}
		for name, info in pairs(BossHunter.rewards) do
			table.insert(lines, string.format("%s: %d lần", name, info.kills or 0))
		end
		if #lines == 0 then return "Chưa có dữ liệu." end
		return table.concat(lines, " • ")
	end, { textSize = 12 })
	return nil
end

----------------------------------------------------------------------
-- 6. ITEM COLLECTOR
----------------------------------------------------------------------
Tabs.builders.ItemCollector = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "CÀI ĐẶT THU THẬP", n())
	api.toggle(parent, n(), "Bật thu thập Item", "items.autoCollect", { moduleId = "collector", default = true })
	api.toggle(parent, n(), "Thu thập mọi vật phẩm", "items.collectAll", { default = true })
	api.toggle(parent, n(), "Cảnh báo Inventory gần đầy", "items.alertFull", { default = true })
	api.slider(parent, n(), "Bán kính thu thập", "items.collectRadius", 30, 400, 10)
	api.slider(parent, n(), "Giới hạn ô đồ", "items.inventoryLimit", 50, 400, 10)

	api.section(parent, "TRẠNG THÁI", n())
	api.value(parent, n(), "Hoạt động", function()
		local status, name = ItemCollector.getStatus()
		return string.format("%s → %s", tostring(status), tostring(name))
	end)
	api.value(parent, n(), "Đã nhặt", function()
		return string.format("%d vật phẩm", ItemCollector.totalPicked or 0)
	end)

	api.progress(parent, n(), "Checklist 100%", function()
		local check = ItemCollector.fullChecklist()
		return check.percent / 100, string.format("%d/%d", check.owned, check.total)
	end)

	api.section(parent, "THEO DANH MỤC", n())
	for _, categoryName in ipairs(ItemDatabase.allCategories()) do
		local label = ItemDatabase.CATEGORIES[categoryName].label
		api.progress(parent, n(), label, function()
			local check = ItemCollector.fullChecklist()
			for _, category in ipairs(check.categories) do
				if category.category == categoryName then
					return category.percent / 100, string.format("%d/%d", category.countOwned, category.total)
				end
			end
			return 0, "0"
		end)
	end

	api.section(parent, "CÒN THIẾU", n())
	api.value(parent, n(), "", function()
		local missing = ItemCollector.missingItems()
		if #missing == 0 then return "Đã sưu tập đủ danh sách!" end
		return table.concat(missing, ", ")
	end, { height = 60, textSize = 12, rich = false })
	return nil
end

----------------------------------------------------------------------
-- 7. SHOP
----------------------------------------------------------------------
Tabs.builders.Shop = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "TỰ ĐỘNG MUA", n())
	api.toggle(parent, n(), "Bật Shop", "shop.enabled", { moduleId = "shop", default = false })
	api.toggle(parent, n(), "Tự mua Fighting Style", "shop.autoFightingStyle", { default = true })
	api.toggle(parent, n(), "Tự mua vũ khí", "shop.autoWeapon", { default = false })
	api.toggle(parent, n(), "Tự mua vật phẩm", "shop.autoItem", { default = false })
	api.toggle(parent, n(), "Tự mua trái cây", "shop.autoFruit", { default = false })
	api.toggle(parent, n(), "Xác nhận trước khi mua", "shop.confirmBeforeBuy", { default = true, tooltip = "Bật: chỉ gợi ý, bạn bấm xác nhận mới mua" })
	api.slider(parent, n(), "Dự trữ Beli tối thiểu", "shop.reserveBeli", 0, 2000000, 50000)

	api.section(parent, "TÀI NGUYÊN", n())
	api.value(parent, n(), "Beli", function() return Util.formatNumber(State.values.beli or 0) end)
	api.value(parent, n(), "Fragments", function()
		return State.values.fragments ~= nil and Util.formatNumber(State.values.fragments) or "—"
	end)

	api.section(parent, "GỢI Ý MUA", n())
	api.button(parent, n(), "Kiểm tra gợi ý", function()
		Shop.check()
		Logger.info("Shop", string.format("Có %d món phù hợp.", #Shop.pending))
	end)
	api.button(parent, n(), "Xác nhận mua món đầu", function()
		if #Shop.pending == 0 then
			Logger.warn("Shop", "Danh sách chờ trống.")
			return
		end
		local candidate = Shop.pending[1]
		if candidate and candidate.entry then
			Logger.info("Shop", "Đang thử mua: " .. candidate.entry.name)
			Shop.confirmPending()
		end
	end, { description = "Mua món đầu tiên trong danh sách chờ" })
	api.button(parent, n(), "Xoá danh sách chờ", function()
		Shop.clearPending()
	end, { color = Color3.fromRGB(90, 70, 110) })

	api.value(parent, n(), "", function()
		if #Shop.pending == 0 then return "Không có món chờ xác nhận." end
		local parts = {}
		for index = 1, math.min(5, #Shop.pending) do
			local item = Shop.pending[index].entry
			table.insert(parts, string.format("%s (%s Beli)", item.name, Util.formatNumber(item.price or 0)))
		end
		return "Chờ mua: " .. table.concat(parts, ", ")
	end, { height = 50, textSize = 12 })
	return nil
end

----------------------------------------------------------------------
-- 8. FIGHTING STYLE
----------------------------------------------------------------------
Tabs.builders.FightingStyle = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "FIGHTING STYLE", n())
	api.toggle(parent, n(), "Tự mua Fighting Style", "shop.autoFightingStyle", { default = true })

	api.progress(parent, n(), "Bộ sưu tập Fighting Style", function()
		local owned = Inventory.ownedNames()
		local total = #ShopDatabase.FIGHTING_STYLES
		local count = 0
		for _, style in ipairs(ShopDatabase.FIGHTING_STYLES) do
			if owned[string.lower(style.name)] then count = count + 1 end
		end
		return count / math.max(total, 1), string.format("%d/%d", count, total)
	end)

	for _, style in ipairs(ShopDatabase.FIGHTING_STYLES) do
		api.value(parent, n(), "", function()
			local owned = Inventory.has(style.name)
			return string.format("%s  %s  |  %s Beli  |  %s",
				style.name,
				owned and "✔" or "✘",
				Util.formatNumber(style.price or 0),
				owned and "đã sở hữu" or "còn thiếu")
		end, { textSize = 12 })
	end

	api.section(parent, "GHI CHÚ", n())
	api.note(parent, "Giá và tên NPC là bảng cấu hình (ShopDatabase). Game đổi giá thì sửa ở đó. Shop chỉ mua khi đủ Beli và chưa sở hữu.", n())
	return nil
end

----------------------------------------------------------------------
-- 9. RACE V4
----------------------------------------------------------------------
Tabs.builders.RaceV4 = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "RACE HIỆN TẠI", n())
	api.value(parent, n(), "Race", function() return tostring(State.values.race or "?") end)
	api.value(parent, n(), "Cấp", function() return tostring(State.values.level or 0) end)
	api.value(parent, n(), "Fragments", function()
		return State.values.fragments ~= nil and tostring(State.values.fragments) or "—"
	end)

	api.section(parent, "MỐC ĐÃ MỞ (đánh dấu thủ công)", n())
	api.toggle(parent, n(), "Đã mở Race V2", "race.raceV2", { default = false })
	api.toggle(parent, n(), "Đã mở Race V3", "race.raceV3", { default = false })
	api.slider(parent, n(), "Số Gear đã có", "race.gears", 0, 3, 1)
	api.toggle(parent, n(), "Tự thử nhiệm vụ Race", "race.autoQuest", { default = false })

	api.section(parent, "ĐIỀU KIỆN V2 / V3 / V4", n())
	for _, trial in ipairs(RaceDatabase.TRIALS) do
		api.value(parent, n(), "", function()
			local progress = RaceMaster.refresh()
			for _, item in ipairs(progress) do
				if item.version == trial.version then
					local missing = {}
					for _, requirement in ipairs(item.requirements) do
						if not requirement.done then
							table.insert(missing, string.format("%s (hiện %s/%s)", requirement.label, tostring(requirement.current), tostring(requirement.target)))
						end
					end
					if #missing == 0 then
						return string.format("%s — ĐỦ ĐIỀU KIỆN (%d%%)", trial.version, item.percent)
					end
					return string.format("%s (%d%%) — thiếu: %s", trial.version, item.percent, table.concat(missing, "; "))
				end
			end
			return trial.version .. " — ?"
		end, { height = 44, textSize = 12 })
	end

	api.section(parent, "HƯỚNG DẪN", n())
	for _, trial in ipairs(RaceDatabase.TRIALS) do
		api.note(parent, trial.version .. ": " .. table.concat(trial.steps, " "), n())
	end
	return nil
end

----------------------------------------------------------------------
-- 10. FRUIT MASTERY
----------------------------------------------------------------------
Tabs.builders.FruitMastery = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "TRÁI CÂY", n())
	api.value(parent, n(), "Trái đang dùng", function()
		local info = FruitMaster.summary()
		return string.format("%s  |  Thức tỉnh: %s  |  Mastery: %s",
			tostring(info.current), info.awakened and "có" or "chưa",
			tostring(info.mastery or "—"))
	end)
	api.value(parent, n(), "Đề xuất theo cấp", function()
		local suggestion = FruitMaster.summary().suggestion
		return suggestion and (suggestion.name .. " — " .. suggestion.reason) or "—"
	end)
	api.value(parent, n(), "Trái đang sở hữu", function()
		local info = FruitMaster.summary()
		if #info.owned == 0 then return "—" end
		return table.concat(info.owned, ", ")
	end, { height = 50, textSize = 12 })

	api.section(parent, "AUTO MASTERY", n())
	api.toggle(parent, n(), "Bật luyện Mastery", "mastery.enabled", { moduleId = "mastery", default = false })
	api.toggle(parent, n(), "Melee Mastery", "mastery.melee", { default = false })
	api.toggle(parent, n(), "Sword Mastery", "mastery.sword", { default = false })
	api.toggle(parent, n(), "Gun Mastery", "mastery.gun", { default = false })
	api.toggle(parent, n(), "Fruit Mastery", "mastery.fruit", { default = false })
	api.slider(parent, n(), "Mốc mastery đổi loại", "mastery.target", 50, 600, 25)

	api.value(parent, n(), "Trạng thái mastery", function()
		local info = Mastery.summary()
		return string.format("%s | vũ khí: %s | %d/%d",
			tostring(info.activeType or "—"), tostring(info.tool or "—"),
			tonumber(info.value) or 0, tonumber(info.target) or 0)
	end)

	api.section(parent, "GHI CHÚ AN TOÀN", n())
	api.note(parent, "Không tự giao dịch, không bán, không gửi trái. Mọi thao tác mất trái đều phải do bạn tự làm.", n())
	return nil
end

----------------------------------------------------------------------
-- 11. INVENTORY
----------------------------------------------------------------------
Tabs.builders.Inventory = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "TÚI ĐỒ", n())
	api.button(parent, n(), "Quét lại túi đồ", function()
		Inventory.scan(true)
		Logger.info("Inventory", "Đã quét lại túi đồ.")
	end, { description = "Cập nhật danh sách vật phẩm ngay" })

	api.value(parent, n(), "Tổng vật phẩm", function()
		local summary = Inventory.summary()
		return string.format("%d món", summary.total)
	end)

	api.progress(parent, n(), "Độ đầy túi đồ", function()
		local total = #Inventory.items
		local limit = Config.get("items.inventoryLimit", 200)
		return math.clamp(total / math.max(limit, 1), 0, 1), string.format("%d/%d", total, limit)
	end)

	api.section(parent, "PHÂN LOẠI", n())
	for _, categoryName in ipairs(ItemDatabase.allCategories()) do
		api.value(parent, n(), "", function()
			local summary = Inventory.summary()
			local count = summary.byCategory[categoryName] or 0
			return string.format("%s: %d", ItemDatabase.CATEGORIES[categoryName].label, count)
		end, { textSize = 12 })
	end

	api.section(parent, "VẬT PHẨM HIẾM", n())
	api.value(parent, n(), "", function()
		local rare = Inventory.rareItems()
		if #rare == 0 then return "Chưa có vật phẩm hiếm nào." end
		local names = {}
		for index = 1, math.min(20, #rare) do table.insert(names, rare[index].name) end
		return table.concat(names, ", ")
	end, { height = 50, textSize = 12 })

	api.section(parent, "CẢNH BÁO", n())
	api.note(parent, "Bán / vứt / trao đổi vật phẩm có thể làm mất đồ. Các hành động này không được module nào tự động thực hiện.", n())
	return nil
end

----------------------------------------------------------------------
-- 12. QUEST
----------------------------------------------------------------------
Tabs.builders.Quest = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "NHIỆM VỤ HIỆN TẠI", n())
	api.value(parent, n(), "Tên nhiệm vụ", function()
		local quest = QuestTracker.summary()
		return tostring(quest.title)
	end)
	api.value(parent, n(), "Quái mục tiêu", function()
		return tostring(QuestTracker.summary().mob)
	end)
	api.progress(parent, n(), "Tiến độ nhiệm vụ", function()
		local quest = QuestTracker.summary()
		return quest.percent / 100, string.format("%d%%", quest.percent)
	end)

	api.section(parent, "THỐNG KÊ", n())
	api.value(parent, n(), "Nhiệm vụ hoàn thành", function()
		return tostring(QuestTracker.completedCount or 0)
	end)
	api.value(parent, n(), "Quái đã hạ (phiên)", function()
		return tostring(QuestTracker.totalKillsSeen or 0)
	end)

	api.section(parent, "THÀNH TỰU", n())
	for _, achievement in ipairs(QuestTracker.achievementList()) do
		api.value(parent, n(), "", function()
			for _, item in ipairs(QuestTracker.achievementList()) do
				if item.label == achievement.label then
					return (item.unlocked and "✔ " or "○ ") .. item.label
				end
			end
			return achievement.label
		end, { textSize = 12 })
	end

	api.section(parent, "LỊCH SỬ NHIỆM VỤ", n())
	api.value(parent, n(), "", function()
		if #QuestTracker.completed == 0 then return "Chưa có nhiệm vụ nào được ghi nhận." end
		local lines = {}
		for index = #QuestTracker.completed, math.max(1, #QuestTracker.completed - 5), -1 do
			local entry = QuestTracker.completed[index]
			table.insert(lines, string.format("%s (%s)", entry.title, os.date("%H:%M", entry.at)))
		end
		return table.concat(lines, "\n")
	end, { height = 80, textSize = 12 })

	api.button(parent, n(), "Làm mới nhiệm vụ", function()
		QuestTracker.refresh()
		Logger.info("Quest", "Đã làm mới nhiệm vụ.")
	end)
	return nil
end

----------------------------------------------------------------------
-- 13. SETTINGS
----------------------------------------------------------------------
Tabs.builders.Settings = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "CẤU HÌNH", n())
	api.button(parent, n(), "Lưu cấu hình", function()
		Config.save()
		Logger.success("Settings", "Đã lưu cấu hình.")
	end)
	api.button(parent, n(), "Tải lại cấu hình", function()
		Config.load()
		Logger.info("Settings", "Đã tải lại cấu hình từ file.")
	end, { description = "Đọc lại file cấu hình" })
	api.button(parent, n(), "Reset cài đặt", function()
		Config.reset()
		Config.save()
		Logger.warn("Settings", "Đã reset cấu hình về mặc định.")
	end, { danger = true, description = "Xoá cấu hình hiện tại về mặc định" })

	api.section(parent, "GIAO DIỆN", n())
	api.dropdown(parent, n(), "Theme", "general.theme", {
		{ value = "crimson", label = "Crimson (đỏ)" },
		{ value = "violet", label = "Violet (tím)" },
		{ value = "gold", label = "Gold (vàng)" },
	}, { default = "crimson", onChanged = function(value)
		Config.set("general.theme", value)
		local ok, App = pcall(function() return __req("GUI.App") end)
		if ok and App then App.build() end
	end })
	api.slider(parent, n(), "Tỉ lệ giao diện", "gui.scale", 0.6, 1.4, 0.05, { format = "%.2f" })
	api.toggle(parent, n(), "Âm thanh thông báo", "general.soundNotify", { default = true })
	api.toggle(parent, n(), "Hiển thị FPS", "gui.showFps", { default = true })
	api.toggle(parent, n(), "Hiển thị Ping", "gui.showPing", { default = true })

	api.section(parent, "HIỆU NĂNG", n())
	api.value(parent, n(), "FPS", function() return tostring(Dashboard.fps or 0) end)
	api.value(parent, n(), "Ping", function()
		return Dashboard.ping and (tostring(Dashboard.ping) .. " ms") or "—"
	end)
	api.value(parent, n(), "Auto Reconnect", function()
		return "Không hỗ trợ trên nền tảng này (chỉ bật khi nền tảng hỗ trợ)"
	end, { textSize = 12 })

	api.section(parent, "PHÍM TẮT", n())
	api.note(parent, "RightControl: ẩn / hiện giao diện", n())
	api.note(parent, "RightShift: Emergency Stop", n())

	api.section(parent, "EMERGENCY", n())
	api.button(parent, n(), "EMERGENCY STOP", function()
		ModuleManager.emergencyStop("nút trong Settings")
	end, { danger = true, description = "Dừng toàn bộ module ngay lập tức" })

	api.button(parent, n(), "Xuất cấu hình ra Console", function()
		local text = Config.export()
		Logger.info("Settings", "Cấu hình: " .. tostring(text))
	end, { description = "Ghi JSON cấu hình vào log" })
	return nil
end

----------------------------------------------------------------------
-- 14. CONSOLE
----------------------------------------------------------------------
Tabs.builders.Console = function(api, parent)
	local o = 0
	local function n() o = o + 1 return o end

	api.section(parent, "NHẬT KÝ HỆ THỐNG", n())
	api.button(parent, n(), "Xoá log", function()
		Logger.clear()
	end, { color = Color3.fromRGB(90, 70, 110) })
	api.button(parent, n(), "Xuất log", function()
		Logger.info("Console", Logger.export(100))
	end, { description = "Ghi log gần nhất ra bảng log" })

	local box = api.note(parent, "", n())
	box.Size = UDim2.new(1, -16, 0, 340)
	box.Parent.Size = UDim2.new(1, 0, 0, 360)
	box.TextWrapped = true
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.TextXAlignment = Enum.TextXAlignment.Left

	local function refresh()
		local lines = Logger.export(60)
		local query = string.lower(api.getSearch and api.getSearch() or "")
		if query ~= "" then
			local filtered = {}
			for line in string.gmatch(lines, "[^\n]+") do
				if string.find(string.lower(line), query, 1, true) then
					table.insert(filtered, line)
				end
			end
			lines = table.concat(filtered, "\n")
		end
		if lines == "" then lines = "(chưa có log)" end
		box.Text = lines
	end
	refresh()
	return refresh
end

return Tabs

end)

-- ============ GUI/Theme.lua ============
__define("GUI.Theme", function()
--[[
	Theme.lua
	Bộ màu + tiện ích tạo hiệu ứng giao diện:
	  - Dark mode, tông đỏ / tím / đen / vàng
	  - Gradient, glow (UIStroke), bo góc (UICorner), viền
	  - 3 theme: crimson (mặc định), violet, gold
]]

local Theme = {}

Theme.PALETTES = {
	crimson = {
		background = Color3.fromRGB(12, 8, 16),
		panel = Color3.fromRGB(20, 14, 26),
		panelAlt = Color3.fromRGB(28, 18, 38),
		row = Color3.fromRGB(24, 16, 32),
		accent = Color3.fromRGB(230, 32, 72),      -- đỏ
		accent2 = Color3.fromRGB(146, 68, 255),    -- tím
		gold = Color3.fromRGB(255, 199, 64),       -- vàng
		text = Color3.fromRGB(240, 234, 246),
		dim = Color3.fromRGB(160, 148, 176),
		success = Color3.fromRGB(64, 214, 128),
		warn = Color3.fromRGB(255, 170, 40),
		danger = Color3.fromRGB(255, 60, 80),
		border = Color3.fromRGB(70, 44, 96),
	},
	violet = {
		background = Color3.fromRGB(10, 8, 20),
		panel = Color3.fromRGB(18, 14, 34),
		panelAlt = Color3.fromRGB(26, 20, 48),
		row = Color3.fromRGB(22, 16, 40),
		accent = Color3.fromRGB(160, 76, 255),
		accent2 = Color3.fromRGB(230, 40, 90),
		gold = Color3.fromRGB(255, 211, 90),
		text = Color3.fromRGB(236, 232, 250),
		dim = Color3.fromRGB(150, 142, 178),
		success = Color3.fromRGB(64, 214, 128),
		warn = Color3.fromRGB(255, 170, 40),
		danger = Color3.fromRGB(255, 60, 80),
		border = Color3.fromRGB(72, 50, 120),
	},
	gold = {
		background = Color3.fromRGB(14, 10, 6),
		panel = Color3.fromRGB(24, 18, 10),
		panelAlt = Color3.fromRGB(36, 26, 14),
		row = Color3.fromRGB(30, 22, 12),
		accent = Color3.fromRGB(255, 184, 48),
		accent2 = Color3.fromRGB(230, 40, 60),
		gold = Color3.fromRGB(255, 224, 130),
		text = Color3.fromRGB(246, 240, 228),
		dim = Color3.fromRGB(170, 158, 136),
		success = Color3.fromRGB(64, 214, 128),
		warn = Color3.fromRGB(255, 170, 40),
		danger = Color3.fromRGB(255, 60, 80),
		border = Color3.fromRGB(96, 72, 28),
	},
}

Theme.current = "crimson"
Theme.colors = Theme.PALETTES.crimson

function Theme.set(name)
	if Theme.PALETTES[name] then
		Theme.current = name
		Theme.colors = Theme.PALETTES[name]
		return true
	end
	return false
end

function Theme.C(name)
	return Theme.colors[name] or Theme.colors.text
end

function Theme.corner(instance, radius)
	local existing = instance:FindFirstChildOfClass("UICorner")
	if existing then existing:Destroy() end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = instance
	return corner
end

function Theme.stroke(instance, color, thickness, transparency)
	local existing = instance:FindFirstChildOfClass("UIStroke")
	if existing then existing:Destroy() end
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.colors.border
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.2
	stroke.Parent = instance
	return stroke
end

-- Vẽ glow bằng UIStroke + gradient
function Theme.glow(instance, color)
	local stroke = Theme.stroke(instance, color or Theme.colors.accent, 1.5, 0.35)
	local gradient = instance:FindFirstChildOfClass("UIGradient")
	if gradient then
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.colors.accent),
			ColorSequenceKeypoint.new(0.5, Theme.colors.accent2),
			ColorSequenceKeypoint.new(1, Theme.colors.gold),
		})
		gradient.Rotation = 45
	end
	return stroke
end

function Theme.gradient(instance, startColor, midColor, endColor, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, startColor or Theme.colors.accent),
		ColorSequenceKeypoint.new(0.5, midColor or Theme.colors.panelAlt),
		ColorSequenceKeypoint.new(1, endColor or Theme.colors.background),
	})
	gradient.Rotation = rotation or 90
	gradient.Parent = instance
	return gradient
end

function Theme.padding(instance, top, right, bottom, left)
	local existing = instance:FindFirstChildOfClass("UIPadding")
	if existing then existing:Destroy() end
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, top or 0)
	padding.PaddingRight = UDim.new(0, right or 0)
	padding.PaddingBottom = UDim.new(0, bottom or 0)
	padding.PaddingLeft = UDim.new(0, left or 0)
	padding.Parent = instance
	return padding
end

function Theme.list(instance, horizontal, padding, align)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 6)
	layout.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.Parent = instance
	return layout
end

return Theme

end)

-- ============ GUI/Widgets.lua ============
__define("GUI.Widgets", function()
--[[
	Widgets.lua
	Bộ tạo control GUI dùng chung cho 14 tab:
	  label / button / toggle / slider / progress / dropdown / input / tooltip / section
	Mọi control trả về bảng có .instance và các hàm cập nhật (set, setText, setValue...).
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Theme = __req("GUI.Theme")

local Widgets = {}

Widgets.tooltipRoot = nil
Widgets.tooltipLabel = nil

function Widgets.setTooltipRoot(root)
	Widgets.tooltipRoot = root
	local label = root:FindFirstChild("TooltipLabel")
	if label then Widgets.tooltipLabel = label end
end

function Widgets.attachTooltip(element, text)
	if not text or not Widgets.tooltipRoot then return end
	element.MouseEnter:Connect(function()
		if Widgets.tooltipLabel then
			Widgets.tooltipLabel.Text = text
			Widgets.tooltipLabel.Visible = true
			local pos = element.AbsolutePosition
			Widgets.tooltipLabel.Position = UDim2.new(0, pos.X + 12, 0, pos.Y + 28)
		end
	end)
	element.MouseLeave:Connect(function()
		if Widgets.tooltipLabel then
			Widgets.tooltipLabel.Visible = false
		end
	end)
end

function Widgets.frame(props)
	local frame = Instance.new("Frame")
	frame.Name = props.name or "Frame"
	frame.Size = props.size or UDim2.new(1, 0, 0, 36)
	frame.Position = props.position or UDim2.new(0, 0, 0, 0)
	frame.BackgroundColor3 = props.color or Theme.C("row")
	frame.BackgroundTransparency = props.transparency or 0
	frame.BorderSizePixel = 0
	frame.Visible = props.visible ~= false
	if props.layoutOrder then frame.LayoutOrder = props.layoutOrder end
	if props.clipsDescendants ~= nil then frame.ClipsDescendants = props.clipsDescendants end
	if props.parent then frame.Parent = props.parent end
	if props.corner then Theme.corner(frame, props.corner) end
	if props.stroke then Theme.stroke(frame, props.strokeColor, props.strokeThickness) end
	return frame
end

function Widgets.label(props)
	local label = Instance.new("TextLabel")
	label.Name = props.name or "Label"
	label.Text = props.text or ""
	label.Size = props.size or UDim2.new(1, 0, 1, 0)
	label.Position = props.position or UDim2.new(0, 0, 0, 0)
	label.BackgroundTransparency = props.background == true and 0 or 1
	label.BackgroundColor3 = props.color or Theme.C("row")
	label.Font = props.font or Enum.Font.GothamMedium
	label.TextSize = props.textSize or 13
	label.TextColor3 = props.textColor or Theme.C("text")
	label.TextXAlignment = props.align or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextWrapped = props.wrapped == true
	label.RichText = props.rich == true
	label.Visible = props.visible ~= false
	if props.layoutOrder then label.LayoutOrder = props.layoutOrder end
	if props.parent then label.Parent = props.parent end
	return label
end

function Widgets.section(parent, title, order)
	local frame = Widgets.frame({
		name = "Section",
		parent = parent,
		size = UDim2.new(1, 0, 0, 28),
		color = Theme.C("panelAlt"),
		corner = 6,
		layoutOrder = order,
	})
	Theme.padding(frame, 0, 8, 0, 10)
	local label = Widgets.label({
		parent = frame,
		text = title,
		size = UDim2.new(1, 0, 1, 0),
		textColor = Theme.C("gold"),
		textSize = 13,
		font = Enum.Font.GothamBold,
	})
	return frame, label
end

function Widgets.button(props)
	local button = Instance.new("TextButton")
	button.Name = props.name or "Button"
	button.Size = props.size or UDim2.new(0, 120, 0, 30)
	button.Position = props.position or UDim2.new(0, 0, 0, 0)
	button.BackgroundColor3 = props.color or Theme.C("accent")
	button.BackgroundTransparency = props.transparency or 0
	button.BorderSizePixel = 0
	button.Text = props.text or "Button"
	button.Font = Enum.Font.GothamBold
	button.TextSize = props.textSize or 13
	button.TextColor3 = props.textColor or Color3.fromRGB(255, 255, 255)
	button.AutoButtonColor = false
	button.Visible = props.visible ~= false
	button.Parent = props.parent
	if props.layoutOrder then button.LayoutOrder = props.layoutOrder end
	Theme.corner(button, props.corner or 6)
	if props.glow then Theme.glow(button, props.glowColor) end
	if props.stroke then Theme.stroke(button, props.strokeColor) end

	local baseColor = button.BackgroundColor3
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = baseColor:Lerp(Color3.new(1, 1, 1), 0.18) }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = baseColor }):Play()
	end)

	if type(props.onClick) == "function" then
		button.Activated:Connect(function()
			local ok, err = pcall(props.onClick)
			if not ok then
				warn("[KaitunGUI] Nút lỗi: " .. tostring(err))
			end
		end)
	end

	if props.tooltip then Widgets.attachTooltip(button, props.tooltip) end
	return button
end

-- Nút gạt bật/tắt: trả về { instance, set(value) }
function Widgets.toggle(props)
	local width = props.width or 46
	local button = Instance.new("TextButton")
	button.Name = "Toggle"
	button.Size = UDim2.new(0, width, 0, 22)
	button.Position = props.position or UDim2.new(1, -width - 8, 0.5, -11)
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = props.position or UDim2.new(1, -width - 8, 0.5, 0)
	button.BackgroundColor3 = Theme.C("panelAlt")
	button.BorderSizePixel = 0
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = props.parent
	Theme.corner(button, 11)
	Theme.stroke(button, Theme.C("border"), 1, 0.3)

	local knob = Widgets.frame({
		parent = button,
		name = "Knob",
		size = UDim2.new(0, 18, 0, 18),
		color = Color3.fromRGB(230, 230, 235),
		corner = 9,
		position = UDim2.new(0, 2, 0.5, -9),
	})

	local state = props.value == true

	local function apply(animate)
		local goal = state and UDim2.new(1, -20, 0, -9) or UDim2.new(0, 2, 0, -9)
		local color = state and Theme.C("accent") or Theme.C("panelAlt")
		if animate then
			TweenService:Create(knob, TweenInfo.new(0.15), { Position = goal }):Play()
			TweenService:Create(button, TweenInfo.new(0.15), { BackgroundColor3 = color }):Play()
		else
			knob.Position = goal
			button.BackgroundColor3 = color
		end
	end
	apply(false)

	local control = { instance = button }
	function control.set(value, silent)
		state = value == true
		apply(true)
		if not silent and type(props.onChanged) == "function" then
			pcall(props.onChanged, state)
		end
	end
	function control.get()
		return state
	end

	button.Activated:Connect(function()
		control.set(not state, false)
	end)

	if props.tooltip then Widgets.attachTooltip(button, props.tooltip) end
	return control
end

-- Thanh kéo: trả về { instance, set(value), get() }
function Widgets.slider(props)
	local minValue = props.min or 0
	local maxValue = props.max or 100
	local value = math.clamp(tonumber(props.value) or minValue, minValue, maxValue)

	local frame = Widgets.frame({
		parent = props.parent,
		name = "Slider",
		size = UDim2.new(0, props.width or 180, 0, 22),
		color = Theme.C("panelAlt"),
		corner = 6,
		position = props.position,
	})
	frame.ClipsDescendants = true
	frame.Active = true

	local fill = Widgets.frame({
		parent = frame,
		name = "Fill",
		size = UDim2.new((value - minValue) / math.max(maxValue - minValue, 1), 0, 1, 0),
		color = Theme.C("accent"),
	})
	Theme.gradient(fill, Theme.C("accent"), Theme.C("accent2"), Theme.C("accent"), 0)

	local text = Widgets.label({
		parent = frame,
		text = tostring(value),
		size = UDim2.new(1, -8, 1, 0),
		position = UDim2.new(0, 8, 0, 0),
		textSize = 12,
		font = Enum.Font.GothamBold,
		textColor = Color3.fromRGB(255, 255, 255),
		align = Enum.TextXAlignment.Center,
	})

	local function set(value2, silent)
		value = math.clamp(tonumber(value2) or minValue, minValue, maxValue)
		local ratio = (value - minValue) / math.max(maxValue - minValue, 1)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		text.Text = string.format(props.format or "%d", value)
		if not silent and type(props.onChanged) == "function" then
			pcall(props.onChanged, value)
		end
	end
	set(value, true)

	local dragging = false
	local function updateFromX(x)
		local width = frame.AbsoluteSize.X
		if width <= 0 then return end
		local ratio = math.clamp((x - frame.AbsolutePosition.X) / width, 0, 1)
		local newValue = minValue + (maxValue - minValue) * ratio
		if props.step then
			newValue = math.floor(newValue / props.step + 0.5) * props.step
		else
			newValue = math.floor(newValue + 0.5)
		end
		set(newValue, false)
	end

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromX(input.Position.X)
		end
	end)
	frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)

	if props.tooltip then Widgets.attachTooltip(frame, props.tooltip) end

	local control = { instance = frame }
	control.set = set
	function control.get() return value end
	return control
end

-- Thanh tiến trình: trả về { instance, set(percent01, text) }
function Widgets.progress(props)
	local frame = Widgets.frame({
		parent = props.parent,
		name = "Progress",
		size = UDim2.new(0, props.width or 200, 0, props.height or 18),
		color = Theme.C("panelAlt"),
		corner = 9,
		position = props.position,
	})
	frame.ClipsDescendants = true

	local fill = Widgets.frame({
		parent = frame,
		name = "Fill",
		size = UDim2.new(0, 0, 1, 0),
		color = Theme.C("accent"),
	})
	Theme.gradient(fill, Theme.C("accent"), Theme.C("accent2"), Theme.C("gold"), 0)

	local text = Widgets.label({
		parent = frame,
		text = props.text or "",
		size = UDim2.new(1, 0, 1, 0),
		textSize = props.textSize or 11,
		font = Enum.Font.GothamBold,
		align = Enum.TextXAlignment.Center,
	})

	local control = { instance = frame }
	function control.set(percent, labelText)
		local ratio = math.clamp(tonumber(percent) or 0, 0, 1)
		TweenService:Create(fill, TweenInfo.new(0.2), { Size = UDim2.new(ratio, 0, 1, 0) }):Play()
		if labelText then text.Text = labelText end
	end
	return control
end

-- Dropdown đơn giản: click để đổi sang mục kế tiếp (chuẩn hoá, tránh bảng nổi)
function Widgets.cycle(props)
	local options = props.options or {}
	local index = 1
	for i, option in ipairs(options) do
		if tostring(option.value) == tostring(props.value) then index = i; break end
	end

	local button = Widgets.button({
		parent = props.parent,
		text = (options[index] and options[index].label) or tostring(props.value),
		size = props.size or UDim2.new(0, 140, 0, 26),
		color = Theme.C("panelAlt"),
		position = props.position,
		stroke = true,
		tooltip = props.tooltip,
		textSize = 12,
	})

	local function apply(silent)
		local option = options[index]
		if not option then return end
		button.Text = option.label
		if not silent and type(props.onChanged) == "function" then
			pcall(props.onChanged, option.value)
		end
	end

	button.Activated:Connect(function()
		index = index % math.max(#options, 1) + 1
		apply(false)
	end)

	local control = { instance = button }
	function control.set(value)
		for i, option in ipairs(options) do
			if tostring(option.value) == tostring(value) then
				index = i
				apply(true)
				return
			end
		end
	end
	return control
end

function Widgets.textbox(props)
	local box = Instance.new("TextBox")
	box.Name = "TextBox"
	box.Size = props.size or UDim2.new(0, 160, 0, 26)
	box.Position = props.position or UDim2.new(0, 0, 0, 0)
	box.BackgroundColor3 = Theme.C("panelAlt")
	box.BorderSizePixel = 0
	box.Text = props.text or ""
	box.PlaceholderText = props.placeholder or ""
	box.PlaceholderColor3 = Theme.C("dim")
	box.TextColor3 = Theme.C("text")
	box.Font = Enum.Font.Gotham
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.Parent = props.parent
	Theme.corner(box, 6)
	if props.onChanged then
		box.FocusLost:Connect(function()
			pcall(props.onChanged, box.Text)
		end)
	end
	return box
end

-- Bố cục danh sách (UIListLayout) — dùng trong App.build cho panel thông báo và content
function Widgets.list(parent, horizontal, padding, align)
	return Theme.list(parent, horizontal, padding, align)
end

return Widgets

end)

-- ============ Game/EnemyDatabase.lua ============
__define("Game.EnemyDatabase", function()
--[[
	EnemyDatabase.lua
	Danh sách quái thường + Boss theo Sea.
	Dữ liệu ở đây chỉ dùng để:
	  - gợi ý mục tiêu theo cấp
	  - biết Boss nào rơi vật phẩm gì (cho Boss Hunter)
	Còn khi chạy, module sẽ quét trực tiếp workspace theo TÊN thật của model,
	nên chỉ cần sửa tên ở đây khi game đổi tên.

	verified = true  : tên thường gặp, đã ổn định qua nhiều bản
	verified = false : suy đoán - module vẫn tự quét và tự bỏ qua nếu không thấy
]]

local EnemyDatabase = {}

EnemyDatabase.MOBS = {
	-- Sea 1
	{ name = "Bandit", level = 5, sea = 1, verified = true },
	{ name = "Monkey", level = 15, sea = 1, verified = true },
	{ name = "Pirate", level = 30, sea = 1, verified = true },
	{ name = "Brute", level = 45, sea = 1, verified = false },
	{ name = "Desert Bandit", level = 60, sea = 1, verified = true },
	{ name = "Desert Officer", level = 75, sea = 1, verified = true },
	{ name = "Snow Bandit", level = 90, sea = 1, verified = true },
	{ name = "Snow Trooper", level = 110, sea = 1, verified = false },
	{ name = "Marine", level = 150, sea = 1, verified = true },
	{ name = "Sky Bandit", level = 175, sea = 1, verified = false },
	{ name = "God's Guard", level = 225, sea = 1, verified = false },
	{ name = "Fountain Guard", level = 300, sea = 1, verified = false },
	{ name = "Gladiator", level = 375, sea = 1, verified = false },
	{ name = "Magma Ninja", level = 625, sea = 1, verified = false },
	{ name = "Lava Pirate", level = 650, sea = 1, verified = false },

	-- Sea 2
	{ name = "Green Bandit", level = 700, sea = 2, verified = false },
	{ name = "Barto Club", level = 725, sea = 2, verified = false },
	{ name = "Fishman", level = 750, sea = 2, verified = false },
	{ name = "Toga Warrior", level = 800, sea = 2, verified = false },
	{ name = "Militant", level = 850, sea = 2, verified = false },
	{ name = "Prisoner", level = 900, sea = 2, verified = false },
	{ name = "Dragon Crew", level = 950, sea = 2, verified = false },
	{ name = "Cursed Zombie", level = 1050, sea = 2, verified = false },

	-- Sea 3
	{ name = "Haunted Soldier", level = 1500, sea = 3, verified = false },
	{ name = "Swordsman", level = 1700, sea = 3, verified = false },
	{ name = "Kabuki", level = 1800, sea = 3, verified = false },
	{ name = "Cursed Skeleton", level = 2000, sea = 3, verified = false },
	{ name = "Kitsune", level = 2200, sea = 3, verified = false },
}

EnemyDatabase.BOSSES = {
	{ name = "Gorilla King", level = 100,   sea = 1, drops = { "Gorilla King's Crown" }, verified = false },
	{ name = "Yeti",         level = 300,   sea = 1, drops = { "Yeti Hide" },           verified = false },
	{ name = "Mob Leader",   level = 450,   sea = 1, drops = { "Mob Leader's Cape" },   verified = false },
	{ name = "Cyborg",       level = 600,   sea = 1, drops = { "Cyborg's Core" },       verified = false },
	{ name = "The Saw",      level = 800,   sea = 2, drops = { "Saw's Blade" },         verified = false },
	{ name = "Bobby",        level = 850,   sea = 2, drops = { "Bobby's Hat" },         verified = false },
	{ name = "Don Swan",     level = 900,   sea = 2, drops = { "Swan's Feather" },      verified = false },
	{ name = "Warden",       level = 1000,  sea = 2, drops = { "Warden's Key" },        verified = false },
	{ name = "Thunder God",  level = 1100,  sea = 2, drops = { "Thunder Log" },         verified = false },
	{ name = "Cursed Captain", level = 1600, sea = 3, drops = { "Cursed Captain's Hat" }, verified = false },
	{ name = "Soul Reaper",  level = 1800,  sea = 3, drops = { "Soul Reaper's Scythe" }, verified = false },
	{ name = "rip_indra",    level = 2000,  sea = 3, drops = { "Rengoku" },             verified = false },
	{ name = "Greybeard",    level = 2100,  sea = 3, drops = { "Greybeard's Beard" },   verified = false },
	{ name = "Darkbeard",    level = 2200,  sea = 3, drops = { "Darkbeard's Beard" },   verified = false },
	{ name = "Dough King",   level = 2300,  sea = 3, drops = { "Dough" },               verified = false },
	{ name = "Kitsune",      level = 2400,  sea = 3, drops = { "Kitsune" },             verified = false },
}

function EnemyDatabase.findMob(name)
	for _, mob in ipairs(EnemyDatabase.MOBS) do
		if mob.name == name then return mob end
	end
	return nil
end

function EnemyDatabase.findBoss(name)
	for _, boss in ipairs(EnemyDatabase.BOSSES) do
		if boss.name == name then return boss end
	end
	return nil
end

function EnemyDatabase.mobsForSea(sea)
	local out = {}
	for _, mob in ipairs(EnemyDatabase.MOBS) do
		if mob.sea == sea then table.insert(out, mob) end
	end
	table.sort(out, function(a, b) return a.level < b.level end)
	return out
end

function EnemyDatabase.bossesForSea(sea)
	local out = {}
	for _, boss in ipairs(EnemyDatabase.BOSSES) do
		if boss.sea == sea then table.insert(out, boss) end
	end
	table.sort(out, function(a, b) return a.level < b.level end)
	return out
end

-- Tìm mob phù hợp với cấp (ưu tiên tên gần cấp hiện tại nhất, không vượt quá cấp người chơi)
function EnemyDatabase.bestMobForLevel(level, sea)
	local best = nil
	local bestGap = math.huge
	for _, mob in ipairs(EnemyDatabase.MOBS) do
		if mob.sea == sea and mob.level <= level then
			local gap = level - mob.level
			if gap < bestGap then
				best = mob
				bestGap = gap
			end
		end
	end
	return best
end

return EnemyDatabase

end)

-- ============ Game/ItemDatabase.lua ============
__define("Game.ItemDatabase", function()
--[[
	ItemDatabase.lua
	Danh sách vật phẩm dùng cho checklist sưu tập 100%.
	Lưu ý: đây là danh sách CẤU HÌNH — game cập nhật thêm item thì thêm vào đây.
	InventoryManager còn tự quét Inventory thật và gộp item lạ vào tab Inventory,
	nên checklist không bị "mù" khi game thêm đồ mới.

	Cách dùng:
	  ItemDatabase.categoryOf("Katana") -> "swords"
	  ItemDatabase.checklist("swords") -> { list = {...}, owned = {...} }
]]

local ItemDatabase = {}

ItemDatabase.CATEGORIES = {
	swords = {
		label = "Sword",
		items = {
			"Katana", "Cutlass", "Shark Saw", "Iron Mace", "Trident", "Soul Cane", "Saber",
			"Buddy Sword", "Tushita", "Yama", "Cursed Dagger", "Saddi", "Longsword", "Bisento",
			"Dark Blade", "Master Sword", "Hallow Scythe", "Rengoku",
		},
	},
	guns = {
		label = "Gun",
		items = {
			"Pistol", "Slingshot", "Musket", "Flintlock", "Dual Flintlock", "Bazooka",
			"Kabucha", "Acidum Rifle", "Bizarre Rifle", "Soul Guitar", "Skull Guitar", "Serpent Bow",
		},
	},
	accessories = {
		label = "Accessory",
		items = {
			"Bandit's Bandana", "Pirate's Bandana", "Marine's Cap", "Cursed Captain's Hat",
			"Gorilla King's Crown", "Yeti Hide", "Mob Leader's Cape", "Warden's Key",
		},
	},
	materials = {
		label = "Material",
		items = {
			"Magma Ore", "Gold", "Apple", "Gem", "Ancient Fragment", "Dragon Scale",
		},
	},
	fruits = {
		label = "Fruit",
		items = {
			"Rocket", "Spin", "Chop", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Falcon",
			"Ice", "Sand", "Dark", "Diamond", "Light", "Rubber", "Barrier", "Ghost", "Magma",
			"Quake", "Buddha", "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Paw",
			"Gravity", "Dough", "Shadow", "Venom", "Control", "Spirit", "Leopard", "Dragon",
			"Kitsune", "Mammoth", "T-Rex", "Gas", "Blizzard", "Pain", "Soul", "Yeti", "Creation",
		},
	},
	fightingStyles = {
		label = "Fighting Style",
		items = {
			"Combat", "Black Leg", "Electro", "Fishman Karate", "Superhuman", "Death Step",
			"Sharkman Karate", "Electric Claw", "Dragon Talon", "Sanguine Art", "Godhuman",
		},
	},
}

-- Ánh xạ nhanh: tên item -> category
ItemDatabase._lookup = {}
do
	for categoryName, category in pairs(ItemDatabase.CATEGORIES) do
		for _, itemName in ipairs(category.items) do
			ItemDatabase._lookup[string.lower(itemName)] = categoryName
		end
	end
end

function ItemDatabase.categoryOf(name)
	if type(name) ~= "string" then return nil end
	local key = string.lower(name)
	if ItemDatabase._lookup[key] then return ItemDatabase._lookup[key] end

	-- tên trong inventory hay có hậu tố " Fruit"/" Sword"... => thử cắt
	for categoryName, category in pairs(ItemDatabase.CATEGORIES) do
		for _, itemName in ipairs(category.items) do
			if string.find(key, string.lower(itemName), 1, true) then
				ItemDatabase._lookup[key] = categoryName
				return categoryName
			end
		end
	end
	return nil
end

function ItemDatabase.isKnown(name)
	return ItemDatabase.categoryOf(name) ~= nil
end

function ItemDatabase.list(categoryName)
	local category = ItemDatabase.CATEGORIES[categoryName]
	if not category then return {} end
	return category.items
end

function ItemDatabase.allItems()
	local out = {}
	for categoryName, category in pairs(ItemDatabase.CATEGORIES) do
		for _, itemName in ipairs(category.items) do
			table.insert(out, { name = itemName, category = categoryName })
		end
	end
	return out
end

-- So tên item trong inventory (có thể kèm hậu tố) với checklist
function ItemDatabase.matches(ownedName, checklistName)
	if type(ownedName) ~= "string" or type(checklistName) ~= "string" then return false end
	local a = string.lower(ownedName)
	local b = string.lower(checklistName)
	if a == b then return true end
	if string.find(a, b, 1, true) then return true end
	if string.find(b, a, 1, true) then return true end
	return false
end

-- Trả về { owned = { [tên] = true }, missing = {...}, percent = 0..100 }
function ItemDatabase.checklist(categoryName, ownedNames)
	local list = ItemDatabase.list(categoryName)
	local ownedSet = {}
	local missing = {}
	local countOwned = 0
	local ownedList = ownedNames or {}

	for _, checklistName in ipairs(list) do
		local found = false
		for _, ownedName in ipairs(ownedList) do
			if ItemDatabase.matches(ownedName, checklistName) then
				found = true
				break
			end
		end
		if found then
			ownedSet[checklistName] = true
			countOwned = countOwned + 1
		else
			table.insert(missing, checklistName)
		end
	end

	local total = #list
	local percent = 0
	if total > 0 then
		percent = math.floor((countOwned / total) * 100 + 0.5)
	end
	return {
		owned = ownedSet,
		missing = missing,
		countOwned = countOwned,
		total = total,
		percent = percent,
	}
end

function ItemDatabase.allCategories()
	local names = {}
	for categoryName in pairs(ItemDatabase.CATEGORIES) do
		table.insert(names, categoryName)
	end
	table.sort(names)
	return names
end

return ItemDatabase

end)

-- ============ Game/QuestDatabase.lua ============
__define("Game.QuestDatabase", function()
--[[
	QuestDatabase.lua
	Bảng nhiệm vụ theo cấp độ + Sea. ĐÂY LÀ CHỖ CẦN CẬP NHẬT khi game đổi tên quest.

	Mỗi entry:
	  level  = cấp tối thiểu để nhận quest
	  sea    = 1 / 2 / 3
	  npc    = tên NPC nhận quest (dùng để tìm trong workspace khi cần đi bộ tới)
	  quest  = tên quest truyền cho remote StartQuest
	  index  = số thứ tự quest (tham số thứ 2 của StartQuest)
	  mob    = tên quái cần đánh (dùng cho Auto Farm)
	  verified = true nếu đã từng chạy thực tế, false nếu là bảng suy đoán

	Module AutoLevel sẽ thử lần lượt các entry khớp cấp; entry nào remote
	từ chối (trả về false) sẽ bị đánh dấu tạm thời và bỏ qua — không treo máy.
]]

local QuestDatabase = {}

QuestDatabase.QUESTS = {
	-- ---------------------------- SEA 1 ----------------------------
	{ level = 5,    sea = 1, npc = "Bandit",            quest = "BanditQuest1",   index = 1, mob = "Bandit",          region = "Jungle",        verified = true },
	{ level = 15,   sea = 1, npc = "Monkey",            quest = "JungleQuest1",   index = 1, mob = "Monkey",          region = "Jungle",        verified = false },
	{ level = 30,   sea = 1, npc = "Pirate",            quest = "PirateQuest1",   index = 1, mob = "Pirate",          region = "Pirate Village", verified = true },
	{ level = 45,   sea = 1, npc = "Brute",             quest = "PirateQuest2",   index = 2, mob = "Brute",           region = "Pirate Village", verified = false },
	{ level = 60,   sea = 1, npc = "Desert Bandit",     quest = "DesertQuest1",   index = 1, mob = "Desert Bandit",   region = "Desert",        verified = true },
	{ level = 75,   sea = 1, npc = "Desert Officer",    quest = "DesertQuest2",   index = 2, mob = "Desert Officer",  region = "Desert",        verified = true },
	{ level = 90,   sea = 1, npc = "Snow Bandit",       quest = "SnowQuest1",     index = 1, mob = "Snow Bandit",     region = "Frozen Village", verified = true },
	{ level = 110,  sea = 1, npc = "Snow Trooper",      quest = "SnowQuest2",     index = 2, mob = "Snow Trooper",    region = "Frozen Village", verified = false },
	{ level = 150,  sea = 1, npc = "Marine",            quest = "MarineQuest1",   index = 1, mob = "Marine",          region = "Marine Fortress", verified = true },
	{ level = 175,  sea = 1, npc = "Sky Bandit",        quest = "SkyQuest1",      index = 1, mob = "Sky Bandit",      region = "Skypiea",       verified = false },
	{ level = 225,  sea = 1, npc = "God's Guard",       quest = "SkyQuest2",      index = 2, mob = "God's Guard",     region = "Skypiea",       verified = false },
	{ level = 300,  sea = 1, npc = "Fountain Guard",    quest = "FountainQuest1", index = 1, mob = "Fountain Guard",  region = "Fountain City", verified = false },
	{ level = 375,  sea = 1, npc = "Colosseum",          quest = "ColosseumQuest1",index = 1, mob = "Gladiator",       region = "Colosseum",     verified = false },
	{ level = 450,  sea = 1, npc = "Colosseum",          quest = "ColosseumQuest2",index = 2, mob = "Gladiator",       region = "Colosseum",     verified = false },
	{ level = 525,  sea = 1, npc = "Colosseum",          quest = "ColosseumQuest3",index = 3, mob = "Gladiator",       region = "Colosseum",     verified = false },
	{ level = 625,  sea = 1, npc = "Magma Ninja",       quest = "MagmaQuest1",    index = 1, mob = "Magma Ninja",     region = "Magma Village", verified = false },
	{ level = 650,  sea = 1, npc = "Lava Pirate",       quest = "MagmaQuest2",    index = 2, mob = "Lava Pirate",     region = "Magma Village", verified = false },

	-- ---------------------------- SEA 2 ----------------------------
	{ level = 700,  sea = 2, npc = "Green Bandit",      quest = "GreenQuest1",    index = 1, mob = "Green Bandit",    region = "Kingdom of Rose", verified = false },
	{ level = 725,  sea = 2, npc = "Barto Club",        quest = "BartoQuest1",    index = 1, mob = "Barto Club",      region = "Kingdom of Rose", verified = false },
	{ level = 750,  sea = 2, npc = "Fishman",           quest = "FishmanQuest1",  index = 1, mob = "Fishman",         region = "Fishman Island",  verified = false },
	{ level = 800,  sea = 2, npc = "Toga Warrior",      quest = "TogaQuest1",     index = 1, mob = "Toga Warrior",    region = "Toga",            verified = false },
	{ level = 850,  sea = 2, npc = "Militant",          quest = "MilitantQuest1", index = 1, mob = "Militant",        region = "Fountain City",   verified = false },
	{ level = 900,  sea = 2, npc = "Prisoner",          quest = "PrisonerQuest1", index = 1, mob = "Prisoner",        region = "Prison",          verified = false },
	{ level = 950,  sea = 2, npc = "Dragon Crew",       quest = "DragonQuest1",   index = 1, mob = "Dragon Crew",     region = "Green Zone",      verified = false },
	{ level = 1050, sea = 2, npc = "Cursed Zombie",     quest = "ZombieQuest1",   index = 1, mob = "Cursed Zombie",   region = "Graveyard",       verified = false },

	-- ---------------------------- SEA 3 ----------------------------
	{ level = 1500, sea = 3, npc = "Haunted Soldier",   quest = "HauntedQuest1",  index = 1, mob = "Haunted Soldier", region = "Haunted Castle",  verified = false },
	{ level = 1550, sea = 3, npc = "Haunted Soldier",   quest = "HauntedQuest2",  index = 2, mob = "Haunted Soldier", region = "Haunted Castle",  verified = false },
	{ level = 1700, sea = 3, npc = "Swordsman",         quest = "SwordsmanQuest", index = 1, mob = "Swordsman",       region = "Sea 3",           verified = false },
	{ level = 1800, sea = 3, npc = "Kabuki",            quest = "KabukiQuest",    index = 1, mob = "Kabuki",          region = "Sea 3",           verified = false },
	{ level = 2000, sea = 3, npc = "Cursed Captain",    quest = "CursedQuest",    index = 1, mob = "Cursed Skeleton", region = "Cursed Ship",     verified = false },
	{ level = 2200, sea = 3, npc = "Kitsune",           quest = "KitsuneQuest1",  index = 1, mob = "Kitsune",         region = "Kitsune Island",  verified = false },
	{ level = 2400, sea = 3, npc = "Pirate",            quest = "Sea3Quest1",     index = 1, mob = "Pirate",          region = "Sea 3",           verified = false },
	{ level = 2500, sea = 3, npc = "Pirate",            quest = "Sea3Quest2",     index = 2, mob = "Pirate",          region = "Sea 3",           verified = false },
}

QuestDatabase.failed = {}

local function isBlocked(entry)
	return QuestDatabase.failed[entry.quest] == true
end

function QuestDatabase.markFailed(entry)
	if entry and entry.quest then
		QuestDatabase.failed[entry.quest] = true
	end
end

function QuestDatabase.clearFailed()
	QuestDatabase.failed = {}
end

-- Trả về danh sách ứng viên cho cấp + sea hiện tại, ưu tiên cấp cao nhất còn dùng được.
function QuestDatabase.candidates(level, sea)
	local out = {}
	for _, entry in ipairs(QuestDatabase.QUESTS) do
		if entry.sea == sea and entry.level <= level and not isBlocked(entry) then
			table.insert(out, entry)
		end
	end
	table.sort(out, function(a, b) return a.level > b.level end)
	return out
end

function QuestDatabase.best(level, sea)
	local list = QuestDatabase.candidates(level, sea)
	if #list == 0 then return nil end
	return list[1]
end

function QuestDatabase.byQuestName(questName)
	for _, entry in ipairs(QuestDatabase.QUESTS) do
		if entry.quest == questName then return entry end
	end
	return nil
end

function QuestDatabase.forSea(sea)
	local out = {}
	for _, entry in ipairs(QuestDatabase.QUESTS) do
		if entry.sea == sea then table.insert(out, entry) end
	end
	return out
end

return QuestDatabase

end)

-- ============ Game/RaceDatabase.lua ============
__define("Game.RaceDatabase", function()
--[[
	RaceDatabase.lua
	Điều kiện nâng bậc Race (V2 / V3 / V4) + mục tiêu còn thiếu.
	Module RaceMaster đối chiếu State.race + Fragments + tiến trình người dùng
	để hiển thị "còn thiếu gì" — không tự làm nhiệm vụ khi chưa có đủ dữ kiện.
]]

local RaceDatabase = {}

RaceDatabase.RACES = {
	{ key = "Human",   label = "Human",   verified = true },
	{ key = "Fishman", label = "Fishman", verified = true },
	{ key = "Skypiea", label = "Skypiea", verified = true },
	{ key = "Cyborg",  label = "Cyborg",  verified = true },
	{ key = "Ghoul",   label = "Ghoul",   verified = true },
	{ key = "Mink",    label = "Mink",    verified = true },
	{ key = "Shark",   label = "Shark",   verified = false },
}

RaceDatabase.TRIALS = {
	{
		version = "V2",
		level = 850,
		sea = 2,
		npc = "Arowe",
		title = "Race V2 - Awakening",
		requirements = {
			{ key = "level", label = "Cấp tối thiểu 850", value = 850 },
			{ key = "fragments", label = "Fragments cần dùng", value = 500 },
			{ key = "beli", label = "Beli cần chuẩn bị", value = 0 },
		},
		steps = {
			"Đến Sea 2 (Kingdom of Rose) gặp NPC Arowe.",
			"Mua vé thử thách Race V2 bằng Fragments.",
			"Hoàn thành chuỗi thử thách theo race hiện tại.",
		},
	},
	{
		version = "V3",
		level = 1500,
		sea = 3,
		npc = "Arowe",
		title = "Race V3 - Temple of Time",
		requirements = {
			{ key = "level", label = "Cấp tối thiểu 1500", value = 1500 },
			{ key = "fragments", label = "Fragments cần dùng", value = 2000 },
			{ key = "raceV2", label = "Đã mở Race V2", value = 1 },
		},
		steps = {
			"Đến Sea 3, tìm Temple of Time.",
			"Nộp Fragments để mở cổng thử thách.",
			"Vượt qua 3 tầng thử thách theo race.",
		},
	},
	{
		version = "V4",
		level = 2000,
		sea = 3,
		npc = "Arowe",
		title = "Race V4 - Gear",
		requirements = {
			{ key = "level", label = "Cấp tối thiểu 2000", value = 2000 },
			{ key = "fragments", label = "Fragments cần dùng", value = 5000 },
			{ key = "raceV3", label = "Đã mở Race V3", value = 1 },
			{ key = "gear", label = "Đủ 3 Gear (từ các hòn đảo Sea 3)", value = 3 },
		},
		steps = {
			"Thu 3 Gear: Gear 1 (Haunted Castle), Gear 2 (Sea of Treats), Gear 3 (Kitsune Island).",
			"Đến Temple of Time ở Sea 3, tương tác bàn thờ.",
			"Vượt thử thách Race V4 để nhận Awakening.",
		},
	},
}

function RaceDatabase.progress(raceName, values)
	values = values or {}
	local out = {}
	local level = tonumber(values.level) or 0
	local fragments = tonumber(values.fragments) or 0
	local flags = values.flags or {}

	for _, trial in ipairs(RaceDatabase.TRIALS) do
		local requirements = {}
		local met = 0
		for _, req in ipairs(trial.requirements) do
			local current = 0
			if req.key == "level" then current = level
			elseif req.key == "fragments" then current = fragments
			elseif req.key == "raceV2" then current = flags.raceV2 and 1 or 0
			elseif req.key == "raceV3" then current = flags.raceV3 and 1 or 0
			elseif req.key == "gear" then current = tonumber(flags.gears) or 0
			end

			local done = current >= (req.value or 1)
			if done then met = met + 1 end
			table.insert(requirements, {
				label = req.label,
				current = current,
				target = req.value or 1,
				done = done,
			})
		end

		table.insert(out, {
			version = trial.version,
			title = trial.title,
			npc = trial.npc,
			steps = trial.steps,
			requirements = requirements,
			percent = (#requirements > 0) and math.floor(met / #requirements * 100 + 0.5) or 0,
		})
	end
	return out
end

function RaceDatabase.isValidRace(name)
	if type(name) ~= "string" then return false end
	local races = RaceDatabase.RACES
	for _, race in ipairs(races) do
		if string.lower(race.key) == string.lower(name) then return true end
	end
	return false
end

return RaceDatabase

end)

-- ============ Game/ShopDatabase.lua ============
__define("Game.ShopDatabase", function()
--[[
	ShopDatabase.lua
	Danh sách thứ có thể mua: Fighting Style, Kiếm, Súng, Phụ kiện, Trái cây (giá Beli).
	Cách dùng: Shop module đối chiếu Inventory + Beli rồi gợi ý / mua món còn thiếu.
	Ghi chú: giá và tên là bảng cấu hình — chỉnh ở đây khi game đổi giá.
	verified = true  : mức giá/tên thường gặp
	verified = false : ước lượng, module vẫn kiểm tra Beli thật trước khi mua
]]

local ShopDatabase = {}

ShopDatabase.FIGHTING_STYLES = {
	{ name = "Black Leg",        price = 1500000,   npc = "Blackbeard",          sea = 1, verified = false },
	{ name = "Electro",          price = 50000000,  npc = "Electro",             sea = 1, verified = false },
	{ name = "Fishman Karate",   price = 750000,    npc = "Fishman Karate",      sea = 1, verified = false },
	{ name = "Superhuman",       price = 3000000,   npc = "Battle Trainer",      sea = 1, verified = false },
	{ name = "Death Step",       price = 25000000,  npc = "Death Step",          sea = 1, verified = false },
	{ name = "Sharkman Karate",  price = 250000000, npc = "Sharkman Karate",     sea = 2, verified = false },
	{ name = "Electric Claw",    price = 300000000, npc = "Electric Claw",       sea = 2, verified = false },
	{ name = "Dragon Talon",     price = 500000000, npc = "Dragon Talon",        sea = 2, verified = false },
	{ name = "Sanguine Art",     price = 1000000000, npc = "Sanguine Art",       sea = 3, verified = false },
	{ name = "Godhuman",         price = 5000000000, npc = "Godhuman",           sea = 3, verified = false },
}

ShopDatabase.WEAPONS = {
	{ name = "Katana",        price = 1000,     npc = "Swordsmith",          sea = 1, category = "swords", verified = true },
	{ name = "Cutlass",       price = 5000,     npc = "Swordsmith",          sea = 1, category = "swords", verified = true },
	{ name = "Shark Saw",     price = 20000,    npc = "Shark Saw",           sea = 1, category = "swords", verified = true },
	{ name = "Trident",       price = 60000,    npc = "Fake Soldier",        sea = 1, category = "swords", verified = false },
	{ name = "Soul Cane",     price = 90000,    npc = "Soul Cane",           sea = 1, category = "swords", verified = true },
	{ name = "Saber",         price = 0,        npc = "Saber Expert",        sea = 1, category = "swords", verified = false },
	{ name = "Tushita",       price = 0,        npc = "Longma",              sea = 2, category = "swords", verified = false },
	{ name = "Yama",          price = 0,        npc = "Mysterious Force",    sea = 2, category = "swords", verified = false },
	{ name = "Pistol",        price = 5000,     npc = "Weapons Dealer",      sea = 1, category = "guns",   verified = true },
	{ name = "Slingshot",     price = 10000,    npc = "Weapons Dealer",      sea = 1, category = "guns",   verified = true },
	{ name = "Musket",        price = 30000,    npc = "Weapons Dealer",      sea = 1, category = "guns",   verified = true },
	{ name = "Flintlock",     price = 50000,    npc = "Weapons Dealer",      sea = 1, category = "guns",   verified = true },
	{ name = "Dual Flintlock", price = 150000,  npc = "Weapons Dealer",      sea = 1, category = "guns",   verified = true },
	{ name = "Bazooka",       price = 250000,   npc = "Weapons Dealer",      sea = 2, category = "guns",   verified = false },
	{ name = "Kabucha",       price = 500000,   npc = "Kabucha",             sea = 2, category = "guns",   verified = false },
	{ name = "Serpent Bow",   price = 0,        npc = "Serpent Bow",         sea = 3, category = "guns",   verified = false },
}

-- Trái cây mua bằng Beli tại Fruit Dealer (chỉ một số trái mua được)
ShopDatabase.FRUITS = {
	{ name = "Rocket",   price = 10000,     sea = 1, verified = false },
	{ name = "Spin",     price = 20000,     sea = 1, verified = false },
	{ name = "Chop",     price = 30000,     sea = 1, verified = false },
	{ name = "Spring",   price = 60000,     sea = 1, verified = false },
	{ name = "Bomb",     price = 80000,     sea = 1, verified = false },
	{ name = "Smoke",    price = 100000,    sea = 1, verified = false },
	{ name = "Spike",    price = 180000,    sea = 1, verified = false },
	{ name = "Flame",    price = 250000,    sea = 1, verified = false },
	{ name = "Ice",      price = 350000,    sea = 1, verified = false },
	{ name = "Sand",     price = 420000,    sea = 1, verified = false },
	{ name = "Dark",     price = 500000,    sea = 1, verified = false },
	{ name = "Diamond",  price = 600000,    sea = 1, verified = false },
	{ name = "Light",    price = 650000,    sea = 1, verified = false },
	{ name = "Rubber",   price = 750000,    sea = 1, verified = false },
	{ name = "Barrier",  price = 800000,    sea = 1, verified = false },
	{ name = "Ghost",    price = 940000,    sea = 1, verified = false },
	{ name = "Magma",    price = 960000,    sea = 1, verified = false },
	{ name = "Quake",    price = 1000000,   sea = 1, verified = false },
	{ name = "Buddha",   price = 1200000,   sea = 1, verified = false },
	{ name = "Love",     price = 1300000,   sea = 1, verified = false },
	{ name = "Spider",   price = 1500000,   sea = 1, verified = false },
	{ name = "Sound",    price = 1700000,   sea = 1, verified = false },
	{ name = "Phoenix",  price = 1800000,   sea = 1, verified = false },
	{ name = "Portal",   price = 1900000,   sea = 1, verified = false },
	{ name = "Rumble",   price = 2100000,   sea = 1, verified = false },
	{ name = "Paw",      price = 2300000,   sea = 1, verified = false },
	{ name = "Gravity",  price = 2500000,   sea = 1, verified = false },
	{ name = "Dough",    price = 2800000,   sea = 1, verified = false },
	{ name = "Shadow",   price = 2900000,   sea = 1, verified = false },
	{ name = "Venom",    price = 3000000,   sea = 1, verified = false },
	{ name = "Control",  price = 3200000,   sea = 1, verified = false },
	{ name = "Spirit",   price = 3400000,   sea = 1, verified = false },
	{ name = "Leopard",  price = 5000000,   sea = 1, verified = false },
	{ name = "Dragon",   price = 3500000,   sea = 1, verified = false },
	{ name = "Kitsune",  price = 8000000,   sea = 1, verified = false },
	{ name = "Mammoth",  price = 2700000,   sea = 1, verified = false },
	{ name = "T-Rex",    price = 2700000,   sea = 1, verified = false },
	{ name = "Gas",      price = 3200000,   sea = 1, verified = false },
	{ name = "Blizzard", price = 2700000,   sea = 1, verified = false },
	{ name = "Pain",     price = 2100000,   sea = 1, verified = false },
	{ name = "Soul",     price = 3400000,   sea = 1, verified = false },
	{ name = "Yeti",     price = 2700000,   sea = 1, verified = false },
	{ name = "Creation", price = 3400000,   sea = 1, verified = false },
}

ShopDatabase.ITEMS = {
	{ name = "Microchip",        price = 1000,     sea = 1, verified = false },
	{ name = "Magma Ore",        price = 0,        sea = 1, verified = false },
	{ name = "Buso Haki",        price = 0,        sea = 1, verified = false },
	{ name = "Energy Core",      price = 500000,   sea = 2, verified = false },
}

-- Tìm mục theo tên (không phân biệt hoa thường / khớp một phần)
function ShopDatabase.findIn(list, name)
	if type(name) ~= "string" then return nil end
	local needle = string.lower(name)
	for _, entry in ipairs(list) do
		if string.lower(entry.name) == needle then return entry end
	end
	for _, entry in ipairs(list) do
		if string.find(needle, string.lower(entry.name), 1, true)
			or string.find(string.lower(entry.name), needle, 1, true) then
			return entry
		end
	end
	return nil
end

function ShopDatabase.findFightingStyle(name) return ShopDatabase.findIn(ShopDatabase.FIGHTING_STYLES, name) end
function ShopDatabase.findWeapon(name) return ShopDatabase.findIn(ShopDatabase.WEAPONS, name) end
function ShopDatabase.findFruit(name) return ShopDatabase.findIn(ShopDatabase.FRUITS, name) end
function ShopDatabase.findItem(name) return ShopDatabase.findIn(ShopDatabase.ITEMS, name) end

function ShopDatabase.bySea(list, sea)
	local out = {}
	for _, entry in ipairs(list) do
		if not sea or entry.sea == sea then table.insert(out, entry) end
	end
	table.sort(out, function(a, b) return (a.price or 0) < (b.price or 0) end)
	return out
end

-- Gợi ý mua: món trong danh sách, chưa sở hữu, đủ tiền (theo ngân sách)
function ShopDatabase.affordable(list, ownedSet, budget, reserve)
	reserve = reserve or 0
	local out = {}
	for _, entry in ipairs(list) do
		local key = string.lower(entry.name)
		if not ownedSet[key] and (budget - (entry.price or 0)) >= reserve then
			table.insert(out, entry)
		end
	end
	return out
end

return ShopDatabase

end)

-- ============ Modules/AiBrain.lua ============
__define("Modules.AiBrain", function()
--[[
	AiBrain.lua
	"Bộ não" điều phối:
	  - Mỗi chu kỳ, chấm điểm từng hành động theo mục tiêu + tài nguyên
	  - Chọn hành động ưu tiên cao nhất chưa bị chặn
	  - Có lịch sử hành động + phát hiện lặp vô hạn (anti-loop)
	  - Có phát hiện lỗi lặp lại (việc thất bại nhiều lần -> tạm nghỉ việc đó)
	  - Có chế độ tiết kiệm tài nguyên: chu kỳ giãn khi không có việc
	  - Xuất "kế hoạch" cho tab Home và ghi log lý do chọn
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local Signal = __req("Core.Signal")
local State = __req("Core.State")
local Combat = __req("Modules.Combat")
local QuestTracker = __req("Modules.QuestTracker")
local BossHunter = __req("Modules.BossHunter")
local ItemCollector = __req("Modules.ItemCollector")
local Shop = __req("Modules.Shop")
local Inventory = __req("Modules.Inventory")

local AiBrain = {}

AiBrain.currentAction = "idle"
AiBrain.lastAction = nil
AiBrain.history = {}
AiBrain.failures = {}
AiBrain.lastPlanAt = 0
AiBrain.plan = {}
AiBrain.idleRounds = 0
AiBrain.onPlan = Signal.new()

local function recentActions()
	local cutoff = os.clock() - 30
	local out = {}
	for _, entry in ipairs(AiBrain.history) do
		if entry.at >= cutoff then table.insert(out, entry) end
	end
	return out
end

function AiBrain.detectLoop(actionName)
	local count = 0
	for _, entry in ipairs(recentActions()) do
		if entry.name == actionName then count = count + 1 end
	end
	local threshold = Config.get("ai.antiLoopThreshold", 6)
	if count >= threshold then
		AiBrain.failures[actionName] = os.clock() + Config.get("ai.antiLoopCooldown", 60)
		Logger.warn("AI", string.format("Phát hiện lặp vô hạn: %s -> tạm nghỉ.", actionName))
		return true
	end
	return false
end

function AiBrain.isBlocked(actionName)
	local until_ = AiBrain.failures[actionName]
	if until_ and until_ > os.clock() then return true end
	return false
end

function AiBrain.noteFailure(actionName)
	AiBrain.failures[actionName] = os.clock() + 20
end

function AiBrain.record(actionName)
	AiBrain.lastAction = actionName
	table.insert(AiBrain.history, { name = actionName, at = os.clock() })
	while #AiBrain.history > 80 do table.remove(AiBrain.history, 1) end
end

-- Đánh giá điểm các hành động khả dĩ
function AiBrain.evaluate()
	local scores = {}
	local level = State.values.level or 1

	local quest = QuestTracker.current
	local hasQuest = quest and not quest.unknown and (quest.goal or 0) > 0
	if hasQuest then
		scores.kaitun = 100
	else
		scores.kaitun = 80
	end

	if Config.get("boss.enabled", true) then
		local missing = BossHunter.status == "searching"
		scores.boss = missing and 60 or 55
	else
		scores.boss = 0
	end

	if #Shop.pending > 0 then scores.shop = 45 else scores.shop = 0 end

	if Config.get("items.autoCollect", true) then
		scores.collect = (#ItemCollector.scanNearby() > 0) and 40 or 15
	else
		scores.collect = 0
	end

	if Config.get("mastery.enabled", false) then scores.mastery = 35 else scores.mastery = 0 end

	-- ưu tiên cấu hình người dùng có thể chỉnh
	for key, bonus in pairs(scores) do
		if AiBrain.isBlocked(key) then scores[key] = 0 end
	end
	return scores
end

function AiBrain.tick()
	local now = os.clock()
	local interval = Config.get("ai.interval", 2.5)
	if now - AiBrain.lastPlanAt < interval then return end
	AiBrain.lastPlanAt = now

	local scores = AiBrain.evaluate()
	local bestName, bestScore = "idle", 0
	local plan = {}
	for name, score in pairs(scores) do
		table.insert(plan, { name = name, score = score })
		if score > bestScore then bestName = name; bestScore = score end
	end
	table.sort(plan, function(a, b) return a.score > b.score end)
	AiBrain.plan = plan

	if bestScore <= 0 then
		AiBrain.idleRounds = AiBrain.idleRounds + 1
		AiBrain.currentAction = "idle"
		AiBrain.onPlan:fire(AiBrain.plan, "idle")
		return
	end

	if AiBrain.detectLoop(bestName) then
		AiBrain.currentAction = "cooldown"
		return
	end

	AiBrain.idleRounds = 0
	AiBrain.currentAction = bestName
	AiBrain.record(bestName)
	AiBrain.onPlan:fire(AiBrain.plan, bestName)
end

function AiBrain.setPriority(name, score)
	Config.set("ai.customScores." .. name, score)
end

function AiBrain.summary()
	return {
		action = AiBrain.currentAction,
		plan = AiBrain.plan,
		historyCount = #AiBrain.history,
		idleRounds = AiBrain.idleRounds,
	}
end

Logger.debug("AI", "Bộ não điều phối sẵn sàng.")
return AiBrain

end)

-- ============ Modules/AutoFarm.lua ============
__define("Modules.AutoFarm", function()
--[[
	AutoFarm.lua
	Cày quái theo mục tiêu nhiệm vụ hiện tại:
	  1. Nếu có nhiệm vụ đang làm -> chỉ đánh quái trùng tên nhiệm vụ.
	  2. Không có nhiệm vụ -> đánh quái gần nhất phù hợp cấp/sea.
	  3. Không có quái nào trong bán kính -> tự đi tuần tới vùng spawn (patrol).
	  4. Kẹt đường -> Movement tự nhảy/thử waypoint, ở đây đổi vùng tuần.

	Trạng thái: idle / seeking / fighting / patrolling / dead
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Util = __req("Core.Util")
local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Movement = __req("Modules.Movement")
local Combat = __req("Modules.Combat")
local EnemyDatabase = __req("Game.EnemyDatabase")
local QuestDatabase = __req("Game.QuestDatabase")

local AutoFarm = {}

AutoFarm.status = "idle"
AutoFarm.questMobs = nil
AutoFarm.patrolTarget = nil
AutoFarm.patrolIndex = 0
AutoFarm.stuckCount = 0
AutoFarm.lastPosition = nil
AutoFarm.lastProgressAt = 0
AutoFarm.kills = 0
AutoFarm.targetName = "—"

function AutoFarm.setQuestMob(mobName)
	if mobName and #tostring(mobName) > 0 then
		AutoFarm.questMobs = { tostring(mobName) }
	else
		AutoFarm.questMobs = nil
	end
end

function AutoFarm.clearQuestMob()
	AutoFarm.questMobs = nil
end

-- Vùng tuần: lấy theo entry nhiệm vụ (region) hoặc quanh vị trí người chơi
local function patrolPoint()
	local position = State.getCharacterPosition()
	if not position then return nil end

	local quest = QuestDatabase.best(State.values.level or 1, State.values.sea or 1)
	if quest and quest.region then
		-- tìm vật thể mang tên vùng (đảo) trong workspace
		for _, candidate in ipairs(workspace:GetChildren()) do
			if string.find(string.lower(candidate.Name), string.lower(quest.region), 1, true) then
				local part = candidate:IsA("BasePart") and candidate or candidate:FindFirstChildWhichIsA("BasePart")
				if part then
					return part.Position + Vector3.new(math.random(-40, 40), 0, math.random(-40, 40))
				end
			end
		end
	end

	AutoFarm.patrolIndex = AutoFarm.patrolIndex + 1
	local angle = math.rad((AutoFarm.patrolIndex * 137) % 360)
	local radius = 80 + (AutoFarm.patrolIndex % 4) * 40
	return position + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

function AutoFarm.patrol()
	local point = patrolPoint()
	if not point then return false end
	AutoFarm.status = "patrolling"
	local ok = Movement.moveTo(point, { timeout = 8, tolerance = 8 })
	AutoFarm.patrolTarget = point
	return ok
end

-- Tìm quái để đánh: ưu tiên tên nhiệm vụ, sau đó quái phù hợp cấp
function AutoFarm.acquireTarget()
	local names = AutoFarm.questMobs
	local target = Combat.findNearest({
		kinds = { mob = true, unknown = false, boss = false, player = false },
		names = names,
		radius = Config.get("farm.radius", 260),
	})
	if target then return target end

	if names then
		-- mở rộng bán kính trước khi kết luận "không có quái"
		target = Combat.findNearest({
			kinds = { mob = true, boss = false, player = false, unknown = false },
			names = names,
			radius = Config.get("farm.radius", 260) * 2,
		})
		if target then return target end
	end

	if Config.get("farm.preferQuestMobs", true) == false or not names then
		local best = EnemyDatabase.bestMobForLevel(State.values.level or 1, State.values.sea or 1)
		if best then
			local fallback = Combat.findNearest({
				kinds = { mob = true, boss = false, player = false, unknown = false },
				names = { best.name },
				radius = Config.get("farm.radius", 260),
			})
			if fallback then return fallback end
		end
		local any = Combat.findNearest({
			kinds = { mob = true, boss = false, player = false, unknown = false },
			radius = Config.get("farm.radius", 260),
		})
		if any then return any end
	end

	return nil
end

function AutoFarm.detectStuck()
	local position = State.getCharacterPosition()
	if not position then return false end
	if AutoFarm.lastPosition and Util.distance(position, AutoFarm.lastPosition) < 2 then
		AutoFarm.stuckCount = AutoFarm.stuckCount + 1
	else
		AutoFarm.stuckCount = 0
	end
	AutoFarm.lastPosition = position
	if AutoFarm.stuckCount >= 8 then
		AutoFarm.stuckCount = 0
		Logger.warn("AutoFarm", "Phát hiện kẹt vị trí, đổi hướng tuần.")
		return true
	end
	return false
end

function AutoFarm.tick()
	if not State.isAlive() then
		AutoFarm.status = "dead"
		Combat.clearTarget()
		return
	end

	Combat.checkKill()
	Combat.monitorHealth()

	local target = Combat.target
	if not Combat.isAlive(target) then
		target = AutoFarm.acquireTarget()
		if target then Combat.setTarget(target) end
	end

	if target then
		AutoFarm.status = "fighting"
		AutoFarm.targetName = target.Name
		AutoFarm.lastProgressAt = os.clock()
		local attackRange = Config.get("farm.attackRange", 14)
		local myRoot = State.getRootPart()
		local targetRoot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
		if myRoot and targetRoot then
			local distance = Util.flatDistance(myRoot.Position, targetRoot.Position)
			if distance > attackRange * 0.85 then
				Movement.moveTo(targetRoot.Position, { timeout = 2.5, tolerance = attackRange * 0.7 })
			end
		end
		Combat.attack()
	else
		AutoFarm.status = "seeking"
		AutoFarm.targetName = "—"
		if AutoFarm.detectStuck() or (os.clock() - AutoFarm.lastProgressAt > 12) then
			AutoFarm.patrol()
			AutoFarm.lastProgressAt = os.clock()
		else
			AutoFarm.patrol()
		end
	end
end

function AutoFarm.getStatus()
	return AutoFarm.status, AutoFarm.targetName
end

Logger.debug("AutoFarm", "Module cày quái sẵn sàng.")
return AutoFarm

end)

-- ============ Modules/AutoLevel.lua ============
__define("Modules.AutoLevel", function()
--[[
	AutoLevel.lua
	Lõi KAITUN: tự nhận nhiệm vụ -> farm quái -> lên cấp -> chuyển Sea.
	  - Chọn nhiệm vụ theo cấp + Sea hiện tại (QuestDatabase)
	  - Nhận nhiệm vụ: ưu tiên remote StartQuest, fallback bấm GUI NPC
	  - Nếu nhiệm vụ thất bại / remote từ chối -> đánh dấu & thử entry kế tiếp
	  - Phát hiện nhiệm vụ đổi (hoàn thành) -> chốt mốc, lưu tiến trình
	  - Chuyển Sea 1 -> 2 -> 3 khi đủ cấp (theo bảng Sea ở Config)
	  - Chết -> chờ hồi sinh rồi tự chạy tiếp
	  - Lưu tiến trình: cấp, sea, số nhiệm vụ sang Config
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local RemoteBridge = __req("Net.RemoteBridge")
local UiDriver = __req("Net.UiDriver")
local Movement = __req("Modules.Movement")
local Combat = __req("Modules.Combat")
local AutoFarm = __req("Modules.AutoFarm")
local QuestTracker = __req("Modules.QuestTracker")
local QuestDatabase = __req("Game.QuestDatabase")

local AutoLevel = {}

AutoLevel.status = "idle"
AutoLevel.currentQuestEntry = nil
AutoLevel.lastQuestAttempt = 0
AutoLevel.questAttempts = 0
AutoLevel.respawnWait = false
AutoLevel.lastSaveAt = 0
AutoLevel.lastSeaCheck = 0
AutoLevel.seaBlocked = false

local function tryStartRemote(entry)
	local name = Config.get("remote.questStart", "StartQuest")
	local ok, result = RemoteBridge.invoke(name, entry.quest, entry.index or 1)
	if ok and result ~= nil then
		if result == false then return false end
		return true
	end
	return false
end

local function tryStartViaNpc(entry)
	-- dò NPC trong workspace theo tên, đi tới rồi bấm nút nhận nhiệm vụ
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and string.find(string.lower(model.Name), string.lower(entry.npc or ""), 1, true) then
			local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
			if root then
				Movement.moveTo(root.Position, { timeout = 12, tolerance = 12 })
				local prompt = UiDriver.findPromptNear(root.Position, 20)
				if prompt then
					UiDriver.usePrompt(prompt, prompt.HoldDuration or 0)
				elseif UiDriver.clickText("Quest", 1.5) or UiDriver.clickText("Accept", 1.0) then
					return true
				end
			end
			break
		end
	end
	return false
end

function AutoLevel.startQuest(entry)
	if not entry then return false end
	AutoLevel.lastQuestAttempt = os.clock()

	local ok = tryStartRemote(entry)
	if not ok then
		-- một số bản dùng tên quest dạng bảng: {Name = ..., Index = ...}
		local ok2, result2 = RemoteBridge.invoke(Config.get("remote.questStart", "StartQuest"), { entry.quest, entry.index or 1 })
		ok = ok2 and result2 ~= false
	end
	if not ok then
		ok = tryStartViaNpc(entry)
	end

	if ok then
		AutoLevel.currentQuestEntry = entry
		AutoFarm.setQuestMob(entry.mob)
		Logger.success("AutoLevel", string.format("Đã nhận nhiệm vụ %s (cấp %d)", entry.quest, entry.level))
	else
		QuestDatabase.markFailed(entry)
		Logger.warn("AutoLevel", "Không nhận được nhiệm vụ: " .. tostring(entry.quest))
	end
	return ok
end

function AutoLevel.pickQuest()
	local level = State.values.level or 1
	local sea = State.values.sea or 1
	local candidates = QuestDatabase.candidates(level, sea)
	if #candidates == 0 then return nil end
	return candidates[1]
end

-- Chuyển Sea: chỉ làm khi đủ cấp, và chỉ bấm các nút có sẵn của game
function AutoLevel.trySeaTransition()
	local level = State.values.level or 1
	local sea = State.values.sea or 1
	local sea2Level = Config.get("kaitun.sea2Level", 700)
	local sea3Level = Config.get("kaitun.sea3Level", 1500)

	local targetSea = sea
	if sea == 1 and level >= sea2Level then targetSea = 2
	elseif sea == 2 and level >= sea3Level then targetSea = 3 end
	if targetSea == sea then return false end

	if os.clock() - AutoLevel.lastSeaCheck < 15 then return false end
	AutoLevel.lastSeaCheck = os.clock()

	local labels = { "Sea " .. tostring(targetSea), "Next Sea", "Travel", "Sail", "Set Sail" }
	for _, label in ipairs(labels) do
		if UiDriver.clickText(label, 0.5) then
			Logger.info("AutoLevel", "Đã bấm chuyển Sea: " .. label)
			return true
		end
	end

	if not AutoLevel.seaBlocked then
		AutoLevel.seaBlocked = true
		Logger.warn("AutoLevel", string.format("Đủ cấp chuyển Sea %d nhưng không thấy nút đi Sea tự động - hãy đi thủ công (trạng thái vẫn lưu).", targetSea))
	end
	return false
end

function AutoLevel.saveProgress(force)
	if not Config.get("kaitun.saveProgress", true) then return end
	local now = os.clock()
	if not force and now - AutoLevel.lastSaveAt < 15 then return end
	AutoLevel.lastSaveAt = now

	Config.set("progress.level", State.values.level or 1)
	Config.set("progress.sea", State.values.sea or 1)
	Config.set("progress.quest", AutoLevel.currentQuestEntry and AutoLevel.currentQuestEntry.quest or "")
	Config.set("progress.questsDone", QuestTracker.completedCount)
	Config.save()
end

function AutoLevel.tick()
	if not State.isAlive() then
		AutoLevel.status = "respawn"
		if Config.get("kaitun.resumeAfterRespawn", true) then
			AutoLevel.respawnWait = true
			Combat.clearTarget()
		end
		return
	end
	if AutoLevel.respawnWait then
		AutoLevel.respawnWait = false
		Logger.success("AutoLevel", "Đã hồi sinh, tự động cày tiếp.")
	end

	QuestTracker.refresh()
	AutoLevel.trySeaTransition()

	local level = State.values.level or 1
	local sea = State.values.sea or 1
	local quest = QuestTracker.current

	-- Nhiệm vụ hiện tại có hợp lệ với cấp/sea không?
	local needNew = true
	if quest and not quest.unknown then
		local entry = QuestDatabase.byQuestName(quest.signature and string.match(quest.signature, "^(.-)|") or "")
		if entry and entry.sea == sea and (quest.goal or 0) > 0 then
			needNew = false
			AutoLevel.currentQuestEntry = entry
			AutoFarm.setQuestMob(entry.mob)
		end
	end

	if needNew then
		if os.clock() - AutoLevel.lastQuestAttempt > 6 then
			local entry = AutoLevel.pickQuest()
			if entry then
				AutoLevel.status = "quest"
				AutoLevel.questAttempts = AutoLevel.questAttempts + 1
				AutoLevel.startQuest(entry)
			else
				AutoLevel.status = "no-quest-data"
			end
		end
	else
		AutoLevel.status = "farming"
		if Config.get("kaitun.autoLevel", true) then
			AutoFarm.tick()
		end
	end

	AutoLevel.saveProgress()
end

function AutoLevel.getStatus()
	if AutoLevel.status == "farming" then
		local farmStatus, targetName = AutoFarm.getStatus()
		return string.format("%s → %s", farmStatus, targetName)
	end
	return AutoLevel.status
end

Logger.debug("AutoLevel", "Lõi kaitun sẵn sàng.")
return AutoLevel

end)

-- ============ Modules/BossHunter.lua ============
__define("Modules.BossHunter", function()
--[[
	BossHunter.lua
	Tự tìm và đánh Boss theo Sea hiện tại:
	  - Quét workspace theo tên Boss trong EnemyDatabase.BOSSES
	  - Ưu tiên Boss có vật phẩm chưa sở hữu (đối chiếu Inventory)
	  - Đánh bằng Combat (chiến thuật burst) + né theo máu
	  - Ghi nhận Boss đã hạ, thống kê phần thưởng rơi
	  - Tự săn lại khi Boss hồi sinh / thua quá số lần
	  - Theo dõi danh sách Boss đã đánh, thời gian hạ gần nhất
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Util = __req("Core.Util")
local Movement = __req("Modules.Movement")
local Combat = __req("Modules.Combat")
local EnemyDatabase = __req("Game.EnemyDatabase")
local Inventory = __req("Modules.Inventory")

local BossHunter = {}

BossHunter.status = "idle"
BossHunter.currentBoss = nil
BossHunter.attempts = {}
BossHunter.killed = {}
BossHunter.rewards = {}
BossHunter.totalKills = 0
BossHunter.lastScanAt = 0
BossHunter.candidates = {}
BossHunter.lastKillAt = 0

local function bossEntry(name)
	return EnemyDatabase.findBoss(name)
end

function BossHunter.isMissingDrop(entry)
	if not entry or not entry.drops then return false end
	local owned = Inventory.ownedNames()
	for _, drop in ipairs(entry.drops) do
		local key = string.lower(drop)
		if not owned[key] then return true end
	end
	return false
end

function BossHunter.scanBosses()
	local out = {}
	local sea = State.values.sea or 1
	local level = State.values.level or 1
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") then
			local entry = bossEntry(model.Name)
			if entry and entry.sea == sea then
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
				if humanoid and humanoid.Health > 0 and root then
					table.insert(out, {
						model = model,
						entry = entry,
						hp = humanoid.Health,
						maxHp = humanoid.MaxHealth,
						position = root.Position,
						missing = BossHunter.isMissingDrop(entry),
						outOfLevel = entry.level > level + 300,
					})
				end
			end
		end
	end
	table.sort(out, function(a, b)
		if a.missing ~= b.missing then return a.missing end
		return a.entry.level < b.entry.level
	end)
	BossHunter.candidates = out
	return out
end

function BossHunter.pickTarget()
	local list = BossHunter.scanBosses()
	if #list == 0 then return nil end

	local position = State.getCharacterPosition()
	if not position then return list[1].model end

	local selected = Config.get("boss.selected", {})
	local useSelected = #selected > 0

	local best = nil
	local bestScore = -math.huge
	for _, item in ipairs(list) do
		local score = 0
		if item.missing and Config.get("boss.priorityMissingItems", true) then score = score + 100 end
		if not item.outOfLevel then score = score + 30 end
		if useSelected and Util.contains(selected, item.entry.name) then score = score + 80 end
		if BossHunter.killed[item.entry.name] == nil then score = score + 20 end
		score = score - Util.distance(position, item.position) * 0.05
		if score > bestScore then
			best = item
			bestScore = score
		end
	end
	return best and best.model or nil
end

function BossHunter.collectDrops(aroundPosition)
	if not aroundPosition then return 0 end
	local collected = 0
	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("ProximityPrompt") and descendant.Enabled then
			local base = descendant:FindFirstAncestorWhichIsA("BasePart") or descendant.Parent
			if base and base:IsA("BasePart") and Util.distance(base.Position, aroundPosition) < 80 then
				if not EnemyDatabase.findMob(descendant.Parent and descendant.Parent.Name or "") then
					Movement.moveTo(base.Position, { timeout = 5, tolerance = 6 })
					if descendant:IsA("ProximityPrompt") then
						-- dùng InputHoldBegin/End để kích hoạt hợp lệ
						pcall(function()
							descendant:InputHoldBegin()
							task.wait(tonumber(descendant.HoldDuration) or 0)
							descendant:InputHoldEnd()
						end)
						collected = collected + 1
					end
				end
			end
		end
	end
	return collected
end

function BossHunter.tick()
	if not State.isAlive() then
		BossHunter.status = "dead"
		return
	end

	local now = os.clock()
	if now - BossHunter.lastScanAt < Config.get("boss.scanInterval", 2) then
		if Combat.target and Combat.isAlive(Combat.target) then
			Combat.attack()
		end
		return
	end
	BossHunter.lastScanAt = os.clock()

	local target = Combat.target
	if not Combat.isAlive(target) then
		local killed, name = Combat.checkKill()
		if killed then
			local entry = bossEntry(name)
			BossHunter.totalKills = BossHunter.totalKills + 1
			BossHunter.killed[name] = os.time()
			BossHunter.lastKillAt = os.clock()
			if entry then
				BossHunter.rewards[name] = BossHunter.rewards[name] or { kills = 0, drops = {} }
				BossHunter.rewards[name].kills = BossHunter.rewards[name].kills + 1
				for _, drop in ipairs(entry.drops or {}) do
					BossHunter.rewards[name].drops[drop] = true
				end
			end
			Logger.success("Boss", string.format("Hạ Boss %s (tổng %d)", tostring(name), BossHunter.totalKills))
			-- thu nhặt đồ rơi quanh vị trí người chơi
			BossHunter.collectDrops(State.getCharacterPosition())
		end
		target = BossHunter.pickTarget()
		if target then
			Combat.setTarget(target)
			local entry = bossEntry(target.Name)
			BossHunter.status = "fighting"
			Logger.info("Boss", "Đang săn: " .. target.Name)
		else
			BossHunter.status = "searching"
			Combat.clearTarget()
		end
	end

	if Combat.target then
		local root = State.getCharacterPosition()
		local targetRoot = Combat.target:FindFirstChild("HumanoidRootPart") or Combat.target.PrimaryPart
		if root and targetRoot then
			local distance = Util.flatDistance(root, targetRoot.Position)
			if distance > Config.get("farm.attackRange", 14) * 0.85 then
				Movement.moveTo(targetRoot.Position, { timeout = 4, tolerance = 10 })
			end
		end
		Combat.attack()
	end
end

function BossHunter.getStatus()
	if BossHunter.status == "fighting" and Combat.target then
		return "fighting " .. Combat.target.Name
	end
	return BossHunter.status
end

function BossHunter.checklist(sea)
	local out = {}
	for _, entry in ipairs(EnemyDatabase.bossesForSea(sea or State.values.sea or 1)) do
		table.insert(out, {
			name = entry.name,
			level = entry.level,
			killed = BossHunter.killed[entry.name] ~= nil,
			dropMissing = BossHunter.isMissingDrop(entry),
		})
	end
	return out
end

Logger.debug("Boss", "Boss Hunter sẵn sàng.")
return BossHunter

end)

-- ============ Modules/Combat.lua ============
__define("Modules.Combat", function()
--[[
	Combat.lua
	Bộ chiến đấu dùng chung cho Farm / Boss / PvP:
	  - Quét mục tiêu quanh người chơi (Model có Humanoid, còn sống, không phải mình)
	  - Phân loại: boss / quái thường / người chơi
	  - Tự trang bị vũ khí mạnh nhất đang có (kiếm > trái > súng > tay không)
	  - Bật Haki (Buso / Ken) nếu có nút hoặc remote tương ứng
	  - Ra đòn: ưu tiên phím skill, không có cầu nối phím thì tool:Activate()
	  - Tự hồi máu khi thấp, tự né theo hướng ngang (strafe) trong phạm vi hợp lệ
	  - Điều chỉnh chiến thuật: balanced / burst (boss) / evasive (người chơi)

	KHÔNG dùng teleport, KHÔNG sửa vị trí, KHÔNG gọi remote lạ.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local Util = __req("Core.Util")
local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local Signal = __req("Core.Signal")
local State = __req("Core.State")
local RemoteBridge = __req("Net.RemoteBridge")
local InputBridge = __req("Net.InputBridge")
local UiDriver = __req("Net.UiDriver")
local Movement = __req("Modules.Movement")
local EnemyDatabase = __req("Game.EnemyDatabase")

local Combat = {}

Combat.target = nil
Combat.targetKind = nil
Combat.lastAttack = 0
Combat.lastSkill = 0
Combat.hakiOn = false
Combat.hakiCheckedAt = 0
Combat.kills = 0
Combat.bossKills = 0
Combat.onKill = Signal.new()
Combat.lastDamageAt = 0
Combat.lastHealth = nil
Combat.dodgeUntil = 0
Combat.dodgeVector = nil
Combat.stats = { attacks = 0, skills = 0, kills = 0, heals = 0, dodges = 0 }

local function isLocalCharacter(model)
	return model == LocalPlayer.Character
end

local function humanoidOf(model)
	if not model then return nil end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then return humanoid end
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root.Parent then
		return root.Parent:FindFirstChildOfClass("Humanoid")
	end
	return nil
end

function Combat.classify(model)
	if not model then return nil end
	local name = tostring(model.Name)
	local boss = EnemyDatabase.findBoss(name)
	if boss then return "boss", boss end
	local mob = EnemyDatabase.findMob(name)
	if mob then return "mob", mob end
	if Players:GetPlayerFromCharacter(model) then return "player", nil end
	return "unknown", nil
end

-- Trả về model gần nhất thoả điều kiện
function Combat.findNearest(options)
	options = options or {}
	local radius = options.radius or Config.get("farm.radius", 260)
	local position = State.getCharacterPosition()
	if not position then return nil end

	local acceptKinds = options.kinds or { boss = true, mob = true, unknown = true, player = false }
	local nameFilter = options.names
	local best = nil
	local bestDistance = math.huge

	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and not isLocalCharacter(model) then
			local humanoid = humanoidOf(model)
			if humanoid and humanoid.Health > 0 then
				local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
				if root and root:IsA("BasePart") then
					local kind = Combat.classify(model)
					local accepted = acceptKinds[kind] == true
					if accepted then
						local nameOk = true
						if nameFilter then
							nameOk = false
							local lowerName = string.lower(model.Name)
							for _, wanted in ipairs(nameFilter) do
								if string.find(lowerName, string.lower(wanted), 1, true) then
									nameOk = true
									break
								end
							end
						end
						if nameOk then
							local distance = (root.Position - position).Magnitude
							if distance <= radius and distance < bestDistance then
								best = model
								bestDistance = distance
							end
						end
					end
				end
			end
		end
	end
	return best, bestDistance
end

function Combat.isAlive(model)
	if not model or not model.Parent then return false end
	local humanoid = humanoidOf(model)
	return humanoid ~= nil and humanoid.Health > 0
end

function Combat.setTarget(model)
	if not model then
		Combat.target = nil
		Combat.targetKind = nil
		return
	end
	Combat.target = model
	Combat.targetKind = Combat.classify(model)
	Logger.debug("Combat", string.format("Mục tiêu: %s (%s)", model.Name, tostring(Combat.targetKind)))
end

function Combat.clearTarget()
	Combat.target = nil
	Combat.targetKind = nil
end

-- Chấm điểm vũ khí theo loại ưu tiên trong Config + mastery
local function weaponScore(tool)
	local name = string.lower(tool.Name)
	local score = 0
	local priority = Config.get("combat.weaponPriority", { "sword", "fruit", "gun", "melee" })
	local weights = { sword = 40, fruit = 30, gun = 20, melee = 10 }
	local kind = "melee"
	if string.find(name, "fruit", 1, true) or string.find(name, "blox fruit", 1, true) then kind = "fruit"
	elseif string.find(name, "sword", 1, true) or string.find(name, "katana", 1, true)
		or string.find(name, "blade", 1, true) or string.find(name, "saber", 1, true)
		or string.find(name, "cutlass", 1, true) or string.find(name, "scythe", 1, true) then kind = "sword"
	elseif string.find(name, "gun", 1, true) or string.find(name, "pistol", 1, true)
		or string.find(name, "rifle", 1, true) or string.find(name, "musket", 1, true)
		or string.find(name, "flintlock", 1, true) or string.find(name, "bow", 1, true) then kind = "gun"
	end
	score = score + (weights[kind] or 0)

	local index = Util.indexOf(priority, kind)
	if index then
		score = score + (10 - index) * 5
	end

	local mastery = tool:GetAttribute("Mastery")
	if type(mastery) == "number" then score = score + mastery * 0.1 end
	return score, kind
end

function Combat.getBestWeapon()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if not backpack then return nil end
	if not InputBridge.available then InputBridge.detect() end

	local best = nil
	local bestScore = -math.huge
	for _, child in ipairs(backpack:GetChildren()) do
		if child:IsA("Tool") then
			local score = weaponScore(child)
			if score > bestScore then
				best = child
				bestScore = score
			end
		end
	end
	return best, bestScore
end

function Combat.equipBestWeapon()
	if not Config.get("combat.autoEquip", true) then return false end
	local humanoid = State.getHumanoid()
	if not humanoid then return false end
	local current = State.getEquippedTool()
	local best = Combat.getBestWeapon()
	if not best then return false end
	if current == best then return true end
	local ok = pcall(function()
		humanoid:EquipTool(best)
	end)
	if ok then
		Logger.debug("Combat", "Trang bị: " .. best.Name)
	end
	return ok
end

function Combat.setHaki(on)
	local label = on and "Aura" or "Aura"
	local ok = false
	-- ưu tiên remote (nếu game cho phép), fallback bấm nút GUI
	local remoteName = Config.get("remote.haki", "Buso")
	ok = RemoteBridge.fire(remoteName)
	if not ok then
		ok = UiDriver.clickText(label, 0.4) and true or false
	end
	if ok then
		Combat.hakiOn = on
	end
	return ok
end

function Combat.ensureHaki()
	if not Config.get("combat.autoHaki", true) then return end
	if Combat.hakiOn then return end
	if os.clock() - Combat.hakiCheckedAt < 5 then return end
	Combat.hakiCheckedAt = os.clock()
	Combat.setHaki(true)
end

function Combat.getTactic()
	if Combat.targetKind == "boss" then
		return Config.get(string.format("combat.tactics.boss"), "burst")
	elseif Combat.targetKind == "player" then
		return Config.get(string.format("combat.tactics.player"), "evasive")
	end
	return Config.get("combat.tactics.default", "balanced")
end

-- Tránh đòn: đi ngang quanh mục tiêu (hợp lệ, dùng MoveTo)
function Combat.dodge()
	if os.clock() < Combat.dodgeUntil then return false end
	local target = Combat.target
	local root = State.getRootPart()
	if not target or not root then return false end
	local humanoid = State.getHumanoid()
	if not humanoid then return false end

	local targetRoot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not targetRoot then return false end

	local offset = root.Position - targetRoot.Position
	local flat = Vector3.new(offset.X, 0, offset.Z)
	if flat.Magnitude < 1 then flat = Vector3.new(1, 0, 0) end
	local perpendicular = Vector3.new(-flat.Unit.Z, 0, flat.Unit.X)
	local direction = (math.random() < 0.5) and 1 or -1
	local destination = root.Position + perpendicular * direction * 12

	pcall(function()
		humanoid:MoveTo(destination)
	end)
	Combat.dodgeUntil = os.clock() + 0.45
	Combat.stats.dodges = Combat.stats.dodges + 1
	return true
end

function Combat.tryHeal()
	if not Config.get("combat.autoHeal", true) then return false end
	local humanoid = State.getHumanoid()
	if not humanoid then return false end
	local threshold = Config.get("combat.healThreshold", 35)
	if humanoid.Health > humanoid.MaxHealth * (threshold / 100) then return false end

	-- các cách hồi máu hợp lệ: vật phẩm trong backpack (Food / Potion), hoặc kỹ năng trái
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool:IsA("Tool") and string.find(string.lower(tool.Name), "potion", 1, true) then
				local ok = pcall(function()
					humanoid:EquipTool(tool)
					tool:Activate()
				end)
				if ok then
					Combat.stats.heals = Combat.stats.heals + 1
					Logger.info("Combat", "Dùng hồi máu: " .. tool.Name)
					return true
				end
			end
		end
	end

	-- dùng kỹ năng hồi máu nếu có (phím đầu tiên chưa dùng)
	if InputBridge.available then
		local keys = Config.get("combat.skillKeys", { "Z", "X", "C", "V" })
		if keys[#keys] then
			Combat.stats.heals = Combat.stats.heals + 1
			return InputBridge.press(keys[#keys], 0.05)
		end
	end
	return false
end

local function activateTool()
	local tool = State.getEquippedTool()
	if tool then
		local ok = pcall(function()
			tool:Activate()
		end)
		return ok
	end
	return false
end

function Combat.attack()
	local target = Combat.target
	if not Combat.isAlive(target) then
		if target then Combat.clearTarget() end
		return false
	end

	local now = os.clock()
	local attackInterval = Config.get("combat.attackInterval", 0.18)
	if now - Combat.lastAttack < attackInterval then return false end
	Combat.lastAttack = now

	local myRoot = State.getRootPart()
	local targetRoot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not myRoot or not targetRoot then return false end

	local attackRange = Config.get("farm.attackRange", 14)
	local distance = Util.flatDistance(myRoot.Position, targetRoot.Position)

	if distance > attackRange then
		local chase = Config.get("farm.chaseRange", 40)
		if distance <= chase then
			Movement.moveTo(targetRoot.Position, { timeout = 2, tolerance = attackRange * 0.7 })
		end
		return false
	end

	local tactic = Combat.getTactic()
	if tactic == "evasive" and distance < attackRange * 0.5 then
		Combat.dodge()
	end

	-- đảm bảo hướng mặt về mục tiêu để đòn đánh trúng
	pcall(function()
		local look = Vector3.new(targetRoot.Position.X, myRoot.Position.Y, targetRoot.Position.Z)
		if (look - myRoot.Position).Magnitude > 0.1 then
			myRoot.CFrame = CFrame.lookAt(myRoot.Position, look)
		end
	end)

	Combat.ensureHaki()
	if Combat.tryHeal() then return true end
	Combat.equipBestWeapon()

	local pressed = false
	local skillDelay = Config.get("combat.skillCooldown", 0.45)
	if now - Combat.lastSkill >= skillDelay then
		Combat.lastSkill = now
		local keys = Config.get("combat.skillKeys", { "Z", "X", "C", "V" })
		local skillCount = (tactic == "burst") and #keys or math.max(1, math.floor(#keys / 2))
		local startIndex = math.random(1, math.max(1, #keys))
		for offset = 0, skillCount - 1 do
			local key = keys[((startIndex + offset - 1) % #keys) + 1]
			if key and InputBridge.press(key, 0.05) then
				pressed = true
				Combat.stats.skills = Combat.stats.skills + 1
			end
		end
	end

	if not pressed then
		pressed = activateTool()
		if pressed then Combat.stats.attacks = Combat.stats.attacks + 1 end
	end
	return pressed
end

function Combat.ensureTarget(options)
	options = options or {}
	if Combat.isAlive(Combat.target) then return Combat.target end
	Combat.clearTarget()
	local acceptedKinds = options.kinds or { boss = true, mob = true, unknown = true }
	local model, distance = Combat.findNearest({
		kinds = acceptedKinds,
		names = options.names,
		radius = options.radius,
	})
	if model then
		Combat.setTarget(model)
		return model, distance
	end
	return nil
end

-- Theo dõi máu để phát hiện bị đánh & kích hoạt né
function Combat.monitorHealth()
	local humanoid = State.getHumanoid()
	if not humanoid then return end
	if Combat.lastHealth and humanoid.Health < Combat.lastHealth - 1 then
		Combat.lastDamageAt = os.clock()
		if Config.get("combat.retreatWhenLow", true) then
			local ratio = humanoid.Health / math.max(humanoid.MaxHealth, 1)
			if ratio < 0.35 then Combat.dodge() end
		end
	end
	Combat.lastHealth = humanoid.Health
end

function Combat.detectionSummary()
	return {
		hasTarget = Combat.target ~= nil,
		targetName = Combat.target and Combat.target.Name or "—",
		targetKind = Combat.targetKind or "—",
		tactic = Combat.getTactic(),
		haki = Combat.hakiOn,
		stats = Combat.stats,
		inputMode = InputBridge.mode,
	}
end

-- Tự phát hiện mục tiêu chết để cộng dồn thống kê
function Combat.checkKill()
	if Combat.target and not Combat.isAlive(Combat.target) then
		local name = Combat.target.Name
		if Combat.targetKind == "boss" then
			Combat.bossKills = Combat.bossKills + 1
		end
		Combat.kills = Combat.kills + 1
		Combat.stats.kills = Combat.stats.kills + 1
		Combat.onKill:fire(name, Combat.targetKind)
		Logger.success("Combat", "Hạ gục: " .. name)
		Combat.clearTarget()
		return true, name
	end
	return false, nil
end

Logger.debug("Combat", "Bộ chiến đấu sẵn sàng.")
return Combat

end)

-- ============ Modules/Dashboard.lua ============
__define("Modules.Dashboard", function()
--[[
	Dashboard.lua
	Cung cấp ảnh chụp trạng thái theo thời gian thực cho GUI:
	  - Level, Sea, Beli, Fragments, Race, Fruit, Weapon, Mastery
	  - Boss đã hạ, Item đã thu thập, Quest hiện tại
	  - FPS (đếm từ Heartbeat), Ping (Stats.Network nếu có)
	  - Thống kê phiên (thời gian chạy, số quái, số nhiệm vụ, lịch sử tiến trình)
	  - Trạng thái từng module (ModuleManager.statusList)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local ModuleManager = __req("Core.ModuleManager")
local Util = __req("Core.Util")
local Combat = __req("Modules.Combat")
local QuestTracker = __req("Modules.QuestTracker")
local Inventory = __req("Modules.Inventory")
local BossHunter = __req("Modules.BossHunter")
local ItemCollector = __req("Modules.ItemCollector")
local FruitMaster = __req("Modules.FruitMaster")
local Mastery = __req("Modules.Mastery")
local RaceMaster = __req("Modules.RaceMaster")
local Pvp = __req("Modules.Pvp")
local AiBrain = __req("Modules.AiBrain")

local Dashboard = {}

Dashboard.startedAt = os.time()
Dashboard.fps = 60
Dashboard.frameCount = 0
Dashboard.fpsWindowStart = os.clock()
Dashboard.ping = nil
Dashboard.history = {}
Dashboard.historyMax = 120
Dashboard.lastHistoryAt = 0
Dashboard.levelHistory = {}
Dashboard.lastLevelRecord = nil
Dashboard.running = false

function Dashboard.start()
	if Dashboard.running then return end
	Dashboard.running = true
	Dashboard.startedAt = os.time()

	RunService.Heartbeat:Connect(function()
		Dashboard.frameCount = Dashboard.frameCount + 1
		local now = os.clock()
		if now - Dashboard.fpsWindowStart >= 1 then
			Dashboard.fps = math.floor(Dashboard.frameCount / (now - Dashboard.fpsWindowStart) + 0.5)
			Dashboard.frameCount = 0
			Dashboard.fpsWindowStart = now

			local ok, value = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)
			if ok and type(value) == "number" then
				Dashboard.ping = math.floor(value)
			end
		end
	end)

	task.spawn(function()
		while Dashboard.running do
			Dashboard.pushHistory()
			task.wait(5)
		end
	end)
	Logger.info("Dashboard", "Bảng điều khiển trực tiếp đã chạy.")
end

function Dashboard.pushHistory()
	local values = State.values
	local entry = {
		at = os.time(),
		level = values.level or 1,
		beli = values.beli or 0,
		sea = values.sea or 1,
		bossKills = BossHunter.totalKills or 0,
		items = (ItemCollector.totalPicked or 0) + (Inventory.totalCollected or 0),
		quests = QuestTracker.completedCount or 0,
	}
	table.insert(Dashboard.history, entry)
	if #Dashboard.history > Dashboard.historyMax then table.remove(Dashboard.history, 1) end
end

function Dashboard.snapshot()
	State.refresh()

	local sessionSeconds = os.time() - Dashboard.startedAt
	local quest = QuestTracker.summary()
	local fruit = FruitMaster.summary()
	local mastery = Mastery.summary()
	local race = RaceMaster.summary()

	return {
		level = State.values.level or 1,
		exp = State.values.exp or 0,
		sea = State.values.sea or 1,
		beli = State.values.beli,
		fragments = State.values.fragments,
		race = State.values.race or "?",
		fruit = State.values.fruit or (fruit.current or "?"),
		weapon = State.values.weapon or "—",
		mastery = State.values.mastery or 0,
		masteryInfo = mastery,
		hp = State.values.hp or 0,
		maxHp = State.values.maxHp or 0,
		alive = State.values.alive == true,
		fps = Dashboard.fps,
		ping = Dashboard.ping,
		bossKills = BossHunter.totalKills or 0,
		bossKilledList = BossHunter.killed,
		items = (ItemCollector.totalPicked or 0) + (Inventory.totalCollected or 0),
		inventory = Inventory.summary(),
		quest = quest,
		raceProgress = race,
		fruitInfo = fruit,
		modules = ModuleManager.statusList(),
		ai = AiBrain.summary(),
		pvp = Pvp.summary(),
		session = {
			seconds = sessionSeconds,
			timeText = Util.formatTime(sessionSeconds),
			kills = Combat.kills or 0,
			bossKills = Combat.bossKills or 0,
			attacks = Combat.stats.attacks or 0,
			skills = Combat.stats.skills or 0,
			quests = QuestTracker.completedCount or 0,
		},
		history = Dashboard.history,
		config = {
			master = Config.get("general.master", false),
			safeMode = Config.get("general.safeMode", false),
			theme = Config.get("general.theme", "crimson"),
		},
	}
end

Logger.debug("Dashboard", "Module Dashboard sẵn sàng.")
return Dashboard

end)

-- ============ Modules/FruitMaster.lua ============
__define("Modules.FruitMaster", function()
--[[
	FruitMaster.lua
	Quản lý trái cây (chỉ theo dõi + gợi ý, KHÔNG tự giao dịch, KHÔNG bán/gửi trái):
	  - Theo dõi trái đang cầm / trong inventory (tên trái -> Inventory)
	  - Theo dõi trạng thái thức tỉnh (dò attribute/nút "Awaken" trên GUI)
	  - Theo dõi Mastery của trái (State.values.mastery nếu đang equip)
	  - Đề xuất trái phù hợp theo cấp (bảng SUGGESTIONS)
	  - Ước lượng giá trị giao dịch (bảng giá tham khảo, chỉ để tham khảo)
	  - Mọi hành động mất trái (đổi trái, rơi, bán) đều không tự thực hiện
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Inventory = __req("Modules.Inventory")
local ShopDatabase = __req("Game.ShopDatabase")

local FruitMaster = {}

FruitMaster.status = "idle"
FruitMaster.fruitOwned = {}
FruitMaster.awakened = {}
FruitMaster.lastScanAt = 0

FruitMaster.SUGGESTIONS = {
	{ maxLevel = 300,  name = "Light",    reason = "Bay nhanh, đánh xa — leo cấp mượt" },
	{ maxLevel = 700,  name = "Magma",    reason = "Sát thương cao, dọn quái đông" },
	{ maxLevel = 1200, name = "Buddha",   reason = "To lớn, đánh bao quát" },
	{ maxLevel = 1800, name = "Dough",    reason = "Combo nguy hiểm, PvP tốt" },
	{ maxLevel = 9999, name = "Leopard",  reason = "Di chuyển nhanh, đánh mạnh" },
}

local function detectAwakened()
	local gui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then return false end
	for _, descendant in ipairs(gui:GetDescendants()) do
		if descendant:IsA("TextLabel") and descendant.Visible then
			local text = string.lower(tostring(descendant.Text or ""))
			if string.find(text, "awaken", 1, true) then
				if string.find(text, "unawaken", 1, true) or string.find(text, "not", 1, true) then
					return false
				end
				return true
			end
		end
	end
	return false
end

function FruitMaster.scan()
	FruitMaster.lastScanAt = os.clock()
	local owned = Inventory.ownedList()
	FruitMaster.fruitOwned = {}
	for _, name in ipairs(owned) do
		local lower = string.lower(name)
		if string.find(lower, "fruit", 1, true) then
			local clean = string.gsub(name, "%s*Fruit$", "")
			FruitMaster.fruitOwned[clean] = true
		else
			for _, fruitName in ipairs(ShopDatabase.FRUITS) do
				if string.lower(fruitName.name) == lower then
					FruitMaster.fruitOwned[fruitName.name] = true
					break
				end
			end
		end
	end
	local current = State.values.fruit
	if current and current ~= "?" and current ~= "—" then
		FruitMaster.fruitOwned[current] = true
	end
	FruitMaster.awakened[State.values.fruit or "?"] = detectAwakened()
	return FruitMaster.fruitOwned
end

function FruitMaster.suggest()
	local level = State.values.level or 1
	for _, suggestion in ipairs(FruitMaster.SUGGESTIONS) do
		if level <= suggestion.maxLevel then
			return suggestion
		end
	end
	return FruitMaster.SUGGESTIONS[#FruitMaster.SUGGESTIONS]
end

function FruitMaster.valueOf(name)
	local entry = ShopDatabase.findFruit(name)
	if entry then return entry.price or 0 end
	return 0
end

function FruitMaster.summary()
	if os.clock() - FruitMaster.lastScanAt > 5 then FruitMaster.scan() end
	local owned = {}
	for name in pairs(FruitMaster.fruitOwned) do table.insert(owned, name) end
	table.sort(owned)
	return {
		current = State.values.fruit or "?",
		owned = owned,
		awakened = FruitMaster.awakened[State.values.fruit or "?"] == true,
		mastery = State.values.mastery,
		suggestion = FruitMaster.suggest(),
		ownedCount = #owned,
	}
end

function FruitMaster.tick()
	FruitMaster.scan()
	FruitMaster.status = "đang theo dõi"
end

Logger.debug("Fruit", "Fruit Master sẵn sàng.")
return FruitMaster

end)

-- ============ Modules/Inventory.lua ============
__define("Modules.Inventory", function()
--[[
	Inventory.lua
	Quản lý toàn bộ Inventory mà không cần gửi gì lên server:
	  - Quét Backpack + Tool đang cầm
	  - Nếu game có remote GetInventory thì gộp thêm dữ liệu trả về
	  - Phân loại theo ItemDatabase (sword / gun / accessory / material / fruit / fightingStyle)
	  - Đếm số lượng, đánh dấu vật phẩm hiếm (kiếm, súng, phụ kiện, trái)
	  - Cảnh báo khi gần đầy (so với ngưỡng inventoryLimit)
	  - Phát hiện hành động có nguy cơ mất vật phẩm (bán / vứt / rơi trái) => cảnh báo
	  - Cung cấp danh sách đã sở hữu cho các checklist 100%
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local Signal = __req("Core.Signal")
local RemoteBridge = __req("Net.RemoteBridge")
local ItemDatabase = __req("Game.ItemDatabase")

local Inventory = {}

Inventory.items = {}
Inventory.counts = {}
Inventory.lastScanAt = 0
Inventory.scanInterval = 1.0
Inventory.limitWarned = false
Inventory.onChanged = Signal.new()
Inventory.collected = {}
Inventory.totalCollected = 0

local function addItem(name, count, source)
	if type(name) ~= "string" or #name == 0 then return end
	count = math.max(1, math.floor(tonumber(count) or 1))
	Inventory.counts[name] = (Inventory.counts[name] or 0) + count
	table.insert(Inventory.items, {
		name = name,
		count = count,
		source = source,
		category = ItemDatabase.categoryOf(name) or "other",
	})
end

function Inventory.scanBackpack()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") then
				local count = 1
				pcall(function()
					if child:FindFirstChild("Count") then count = tonumber(child.Count.Value) or 1 end
				end)
				addItem(child.Name, count, "backpack")
			end
		end
	end

	local character = LocalPlayer.Character
	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				addItem(child.Name, 1, "equipped")
			end
		end
	end
end

function Inventory.scanRemote()
	local ok, result = RemoteBridge.invoke(Config.get("remote.inventory", "GetInventory"))
	if not ok or type(result) ~= "table" then return end

	for key, value in pairs(result) do
		if type(key) == "string" then
			if type(value) == "number" then
				addItem(key, value, "remote")
			elseif value == true then
				addItem(key, 1, "remote")
			elseif type(value) == "table" then
				local name = value.Name or value.name or key
				local count = tonumber(value.Count or value.count or value.Quantity) or 1
				addItem(tostring(name), count, "remote")
			end
		elseif type(value) == "string" then
			addItem(value, 1, "remote")
		end
	end
end

-- Fallback: đọc text trong GUI túi đồ (nếu remote không có)
function Inventory.scanGui()
	local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not gui then return end
	for _, descendant in ipairs(gui:GetDescendants()) do
		if descendant:IsA("TextLabel") and descendant.Visible then
			local text = tostring(descendant.Text or "")
			local name = string.match(text, "^(.-)%s*[x×]%s*%d+$")
			if name and #name > 1 then
				local count = tonumber(string.match(text, "([x×])%s*(%d+)$"))
				addItem(name, count or 1, "gui")
			end
		end
	end
end

function Inventory.scan(force)
	local now = os.clock()
	if not force and now - Inventory.lastScanAt < Inventory.scanInterval then
		return Inventory.items
	end
	Inventory.lastScanAt = now
	Inventory.items = {}
	Inventory.counts = {}

	Inventory.scanBackpack()
	Inventory.scanRemote()
	if #Inventory.items == 0 then
		Inventory.scanGui()
	end

	-- cảnh báo gần đầy
	local limit = Config.get("items.inventoryLimit", 200)
	local total = #Inventory.items
	if Config.get("items.alertFull", true) and total >= limit * 0.9 then
		if not Inventory.limitWarned then
			Inventory.limitWarned = true
			Logger.warn("Inventory", string.format("Túi đồ gần đầy (%d/%d) — cân nhắc dọn bớt.", total, limit))
		end
	else
		Inventory.limitWarned = false
	end

	Inventory.onChanged:fire(Inventory.items)
	return Inventory.items
end

function Inventory.ownedNames()
	if #Inventory.items == 0 then Inventory.scan(true) end
	local out = {}
	for name in pairs(Inventory.counts) do
		out[string.lower(name)] = true
	end
	return out
end

function Inventory.ownedList()
	local out = {}
	for name in pairs(Inventory.counts) do table.insert(out, name) end
	table.sort(out)
	return out
end

function Inventory.countOf(name)
	if type(name) ~= "string" then return 0 end
	local lower = string.lower(name)
	local total = 0
	for owned, count in pairs(Inventory.counts) do
		if string.find(string.lower(owned), lower, 1, true) then
			total = total + count
		end
	end
	return total
end

function Inventory.has(name)
	return Inventory.countOf(name) > 0
end

function Inventory.byCategory()
	local out = {}
	for _, item in ipairs(Inventory.items) do
		out[item.category] = out[item.category] or {}
		table.insert(out[item.category], item)
	end
	return out
end

function Inventory.rareItems()
	local out = {}
	for _, item in ipairs(Inventory.items) do
		if item.category == "swords" or item.category == "guns" or item.category == "accessories"
			or item.category == "fruits" or item.category == "fightingStyles" then
			table.insert(out, item)
		end
	end
	return out
end

function Inventory.summary()
	local counts = {}
	for _, item in ipairs(Inventory.items) do
		counts[item.category] = (counts[item.category] or 0) + 1
	end
	return {
		total = #Inventory.items,
		byCategory = counts,
		lastScanAt = Inventory.lastScanAt,
	}
end

-- Cảnh báo trước hành động có nguy cơ mất item (bán / vứt / trao đổi)
function Inventory.warnRisky(actionName, itemName)
	local message = string.format("CẢNH BÁO: %s (%s) có thể làm mất vật phẩm — cần người chơi xác nhận.", tostring(actionName), tostring(itemName or "?"))
	Logger.warn("Inventory", message)
	Inventory.onChanged:fire("risky", message)
	return false
end

-- Ghi nhận một vật phẩm đã thu thập (dùng cho thống kê phiên)
function Inventory.noteCollected(name)
	if not name then return end
	Inventory.collected[name] = (Inventory.collected[name] or 0) + 1
	Inventory.totalCollected = Inventory.totalCollected + 1
end

Logger.debug("Inventory", "Bộ quản lý túi đồ sẵn sàng.")
return Inventory

end)

-- ============ Modules/ItemCollector.lua ============
__define("Modules.ItemCollector", function()
--[[
	ItemCollector.lua
	Tự thu thập vật phẩm rơi trong bán kính cho phép:
	  - Quét Part/Model rơi trong workspace (có Attribute/Name khớp ItemDatabase, hoặc có ProximityPrompt)
	  - Bỏ qua quái, NPC, người chơi
	  - Đi tới bằng Movement, kích hoạt ProximityPrompt nếu có (nếu không thì đi chạm là nhặt)
	  - Ghi nhận vật phẩm đã nhặt, tránh nhặt trùng không cần thiết
	  - Checklist 100% theo category và item còn thiếu
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Util = __req("Core.Util")
local Movement = __req("Modules.Movement")
local UiDriver = __req("Net.UiDriver")
local ItemDatabase = __req("Game.ItemDatabase")
local EnemyDatabase = __req("Game.EnemyDatabase")
local Inventory = __req("Modules.Inventory")

local ItemCollector = {}

ItemCollector.status = "idle"
ItemCollector.picked = {}
ItemCollector.totalPicked = 0
ItemCollector.lastScanAt = 0
ItemCollector.scanInterval = 1.2
ItemCollector.currentTarget = nil
ItemCollector.skipped = {}

local function looksLikeItemName(name)
	if ItemDatabase.isKnown(name) then return true end
	local lower = string.lower(name)
	for _, suffix in ipairs({ " fruit", " sword", " gun", " core", " ore", " scale", " fragment", " hide", " crown" }) do
		if string.find(lower, suffix, 1, true) then return true end
	end
	return false
end

local function isEnemyModel(model)
	if EnemyDatabase.findMob(model.Name) or EnemyDatabase.findBoss(model.Name) then return true end
	if Players:GetPlayerFromCharacter(model) then return true end
	if model:FindFirstChildOfClass("Humanoid") then return true end
	return false
end

local function findDrops(radius)
	local position = State.getCharacterPosition()
	if not position then return {} end
	local out = {}
	for _, descendant in ipairs(workspace:GetDescendants()) do
		local part = nil
		if descendant:IsA("BasePart") then part = descendant
		elseif descendant:IsA("Model") then
			part = descendant:FindFirstChildWhichIsA("BasePart")
		end
		if part then
			local parentModel = part:FindFirstAncestorOfClass("Model")
			local skip = false
			if parentModel and isEnemyModel(parentModel) then skip = true end
			if not skip and not isEnemyModel(part) then
				local prompt = part:FindFirstChildOfClass("ProximityPrompt")
				local known = looksLikeItemName(part.Name) or (descendant:IsA("Model") and looksLikeItemName(descendant.Name))
				if prompt and prompt.Enabled then known = true end
				if known then
					local distance = Util.distance(part.Position, position)
					if distance <= radius then
						table.insert(out, { part = part, prompt = prompt, distance = distance, name = part.Name })
					end
				end
			end
		end
	end
	table.sort(out, function(a, b) return a.distance < b.distance end)
	return out
end

function ItemCollector.scanNearby()
	return findDrops(Config.get("items.collectRadius", 140))
end

function ItemCollector.pickItem(drop)
	if not drop or not drop.part or not drop.part.Parent then return false end

	local arrived = Movement.moveTo(drop.part.Position, {
		timeout = 6,
		tolerance = 5,
		stuckTimeout = 1.5,
		maxRetries = 2,
	})
	if not arrived then return false end

	if drop.prompt and drop.prompt.Parent then
		UiDriver.usePrompt(drop.prompt, drop.prompt.HoldDuration or 0)
	else
		-- đi chạm trực tiếp vào part là cách nhặt hợp lệ khi item tự động thu
		pcall(function()
			local root = State.getRootPart()
			if root then
				local humanoid = State.getHumanoid()
				if humanoid then humanoid:MoveTo(drop.part.Position) end
			end
		end)
	end
	task.wait(0.15)
	return true
end

function ItemCollector.tick()
	if not State.isAlive() then
		ItemCollector.status = "dead"
		return
	end

	local now = os.clock()
	if now - ItemCollector.lastScanAt < ItemCollector.scanInterval then
		return
	end
	ItemCollector.lastScanAt = now

	local drops = ItemCollector.scanNearby()
	if #drops == 0 then
		ItemCollector.status = "idle"
		ItemCollector.currentTarget = nil
		return
	end

	ItemCollector.status = "collecting"
	local drop = drops[1]

	-- tránh nhặt trùng vô ích: nếu đã có >=1 và không phải vật phẩm thiếu trong checklist, vẫn nhặt nếu rẻ
	-- (game cho phép nhặt thì nhặt; chỉ bỏ qua nếu người dùng tắt collectAll)
	local missingList = ItemCollector.missingItems()
	local isMissing = false
	for _, name in ipairs(missingList) do
		if ItemDatabase.matches(drop.name, name) then isMissing = true; break end
	end

	if not isMissing and Config.get("items.collectAll", true) == false then
		ItemCollector.status = "skipping dup"
		return
	end

	ItemCollector.currentTarget = drop.name
	if ItemCollector.pickItem(drop) then
		ItemCollector.picked[drop.name] = (ItemCollector.picked[drop.name] or 0) + 1
		ItemCollector.totalPicked = ItemCollector.totalPicked + 1
		Inventory.noteCollected(drop.name)
		Logger.success("Collector", "Đã nhặt: " .. drop.name)
		Inventory.scan(true)
	end
end

function ItemCollector.missingItems()
	local owned = Inventory.ownedList()
	local out = {}
	for _, categoryName in ipairs(ItemDatabase.allCategories()) do
		local result = ItemDatabase.checklist(categoryName, owned)
		for _, name in ipairs(result.missing) do
			table.insert(out, name)
		end
	end
	return out
end

function ItemCollector.fullChecklist()
	local owned = Inventory.ownedList()
	local out = {}
	local totalItems, totalOwned = 0, 0
	for _, categoryName in ipairs(ItemDatabase.allCategories()) do
		local result = ItemDatabase.checklist(categoryName, owned)
		totalItems = totalItems + result.total
		totalOwned = totalOwned + result.countOwned
		table.insert(out, {
			category = categoryName,
			label = ItemDatabase.CATEGORIES[categoryName].label,
			missing = result.missing,
			countOwned = result.countOwned,
			total = result.total,
			percent = result.percent,
		})
	end
	return {
		categories = out,
		total = totalItems,
		owned = totalOwned,
		percent = totalItems > 0 and math.floor(totalOwned / totalItems * 100 + 0.5) or 0,
	}
end

function ItemCollector.getStatus()
	return ItemCollector.status, ItemCollector.currentTarget or "—"
end

Logger.debug("Collector", "Bộ thu thập vật phẩm sẵn sàng.")
return ItemCollector

end)

-- ============ Modules/Mastery.lua ============
__define("Modules.Mastery", function()
--[[
	Mastery.lua
	Tự luyện Mastery (Melee / Sword / Gun / Fruit):
	  - Chọn loại đang bật trong Config (mastery.melee / sword / gun / fruit)
	  - Trang bị vũ khí cùng loại tốt nhất trong túi
	  - Đánh quái gần nhất bằng Combat (dùng đúng loại vũ khí)
	  - Theo dõi Mastery (State.values.mastery hoặc attribute của tool)
	  - Đủ mốc (mastery.target) -> tự chuyển sang loại/mục tiêu kế tiếp
	  - Ghi lại lịch sử tăng mastery để tab hiển thị
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Combat = __req("Modules.Combat")
local EnemyDatabase = __req("Game.EnemyDatabase")

local Mastery = {}

Mastery.status = "idle"
Mastery.activeType = nil
Mastery.activeTool = nil
Mastery.startValue = nil
Mastery.bestValue = 0
Mastery.history = {}
Mastery.lastCheckAt = 0

Mastery.TYPES = {
	{ key = "melee", label = "Melee", keywords = { "fighting", "combat", "karate", "claw", "talon", "step", "human", "ghoul", "art" } },
	{ key = "sword", label = "Sword", keywords = { "sword", "katana", "blade", "saber", "cutlass", "scythe", "tushita", "yama", "bisento", "trident", "cane", "mace" } },
	{ key = "gun",   label = "Gun",   keywords = { "gun", "pistol", "rifle", "musket", "flintlock", "bazooka", "bow", "slingshot", "kabucha" } },
	{ key = "fruit", label = "Fruit", keywords = { "fruit", "blox fruit" } },
}

local function typeOfTool(tool)
	local name = string.lower(tool.Name)
	for _, entry in ipairs(Mastery.TYPES) do
		-- fruit/melee kiểm tra trước để tránh nhầm "Combat" với "fruit"
		for _, keyword in ipairs(entry.keywords) do
			if string.find(name, keyword, 1, true) then
				return entry.key
			end
		end
	end
	return "melee"
end

local function findToolOfType(typeKey)
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local list = {}
	if backpack then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool:IsA("Tool") and typeOfTool(tool) == typeKey then
				table.insert(list, tool)
			end
		end
	end
	local character = LocalPlayer.Character
	if character then
		for _, tool in ipairs(character:GetChildren()) do
			if tool:IsA("Tool") and typeOfTool(tool) == typeKey then
				table.insert(list, tool)
			end
		end
	end
	if #list == 0 then return nil end
	table.sort(list, function(a, b)
		local am = tonumber(a:GetAttribute("Mastery")) or 0
		local bm = tonumber(b:GetAttribute("Mastery")) or 0
		return am > bm
	end)
	return list[1]
end

function Mastery.readMastery(tool)
	if tool then
		local attribute = tool:GetAttribute("Mastery")
		if type(attribute) == "number" then return attribute end
		local node = tool:FindFirstChild("Mastery")
		if node and tonumber(node.Value) then return tonumber(node.Value) end
	end
	return tonumber(State.values.mastery) or 0
end

function Mastery.enabledTypes()
	local out = {}
	for _, entry in ipairs(Mastery.TYPES) do
		if Config.get("mastery." .. entry.key, false) == true then
			table.insert(out, entry)
		end
	end
	return out
end

function Mastery.pickActive()
	local types = Mastery.enabledTypes()
	if #types == 0 then return nil end

	local targetValue = tonumber(Config.get("mastery.target", 600)) or 600
	-- ưu tiên loại chưa đạt mốc
	for _, entry in ipairs(types) do
		local tool = findToolOfType(entry.key)
		if tool then
			local value = Mastery.readMastery(tool)
			if value < targetValue then
				return entry.key, tool, value
			end
		end
	end
	-- tất cả đã đạt -> chọn loại đầu tiên có tool
	for _, entry in ipairs(types) do
		local tool = findToolOfType(entry.key)
		if tool then return entry.key, tool, Mastery.readMastery(tool) end
	end
	return types[1].key, nil, 0
end

function Mastery.tick()
	if not State.isAlive() then
		Mastery.status = "dead"
		return
	end

	local now = os.clock()
	if now - Mastery.lastCheckAt < 1.5 then
		-- vẫn đánh tiếp nếu đã có mục tiêu
		if Combat.target and Combat.isAlive(Combat.target) then
			Combat.attack()
		end
		return
	end
	Mastery.lastCheckAt = now

	local typeKey, tool, value = Mastery.pickActive()
	if not typeKey then
		Mastery.status = "chưa chọn loại"
		return
	end

	if typeKey ~= Mastery.activeType or tool ~= Mastery.activeTool then
		Mastery.activeType = typeKey
		Mastery.activeTool = tool
		Mastery.startValue = value
		Logger.info("Mastery", "Chuyển mục tiêu mastery: " .. tostring(typeKey))
	end

	-- đeo vũ khí đúng loại
	local humanoid = State.getHumanoid()
	if tool and humanoid then
		local equipped = State.getEquippedTool()
		if equipped ~= tool then
			pcall(function() humanoid:EquipTool(tool) end)
		end
	end

	local currentValue = Mastery.readMastery(tool)
	if currentValue > Mastery.bestValue then
		Mastery.bestValue = currentValue
		table.insert(Mastery.history, { at = os.time(), type = typeKey, value = currentValue })
		if #Mastery.history > 100 then table.remove(Mastery.history, 1) end
	end

	local targetValue = tonumber(Config.get("mastery.target", 600)) or 600
	if currentValue >= targetValue then
		Mastery.status = string.format("%s đã đạt mốc %d", tostring(typeKey), targetValue)
		-- tự chọn loại tiếp theo
		local enabled = Mastery.enabledTypes()
		if #enabled <= 1 then
			Config.set("mastery." .. typeKey, false)
		end
		return
	end

	-- tìm quái phù hợp để đánh lấy mastery
	local target = Combat.ensureTarget({
		kinds = { mob = true, unknown = false, boss = false },
		radius = Config.get("farm.radius", 260),
	})
	if target then
		Mastery.status = string.format("%s → %s (%d/%d)", tostring(typeKey), target.Name, currentValue, targetValue)
		Combat.attack()
	else
		local best = EnemyDatabase.bestMobForLevel(State.values.level or 1, State.values.sea or 1)
		Mastery.status = "tìm quái" .. (best and (" (" .. best.name .. ")") or "")
	end
end

function Mastery.summary()
	return {
		activeType = Mastery.activeType,
		tool = Mastery.activeTool and Mastery.activeTool.Name or "—",
		value = Mastery.readMastery(Mastery.activeTool),
		best = Mastery.bestValue,
		target = tonumber(Config.get("mastery.target", 600)) or 600,
		enabled = Mastery.enabledTypes(),
	}
end

Logger.debug("Mastery", "Module luyện mastery sẵn sàng.")
return Mastery

end)

-- ============ Modules/Movement.lua ============
__define("Modules.Movement", function()
--[[
	Movement.lua
	Di chuyển bằng Humanoid:MoveTo (hợp lệ, không teleport, không sửa vị trí).
	Bao gồm: phát hiện kẹt, nhảy thoát kẹt, thử waypoint lệch hướng, timeout.

	Vì sao không teleport: yêu cầu của bạn là không dùng dịch chuyển trái phép
	trên game public. MoveTo chỉ là lệnh đi bộ — hoàn toàn bình thường.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Util = __req("Core.Util")
local Logger = __req("Core.Logger")
local Config = __req("Core.Config")

local Movement = {}

function Movement.getCharacter()
	return LocalPlayer.Character
end

function Movement.getHumanoid()
	local character = LocalPlayer.Character
	if not character then return nil end
	return character:FindFirstChildOfClass("Humanoid")
end

function Movement.getRoot()
	local character = LocalPlayer.Character
	if not character then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end

function Movement.getPosition()
	local root = Movement.getRoot()
	if root then return root.Position end
	return nil
end

function Movement.isAlive()
	local humanoid = Movement.getHumanoid()
	return humanoid ~= nil and humanoid.Health > 0
end

function Movement.setWalkSpeed(speed)
	local humanoid = Movement.getHumanoid()
	if not humanoid then return false end
	speed = tonumber(speed) or 16
	-- chặn trên mềm để tránh khác thường rõ rệt
	if speed > 32 then speed = 32 end
	if speed < 8 then speed = 8 end
	local ok = pcall(function()
		humanoid.WalkSpeed = speed
	end)
	return ok
end

function Movement.resetWalkSpeed()
	Movement.setWalkSpeed(16)
end

function Movement.stop()
	local humanoid = Movement.getHumanoid()
	if humanoid then
		pcall(function() humanoid:MoveTo(humanoid.RootPart and humanoid.RootPart.Position or Movement.getPosition()) end)
	end
end

function Movement.jump()
	local humanoid = Movement.getHumanoid()
	if humanoid then
		pcall(function()
			humanoid.Jump = true
		end)
	end
end

--[[
	Đi tới một Vector3.
	options = {
		timeout = 20,        -- giây tối đa
		tolerance = 6,       -- bán kính coi như đã tới
		stuckTimeout = 2.5,  -- sau bao lâu đứng yên thì coi là kẹt
		maxRetries = 4,      -- số lần thử thoát kẹt
	}
	Trả về: true, "arrived" | false, "timeout" | false, "stuck" | false, "dead" | false, "no-root"
]]
function Movement.moveTo(targetPosition, options)
	options = options or {}
	if typeof(targetPosition) ~= "Vector3" then return false, "bad-target" end

	local timeout = options.timeout or 20
	local tolerance = options.tolerance or 6
	local stuckTimeout = options.stuckTimeout or Config.get("movement.stuckTimeout", 2.5)
	local maxRetries = options.maxRetries or Config.get("movement.maxRetries", 4)
	local jumpOnStuck = Config.get("movement.jumpOnStuck", true)

	local deadline = os.clock() + timeout
	local lastPosition = nil
	local lastMovedAt = os.clock()
	local retries = 0

	while os.clock() < deadline do
		if not Movement.isAlive() then return false, "dead" end
		local humanoid = Movement.getHumanoid()
		local root = Movement.getRoot()
		if not humanoid or not root then return false, "no-root" end

		local distance = Util.distance(root.Position, targetPosition)
		if distance <= tolerance then return true, "arrived" end

		pcall(function()
			humanoid:MoveTo(targetPosition)
		end)

		if lastPosition and Util.distance(root.Position, lastPosition) < 1.2 then
			local stuckFor = os.clock() - lastMovedAt
			if stuckFor >= stuckTimeout then
				retries = retries + 1
				if retries > maxRetries then
					Logger.debug("Movement", "Kẹt đường, bỏ mục tiêu này.")
					return false, "stuck"
				end

				if jumpOnStuck then Movement.jump() end

				-- thử waypoint lệch hướng để vòng qua chướng ngại
				local angle = math.rad((retries * 73) % 360)
				local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (8 + retries * 4)
				local waypoint = targetPosition + offset
				pcall(function()
					humanoid:MoveTo(waypoint)
				end)
				task.wait(0.5)
				lastMovedAt = os.clock()
			end
		else
			lastMovedAt = os.clock()
			retries = 0
		end

		lastPosition = root.Position
		task.wait(0.1)
	end

	return false, "timeout"
end

-- Đi tới gần một BasePart (dùng cho NPC / quái / item rơi)
function Movement.moveToPart(part, options)
	if not part then return false, "no-part" end
	local target
	if part:IsA("BasePart") then
		target = part.Position
	elseif part:IsA("Model") then
		local root = part:FindFirstChild("HumanoidRootPart") or part:FindFirstChildWhichIsA("BasePart")
		if root then target = root.Position end
	end
	if not target then return false, "no-position" end
	return Movement.moveTo(target, options)
end

-- Đi tới cho đến khi cách mục tiêu <= reach
function Movement.approach(targetPosition, reach, options)
	options = options or {}
	options.tolerance = reach or 8
	return Movement.moveTo(targetPosition, options)
end

return Movement

end)

-- ============ Modules/Pvp.lua ============
__define("Modules.Pvp", function()
--[[
	Pvp.lua
	Chế độ luyện tập PvP (an toàn):
	  - Mặc định KHÔNG tấn công người chơi khác (pvp.attackPlayers = false)
	  - Chỉ theo dõi người chơi gần đó, khoảng cách, HP (dữ liệu client nhìn thấy được)
	  - Khi bật attackPlayers: mới đánh người chơi; khi đó dùng Combat với chiến thuật evasive
	  - Tự bật Haki trong chế độ chiến đấu
	  - Giữ khoảng cách theo pvp.keepDistance
	  - Ghi thống kê trận đấu (số lần đánh, số lần né)
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Util = __req("Core.Util")
local Combat = __req("Modules.Combat")
local Movement = __req("Modules.Movement")

local Pvp = {}

Pvp.status = "idle"
Pvp.opponent = nil
Pvp.opponentHp = nil
Pvp.opponentMaxHp = nil
Pvp.lastScanAt = 0
Pvp.stats = { engagements = 0, attacks = 0, dodges = 0 }

local function otherPlayers()
	local out = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			local root = player.Character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root then
				table.insert(out, {
					player = player,
					character = player.Character,
					humanoid = humanoid,
					root = root,
				})
			end
		end
	end
	return out
end

function Pvp.scan()
	local position = State.getCharacterPosition()
	if not position then return nil end
	local best, bestDistance = nil, math.huge
	for _, entry in ipairs(otherPlayers()) do
		local distance = Util.distance(position, entry.root.Position)
		if distance < bestDistance and distance <= 250 then
			best, bestDistance = entry, distance
		end
	end
	if best then
		Pvp.opponent = best.player.Name
		Pvp.opponentHp = best.humanoid.Health
		Pvp.opponentMaxHp = best.humanoid.MaxHealth
		return best, bestDistance
	end
	Pvp.opponent = nil
	Pvp.opponentHp = nil
	return nil
end

function Pvp.tick()
	if not State.isAlive() then
		Pvp.status = "dead"
		return
	end
	if os.clock() - Pvp.lastScanAt < 0.8 then return end
	Pvp.lastScanAt = os.clock()

	local opponent, distance = Pvp.scan()
	if not opponent then
		Pvp.status = "không có đối thủ trong phạm vi"
		if Combat.targetKind == "player" then Combat.clearTarget() end
		return
	end

	Pvp.stats.engagements = Pvp.stats.engagements + 1
	local allowAttack = Config.get("pvp.attackPlayers", false) == true
	if not allowAttack then
		Pvp.status = string.format("theo dõi %s (%d HP, cách %.0f)", opponent.player.Name, math.floor(opponent.humanoid.Health), distance)
		return
	end

	Pvp.status = "chiến đấu " .. opponent.player.Name
	Combat.setTarget(opponent.character)
	Combat.ensureHaki()

	local keepDistance = Config.get("pvp.keepDistance", 30)
	if distance < keepDistance * 0.6 then
		Combat.dodge()
		Pvp.stats.dodges = Pvp.stats.dodges + 1
	elseif distance > Config.get("farm.attackRange", 14) then
		Movement.moveTo(opponent.root.Position, { timeout = 2, tolerance = 10 })
	end
	if Combat.attack() then
		Pvp.stats.attacks = Pvp.stats.attacks + 1
	end
end

function Pvp.summary()
	return {
		status = Pvp.status,
		opponent = Pvp.opponent or "—",
		opponentHp = Pvp.opponentHp,
		opponentMaxHp = Pvp.opponentMaxHp,
		attackPlayers = Config.get("pvp.attackPlayers", false) == true,
		stats = Pvp.stats,
	}
end

Logger.debug("PvP", "Chế độ PvP luyện tập sẵn sàng.")
return Pvp

end)

-- ============ Modules/QuestTracker.lua ============
__define("Modules.QuestTracker", function()
--[[
	QuestTracker.lua
	Theo dõi nhiệm vụ:
	  - Đọc nhiệm vụ hiện tại qua remote GetCurrentQuest (nếu có)
	  - Fallback: dò text trên GUI (các label chứa "Quest" / "Defeat")
	  - Đếm tiến trình: số quái đã hạ theo tên, % hoàn thành ước tính
	  - Ghi lịch sử nhiệm vụ hoàn tất + thống kê
	  - Theo dõi thành tựu nội bộ (achievement) dựa trên mốc thực tế đạt được
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local Signal = __req("Core.Signal")
local State = __req("Core.State")
local RemoteBridge = __req("Net.RemoteBridge")
local Util = __req("Core.Util")
local QuestDatabase = __req("Game.QuestDatabase")
local Combat = __req("Modules.Combat")

local QuestTracker = {}

QuestTracker.current = nil
QuestTracker.lastSignature = nil
QuestTracker.completed = {}
QuestTracker.completedCount = 0
QuestTracker.onChanged = Signal.new()
QuestTracker.killCounts = {}
QuestTracker.achievements = {}
QuestTracker.totalKillsSeen = 0

QuestTracker.ACHIEVEMENTS = {
	{ id = "first_blood", label = "Đòn đầu tiên", test = function(self) return self.totalKillsSeen >= 1 end },
	{ id = "hunter_100", label = "Thợ săn (100 quái)", test = function(self) return self.totalKillsSeen >= 100 end },
	{ id = "hunter_1000", label = "Cày cuốc (1000 quái)", test = function(self) return self.totalKillsSeen >= 1000 end },
	{ id = "quest_10", label = "10 nhiệm vụ", test = function(self) return self.completedCount >= 10 end },
	{ id = "quest_50", label = "50 nhiệm vụ", test = function(self) return self.completedCount >= 50 end },
	{ id = "boss_first", label = "Hạ Boss đầu tiên", test = function(self) return Combat.bossKills >= 1 end },
}

local function parseGuiQuest()
	local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return nil end
	for _, descendant in ipairs(playerGui:GetDescendants()) do
		if descendant:IsA("TextLabel") and descendant.Visible then
			local text = tostring(descendant.Text or "")
			if string.find(string.lower(text), "defeat", 1, true) or string.find(string.lower(text), "đánh bại", 1, true) then
				local target = string.match(text, "(%d+)%s*[/%-]%s*(%d+)")
				local name = string.match(text, "Defeat%s+([%w%s%-']+)")
				return {
					title = text,
					mob = name and (string.gsub(name, "%s+$", "")) or nil,
					progress = tonumber(string.match(text, "(%d+)%s*/")),
					goal = tonumber(string.match(text, "/%s*(%d+)")),
				}
			end
		end
	end
	return nil
end

function QuestTracker.fetchFromRemote()
	local name = Config.get("remote.questCurrent", "GetCurrentQuest")
	local ok, result = RemoteBridge.invoke(name)
	if not ok or type(result) ~= "table" then return nil end

	local entry = {
		title = result.Title or result.Quest or result.QuestName or result[1],
		mob = result.Mob or result.Target or result.Enemy,
		progress = tonumber(result.Progress or result.Current),
		goal = tonumber(result.Goal or result.Total or result.Requirement),
		reward = result.Reward,
		raw = result,
	}
	if type(entry.title) == "table" then entry.title = tostring(entry.title) end
	return entry
end

function QuestTracker.refresh()
	local quest = QuestTracker.fetchFromRemote()
	if not quest then quest = parseGuiQuest() end

	if quest then
		quest.goal = quest.goal or 1
		quest.progress = math.min(quest.progress or 0, quest.goal)
		quest.percent = math.floor((quest.progress / math.max(quest.goal, 1)) * 100 + 0.5)
		quest.signature = tostring(quest.title or "") .. "|" .. tostring(quest.mob or "")

		if QuestTracker.lastSignature and quest.signature ~= QuestTracker.lastSignature then
			QuestTracker.completedCount = QuestTracker.completedCount + 1
			table.insert(QuestTracker.completed, {
				title = tostring(quest.title or "?"),
				at = os.time(),
			})
			if #QuestTracker.completed > 200 then table.remove(QuestTracker.completed, 1) end
			Logger.success("Quest", "Hoàn thành nhiệm vụ: " .. tostring(quest.title))
			QuestTracker.onChanged:fire(quest)
		end
		QuestTracker.lastSignature = quest.signature
		QuestTracker.current = quest
		return quest
	end

	-- Không đọc được => vẫn giữ nhiệm vụ cũ (không bịa số)
	if not QuestTracker.current then
		QuestTracker.current = {
			title = "—",
			mob = nil,
			progress = 0,
			goal = 0,
			percent = 0,
			unknown = true,
		}
	end
	return QuestTracker.current
end

function QuestTracker.noteKill(name)
	if not name then return end
	QuestTracker.totalKillsSeen = QuestTracker.totalKillsSeen + 1
	QuestTracker.killCounts[name] = (QuestTracker.killCounts[name] or 0) + 1
	QuestTracker.evaluateAchievements()
end

function QuestTracker.evaluateAchievements()
	for _, achievement in ipairs(QuestTracker.ACHIEVEMENTS) do
		if not QuestTracker.achievements[achievement.id] then
			local ok, done = pcall(achievement.test, QuestTracker)
			if ok and done then
				QuestTracker.achievements[achievement.id] = os.time()
				Logger.success("Quest", "Mở thành tựu: " .. achievement.label)
			end
		end
	end
end

function QuestTracker.achievementList()
	local out = {}
	for _, achievement in ipairs(QuestTracker.ACHIEVEMENTS) do
		table.insert(out, {
			label = achievement.label,
			unlocked = QuestTracker.achievements[achievement.id] ~= nil,
		})
	end
	return out
end

function QuestTracker.suggestQuest()
	return QuestDatabase.best(State.values.level or 1, State.values.sea or 1)
end

function QuestTracker.completionPercent()
	local quest = QuestTracker.current
	if quest and not quest.unknown and quest.goal and quest.goal > 0 then
		return quest.percent or 0
	end
	return 0
end

function QuestTracker.summary()
	local quest = QuestTracker.current or {}
	return {
		title = quest.title or "—",
		mob = quest.mob or "—",
		progress = quest.progress or 0,
		goal = quest.goal or 0,
		percent = QuestTracker.completionPercent(),
		completed = QuestTracker.completedCount,
		kills = QuestTracker.totalKillsSeen,
	}
end

Combat.onKill:connect(function(name)
	QuestTracker.noteKill(name)
end)

Logger.debug("Quest", "Bộ theo dõi nhiệm vụ sẵn sàng.")
return QuestTracker

end)

-- ============ Modules/RaceMaster.lua ============
__define("Modules.RaceMaster", function()
--[[
	RaceMaster.lua
	Theo dõi Race hiện tại + tiến trình Race V2 / V3 / V4:
	  - Đọc race, cấp, fragments từ State
	  - Đối chiếu điều kiện trong RaceDatabase -> hiển thị còn thiếu gì
	  - Hỗ trợ đánh dấu mốc đã mở (V2/V3, số Gear) lưu trong Config
	  - Tự làm nhiệm vụ Race khi bật (nếu có NPC/nút tương ứng), còn lại chỉ theo dõi
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local UiDriver = __req("Net.UiDriver")
local Movement = __req("Modules.Movement")
local RaceDatabase = __req("Game.RaceDatabase")

local RaceMaster = {}

RaceMaster.status = "idle"
RaceMaster.lastRefreshAt = 0
RaceMaster.progress = {}

function RaceMaster.flags()
	return {
		raceV2 = Config.get("race.raceV2", false) == true,
		raceV3 = Config.get("race.raceV3", false) == true,
		gears = tonumber(Config.get("race.gears", 0)) or 0,
	}
end

function RaceMaster.setFlag(key, value)
	if key == "raceV2" or key == "raceV3" then
		Config.set("race." .. key, value == true)
	elseif key == "gears" then
		Config.set("race.gears", math.max(0, math.floor(tonumber(value) or 0)))
	end
	Config.save()
	RaceMaster.lastRefreshAt = 0
end

function RaceMaster.refresh()
	if os.clock() - RaceMaster.lastRefreshAt < 1 then return RaceMaster.progress end
	RaceMaster.lastRefreshAt = os.clock()

	RaceMaster.progress = RaceDatabase.progress(State.values.race, {
		level = State.values.level,
		fragments = tonumber(State.values.fragments) or 0,
		flags = RaceMaster.flags(),
	})
	return RaceMaster.progress
end

-- Tìm NPC/nút để tương tác nhiệm vụ Race (nếu người chơi ở đúng nơi)
function RaceMaster.tryInteract()
	local labels = { "Race V2", "Race V3", "Race V4", "Trial", "Begin Trial", "Start Trial" }
	for _, label in ipairs(labels) do
		if UiDriver.clickText(label, 0.4) then
			Logger.info("Race", "Đã bấm: " .. label)
			return true
		end
	end
	return false
end

function RaceMaster.tick()
	if Config.get("race.autoQuest", false) and State.isAlive() then
		RaceMaster.status = "đang thử nhiệm vụ race"
		RaceMaster.tryInteract()
	else
		RaceMaster.status = "theo dõi"
	end
	RaceMaster.refresh()
end

function RaceMaster.summary()
	local progress = RaceMaster.refresh()
	local missing = {}
	for _, trial in ipairs(progress) do
		for _, requirement in ipairs(trial.requirements) do
			if not requirement.done then
				table.insert(missing, {
					version = trial.version,
					label = requirement.label,
					current = requirement.current,
					target = requirement.target,
				})
			end
		end
	end
	return {
		race = State.values.race or "?",
		level = State.values.level or 0,
		fragments = State.values.fragments,
		progress = progress,
		missing = missing,
	}
end

Logger.debug("Race", "Race Master sẵn sàng.")
return RaceMaster

end)

-- ============ Modules/Shop.lua ============
__define("Modules.Shop", function()
--[[
	Shop.lua
	Tự mua Fighting Style / vũ khí / vật phẩm / trái cây khi đủ điều kiện:
	  - Kiểm tra Beli (State.values.beli) và Fragments
	  - So với danh sách đang sở hữu (Inventory) -> không mua trùng
	  - Tôn trọng ngân sách dự trữ (reserveBeli / reserveFragments)
	  - confirmBeforeBuy = true: chỉ xếp vào danh sách chờ, người dùng bấm xác nhận mới mua
	  - Mua thực tế: tìm NPC / nút trong GUI (UiDriver) hoặc remote nếu có
	  - Không tự giao dịch / không bán vật phẩm
]]

local Logger = __req("Core.Logger")
local Config = __req("Core.Config")
local State = __req("Core.State")
local Signal = __req("Core.Signal")
local UiDriver = __req("Net.UiDriver")
local Movement = __req("Modules.Movement")
local Inventory = __req("Modules.Inventory")
local ShopDatabase = __req("Game.ShopDatabase")

local Shop = {}

Shop.pending = {}
Shop.purchased = {}
Shop.status = "idle"
Shop.lastCheckAt = 0
Shop.onChanged = Signal.new()

function Shop.ownedSet()
	return Inventory.ownedNames()
end

function Shop.budget()
	return {
		beli = tonumber(State.values.beli) or 0,
		fragments = tonumber(State.values.fragments) or 0,
	}
end

function Shop.collectCandidates()
	local owned = Shop.ownedSet()
	local budget = Shop.budget().beli
	local reserve = Config.get("shop.reserveBeli", 100000)
	local out = {}

	if Config.get("shop.autoFightingStyle", true) then
		for _, entry in ipairs(ShopDatabase.FIGHTING_STYLES) do
			if not owned[string.lower(entry.name)] and entry.price > 0
				and (budget - entry.price) >= reserve then
				table.insert(out, { kind = "fightingStyle", entry = entry })
			end
		end
	end

	if Config.get("shop.autoWeapon", false) then
		for _, entry in ipairs(ShopDatabase.WEAPONS) do
			if not owned[string.lower(entry.name)] and (entry.price or 0) > 0
				and (budget - entry.price) >= reserve then
				table.insert(out, { kind = "weapon", entry = entry })
			end
		end
	end

	if Config.get("shop.autoItem", false) then
		for _, entry in ipairs(ShopDatabase.ITEMS) do
			if not owned[string.lower(entry.name)] and (entry.price or 0) > 0
				and (budget - entry.price) >= reserve then
				table.insert(out, { kind = "item", entry = entry })
			end
		end
	end

	if Config.get("shop.autoFruit", false) then
		for _, entry in ipairs(ShopDatabase.FRUITS) do
			if not owned[string.lower(entry.name)] and entry.price > 0
				and (budget - entry.price) >= reserve then
				table.insert(out, { kind = "fruit", entry = entry })
			end
		end
	end

	table.sort(out, function(a, b) return (a.entry.price or 0) < (b.entry.price or 0) end)
	return out
end

function Shop.check()
	Shop.lastCheckAt = os.clock()
	local candidates = Shop.collectCandidates()

	if Config.get("shop.confirmBeforeBuy", true) then
		Shop.pending = candidates
		Shop.status = #candidates > 0 and "chờ xác nhận" or "không có món phù hợp"
		Shop.onChanged:fire(Shop.pending)
		return Shop.pending
	end

	if #candidates > 0 then
		Shop.purchase(candidates[1])
	end
	return candidates
end

function Shop.findNpcAndBuy(entry)
	if not entry or not entry.npc then return false end
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and string.find(string.lower(model.Name), string.lower(entry.npc), 1, true) then
			local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
			if root then
				Movement.moveTo(root.Position, { timeout = 12, tolerance = 12 })
				local prompt = UiDriver.findPromptNear(root.Position, 20)
				if prompt then
					UiDriver.usePrompt(prompt, prompt.HoldDuration or 0)
				end
				if UiDriver.clickText(entry.name, 1.5) then
					if not UiDriver.clickText("Buy", 1.0) then
						UiDriver.clickText("Mua", 0.8)
					end
					return true
				end
			end
			break
		end
	end
	return false
end

function Shop.purchase(candidate)
	if not candidate or not candidate.entry then return false end
	local entry = candidate.entry
	local budget = Shop.budget()

	if not Shop.ownedSet()[string.lower(entry.name)] and entry.price > 0 and budget.beli < entry.price then
		Logger.warn("Shop", "Không đủ Beli cho " .. entry.name)
		return false
	end

	Shop.status = "đang mua " .. entry.name
	local ok = Shop.findNpcAndBuy(entry)
	if ok then
		Shop.purchased[entry.name] = os.time()
		Logger.success("Shop", "Đã mua: " .. entry.name)
		-- xoá khỏi danh sách chờ
		for index = #Shop.pending, 1, -1 do
			if Shop.pending[index].entry.name == entry.name then
				table.remove(Shop.pending, index)
			end
		end
		Shop.onChanged:fire(Shop.pending)
	else
		Logger.warn("Shop", "Chưa mua được " .. entry.name .. " (không thấy NPC/nút mua).")
	end
	return ok
end

function Shop.confirmPending()
	if #Shop.pending == 0 then return false end
	local candidate = Shop.pending[1]
	return Shop.purchase(candidate)
end

function Shop.clearPending()
	Shop.pending = {}
	Shop.onChanged:fire(Shop.pending)
end

function Shop.tick()
	if os.clock() - Shop.lastCheckAt < 8 then return end
	Shop.check()
end

function Shop.summary()
	return {
		pending = Shop.pending,
		purchased = Shop.purchased,
		status = Shop.status,
	}
end

Logger.debug("Shop", "Module cửa hàng sẵn sàng.")
return Shop

end)

-- ============ Net/InputBridge.lua ============
__define("Net.InputBridge", function()
--[[
	InputBridge.lua
	Cầu nối gửi phím bấm (dùng cho skill đang gắn phím Z/X/C/V).
	Thứ tự ưu tiên:
	  1. Hàm KeyPress (chỉ có ở một số môi trường thực thi)
	  2. VirtualInputManager:SendKeyEvent (chỉ hoạt động nếu môi trường cho phép)
	  3. Không khả dụng => Combat sẽ dùng tool:Activate() (click thường) thay thế.

	LƯU Ý: trong Roblox Studio thuần, không có cách hợp lệ nào để giả lập phím
	từ LocalScript. Khi đó InputBridge.available = false và script tự chuyển sang
	đánh thường bằng tool:Activate(). Không có gì bị "giả vờ hoạt động".
]]

local UserInputService = game:GetService("UserInputService")
local Logger = __req("Core.Logger")

local InputBridge = {}

InputBridge.mode = "none"
InputBridge.available = false

InputBridge.KEY_MAP = {}
do
	local map = {
		{"Z", Enum.KeyCode.Z}, {"X", Enum.KeyCode.X}, {"C", Enum.KeyCode.C},
		{"V", Enum.KeyCode.V}, {"B", Enum.KeyCode.B}, {"F", Enum.KeyCode.F},
		{"E", Enum.KeyCode.E}, {"Q", Enum.KeyCode.Q}, {"R", Enum.KeyCode.R},
		{"G", Enum.KeyCode.G}, {"T", Enum.KeyCode.T},
	}
	for _, item in ipairs(map) do
		InputBridge.KEY_MAP[item[1]] = item[2]
	end
end

function InputBridge.detect()
	if type(KeyPress) == "function" then
		InputBridge.mode = "keypress"
		InputBridge.available = true
		Logger.info("Input", "Đã kích hoạt chế độ gửi phím: keypress.")
		return true
	end

	local ok, virtualInput = pcall(function()
		return game:GetService("VirtualInputManager")
	end)
	if ok and virtualInput and typeof(virtualInput.SendKeyEvent) == "function" then
		InputBridge.mode = "virtualinput"
		InputBridge.available = true
		Logger.info("Input", "Đã kích hoạt chế độ gửi phím: virtualinput.")
		return true
	end

	InputBridge.mode = "none"
	InputBridge.available = false
	Logger.warn("Input", "Không có cầu nối phím: skill sẽ dùng đánh thường tool:Activate().")
	return false
end

function InputBridge.press(keyName, holdTime)
	if not InputBridge.available then return false end
	local keyCode = InputBridge.KEY_MAP[string.upper(tostring(keyName))]
	if not keyCode then return false end

	if InputBridge.mode == "keypress" then
		local ok = pcall(function()
			KeyPress(keyCode, holdTime or 0.05)
		end)
		return ok
	end

	if InputBridge.mode == "virtualinput" then
		local ok = pcall(function()
			local virtualInput = game:GetService("VirtualInputManager")
			virtualInput:SendKeyEvent(true, keyCode, false, game)
			if (holdTime or 0.05) > 0 then
				task.wait(holdTime or 0.05)
			end
			virtualInput:SendKeyEvent(false, keyCode, false, game)
		end)
		return ok
	end

	return false
end

function InputBridge.isDown(keyName)
	local keyCode = InputBridge.KEY_MAP[string.upper(tostring(keyName))]
	if not keyCode then return false end
	local ok, result = pcall(function()
		return UserInputService:IsKeyDown(keyCode)
	end)
	return ok and result == true
end

return InputBridge

end)

-- ============ Net/RemoteBridge.lua ============
__define("Net.RemoteBridge", function()
--[[
	RemoteBridge.lua
	Lớp bọc mỏng quanh các remote CÓ SẴN của game (folder "Remotes").
	Nguyên tắc:
	  - Chỉ gọi remote mà client vốn được phép gọi (không bịa remote, không gửi dữ liệu lạ).
	  - Mọi lời gọi đều bọc pcall + đếm lỗi, không bao giờ làm sập script.
	  - Tên remote nằm trong Config.remote.* để sửa nhanh khi game đổi tên.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = __req("Core.Logger")

local RemoteBridge = {}

RemoteBridge.remoteFolder = nil
RemoteBridge.available = false
RemoteBridge.discoverTried = false
RemoteBridge.stats = { invoke = 0, fire = 0, failed = 0 }

function RemoteBridge.discover()
	if RemoteBridge.discoverTried and RemoteBridge.remoteFolder then
		return true
	end
	RemoteBridge.discoverTried = true

	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = ReplicatedStorage:FindFirstChild("RemotesFolder")
	end
	if not folder then
		Logger.warn("Remote", "Không tìm thấy folder Remotes trong ReplicatedStorage.")
		RemoteBridge.available = false
		return false
	end

	RemoteBridge.remoteFolder = folder
	RemoteBridge.available = true
	Logger.info("Remote", "Đã kết nối folder Remotes.")
	return true
end

local function getObject(name)
	if not RemoteBridge.remoteFolder then
		if not RemoteBridge.discover() then return nil end
	end
	local folder = RemoteBridge.remoteFolder
	if not folder then return nil end

	local object = folder:FindFirstChild(name)
	if object and (object:IsA("RemoteFunction") or object:IsA("RemoteEvent") or object:IsA("RemoteEvent")) then
		return object
	end
	-- một số bản đặt remote trong folder con
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Folder") then
			local nested = child:FindFirstChild(name)
			if nested and (nested:IsA("RemoteFunction") or nested:IsA("RemoteEvent")) then
				return nested
			end
		end
	end
	return nil
end

function RemoteBridge.getRaw(name)
	local ok, object = pcall(getObject, name)
	if ok then return object end
	return nil
end

function RemoteBridge.invoke(name, ...)
	local object = RemoteBridge.getRaw(name)
	if not object then return false, "no-remote" end
	if not object:IsA("RemoteFunction") then return false, "not-function" end

	RemoteBridge.stats.invoke = RemoteBridge.stats.invoke + 1
	local ok, result = pcall(function(...)
		return object:InvokeServer(...)
	end, ...)

	if not ok then
		RemoteBridge.stats.failed = RemoteBridge.stats.failed + 1
		Logger.debug("Remote", string.format("invoke '%s' lỗi: %s", tostring(name), tostring(result)))
		return false, result
	end
	return true, result
end

function RemoteBridge.fire(name, ...)
	local object = RemoteBridge.getRaw(name)
	if not object then return false, "no-remote" end
	if not object:IsA("RemoteEvent") then return false, "not-event" end

	RemoteBridge.stats.fire = RemoteBridge.stats.fire + 1
	local ok, err = pcall(function(...)
		object:FireServer(...)
	end, ...)

	if not ok then
		RemoteBridge.stats.failed = RemoteBridge.stats.failed + 1
		Logger.debug("Remote", string.format("fire '%s' lỗi: %s", tostring(name), tostring(err)))
		return false, err
	end
	return true
end

function RemoteBridge.listRemotes()
	local out = {}
	if not RemoteBridge.remoteFolder then
		if not RemoteBridge.discover() then return out end
	end
	for _, child in ipairs(RemoteBridge.remoteFolder:GetDescendants()) do
		if child:IsA("RemoteFunction") or child:IsA("RemoteEvent") then
			table.insert(out, child.Name .. " (" .. child.ClassName .. ")")
		end
	end
	return out
end

return RemoteBridge

end)

-- ============ Net/UiDriver.lua ============
__define("Net.UiDriver", function()
--[[
	UiDriver.lua
	Tự động thao tác giao diện của game (hộp thoại NPC, nút bấm, ProximityPrompt).
	Đây là cách "hợp lệ" nhất: đi tới NPC, để game tự mở hội thoại rồi bấm nút
	y như người chơi. Không gửi dữ liệu lạ lên server.

	Ghi chú: một số gui của game dùng sự kiện MouseButton1Click, số khác dùng
	Activated / TouchTap. Hàm click() thử lần lượt cả ba.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Logger = __req("Core.Logger")

local UiDriver = {}

local function playerGui()
	return LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

function UiDriver.findButtons(pattern, options)
	options = options or {}
	local gui = playerGui()
	local out = {}
	if not gui then return out end

	local needle = string.lower(tostring(pattern or ""))
	for _, descendant in ipairs(gui:GetDescendants()) do
		if descendant:IsA("TextButton") and descendant.Visible then
			local text = string.lower(tostring(descendant.Text or ""))
			if needle == "" or string.find(text, needle, 1, true) then
				if options.exclude then
					local blocked = false
					for _, word in ipairs(options.exclude) do
						if string.find(text, string.lower(word), 1, true) then
							blocked = true
							break
						end
					end
					if not blocked then table.insert(out, descendant) end
				else
					table.insert(out, descendant)
				end
			end
		end
	end
	return out
end

function UiDriver.click(button)
	if not button then return false end
	local ok = pcall(function()
		button.MouseButton1Click:Fire()
	end)
	if ok then return true end

	ok = pcall(function()
		button.Activated:Fire()
	end)
	if ok then return true end

	ok = pcall(function()
		button.MouseButton1Down:Fire()
		button.MouseButton1Up:Fire()
	end)
	return ok
end

-- Bấm nút có chữ khớp pattern, chờ tối đa timeout giây.
function UiDriver.clickText(pattern, timeout, options)
	timeout = timeout or 3
	local deadline = os.clock() + timeout
	while os.clock() < deadline do
		local buttons = UiDriver.findButtons(pattern, options)
		if #buttons > 0 then
			if UiDriver.click(buttons[1]) then
				return true
			end
		end
		task.wait(0.15)
	end
	return false
end

function UiDriver.waitForButton(pattern, timeout)
	local deadline = os.clock() + (timeout or 5)
	while os.clock() < deadline do
		local buttons = UiDriver.findButtons(pattern)
		if #buttons > 0 then return buttons[1] end
		task.wait(0.15)
	end
	return nil
end

function UiDriver.closeDialogs()
	local patterns = { "Close", "Đóng", "Cancel", "Huỷ", "Hủy", "Exit", "Back", "Thoát" }
	local closed = 0
	for _, pattern in ipairs(patterns) do
		local buttons = UiDriver.findButtons(pattern)
		for index = #buttons, 1, -1 do
			if UiDriver.click(buttons[index]) then
				closed = closed + 1
			end
		end
	end
	return closed
end

-- Kích hoạt ProximityPrompt (nếu có) — dùng cho item rơi hoặc NPC có prompt.
function UiDriver.usePrompt(prompt, holdTime)
	if not prompt or not prompt:IsA("ProximityPrompt") then return false end
	holdTime = holdTime or prompt.HoldDuration or 0

	if holdTime <= 0 then
		local ok = pcall(function() prompt:InputHoldBegin() end)
		if ok then
			task.wait(0.05)
			pcall(function() prompt:InputHoldEnd() end)
			return true
		end
		return false
	end

	local ok = pcall(function() prompt:InputHoldBegin() end)
	if not ok then return false end
	task.wait(holdTime + 0.1)
	pcall(function() prompt:InputHoldEnd() end)
	return true
end

function UiDriver.findPromptNear(position, radius)
	radius = radius or 25
	local closest = nil
	local closestDistance = radius

	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("ProximityPrompt") and descendant.Enabled then
			local parent = descendant.Parent
			local adornee = descendant:FindFirstAncestorWhichIsA("BasePart") or descendant.Parent
			local target = adornee
			if target and target:IsA("BasePart") and position then
				local distance = (target.Position - position).Magnitude
				if distance <= closestDistance then
					closest = descendant
					closestDistance = distance
				end
			end
		end
	end
	return closest
end

function UiDriver.describeGui()
	local gui = playerGui()
	if not gui then return {} end
	local names = {}
	for _, child in ipairs(gui:GetChildren()) do
		table.insert(names, child.Name .. " (" .. child.ClassName .. ")")
	end
	return names
end

Logger.debug("UiDriver", "UI driver sẵn sàng.")
return UiDriver

end)

-- ============ Main.client.lua ============
__define("Main", function()
--[[
	Main.lua (LocalScript)
	Điểm khởi động của ULTIMATE BLOX FRUITS KAITUN V∞.
	Thứ tự:
	  1. Nạp cấu hình
	  2. Dò cầu nối (remote / phím)
	  3. Đăng ký toàn bộ module vào ModuleManager
	  4. Khởi động State + GUI + các module đang bật
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Core = {}
local Net = {}
local Modules = {}
local GUI = {}

local Config = __req("Core.Config")
local Logger = __req("Core.Logger")
local ModuleManager = __req("Core.ModuleManager")
local State = __req("Core.State")
local RemoteBridge = __req("Net.RemoteBridge")
local InputBridge = __req("Net.InputBridge")

local AutoLevel = __req("Modules.AutoLevel")
local AutoFarm = __req("Modules.AutoFarm")
local Combat = __req("Modules.Combat")
local QuestTracker = __req("Modules.QuestTracker")
local BossHunter = __req("Modules.BossHunter")
local ItemCollector = __req("Modules.ItemCollector")
local Shop = __req("Modules.Shop")
local RaceMaster = __req("Modules.RaceMaster")
local FruitMaster = __req("Modules.FruitMaster")
local Mastery = __req("Modules.Mastery")
local AiBrain = __req("Modules.AiBrain")
local Pvp = __req("Modules.Pvp")
local Dashboard = __req("Modules.Dashboard")

local App = __req("GUI.App")

Logger.printEnabled = true
Config.load()
Logger.setLevel(Config.get("general.logLevel", "INFO"))

RemoteBridge.discover()
InputBridge.detect()

-- ------------------------------------------------------------------
-- Đăng ký module
-- ------------------------------------------------------------------

ModuleManager.register({
	id = "kaitun",
	label = "Kaitun (Quest + Level)",
	configPath = "kaitun.enabled",
	defaultEnabled = true,
	interval = 0.5,
	safe = true,
	tick = AutoLevel.tick,
	status = AutoLevel.getStatus,
})

ModuleManager.register({
	id = "combat",
	label = "Combat",
	configPath = "combat.autoCombat",
	defaultEnabled = true,
	interval = 0.25,
	safe = true,
	tick = function()
		if not State.isAlive() then return end
		Combat.monitorHealth()
		Combat.checkKill()
		if Combat.isAlive(Combat.target) then
			Combat.attack()
		else
			Combat.clearTarget()
			-- Khi Kaitun bật, AutoFarm tự chọn mục tiêu theo nhiệm vụ -> không tranh mục tiêu
			if not ModuleManager.isEnabled("kaitun") then
				local target = Combat.ensureTarget({ kinds = { mob = true, boss = true, unknown = false } })
				if target then Combat.attack() end
			end
		end
	end,
	status = function()
		local info = Combat.detectionSummary()
		return string.format("%s (%s)", info.targetName, info.targetKind)
	end,
})

ModuleManager.register({
	id = "boss",
	label = "Boss Hunter",
	configPath = "boss.enabled",
	defaultEnabled = true,
	interval = 0.5,
	safe = true,
	tick = BossHunter.tick,
	status = BossHunter.getStatus,
})

ModuleManager.register({
	id = "collector",
	label = "Item Collector",
	configPath = "items.autoCollect",
	defaultEnabled = true,
	interval = 0.5,
	safe = true,
	tick = ItemCollector.tick,
	status = function()
		local status, name = ItemCollector.getStatus()
		return status .. " " .. name
	end,
})

ModuleManager.register({
	id = "quest",
	label = "Quest Tracker",
	configPath = "kaitun.autoQuest",
	defaultEnabled = true,
	interval = 2,
	safe = true,
	tick = function()
		QuestTracker.refresh()
	end,
	status = function()
		local quest = QuestTracker.summary()
		return string.format("%s %d%%", quest.title, quest.percent)
	end,
})

ModuleManager.register({
	id = "shop",
	label = "Shop",
	configPath = "shop.enabled",
	defaultEnabled = false,
	interval = 2,
	safe = true,
	tick = Shop.tick,
	status = function()
		return string.format("chờ %d món", #Shop.pending)
	end,
})

ModuleManager.register({
	id = "race",
	label = "Race Master",
	configPath = "race.track",
	defaultEnabled = true,
	interval = 2,
	safe = true,
	tick = RaceMaster.tick,
	status = RaceMaster.status,
})

ModuleManager.register({
	id = "fruit",
	label = "Fruit Master",
	configPath = "fruit.trackAwakening",
	defaultEnabled = true,
	interval = 5,
	safe = true,
	tick = FruitMaster.tick,
	status = function() return tostring(State.values.fruit or "?") end,
})

ModuleManager.register({
	id = "mastery",
	label = "Mastery",
	configPath = "mastery.enabled",
	defaultEnabled = false,
	interval = 0.25,
	safe = true,
	tick = Mastery.tick,
	status = function()
		local info = Mastery.summary()
		return string.format("%s %s", tostring(info.activeType or "—"), tostring(info.tool or "—"))
	end,
})

ModuleManager.register({
	id = "ai",
	label = "AI Planner",
	configPath = "ai.enabled",
	defaultEnabled = true,
	interval = 2.5,
	safe = true,
	tick = AiBrain.tick,
	status = function() return AiBrain.currentAction end,
})

ModuleManager.register({
	id = "pvp",
	label = "PvP Practice",
	configPath = "pvp.enabled",
	defaultEnabled = false,
	interval = 0.5,
	safe = true,
	tick = Pvp.tick,
	status = function() return Pvp.status end,
})

-- ------------------------------------------------------------------
-- Khởi động
-- ------------------------------------------------------------------

if Config.get("general.safeMode", true) == true then
	ModuleManager.safeMode = true
end

ModuleManager.syncAll()
App.start()
ModuleManager.startAll()

if Config.get("progress.level") then
	Logger.info("Main", string.format("Tiến trình trước: Lv %s, Sea %s",
		tostring(Config.get("progress.level")), tostring(Config.get("progress.sea"))))
end

Logger.success("Main", "ULTIMATE BLOX FRUITS KAITUN V∞ đã khởi động. Nhấn RightControl để ẩn/hiện GUI.")

end)

-- ------------------------------------------------------------------
-- KHỞI ĐỘNG (chờ người chơi vào game nếu script chạy quá sớm)
-- ------------------------------------------------------------------

local __env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then __env = g end
end

-- chạy lại script: dọn bản cũ trước, tránh 2 GUI / 2 vòng lặp chồng nhau
if type(__env.__KaitunVInfUnload) == "function" then
	pcall(__env.__KaitunVInfUnload)
	__env.__KaitunVInfUnload = nil
end

-- xoá khung báo lỗi của lần chạy trước (nếu còn trên màn hình)
pcall(function()
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	local oldErr = playerGui and playerGui:FindFirstChild("KaitunVInfError")
	if oldErr then oldErr:Destroy() end
end)

local function __boot()
	local Players = game:GetService("Players")
	local waited = 0
	while not Players.LocalPlayer and waited < 60 do
		task.wait(0.25)
		waited = waited + 0.25
	end
	if not Players.LocalPlayer then
		warn("[Kaitun] Chưa vào game (không có LocalPlayer). Vào server rồi chạy lại script.")
		return false
	end
	Players.LocalPlayer:WaitForChild("PlayerGui", 20)
	return __req("Main")
end

-- hiện lỗi ngay trên màn hình (điện thoại khó xem console)
local function __showBootError(message)
	pcall(function()
		local Players = game:GetService("Players")
		local player = Players.LocalPlayer
		local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
		if not playerGui then return end
		local old = playerGui:FindFirstChild("KaitunVInfError")
		if old then old:Destroy() end
		local gui = Instance.new("ScreenGui")
		gui.Name = "KaitunVInfError"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 1000
		gui.Parent = playerGui
		local box = Instance.new("Frame")
		box.Size = UDim2.new(1, -24, 0, 150)
		box.Position = UDim2.new(0, 12, 0, 12)
		box.BackgroundColor3 = Color3.fromRGB(30, 10, 16)
		box.BorderSizePixel = 0
		box.Parent = gui
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -16, 1, -16)
		label.Position = UDim2.new(0, 8, 0, 8)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 220, 220)
		label.TextSize = 13
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.Font = Enum.Font.GothamMedium
		label.Text = "V∞ LỖI KHỞI ĐỘNG:\n" .. tostring(message)
		label.Parent = box
	end)
end

local __bootOk, __bootErr = pcall(__boot)
if not __bootOk then
	warn("[Kaitun] Khởi động thất bại: " .. tostring(__bootErr))
	__showBootError(__bootErr)
else
	if __bootErr == false then
		__showBootError("Chưa vào game (không có LocalPlayer). Vào server rồi chạy lại script.")
	end
	local okApp, App = pcall(__req, "GUI.App")
	local okMods, ModuleManager = pcall(__req, "Core.ModuleManager")
	__env.__KaitunVInfUnload = function()
		if okMods and ModuleManager then pcall(function() ModuleManager.stopAll() end) end
		if okApp and App then
			pcall(function() if App.gui then App.gui:Destroy() end end)
			pcall(function() if App.dock then App.dock:Destroy() end end)
		end
	end
end
