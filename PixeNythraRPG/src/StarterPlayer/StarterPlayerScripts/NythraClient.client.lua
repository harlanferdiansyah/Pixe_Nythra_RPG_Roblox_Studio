--[[
	Pixe Nythra — Summon Saga
	NythraClient: GUI lengkap (tab SUMMON | TIM | HEROES | ARENA) + animasi reveal.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameData = require(Modules:WaitForChild("GameData"))
local GameConfig = require(Modules:WaitForChild("GameConfig")) -- untuk preview musuh
local Network = require(Modules:WaitForChild("Network"))
local UI = require(Modules:WaitForChild("ClientUI"):WaitForChild("UIHelpers"))
local RevealUI = require(Modules:WaitForChild("ClientUI"):WaitForChild("RevealUI"))

local remotes = Network.waitForAll()

local state, gameConfig = nil, nil
local busy = false
local statusLabel = nil
local pickerFrame = nil

local function fetchState()
	for _ = 1, 12 do
		local ok, result = pcall(function()
			return remotes.GetState:InvokeServer()
		end)
		if ok and result and result.Profile then
			state = result.Profile
			gameConfig = result.Config
			return true
		end
		task.wait(1)
	end
	return false
end

assert(fetchState(), "[PixeNythra] Gagal mengambil data dari server.")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NythraSagaHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local P = UI.Palette

local backdrop = UI.newFrame(screenGui, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), P.Ink, 0)
backdrop.Name = "PixelNightBackdrop"
local backdropGradient = Instance.new("UIGradient")
backdropGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 18, 39)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(37, 30, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 27, 48)),
})
backdropGradient.Rotation = 90
backdropGradient.Parent = backdrop

-- ============ CLIENT HELPERS ============
local function inTeam(uid)
	for _, id in ipairs(state.Team or {}) do
		if id == uid then return true end
	end
	return false
end

local function findHero(uid)
	for _, h in ipairs(state.Heroes or {}) do
		if h.Uid == uid then return h end
	end
	return nil
end

local function teamHeroes()
	local out = {}
	for _, uid in ipairs(state.Team or {}) do
		local h = findHero(uid)
		if h then table.insert(out, h) end
	end
	return out
end

local function totalTeamPower()
	local total = 0
	for _, h in ipairs(teamHeroes()) do
		total += UI.heroStats(h).Power
	end
	return total
end

local function statText()
	return string.format("Gold: %d   Gems: %d\nWave: %d   Wins: %d   Tim: %d/%d",
		state.Gold, state.Gems, state.Wave, state.Wins, #(state.Team or {}), gameConfig.TeamLimit)
end

local function setStatus(msg)
	if statusLabel then statusLabel.Text = msg or "" end
end

local function setBusy(flag)
	busy = flag
end

-- ============ TOP BAR ============
local topBar = UI.newFrame(screenGui, UDim2.new(1, -16, 0, 62), UDim2.fromOffset(8, 8), P.PanelDeep, 5)
UI.pixelStroke(topBar, P.Gold, 2)
local crest = UI.newFrame(topBar, UDim2.fromOffset(40, 40), UDim2.fromOffset(10, 11), P.Gold, 4)
UI.newFrame(crest, UDim2.fromOffset(22, 22), UDim2.fromOffset(9, 9), P.Ink, 2)
local titleText = UI.newText(topBar, "NYTHRA\nCHRONICLES", UDim2.new(0.37, 0, 1, 0), UDim2.fromOffset(58, 0), Enum.Font.GothamBlack, 15, P.Gold)
titleText.TextXAlignment = Enum.TextXAlignment.Left
local statsLabel = UI.newText(topBar, "", UDim2.new(0.57, -10, 1, 0), UDim2.new(0.43, 0, 0, 0), Enum.Font.GothamBold, 12, P.Text)

local function renderStats()
	statsLabel.Text = statText()
end

-- ============ TAB SCAFFOLD ============
local content = UI.newFrame(screenGui, UDim2.new(1, -16, 1, -132), UDim2.fromOffset(8, 80), P.PanelDeep, 5)
UI.pixelStroke(content, P.Line, 2)
local panelsHost = UI.newFrame(content, UDim2.new(1, 0, 1, -46), UDim2.fromScale(0, 0), Color3.fromRGB(0, 0, 0), 0)
panelsHost.BackgroundTransparency = 1
statusLabel = UI.newText(content, "", UDim2.new(1, -16, 0, 32), UDim2.new(0, 8, 1, -40), Enum.Font.GothamBold, 11, P.Muted)

local tabsBar = UI.newFrame(screenGui, UDim2.new(1, -16, 0, 48), UDim2.new(0, 8, 1, -56), P.PanelDeep, 5)
UI.pixelStroke(tabsBar, P.Line, 2)

local TAB_NAMES = { "SUMMON", "TIM", "HEROES", "ARENA" }
local tabButtons = {}
local panels = {}
local renderHandlers = {}

for _, name in ipairs(TAB_NAMES) do
	local p = Instance.new("Frame")
	p.Size = UDim2.fromScale(1, 1)
	p.Position = UDim2.fromScale(0, 0)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.Parent = panelsHost
	panels[name] = p
end

local function showTab(name)
	for _, n in ipairs(TAB_NAMES) do
		panels[n].Visible = (n == name)
		tabButtons[n].BackgroundColor3 = (n == name) and P.Gold or P.Panel
		tabButtons[n].TextColor3 = (n == name) and P.Ink or P.Text
	end
	renderStats()
	if renderHandlers[name] then renderHandlers[name]() end
end

for i, name in ipairs(TAB_NAMES) do
	local btn = UI.newTextButton(tabsBar, name, UDim2.new(0.25, -8, 1, -8), UDim2.new((i - 1) * 0.25, 4, 0, 5), P.Panel)
	btn.TextSize = 12
	btn.MouseButton1Click:Connect(function()
		showTab(name)
	end)
	tabButtons[name] = btn
end

-- ============ SUMMON TAB ============
do
	local panel = panels["SUMMON"]
	UI.addPixelHeader(panel, "STARFORGE ALTAR", UDim2.new(1, -24, 0, 32), UDim2.fromOffset(12, 10), P.Gold)
	local altar = UI.newFrame(panel, UDim2.new(1, -24, 0, 94), UDim2.fromOffset(12, 50), P.Ink, 4)
	UI.pixelStroke(altar, Color3.fromRGB(151, 111, 255), 2)
	local altarCore = UI.newFrame(altar, UDim2.fromOffset(52, 52), UDim2.new(0.5, -26, 0, 15), Color3.fromRGB(136, 91, 245), 4)
	UI.pixelStroke(altarCore, P.Gold, 2)
	UI.newFrame(altarCore, UDim2.fromOffset(20, 20), UDim2.fromOffset(16, 16), Color3.fromRGB(197, 239, 255), 2)
	UI.newText(altar, "CALL HEROES FROM THE STARFORGE", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(8, 68), Enum.Font.GothamBlack, 10, P.Muted)

	-- Rates
	local ratesBox = UI.newFrame(panel, UDim2.new(0.5, -16, 0, 140), UDim2.fromOffset(12, 154), P.Panel, 4)
	UI.addPixelHeader(ratesBox, "SUMMON ODDS", UDim2.new(1, -12, 0, 23), UDim2.fromOffset(6, 6), P.Mint)
	local rowY = 26
	for _, r in ipairs(GameData.rarityChances()) do
		UI.newFrame(ratesBox, UDim2.new(0, 12, 0, 12), UDim2.new(0, 14, 0, rowY + 1), r.Color, 2)
		local label = UI.newText(ratesBox, r.Name:upper() .. "  " .. r.Percent .. "%", UDim2.new(1, -40, 0, 18), UDim2.new(0, 34, 0, rowY - 3), Enum.Font.GothamBold, 10, r.Color)
		label.TextXAlignment = Enum.TextXAlignment.Left
		rowY += 20
	end

	-- Pity
	local pityBox = UI.newFrame(panel, UDim2.new(0.5, -16, 0, 140), UDim2.new(0.5, 4, 0, 154), P.Panel, 4)
	UI.addPixelHeader(pityBox, "STAR PITY", UDim2.new(1, -12, 0, 23), UDim2.fromOffset(6, 6), P.Gold)
	local epicBarBg = UI.newFrame(pityBox, UDim2.new(1, -28, 0, 12), UDim2.fromOffset(14, 42), P.Ink, 2)
	local epicBarFill = UI.newFrame(epicBarBg, UDim2.fromScale(0.1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(190, 95, 255), 7)
	local legBarBg = UI.newFrame(pityBox, UDim2.new(1, -28, 0, 12), UDim2.fromOffset(14, 86), P.Ink, 2)
	local legBarFill = UI.newFrame(legBarBg, UDim2.fromScale(0.1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(255, 195, 60), 7)
	local epicCount = UI.newText(pityBox, "", UDim2.new(1, -28, 0, 16), UDim2.fromOffset(14, 60), Enum.Font.GothamBold, 10, Color3.fromRGB(210, 150, 255))
	local legCount = UI.newText(pityBox, "", UDim2.new(1, -28, 0, 16), UDim2.fromOffset(14, 104), Enum.Font.GothamBold, 10, P.Gold)
	epicCount.TextXAlignment = Enum.TextXAlignment.Left
	legCount.TextXAlignment = Enum.TextXAlignment.Left

	-- Buttons
	local summon1 = UI.newTextButton(panel, "SUMMON x1", UDim2.new(0.5, -18, 0, 54), UDim2.fromOffset(12, 310), Color3.fromRGB(103, 78, 201))
	local summon10 = UI.newTextButton(panel, "SUMMON x10", UDim2.new(0.5, -18, 0, 54), UDim2.new(0.5, 6, 0, 310), Color3.fromRGB(205, 122, 57))
	local goldTip = UI.newText(panel, "", UDim2.new(1, -40, 0, 18), UDim2.new(0, 20, 0, 368), Enum.Font.GothamBold, 10, P.Muted)

	local function doSummon(mode)
		if busy then return end
		setBusy(true)
		local ok, res, payload = pcall(function()
			return remotes.Summon:InvokeServer(mode, "gold")
		end)
		setBusy(false)
		if not ok then
			setStatus("Koneksi bermasalah. Coba lagi.")
			return
		end
		if not res then
			setStatus("Gagal summon: " .. tostring(payload or "biaya tidak cukup."))
			return
		end
		state = payload.Updated
		renderStats()
		setBusy(true)
		RevealUI.show(screenGui, payload.Heroes, function()
			setBusy(false)
			showTab("HEROES")
		end)
	end
	summon1.MouseButton1Click:Connect(function() doSummon("solo") end)
	summon10.MouseButton1Click:Connect(function() doSummon("ten") end)

	renderHandlers["SUMMON"] = function()
		if not state then return end
		epicBarFill.Size = UDim2.new(math.min(1, state.PityEpic / gameConfig.PityEpic), 0, 1, 0)
		legBarFill.Size = UDim2.new(math.min(1, state.PityLeg / gameConfig.PityLeg), 0, 1, 0)
		local remainEpic = math.max(0, gameConfig.PityEpic - state.PityEpic)
		local remainLeg = math.max(0, gameConfig.PityLeg - state.PityLeg)
		epicCount.Text = string.format("Epic+ dlm %d", remainEpic)
		legCount.Text = string.format("Leg+ dlm %d", remainLeg)
		summon1.Text = "X1 SUMMON  " .. gameConfig.Gold1 .. " G"
		summon10.Text = "X10 SUMMON  " .. gameConfig.Gold10 .. " G"
		goldTip.Text = string.format("Saldo: %d Gold • %d Gems", state.Gold, state.Gems)
		summon1.TextWrapped = true
		summon10.TextWrapped = true
	end
end

-- ============ TIM TAB ============
do
	local panel = panels["TIM"]
	UI.newText(panel, "TIM KAMU", UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 8), Enum.Font.GothamBlack, 18, Color3.fromRGB(255, 215, 120))
	local teamScroll = UI.newScroll(panel, UDim2.new(1, -24, 0, 300), UDim2.fromOffset(12, 48))
	local pickBtn = UI.newTextButton(panel, "PILIH / ATUR HERO  (" .. gameConfig.TeamLimit .. " SLOT)", UDim2.new(1, -24, 0, 44), UDim2.fromOffset(12, 356), Color3.fromRGB(60, 100, 170))
	UI.newText(panel, "Klik PASANG/LEPAS di picker untuk menyusun tim. Hero baru otomatis masuk tim.", UDim2.new(1, -40, 0, 18), UDim2.fromOffset(20, 406), Enum.Font.Gotham, 10, Color3.fromRGB(170, 175, 200))

	local function openPicker()
		if pickerFrame then pickerFrame:Destroy() end
		pickerFrame = UI.newFrame(screenGui, UDim2.new(1, -24, 1, -24), UDim2.fromOffset(12, 12), Color3.fromRGB(10, 12, 22), 12)
		pickerFrame.ZIndex = 30
		UI.newText(pickerFrame, "KOLEKSI HERO — PILIH UNTUK TIM", UDim2.new(1, 0, 0, 36), UDim2.fromOffset(0, 10), Enum.Font.GothamBlack, 16, Color3.fromRGB(255, 215, 120))
		local list = UI.newScroll(pickerFrame, UDim2.new(1, -16, 1, -104), UDim2.fromOffset(8, 56))
		local closeBtn = UI.newTextButton(pickerFrame, "TUTUP", UDim2.new(0, 150, 0, 40), UDim2.new(0.5, -75, 1, -50), Color3.fromRGB(55, 60, 90))
		closeBtn.MouseButton1Click:Connect(function()
			if pickerFrame then pickerFrame:Destroy(); pickerFrame = nil end
		end)
		for _, hero in ipairs(state.Heroes or {}) do
			local card = UI.newFrame(list, UDim2.new(1, -12, 0, 70), UDim2.new(), P.Panel, 4)
			local rar = UI.rarityColor(hero.Rarity)
			local s = UI.heroStats(hero)
			UI.heroPortrait(card, hero, UDim2.fromOffset(54, 54), UDim2.fromOffset(8, 8), { showRarity = false })
			UI.newText(card, hero.Name, UDim2.new(1, -190, 0, 20), UDim2.fromOffset(70, 8), Enum.Font.GothamBlack, 12, P.Text)
			UI.newText(card, string.format("[%s] Lv.%d  POW %d  HP %d", hero.Rarity, hero.Level, s.Power, s.MaxHP),
				UDim2.new(1, -190, 0, 18), UDim2.fromOffset(70, 32), Enum.Font.GothamBold, 9, rar)
			local equipped = inTeam(hero.Uid)
			local btn = UI.newTextButton(card, equipped and "LEPAS" or "PASANG", UDim2.new(0, 94, 0, 34), UDim2.new(1, -104, 0.5, -17),
				equipped and P.Coral or P.Mint)
			btn.MouseButton1Click:Connect(function()
				local o, m, u = remotes.EquipHero:InvokeServer(hero.Uid)
				setStatus(m or "")
				if o and u then
					state = u
					renderStats()
					openPicker()
				end
			end)
		end
	end
	pickBtn.MouseButton1Click:Connect(function()
		openPicker()
	end)

	renderHandlers["TIM"] = function()
		if not state then return end
		UI.clearScroll(teamScroll)
		local team = state.Team or {}
		for i = 1, gameConfig.TeamLimit do
			local hero = findHero(team[i])
			local card = UI.newFrame(teamScroll, UDim2.new(1, -12, 0, 74), UDim2.new(), P.Panel, 4)
			card.LayoutOrder = i
			if hero then
				local rar = UI.rarityColor(hero.Rarity)
				local s = UI.heroStats(hero)
				UI.heroPortrait(card, hero, UDim2.fromOffset(58, 58), UDim2.fromOffset(8, 8), { showRarity = false })
				UI.newText(card, hero.Name, UDim2.new(1, -160, 0, 20), UDim2.fromOffset(74, 10), Enum.Font.GothamBlack, 12, P.Text)
				UI.newText(card, string.format("[%s] Lv.%d  POW %d  HP %d", hero.Rarity, hero.Level, s.Power, s.MaxHP),
					UDim2.new(1, -160, 0, 18), UDim2.fromOffset(74, 36), Enum.Font.GothamBold, 9, rar)
				UI.newText(card, "SLOT " .. i, UDim2.new(0, 60, 0, 16), UDim2.new(1, -70, 0, 8), Enum.Font.GothamBlack, 9, P.Gold)
			else
				UI.newText(card, "SLOT " .. i .. " — KOSONG", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Enum.Font.GothamBold, 13, Color3.fromRGB(140, 145, 165))
			end
		end
	end
end

-- ============ HEROES TAB ============
do
	local panel = panels["HEROES"]
	UI.newText(panel, "KOLEKSI HERO", UDim2.new(1, 0, 0, 28), UDim2.fromOffset(0, 8), Enum.Font.GothamBlack, 18, Color3.fromRGB(255, 215, 120))
	local heroCount = UI.newText(panel, "", UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 36), Enum.Font.Gotham, 10, Color3.fromRGB(170, 175, 200))
	local heroesScroll = UI.newScroll(panel, UDim2.new(1, -20, 1, -62), UDim2.fromOffset(10, 54))

	local function renderHeroes()
		if not state then return end
		UI.clearScroll(heroesScroll)
		heroCount.Text = string.format("%d hero di koleksi (%d di tim)", #(state.Heroes or {}), #(state.Team or {}))
		for _, hero in ipairs(state.Heroes or {}) do
			local rar = UI.rarityColor(hero.Rarity)
			local s = UI.heroStats(hero)
			local def = GameData.findHeroDef(hero.Id)
			local xpNeed = UI.xpNeeded(hero.Level)
			local equipped = inTeam(hero.Uid)

			local card = UI.newFrame(heroesScroll, UDim2.new(1, -12, 0, 158), UDim2.new(), P.Panel, 4)
			UI.heroPortrait(card, hero, UDim2.fromOffset(84, 84), UDim2.fromOffset(10, 12), { showRarity = true, strokeThickness = 3 })
			UI.newText(card, hero.Name, UDim2.new(1, -116, 0, 22), UDim2.fromOffset(104, 10), Enum.Font.GothamBlack, 14, P.Text)
			UI.newText(card, string.format("Lv.%d • %s", hero.Level, def and def.Role or "-"), UDim2.new(1, -116, 0, 16), UDim2.fromOffset(104, 34), Enum.Font.GothamBold, 10, rar)
			UI.newText(card, string.format("POWER %d    HP %d", s.Power, s.MaxHP), UDim2.new(1, -116, 0, 18), UDim2.fromOffset(104, 54), Enum.Font.GothamBlack, 11, P.Mint)

			local xpBg = UI.newFrame(card, UDim2.new(1, -124, 0, 10), UDim2.fromOffset(104, 78), P.Ink, 2)
			local xpFill = UI.newFrame(xpBg, UDim2.new(math.min(1, hero.Exp / math.max(1, xpNeed)), 0, 1, 0), UDim2.fromScale(0, 0), Color3.fromRGB(115, 190, 120), 5)
			UI.newText(card, string.format("EXP %d/%d", hero.Exp, xpNeed), UDim2.new(1, -124, 0, 14), UDim2.fromOffset(104, 90), Enum.Font.GothamBold, 9, P.Muted)

			local equipBtn = UI.newTextButton(card, equipped and "LEPAS TIM" or "PASANG TIM", UDim2.new(0.5, -14, 0, 36), UDim2.fromOffset(14, 112),
				equipped and P.Coral or P.Mint)
			local sellBtn = UI.newTextButton(card, "JUAL  " .. (gameConfig.SellPrices[hero.Rarity] or 0) .. " G", UDim2.new(0.5, -12, 0, 36), UDim2.new(0.5, -2, 0, 112), Color3.fromRGB(147, 72, 92))
			local confirm = false

			equipBtn.MouseButton1Click:Connect(function()
				local o, m, u = remotes.EquipHero:InvokeServer(hero.Uid)
				setStatus(m or "")
				if o and u then state = u; renderStats(); renderHeroes() end
			end)
			sellBtn.MouseButton1Click:Connect(function()
				if not confirm then
					confirm = true
					sellBtn.Text = "YAKIN JUAL?"
					sellBtn.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
					task.delay(2.5, function()
						confirm = false
						sellBtn.Text = "JUAL  " .. (gameConfig.SellPrices[hero.Rarity] or 0) .. " G"
						sellBtn.BackgroundColor3 = Color3.fromRGB(130, 60, 60)
					end)
					return
				end
				local o, m, u = remotes.SellHero:InvokeServer(hero.Uid)
				setStatus(m or "")
				if o and u then state = u; renderStats(); renderHeroes() end
			end)
		end
	end
	renderHandlers["HEROES"] = renderHeroes
end

-- ============ ARENA TAB ============
do
	local panel = panels["ARENA"]
	UI.newText(panel, "ARENA — AUTO BATTLE", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 8), Enum.Font.GothamBlack, 20, Color3.fromRGB(255, 215, 120))
	local waveText = UI.newText(panel, "", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 44), Enum.Font.GothamBold, 13)
	local enemyText = UI.newText(panel, "", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 68), Enum.Font.Gotham, 11, Color3.fromRGB(200, 205, 225))
	local powerText = UI.newText(panel, "", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 90), Enum.Font.GothamBold, 12, Color3.fromRGB(220, 220, 255))

	local infoBox = UI.newFrame(panel, UDim2.new(1, -24, 0, 72), UDim2.fromOffset(12, 116), Color3.fromRGB(26, 30, 48), 10)
	UI.newText(infoBox, "Auto-battle berjalan otomatis: serangan, crit, dan heal support.\nTim mulai full HP setiap battle. Kalah = wave tidak maju.", UDim2.new(1, -16, 1, -8), UDim2.fromOffset(8, 6), Enum.Font.Gotham, 10, Color3.fromRGB(190, 195, 215))

	local waveBtn = UI.newTextButton(panel, "FIGHT WAVE", UDim2.new(1, -24, 0, 52), UDim2.fromOffset(12, 200), Color3.fromRGB(45, 145, 95))
	local bossBtn = UI.newTextButton(panel, "BOSS CHALLENGE", UDim2.new(1, -24, 0, 52), UDim2.fromOffset(12, 260), Color3.fromRGB(175, 55, 95))

	local resultOverlay = nil
	local function showResult(result)
		if resultOverlay then resultOverlay:Destroy() end
		resultOverlay = UI.newFrame(screenGui, UDim2.new(0, 460, 0, 420), UDim2.new(0.5, -230, 0.5, -210), Color3.fromRGB(14, 16, 28), 14)
		resultOverlay.ZIndex = 35
		local won = result.Won
		UI.newText(resultOverlay, won and "⭑ VICTORY ⭑" or "✕ DEFEAT ✕", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 12), Enum.Font.GothamBlack, 26, won and Color3.fromRGB(120, 240, 140) or Color3.fromRGB(255, 120, 120))
		UI.newText(resultOverlay, result.Message or "", UDim2.new(1, -40, 0, 34), UDim2.fromOffset(20, 60), Enum.Font.Gotham, 11, Color3.fromRGB(200, 205, 225))

		local details
		if won then
			details = {
				"Lawan: " .. result.EnemyName,
				"Wave: " .. result.Wave,
				"Kill: " .. result.Kills,
				"Gold  +" .. result.RewardGold,
				"Gems  +" .. result.RewardGems,
				"XP    +" .. result.XpGained .. " per hero",
			}
		else
			details = { "Lawan: " .. result.EnemyName, "Wave: " .. result.Wave, "Kill: " .. result.Kills }
		end
		local y = 100
		for _, line in ipairs(details) do
			UI.newText(resultOverlay, line, UDim2.new(1, -40, 0, 20), UDim2.fromOffset(20, y), Enum.Font.Gotham, 12, Color3.fromRGB(235, 235, 250))
			y += 22
		end
		if won and #(result.LevelUps or {}) > 0 then
			local upText = "LEVEL UP: "
			for i, up in ipairs(result.LevelUps) do
				upText = upText .. up.Name .. " → Lv." .. up.Level .. (i < #result.LevelUps and ", " or "")
			end
			local upLabel = UI.newText(resultOverlay, upText, UDim2.new(1, -40, 0, 40), UDim2.fromOffset(20, y + 4), Enum.Font.GothamBold, 11, Color3.fromRGB(255, 215, 120))
			upLabel.TextWrapped = true
		end
		local closeBtn = UI.newTextButton(resultOverlay, "OK", UDim2.new(0, 160, 0, 40), UDim2.new(0.5, -80, 1, -52), won and Color3.fromRGB(45, 145, 95) or Color3.fromRGB(120, 60, 60))
		closeBtn.MouseButton1Click:Connect(function()
			if resultOverlay then resultOverlay:Destroy(); resultOverlay = nil end
			renderHandlers["ARENA"]()
		end)
	end

	local function doBattle(challenge)
		if busy then return end
		setBusy(true)
		local btn = challenge and bossBtn or waveBtn
		local old = btn.Text
		btn.Text = "BATTLE BERLANGSUNG..."
		local ok, res, result, updated = pcall(function()
			return remotes.Battle:InvokeServer(challenge)
		end)
		btn.Text = old
		setBusy(false)
		if not ok then
			setStatus("Gagal terhubung ke battle.")
			return
		end
		if not res then
			setStatus(result or "Gagal mulai battle.")
			return
		end
		if updated then
			state = updated
			renderStats()
		end
		showResult(result)
	end
	waveBtn.MouseButton1Click:Connect(function() doBattle(false) end)
	bossBtn.MouseButton1Click:Connect(function() doBattle(true) end)

	renderHandlers["ARENA"] = function()
		if not state then return end
		local wave = state.Wave
		waveText.Text = "WAVE " .. wave .. (wave % 5 == 0 and "   ★ BOSS WAVE ★" or "")
		local count = math.min(2 + math.floor(wave / 2), 6)
		local names = {}
		for i = 1, count do
			local t = GameConfig.Enemies[((wave - 1 + i - 1) % #GameConfig.Enemies) + 1]
			table.insert(names, t.Name)
		end
		local suffix = ""
		if wave % 5 == 0 then
			local boss = GameConfig.Bosses[((math.floor((wave - 1) / 5)) % #GameConfig.Bosses) + 1]
			suffix = "  +  BOSS: " .. boss.Name
		end
		enemyText.Text = "Musuh: " .. table.concat(names, ", ") .. suffix
		powerText.Text = string.format("Hero aktif: %d  •  Total Power: %d", #(state.Team or {}), totalTeamPower())
	end
end

-- ============ RESPONSIVE ============
local function applyResponsive()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local view = camera.ViewportSize
	if view.X < 700 then
		topBar.Size = UDim2.new(1, -12, 0, 48)
		topBar.Position = UDim2.fromOffset(6, 6)
		statsLabel.TextSize = 10
		titleText.TextSize = 13
		content.Position = UDim2.new(0, 6, 0, 60)
		content.Size = UDim2.new(1, -12, 1, -104)
		tabsBar.Position = UDim2.new(0, 6, 1, -50)
		tabsBar.Size = UDim2.new(1, -12, 0, 44)
	else
		topBar.Size = UDim2.new(1, -16, 0, 58)
		topBar.Position = UDim2.fromOffset(8, 8)
		statsLabel.TextSize = 12
		titleText.TextSize = 17
		content.Position = UDim2.fromOffset(8, 76)
		content.Size = UDim2.new(1, -16, 1, -128)
		tabsBar.Position = UDim2.new(0, 8, 1, -54)
		tabsBar.Size = UDim2.new(1, -16, 0, 46)
	end
end

do
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsive)
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsive)
		end
		applyResponsive()
	end)
	applyResponsive()
end

-- ============ INIT ============
renderStats()
showTab("SUMMON")
setStatus("Selamat datang! Summon hero lalu susun tim untuk bertarung di arena.")
print("[PixeNythra] Client siap.")





