--[[
	Pixe Nythra — Summon Saga
	GameData: helper bersama (server + client) untuk stat hero, rarity, dll.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Config = require(Modules:WaitForChild("GameConfig"))

local GameData = {}

-- Deep copy untuk data yang dikirim user (mencegah mutasi tabel internal).
function GameData.copy(value)
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in pairs(value) do
		out[k] = GameData.copy(v)
	end
	return out
end

function GameData.findHeroDef(id)
	for _, h in ipairs(Config.Heroes) do
		if h.Id == id then return h end
	end
end

function GameData.findEnemyDef(id)
	for _, e in ipairs(Config.Enemies) do
		if e.Id == id then return e end
	end
end

function GameData.findRarity(name)
	for _, r in ipairs(Config.Rarities) do
		if r.Name == name then return r end
	end
end

function GameData.rarityOrder(name)
	local r = GameData.findRarity(name)
	return r and r.Order or 0
end

function GameData.rarityColor(name)
	local r = GameData.findRarity(name)
	return r and r.Color or Color3.fromRGB(185, 190, 200)
end

function GameData.heroStats(def, level)
	level = math.max(1, math.min(level or 1, Config.MaxLevel))
	return {
		Power = def.BasePower + Config.PowerBonus(level),
		MaxHP = def.BaseHP + Config.HpBonus(level),
	}
end

function GameData.heroStatsFromHero(hero)
	local def = GameData.findHeroDef(hero.Id)
	if not def then
		return { Power = 1, MaxHP = 1 }
	end
	return GameData.heroStats(def, hero.Level)
end

function GameData.xpNeeded(level)
	return Config.XpForLevel(level)
end

-- Daftar rarity dengan persentase & akumulasi untuk bar pity/rates UI.
function GameData.rarityChances()
	local total = 0
	for _, r in ipairs(Config.Rarities) do total += r.Weight end
	local out, accrued = {}, 0
	for _, r in ipairs(Config.Rarities) do
		accrued += r.Weight
		table.insert(out, {
			Name = r.Name,
			Color = r.Color,
			Order = r.Order,
			Percent = math.floor((r.Weight / total) * 1000) / 10,
			Accrued = accrued,
		})
	end
	return out
end

-- Ringkasan config yang dikirim ke client lewat GetState.
function GameData.summonConfig()
	return {
		GameName = Config.GameName,
		Gold1 = Config.SummonCostGold1,
		Gold10 = Config.SummonCostGold10,
		Gems1 = Config.SummonCostGems1,
		Gems10 = Config.SummonCostGems10,
		TeamLimit = Config.TeamLimit,
		MaxLevel = Config.MaxLevel,
		PityEpic = Config.PityEpic,
		PityLeg = Config.PityLegendary,
		Rarities = Config.Rarities,
		SellPrices = Config.SellPrices,
	}
end

return GameData
