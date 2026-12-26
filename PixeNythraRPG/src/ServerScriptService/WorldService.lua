--[[
	Pixe Nythra — Summon Saga
	WorldService: membangun dunia voxel (hub + plaza + altar + arena).
	ModuleScript; dipanggil sekali di NythraMain.
]]
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local WorldService = {}

function WorldService.build()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2
	Lighting.EnvironmentDiffuseScale = 0.45
	Lighting.EnvironmentSpecularScale = 0.35
	Lighting.Ambient = Color3.fromRGB(115, 125, 155)
	Lighting.OutdoorAmbient = Color3.fromRGB(135, 145, 175)
	Lighting.FogColor = Color3.fromRGB(43, 35, 72)
	Lighting.FogEnd = 420

	local old = Workspace:FindFirstChild("NythraWorld")
	if old then old:Destroy() end

	local world = Instance.new("Folder")
	world.Name = "NythraWorld"
	world.Parent = Workspace

	local function block(name, size, position, color, material, parent)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Position = position
		p.Anchored = true
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = parent or world
		return p
	end

	local function label(part, text, color)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(230, 50)
		gui.StudsOffset = Vector3.new(0, 3.2, 0)
		gui.AlwaysOnTop = true
		gui.LightInfluence = 0
		gui.Parent = part
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = text
		t.TextColor3 = color or Color3.fromRGB(255, 245, 210)
		t.TextStrokeTransparency = 0.25
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextWrapped = true
		t.Parent = gui
	end

	-- ================= HUB ISLAND =================
	block("Hub Ground", Vector3.new(150, 5, 150), Vector3.new(0, -3, 0), Color3.fromRGB(75, 130, 95), Enum.Material.Grass)
	block("Central Plaza", Vector3.new(48, 1, 48), Vector3.new(0, 0, 0), Color3.fromRGB(105, 115, 140), Enum.Material.Slate)
	block("Spawn Platform", Vector3.new(18, 1, 18), Vector3.new(0, 1, 0), Color3.fromRGB(65, 75, 105), Enum.Material.Slate)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "NythraSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 2, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Color = Color3.fromRGB(90, 190, 220)
	spawn.Parent = world
	label(spawn, "PIXE NYTHRA — SUMMON SAGA", Color3.fromRGB(255, 215, 120))

	-- Gerbang dan lentera kubus: nuansa pixel-fantasy orisinal.
	for _, x in ipairs({ -10, 10 }) do
		block("Moon Gate", Vector3.new(3, 15, 3), Vector3.new(x, 7, -18), Color3.fromRGB(65, 55, 105), Enum.Material.Slate)
		block("Moon Gate Glow", Vector3.new(1, 4, 1), Vector3.new(x, 14, -18), Color3.fromRGB(255, 205, 92), Enum.Material.Neon)
	end
	block("Moon Gate Top", Vector3.new(24, 3, 3), Vector3.new(0, 14, -18), Color3.fromRGB(65, 55, 105), Enum.Material.Slate)

	-- Pilar + kristal hias
	for i = 1, 8 do
		local angle = (math.pi * 2 / 8) * i
		local x, z = math.cos(angle) * 24, math.sin(angle) * 24
		block("Plaza Pillar", Vector3.new(4, 12, 4), Vector3.new(x, 6, z), Color3.fromRGB(65, 75, 110), Enum.Material.Slate)
		local crystal = block("Nythra Crystal", Vector3.new(2, 5, 2), Vector3.new(x, 14, z), Color3.fromRGB(90, 210, 235), Enum.Material.Neon)
		crystal.CFrame = crystal.CFrame * CFrame.Angles(0, math.rad(45), 0)
	end

	-- ================= PORTAL / PAD =================
	local summonPad = block("Summon Portal", Vector3.new(12, 1, 12), Vector3.new(-28, 1, 0), Color3.fromRGB(130, 70, 210), Enum.Material.Neon)
	label(summonPad, "SUMMON ALTAR [GACHA]", Color3.fromRGB(225, 170, 255))
	block("Starforge Base", Vector3.new(8, 4, 8), Vector3.new(-28, 3, 0), Color3.fromRGB(58, 43, 94), Enum.Material.Slate)
	local starforge = block("Starforge Crystal", Vector3.new(2.2, 7, 2.2), Vector3.new(-28, 8, 0), Color3.fromRGB(171, 113, 255), Enum.Material.Neon)
	starforge.CFrame = starforge.CFrame * CFrame.Angles(0, math.rad(45), 0)

	local dungeonPad = block("Dungeon Portal", Vector3.new(12, 1, 12), Vector3.new(28, 1, 0), Color3.fromRGB(190, 75, 80), Enum.Material.Neon)
	label(dungeonPad, "ADVENTURE GATE [ARENA]", Color3.fromRGB(255, 150, 150))

	local shopPad = block("Merchant Platform", Vector3.new(10, 1, 10), Vector3.new(0, 1, 28), Color3.fromRGB(210, 165, 65), Enum.Material.Neon)
	label(shopPad, "NYTHRA MERCHANT", Color3.fromRGB(255, 230, 150))

	-- ================= ARENA =================
	block("Bridge", Vector3.new(24, 2, 65), Vector3.new(0, -1, 105), Color3.fromRGB(105, 105, 125), Enum.Material.Slate)
	block("Adventure Field", Vector3.new(115, 5, 100), Vector3.new(0, -3, 185), Color3.fromRGB(75, 115, 75), Enum.Material.Grass)
	block("Battle Arena", Vector3.new(62, 2, 62), Vector3.new(0, 0, 185), Color3.fromRGB(85, 90, 110), Enum.Material.Slate)

	-- Garis tengah arena (tim vs musuh)
	block("Arena Line", Vector3.new(40, 0.4, 0.6), Vector3.new(0, 1.1, 185), Color3.fromRGB(225, 225, 235), Enum.Material.Neon)
	label(block("Hero Side", Vector3.new(14, 0.6, 12), Vector3.new(0, 1, 176), Color3.fromRGB(60, 140, 95), Enum.Material.Neon), "TIM KAMU", Color3.fromRGB(170, 255, 180))
	label(block("Enemy Side", Vector3.new(14, 0.6, 12), Vector3.new(0, 1, 194), Color3.fromRGB(150, 55, 55), Enum.Material.Neon), "ZONA MUSUH", Color3.fromRGB(255, 170, 170))

	local bossMarker = block("Boss Marker", Vector3.new(10, 1, 10), Vector3.new(0, 2, 206), Color3.fromRGB(170, 55, 95), Enum.Material.Neon)
	label(bossMarker, "BOSS ARENA (WAVE X5)", Color3.fromRGB(255, 150, 190))

	-- Improvement: pilar penanda zona pertarungan untuk 4 pemain
	for i = 1, 4 do
		local x = -22 + (i - 1) * 15
		block("Zone Pillar", Vector3.new(0.8, 6, 0.8), Vector3.new(x, 3, 162), Color3.fromRGB(120, 200, 230), Enum.Material.Neon)
		block("Zone Pillar", Vector3.new(0.8, 6, 0.8), Vector3.new(x, 3, 208), Color3.fromRGB(230, 120, 90), Enum.Material.Neon)
	end

	for i = 1, 12 do
		local x = math.random(-50, 50)
		local z = math.random(140, 226)
		block("Voxel Rock", Vector3.new(math.random(3, 8), math.random(3, 8), math.random(3, 8)),
			Vector3.new(x, 1, z), Color3.fromRGB(85, 95, 105), Enum.Material.Slate)
	end

	local returnPad = block("Return Portal", Vector3.new(12, 1, 12), Vector3.new(0, 1, 132), Color3.fromRGB(65, 175, 210), Enum.Material.Neon)
	label(returnPad, "RETURN TO HUB", Color3.fromRGB(180, 235, 255))

	print("[PixeNythra] World built.")
end

return WorldService
