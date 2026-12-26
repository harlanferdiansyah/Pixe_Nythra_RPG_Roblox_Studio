--[[
	Pixe Nythra — Summon Saga
	SummonService: sistem gacha (odds, pity, 1x/10x), jual hero, dan manajemen tim.
	Semua hanya di server (server authority).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Config = require(Modules:WaitForChild("GameConfig"))
local GameData = require(Modules:WaitForChild("GameData"))
local Network = require(Modules:WaitForChild("Network"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local BattleService = require(script.Parent:WaitForChild("BattleService"))

local SummonService = {}
local SummonRemote = Network.get("Summon")
local SellRemote = Network.get("SellHero")
local EquipRemote = Network.get("EquipHero")

-- Pilih index secara weighted dari list weight (urutan kecil->besar).
local function weightedPick(weights)
	local total = 0
	for _, w in ipairs(weights) do total += w end
	local roll = math.random() * total
	local accrued = 0
	for i, w in ipairs(weights) do
		accrued += w
		if roll <= accrued then return i end
	end
	return #weights
end

-- Rolling rarity dengan pity. Memperbarui counter pity di profil.
function SummonService.rollRarity(profile)
	profile.PityEpic += 1
	profile.PityLeg += 1
	if profile.PityLeg >= Config.PityLegendary then
		-- Jaminan Legendary+
		profile.PityLeg = 0
		profile.PityEpic = 0
		local i = weightedPick({ Config.Rarities[4].Weight, Config.Rarities[5].Weight })
		return Config.Rarities[3 + i].Name
	end
	if profile.PityEpic >= Config.PityEpic then
		-- Jaminan Epic+
		profile.PityEpic = 0
		local i = weightedPick({
			Config.Rarities[3].Weight,
			Config.Rarities[4].Weight,
			Config.Rarities[5].Weight,
		})
		return Config.Rarities[2 + i].Name
	end
	-- Roll normal
	local weights = {}
	for _, r in ipairs(Config.Rarities) do
		table.insert(weights, r.Weight)
	end
	local name = Config.Rarities[weightedPick(weights)].Name
	local order = GameData.rarityOrder(name)
	if order >= 3 then profile.PityEpic = 0 end
	if order >= 4 then profile.PityLeg = 0 end
	return name
end

-- Menentukan hero dari rarity, membuat instance hero baru di profil.
function SummonService._rollHero(profile)
	local rarity = SummonService.rollRarity(profile)
	local pool = {}
	for _, h in ipairs(Config.Heroes) do
		if h.Rarity == rarity then
			table.insert(pool, h)
		end
	end
	local def = pool[math.random(1, #pool)]
	local hero = DataService.createHero(def)
	table.insert(profile.Heroes, hero)
	if #profile.Team < Config.TeamLimit then
		table.insert(profile.Team, hero.Uid)
	end
	profile.Summons += 1
	return hero
end

local function costFor(count, currency)
	if currency == "gems" then
		return count == 10 and Config.SummonCostGems10 or Config.SummonCostGems1
	end
	return count == 10 and Config.SummonCostGold10 or Config.SummonCostGold1
end

-- Summon: mode = "solo" | "ten"; currency = "gold" | "gems".
SummonRemote.OnServerInvoke = function(player, mode, currency)
	local profile = DataService.get(player)
	if not profile then
		return false, "Profil belum siap.", nil
	end
	if BattleService.isBusy(player) then
		return false, "Tidak bisa summon saat pertarungan berlangsung.", nil
	end
	if type(mode) ~= "string" then mode = "solo" end
	if mode ~= "ten" then mode = "solo" end
	if type(currency) ~= "string" then currency = "gold" end
	if currency ~= "gems" then currency = "gold" end

	local count = mode == "ten" and 10 or 1
	local cost = costFor(count, currency)
	if currency == "gems" then
		if profile.Gems < cost then
			return false, "Gems tidak cukup. Butuh " .. cost .. " gems.", nil
		end
		profile.Gems -= cost
	else
		if profile.Gold < cost then
			return false, "Gold tidak cukup. Butuh " .. cost .. " gold.", nil
		end
		profile.Gold -= cost
	end

	local results, bestOrder = {}, 0
	for _ = 1, count do
		local hero = SummonService._rollHero(profile)
		table.insert(results, hero)
		bestOrder = math.max(bestOrder, GameData.rarityOrder(hero.Rarity))
	end
	DataService.save(player)
	return true, {
		Heroes = results,
		BestRarityOrder = bestOrder,
		Updated = DataService.public(player),
	}, nil
end

-- Jual hero -> gold. Keluar dari tim bila sedang dipasang.
SellRemote.OnServerInvoke = function(player, uid)
	local profile = DataService.get(player)
	if not profile or type(uid) ~= "string" then
		return false, "Permintaan tidak valid.", nil
	end
	if BattleService.isBusy(player) then
		return false, "Tidak bisa menjual saat pertarungan berlangsung.", nil
	end
	for i, h in ipairs(profile.Heroes) do
		if h.Uid == uid then
			local price = Config.SellPrices[h.Rarity] or 10
			for j, teamUid in ipairs(profile.Team) do
				if teamUid == uid then
					table.remove(profile.Team, j)
					break
				end
			end
			table.remove(profile.Heroes, i)
			profile.Gold += price
			if #profile.Heroes == 0 then
				local starter = DataService.createHero(Config.Heroes[1])
				table.insert(profile.Heroes, starter)
				table.insert(profile.Team, starter.Uid)
			end
			DataService.save(player)
			return true, h.Name .. " dijual seharga " .. price .. " gold.", DataService.public(player)
		end
	end
	return false, "Hero tidak ditemukan.", nil
end

-- Pasang/lepas hero di tim (toggle).
EquipRemote.OnServerInvoke = function(player, uid)
	local profile = DataService.get(player)
	if not profile or type(uid) ~= "string" then
		return false, "Permintaan tidak valid.", nil
	end
	if BattleService.isBusy(player) then
		return false, "Tidak bisa mengubah tim saat pertarungan berlangsung.", nil
	end
	local owned = false
	for _, h in ipairs(profile.Heroes) do
		if h.Uid == uid then owned = true; break end
	end
	if not owned then
		return false, "Hero tidak ditemukan.", nil
	end
	for i, teamUid in ipairs(profile.Team) do
		if teamUid == uid then
			table.remove(profile.Team, i)
			return true, "Hero dilepas dari tim.", DataService.public(player)
		end
	end
	if #profile.Team >= Config.TeamLimit then
		return false, "Tim penuh (" .. Config.TeamLimit .. " slot). Lepas hero lain dahulu.", nil
	end
	table.insert(profile.Team, uid)
	return true, "Hero ditambahkan ke tim.", DataService.public(player)
end

return SummonService
