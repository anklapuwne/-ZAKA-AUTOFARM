--[[ ==========================================================================
     ZAKA • BLOX FRUIT AUTO FARM  (Lv 1 -> 2800)
     - Auto Quest + Auto Farm theo level (tự đổi quest khi lên lv)
     - Auto mua: Kiếm / Súng / Võ thuật / Haki
     - Auto cộng điểm, auto nhặt rương, auto nhặt & cất Trái
     - UI bật/tắt từng module
     Executor: Delta / Fluxus / Hydrogen / Codex / Solara / AWP / Wave ...
     Dùng: vào Blox Fruits -> attach executor -> Execute
     ========================================================================== ]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local WS      = game:GetService("Workspace")
local plr     = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 30)
local CommF   = Remotes and Remotes:WaitForChild("CommF_", 20)
if not CommF then
	warn("[Zaka] Không thấy Remotes.CommF_ — phải vào đúng Blox Fruits rồi chạy lại.")
	return
end

--========================================================================
-- CONFIG (bật/tắt ở đây hoặc trong UI)
--========================================================================
local Config = {
	AutoFarm       = true,   -- bật toàn bộ farm
	AutoQuest      = true,   -- tự nhận quest đúng level
	FastAttack     = true,   -- đánh nhanh (hack speed đánh)
	KillAura       = true,   -- đánh mọi con trong bán kính
	AuraRange      = 45,

	AutoStats      = true,   -- tự cộng điểm
	StatTarget     = "Melee",        -- Melee / Defense / Sword / Gun / Blox Fruit

	AttackMode     = "Melee",        -- Melee / Sword / Gun / Blox Fruit
	WeaponName     = "auto",         -- "auto" = tự chọn vũ khí mạnh nhất đang có

	AutoBuySword   = true,   -- auto mua kiếm
	AutoBuyGun     = true,   -- auto mua súng
	AutoBuyStyle   = true,   -- auto mua võ thuật
	AutoBuyHaki    = true,   -- auto mua Busoshoku / Kenbunshoku / Geppo / Soru
	BuyDelay       = 2,

	AutoChest      = true,   -- auto đập rương
	AutoFruit      = true,   -- auto nhặt trái rơi
	AutoStoreFruit = true,   -- auto cất trái vào kho

	ManualQuest    = nil,    -- ghi đè: { mob = "Bandit", level = 1 }
}

--========================================================================
-- BẢNG QUEST  (Blox Fruit update đổi tên thì sửa ở đây, 1 dòng là xong)
-- level = mốc level của quest, mob = tên quái của quest
--========================================================================
local QUESTS = {
	-- ---------- FIRST SEA ----------
	{ level = 1,    mob = "Bandit" },
	{ level = 10,   mob = "Monkey" },
	{ level = 15,   mob = "Gorilla" },
	{ level = 20,   mob = "Pirate" },
	{ level = 30,   mob = "Brute" },
	{ level = 40,   mob = "Desert Bandit" },
	{ level = 60,   mob = "Desert Officer" },
	{ level = 75,   mob = "Snow Bandit" },
	{ level = 90,   mob = "Snowman" },
	{ level = 100,  mob = "Marine" },
	{ level = 120,  mob = "Chief Petty Officer" },
	{ level = 150,  mob = "Sky Bandit" },
	{ level = 175,  mob = "Dark Master" },
	{ level = 200,  mob = "Fishman" },
	{ level = 225,  mob = "Fishman Captain" },
	{ level = 250,  mob = "Trainee" },
	{ level = 275,  mob = "Raider" },
	{ level = 300,  mob = "Mercenary" },
	{ level = 325,  mob = "Rebel Soldier" },
	{ level = 350,  mob = "Rebel Captain" },
	{ level = 375,  mob = "Military Soldier" },
	{ level = 400,  mob = "Military Spy" },
	{ level = 425,  mob = "Trainee" },
	{ level = 450,  mob = "Raider" },
	{ level = 475,  mob = "Mercenary" },
	{ level = 500,  mob = "Snow Trooper" },
	{ level = 525,  mob = "Winter Warrior" },
	{ level = 550,  mob = "Pirate" },
	{ level = 575,  mob = "Pirate Captain" },
	{ level = 600,  mob = "Trainee" },
	{ level = 625,  mob = "Raider" },
	{ level = 650,  mob = "Mercenary" },
	{ level = 675,  mob = "Rebel Soldier" },
	-- ---------- SECOND SEA ----------
	{ level = 700,  mob = "Raider" },
	{ level = 725,  mob = "Mercenary" },
	{ level = 750,  mob = "Snow Trooper" },
	{ level = 775,  mob = "Winter Warrior" },
	{ level = 800,  mob = "Rebel Soldier" },
	{ level = 850,  mob = "Rebel Captain" },
	{ level = 900,  mob = "Military Soldier" },
	{ level = 950,  mob = "Military Spy" },
	{ level = 1000, mob = "Pirate" },
	{ level = 1050, mob = "Pirate Captain" },
	{ level = 1100, mob = "Trainee" },
	{ level = 1150, mob = "Raider" },
	{ level = 1200, mob = "Mercenary" },
	{ level = 1250, mob = "Snow Trooper" },
	{ level = 1300, mob = "Winter Warrior" },
	{ level = 1350, mob = "Rebel Soldier" },
	{ level = 1400, mob = "Rebel Captain" },
	{ level = 1450, mob = "Military Soldier" },
	-- ---------- THIRD SEA ----------
	{ level = 1500, mob = "Raider" },
	{ level = 1550, mob = "Mercenary" },
	{ level = 1600, mob = "Trainee" },
	{ level = 1650, mob = "Raider" },
	{ level = 1700, mob = "Mercenary" },
	{ level = 1750, mob = "Snow Trooper" },
	{ level = 1800, mob = "Winter Warrior" },
	{ level = 1850, mob = "Rebel Soldier" },
	{ level = 1900, mob = "Rebel Captain" },
	{ level = 1950, mob = "Military Soldier" },
	{ level = 2000, mob = "Military Spy" },
	{ level = 2050, mob = "Pirate" },
	{ level = 2100, mob = "Pirate Captain" },
	{ level = 2150, mob = "Rebel Captain" },
	{ level = 2200, mob = "Military Soldier" },
	{ level = 2250, mob = "Military Spy" },
	{ level = 2300, mob = "Pirate" },
	{ level = 2350, mob = "Pirate Captain" },
	{ level = 2400, mob = "Rebel Captain" },
	{ level = 2450, mob = "Military Soldier" },
	{ level = 2500, mob = "Military Spy" },
	{ level = 2550, mob = "Pirate Captain" },
	{ level = 2600, mob = "Raider" },
	{ level = 2650, mob = "Mercenary" },
	{ level = 2700, mob = "Snow Trooper" },
	{ level = 2750, mob = "Winter Warrior" },
}

--========================================================================
-- DANH SÁCH ĐỒ CẦN MUA
--========================================================================
local SWORDS = {
	"Cutlass", "Katana", "Iron Mace", "Dual Katana", "Bisento", "Wando",
	"Saddi", "Shisui", "Dark Dagger", "Trident", "Triple Katana",
	"Pole (1st Form)", "Koko", "Rengoku", "Yama", "Tushita",
	"Kraken Blade", "Longsword", "Flintlock", "Dark Blade",
}

local GUNS = {
	"Flintlock", "Musket", "Dual Flintlock", "Cannon", "Slingshot",
	"Kabucha", "Serpent Bow", "Bazooka", "Soul Guitar", "Acidum Rifle",
	"Dragonstorm", "Skull Guitar",
}

local STYLES = {
	"Combat", "Dark Step", "Water Kung Fu", "Electric Claw",
	"Dragon Breath", "Superhuman", "Death Step", "Sharkman Karate",
	"Godhuman", "Sanguine Art", "Dragon Talon",
}

local HAKIS = { "Busoshoku", "Kenbunshoku", "Geppo", "Soru" }

--========================================================================
-- HELPER
--========================================================================
local function invoke(name, a, b)
	local ok, res = pcall(function()
		return CommF:InvokeServer(name, a, b)
	end)
	if ok then return res end
	return nil
end

local function data(key)
	local d = plr:FindFirstChild("Data")
	local v = d and d:FindFirstChild(key)
	return v and v.Value
end

local function getLevel()  return data("Level") or 1 end
local function getBeli()   return data("Beli") or 0 end
local function getPoints() return data("Points") or 0 end

local function getChar()
	local c = plr.Character
	if not c then return nil end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	if hrp and hum and hum.Health > 0 then return c, hrp, hum end
	return nil
end

local function tpTo(cf)
	local _, hrp = getChar()
	if not hrp then return end
	if typeof(cf) == "CFrame" then
		hrp.CFrame = cf
	elseif typeof(cf) == "Vector3" then
		hrp.CFrame = CFrame.new(cf + Vector3.new(0, 3, 0))
	end
end

local function questForLevel(lv)
	local pick = QUESTS[1]
	for _, q in ipairs(QUESTS) do
		if lv >= q.level then pick = q else break end
	end
	return pick
end

-- tìm NPC theo tên (Model có Humanoid)
local npcCache = {}
local function findNPC(pattern)
	local now = tick()
	if npcCache.t and now - npcCache.t < 5 then
		for _, npc in ipairs(npcCache.list) do
			if string.find(string.lower(npc.Name), pattern) then return npc end
		end
		return nil
	end
	local list = {}
	for _, v in ipairs(WS:GetChildren()) do
		if v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") then
			table.insert(list, v)
		elseif v:IsA("Folder") then
			for _, c in ipairs(v:GetChildren()) do
				if c:IsA("Model") and c:FindFirstChildOfClass("Humanoid") then
					table.insert(list, c)
				end
			end
		end
	end
	npcCache = { t = now, list = list }
	for _, npc in ipairs(list) do
		if string.find(string.lower(npc.Name), pattern) then return npc end
	end
	return nil
end

--========================================================================
-- ENEMY / COMBAT
--========================================================================
local function enemyFolder()
	return WS:FindFirstChild("Enemies")
end

local function getEnemies(mobName, maxDist)
	local folder = enemyFolder()
	local list = {}
	if not folder then return list end
	local _, hrp = getChar()
	local myPos = hrp and hrp.Position
	for _, v in ipairs(folder:GetChildren()) do
		local hum = v:FindFirstChildOfClass("Humanoid")
		local ehrp = v:FindFirstChild("HumanoidRootPart")
		if hum and ehrp and hum.Health > 0 then
			if (not mobName) or v.Name == mobName then
				local d = myPos and (ehrp.Position - myPos).Magnitude or 0
				if (not maxDist) or d <= maxDist then
					table.insert(list, { model = v, hrp = ehrp, dist = d })
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function equip(name)
	local c = getChar()
	if not c then return nil end
	if c:FindFirstChild(name) then return c:FindFirstChild(name) end
	local bp = plr:FindFirstChild("Backpack")
	if bp and bp:FindFirstChild(name) then
		local hum = c:FindFirstChildOfClass("Humanoid")
		pcall(function() hum:EquipTool(bp[name]) end)
		task.wait(0.1)
		return c:FindFirstChild(name)
	end
	return nil
end

local function toolDamage(t)
	local tip = t.ToolTip or ""
	local dmg = tonumber(string.match(tip, "(%d+)")) or 0
	return dmg
end

local function autoWeapon()
	local c = getChar()
	if not c then return end

	if Config.WeaponName ~= "auto" then
		equip(Config.WeaponName)
		return
	end

	local pool = {}
	local bp = plr:FindFirstChild("Backpack")
	local containers = { c, bp }
	for _, box in pairs(containers) do
		if box then
			for _, t in ipairs(box:GetChildren()) do
				if t:IsA("Tool") and t:FindFirstChild("Handle") then
					table.insert(pool, t)
				end
			end
		end
	end
	if #pool == 0 then return end

	local best, bestDmg = nil, -1
	for _, t in ipairs(pool) do
		local d = toolDamage(t)
		local nm = string.lower(t.Name)
		if Config.AttackMode == "Blox Fruit" and not string.find(nm, "fruit") then
			d = d - 1000
		end
		if d > bestDmg then best, bestDmg = t, d end
	end

	if best then
		local hum = c:FindFirstChildOfClass("Humanoid")
		if best.Parent ~= c then
			pcall(function() hum:EquipTool(best) end)
			task.wait(0.08)
		end
	end
end

local function fastAttackHook()
	if not Config.FastAttack then return end
	pcall(function()
		local cf = require(plr.PlayerScripts:FindFirstChild("CombatFramework"))
		local ac = cf and cf.activeController
		if ac then
			ac.timeToNextAttack = 0
			ac.blocking = false
			if ac.hitboxMagnitude then ac.hitboxMagnitude = 150 end
		end
	end)
end

local function clickAttack()
	local c = getChar()
	if not c then return end
	local tool = c:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function() tool:Activate() end)
	end
end

--========================================================================
-- QUEST
--========================================================================
local currentQuest = nil
local function startQuest(q)
	if not q then return end
	pcall(function() invoke("AbandonQuest") end)
	task.wait(0.15)
	invoke("StartQuest", q.mob, q.level)
	currentQuest = q
end

--========================================================================
-- AUTO FARM LOOP
--========================================================================
task.spawn(function()
	while true do
		local step = task.wait(0.1)
		if not Config.AutoFarm then task.wait(0.5) else
			local c, hrp, hum = getChar()
			if c then
				local lv = getLevel()

				if Config.AutoQuest then
					local q = Config.ManualQuest or questForLevel(lv)
					if q and (not currentQuest or currentQuest.mob ~= q.mob or currentQuest.level ~= q.level) then
						startQuest(q)
					end
				end

				if Config.FastAttack then fastAttackHook() end

				local mobName = (currentQuest and currentQuest.mob) or nil
				local list = getEnemies(mobName, Config.AuraRange * 8)

				if #list > 0 then
					local t = list[1]
					tpTo(t.hrp.CFrame * CFrame.new(0, 0, 4))
					autoWeapon()
					clickAttack()
					if Config.KillAura then
						for _, e in ipairs(getEnemies(nil, Config.AuraRange)) do
							if e.model.Name ~= t.model.Name then
								clickAttack()
								break
							end
						end
					end
				end
			end
		end
	end
end)

--========================================================================
-- AUTO STATS
--========================================================================
task.spawn(function()
	while true do
		task.wait(0.7)
		if Config.AutoStats then
			local pts = getPoints()
			if pts and pts > 0 then
				invoke("AddPoint", Config.StatTarget, 1)
			end
		end
	end
end)

--========================================================================
-- AUTO BUY (kiếm / súng / võ / haki)
--========================================================================
local bought = {}

local function ownsItem(name)
	local c = plr.Character
	if c and c:FindFirstChild(name) then return true end
	local bp = plr:FindFirstChild("Backpack")
	if bp and bp:FindFirstChild(name) then return true end
	return false
end

local function tryBuy(item, dealerPattern)
	if ownsItem(item) or bought[item] then return end
	local dealer = findNPC(dealerPattern)
	if dealer then
		local dhrp = dealer:FindFirstChild("HumanoidRootPart") or dealer:FindFirstChild("UpperTorso")
		if dhrp then
			tpTo(dhrp.CFrame * CFrame.new(0, 0, 5))
			task.wait(0.35)
		end
	end
	invoke("BuyItem", item)
	task.wait(0.2)
	if ownsItem(item) then
		bought[item] = true
		warn("[Zaka] Đã mua: " .. item)
	end
end

task.spawn(function()
	task.wait(3)
	while true do
		task.wait(Config.BuyDelay)
		local beli = getBeli()

		if Config.AutoBuySword then
			for _, name in ipairs(SWORDS) do
				if not bought[name] and not ownsItem(name) then
					tryBuy(name, "sword dealer")
				end
			end
		end

		if Config.AutoBuyGun then
			for _, name in ipairs(GUNS) do
				if not bought[name] and not ownsItem(name) then
					tryBuy(name, "gun dealer")
				end
			end
		end

		if Config.AutoBuyStyle then
			for _, name in ipairs(STYLES) do
				if not bought["style_" .. name] then
					local teacher = findNPC("ability teacher") or findNPC("teacher")
					if teacher then
						local thrp = teacher:FindFirstChild("HumanoidRootPart")
						if thrp then tpTo(thrp.CFrame * CFrame.new(0, 0, 5)); task.wait(0.3) end
					end
					invoke("BuyFightingStyle", name)
					invoke("LearnFightingStyle", name)
					task.wait(0.15)
					bought["style_" .. name] = true
				end
			end
		end

		if Config.AutoBuyHaki then
			for _, name in ipairs(HAKIS) do
				if not bought["haki_" .. name] then
					invoke("BuyHaki", name)
					task.wait(0.15)
					bought["haki_" .. name] = true
				end
			end
		end
	end
end)

--========================================================================
-- AUTO CHEST / AUTO FRUIT
--========================================================================
task.spawn(function()
	while true do
		task.wait(0.5)

		if Config.AutoChest then
			local folder = WS:FindFirstChild("Chests") or WS:FindFirstChild("_Chests")
			if folder then
				for _, ch in ipairs(folder:GetChildren()) do
					if ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Handle") then
						local p = (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Handle"))
						tpTo(p.CFrame * CFrame.new(0, 0, 2))
						task.wait(0.15)
						clickAttack()
						break
					end
				end
			end
		end

		if Config.AutoFruit then
			for _, v in ipairs(WS:GetChildren()) do
				if v:IsA("Tool") and string.find(string.lower(v.Name), "fruit") then
					local h = v:FindFirstChild("Handle")
					if h then
						tpTo(h.CFrame * CFrame.new(0, 1, 0))
						task.wait(0.3)
						if v.Parent == plr.Character then
							if Config.AutoStoreFruit then
								pcall(function() invoke("StoreFruit", v.Name) end)
							end
						end
						break
					end
				end
			end
		end
	end
end)

--========================================================================
-- UI
--========================================================================
local function buildUI()
	local parent = plr:WaitForChild("PlayerGui")
	pcall(function()
		if gethui then parent = gethui() end
	end)

	local old = parent:FindFirstChild("ZakaBloxFruit")
	if old then old:Destroy() end

	local sg = Instance.new("ScreenGui")
	sg.Name = "ZakaBloxFruit"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = parent

	local main = Instance.new("Frame")
	main.Size = UDim2.new(0, 230, 0, 330)
	main.Position = UDim2.new(0, 20, 0, 90)
	main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	main.BackgroundTransparency = 0.05
	main.BorderSizePixel = 0
	main.Active = true
	main.Draggable = true
	main.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = main

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 34)
	title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
	title.BackgroundTransparency = 0.2
	title.BorderSizePixel = 0
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = "ZAKA • BLOX FRUIT FARM"
	title.Parent = main

	local tc = Instance.new("UICorner")
	tc.CornerRadius = UDim.new(0, 10)
	tc.Parent = title

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -12, 1, -44)
	scroll.Position = UDim2.new(0, 6, 0, 40)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = main

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local function addToggle(key, label, order)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -6, 0, 28)
		btn.BackgroundColor3 = Config[key] and Color3.fromRGB(30, 120, 70) or Color3.fromRGB(45, 45, 55)
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 11
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = (Config[key] and "✔  " or "✖  ") .. label
		btn.LayoutOrder = order
		btn.Parent = scroll
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 6)
		c.Parent = btn
		btn.MouseButton1Click:Connect(function()
			Config[key] = not Config[key]
			btn.BackgroundColor3 = Config[key] and Color3.fromRGB(30, 120, 70) or Color3.fromRGB(45, 45, 55)
			btn.Text = (Config[key] and "✔  " or "✖  ") .. label
		end)
	end

	addToggle("AutoFarm",     "Auto Farm + Quest", 1)
	addToggle("FastAttack",   "Đánh nhanh", 2)
	addToggle("KillAura",     "Kill Aura", 3)
	addToggle("AutoStats",    "Tự cộng điểm", 4)
	addToggle("AutoBuySword", "Auto mua Kiếm", 5)
	addToggle("AutoBuyGun",   "Auto mua Súng", 6)
	addToggle("AutoBuyStyle", "Auto mua Võ thuật", 7)
	addToggle("AutoBuyHaki",  "Auto mua Haki", 8)
	addToggle("AutoChest",    "Auto đập rương", 9)
	addToggle("AutoFruit",    "Auto nhặt Trái", 10)
	addToggle("AutoStoreFruit","Auto cất Trái", 11)

	local cycle = Instance.new("TextButton")
	cycle.Size = UDim2.new(1, -6, 0, 28)
	cycle.BackgroundColor3 = Color3.fromRGB(55, 55, 90)
	cycle.BorderSizePixel = 0
	cycle.Font = Enum.Font.Gotham
	cycle.TextSize = 11
	cycle.TextColor3 = Color3.fromRGB(255, 255, 255)
	cycle.Text = "Điểm -> " .. Config.StatTarget
	cycle.LayoutOrder = 12
	cycle.Parent = scroll
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(0, 6)
	cc.Parent = cycle
	local statsList = { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" }
	cycle.MouseButton1Click:Connect(function()
		local idx = 1
		for i, v in ipairs(statsList) do
			if v == Config.StatTarget then idx = i end
		end
		idx = idx % #statsList + 1
		Config.StatTarget = statsList[idx]
		cycle.Text = "Điểm -> " .. Config.StatTarget
	end)
end

pcall(buildUI)

print("[Zaka] Blox Fruit Auto Farm đã chạy. Level hiện tại: " .. tostring(getLevel()))
