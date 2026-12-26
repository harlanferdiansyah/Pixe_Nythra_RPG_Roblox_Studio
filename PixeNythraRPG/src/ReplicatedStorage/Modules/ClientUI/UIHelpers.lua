--[[
	Pixe Nythra — Summon Saga
	UIHelpers: kumpulan pembuat komponen GUI dasar (client-side).
	ROJO: .lua di dalam Modules/ClientUI -> ModuleScript.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameData = require(Modules:WaitForChild("GameData"))

local UI = {}

UI.Palette = {
	Ink = Color3.fromRGB(20, 18, 39),
	Night = Color3.fromRGB(31, 28, 58),
	Panel = Color3.fromRGB(48, 43, 82),
	PanelDeep = Color3.fromRGB(34, 31, 60),
	Line = Color3.fromRGB(126, 111, 177),
	Gold = Color3.fromRGB(255, 205, 92),
	Mint = Color3.fromRGB(109, 225, 174),
	Coral = Color3.fromRGB(249, 119, 123),
	Text = Color3.fromRGB(247, 243, 255),
	Muted = Color3.fromRGB(190, 183, 218),
}

local function pixelStroke(instance, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 2
	stroke.Color = color or UI.Palette.Line
	stroke.Transparency = 0
	stroke.Parent = instance
	return stroke
end

function UI.pixelStroke(instance, color, thickness)
	return pixelStroke(instance, color, thickness)
end

function UI.addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 4)
	corner.Parent = instance
	return corner
end

function UI.addPixelHeader(parent, text, size, position, accent)
	local header = UI.newFrame(parent, size, position, UI.Palette.PanelDeep, 4)
	pixelStroke(header, accent or UI.Palette.Gold, 2)
	local stripe = UI.newFrame(header, UDim2.new(0, 5, 1, -8), UDim2.fromOffset(4, 4), accent or UI.Palette.Gold, 2)
	UI.newText(header, text, UDim2.new(1, -18, 1, 0), UDim2.fromOffset(14, 0), Enum.Font.GothamBlack, 14, UI.Palette.Text)
	return header
end

function UI.newFrame(parent, size, position, color, radius)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = color or UI.Palette.Panel
	f.BorderSizePixel = 0
	f.Parent = parent
	if radius and radius > 0 then
		UI.addCorner(f, radius)
	end
	if color and color ~= Color3.fromRGB(0, 0, 0) then
		pixelStroke(f, color:Lerp(UI.Palette.Text, 0.22), 1)
	end
	return f
end

function UI.newText(parent, text, size, position, font, textSize, color)
	local t = Instance.new("TextLabel")
	t.Size = size
	t.Position = position
	t.BackgroundTransparency = 1
	t.Text = text or ""
	t.TextColor3 = color or UI.Palette.Text
	t.Font = font or Enum.Font.GothamBold
	t.TextSize = textSize or 14
	t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Parent = parent
	return t
end

function UI.newTextButton(parent, text, size, position, bg, textColor, font, textSize)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = bg or UI.Palette.Panel
	b.Text = text or ""
	b.TextColor3 = textColor or Color3.new(1, 1, 1)
	b.Font = font or Enum.Font.GothamBold
	b.TextSize = textSize or 14
	b.TextWrapped = true
	b.AutoButtonColor = false
	b.Parent = parent
	UI.addCorner(b, 4)
	local stroke = pixelStroke(b, (bg or UI.Palette.Panel):Lerp(UI.Palette.Text, 0.28), 2)
	local normal = b.BackgroundColor3
	b.MouseEnter:Connect(function()
		b.BackgroundColor3 = normal:Lerp(Color3.new(1, 1, 1), 0.12)
		stroke.Thickness = 3
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundColor3 = normal
		stroke.Thickness = 2
	end)
	b.MouseButton1Down:Connect(function()
		b.Position = b.Position + UDim2.fromOffset(0, 2)
	end)
	b.MouseButton1Up:Connect(function()
		b.Position = b.Position - UDim2.fromOffset(0, 2)
	end)
	return b
end

function UI.clear(instance)
	for _, child in ipairs(instance:GetChildren()) do
		child:Destroy()
	end
end

function UI.newScroll(parent, size, position, bg)
	local s = Instance.new("ScrollingFrame")
	s.Size = size
	s.Position = position
	s.BackgroundColor3 = bg or UI.Palette.PanelDeep
	s.BorderSizePixel = 0
	s.ScrollBarThickness = 6
	s.ScrollBarImageColor3 = UI.Palette.Gold
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new(0, 0, 0, 0)
	s.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = s
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = s
	UI.addCorner(s, 4)
	pixelStroke(s, UI.Palette.Line, 1)
	return s, layout
end

-- Bersihkan isi ScrollingFrame lalu pasang ulang layout & padding.
-- (UI.clear biasa akan ikut menghapus layout yang dibuat newScroll.)
function UI.clearScroll(scroll)
	UI.clear(scroll)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = scroll
end

function UI.rarityColor(name)
	local r = GameData.findRarity(name)
	return r and r.Color or Color3.fromRGB(185, 190, 200)
end

function UI.heroStats(hero)
	return GameData.heroStatsFromHero(hero)
end

function UI.xpNeeded(level)
	return GameData.xpNeeded(level)
end

-- Potret hero original berbasis bentuk pixel/UI; tidak memakai aset atau sprite pihak lain.
function UI.heroPortrait(parent, hero, size, position, options)
	options = options or {}
	local def = GameData.findHeroDef(hero.Id) or {}
	local rarity = UI.rarityColor(hero.Rarity)
	local base = def.Color or rarity
	local holder = UI.newFrame(parent, size, position, UI.Palette.Ink, 4)
	pixelStroke(holder, rarity, options.strokeThickness or 2)

	local glow = UI.newFrame(holder, UDim2.new(1, -10, 1, -10), UDim2.fromOffset(5, 5), base:Lerp(UI.Palette.Ink, 0.48), 3)
	glow.BackgroundTransparency = 0.05

	local blocks = Instance.new("Frame")
	blocks.Size = UDim2.fromScale(1, 1)
	blocks.BackgroundTransparency = 1
	blocks.Parent = holder
	local function block(blockSize, blockPosition, color)
		local piece = Instance.new("Frame")
		piece.Size = blockSize
		piece.Position = blockPosition
		piece.BackgroundColor3 = color
		piece.BorderSizePixel = 0
		piece.Parent = blocks
		return piece
	end

	-- Siluet pahlawan pixel: rambut/helm, wajah, torso, kaki, dan senjata berbeda per role.
	local dark = base:Lerp(Color3.fromRGB(12, 12, 24), 0.58)
	local light = base:Lerp(Color3.new(1, 1, 1), 0.38)
	local skin = Color3.fromRGB(242, 191, 143)
	block(UDim2.new(0.42, 0, 0.25, 0), UDim2.new(0.29, 0, 0.14, 0), dark)
	block(UDim2.new(0.34, 0, 0.23, 0), UDim2.new(0.33, 0, 0.20, 0), skin)
	block(UDim2.new(0.05, 0, 0.05, 0), UDim2.new(0.40, 0, 0.30, 0), UI.Palette.Ink)
	block(UDim2.new(0.05, 0, 0.05, 0), UDim2.new(0.55, 0, 0.30, 0), UI.Palette.Ink)
	block(UDim2.new(0.46, 0, 0.27, 0), UDim2.new(0.27, 0, 0.43, 0), base)
	block(UDim2.new(0.19, 0, 0.23, 0), UDim2.new(0.31, 0, 0.67, 0), dark)
	block(UDim2.new(0.19, 0, 0.23, 0), UDim2.new(0.50, 0, 0.67, 0), dark)

	if def.Role == "Mage" or def.Role == "Support" then
		block(UDim2.new(0.09, 0, 0.46, 0), UDim2.new(0.76, 0, 0.30, 0), light)
		block(UDim2.new(0.18, 0, 0.12, 0), UDim2.new(0.72, 0, 0.20, 0), rarity)
	elseif def.Role == "Assassin" or def.Role == "Ranger" then
		block(UDim2.new(0.08, 0, 0.40, 0), UDim2.new(0.78, 0, 0.35, 0), light)
		block(UDim2.new(0.20, 0, 0.07, 0), UDim2.new(0.72, 0, 0.34, 0), light)
	else
		block(UDim2.new(0.13, 0, 0.42, 0), UDim2.new(0.72, 0, 0.34, 0), light)
		block(UDim2.new(0.28, 0, 0.10, 0), UDim2.new(0.64, 0, 0.30, 0), rarity)
	end

	if options.showRarity ~= false then
		local tag = UI.newText(holder, hero.Rarity:upper(), UDim2.new(1, -6, 0, 15), UDim2.fromOffset(3, 2), Enum.Font.GothamBlack, 8, rarity)
		tag.TextStrokeTransparency = 0.5
	end
	return holder
end

return UI
