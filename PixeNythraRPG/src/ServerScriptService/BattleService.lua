--[[
	Pixe Nythra — Summon Saga
	BattleService: auto-battle gelombang monster di arena 3D (server authority).
	Simulasi tick 0.2s; serangan otomatis (projectile), crit, heal support,
	HP bar billboard, damage number, boss tiap wave kelipatan 5.
]]
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Config = require(Modules:WaitForChild("GameConfig"))
local GameData = require(Modules:WaitForChild("GameData"))
local Network = require(Modules:WaitForChild("Network"))

local DataService = require(script.Parent:WaitForChild("DataService"))

local BattleService = {}
local BattleRemote = Network.get("Battle")

local battles = {} -- player -> battle (lock + handle)

function BattleService.isBusy(player)
	return battles[player] ~= nil
end

-- ============ WORLD INSTANCE HELPERS ============
local function getBattleRoot()
	local world = Workspace:FindFirstChild("NythraWorld")
	if not world then
		world = Instance.new("Folder")
		world.Name = "NythraWorld"
		world.Parent = Workspace
	end
	local folder = world:FindFirstChild("Battles")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Battles"
		folder.Parent = world
	end
	return folder
end

local function makePart(name, size, position, color, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function makeTextBillboard(text, color, size, offset, parent)
	local gui = Instance.new("BillboardGui")
	gui.Size = size
	gui.StudsOffset = offset
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBlack
	label.TextStrokeTransparency = 0.3
	label.TextScaled = true
	label.Parent = gui
	gui.Label = label
	return gui
end

local function makeHpBar(unit)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(96, 12)
	gui.StudsOffset = Vector3.new(0, 2.4, 0)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = unit.Root

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
	bg.BorderSizePixel = 0
	bg.Parent = gui
	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0, 5)
	c1.Parent = bg

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = unit.HealthColor
	fill.BorderSizePixel = 0
	fill.Parent = bg
	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0, 5)
	c2.Parent = fill

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = ""
	label.Font = Enum.Font.Gotham
	label.TextSize = 9
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Parent = gui

	return { Gui = gui, Fill = fill, Label = label }
end

local function updateHpBar(unit)
	if not unit.HpBar then return end
	local ratio = math.clamp(unit.HP / unit.MaxHP, 0, 1)
	unit.HpBar.Fill.Size = UDim2.new(ratio, 0, 1, 0)
	unit.HpBar.Label.Text = math.floor(unit.HP) .. "/" .. unit.MaxHP
end

local function spawnUnit(kind, def, level, position, folder, nameOverride)
	local isHero = kind == "hero"
	local color = def.Color
	local size = isHero and Vector3.new(1.8, 3.4, 1.8) or Vector3.new(2.2, 3.0, 2.2)
	local root = makePart("root", size, position, color, folder)

	local unit = {
		Kind = kind,
		Def = def,
		Color = color,
		HealthColor = isHero and Color3.fromRGB(95, 215, 120) or Color3.fromRGB(235, 85, 85),
		DisplayName = nameOverride or def.Name,
		Alive = true,
		Root = root,
		AttackCount = 0,
		NextAt = 0,
		Level = level or 1,
	}

	if isHero then
		local stats = GameData.heroStats(def, level)
		unit.Power = stats.Power
		unit.MaxHP = stats.MaxHP
		unit.HP = stats.MaxHP
		unit.AtkInterval = def.AttackInterval or 1.2
		unit.Role = def.Role or "Ranger"
		unit.SkillEvery = def.SkillEvery or Config.SkillEveryDefault
		unit.SkillMult = def.SkillMult or Config.SkillMultDefault
		local visor = makePart("visor", Vector3.new(1.1, 0.5, 1.1), position + Vector3.new(0, 1.15, 0), Color3.fromRGB(18, 20, 32), folder)
		unit.Visor = visor
		local crown = makePart("hero_crown", Vector3.new(1.15, 0.26, 1.15), position + Vector3.new(0, 1.88, 0), color:Lerp(Color3.new(1, 1, 1), 0.3), folder)
		local body = makePart("hero_body", Vector3.new(2.05, 1.05, 1.55), position + Vector3.new(0, -0.9, 0), color:Lerp(Color3.fromRGB(25, 24, 42), 0.28), folder)
		unit.Crown = crown
		unit.Body = body
	else
		unit.Power = math.floor(def.BasePower * Config.EnemyPowerFactor(level))
		unit.MaxHP = math.floor(def.BaseHP * Config.EnemyHpFactor(level))
		unit.HP = unit.MaxHP
		unit.AtkInterval = 1.5
		local hornLeft = makePart("monster_horn", Vector3.new(0.42, 0.9, 0.42), position + Vector3.new(-0.72, 1.72, 0), color:Lerp(Color3.new(1, 1, 1), 0.25), folder)
		local hornRight = makePart("monster_horn", Vector3.new(0.42, 0.9, 0.42), position + Vector3.new(0.72, 1.72, 0), color:Lerp(Color3.new(1, 1, 1), 0.25), folder)
		unit.Horns = { hornLeft, hornRight }
	end

	unit.NameLabel = makeTextBillboard(unit.DisplayName, color, UDim2.fromOffset(150, 22), Vector3.new(0, 3.6, 0), root)
	unit.HpBar = makeHpBar(unit)
	updateHpBar(unit)
	return unit
end

-- ============ COMBAT VISUAL HELPERS ============
local function flashHit(unit)
	local original = unit.Root.Color
	unit.Root.Color = Color3.fromRGB(255, 255, 255)
	task.delay(0.09, function()
		if unit.Root and unit.Root.Parent then
			unit.Root.Color = original
		end
	end)
end

local function floatNumber(unit, text, color)
	local gui = makeTextBillboard(text, color, UDim2.fromOffset(120, 26), Vector3.new(math.random(-2, 2), 3.5, 0), unit.Root)
	local label = gui.Label
	label.TextTransparency = 1
	local appear = TweenService:Create(label, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 })
	appear:Play()
	task.delay(0.65, function()
		local fade = TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 })
		fade:Play()
		task.delay(0.45, function()
			if gui.Parent then gui:Destroy() end
		end)
	end)
end

local function killUnit(unit)
	if not unit.Alive then return end
	unit.Alive = false
	if unit.Visor and unit.Visor.Parent then unit.Visor:Destroy() end
	if unit.Crown and unit.Crown.Parent then unit.Crown:Destroy() end
	if unit.Body and unit.Body.Parent then unit.Body:Destroy() end
	for _, horn in ipairs(unit.Horns or {}) do if horn.Parent then horn:Destroy() end end
	local tween = TweenService:Create(unit.Root, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.zero })
	tween:Play()
	tween.Completed:Connect(function()
		if unit.Root.Parent then unit.Root:Destroy() end
	end)
end

local function shootProjectile(attacker, target, folder)
	local start = attacker.Root.Position + Vector3.new(0, 1.5, 0)
	local finish = target.Root.Position + Vector3.new(0, 1.2, 0)
	local proj = makePart("proj", Vector3.new(0.6, 0.6, 0.6), start, attacker.Color, folder)
	proj.Material = Enum.Material.Neon
	local tween = TweenService:Create(proj, TweenInfo.new(0.22, Enum.EasingStyle.Linear), { Position = finish })
	tween:Play()
	tween.Completed:Connect(function()
		if proj.Parent then proj:Destroy() end
		if target.Alive then flashHit(target) end
	end)
end

-- Efek skill: gelombang (AOE) yang membesar lalu hilang.
local function spawnShockwave(position, color, folder)
	local disc = makePart("shock", Vector3.new(2, 0.3, 2), position + Vector3.new(0, 0.3, 0), color, folder)
	disc.Material = Enum.Material.Neon
	local tween = TweenService:Create(disc, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(Config.SkillRange, 0.3, Config.SkillRange) })
	tween:Play()
	tween.Completed:Connect(function()
		if disc.Parent then disc:Destroy() end
	end)
end

-- Pemutar suara opsional. SoundId kosong => dibiarkan senyap, tidak error.
local function playSfx(soundId, volume)
	if not soundId or soundId == "" then return end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume or 0.5
	sound.Parent = game:GetService("SoundService")
	sound:Play()
	task.delay(3, function()
		if sound.Parent then sound:Destroy() end
	end)
end

-- ============ CORE BATTLE ============
local function aliveUnits(list)
	local out = {}
	for _, u in ipairs(list) do
		if u.Alive then table.insert(out, u) end
	end
	return out
end

local function lowestHp(list)
	local target, best = nil, math.huge
	for _, u in ipairs(list) do
		if u.HP < best then best = u.HP; target = u end
	end
	return target
end

-- Jalankan satu pertarungan penuh (blocking sampai selesai).
-- Returns: result table {Won, Message, Wave, Challenge, IsBoss, EnemyName,
--                        Kills, RewardGold, RewardGems, XpGained, LevelUps}
local function runBattle(player, challenge, battleFolder)
	local profile = DataService.get(player)
	local wave = profile.Wave

	-- Offset per pemain agar battle bersamaan tidak bertabrakan.
	local playerIndex = 1
	for _, p in ipairs(Players:GetPlayers()) do
		if p == player then break end
		playerIndex += 1
	end
	local center = Vector3.new(-22 + (playerIndex - 1) * 15, 4.6, Config.ArenaZ)

	-- Bangun tim hero
	local heroes, enemies = {}, {}
	local heroSlotsX = { -6, -2, 2, 6 }
	for i, uid in ipairs(profile.Team) do
		local hero = nil
		for _, h in ipairs(profile.Heroes) do
			if h.Uid == uid then hero = h; break end
		end
		if hero then
			local def = GameData.findHeroDef(hero.Id)
			if def then
				local u = spawnUnit("hero", def, hero.Level, center + Vector3.new(heroSlotsX[i] or 0, 0, -11), battleFolder)
				u.Uid = hero.Uid
				u.HeroData = hero
				table.insert(heroes, u)
			end
		end
	end
	if #heroes == 0 then
		task.wait(0.2)
		if battleFolder.Parent then battleFolder:Destroy() end
		battles[player] = nil
		return { Won = false, Message = "Tim kosong.", Kills = 0 }
	end

	-- Bangun musuh / boss
	local isBoss = challenge or (wave % 5 == 0)
	local bossDef = nil
	if isBoss then
		local idx = (math.floor((wave - 1) / 5) % #Config.Bosses) + 1
		bossDef = Config.Bosses[idx]
		local u = spawnUnit("enemy", bossDef, wave, center + Vector3.new(0, 0, 11), battleFolder, "★ " .. bossDef.Name .. " ★")
		u.IsBoss = true
		if challenge then
			u.HP = math.floor(u.MaxHP * 2.5)
			u.MaxHP = u.HP
			u.Power = math.floor(u.Power * 1.5)
		end
		updateHpBar(u)
		table.insert(enemies, u)
	else
		local count = Config.WaveEnemyCount(wave)
		for i = 1, count do
			local template = Config.Enemies[((wave - 1 + i - 1) % #Config.Enemies) + 1]
			local off = ((i - 1) - (count - 1) / 2) * 3.2
			local u = spawnUnit("enemy", template, wave, center + Vector3.new(off, 0, 11), battleFolder)
			table.insert(enemies, u)
		end
	end

	local kills = 0
	local finished = false
	local won = false

	local function doAttack(attacker, defender)
		if not attacker.Alive or not defender.Alive then return end
		local crit = math.random() < Config.CritChance
		local variance = 0.9 + math.random() * 0.2
		local isSkill = attacker.SkillEvery ~= nil and (attacker.AttackCount % attacker.SkillEvery == 0) or false
		local skillMult = isSkill and (attacker.SkillMult or Config.SkillMultDefault) or 1
		local dmg = math.floor(attacker.Power * variance * (crit and Config.CritMultiplier or 1) * skillMult)
		shootProjectile(attacker, defender, battleFolder)
		defender.HP = math.max(0, defender.HP - dmg)
		local numColor = isSkill and Color3.fromRGB(255, 120, 240) or (crit and Color3.fromRGB(255, 205, 60) or Color3.fromRGB(255, 235, 190))
		floatNumber(defender, (isSkill and "SKILL! " or "") .. (crit and "CRIT " or "") .. tostring(dmg), numColor)
		if isSkill then
			spawnShockwave(defender.Root.Position, attacker.Color, battleFolder)
		end
		playSfx(Config.Sounds[isSkill and "Skill" or "Hit"], 0.4)
		updateHpBar(defender)
		if defender.HP <= 0 then
			killUnit(defender)
			if defender.Kind == "enemy" then kills += 1 end
		end
	end

	local function doSupport(attacker, allied)
		local candidates = {}
		for _, u in ipairs(allied) do
			if u.Alive and u.HP < u.MaxHP then table.insert(candidates, u) end
		end
		if #candidates == 0 then return end
		local target = candidates[1]
		for _, u in ipairs(candidates) do
			if u.HP < target.HP then target = u end
		end
		local heal = math.floor(attacker.Power * Config.SuppHealRatio)
		target.HP = math.min(target.MaxHP, target.HP + heal)
		floatNumber(target, "+" .. heal, Color3.fromRGB(120, 240, 130))
		updateHpBar(target)
	end

	-- Anti-macet: batas maksimum tick (~6 menit).
	local maxTicks = 1800

	local now = os.clock()
	for _, u in ipairs(heroes) do u.NextAt = now + 0.25 + math.random() * 0.5 end
	for _, u in ipairs(enemies) do u.NextAt = now + 0.25 + math.random() * 0.5 end

	local tickCount = 0
	while not finished do
		task.wait(Config.TickInterval)
		tickCount += 1

		-- Player keluar / data hilang / timeout -> hentikan tanpa reward.
		if not Players:FindFirstChild(player.Name) or not DataService.get(player) or tickCount > maxTicks then
			won = false
			finished = true
			break
		end

		local heroesAlive = aliveUnits(heroes)
		local enemiesAlive = aliveUnits(enemies)
		if #enemiesAlive == 0 then
			won = true
			finished = true
			break
		end
		if #heroesAlive == 0 then
			won = false
			finished = true
			break
		end

		now = os.clock()
		for _, u in ipairs(heroes) do
			if u.Alive and now >= u.NextAt then
				u.NextAt = now + u.AtkInterval
				u.AttackCount += 1
				local target = lowestHp(enemiesAlive)
				if target then doAttack(u, target) end
				if u.Role == "Support" and u.AttackCount % Config.SuppHealEvery == 0 then
					doSupport(u, heroes)
				end
			end
		end
		if not finished then
			enemiesAlive = aliveUnits(enemies)
			for _, u in ipairs(enemies) do
				if u.Alive and now >= u.NextAt then
					u.NextAt = now + u.AtkInterval
					local target = lowestHp(heroesAlive)
					if target then doAttack(u, target) end
				end
			end
		end
	end

	-- ============ REWARDS ============
	local rewardGold, rewardGems, xpGained = 0, 0, 0
	local levelUps = {}

	if won and DataService.get(player) then
		profile = DataService.get(player)
		if isBoss then
			rewardGold = (bossDef.Reward + wave * 12) * (challenge and 3 or 1)
			rewardGems = 5 + math.floor(wave / 5)
		else
			for _, u in ipairs(enemies) do
				rewardGold += u.Def.Reward or 0
			end
			rewardGold += wave * 8
		end
		profile.Gold += rewardGold
		profile.Gems += rewardGems
		profile.Wins += 1
		if not challenge then
			profile.Wave = wave + 1
		end
		xpGained = 35 + wave * 4
		for _, u in ipairs(heroes) do
			local h = u.HeroData
			if h then
				local before = h.Level
				h.Exp += xpGained
				while h.Level < Config.MaxLevel and h.Exp >= Config.XpForLevel(h.Level) do
					h.Exp -= Config.XpForLevel(h.Level)
					h.Level += 1
				end
				if h.Level > before then
					table.insert(levelUps, { Uid = h.Uid, Name = h.Name, Level = h.Level })
				end
			end
		end
		DataService.save(player)
	elseif not won then
		if DataService.get(player) then
			profile.Losses += 1
			DataService.save(player)
		end
	end

	-- Suara hasil battle (jika diisi di GameConfig).
	playSfx(Config.Sounds[won and "Victory" or "Defeat"], 0.6)

	task.wait(1.0)
	if battleFolder.Parent then battleFolder:Destroy() end
	battles[player] = nil

	return {
		Won = won,
		Challenge = challenge,
		Wave = wave,
		IsBoss = isBoss,
		EnemyName = (isBoss and bossDef and bossDef.Name) or ("Wave " .. wave .. " Monsters"),
		Kills = kills,
		RewardGold = rewardGold,
		RewardGems = rewardGems,
		XpGained = xpGained,
		LevelUps = levelUps,
		Message = won and ("VICTORY! Wave " .. wave .. " berhasil dikalahkan.") or ("DEFEAT! Kalah di Wave " .. wave .. ". Perkuat tim lalu coba lagi."),
	}
end

-- Battle remote (blocking sampai battle selesai).
BattleRemote.OnServerInvoke = function(player, challenge)
	local profile = DataService.get(player)
	if not profile then
		return false, "Profil belum siap.", nil
	end
	if battles[player] then
		return false, "Pertarungan sedang berlangsung.", nil
	end
	if #profile.Team == 0 then
		return false, "Masukkan minimal 1 hero ke tim.", nil
	end

	local battleFolder = Instance.new("Folder")
	battleFolder.Name = "Battle_" .. player.UserId
	battleFolder.Parent = getBattleRoot()
	battles[player] = battleFolder

	local ok, result = pcall(runBattle, player, challenge == true, battleFolder)
	if not ok then
		warn("[PixeNythra] Battle error:", player.Name, result)
		if battleFolder.Parent then battleFolder:Destroy() end
		battles[player] = nil
		return false, "Terjadi kesalahan pada pertarungan.", nil
	end
	return true, result, DataService.public(player)
end

return BattleService




