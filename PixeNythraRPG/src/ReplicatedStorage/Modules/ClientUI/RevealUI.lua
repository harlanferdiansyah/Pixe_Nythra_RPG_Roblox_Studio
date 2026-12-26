--[[
	Pixe Nythra — Summon Saga
	RevealUI: animasi reveal hasil summon (1x kartu besar, 10x grid kartu).
	Client-side ModuleScript di Modules/ClientUI.
]]
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameData = require(Modules:WaitForChild("GameData"))
local GameConfig = require(Modules:WaitForChild("GameConfig"))
local UI = require(script.Parent:WaitForChild("UIHelpers"))

local Reveal = {}
local activeOverlay = nil

-- Suara opsional; SoundId kosong = senyap (tidak error).
local function playSfx(soundId, volume)
	if not soundId or soundId == "" then return end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume or 0.4
	sound.Parent = game:GetService("SoundService")
	sound:Play()
	task.delay(3, function()
		if sound.Parent then sound:Destroy() end
	end)
end

local function mountCard(parent, hero, cardW, cardH, small)
	local def = GameData.findHeroDef(hero.Id)
	local rar = GameData.findRarity(hero.Rarity)
	local accent = rar and rar.Color or Color3.fromRGB(185, 190, 200)
	local heroColor = def and def.Color or accent

	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(cardW, cardH)
	holder.Position = UDim2.new(0.5, -cardW / 2, 0.5, -cardH / 2)
	holder.BackgroundColor3 = accent
	holder.BorderSizePixel = 0
	holder.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = accent
	stroke.Parent = holder
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = holder

	local inner = UI.newFrame(holder, UDim2.fromOffset(cardW - 8, cardH - 8), UDim2.fromOffset(4, 4), Color3.fromRGB(14, 16, 28), 10)
	local art = UI.newFrame(inner, UDim2.new(1, -16, 0, 56), UDim2.fromOffset(8, 8), heroColor, 8)
	local rarityTag = UI.newText(art, "", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, -2), Enum.Font.GothamBlack, 13, accent)

	if small then
		rarityTag.Text = hero.Rarity:upper()
		local sname = UI.newText(inner, hero.Name, UDim2.new(1, -12, 0, 20), UDim2.fromOffset(6, 66), Enum.Font.GothamBold, 10, Color3.fromRGB(250, 250, 255))
		local ssub = UI.newText(inner, "Lv." .. hero.Level .. "  " .. (def and def.Role or ""), UDim2.new(1, -12, 0, 16), UDim2.fromOffset(6, 86), Enum.Font.Gotham, 10, Color3.fromRGB(200, 200, 215))
	else
		rarityTag.Text = "[" .. hero.Rarity:upper() .. "]"
		local name = UI.newText(inner, hero.Name, UDim2.new(1, -16, 0, 26), UDim2.fromOffset(8, 68), Enum.Font.GothamBlack, 13, Color3.fromRGB(250, 250, 255))
		name.TextWrapped = true
		local sub = UI.newText(inner, "Lv." .. hero.Level .. "  •  " .. (def and def.Role or "-"),
			UDim2.new(1, -16, 0, 22), UDim2.fromOffset(8, 96), Enum.Font.Gotham, 11, Color3.fromRGB(200, 200, 215))
	end

	-- Animasi masuk
	local scale = Instance.new("UIScale")
	scale.Scale = 0.001
	scale.Parent = holder
	local tween = TweenService:Create(scale, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	tween:Play()
	return holder
end

-- Menampilkan reveal overlay. heroes = array hasil summon.
-- onClose dipanggil saat player menutup overlay.
function Reveal.show(parent, heroes, onClose)
	if activeOverlay then Reveal.close() end
	local instant = false

	local overlay = UI.newFrame(parent, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(8, 9, 16))
	overlay.ZIndex = 40
	overlay.Visible = true

	local title = UI.newText(overlay, "SUMMON REVEAL", UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, 14), Enum.Font.GothamBlack, 24, Color3.fromRGB(255, 215, 120))

	local count = #heroes
	local single = count <= 1
	local cols = single and 1 or (count <= 6 and 2 or 5)
	local rows = math.ceil(count / cols)
	local cardW, cardH = single and 250 or 150, single and 300 or 118
	local stepX, stepY = cardW + 12, cardH + 12
	local gridW = cols * cardW + (cols - 1) * 12
	local gridH = rows * cardH + (rows - 1) * 12

	local cardHolder = Instance.new("Frame")
	cardHolder.Size = UDim2.fromOffset(gridW, gridH)
	cardHolder.Position = UDim2.new(0.5, -gridW / 2, 0.5, -gridH / 2 - 12)
	cardHolder.BackgroundTransparency = 1
	cardHolder.Parent = overlay

	-- Best rarity caption
	local bestOrder = 0
	local bestName = ""
	for _, h in ipairs(heroes) do
		local o = GameData.rarityOrder(h.Rarity)
		if o > bestOrder then bestOrder = o; bestName = h.Rarity end
	end
	local bestRar = GameData.findRarity(bestName)
	local caption = UI.newText(overlay, "", UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0.5, gridH / 2 + 46),
		Enum.Font.GothamBlack, 16, bestRar and bestRar.Color or Color3.new(1, 1, 1))
	caption.Parent = overlay

	-- Buttons
	local skipBtn = UI.newTextButton(overlay, "LEWATI >>", UDim2.new(0, 130, 0, 40), UDim2.new(0, 14, 1, -54), Color3.fromRGB(55, 60, 90))
	local closeBtn = UI.newTextButton(overlay, "TUTUP (" .. count .. " HERO)", UDim2.new(0, 190, 0, 40), UDim2.new(1, -204, 1, -54), Color3.fromRGB(35, 150, 95))
	closeBtn.Text = "TUTUP"

	skipBtn.MouseButton1Click:Connect(function()
		instant = true
		caption.Text = "MENDAPATKAN: " .. (bestOrder > 0 and bestName:upper() or "-")
		if bestRar then caption.TextColor3 = bestRar.Color end
		if bestOrder >= 4 then playSfx(GameConfig.Sounds.Rare, 0.5) end
	end)

	local function done()
		if activeOverlay ~= overlay then return end
		Reveal.close()
		if onClose then onClose() end
	end
	closeBtn.MouseButton1Click:Connect(done)

	activeOverlay = overlay
	playSfx(GameConfig.Sounds.Summon, 0.4)

	task.spawn(function()
		for index, hero in ipairs(heroes) do
			if not overlay.Parent then break end
			if instant then break end
			local col = (index - 1) % cols
			local row = math.floor((index - 1) / cols)
			local card = mountCard(cardHolder, hero, cardW, cardH, not single)
			card.Position = UDim2.new(0.5, -cardW / 2 + col * stepX - (gridW - cardW) / 2, 0.5, -cardH / 2 + row * stepY - (gridH - cardH) / 2)
			task.wait(0.26)
		end
		if not overlay.Parent then return end
		if not instant then
			caption.Text = "MENDAPATKAN: " .. (bestOrder > 0 and bestName:upper() or "-")
			if bestRar then caption.TextColor3 = bestRar.Color end
			if bestOrder >= 4 then playSfx(GameConfig.Sounds.Rare, 0.5) end
		end
	end)
	return overlay
end

function Reveal.close()
	if activeOverlay then
		activeOverlay:Destroy()
		activeOverlay = nil
	end
end

function Reveal.isOpen()
	return activeOverlay ~= nil
end

return Reveal
