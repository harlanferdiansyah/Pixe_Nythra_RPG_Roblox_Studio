--[[
	Pixe Nythra — Summon Saga
	Network helper: membuat / mengambil RemoteFunction dari satu folder.
	Dipakai server (Network.get) dan client (waitForAll).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = {}

local REMOTES_FOLDER = "PixeNythraRemotes"
local NAMES = { "GetState", "Summon", "SellHero", "EquipHero", "Battle" }

local folder = nil

function Network.get(name)
	if not folder then
		folder = ReplicatedStorage:FindFirstChild(REMOTES_FOLDER)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = REMOTES_FOLDER
			folder.Parent = ReplicatedStorage
		end
	end
	local remote = folder:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = folder
	end
	return remote
end

function Network.waitForAll()
	local f = ReplicatedStorage:WaitForChild(REMOTES_FOLDER, 10)
	assert(f, "[PixeNythra] Folder remotes belum dibuat server.")
	local remotes = {}
	for _, name in ipairs(NAMES) do
		local r = f:WaitForChild(name, 10)
		assert(r, "[PixeNythra] Remote hilang: " .. name)
		remotes[name] = r
	end
	return remotes
end

return Network
