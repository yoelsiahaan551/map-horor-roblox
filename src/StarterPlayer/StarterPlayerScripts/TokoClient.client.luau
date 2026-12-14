-- TokoClient: HUD kiri (Toko, Misi, Event) + Popup Toko, Misi, & Event
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")
local Konfig = require(ReplicatedStorage:WaitForChild("KonfigurasiToko"))
local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteInfo = remotes:WaitForChild("TokoInfo")
local remoteBeli = remotes:WaitForChild("TokoBeli")
local remoteStatus = remotes:WaitForChild("TokoStatus")
local remoteEventInfo = remotes:WaitForChild("EventInfo")
local remoteEventKlaim = remotes:WaitForChild("EventKlaim")
local remoteEventTukar = remotes:WaitForChild("EventTukar")
local remoteEventUpdate = remotes:WaitForChild("EventUpdate")

local TEMA_KARTU = {
	PenandaCahaya = {
		bingkai = Color3.fromRGB(248, 186, 46),
		tombol = Color3.fromRGB(248, 184, 34),
		tombolHover = Color3.fromRGB(255, 204, 68),
		tombolRedup = Color3.fromRGB(132, 108, 52),
		teksTombol = Color3.fromRGB(22, 20, 18),
		teksRedup = Color3.fromRGB(236, 224, 198),
	},
	SenterDewa = {
		bingkai = Color3.fromRGB(130, 236, 174),
		tombol = Color3.fromRGB(122, 232, 166),
		tombolHover = Color3.fromRGB(150, 246, 188),
		tombolRedup = Color3.fromRGB(68, 108, 86),
		teksTombol = Color3.fromRGB(18, 26, 22),
		teksRedup = Color3.fromRGB(218, 240, 226),
	},
	StaminaTanpaBatas = {
		bingkai = Color3.fromRGB(246, 102, 86),
		tombol = Color3.fromRGB(244, 88, 72),
		tombolHover = Color3.fromRGB(255, 112, 96),
		tombolRedup = Color3.fromRGB(128, 66, 60),
		teksTombol = Color3.fromRGB(255, 252, 248),
		teksRedup = Color3.fromRGB(244, 218, 214),
	},
}

local gui = Instance.new("ScreenGui")
gui.Name = "TokoGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 40
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- ===================== TOMBOL HUD KIRI (TIKET: TOKO, MISI, EVENT) =====================
local BTN_W, BTN_H = 148, 38
local wadahTombolKiri = Instance.new("Frame")
wadahTombolKiri.Name = "WadahTombolKiri"
wadahTombolKiri.AnchorPoint = Vector2.new(0, 0.5)
wadahTombolKiri.Position = UDim2.new(0, 10, 0.47, 0)
wadahTombolKiri.Size = UDim2.fromOffset(BTN_W, BTN_H * 3 + 12)
wadahTombolKiri.BackgroundTransparency = 1
wadahTombolKiri.Parent = gui
local layKiri = Instance.new("UIListLayout", wadahTombolKiri)
layKiri.FillDirection = Enum.FillDirection.Vertical
layKiri.Padding = UDim.new(0, 6)
layKiri.SortOrder = Enum.SortOrder.LayoutOrder

local semuaLabelTiket = {}
local function buatTombolTiket(nama, urutan, gambar, teks, warnaTeks, warnaGaris)
	local b = Instance.new("ImageButton")
	b.Name = nama
	b.LayoutOrder = urutan
	b.Size = UDim2.fromOffset(BTN_W, BTN_H)
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Image = gambar
	b.ScaleType = Enum.ScaleType.Stretch
	b.Parent = wadahTombolKiri
	local sk = Instance.new("UIScale", b)
	sk.Scale = 1

	local lbl = Instance.new("TextLabel", b)
	lbl.Name = "Judul"
	lbl.AnchorPoint = Vector2.new(0, 0.5)
	lbl.Position = UDim2.new(0.37, 0, 0.5, 0)
	lbl.Size = UDim2.new(0.42, 0, 0.6, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextScaled = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = warnaTeks
	lbl.Text = teks
	local st = Instance.new("UIStroke", lbl)
	st.Color = warnaGaris
	st.Thickness = 1.5
	st.Transparency = 0.1
	table.insert(semuaLabelTiket, st)

	b.MouseEnter:Connect(function()
		TweenService:Create(sk, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(sk, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
	return b, sk, lbl
end

local function buatBadgeTeks(parent, teks)
	local f = Instance.new("Frame", parent)
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.new(0.97, 0, 0.06, 0)
	f.Size = UDim2.fromOffset(32, 14)
	f.BackgroundColor3 = Color3.fromRGB(226, 44, 50)
	f.BorderSizePixel = 0
	f.ZIndex = 4
	Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke", f)
	st.Color = Color3.fromRGB(255, 255, 255)
	st.Thickness = 1.2
	local l = Instance.new("TextLabel", f)
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextSize = 10
	l.TextColor3 = Color3.fromRGB(255, 255, 255)
	l.Text = teks
	l.ZIndex = 5
	return f, l
end

local tombolToko, skalaTombol, lblTombol = buatTombolTiket("TombolToko", 1, Konfig.TIKET_TOKO or "rbxassetid://98910079217792", "Toko", Color3.fromRGB(92, 38, 10), Color3.fromRGB(255, 236, 190))
local tombolQuest, skalaTombolQuest, lblTombolQuest = buatTombolTiket("TombolQuest", 2, Konfig.TIKET_MISI or "rbxassetid://82900080543796", "Misi", Color3.fromRGB(28, 70, 20), Color3.fromRGB(232, 250, 206))
local tombolEvent, skalaTombolEvent, lblTombolEvent = buatTombolTiket("TombolEvent", 3, Konfig.TIKET_EVENT or "rbxassetid://75335232247490", "Event", Color3.fromRGB(255, 255, 255), Color3.fromRGB(16, 52, 112))
local badgeNewEvent = buatBadgeTeks(tombolEvent, "NEW")
local ikonTas, ikonQuest = nil, nil


local badgeHud = Instance.new("Frame", tombolQuest)
badgeHud.Name = "BadgeNotif"
badgeHud.AnchorPoint = Vector2.new(0.5, 0.5)
badgeHud.Position = UDim2.new(0.95, 0, 0.08, 0)
badgeHud.Size = UDim2.fromOffset(20, 18)
badgeHud.BackgroundColor3 = Color3.fromRGB(236, 62, 74)
badgeHud.Visible = false
badgeHud.ZIndex = 4
Instance.new("UICorner", badgeHud).CornerRadius = UDim.new(1, 0)
local lblBadgeHud = Instance.new("TextLabel", badgeHud)
lblBadgeHud.BackgroundTransparency = 1
lblBadgeHud.Size = UDim2.fromScale(1, 1)
lblBadgeHud.Font = Enum.Font.GothamBold
lblBadgeHud.TextSize = 10
lblBadgeHud.TextColor3 = Color3.fromRGB(255, 255, 255)
lblBadgeHud.Text = "1"
lblBadgeHud.ZIndex = 5

-- ===================== PANEL 1: TOKO (GAYA STASIUN VINTAGE) =====================
local BASE_W, BASE_H = 680, 420
local panelToko = Instance.new("Frame")
panelToko.Name = "PanelToko"
panelToko.AnchorPoint = Vector2.new(0.5, 0.5)
panelToko.Size = UDim2.fromOffset(BASE_W, BASE_H)
panelToko.Position = UDim2.fromScale(0.5, 0.5)
panelToko.BackgroundColor3 = Color3.fromRGB(26, 16, 11)
panelToko.BackgroundTransparency = 0.02
panelToko.BorderSizePixel = 0
panelToko.ClipsDescendants = true
panelToko.Active = true
panelToko.Visible = false
panelToko.Parent = gui
Instance.new("UICorner", panelToko).CornerRadius = UDim.new(0, 12)
local stPanelToko = Instance.new("UIStroke", panelToko)
stPanelToko.Color = Color3.fromRGB(196, 148, 84)
stPanelToko.Thickness = 2
local skalaPanelToko = Instance.new("UIScale", panelToko)

-- Siluet stasiun halus di bagian header
local bgHdrStasiun = Instance.new("ImageLabel", panelToko)
bgHdrStasiun.AnchorPoint = Vector2.new(0.5, 0)
bgHdrStasiun.Position = UDim2.new(0.54, 0, 0, 4)
bgHdrStasiun.Size = UDim2.fromOffset(390, 50)
bgHdrStasiun.BackgroundTransparency = 1
bgHdrStasiun.ScaleType = Enum.ScaleType.Fit
bgHdrStasiun.Image = Konfig.TOKO_HDR_STASIUN or "rbxassetid://121821923841637"
bgHdrStasiun.ImageTransparency = 0.15

-- Badge tiket "Toko" dengan ikon lokomotif di kiri header
local badgeJudulToko = Instance.new("ImageLabel", panelToko)
badgeJudulToko.Name = "BadgeJudulToko"
badgeJudulToko.Position = UDim2.fromOffset(14, 7)
badgeJudulToko.Size = UDim2.fromOffset(186, 44)
badgeJudulToko.BackgroundTransparency = 1
badgeJudulToko.ScaleType = Enum.ScaleType.Stretch
badgeJudulToko.Image = Konfig.TOKO_BADGE_JUDUL or "rbxassetid://100906297722230"
badgeJudulToko.ZIndex = 3

local judulToko = Instance.new("TextLabel", badgeJudulToko)
judulToko.Position = UDim2.fromOffset(76, 0)
judulToko.Size = UDim2.new(1, -86, 1, 0)
judulToko.BackgroundTransparency = 1
judulToko.Font = Enum.Font.GothamBlack
judulToko.TextSize = 24
judulToko.TextXAlignment = Enum.TextXAlignment.Left
judulToko.TextColor3 = Color3.fromRGB(64, 28, 12)
judulToko.Text = "Toko"
judulToko.ZIndex = 4

local tombolTutupToko = Instance.new("TextButton", panelToko)
tombolTutupToko.Name = "TombolTutup"
tombolTutupToko.AnchorPoint = Vector2.new(1, 0.5)
tombolTutupToko.Position = UDim2.new(1, -14, 0, 29)
tombolTutupToko.Size = UDim2.fromOffset(34, 34)
tombolTutupToko.BackgroundColor3 = Color3.fromRGB(246, 214, 158)
tombolTutupToko.AutoButtonColor = false
tombolTutupToko.Font = Enum.Font.GothamBlack
tombolTutupToko.TextSize = 19
tombolTutupToko.TextColor3 = Color3.fromRGB(132, 34, 22)
tombolTutupToko.Text = "X"
tombolTutupToko.ZIndex = 4
Instance.new("UICorner", tombolTutupToko).CornerRadius = UDim.new(0, 7)
local stTutupToko = Instance.new("UIStroke", tombolTutupToko)
stTutupToko.Color = Color3.fromRGB(168, 114, 56)
stTutupToko.Thickness = 1.6
tombolTutupToko.MouseEnter:Connect(function() tombolTutupToko.BackgroundColor3 = Color3.fromRGB(255, 230, 182) end)
tombolTutupToko.MouseLeave:Connect(function() tombolTutupToko.BackgroundColor3 = Color3.fromRGB(246, 214, 158) end)

local halamanToko = Instance.new("Frame", panelToko)
halamanToko.Name = "HalamanToko"
halamanToko.BackgroundTransparency = 1
halamanToko.Position = UDim2.fromOffset(14, 58)
halamanToko.Size = UDim2.new(1, -28, 0, 342)

local lblStatus = Instance.new("TextLabel", panelToko)
lblStatus.Name = "StatusToko"
lblStatus.BackgroundTransparency = 1
lblStatus.AnchorPoint = Vector2.new(0.5, 1)
lblStatus.Position = UDim2.new(0.5, 0, 1, -2)
lblStatus.Size = UDim2.new(1, -40, 0, 16)
lblStatus.Font = Enum.Font.Gotham
lblStatus.TextSize = 11
lblStatus.TextColor3 = Color3.fromRGB(246, 212, 128)
lblStatus.Text = ""

-- ===================== PANEL 2: MISI =====================
local panelQuest = Instance.new("Frame")
panelQuest.Name = "PanelQuest"
panelQuest.AnchorPoint = Vector2.new(0.5, 0.5)
panelQuest.Size = UDim2.fromOffset(BASE_W, BASE_H)
panelQuest.Position = UDim2.fromScale(0.5, 0.5)
panelQuest.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
panelQuest.BackgroundTransparency = 0.06
panelQuest.BorderSizePixel = 0
panelQuest.Active = true
panelQuest.Visible = false
panelQuest.Parent = gui
Instance.new("UICorner", panelQuest).CornerRadius = UDim.new(0, 10)
local skalaPanelQuest = Instance.new("UIScale", panelQuest)

local wadahTab = Instance.new("Frame", panelQuest)
wadahTab.Name = "WadahTab"
wadahTab.Position = UDim2.fromOffset(20, 8)
wadahTab.Size = UDim2.fromOffset(180, 42)
wadahTab.BackgroundTransparency = 1
local layTab = Instance.new("UIListLayout", wadahTab)
layTab.FillDirection = Enum.FillDirection.Horizontal
layTab.Padding = UDim.new(0, 20)
layTab.SortOrder = Enum.SortOrder.LayoutOrder

local function buatTabQuest(nama, urutan, teks)
	local b = Instance.new("TextButton", wadahTab)
	b.Name = nama
	b.LayoutOrder = urutan
	b.Size = UDim2.fromOffset(66, 42)
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = Color3.fromRGB(145, 148, 158)
	b.Text = teks

	local garis = Instance.new("Frame", b)
	garis.AnchorPoint = Vector2.new(0.5, 1)
	garis.Position = UDim2.new(0.5, 0, 1, 0)
	garis.Size = UDim2.new(1, 0, 0, 2)
	garis.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	garis.BorderSizePixel = 0
	garis.Visible = false
	return b, garis
end

local tabMisi, garisMisi = buatTabQuest("TabMisi", 1, "Misi")
local tabTukar, garisTukar = buatTabQuest("TabTukar", 2, "Tukar")

local wadahSaldoToken = Instance.new("TextButton", panelQuest)
wadahSaldoToken.Name = "WadahSaldoToken"
wadahSaldoToken.AnchorPoint = Vector2.new(1, 0.5)
wadahSaldoToken.Position = UDim2.new(1, -54, 0, 29)
wadahSaldoToken.Size = UDim2.fromOffset(170, 28)
wadahSaldoToken.BackgroundTransparency = 1
wadahSaldoToken.AutoButtonColor = false
wadahSaldoToken.Text = ""
local laySaldo = Instance.new("UIListLayout", wadahSaldoToken)
laySaldo.FillDirection = Enum.FillDirection.Horizontal
laySaldo.HorizontalAlignment = Enum.HorizontalAlignment.Right
laySaldo.VerticalAlignment = Enum.VerticalAlignment.Center
laySaldo.Padding = UDim.new(0, 6)
laySaldo.SortOrder = Enum.SortOrder.LayoutOrder

local ikonTokenPopup = Instance.new("ImageLabel", wadahSaldoToken)
ikonTokenPopup.Name = "IkonToken"
ikonTokenPopup.LayoutOrder = 1
ikonTokenPopup.Size = UDim2.fromOffset(24, 24)
ikonTokenPopup.BackgroundTransparency = 1
ikonTokenPopup.ScaleType = Enum.ScaleType.Fit
ikonTokenPopup.Image = Konfig.IKON_TOKEN or "rbxassetid://121115902218166"

local lblSaldoPoin = Instance.new("TextLabel", wadahSaldoToken)
lblSaldoPoin.Name = "TeksSaldoPoin"
lblSaldoPoin.LayoutOrder = 2
lblSaldoPoin.Size = UDim2.fromOffset(0, 24)
lblSaldoPoin.AutomaticSize = Enum.AutomaticSize.X
lblSaldoPoin.BackgroundTransparency = 1
lblSaldoPoin.Font = Enum.Font.GothamBold
lblSaldoPoin.TextSize = 15
lblSaldoPoin.TextXAlignment = Enum.TextXAlignment.Right
lblSaldoPoin.TextColor3 = Color3.fromRGB(252, 214, 104)
lblSaldoPoin.Text = "0 Token"

local tombolTutupQuest = Instance.new("TextButton", panelQuest)
tombolTutupQuest.Name = "TombolTutupQuest"
tombolTutupQuest.AnchorPoint = Vector2.new(1, 0.5)
tombolTutupQuest.Position = UDim2.new(1, -14, 0, 29)
tombolTutupQuest.Size = UDim2.fromOffset(32, 32)
tombolTutupQuest.BackgroundTransparency = 1
tombolTutupQuest.AutoButtonColor = false
tombolTutupQuest.Font = Enum.Font.GothamBold
tombolTutupQuest.TextSize = 18
tombolTutupQuest.TextColor3 = Color3.fromRGB(178, 180, 188)
tombolTutupQuest.Text = "X"
tombolTutupQuest.MouseEnter:Connect(function() tombolTutupQuest.TextColor3 = Color3.fromRGB(255, 255, 255) end)
tombolTutupQuest.MouseLeave:Connect(function() tombolTutupQuest.TextColor3 = Color3.fromRGB(178, 180, 188) end)

local garisHeaderQuest = Instance.new("Frame", panelQuest)
garisHeaderQuest.Position = UDim2.fromOffset(20, 50)
garisHeaderQuest.Size = UDim2.new(1, -40, 0, 1)
garisHeaderQuest.BackgroundColor3 = Color3.fromRGB(38, 40, 46)
garisHeaderQuest.BorderSizePixel = 0

-- TAB 1 QUEST: MISI (DAFTAR POLOS)
local halamanMisi = Instance.new("ScrollingFrame", panelQuest)
halamanMisi.Name = "HalamanMisi"
halamanMisi.BackgroundTransparency = 1
halamanMisi.BorderSizePixel = 0
halamanMisi.Position = UDim2.fromOffset(20, 58)
halamanMisi.Size = UDim2.new(1, -40, 0, 320)
halamanMisi.ScrollBarThickness = 3
halamanMisi.ScrollBarImageColor3 = Color3.fromRGB(90, 94, 106)
halamanMisi.CanvasSize = UDim2.new(0, 0, 0, 0)
halamanMisi.AutomaticCanvasSize = Enum.AutomaticSize.Y
halamanMisi.Visible = true
local layQuest = Instance.new("UIListLayout", halamanMisi)
layQuest.FillDirection = Enum.FillDirection.Vertical
layQuest.Padding = UDim.new(0, 0)
layQuest.SortOrder = Enum.SortOrder.LayoutOrder

-- TAB 2: TUKAR TOKEN (3 LENTERA TERJANGKAU)
local halamanTukar = Instance.new("Frame", panelQuest)
halamanTukar.Name = "HalamanTukar"
halamanTukar.BackgroundTransparency = 1
halamanTukar.Position = UDim2.fromOffset(20, 66)
halamanTukar.Size = UDim2.new(1, -40, 0, 324)
halamanTukar.Visible = false
local layTukar = Instance.new("UIListLayout", halamanTukar)
layTukar.FillDirection = Enum.FillDirection.Horizontal
layTukar.HorizontalAlignment = Enum.HorizontalAlignment.Center
layTukar.VerticalAlignment = Enum.VerticalAlignment.Center
layTukar.Padding = UDim.new(0, 14)
layTukar.SortOrder = Enum.SortOrder.LayoutOrder

local lblStatusQuest = Instance.new("TextLabel", panelQuest)
lblStatusQuest.Name = "StatusQuest"
lblStatusQuest.BackgroundTransparency = 1
lblStatusQuest.AnchorPoint = Vector2.new(0.5, 1)
lblStatusQuest.Position = UDim2.new(0.5, 0, 1, -6)
lblStatusQuest.Size = UDim2.new(1, -40, 0, 18)
lblStatusQuest.Font = Enum.Font.Gotham
lblStatusQuest.TextSize = 12
lblStatusQuest.TextColor3 = Color3.fromRGB(238, 212, 118)
lblStatusQuest.Text = ""

-- ===================== KARTU TOKO (HERO SENTER DEWA + 2 KARTU BAWAH) =====================
local kartu = {}
local dataInfo = {}

local IMG_BTN_HIJAU = Konfig.TOKO_BTN_HIJAU or "rbxassetid://123426686830823"
local IMG_BTN_REDUP = Konfig.TOKO_BTN_REDUP or "rbxassetid://109720007170695"
local IMG_BTN_DIMILIKI = Konfig.TOKO_BTN_DIMILIKI or "rbxassetid://100877606972566"

local function buatGarisRel(parent, pos, lebar)
	local w = Instance.new("Frame", parent)
	w.AnchorPoint = Vector2.new(0.5, 0.5)
	w.Position = pos
	w.Size = UDim2.fromOffset(lebar, 8)
	w.BackgroundTransparency = 1
	w.ZIndex = 4

	local gKiri = Instance.new("Frame", w)
	gKiri.AnchorPoint = Vector2.new(0, 0.5)
	gKiri.Position = UDim2.new(0, 0, 0.5, 0)
	gKiri.Size = UDim2.new(0.5, -18, 0, 1)
	gKiri.BackgroundColor3 = Color3.fromRGB(224, 178, 102)
	gKiri.BorderSizePixel = 0

	local gKanan = Instance.new("Frame", w)
	gKanan.AnchorPoint = Vector2.new(1, 0.5)
	gKanan.Position = UDim2.new(1, 0, 0.5, 0)
	gKanan.Size = UDim2.new(0.5, -18, 0, 1)
	gKanan.BackgroundColor3 = Color3.fromRGB(224, 178, 102)
	gKanan.BorderSizePixel = 0

	local rel = Instance.new("Frame", w)
	rel.AnchorPoint = Vector2.new(0.5, 0.5)
	rel.Position = UDim2.fromScale(0.5, 0.5)
	rel.Size = UDim2.fromOffset(26, 6)
	rel.BackgroundTransparency = 1
	for _, yRel in ipairs({ 1, 5 }) do
		local rail = Instance.new("Frame", rel)
		rail.Position = UDim2.fromOffset(0, yRel)
		rail.Size = UDim2.new(1, 0, 0, 1)
		rail.BackgroundColor3 = Color3.fromRGB(238, 198, 118)
		rail.BorderSizePixel = 0
	end
	for i = 0, 4 do
		local bantalan = Instance.new("Frame", rel)
		bantalan.Position = UDim2.fromOffset(2 + i * 5, 0)
		bantalan.Size = UDim2.fromOffset(2, 6)
		bantalan.BackgroundColor3 = Color3.fromRGB(238, 198, 118)
		bantalan.BorderSizePixel = 0
	end
end

local function buatTombolBeliTiket(parent, key, pos, sz, ukuranTeks)
	local btn = Instance.new("ImageButton", parent)
	btn.Name = "TombolBeli"
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Position = pos
	btn.Size = sz
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.ScaleType = Enum.ScaleType.Stretch
	btn.Image = IMG_BTN_HIJAU
	btn.ZIndex = 5
	local sk = Instance.new("UIScale", btn)
	sk.Scale = 1

	local lbl = Instance.new("TextLabel", btn)
	lbl.Name = "Teks"
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = ukuranTeks
	lbl.TextColor3 = Color3.fromRGB(16, 44, 20)
	lbl.Text = "Beli"
	lbl.ZIndex = 6

	btn.MouseEnter:Connect(function()
		local d = dataInfo[key]
		if d and (not d.dimiliki) and d.idTersedia and d.dijual ~= false then
			TweenService:Create(sk, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(sk, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
	btn.Activated:Connect(function()
		local d = dataInfo[key]
		if not d or d.dimiliki or not d.idTersedia or d.dijual == false then return end
		lblStatus.Text = "Membuka pembelian..."
		remoteBeli:FireServer(key)
	end)
	return btn, lbl
end

local function buatKartuHeroSenter()
	local key = "SenterDewa"
	local item = Konfig.ITEM[key]
	local f = Instance.new("Frame", halamanToko)
	f.Name = "Kartu_" .. key
	f.Position = UDim2.fromOffset(0, 0)
	f.Size = UDim2.new(1, 0, 0, 196)
	f.BackgroundColor3 = Color3.fromRGB(12, 30, 24)
	f.ClipsDescendants = true
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", f)
	st.Color = Color3.fromRGB(220, 174, 102)
	st.Thickness = 1.8

	local bg = Instance.new("ImageLabel", f)
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundTransparency = 1
	bg.ScaleType = Enum.ScaleType.Crop
	bg.Image = Konfig.TOKO_BG_SENTER or "rbxassetid://104332965073751"

	-- Kolom teks di sisi kiri (x = 16..316)
	local kol = Instance.new("Frame", f)
	kol.Position = UDim2.fromOffset(18, 12)
	kol.Size = UDim2.fromOffset(304, 174)
	kol.BackgroundTransparency = 1
	kol.ZIndex = 3

	local pill = Instance.new("Frame", kol)
	pill.Position = UDim2.fromOffset(12, 4)
	pill.Size = UDim2.fromOffset(118, 24)
	pill.BackgroundColor3 = Color3.fromRGB(248, 214, 152)
	pill.ZIndex = 4
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)
	local stPill = Instance.new("UIStroke", pill)
	stPill.Color = Color3.fromRGB(168, 114, 52)
	stPill.Thickness = 1.2
	local lblPill = Instance.new("TextLabel", pill)
	lblPill.BackgroundTransparency = 1
	lblPill.Size = UDim2.fromScale(1, 1)
	lblPill.Font = Enum.Font.GothamBlack
	lblPill.TextSize = 12
	lblPill.TextColor3 = Color3.fromRGB(48, 24, 12)
	lblPill.Text = "•  " .. (item.labelTag or "Permanen") .. "  •"
	lblPill.ZIndex = 5

	local nama = Instance.new("TextLabel", kol)
	nama.BackgroundTransparency = 1
	nama.Position = UDim2.fromOffset(6, 30)
	nama.Size = UDim2.new(1, -12, 0, 46)
	nama.Font = Enum.Font.Merriweather
	nama.TextSize = 36
	nama.TextXAlignment = Enum.TextXAlignment.Left
	nama.TextColor3 = Color3.fromRGB(252, 208, 108)
	nama.Text = item.nama
	nama.ZIndex = 4
	local stNama = Instance.new("UIStroke", nama)
	stNama.Color = Color3.fromRGB(46, 22, 8)
	stNama.Thickness = 2

	buatGarisRel(kol, UDim2.new(0.46, 0, 0, 84), 240)

	local desk = Instance.new("TextLabel", kol)
	desk.BackgroundTransparency = 1
	desk.Position = UDim2.fromOffset(8, 90)
	desk.Size = UDim2.new(1, -16, 0, 30)
	desk.Font = Enum.Font.GothamMedium
	desk.TextSize = 12
	desk.TextWrapped = true
	desk.TextYAlignment = Enum.TextYAlignment.Top
	desk.TextXAlignment = Enum.TextXAlignment.Left
	desk.TextColor3 = Color3.fromRGB(246, 238, 224)
	desk.Text = item.deskripsi
	desk.ZIndex = 4

	local tombol, lblTombolBtn = buatTombolBeliTiket(kol, key, UDim2.new(0.47, 0, 0, 140), UDim2.fromOffset(258, 42), 18)

	local ket = Instance.new("TextLabel", kol)
	ket.AnchorPoint = Vector2.new(0.5, 0)
	ket.Position = UDim2.new(0.47, 0, 0, 162)
	ket.Size = UDim2.fromOffset(220, 13)
	ket.BackgroundTransparency = 1
	ket.Font = Enum.Font.Gotham
	ket.TextSize = 10
	ket.TextColor3 = Color3.fromRGB(204, 192, 168)
	ket.Text = ""
	ket.ZIndex = 5

	kartu[key] = { frame = f, tombol = tombol, lblTombol = lblTombolBtn, ket = ket }
end

local function buatKartuBawah(key, pos, bgAsset, warnaBingkai, judulTeks, geserKanan)
	local item = Konfig.ITEM[key]
	local f = Instance.new("Frame", halamanToko)
	f.Name = "Kartu_" .. key
	f.Position = pos
	f.Size = UDim2.new(0.5, -5, 0, 134)
	f.BackgroundColor3 = Color3.fromRGB(30, 18, 12)
	f.ClipsDescendants = true
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", f)
	st.Color = warnaBingkai
	st.Thickness = 1.8

	local bg = Instance.new("ImageLabel", f)
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundTransparency = 1
	bg.ScaleType = Enum.ScaleType.Crop
	bg.Image = bgAsset

	local chipStok = Instance.new("TextLabel", f)
	chipStok.Position = UDim2.fromOffset(8, 8)
	chipStok.Size = UDim2.fromOffset(44, 20)
	chipStok.BackgroundColor3 = Color3.fromRGB(22, 14, 10)
	chipStok.BackgroundTransparency = 0.15
	chipStok.Font = Enum.Font.GothamBold
	chipStok.TextSize = 11
	chipStok.TextColor3 = Color3.fromRGB(255, 224, 108)
	chipStok.Text = ""
	chipStok.Visible = false
	chipStok.ZIndex = 5
	Instance.new("UICorner", chipStok).CornerRadius = UDim.new(0, 6)

	local kol = Instance.new("Frame", f)
	kol.Position = UDim2.fromOffset(geserKanan, 8)
	kol.Size = UDim2.new(1, -(geserKanan + 10), 1, -14)
	kol.BackgroundTransparency = 1
	kol.ZIndex = 3

	local duaBaris = string.find(judulTeks, "\n", 1, true) ~= nil
	local nama = Instance.new("TextLabel", kol)
	nama.BackgroundTransparency = 1
	nama.Position = UDim2.fromOffset(0, duaBaris and 0 or 6)
	nama.Size = UDim2.new(1, 0, 0, duaBaris and 42 or 26)
	nama.Font = Enum.Font.Merriweather
	nama.TextSize = duaBaris and 18 or 19
	nama.LineHeight = 1.02
	nama.TextColor3 = Color3.fromRGB(252, 214, 128)
	nama.Text = judulTeks
	nama.ZIndex = 4
	local stNama = Instance.new("UIStroke", nama)
	stNama.Color = Color3.fromRGB(46, 22, 8)
	stNama.Thickness = 1.6

	buatGarisRel(kol, UDim2.new(0.5, 0, 0, duaBaris and 47 or 38), 116)

	local tag = Instance.new("TextLabel", kol)
	tag.BackgroundTransparency = 1
	tag.Position = UDim2.fromOffset(0, duaBaris and 53 or 46)
	tag.Size = UDim2.new(1, 0, 0, 18)
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 12
	tag.TextColor3 = Color3.fromRGB(246, 232, 206)
	tag.Text = item.labelTag or ""
	tag.ZIndex = 4

	local tombol, lblTombolBtn = buatTombolBeliTiket(kol, key, UDim2.new(0.5, 0, 0, 92), UDim2.new(1, -6, 0, 34), 13)

	local ket = Instance.new("TextLabel", kol)
	ket.AnchorPoint = Vector2.new(0.5, 1)
	ket.Position = UDim2.new(0.5, 0, 1, 2)
	ket.Size = UDim2.new(1, 0, 0, 12)
	ket.BackgroundTransparency = 1
	ket.Font = Enum.Font.Gotham
	ket.TextSize = 9
	ket.TextColor3 = Color3.fromRGB(204, 192, 168)
	ket.Text = ""
	ket.ZIndex = 5

	kartu[key] = { frame = f, tombol = tombol, lblTombol = lblTombolBtn, ket = ket, chipStok = chipStok }
end

buatKartuHeroSenter()
buatKartuBawah("PenandaCahaya", UDim2.fromOffset(0, 206), Konfig.TOKO_BG_PENANDA or "rbxassetid://133194519742999", Color3.fromRGB(218, 168, 92), "Penanda Cahaya", 128)
buatKartuBawah("StaminaTanpaBatas", UDim2.new(0.5, 5, 0, 206), Konfig.TOKO_BG_STAMINA or "rbxassetid://101761499906551", Color3.fromRGB(214, 146, 92), "Stamina\nTanpa Batas", 156)

-- ===================== BARIS MISI QUEST SIMPEL =====================
local kartuQuest = {}
local daftarQuest = Konfig.QUEST_MISI or Konfig.EVENT_QUEST or {}

for idx, q in ipairs(daftarQuest) do
	local row = Instance.new("Frame", halamanMisi)
	row.Name = "Quest_" .. q.id
	row.LayoutOrder = idx
	row.Size = UDim2.new(1, -6, 0, 80)
	row.BackgroundTransparency = 1

	local judulQ = Instance.new("TextLabel", row)
	judulQ.BackgroundTransparency = 1
	judulQ.Position = UDim2.fromOffset(2, 10)
	judulQ.Size = UDim2.new(1, -150, 0, 18)
	judulQ.Font = Enum.Font.GothamBold
	judulQ.TextSize = 14
	judulQ.TextXAlignment = Enum.TextXAlignment.Left
	judulQ.TextColor3 = Color3.fromRGB(242, 242, 244)
	judulQ.Text = q.judul

	local deskQ = Instance.new("TextLabel", row)
	deskQ.BackgroundTransparency = 1
	deskQ.Position = UDim2.fromOffset(2, 30)
	deskQ.Size = UDim2.new(1, -150, 0, 15)
	deskQ.Font = Enum.Font.Gotham
	deskQ.TextSize = 11
	deskQ.TextXAlignment = Enum.TextXAlignment.Left
	deskQ.TextColor3 = Color3.fromRGB(154, 158, 168)
	deskQ.Text = q.deskripsi

	local bgBar = Instance.new("Frame", row)
	bgBar.Position = UDim2.fromOffset(2, 55)
	bgBar.Size = UDim2.new(1, -200, 0, 6)
	bgBar.BackgroundColor3 = Color3.fromRGB(36, 38, 44)
	bgBar.BorderSizePixel = 0
	Instance.new("UICorner", bgBar).CornerRadius = UDim.new(1, 0)

	local isiBar = Instance.new("Frame", bgBar)
	isiBar.Size = UDim2.fromScale(0, 1)
	isiBar.BackgroundColor3 = Color3.fromRGB(238, 192, 68)
	isiBar.BorderSizePixel = 0
	Instance.new("UICorner", isiBar).CornerRadius = UDim.new(1, 0)

	local lblProg = Instance.new("TextLabel", row)
	lblProg.BackgroundTransparency = 1
	lblProg.Position = UDim2.new(1, -188, 0, 50)
	lblProg.Size = UDim2.fromOffset(42, 16)
	lblProg.Font = Enum.Font.Gotham
	lblProg.TextSize = 11
	lblProg.TextXAlignment = Enum.TextXAlignment.Left
	lblProg.TextColor3 = Color3.fromRGB(160, 164, 174)
	lblProg.Text = "0/" .. tostring(q.target)

	local lblHadiah = Instance.new("TextLabel", row)
	lblHadiah.AnchorPoint = Vector2.new(1, 0)
	lblHadiah.Position = UDim2.new(1, -4, 0, 12)
	lblHadiah.Size = UDim2.fromOffset(102, 15)
	lblHadiah.BackgroundTransparency = 1
	lblHadiah.Font = Enum.Font.GothamMedium
	lblHadiah.TextSize = 11
	lblHadiah.TextXAlignment = Enum.TextXAlignment.Center
	lblHadiah.TextColor3 = Color3.fromRGB(236, 198, 86)
	lblHadiah.Text = "+" .. tostring(q.hadiahPoin) .. " Token"

	local btnKlaim = Instance.new("TextButton", row)
	btnKlaim.Name = "TombolKlaim"
	btnKlaim.AnchorPoint = Vector2.new(1, 1)
	btnKlaim.Position = UDim2.new(1, -4, 1, -14)
	btnKlaim.Size = UDim2.fromOffset(102, 30)
	btnKlaim.BackgroundColor3 = Color3.fromRGB(36, 38, 44)
	btnKlaim.AutoButtonColor = false
	btnKlaim.Font = Enum.Font.GothamBold
	btnKlaim.TextSize = 12
	btnKlaim.TextColor3 = Color3.fromRGB(142, 146, 156)
	btnKlaim.Text = "0 / " .. tostring(q.target)
	Instance.new("UICorner", btnKlaim).CornerRadius = UDim.new(0, 6)

	if idx < #daftarQuest then
		local sep = Instance.new("Frame", row)
		sep.AnchorPoint = Vector2.new(0, 1)
		sep.Position = UDim2.fromScale(0, 1)
		sep.Size = UDim2.new(1, 0, 0, 1)
		sep.BackgroundColor3 = Color3.fromRGB(34, 36, 42)
		sep.BorderSizePixel = 0
	end

	btnKlaim.Activated:Connect(function()
		if not btnKlaim.Active then return end
		remoteEventKlaim:FireServer(q.id)
	end)

	kartuQuest[q.id] = { isiBar = isiBar, lblProg = lblProg, btnKlaim = btnKlaim, q = q }
end

-- ===================== 3 KARTU TUKAR LENTERA =====================
local kartuTukar = {}
local dataEventTerakhir = { poin = 0, lenteraDimiliki = {}, lenteraAktif = "" }

local function formatRibuan(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local hasil = s
	while true do
		local baru, k = string.gsub(hasil, "^(-?%d+)(%d%d%d)", "%1.%2")
		hasil = baru
		if k == 0 then break end
	end
	return hasil
end

for idx, it in ipairs(Konfig.TUKAR_LENTERA or {}) do
	local card = Instance.new("Frame", halamanTukar)
	card.Name = "Tukar_" .. it.id
	card.LayoutOrder = idx
	card.Size = UDim2.fromOffset(202, 306)
	card.BackgroundColor3 = Color3.fromRGB(24, 25, 29)
	card.BorderSizePixel = 0
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local badgeEks = Instance.new("TextLabel", card)
	badgeEks.Name = "BadgeEksklusif"
	badgeEks.AnchorPoint = Vector2.new(0.5, 0)
	badgeEks.Position = UDim2.new(0.5, 0, 0, 8)
	badgeEks.Size = UDim2.fromOffset(78, 18)
	badgeEks.BackgroundColor3 = Color3.fromRGB(246, 206, 94)
	badgeEks.Font = Enum.Font.GothamBlack
	badgeEks.TextSize = 10
	badgeEks.TextColor3 = Color3.fromRGB(26, 20, 12)
	badgeEks.Text = it.labelTag or "Eksklusif"
	badgeEks.ZIndex = 4
	Instance.new("UICorner", badgeEks).CornerRadius = UDim.new(1, 0)

	local ik = Instance.new("ImageLabel", card)
	ik.Name = "IkonLentera"
	ik.AnchorPoint = Vector2.new(0.5, 0)
	ik.Position = UDim2.new(0.5, 0, 0, 26)
	ik.Size = UDim2.fromOffset(104, 104)
	ik.BackgroundTransparency = 1
	ik.ScaleType = Enum.ScaleType.Fit
	ik.Image = it.ikon

	local namaL = Instance.new("TextLabel", card)
	namaL.BackgroundTransparency = 1
	namaL.Position = UDim2.fromOffset(10, 130)
	namaL.Size = UDim2.new(1, -20, 0, 22)
	namaL.Font = Enum.Font.GothamBold
	namaL.TextSize = 15
	namaL.TextColor3 = Color3.fromRGB(244, 244, 246)
	namaL.Text = it.nama

	local deskL = Instance.new("TextLabel", card)
	deskL.BackgroundTransparency = 1
	deskL.Position = UDim2.fromOffset(12, 154)
	deskL.Size = UDim2.new(1, -24, 0, 44)
	deskL.Font = Enum.Font.Gotham
	deskL.TextSize = 11
	deskL.TextWrapped = true
	deskL.TextYAlignment = Enum.TextYAlignment.Top
	deskL.TextColor3 = Color3.fromRGB(164, 168, 178)
	deskL.Text = it.deskripsi

	local barisHarga = Instance.new("Frame", card)
	barisHarga.AnchorPoint = Vector2.new(0.5, 0)
	barisHarga.Position = UDim2.new(0.5, 0, 0, 210)
	barisHarga.Size = UDim2.new(1, -20, 0, 22)
	barisHarga.BackgroundTransparency = 1
	local layH = Instance.new("UIListLayout", barisHarga)
	layH.FillDirection = Enum.FillDirection.Horizontal
	layH.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layH.VerticalAlignment = Enum.VerticalAlignment.Center
	layH.Padding = UDim.new(0, 5)
	layH.SortOrder = Enum.SortOrder.LayoutOrder

	local ikKoin = Instance.new("ImageLabel", barisHarga)
	ikKoin.LayoutOrder = 1
	ikKoin.Size = UDim2.fromOffset(18, 18)
	ikKoin.BackgroundTransparency = 1
	ikKoin.ScaleType = Enum.ScaleType.Fit
	ikKoin.Image = Konfig.IKON_TOKEN or "rbxassetid://121115902218166"

	local lblHarga = Instance.new("TextLabel", barisHarga)
	lblHarga.LayoutOrder = 2
	lblHarga.Size = UDim2.fromOffset(0, 20)
	lblHarga.AutomaticSize = Enum.AutomaticSize.X
	lblHarga.BackgroundTransparency = 1
	lblHarga.Font = Enum.Font.GothamBold
	lblHarga.TextSize = 13
	lblHarga.TextColor3 = Color3.fromRGB(252, 214, 104)
	lblHarga.Text = formatRibuan(it.hargaToken) .. " Token"

	local btnAksi = Instance.new("TextButton", card)
	btnAksi.Name = "TombolTukar"
	btnAksi.AnchorPoint = Vector2.new(0.5, 1)
	btnAksi.Position = UDim2.new(0.5, 0, 1, -16)
	btnAksi.Size = UDim2.new(1, -28, 0, 34)
	btnAksi.BackgroundColor3 = Color3.fromRGB(40, 42, 48)
	btnAksi.AutoButtonColor = false
	btnAksi.Font = Enum.Font.GothamBold
	btnAksi.TextSize = 13
	btnAksi.TextColor3 = Color3.fromRGB(148, 152, 162)
	btnAksi.Text = "Tukar"
	Instance.new("UICorner", btnAksi).CornerRadius = UDim.new(0, 7)

	btnAksi.Activated:Connect(function()
		if not btnAksi.Active then return end
		remoteEventTukar:FireServer(it.id)
	end)

	kartuTukar[it.id] = { btn = btnAksi, lblHarga = lblHarga, ikKoin = ikKoin, it = it }
end

-- ===================== PEMBARUAN DATA =====================
local function perbaruiKartuToko()
	for _, key in ipairs(Konfig.URUTAN) do
		local item = Konfig.ITEM[key]
		local k = kartu[key]
		local d = dataInfo[key] or {}
		local harga = d.hargaRoblox or item.hargaDasar
		local dimiliki = (item.jenis == "GamePass") and (pemain:GetAttribute(item.atribut) == true) or false
		d.dimiliki = dimiliki
		dataInfo[key] = d

		if item.jenis == "Product" and k.chipStok then
			local stok = tonumber(pemain:GetAttribute(item.atribut)) or 0
			k.chipStok.Visible = stok > 0
			k.chipStok.Text = "x" .. tostring(stok)
		end

		if dimiliki then
			k.lblTombol.Text = "Dimiliki"
			k.lblTombol.TextColor3 = Color3.fromRGB(242, 255, 246)
			k.tombol.Image = IMG_BTN_DIMILIKI
			k.tombol.ImageTransparency = 0
			k.tombol.Active = false
			k.ket.Text = ""
		elseif not d.idTersedia then
			k.lblTombol.Text = "Beli · " .. tostring(harga) .. " Robux"
			k.lblTombol.TextColor3 = Color3.fromRGB(16, 44, 20)
			k.tombol.Image = IMG_BTN_HIJAU
			k.tombol.ImageTransparency = 0.22
			k.tombol.Active = false
			k.ket.Text = "Belum tersedia"
		elseif d.dijual == false then
			k.lblTombol.Text = "Tidak Dijual"
			k.lblTombol.TextColor3 = Color3.fromRGB(224, 232, 224)
			k.tombol.Image = IMG_BTN_REDUP
			k.tombol.ImageTransparency = 0
			k.tombol.Active = false
			k.ket.Text = ""
		else
			k.lblTombol.Text = "Beli · " .. tostring(harga) .. " Robux"
			k.lblTombol.TextColor3 = Color3.fromRGB(16, 44, 20)
			k.tombol.Image = IMG_BTN_HIJAU
			k.tombol.ImageTransparency = 0
			k.tombol.Active = true
			k.ket.Text = ""
		end
	end
end

local function perbaruiKartuTukar()
	local token = tonumber(dataEventTerakhir.poin) or 0
	local punyaMap = dataEventTerakhir.lenteraDimiliki or {}
	local aktif = dataEventTerakhir.lenteraAktif or ""
	for _, it in ipairs(Konfig.TUKAR_LENTERA or {}) do
		local k = kartuTukar[it.id]
		if k then
			local punya = punyaMap[it.id] == true
			local dipakai = punya and (aktif == it.id)
			if punya then
				k.ikKoin.Visible = false
				k.lblHarga.Text = "Di Inventory"
				k.lblHarga.TextColor3 = Color3.fromRGB(130, 214, 158)
				k.btn.Text = "Diklaim"
				k.btn.BackgroundColor3 = Color3.fromRGB(32, 36, 38)
				k.btn.TextColor3 = Color3.fromRGB(126, 182, 142)
				k.btn.Active = false
			elseif token >= it.hargaToken then
				k.ikKoin.Visible = true
				k.lblHarga.Text = formatRibuan(it.hargaToken) .. " Token"
				k.lblHarga.TextColor3 = Color3.fromRGB(252, 214, 104)
				k.btn.Text = "Tukar"
				k.btn.BackgroundColor3 = Color3.fromRGB(238, 192, 62)
				k.btn.TextColor3 = Color3.fromRGB(22, 20, 18)
				k.btn.Active = true
			else
				k.ikKoin.Visible = true
				k.lblHarga.Text = formatRibuan(it.hargaToken) .. " Token"
				k.lblHarga.TextColor3 = Color3.fromRGB(142, 146, 156)
				k.btn.Text = "Tukar"
				k.btn.BackgroundColor3 = Color3.fromRGB(38, 40, 46)
				k.btn.TextColor3 = Color3.fromRGB(124, 128, 138)
				k.btn.Active = false
			end
		end
	end
end

local function terapkanDataEvent(payload)
	if type(payload) ~= "table" then return end
	if payload.teks then lblStatusQuest.Text = payload.teks end
	if payload.poin ~= nil then
		dataEventTerakhir.poin = tonumber(payload.poin) or 0
		lblSaldoPoin.Text = tostring(dataEventTerakhir.poin) .. " Token"
	end
	if type(payload.lenteraDimiliki) == "table" then
		dataEventTerakhir.lenteraDimiliki = payload.lenteraDimiliki
	end
	if payload.lenteraAktif ~= nil then
		dataEventTerakhir.lenteraAktif = payload.lenteraAktif
	end
	if type(payload.warnaDimiliki) == "table" then
		dataEventTerakhir.warnaDimiliki = payload.warnaDimiliki
	end
	if payload.warnaAktif ~= nil then
		dataEventTerakhir.warnaAktif = payload.warnaAktif
	end
	local siap = tonumber(payload.siapKlaim) or 0
	badgeHud.Visible = siap > 0
	lblBadgeHud.Text = tostring(siap)
	if type(payload.quest) == "table" then
		for _, info in ipairs(payload.quest) do
			local k = kartuQuest[info.id]
			if k then
				local rasio = math.clamp((info.progres or 0) / math.max(1, info.target or 1), 0, 1)
				k.isiBar.Size = UDim2.fromScale(rasio, 1)
				k.lblProg.Text = string.format("%d/%d", info.progres or 0, info.target or 1)
				if info.diklaim then
					k.btnKlaim.Text = "Diklaim"
					k.btnKlaim.BackgroundColor3 = Color3.fromRGB(32, 36, 38)
					k.btnKlaim.TextColor3 = Color3.fromRGB(126, 182, 142)
					k.btnKlaim.Active = false
				elseif info.selesai then
					k.btnKlaim.Text = "Klaim"
					k.btnKlaim.BackgroundColor3 = Color3.fromRGB(238, 192, 62)
					k.btnKlaim.TextColor3 = Color3.fromRGB(22, 20, 18)
					k.btnKlaim.Active = true
				else
					k.btnKlaim.Text = string.format("%d / %d", info.progres or 0, info.target or 1)
					k.btnKlaim.BackgroundColor3 = Color3.fromRGB(36, 38, 44)
					k.btnKlaim.TextColor3 = Color3.fromRGB(142, 146, 156)
					k.btnKlaim.Active = false
				end
			end
		end
	end
	perbaruiKartuTukar()
end

local function muatSemuaInfo()
	local ok1, h1 = pcall(function() return remoteInfo:InvokeServer() end)
	if ok1 and type(h1) == "table" then
		for key, d in pairs(h1) do dataInfo[key] = d end
	end
	perbaruiKartuToko()
	local ok2, h2 = pcall(function() return remoteEventInfo:InvokeServer() end)
	if ok2 and type(h2) == "table" then
		terapkanDataEvent(h2)
	end
end

for _, key in ipairs(Konfig.URUTAN) do
	pemain:GetAttributeChangedSignal(Konfig.ITEM[key].atribut):Connect(perbaruiKartuToko)
end
pemain:GetAttributeChangedSignal("PoinEvent"):Connect(function()
	dataEventTerakhir.poin = tonumber(pemain:GetAttribute("PoinEvent")) or 0
	lblSaldoPoin.Text = tostring(dataEventTerakhir.poin) .. " Token"
	perbaruiKartuTukar()
end)

-- ===================== TAB SWITCHER (MISI | TUKAR) =====================
local function pilihTabQuest(namaTab)
	local isMisi = (namaTab == "misi")
	local isTukar = (namaTab == "tukar")
	halamanMisi.Visible = isMisi
	halamanTukar.Visible = isTukar
	tabMisi.TextColor3 = isMisi and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(138, 142, 152)
	tabTukar.TextColor3 = isTukar and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(138, 142, 152)
	garisMisi.Visible = isMisi
	garisTukar.Visible = isTukar
	lblStatusQuest.Text = ""
end

tabMisi.Activated:Connect(function() pilihTabQuest("misi") end)
tabTukar.Activated:Connect(function() pilihTabQuest("tukar") end)
wadahSaldoToken.Activated:Connect(function() pilihTabQuest("tukar") end)
pilihTabQuest("misi")

remoteStatus.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	if data.teks then lblStatus.Text = data.teks end
	perbaruiKartuToko()
end)
remoteEventUpdate.OnClientEvent:Connect(terapkanDataEvent)

-- ===================== VISIBILITAS & CUTSCENE =====================
local function terlihatAktif(obj)
	local cur = obj
	while cur and cur ~= playerGui do
		if cur:IsA("ScreenGui") then
			return cur.Enabled
		elseif cur:IsA("GuiObject") then
			if not cur.Visible then return false end
		end
		cur = cur.Parent
	end
	return false
end

local function sedangTerhalang()
	-- Sembunyikan tombol Toko, Misi, dan Event sepenuhnya saat berada di dalam game
	if pemain:GetAttribute("DalamRombongan") == true then return true end
	local cam = workspace.CurrentCamera
	if cam and cam.CameraType == Enum.CameraType.Scriptable then return true end
	local eGui = playerGui:FindFirstChild("EndingChapter1Gui")
	if eGui and eGui.Enabled then
		local layarTamat = eGui:FindFirstChild("LayarTamatChapter1", true)
		if layarTamat and layarTamat:IsA("GuiObject") and terlihatAktif(layarTamat) then return true end
		local wadah = eGui:FindFirstChild("WadahTamat", true)
		if wadah and wadah:IsA("GuiObject") and terlihatAktif(wadah) then return true end
		local gelap = eGui:FindFirstChild("LayarGelapEnding", true)
		if gelap and gelap:IsA("GuiObject") and terlihatAktif(gelap) and gelap.BackgroundTransparency < 0.5 then return true end
	end
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if hum and (hum.WalkSpeed <= 0.1 or hum.PlatformStand or hum.Health <= 0) then return true end
	return false
end

-- ===================== TATA LETAK RESPONSIF (PC & HP) =====================
local function cariKartuTujuan()
	local hGui = playerGui:FindFirstChild("HorrorDepartureGui")
	local kt = hGui and hGui:FindFirstChild("KartuTujuan")
	if kt and kt:IsA("GuiObject") and terlihatAktif(kt) then
		return kt
	end
	return nil
end

local function aturTataLetak()
	local gPos = gui.AbsolutePosition
	local vp = gui.AbsoluteSize
	if vp.X < 10 or vp.Y < 10 then
		local cam = workspace.CurrentCamera
		vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	local inset = GuiService:GetGuiInset()

	local kecil = math.min(vp.X, vp.Y) <= 500
	local skalaTombolHud = kecil and 0.78 or 1
	local bw, bh = math.floor(BTN_W * skalaTombolHud), math.floor(BTN_H * skalaTombolHud)
	local padKiri = kecil and 5 or 6
	wadahTombolKiri.Position = kecil and UDim2.new(0, 6, 0.45, 0) or UDim2.new(0, 10, 0.47, 0)
	wadahTombolKiri.Size = UDim2.fromOffset(bw, bh * 3 + padKiri * 2)
	layKiri.Padding = UDim.new(0, padKiri)
	for _, tb in ipairs({ tombolToko, tombolQuest, tombolEvent }) do
		tb.Size = UDim2.fromOffset(bw, bh)
	end
	for _, st in ipairs(semuaLabelTiket) do
		st.Thickness = kecil and 1.1 or 1.3
	end

	local marginBawah = kecil and 76 or 92
	local kiri, kanan = 12, vp.X - 12
	local atas, bawah = math.max(10, inset.Y + 6), math.max(inset.Y + 180, vp.Y - marginBawah)
	local batasTombol = wadahTombolKiri.Visible and ((wadahTombolKiri.AbsolutePosition.X - gPos.X) + bw + 10) or 12
	local kt = cariKartuTujuan()
	local pusatX = math.floor(vp.X / 2)
	if kt and kt.AbsoluteSize.X > 10 and kt.AbsoluteSize.Y > 10 then
		local ktKiri = kt.AbsolutePosition.X - gPos.X
		local ktBawah = (kt.AbsolutePosition.Y - gPos.Y) + kt.AbsoluteSize.Y
		local tinggiBawah = bawah - (ktBawah + 10)
		local skalaBawah = math.min((kanan - kiri) / BASE_W, tinggiBawah / BASE_H)
		local lebarKiri = ktKiri - 14 - kiri
		local skalaKiri = math.min(lebarKiri / BASE_W, (bawah - atas) / BASE_H)
		if skalaBawah >= skalaKiri and tinggiBawah > 130 then
			atas = math.max(atas, ktBawah + 10)
		elseif lebarKiri > 160 then
			kanan = math.min(kanan, ktKiri - 14)
			pusatX = math.floor((kiri + kanan) / 2)
		end
	end
	local s = math.min(1, (kanan - kiri) / BASE_W, (bawah - atas) / BASE_H)
	s = math.clamp(s, 0.42, 1)
	local setengahW = math.floor((BASE_W * s) / 2)
	-- Tetap simetris tepat di tengah layar; hanya geser jika benar-benar menabrak tombol kiri
	if pusatX - setengahW < batasTombol and (kanan - batasTombol) >= (BASE_W * s) then
		pusatX = math.min(kanan - setengahW, batasTombol + setengahW)
	end
	local posPusat = UDim2.fromOffset(pusatX, math.floor((atas + bawah) / 2))
	skalaPanelToko.Scale = s
	panelToko.Position = posPusat
	skalaPanelQuest.Scale = s
	panelQuest.Position = posPusat
	local pEv = gui:FindFirstChild("PanelEvent")
	if pEv then
		pEv.Position = posPusat
		local scEv = pEv:FindFirstChildOfClass("UIScale")
		if scEv then scEv.Scale = s end
	end
end

-- ===================== PANEL EVENT (SEGERA HADIR) =====================
local panelEvent = Instance.new("Frame")
panelEvent.Name = "PanelEvent"
panelEvent.AnchorPoint = Vector2.new(0.5, 0.5)
panelEvent.Position = UDim2.fromScale(0.5, 0.5)
panelEvent.Size = UDim2.fromOffset(380, 170)
panelEvent.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
panelEvent.BackgroundTransparency = 0.06
panelEvent.BorderSizePixel = 0
panelEvent.Active = true
panelEvent.Visible = false
panelEvent.Parent = gui
Instance.new("UICorner", panelEvent).CornerRadius = UDim.new(0, 10)
local skalaPanelEvent = Instance.new("UIScale", panelEvent)

local judulEvent = Instance.new("TextLabel", panelEvent)
judulEvent.Position = UDim2.fromOffset(22, 12)
judulEvent.Size = UDim2.fromOffset(200, 32)
judulEvent.BackgroundTransparency = 1
judulEvent.Font = Enum.Font.GothamBold
judulEvent.TextSize = 18
judulEvent.TextXAlignment = Enum.TextXAlignment.Left
judulEvent.TextColor3 = Color3.fromRGB(248, 248, 250)
judulEvent.Text = "Event"

local tombolTutupEvent = Instance.new("TextButton", panelEvent)
tombolTutupEvent.AnchorPoint = Vector2.new(1, 0.5)
tombolTutupEvent.Position = UDim2.new(1, -14, 0, 29)
tombolTutupEvent.Size = UDim2.fromOffset(32, 32)
tombolTutupEvent.BackgroundTransparency = 1
tombolTutupEvent.Font = Enum.Font.GothamBold
tombolTutupEvent.TextSize = 18
tombolTutupEvent.TextColor3 = Color3.fromRGB(178, 180, 188)
tombolTutupEvent.Text = "X"

local garisEventHdr = Instance.new("Frame", panelEvent)
garisEventHdr.Position = UDim2.fromOffset(20, 50)
garisEventHdr.Size = UDim2.new(1, -40, 0, 1)
garisEventHdr.BackgroundColor3 = Color3.fromRGB(38, 40, 46)
garisEventHdr.BorderSizePixel = 0

local isiEvent = Instance.new("TextLabel", panelEvent)
isiEvent.Position = UDim2.fromOffset(20, 62)
isiEvent.Size = UDim2.new(1, -40, 1, -76)
isiEvent.BackgroundTransparency = 1
isiEvent.Font = Enum.Font.Gotham
isiEvent.TextSize = 14
isiEvent.TextWrapped = true
isiEvent.TextColor3 = Color3.fromRGB(196, 200, 210)
isiEvent.Text = Konfig.TEKS_EVENT or "Belum ada event yang berjalan.\nNantikan event berikutnya!"

-- ===================== BUKA / TUTUP =====================
local function tutupSemuaPanel()
	panelToko.Visible = false
	panelQuest.Visible = false
	panelEvent.Visible = false
end

local function bukaPanelEvent()
	if sedangTerhalang() then return end
	if panelEvent.Visible then
		panelEvent.Visible = false
		return
	end
	panelToko.Visible = false
	panelQuest.Visible = false
	skalaPanelEvent.Scale = skalaPanelToko.Scale
	panelEvent.Position = panelToko.Position
	aturTataLetak()
	skalaPanelEvent.Scale = skalaPanelToko.Scale
	panelEvent.Position = panelToko.Position
	panelEvent.Visible = true
end
tombolEvent.Activated:Connect(bukaPanelEvent)
tombolTutupEvent.Activated:Connect(function() panelEvent.Visible = false end)

local function bukaPanelToko()
	if sedangTerhalang() then return end
	if panelToko.Visible then
		panelToko.Visible = false
		return
	end
	panelQuest.Visible = false
	panelEvent.Visible = false
	lblStatus.Text = ""
	aturTataLetak()
	panelToko.Visible = true
	task.spawn(muatSemuaInfo)
	perbaruiKartuToko()
end

local function bukaPanelQuest(tabAwal)
	if sedangTerhalang() then return end
	if panelQuest.Visible and (not tabAwal) then
		panelQuest.Visible = false
		return
	end
	panelToko.Visible = false
	panelEvent.Visible = false
	lblStatusQuest.Text = ""
	aturTataLetak()
	panelQuest.Visible = true
	task.spawn(muatSemuaInfo)
end

tombolToko.MouseEnter:Connect(function()
	TweenService:Create(skalaTombol, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
end)
tombolToko.MouseLeave:Connect(function()
	TweenService:Create(skalaTombol, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end)
tombolToko.Activated:Connect(bukaPanelToko)

tombolQuest.MouseEnter:Connect(function()
	TweenService:Create(skalaTombolQuest, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
end)
tombolQuest.MouseLeave:Connect(function()
	TweenService:Create(skalaTombolQuest, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end)
tombolQuest.Activated:Connect(function() bukaPanelQuest() end)

tombolTutupToko.Activated:Connect(function() panelToko.Visible = false end)
tombolTutupQuest.Activated:Connect(function() panelQuest.Visible = false end)

UserInputService.InputBegan:Connect(function(input, diproses)
	if diproses then return end
	if input.KeyCode == Enum.KeyCode.Escape and (panelToko.Visible or panelQuest.Visible or panelEvent.Visible) then
		tutupSemuaPanel()
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, plr)
	if plr == pemain and prompt.Name == "PromptBukaToko" then
		bukaPanelToko()
	end
end)

pemain:GetAttributeChangedSignal("DalamRombongan"):Connect(function()
	local terhalang = sedangTerhalang()
	wadahTombolKiri.Visible = not terhalang
	if terhalang and (panelToko.Visible or panelQuest.Visible or panelEvent.Visible) then
		tutupSemuaPanel()
	end
end)

-- ===================== EFEK SENTER DEWA (TERANG SEPERTI SIANG SAMPAI UJUNG MAP, KHUSUS PEMILIK) =====================
local senterDewaAktifLokal = false
local lightingAsli = nil
local atmAsli = nil

local function cekSenterDewaMenyala()
	if pemain:GetAttribute("PunyaSenterDewa") ~= true then return false end
	local kar = pemain.Character
	local senter = kar and kar:FindFirstChild("Senter")
	if not (senter and senter:IsA("Tool")) then return false end
	if senter:GetAttribute("SenterDewa") ~= true then return false end
	return senter:GetAttribute("Menyala") ~= false
end

local function perbaruiCahayaSenterDewa()
	local aktif = cekSenterDewaMenyala()
	if aktif == senterDewaAktifLokal then return end
	senterDewaAktifLokal = aktif
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if aktif then
		lightingAsli = {
			ExposureCompensation = Lighting.ExposureCompensation,
			FogEnd = Lighting.FogEnd,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			Brightness = Lighting.Brightness,
		}
		if atm then
			atmAsli = { Density = atm.Density, Haze = atm.Haze }
			atm.Density = math.min(atm.Density, 0.08)
			atm.Haze = math.min(atm.Haze, 0.15)
		end
		Lighting.ExposureCompensation = math.max(Lighting.ExposureCompensation, 0.95)
		Lighting.FogEnd = math.max(Lighting.FogEnd, 1200)
		Lighting.Brightness = math.max(Lighting.Brightness, 2.4)
		Lighting.Ambient = Color3.fromRGB(165, 165, 170)
		Lighting.OutdoorAmbient = Color3.fromRGB(175, 175, 180)
	elseif lightingAsli then
		Lighting.ExposureCompensation = lightingAsli.ExposureCompensation
		Lighting.FogEnd = lightingAsli.FogEnd
		Lighting.Ambient = lightingAsli.Ambient
		Lighting.OutdoorAmbient = lightingAsli.OutdoorAmbient
		Lighting.Brightness = lightingAsli.Brightness
		lightingAsli = nil
		if atm and atmAsli then
			atm.Density = atmAsli.Density
			atm.Haze = atmAsli.Haze
		end
		atmAsli = nil
	end
end

local akumulasi = 0
RunService.Heartbeat:Connect(function(dt)
	perbaruiCahayaSenterDewa()
	akumulasi += dt
	if akumulasi < 0.15 then return end
	akumulasi = 0
	local terhalang = sedangTerhalang()
	wadahTombolKiri.Visible = not terhalang
	if terhalang and (panelToko.Visible or panelQuest.Visible or panelEvent.Visible) then
		tutupSemuaPanel()
	end
	if panelToko.Visible or panelQuest.Visible then
		aturTataLetak()
	end
end)


if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturTataLetak)
end
aturTataLetak()
task.spawn(muatSemuaInfo)
task.spawn(function()
	pcall(function()
		ContentProvider:PreloadAsync({
			Konfig.IKON_TOKEN,
			"rbxassetid://95541872806690",
			"rbxassetid://87000623590620",
			"rbxassetid://99314177674197",
			Konfig.TOKO_HDR_STASIUN,
			Konfig.TOKO_BADGE_JUDUL,
			Konfig.TOKO_BTN_HIJAU,
			Konfig.TOKO_BTN_REDUP,
			Konfig.TOKO_BTN_DIMILIKI,
			Konfig.TOKO_BG_SENTER,
			Konfig.TOKO_BG_PENANDA,
			Konfig.TOKO_BG_STAMINA,
		})
	end)
end)

