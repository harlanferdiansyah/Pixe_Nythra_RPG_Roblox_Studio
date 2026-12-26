--[[
	Pixe Nythra — Summon Saga
	DataService: profil pemain + DataStore + autosave.
	ModuleScript (ROJO: .lua di ServerScriptService).
]]
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Config = require(Modules:WaitForChild("GameConfig"))
local GameData = require(Modules:WaitForChild("GameData"))

local DataService = {}

local profiles = {}
local Store = DataStoreService:GetDataStore(Config.DataStoreName)

function DataService.fresh()
	return {
		Gold = Config.StartingGold,
		Gems = Config.StartingGems,
		Wave = 1,
		Wins = 0,
		Losses = 0,
		Summons = 0,
		PityEpic = 0,
		PityLeg = 0,
		Heroes = {},
		Team = {},
	}
end

function DataService.createHero(def)
	return {
		Uid = HttpService:GenerateGUID(false),
		Id = def.Id,
		Name = def.Name,
		Rarity = def.Rarity,
		Level = 1,
		Exp = 0,
	}
end

-- Migrasi + validasi data lama menjadi format kanonik.
function DataService.sanitize(data)
	if type(data) ~= "table" then data = {} end
	local out = DataService.fresh()
	out.Gold = math.max(0, math.floor(tonumber(data.Gold) or Config.StartingGold))
	out.Gems = math.max(0, math.floor(tonumber(data.Gems) or 0))
	out.Wave = math.max(1, math.floor(tonumber(data.Wave) or 1))
	out.Wins = math.max(0, math.floor(tonumber(data.Wins) or 0))
	out.Losses = math.max(0, math.floor(tonumber(data.Losses) or 0))
	out.Summons = math.max(0, math.floor(tonumber(data.Summons) or 0))
	out.PityEpic = math.max(0, math.floor(tonumber(data.PityEpic) or 0))
	out.PityLeg = math.max(0, math.floor(tonumber(data.PityLeg) or 0))
	local rawHeroes = type(data.Heroes) == "table" and data.Heroes or {}
	-- pastikan duplicate Uid dibuang
	local seenUid = {}
	for _, h in ipairs(rawHeroes) do
		local def = GameData.findHeroDef(h.Id)
		local uid = tostring(h.Uid)
		if def and uid ~= "" and not seenUid[uid] then
			seenUid[uid] = true
			table.insert(out.Heroes, {
				Uid = uid,
				Id = def.Id,
				Name = def.Name,
				Rarity = def.Rarity,
				Level = math.max(1, math.min(Config.MaxLevel, math.floor(tonumber(h.Level) or 1))),
				Exp = math.max(0, math.floor(tonumber(h.Exp) or 0)),
			})
		end
	end
	local rawTeam = type(data.Team) == "table" and data.Team or {}
	local seenTeam = {}
	for _, uid in ipairs(rawTeam) do
		uid = tostring(uid)
		local owned = seenUid[uid]
		if owned and not seenTeam[uid] and #out.Team < Config.TeamLimit then
			seenTeam[uid] = true
			table.insert(out.Team, uid)
		end
	end
	-- Starter hero gratis bila koleksi kosong (atau tidak punya hero sama sekali).
	if #out.Heroes == 0 then
		local starter = DataService.createHero(Config.Heroes[1])
		table.insert(out.Heroes, starter)
		table.insert(out.Team, starter.Uid)
	end
	return out
end

function DataService.load(player)
	local key = "player_" .. player.UserId
	local ok, loaded = pcall(function()
		return Store:GetAsync(key)
	end)
	if not ok then
		warn("[PixeNythra] Load gagal untuk", player.Name, loaded)
	end
	profiles[player] = DataService.sanitize(ok and loaded)
	return profiles[player]
end

function DataService.get(player)
	return profiles[player]
end

-- Salinan publik (safe) untuk dikirim ke client.
function DataService.public(player)
	local data = profiles[player]
	return data and GameData.copy(data) or nil
end

function DataService.save(player)
	local data = profiles[player]
	if not data then return end
	local key = "player_" .. player.UserId
	local ok, err = pcall(function()
		Store:SetAsync(key, GameData.copy(data))
	end)
	if not ok then
		warn("[PixeNythra] Save gagal untuk", player.Name, err)
	end
	return ok
end

function DataService.startAutoSave()
	task.spawn(function()
		while true do
			task.wait(Config.AutoSaveSeconds)
			for _, player in ipairs(Players:GetPlayers()) do
				DataService.save(player)
			end
		end
	end)
end

-- Boot: muat profil yang sudah online sebelum script ini direquire.
local function loadExistingPlayers()
	for _, player in ipairs(Players:GetPlayers()) do
		if not profiles[player] then
			DataService.load(player)
		end
	end
end
loadExistingPlayers()

Players.PlayerAdded:Connect(function(player)
	task.wait(math.random() * 1.5) -- stagger data store load
	if not profiles[player] then
		DataService.load(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	DataService.save(player)
	profiles[player] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		DataService.save(player)
	end
end)

return DataService
