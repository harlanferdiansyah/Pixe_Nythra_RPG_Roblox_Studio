--[[
	Pixe Nythra — Summon Saga
	Shared Game Configuration
	Semua angka keseimbangan, ekonomi, rarity, hero, dan musuh ada di sini.
	ROJO: file .lua di src/ReplicatedStorage/Modules -> ModuleScript.
]]
local Config = {}

Config.GameName = "PIXE NYTHRA — SUMMON SAGA"
Config.DataStoreName = "PixeNythra_SummonSaga_v2"
Config.AutoSaveSeconds = 60
Config.StartingGold = 750
Config.StartingGems = 0
Config.MaxLevel = 100
Config.TeamLimit = 4

-- ============ EKONOMI SUMMON ============
Config.SummonCostGold1 = 150
Config.SummonCostGold10 = 1350
Config.SummonCostGems1 = 60
Config.SummonCostGems10 = 540
Config.SellPrices = {
	Common = 40,
	Rare = 120,
	Epic = 350,
	Legendary = 900,
	Mythic = 2500,
}

-- ============ PITY SYSTEM ============
-- PityEpic: jamin Epic+ tiap N summon.
-- PityLeg: jamin Legendary+ tiap N summon.
Config.PityEpic = 10
Config.PityLegendary = 40

-- ============ RARITY (total weight = 100) ============
Config.Rarities = {
	{ Name = "Common",    Weight = 50, Order = 1, Color = Color3.fromRGB(185, 190, 200), Multiplier = 1.0 },
	{ Name = "Rare",      Weight = 28, Order = 2, Color = Color3.fromRGB(80, 165, 255),  Multiplier = 1.35 },
	{ Name = "Epic",      Weight = 14, Order = 3, Color = Color3.fromRGB(190, 95, 255),  Multiplier = 1.8 },
	{ Name = "Legendary", Weight = 6,  Order = 4, Color = Color3.fromRGB(255, 195, 60),  Multiplier = 2.6 },
	{ Name = "Mythic",    Weight = 2,  Order = 5, Color = Color3.fromRGB(255, 75, 120),  Multiplier = 4.0 },
}

-- ============ HERO DEFINITIONS ============
Config.Heroes = {
	{ Id = "moss_guard",      Name = "Moss Guard",      Rarity = "Common",    Role = "Tank",     BasePower = 13, BaseHP = 150, AttackInterval = 1.3, Color = Color3.fromRGB(90, 170, 105) },
	{ Id = "ember_scout",     Name = "Ember Scout",     Rarity = "Common",    Role = "Ranger",   BasePower = 17, BaseHP = 105, AttackInterval = 1.0, Color = Color3.fromRGB(235, 115, 65) },
	{ Id = "pebble_druid",    Name = "Pebble Druid",    Rarity = "Common",    Role = "Support",  BasePower = 15, BaseHP = 130, AttackInterval = 1.4, Color = Color3.fromRGB(120, 185, 95) },
	{ Id = "tide_mage",       Name = "Tide Mage",       Rarity = "Rare",      Role = "Mage",     BasePower = 25, BaseHP = 125, AttackInterval = 1.3, Color = Color3.fromRGB(65, 155, 220) },
	{ Id = "stone_brawler",   Name = "Stone Brawler",   Rarity = "Rare",      Role = "Tank",     BasePower = 22, BaseHP = 230, AttackInterval = 1.4, Color = Color3.fromRGB(130, 132, 148) },
	{ Id = "mist_assassin",   Name = "Mist Assassin",   Rarity = "Rare",      Role = "Assassin", BasePower = 26, BaseHP = 120, AttackInterval = 0.85, Color = Color3.fromRGB(150, 120, 215) },
	{ Id = "neon_fox",        Name = "Neon Fox",        Rarity = "Epic",      Role = "Assassin", BasePower = 39, BaseHP = 165, AttackInterval = 0.8, Color = Color3.fromRGB(195, 90, 235) },
	{ Id = "thunder_wyvern",  Name = "Thunder Wyvern",  Rarity = "Epic",      Role = "Mage",     BasePower = 36, BaseHP = 205, AttackInterval = 1.25, Color = Color3.fromRGB(95, 110, 245) },
	{ Id = "iron_bastion",    Name = "Iron Bastion",    Rarity = "Epic",      Role = "Tank",     BasePower = 34, BaseHP = 260, AttackInterval = 1.4, Color = Color3.fromRGB(95, 115, 130) },
	{ Id = "sun_paladin",     Name = "Sun Paladin",     Rarity = "Legendary", Role = "Tank",     BasePower = 62, BaseHP = 390, AttackInterval = 1.25, Color = Color3.fromRGB(245, 190, 65) },
	{ Id = "star_witch",      Name = "Star Witch",      Rarity = "Legendary", Role = "Mage",     BasePower = 68, BaseHP = 240, AttackInterval = 1.15, Color = Color3.fromRGB(110, 130, 255) },
	{ Id = "nythra_overlord", Name = "Nythra Overlord", Rarity = "Mythic",    Role = "Overlord", BasePower = 105, BaseHP = 520, AttackInterval = 1.1, Color = Color3.fromRGB(230, 65, 115) },
	-- ===== Heroes tambahan (perluasan) =====
	{ Id = "bramble_runner", Name = "Bramble Runner", Rarity = "Common",    Role = "Ranger",   BasePower = 16, BaseHP = 110, AttackInterval = 0.95, Color = Color3.fromRGB(85, 190, 140) },
	{ Id = "coral_singer",   Name = "Coral Singer",   Rarity = "Rare",      Role = "Support",  BasePower = 24, BaseHP = 135, AttackInterval = 1.35, SkillEvery = 3, Color = Color3.fromRGB(240, 130, 150) },
	{ Id = "quantum_blade",  Name = "Quantum Blade",  Rarity = "Epic",      Role = "Assassin", BasePower = 41, BaseHP = 170, AttackInterval = 0.78, SkillEvery = 3, SkillMult = 1.5, Color = Color3.fromRGB(40, 230, 230) },
	{ Id = "dawn_hydra",     Name = "Dawn Hydra",     Rarity = "Legendary", Role = "Mage",     BasePower = 65, BaseHP = 360, AttackInterval = 1.2, Color = Color3.fromRGB(255, 180, 60) },
	{ Id = "starlord_nythra",Name = "Starlord Nythra",Rarity = "Mythic",    Role = "Overlord", BasePower = 118, BaseHP = 560, AttackInterval = 1.0, SkillEvery = 3, SkillMult = 1.5, Color = Color3.fromRGB(255, 110, 190) },
}

-- ============ ENEMY TEMPLATES ============
Config.Enemies = {
	{ Id = "mossling",      Name = "Mossling",     BaseHP = 60,  BasePower = 9,  Reward = 30,  Color = Color3.fromRGB(95, 180, 95) },
	{ Id = "cave_crawler",  Name = "Cave Crawler", BaseHP = 110, BasePower = 14, Reward = 50,  Color = Color3.fromRGB(125, 105, 155) },
	{ Id = "ember_golem",   Name = "Ember Golem",  BaseHP = 200, BasePower = 20, Reward = 80,  Color = Color3.fromRGB(220, 105, 55) },
	{ Id = "frost_reaper",  Name = "Frost Reaper", BaseHP = 300, BasePower = 26, Reward = 120, Color = Color3.fromRGB(95, 200, 220) },
}
Config.Bosses = {
	{ Id = "nythra_warden",   Name = "Nythra Warden",   BaseHP = 700,  BasePower = 35, Reward = 350, Color = Color3.fromRGB(185, 65, 115) },
	{ Id = "dragon_lord",     Name = "Dragon Lord",     BaseHP = 1200, BasePower = 46, Reward = 550, Color = Color3.fromRGB(180, 70, 60) },
	{ Id = "fallen_overlord", Name = "Fallen Overlord", BaseHP = 2000, BasePower = 60, Reward = 900, Color = Color3.fromRGB(70, 45, 130) },
}

-- ============ KOMBAT ============
Config.TickInterval = 0.2
Config.CritChance = 0.12
Config.CritMultiplier = 1.8
Config.SuppHealEvery = 3
Config.SuppHealRatio = 0.35

-- ============ SKILL / EFEK ============
-- Hero memicu "SKILL!" setiap SkillEvery serangan (default 4) dengan
-- damage xSkillMult (default 1.6) + gelombang visual (AOE) di target.
Config.SkillEveryDefault = 4
Config.SkillMultDefault = 1.6
Config.SkillRange = 18 -- radius (studs) shockwave visual

-- ============ SUARA OPSIONAL ============
-- Isi dengan rbxassetid dari audio MILIKMU setelah di-upload di Create > Audio.
-- Contoh: SoundId = "rbxassetid://1234567890". Kosongkan = senyap (aman).
Config.Sounds = {
	Hit = "",
	Skill = "",
	Victory = "",
	Defeat = "",
	Summon = "",
	Rare = "",
}

-- ============ PROGRESSI ============
function Config.XpForLevel(level)
	return 100 + (level - 1) * 25
end
function Config.PowerBonus(level)
	return (level - 1) * 3
end
function Config.HpBonus(level)
	return (level - 1) * 15
end

-- ============ SKALING GELOMBANG ============
function Config.EnemyHpFactor(wave)
	return 1 + (wave - 1) * 0.18
end
function Config.EnemyPowerFactor(wave)
	return 1 + (wave - 1) * 0.10
end
function Config.WaveEnemyCount(wave)
	return math.min(2 + math.floor(wave / 2), 6)
end

-- ============ DUNIA / ARENA ============
Config.ArenaCenter = Vector3.new(0, 0, 185)
Config.ArenaZ = 185

return Config
