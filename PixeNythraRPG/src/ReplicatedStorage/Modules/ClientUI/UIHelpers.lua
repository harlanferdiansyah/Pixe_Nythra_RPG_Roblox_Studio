--[[
	Pixe Nythra — Summon Saga
	UIHelpers: kumpulan pembuat komponen GUI dasar (client-side).
	ROJO: .lua di dalam Modules/ClientUI -> ModuleScript.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameData = require(Modules:WaitForChild("GameData"))

local UI = {}

function UI.newFrame(parent, size, position, color, radius)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = color or Color3.fromRGB(24, 27, 44)
	f.BorderSizePixel = 0
	f.Parent = parent
	if radius and radius > 0 then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = f
	end
	return f
end

function UI.newText(parent, text, size, position, font, textSize, color)
	local t = Instance.new("TextLabel")
	t.Size = size
	t.Position = position
	t.BackgroundTransparency = 1
	t.Text = text or ""
	t.TextColor3 = color or Color3.fromRGB(240, 240, 250)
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
	b.BackgroundColor3 = bg or Color3.fromRGB(70, 85, 130)
	b.Text = text or ""
	b.TextColor3 = textColor or Color3.new(1, 1, 1)
	b.Font = font or Enum.Font.GothamBold
	b.TextSize = textSize or 14
	b.TextWrapped = true
	b.AutoButtonColor = true
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.Thickness = 1
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Transparency = 0.82
	s.Parent = b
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
	s.BackgroundColor3 = bg or Color3.fromRGB(32, 35, 55)
	s.BorderSizePixel = 0
	s.ScrollBarThickness = 6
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

return UI
