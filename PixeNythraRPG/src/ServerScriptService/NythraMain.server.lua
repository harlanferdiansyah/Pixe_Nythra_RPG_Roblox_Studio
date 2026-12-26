--[[
	Pixe Nythra — Summon Saga
	NythraMain: boot server — build dunia, init service, remote GetState.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local Config = require(Modules:WaitForChild("GameConfig"))
local GameData = require(Modules:WaitForChild("GameData"))
local Network = require(Modules:WaitForChild("Network"))

local WorldService = require(script.Parent:WaitForChild("WorldService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local SummonService = require(script.Parent:WaitForChild("SummonService"))
local BattleService = require(script.Parent:WaitForChild("BattleService"))

-- Bangun dunia & mulai autosave profil yang sudah online.
WorldService.build()
DataService.startAutoSave()

-- State publik untuk client (profil + ringkasan config).
local GetState = Network.get("GetState")
GetState.OnServerInvoke = function(player)
	local profile = DataService.public(player)
	if not profile then
		return nil
	end
	return {
		Profile = profile,
		Config = GameData.summonConfig(),
	}
end

-- muat profil pemain yang masuk sebelum boot (jika ada).
for _, player in ipairs(Players:GetPlayers()) do
	if not DataService.get(player) then
		DataService.load(player)
	end
end

print("[" .. Config.GameName .. "] Server siap & berjalan.")
