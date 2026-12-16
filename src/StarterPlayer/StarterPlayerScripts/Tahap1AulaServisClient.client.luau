-- Tahap1AulaServisClient: UI Catatan Aula, Gembok Angka 3-Digit Ruang Pengawas, Denah Besar 6 Generator, & SFX
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local pemain = Players.LocalPlayer
local pGui = pemain:WaitForChild("PlayerGui")
local remoteCerita = ReplicatedStorage:WaitForChild("HorrorRemotes"):WaitForChild("AksiCeritaPos")
local GayaKertas = require(ReplicatedStorage:WaitForChild("GayaKertasUsang"))

-- ScreenGui khusus frame intip lemari dengan DisplayOrder rendah agar TIDAK menutup Objektif, Stamina, maupun Tombol Keluar
local guiIntip = Instance.new("ScreenGui")
guiIntip.Name = "Tahap1IntipLemariGui"
guiIntip.ResetOnSpawn = false
guiIntip.IgnoreGuiInset = true
guiIntip.DisplayOrder = 5
guiIntip.Parent = pGui

local gui = Instance.new("ScreenGui")
gui.Name = "Tahap1AulaServisGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 48
gui.Parent = pGui

local function mainkanSfx(id, vol, spd, pakaiReverb)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.5
	s.PlaybackSpeed = spd or 1.0
	if pakaiReverb then
		local r = Instance.new("ReverbSoundEffect", s)
		r.DecayTime = 3.2; r.WetLevel = -2
	end
	s.Parent = SoundService
	s:Play()
	Debris:AddItem(s, 4.5)
end

-- 1. MODAL CATATAN / PETUNJUK AULA
local modalCatatan = Instance.new("Frame", gui)
modalCatatan.Name = "ModalCatatanAula"
modalCatatan.Visible = false; modalCatatan.ZIndex = 60
GayaKertas.terapkan(modalCatatan, { stempel = "BENGKEL // B-03" })

local judulCat = Instance.new("TextLabel", modalCatatan)
judulCat.Name = "JudulCatatan"
judulCat.ZIndex = 61
GayaKertas.gayaJudul(judulCat, "CATATAN PEMERIKSAAN")

local scrollCatAula = Instance.new("ScrollingFrame", modalCatatan)
scrollCatAula.Size = UDim2.new(1, -64, 1, -118); scrollCatAula.Position = UDim2.fromOffset(32, 56)
scrollCatAula.BackgroundTransparency = 1; scrollCatAula.BorderSizePixel = 0; scrollCatAula.ScrollBarThickness = 5
scrollCatAula.ScrollBarImageColor3 = Color3.fromRGB(108, 88, 60)
scrollCatAula.ScrollingDirection = Enum.ScrollingDirection.Y; scrollCatAula.Active = true
scrollCatAula.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollCatAula.CanvasSize = UDim2.new(0, 0, 0, 0); scrollCatAula.ZIndex = 61

local isiCat = Instance.new("TextLabel", scrollCatAula)
isiCat.Name = "IsiCatatan"
isiCat.Size = UDim2.new(1, -12, 0, 0); isiCat.Position = UDim2.fromOffset(2, 2)
isiCat.AutomaticSize = Enum.AutomaticSize.Y
isiCat.BackgroundTransparency = 1; isiCat.Font = GayaKertas.FONT_JADUL; isiCat.TextSize = 17
isiCat.TextWrapped = true; isiCat.TextXAlignment = Enum.TextXAlignment.Left; isiCat.TextYAlignment = Enum.TextYAlignment.Top
isiCat.TextColor3 = GayaKertas.WARNA_TINTA_ISI; isiCat.ZIndex = 61

local btnTutupCat = Instance.new("TextButton", modalCatatan)
btnTutupCat.Name = "TombolTutupCatatan"
btnTutupCat.Modal = true; btnTutupCat.ZIndex = 62
GayaKertas.gayaTombolTutup(btnTutupCat, "TUTUP")
btnTutupCat.Activated:Connect(function() modalCatatan.Visible = false end)

-- 2. MODAL GEMBOK ANGKA 3-DIGIT RUANG PENGAWAS
local modalGembok = Instance.new("Frame", gui)
modalGembok.Name = "ModalGembokPengawas"
modalGembok.AnchorPoint = Vector2.new(0.5, 0.5); modalGembok.Position = UDim2.fromScale(0.5, 0.50)
modalGembok.Size = UDim2.fromOffset(284, 312); modalGembok.BackgroundColor3 = Color3.fromRGB(26, 30, 34)
modalGembok.BorderSizePixel = 0; modalGembok.Visible = false; modalGembok.ZIndex = 65
local scaleGembok = Instance.new("UIScale", modalGembok)
scaleGembok.Scale = 1
local function perbaruiSkalaModalGembok()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local sH = (vp.Y - 28) / 316
	local sW = (vp.X - 28) / 292
	scaleGembok.Scale = math.clamp(math.min(1, sH, sW), 0.58, 1)
end
do
	local connVpGembok = nil
	local function ikatCamGembok()
		if connVpGembok then connVpGembok:Disconnect(); connVpGembok = nil end
		local cam = workspace.CurrentCamera
		if cam then
			connVpGembok = cam:GetPropertyChangedSignal("ViewportSize"):Connect(perbaruiSkalaModalGembok)
		end
		perbaruiSkalaModalGembok()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(ikatCamGembok)
	ikatCamGembok()
end
Instance.new("UICorner", modalGembok).CornerRadius = UDim.new(0, 12)
local stG = Instance.new("UIStroke", modalGembok); stG.Color = Color3.fromRGB(168, 142, 74); stG.Thickness = 2

local judulG = Instance.new("TextLabel", modalGembok)
judulG.Size = UDim2.new(1, -20, 0, 22); judulG.Position = UDim2.fromOffset(10, 8)
judulG.BackgroundTransparency = 1; judulG.Font = Enum.Font.GothamBold; judulG.TextSize = 12
judulG.TextColor3 = Color3.fromRGB(238, 220, 168); judulG.Text = "GEMBOK ANGKA · RUANG PENGAWAS"; judulG.ZIndex = 66

local layarG = Instance.new("TextLabel", modalGembok)
layarG.Name = "LayarKodeGembok"
layarG.AnchorPoint = Vector2.new(0.5, 0); layarG.Position = UDim2.new(0.5, 0, 0, 32)
layarG.Size = UDim2.new(0.84, 0, 0, 36); layarG.BackgroundColor3 = Color3.fromRGB(14, 16, 18)
layarG.Font = Enum.Font.Code; layarG.TextSize = 23; layarG.TextColor3 = Color3.fromRGB(244, 228, 168)
layarG.Text = "_   _   _"; layarG.ZIndex = 66
Instance.new("UICorner", layarG).CornerRadius = UDim.new(0, 8)

local statusG = Instance.new("TextLabel", modalGembok)
statusG.Name = "StatusGembok"
statusG.Size = UDim2.new(1, -20, 0, 18); statusG.Position = UDim2.fromOffset(10, 72)
statusG.BackgroundTransparency = 1; statusG.Font = Enum.Font.GothamMedium; statusG.TextSize = 12
statusG.TextColor3 = Color3.fromRGB(186, 194, 202); statusG.Text = "Masukkan 3 angka sesuai urutan pipa"; statusG.ZIndex = 66

local gridG = Instance.new("Frame", modalGembok)
gridG.AnchorPoint = Vector2.new(0.5, 0); gridG.Position = UDim2.new(0.5, 0, 0, 94)
gridG.Size = UDim2.fromOffset(204, 162); gridG.BackgroundTransparency = 1; gridG.ZIndex = 66
local glG = Instance.new("UIGridLayout", gridG)
glG.CellSize = UDim2.fromOffset(60, 35); glG.CellPadding = UDim2.fromOffset(8, 6)
glG.HorizontalAlignment = Enum.HorizontalAlignment.Center; glG.SortOrder = Enum.SortOrder.LayoutOrder

local kodeMasuk = ""
local sedangCek = false
local function perbaruiLayarG()
	local ch = {}
	for i = 1, 3 do
		local c = string.sub(kodeMasuk, i, i)
		table.insert(ch, (c ~= "") and c or "_")
	end
	layarG.Text = table.concat(ch, "   ")
end

for idx, lbl in ipairs({ "1", "2", "3", "4", "5", "6", "7", "8", "9", "Hapus", "0", "Buka" }) do
	local b = Instance.new("TextButton", gridG)
	b.Name = "Btn_" .. lbl; b.LayoutOrder = idx
	b.Font = Enum.Font.GothamBold; b.TextSize = (lbl == "Hapus" or lbl == "Buka") and 14 or 18
	b.Text = lbl; b.ZIndex = 67
	if lbl == "Buka" then
		b.BackgroundColor3 = Color3.fromRGB(46, 126, 70); b.TextColor3 = Color3.fromRGB(246, 250, 246)
	elseif lbl == "Hapus" then
		b.BackgroundColor3 = Color3.fromRGB(108, 48, 48); b.TextColor3 = Color3.fromRGB(246, 238, 238)
	else
		b.BackgroundColor3 = Color3.fromRGB(50, 56, 64); b.TextColor3 = Color3.fromRGB(238, 242, 246)
	end
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	b.Activated:Connect(function()
		if sedangCek then return end
		mainkanSfx("rbxassetid://9119713951", 0.35, 1.15, false)
		if lbl == "Hapus" then
			if #kodeMasuk > 0 then
				kodeMasuk = string.sub(kodeMasuk, 1, #kodeMasuk - 1)
			end
			statusG.Text = "Masukkan 3 angka sesuai urutan pipa"; statusG.TextColor3 = Color3.fromRGB(186, 194, 202)
			perbaruiLayarG()
		elseif lbl == "Buka" then
			if #kodeMasuk < 3 then
				statusG.Text = "Masukkan 3 angka terlebih dahulu"; statusG.TextColor3 = Color3.fromRGB(236, 184, 88)
				return
			end
			sedangCek = true
			remoteCerita:FireServer("cek_kode_pengawas", kodeMasuk)
		else
			if #kodeMasuk < 3 then
				kodeMasuk = kodeMasuk .. lbl
				statusG.Text = "Masukkan 3 angka sesuai urutan pipa"; statusG.TextColor3 = Color3.fromRGB(186, 194, 202)
				perbaruiLayarG()
			end
		end
	end)
end

local btnTutupG = Instance.new("TextButton", modalGembok)
btnTutupG.Name = "TombolTutupGembok"
btnTutupG.AnchorPoint = Vector2.new(0.5, 1); btnTutupG.Position = UDim2.new(0.5, 0, 1, -10)
btnTutupG.Size = UDim2.fromOffset(118, 30); btnTutupG.BackgroundColor3 = Color3.fromRGB(54, 58, 66)
btnTutupG.Font = Enum.Font.GothamBold; btnTutupG.TextSize = 13; btnTutupG.TextColor3 = Color3.fromRGB(238, 242, 246)
btnTutupG.Text = "Tutup"; btnTutupG.Modal = true; btnTutupG.ZIndex = 67
Instance.new("UICorner", btnTutupG).CornerRadius = UDim.new(0, 8)
btnTutupG.Activated:Connect(function() modalGembok.Visible = false; sedangCek = false end)

-- 3. MODAL DENAH BESAR RUANG SERVIS (UKURAN PROPORSIONAL & PETA ARSITEKTURAL RAPI)
local modalDenah = Instance.new("Frame", gui)
modalDenah.Name = "ModalDenahLabirin"
modalDenah.AnchorPoint = Vector2.new(0.5, 0.5); modalDenah.Position = UDim2.fromScale(0.5, 0.50)
modalDenah.Size = UDim2.fromScale(0.60, 0.68); modalDenah.BackgroundColor3 = Color3.fromRGB(224, 212, 184)
modalDenah.BorderSizePixel = 0; modalDenah.Visible = false; modalDenah.ZIndex = 70
Instance.new("UICorner", modalDenah).CornerRadius = UDim.new(0, 12)
local scMD = Instance.new("UISizeConstraint", modalDenah)
scMD.MinSize = Vector2.new(380, 250); scMD.MaxSize = Vector2.new(660, 430)
local arMD = Instance.new("UIAspectRatioConstraint", modalDenah)
arMD.AspectRatio = 1.54
arMD.AspectType = Enum.AspectType.ScaleWithParentSize
arMD.DominantAxis = Enum.DominantAxis.Height
local stD = Instance.new("UIStroke", modalDenah); stD.Color = Color3.fromRGB(94, 76, 54); stD.Thickness = 2.5

local headerD = Instance.new("Frame", modalDenah)
headerD.Size = UDim2.new(1, -20, 0, 34); headerD.Position = UDim2.fromOffset(10, 8)
headerD.BackgroundColor3 = Color3.fromRGB(208, 194, 162); headerD.BorderSizePixel = 0; headerD.ZIndex = 71
Instance.new("UICorner", headerD).CornerRadius = UDim.new(0, 8)
local stHD = Instance.new("UIStroke", headerD); stHD.Color = Color3.fromRGB(122, 102, 76); stHD.Thickness = 1.5

local judulD = Instance.new("TextLabel", headerD)
judulD.Name = "JudulDenah"
judulD.Size = UDim2.new(1, -148, 1, 0); judulD.Position = UDim2.fromOffset(10, 0)
judulD.BackgroundTransparency = 1; judulD.Font = Enum.Font.Antique; judulD.TextScaled = true
judulD.TextXAlignment = Enum.TextXAlignment.Left; judulD.TextColor3 = Color3.fromRGB(42, 34, 24)
judulD.Text = "PETA LORONG SERVIS BAWAH TANAH — KM 20"; judulD.ZIndex = 72
local tcJD = Instance.new("UITextSizeConstraint", judulD); tcJD.MaxTextSize = 17

local kompasD = Instance.new("TextLabel", headerD)
kompasD.AnchorPoint = Vector2.new(1, 0.5); kompasD.Position = UDim2.new(1, -96, 0.5, 0)
kompasD.Size = UDim2.fromOffset(38, 24); kompasD.BackgroundColor3 = Color3.fromRGB(220, 206, 176)
kompasD.Font = Enum.Font.GothamBold; kompasD.TextSize = 11; kompasD.TextColor3 = Color3.fromRGB(54, 42, 30)
kompasD.Text = "U ↑"; kompasD.ZIndex = 72
Instance.new("UICorner", kompasD).CornerRadius = UDim.new(0, 5)
local stKD = Instance.new("UIStroke", kompasD); stKD.Color = Color3.fromRGB(112, 92, 68); stKD.Thickness = 1.2

local btnTutupAtasD = Instance.new("TextButton", headerD)
btnTutupAtasD.Name = "TombolTutupAtasDenah"
btnTutupAtasD.AnchorPoint = Vector2.new(1, 0.5); btnTutupAtasD.Position = UDim2.new(1, -5, 0.5, 0)
btnTutupAtasD.Size = UDim2.fromOffset(84, 24); btnTutupAtasD.BackgroundColor3 = Color3.fromRGB(136, 58, 50)
btnTutupAtasD.Font = Enum.Font.GothamBold; btnTutupAtasD.TextSize = 11; btnTutupAtasD.TextColor3 = Color3.fromRGB(250, 244, 236)
btnTutupAtasD.Text = "Tutup [M]"; btnTutupAtasD.Modal = true; btnTutupAtasD.ZIndex = 73
Instance.new("UICorner", btnTutupAtasD).CornerRadius = UDim.new(0, 5)
btnTutupAtasD.Activated:Connect(function() modalDenah.Visible = false end)

local MISI_DENAH_ASLI = "Misi (0/6): Nyalakan 6 Generator (⚡1–6) agar akses Bengkel B-03 terbuka → Ambil Modul Relai untuk memperbaiki ujung menara atas."
local infoMisiD = Instance.new("TextLabel", modalDenah)
infoMisiD.Name = "BannerMisiDenah"
infoMisiD.Size = UDim2.new(1, -24, 0, 24); infoMisiD.Position = UDim2.fromOffset(12, 44)
infoMisiD.BackgroundTransparency = 1; infoMisiD.Font = Enum.Font.Gotham; infoMisiD.TextScaled = true; infoMisiD.TextWrapped = true
infoMisiD.TextXAlignment = Enum.TextXAlignment.Center; infoMisiD.TextColor3 = Color3.fromRGB(22, 22, 22); infoMisiD.ZIndex = 74
infoMisiD.Text = MISI_DENAH_ASLI
local tcMDInfo = Instance.new("UITextSizeConstraint", infoMisiD); tcMDInfo.MaxTextSize = 11

local petaBg = Instance.new("Frame", modalDenah)
petaBg.Name = "BingkaiPetaLabirin"
petaBg.Size = UDim2.new(1, -20, 1, -80); petaBg.Position = UDim2.fromOffset(10, 70)
petaBg.BackgroundColor3 = Color3.fromRGB(216, 203, 174); petaBg.BorderSizePixel = 0; petaBg.ClipsDescendants = true; petaBg.ZIndex = 71
Instance.new("UICorner", petaBg).CornerRadius = UDim.new(0, 8)
local stP = Instance.new("UIStroke", petaBg); stP.Color = Color3.fromRGB(112, 92, 68); stP.Thickness = 1.6

-- Grid kartografi halus sesuai latar kertas peta
for gx = 1, 12 do
	local gl = Instance.new("Frame", petaBg)
	gl.Position = UDim2.fromScale(gx / 13, 0); gl.Size = UDim2.new(0, 1, 1, 0)
	gl.BackgroundColor3 = Color3.fromRGB(184, 170, 140); gl.BackgroundTransparency = 0.5; gl.BorderSizePixel = 0; gl.ZIndex = 71
end
for gy = 1, 9 do
	local gl = Instance.new("Frame", petaBg)
	gl.Position = UDim2.fromScale(0, gy / 10); gl.Size = UDim2.new(1, 0, 0, 1)
	gl.BackgroundColor3 = Color3.fromRGB(184, 170, 140); gl.BackgroundTransparency = 0.5; gl.BorderSizePixel = 0; gl.ZIndex = 71
end

-- Wadah rasio tetap agar setiap sel labirin 13x10 berbentuk persegi sempurna & jalur seragam!
local peta = Instance.new("Frame", petaBg)
peta.Name = "AreaPetaLabirin"
peta.AnchorPoint = Vector2.new(0.5, 0.5); peta.Position = UDim2.fromScale(0.5, 0.52)
peta.Size = UDim2.fromScale(0.96, 0.90); peta.BackgroundTransparency = 1; peta.ZIndex = 72
local arPeta = Instance.new("UIAspectRatioConstraint", peta)
arPeta.AspectRatio = 1.48
arPeta.AspectType = Enum.AspectType.ScaleWithParentSize
arPeta.DominantAxis = Enum.DominantAxis.Height

local function labelSektor(x, y, teks, alignRight)
	local lb = Instance.new("TextLabel", petaBg)
	lb.Position = UDim2.fromScale(x, y); lb.Size = UDim2.fromScale(0.30, 0.055)
	lb.BackgroundTransparency = 1; lb.Font = Enum.Font.Code; lb.TextScaled = true
	lb.TextXAlignment = alignRight and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
	lb.TextColor3 = Color3.fromRGB(88, 72, 52); lb.TextTransparency = 0.25; lb.Text = teks; lb.ZIndex = 71
end
labelSektor(0.02, 0.015, "SEKTOR BARAT · UTARA")
labelSektor(0.68, 0.015, "SEKTOR TIMUR · B-03", true)

local legendaDalamPeta = Instance.new("TextLabel", petaBg)
legendaDalamPeta.Name = "LegendaDalamPeta"
legendaDalamPeta.Position = UDim2.fromScale(0.02, 0.085)
legendaDalamPeta.Size = UDim2.fromScale(0.245, 0.21)
legendaDalamPeta.BackgroundColor3 = Color3.fromRGB(228, 218, 194)
legendaDalamPeta.BackgroundTransparency = 0.28
legendaDalamPeta.BorderSizePixel = 0
legendaDalamPeta.Font = Enum.Font.Gotham
legendaDalamPeta.TextScaled = true
legendaDalamPeta.TextWrapped = true
legendaDalamPeta.TextXAlignment = Enum.TextXAlignment.Left
legendaDalamPeta.TextYAlignment = Enum.TextYAlignment.Top
legendaDalamPeta.TextColor3 = Color3.fromRGB(24, 24, 24)
legendaDalamPeta.Text = "⚡ = Generator (1–6)\n🔧 B-03 = Modul Relai\n★ = Masuk / Keluar"
legendaDalamPeta.ZIndex = 75
Instance.new("UICorner", legendaDalamPeta).CornerRadius = UDim.new(0, 5)
local padLegD = Instance.new("UIPadding", legendaDalamPeta)
padLegD.PaddingLeft = UDim.new(0, 5); padLegD.PaddingRight = UDim.new(0, 4); padLegD.PaddingTop = UDim.new(0, 4); padLegD.PaddingBottom = UDim.new(0, 4)
local tcLegD = Instance.new("UITextSizeConstraint", legendaDalamPeta); tcLegD.MaxTextSize = 11

local LAB_CELLS = {
	"0,-6","1,-6","2,-6","4,-6","5,-6","6,-6","7,-6","9,-6","10,-6","11,-6","12,-6",
	"0,-5","1,-5","2,-5","3,-5","4,-5","6,-5","7,-5","8,-5","9,-5","11,-5","12,-5",
	"0,-4","1,-4","2,-4","3,-4","4,-4","5,-4","6,-4","7,-4","8,-4","10,-4","11,-4",
	"0,-3","1,-3","2,-3","4,-3","6,-3","7,-3","8,-3","9,-3","10,-3","11,-3","12,-3",
	"0,-2","1,-2","2,-2","3,-2","4,-2","5,-2","6,-2","7,-2","8,-2","9,-2","10,-2","12,-2",
	"0,-1","1,-1","2,-1","3,-1","5,-1","6,-1","8,-1","9,-1","10,-1","11,-1","12,-1",
	"0,0","1,0","2,0","3,0","4,0","5,0","6,0","7,0","8,0","10,0","11,0","12,0",
	"6,1","7,1","8,1","9,1","10,1","11,1","12,1",
	"6,2","7,2","9,2","10,2","11,2","12,2",
	"6,3","7,3","8,3","9,3","11,3","12,3",
}
local LAB_OPEN_H, LAB_OPEN_V = {}, {}
for _, e in ipairs({
	{0,-6},{1,-6},{4,-6},{5,-6},{6,-6},{9,-6},{10,-6},{11,-6},
	{1,-5},{2,-5},{3,-5},{6,-5},{7,-5},{8,-5},{11,-5},
	{0,-4},{2,-4},{3,-4},{4,-4},{5,-4},{7,-4},{10,-4},
	{0,-3},{1,-3},{6,-3},{7,-3},{8,-3},{9,-3},{10,-3},{11,-3},
	{1,-2},{2,-2},{3,-2},{4,-2},{5,-2},{6,-2},{8,-2},{9,-2},
	{1,-1},{2,-1},{5,-1},{8,-1},{9,-1},{10,-1},{11,-1},
	{0,0},{1,0},{2,0},{3,0},{4,0},{5,0},{6,0},{7,0},{10,0},{11,0},
	{6,1},{7,1},{8,1},{9,1},{10,1},
	{9,2},{10,2},{11,2},
	{6,3},{7,3},{11,3},
}) do LAB_OPEN_H[e[1] .. "," .. e[2]] = true end
for _, e in ipairs({
	{0,-6},{0,-5},{0,-4},{0,-3},{0,-2},{0,-1},
	{1,-5},{1,-2},
	{2,-6},{2,-4},{2,-3},{2,-2},
	{3,-1},
	{4,-6},{4,-5},{4,-4},{4,-3},
	{5,-2},{5,-1},
	{6,-5},{6,-4},{6,-3},{6,-2},{6,-1},{6,0},{6,1},{6,2},
	{7,-6},{7,-3},{7,0},{7,2},
	{8,-5},{8,-4},{8,-1},
	{9,-6},{9,-2},{9,0},{9,1},{9,2},
	{10,-4},{10,-3},{10,0},{10,1},
	{11,-5},{11,-4},{11,-1},{11,1},{11,2},
	{12,-6},{12,-3},{12,-2},{12,1},
}) do LAB_OPEN_V[e[1] .. "," .. e[2]] = true end

local function gambarDenahBersatu(canvas, gxMin, gxMax, gzMin, gzMax, padL, padR, padT, padB)
	local cols = gxMax - gxMin + 1
	local rows = gzMax - gzMin + 1
	local stepX = (1 - padL - padR) / cols
	local stepY = (1 - padT - padB) / rows
	local function center(gx, gz)
		return padL + (gx - gxMin + 0.5) * stepX, padT + (gz - gzMin + 0.5) * stepY
	end

	-- Pass 1 = dinding gelap luar; Pass 2 = lantai lorong seragam mulus tanpa garis tumpang tindih
	local wFrac, iFrac = 0.78, 0.56
	local gapX = stepX * (1 - iFrac)
	local gapY = stepY * (1 - iFrac)
	local function warnaLantai(gx, gz)
		if gx == 12 and gz == 3 then return Color3.fromRGB(168, 108, 94) end
		return Color3.fromRGB(182, 168, 138)
	end

	for pass = 1, 2 do
		local frac = (pass == 1) and wFrac or iFrac
		local zIdx = (pass == 1) and 72 or 73
		local bw, bh = stepX * frac, stepY * frac
		for _, key in ipairs(LAB_CELLS) do
			local gxS, gzS = key:match("^(-?%d+),(-?%d+)$")
			local gx, gz = tonumber(gxS), tonumber(gzS)
			if gx >= gxMin and gx <= gxMax and gz >= gzMin and gz <= gzMax then
				local cx, cy = center(gx, gz)
				local col = (pass == 1) and Color3.fromRGB(74, 60, 44) or warnaLantai(gx, gz)
				local isRoomTint = (pass == 2) and (gx == 12 and gz == 3)
				local zC = isRoomTint and 74 or zIdx

				local f = Instance.new("Frame", canvas)
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromScale(cx, cy)
				f.Size = UDim2.fromScale(bw, bh)
				f.BackgroundColor3 = col
				f.BorderSizePixel = 0; f.ZIndex = zC

				if LAB_OPEN_H[key] and (gx + 1) <= gxMax then
					local fH = Instance.new("Frame", canvas)
					fH.AnchorPoint = Vector2.new(0.5, 0.5)
					fH.Position = UDim2.fromScale(cx + stepX * 0.5, cy)
					fH.Size = UDim2.fromScale((pass == 1) and stepX or (gapX + 0.006), bh)
					fH.BackgroundColor3 = (pass == 1) and Color3.fromRGB(74, 60, 44) or Color3.fromRGB(182, 168, 138)
					fH.BorderSizePixel = 0; fH.ZIndex = zIdx
				end
				if LAB_OPEN_V[key] and (gz + 1) <= gzMax then
					local fV = Instance.new("Frame", canvas)
					fV.AnchorPoint = Vector2.new(0.5, 0.5)
					fV.Position = UDim2.fromScale(cx, cy + stepY * 0.5)
					fV.Size = UDim2.fromScale(bw, (pass == 1) and stepY or (gapY + 0.006))
					fV.BackgroundColor3 = (pass == 1) and Color3.fromRGB(74, 60, 44) or Color3.fromRGB(182, 168, 138)
					fV.BorderSizePixel = 0; fV.ZIndex = zIdx
				end
			end
		end
	end
	return center, stepX, stepY
end

local function pinPeta(parent, namaNode, x, y, w, h, bg, teks, bulat)
	local n = Instance.new("Frame", parent)
	n.Name = namaNode
	n.AnchorPoint = Vector2.new(0.5, 0.5); n.Position = UDim2.fromScale(x, y); n.Size = UDim2.fromScale(w, h)
	n.BackgroundColor3 = bg; n.BorderSizePixel = 0; n.ZIndex = 76
	if bulat then
		local ar = Instance.new("UIAspectRatioConstraint", n)
		ar.AspectRatio = 1
	end
	Instance.new("UICorner", n).CornerRadius = bulat and UDim.new(1, 0) or UDim.new(0, 6)
	local st = Instance.new("UIStroke", n); st.Color = Color3.fromRGB(48, 38, 28); st.Thickness = 1.4
	local l = Instance.new("TextLabel", n)
	l.Size = UDim2.fromScale(0.88, 0.84); l.Position = UDim2.fromScale(0.06, 0.08); l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold; l.TextScaled = true; l.TextWrapped = true
	l.TextColor3 = Color3.fromRGB(250, 246, 238); l.Text = teks; l.ZIndex = 77
end

-- DENAH 1: Peta Utuh 13x10 diperluas, generator berjauhan, semua tempat sembunyi adalah Lemari
local cMain, stepXMain, stepYMain = gambarDenahBersatu(peta, 0, 12, -6, 3, 0.14, 0.03, 0.04, 0.04)
do
	local e0x, e0y = cMain(0, 0)
	for pass = 1, 2 do
		local fE = Instance.new("Frame", peta)
		fE.AnchorPoint = Vector2.new(1, 0.5)
		fE.Position = UDim2.fromScale(e0x, e0y)
		fE.Size = UDim2.fromScale(stepXMain * 0.9, stepYMain * ((pass == 1) and 0.78 or 0.56))
		fE.BackgroundColor3 = (pass == 1) and Color3.fromRGB(74, 60, 44) or Color3.fromRGB(118, 156, 122)
		fE.BorderSizePixel = 0; fE.ZIndex = (pass == 1) and 72 or 73
	end
	pinPeta(peta, "NodePosisiPemain", e0x - stepXMain * 1.25, e0y, 0.135, 0.098, Color3.fromRGB(54, 114, 70), "★ MASUK\n/ KELUAR")

	local function atGrid(gx, gz) return cMain(gx, gz) end
	local x, y
	x, y = atGrid(0, -6); pinPeta(peta, "NodeGen1", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡1", true)
	x, y = atGrid(5, -6); pinPeta(peta, "NodeGen2", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡2", true)
	x, y = atGrid(3, -1); pinPeta(peta, "NodeGen3", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡3", true)
	x, y = atGrid(12,-6); pinPeta(peta, "NodeGen4", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡4", true)
	x, y = atGrid(12, 0); pinPeta(peta, "NodeGen5", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡5", true)
	x, y = atGrid(6,  3); pinPeta(peta, "NodeGen6", x, y, 0.062, 0.062, Color3.fromRGB(178, 126, 44), "⚡6", true)

	x, y = atGrid(12, 3); pinPeta(peta, "NodeBengkelB03", x, y, 0.082, 0.088, Color3.fromRGB(148, 56, 46), "🔒🔧\nB-03")
end

-- 4. TOAST SINGKAT HASIL GELEDAH LEMARI / RAK RUSAK
local toastFrame = Instance.new("Frame", gui)
toastFrame.Name = "ToastGeledah"
toastFrame.AnchorPoint = Vector2.new(0.5, 1)
toastFrame.Position = UDim2.fromScale(0.5, 0.84)
toastFrame.Size = UDim2.fromOffset(420, 44)
toastFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
toastFrame.BackgroundTransparency = 0.14
toastFrame.BorderSizePixel = 0
toastFrame.Visible = false
toastFrame.ZIndex = 58
Instance.new("UICorner", toastFrame).CornerRadius = UDim.new(0, 8)
local stT = Instance.new("UIStroke", toastFrame); stT.Color = Color3.fromRGB(132, 112, 74); stT.Thickness = 1.5
local toastLbl = Instance.new("TextLabel", toastFrame)
toastLbl.Name = "TeksToast"
toastLbl.Size = UDim2.new(1, -24, 1, -8); toastLbl.Position = UDim2.fromOffset(12, 4)
toastLbl.BackgroundTransparency = 1; toastLbl.Font = Enum.Font.GothamSemibold; toastLbl.TextSize = 13
toastLbl.TextWrapped = true; toastLbl.TextColor3 = Color3.fromRGB(236, 228, 206); toastLbl.ZIndex = 59
local toastSeq = 0
local function tampilkanToast(msg)
	toastSeq += 1
	local cur = toastSeq
	toastLbl.Text = msg
	toastFrame.Visible = true
	task.delay(3.2, function()
		if toastSeq == cur then toastFrame.Visible = false end
	end)
end

local IKON_TOKEN_HUD = "rbxassetid://121115902218166"
local function mainkanAnimasiTokenPojokKanan(nominal, worldPos)
	local nilai = math.max(1, math.floor(tonumber(nominal) or 0))
	task.spawn(function()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local startX, startY = vp.X * 0.5, vp.Y * 0.54
		if cam and typeof(worldPos) == "Vector3" then
			local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
			if onScreen and screenPos.Z > 0 then
				startX = math.clamp(screenPos.X, 40, vp.X - 40)
				startY = math.clamp(screenPos.Y, 40, vp.Y - 40)
			end
		end

		local layer = Instance.new("Frame", gui)
		layer.Name = "AnimasiTokenPojokKanan"
		layer.Size = UDim2.fromScale(1, 1)
		layer.BackgroundTransparency = 1
		layer.ZIndex = 92

		-- Target badge di pojok kanan atas sebagai bukti token masuk ke saldo
		local targetBadge = Instance.new("Frame", layer)
		targetBadge.Name = "TargetSaldoPojokKanan"
		targetBadge.AnchorPoint = Vector2.new(1, 0)
		targetBadge.Position = UDim2.new(1, -20, 0, 68)
		targetBadge.Size = UDim2.fromOffset(104, 38)
		targetBadge.BackgroundColor3 = Color3.fromRGB(22, 19, 14)
		targetBadge.BackgroundTransparency = 0.14
		targetBadge.ZIndex = 93
		Instance.new("UICorner", targetBadge).CornerRadius = UDim.new(1, 0)
		local stBadge = Instance.new("UIStroke", targetBadge)
		stBadge.Color = Color3.fromRGB(252, 206, 78)
		stBadge.Thickness = 1.8
		local skBadge = Instance.new("UIScale", targetBadge)
		skBadge.Scale = 0.85

		local ikonTarget = Instance.new("ImageLabel", targetBadge)
		ikonTarget.AnchorPoint = Vector2.new(0, 0.5)
		ikonTarget.Position = UDim2.new(0, 10, 0.5, 0)
		ikonTarget.Size = UDim2.fromOffset(24, 24)
		ikonTarget.BackgroundTransparency = 1
		ikonTarget.ScaleType = Enum.ScaleType.Fit
		ikonTarget.Image = IKON_TOKEN_HUD
		ikonTarget.ZIndex = 94

		local lblPlus = Instance.new("TextLabel", targetBadge)
		lblPlus.AnchorPoint = Vector2.new(0, 0.5)
		lblPlus.Position = UDim2.new(0, 38, 0.5, 0)
		lblPlus.Size = UDim2.new(1, -46, 1, 0)
		lblPlus.BackgroundTransparency = 1
		lblPlus.Font = Enum.Font.GothamBlack
		lblPlus.TextSize = 16
		lblPlus.TextXAlignment = Enum.TextXAlignment.Left
		lblPlus.TextColor3 = Color3.fromRGB(255, 224, 102)
		lblPlus.Text = "+" .. tostring(nilai)
		lblPlus.ZIndex = 94

		TweenService:Create(skBadge, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		local targetPos = targetBadge.AbsolutePosition + Vector2.new(22, targetBadge.AbsoluteSize.Y * 0.5)

		local jumlahKoin = math.clamp(math.floor(nilai / 25) + 4, 5, 9)
		for i = 1, jumlahKoin do
			task.spawn(function()
				local koin = Instance.new("ImageLabel", layer)
				koin.AnchorPoint = Vector2.new(0.5, 0.5)
				koin.Size = UDim2.fromOffset(28, 28)
				koin.BackgroundTransparency = 1
				koin.ScaleType = Enum.ScaleType.Fit
				koin.Image = IKON_TOKEN_HUD
				koin.ZIndex = 95
				local sx = startX + math.random(-26, 26)
				local sy = startY + math.random(-20, 20)
				koin.Position = UDim2.fromOffset(sx, sy)

				local midX = sx + math.random(-40, 40)
				local midY = sy + math.random(-36, 16)
				TweenService:Create(koin, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromOffset(midX, midY),
				}):Play()
				task.wait(0.15)

				local twTerbang = TweenService:Create(koin, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
					Position = UDim2.fromOffset(targetPos.X, targetPos.Y),
					Size = UDim2.fromOffset(18, 18),
					Rotation = math.random(-140, 140),
				})
				twTerbang:Play()
				twTerbang.Completed:Wait()

				if targetBadge and targetBadge.Parent then
					TweenService:Create(skBadge, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.15 }):Play()
					task.delay(0.07, function()
						if skBadge and skBadge.Parent then
							TweenService:Create(skBadge, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
						end
					end)
				end
				koin:Destroy()
			end)
			task.wait(0.045)
		end

		task.wait(1.05)
		TweenService:Create(targetBadge, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -20, 0, 56),
		}):Play()
		TweenService:Create(stBadge, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		TweenService:Create(ikonTarget, TweenInfo.new(0.25), { ImageTransparency = 1 }):Play()
		TweenService:Create(lblPlus, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		task.wait(0.3)
		if layer and layer.Parent then layer:Destroy() end
	end)
end

local itemTersembunyiLokal = {}

local function pulihkanItemLokal(mdlTarget)
	if mdlTarget then
		local data = itemTersembunyiLokal[mdlTarget]
		itemTersembunyiLokal[mdlTarget] = nil
		if data then
			for _, cn in ipairs(data.conns) do
				if cn then cn:Disconnect() end
			end
			if mdlTarget.Parent then
				for obj, val in pairs(data.props) do
					if obj and obj.Parent then
						if obj:IsA("BasePart") then
							obj.Transparency = val.tr
							obj.CanCollide = val.cc
						elseif obj:IsA("Decal") or obj:IsA("Texture") then
							obj.Transparency = val
						elseif obj:IsA("PointLight") or obj:IsA("SurfaceGui") or obj:IsA("ParticleEmitter") or obj:IsA("Sparkles") or obj:IsA("Highlight") then
							obj.Enabled = val
						elseif obj:IsA("ClickDetector") then
							obj.MaxActivationDistance = val
						end
					end
				end
			end
			if data.pr and data.pr.Parent then
				data.pr.Enabled = data.prEnabled
			end
		end
		return
	end
	local semua = {}
	for mdl, _ in pairs(itemTersembunyiLokal) do
		table.insert(semua, mdl)
	end
	for _, mdl in ipairs(semua) do
		pulihkanItemLokal(mdl)
	end
end

local function sembunyikanItemLokal(mdl, pr)
	if not mdl or itemTersembunyiLokal[mdl] then
		if pr and pr:IsA("ProximityPrompt") then
			pr.Enabled = false
		end
		return
	end
	local data = {
		pr = pr,
		prEnabled = (pr and pr:IsA("ProximityPrompt")) and pr.Enabled or true,
		props = {},
		conns = {},
	}
	for _, d in ipairs(mdl:GetDescendants()) do
		if d:IsA("BasePart") then
			data.props[d] = { tr = d.Transparency, cc = d.CanCollide }
			d.Transparency = 1
			d.CanCollide = false
		elseif d:IsA("Decal") or d:IsA("Texture") then
			data.props[d] = d.Transparency
			d.Transparency = 1
		elseif d:IsA("PointLight") or d:IsA("SurfaceGui") or d:IsA("ParticleEmitter") or d:IsA("Sparkles") or d:IsA("Highlight") then
			data.props[d] = d.Enabled
			d.Enabled = false
		elseif d:IsA("ClickDetector") then
			data.props[d] = d.MaxActivationDistance
			d.MaxActivationDistance = 0
		end
	end
	if pr and pr:IsA("ProximityPrompt") then
		pr.Enabled = false
		table.insert(data.conns, pr:GetPropertyChangedSignal("Enabled"):Connect(function()
			if itemTersembunyiLokal[mdl] and pr.Enabled then
				pr.Enabled = false
			end
		end))
	end
	itemTersembunyiLokal[mdl] = data
end

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		pulihkanItemLokal(nil)
		toastFrame.Visible = false
		modalCatatan.Visible = false
		modalGembok.Visible = false
		modalDenah.Visible = false
		infoMisiD.Text = MISI_DENAH_ASLI
		local nB03 = peta:FindFirstChild("NodeBengkelB03")
		if nB03 then
			nB03.BackgroundColor3 = Color3.fromRGB(148, 56, 46)
			local lblB = nB03:FindFirstChildOfClass("TextLabel")
			if lblB then lblB.Text = "🔒🔧\nB-03" end
		end
		for iG = 1, 6 do
			local nG = peta:FindFirstChild("NodeGen" .. iG)
			if nG then
				nG.BackgroundColor3 = Color3.fromRGB(178, 126, 44)
				local lblG = nG:FindFirstChildOfClass("TextLabel")
				if lblG then lblG.Text = "⚡" .. tostring(iG) end
			end
		end
		sedangCek = false; kodeMasuk = ""; perbaruiLayarG()
	elseif aksi == "tahap1_tutup_labirin_pulang" then
		if arg == true then
			infoMisiD.Text = "Modul Relai diambil! Ikuti lorong pulang ke ★ Masuk/Keluar → Naik sumur & pasang di ujung menara atas."
		end
	elseif aksi == "tahap1_buka_catatan" and type(arg) == "table" then
		modalGembok.Visible = false; sedangCek = false
		modalDenah.Visible = false
		local mpd = gui:FindFirstChild("ModalPetaSektorDalam")
		if mpd then mpd.Visible = false end
		judulCat.Text = arg.judul or "Catatan"
		isiCat.Text = arg.isi or ""
		modalCatatan.Visible = true
	elseif aksi == "tahap1_buka_gembok_pengawas" then
		modalCatatan.Visible = false
		modalDenah.Visible = false
		local mpd = gui:FindFirstChild("ModalPetaSektorDalam")
		if mpd then mpd.Visible = false end
		kodeMasuk = ""; sedangCek = false
		statusG.Text = "Masukkan 3 angka sesuai urutan pipa"; statusG.TextColor3 = Color3.fromRGB(186, 194, 202)
		perbaruiLayarG()
		perbaruiSkalaModalGembok()
		modalGembok.Visible = true
	elseif aksi == "tahap1_gembok_pengawas_salah" then
		sedangCek = false; kodeMasuk = ""; perbaruiLayarG()
		statusG.Text = "Kode salah. Periksa urutan pipa lalu coba lagi."; statusG.TextColor3 = Color3.fromRGB(242, 86, 86)
		mainkanSfx("rbxassetid://9119713951", 0.45, 0.55, false)
	elseif aksi == "tahap1_gembok_pengawas_benar" then
		sedangCek = false; modalGembok.Visible = false
		mainkanSfx("rbxassetid://9119992790", 0.5, 1.15, false)
	elseif aksi == "tahap1_info_geledah" and type(arg) == "string" then
		tampilkanToast(arg)
	elseif aksi == "tahap1_anim_token_laci" then
		if type(arg) == "table" then
			mainkanAnimasiTokenPojokKanan(arg.nominal, arg.pos)
		else
			mainkanAnimasiTokenPojokKanan(arg, nil)
		end
	elseif aksi == "tahap1_buka_denah" then
		modalCatatan.Visible = false
		modalGembok.Visible = false; sedangCek = false
		local mpd = gui:FindFirstChild("ModalPetaSektorDalam")
		if mpd then mpd.Visible = false end
		modalDenah.Visible = true
	elseif aksi == "tahap1_benturan_denah" then
		-- Satu benturan logam berat jauh di belakang dinding (seperti sambungan gerbong di pos)
		mainkanSfx("rbxassetid://9119992790", 0.68, 0.58, true)
	elseif aksi == "tahap1_sembunyi_item_lokal" and type(arg) == "table" then
		sembunyikanItemLokal(arg.model, arg.prompt)
	elseif aksi == "tahap1_reset_item_lokal" then
		pulihkanItemLokal((type(arg) == "table") and arg.model or nil)
	elseif aksi == "tahap1_sfx" then
		if arg == "ambil_item" then
			mainkanSfx("rbxassetid://9119713951", 0.45, 1.25, false)
		elseif arg == "terkunci" then
			mainkanSfx("rbxassetid://9119713951", 0.42, 0.62, false)
		elseif arg == "buka_gembok_pintu" then
			mainkanSfx("rbxassetid://7274931838", 0.56, 1.0, false)
		elseif arg == "buka_laci" then
			mainkanSfx("rbxassetid://9125757403", 0.54, 1.0, false)
		elseif arg == "buka_lemari" then
			mainkanSfx("rbxassetid://9125660488", 0.50, 1.0, false)
		elseif arg == "tarik_besi" or arg == "pasang_besi" then
			mainkanSfx("rbxassetid://9119713951", 0.45, 0.92, false)
		elseif arg == "kuras_air" then
			mainkanSfx("rbxasset://sounds/action_swim.mp3", 0.65, 0.62, true)
		elseif arg == "gen_nyala" then
			mainkanSfx("rbxassetid://9119992790", 0.55, 0.72, false)
			mainkanSfx("rbxassetid://9116604303", 0.45, 0.85, false)
		elseif arg == "ledakan_gen" then
			mainkanSfx("rbxassetid://9125404769", 0.78, 0.72, false)
			mainkanSfx("rbxassetid://9116604303", 0.65, 1.48, false)
		end
	end
end)

-- 5. MODAL SOKET KABEL GENERATOR 2 (Cocokkan 3 simbol kabel dengan soket panel)
local modalSoket = Instance.new("Frame", gui)
modalSoket.Name = "ModalSoketKabel"
modalSoket.AnchorPoint = Vector2.new(0.5, 0.5); modalSoket.Position = UDim2.fromScale(0.5, 0.44)
modalSoket.Size = UDim2.fromOffset(360, 260); modalSoket.BackgroundColor3 = Color3.fromRGB(26, 30, 34)
modalSoket.BorderSizePixel = 0; modalSoket.Visible = false; modalSoket.ZIndex = 70
Instance.new("UICorner", modalSoket).CornerRadius = UDim.new(0, 12)
local stSK = Instance.new("UIStroke", modalSoket); stSK.Color = Color3.fromRGB(110, 138, 162); stSK.Thickness = 2

local judulSK = Instance.new("TextLabel", modalSoket)
judulSK.Size = UDim2.new(1, -24, 0, 28); judulSK.Position = UDim2.fromOffset(12, 10)
judulSK.BackgroundTransparency = 1; judulSK.Font = Enum.Font.GothamBlack; judulSK.TextSize = 14
judulSK.TextColor3 = Color3.fromRGB(238, 242, 246); judulSK.Text = "PANEL SOKET KABEL GEN 2"; judulSK.ZIndex = 71

local infoSK = Instance.new("TextLabel", modalSoket)
infoSK.Size = UDim2.new(1, -24, 0, 20); infoSK.Position = UDim2.fromOffset(12, 38)
infoSK.BackgroundTransparency = 1; infoSK.Font = Enum.Font.GothamSemibold; infoSK.TextSize = 12
infoSK.TextColor3 = Color3.fromRGB(186, 198, 210); infoSK.Text = "Klik kabel kiri lalu klik soket simbol yang sama"; infoSK.ZIndex = 71

local kabelDipilih = nil
local pasanganCocok = {}
local tombolKabel = {}
local tombolSoket = {}
local defsKabel = {
	{ id = "segitiga", label = "▲  MERAH", col = Color3.fromRGB(214, 72, 66) },
	{ id = "lingkaran", label = "●  KUNING", col = Color3.fromRGB(224, 178, 56) },
	{ id = "kotak", label = "■  BIRU", col = Color3.fromRGB(64, 152, 230) },
}
local urutanSoket = {
	{ id = "kotak", label = "SOKET  ■" },
	{ id = "segitiga", label = "SOKET  ▲" },
	{ id = "lingkaran", label = "SOKET  ●" },
}

local function resetSoketUI()
	kabelDipilih = nil
	pasanganCocok = {}
	for i, d in ipairs(defsKabel) do
		local b = tombolKabel[i]
		b.BackgroundColor3 = d.col
		b.Text = d.label
	end
	for i, s in ipairs(urutanSoket) do
		local b = tombolSoket[i]
		b.BackgroundColor3 = Color3.fromRGB(48, 54, 62)
		b.Text = s.label
	end
end

for i, d in ipairs(defsKabel) do
	local b = Instance.new("TextButton", modalSoket)
	b.Size = UDim2.fromOffset(140, 38); b.Position = UDim2.fromOffset(22, 68 + (i - 1) * 46)
	b.BackgroundColor3 = d.col; b.Font = Enum.Font.GothamBold; b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(250, 250, 248); b.Text = d.label; b.ZIndex = 72
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	tombolKabel[i] = b
	b.Activated:Connect(function()
		if pasanganCocok[d.id] then return end
		kabelDipilih = d.id
		infoSK.Text = "Terpilih " .. d.label .. " → pilih soket yang cocok"
	end)
end

for i, s in ipairs(urutanSoket) do
	local b = Instance.new("TextButton", modalSoket)
	b.Size = UDim2.fromOffset(140, 38); b.Position = UDim2.fromOffset(198, 68 + (i - 1) * 46)
	b.BackgroundColor3 = Color3.fromRGB(48, 54, 62); b.Font = Enum.Font.GothamBold; b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(238, 242, 246); b.Text = s.label; b.ZIndex = 72
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	tombolSoket[i] = b
	b.Activated:Connect(function()
		if not kabelDipilih or pasanganCocok[s.id] then return end
		if kabelDipilih == s.id then
			pasanganCocok[s.id] = true
			b.BackgroundColor3 = Color3.fromRGB(54, 152, 86)
			b.Text = s.label .. " ✓"
			kabelDipilih = nil
			local cnt = 0
			for _ in pairs(pasanganCocok) do cnt += 1 end
			if cnt >= 3 then
				infoSK.Text = "Semua kabel terhubung!"
				remoteCerita:FireServer("selesai_soket_gen2")
			else
				infoSK.Text = "Cocok! (" .. cnt .. "/3)"
			end
		else
			infoSK.Text = "Salah soket! Cocokkan simbol yang sama."
			mainkanSfx("rbxassetid://9119713951", 0.4, 0.55, false)
		end
	end)
end

local btnTutupSK = Instance.new("TextButton", modalSoket)
btnTutupSK.AnchorPoint = Vector2.new(0.5, 1); btnTutupSK.Position = UDim2.new(0.5, 0, 1, -12)
btnTutupSK.Size = UDim2.fromOffset(110, 30); btnTutupSK.BackgroundColor3 = Color3.fromRGB(56, 62, 68)
btnTutupSK.Font = Enum.Font.GothamBold; btnTutupSK.TextSize = 12; btnTutupSK.TextColor3 = Color3.fromRGB(236, 240, 244)
btnTutupSK.Text = "Tutup"; btnTutupSK.ZIndex = 72
Instance.new("UICorner", btnTutupSK).CornerRadius = UDim.new(0, 8)
btnTutupSK.Activated:Connect(function() modalSoket.Visible = false end)

-- 6. KONTROL KELUAR TEMPAT PERSEMBUNYIAN
local sedangSembunyi = false
local sembunyiBaseCF = nil
local sembunyiTweenAktif = false
local btnKeluarSembunyi = Instance.new("TextButton", gui)
btnKeluarSembunyi.Name = "TombolKeluarSembunyi"
btnKeluarSembunyi.AnchorPoint = Vector2.new(0.5, 1); btnKeluarSembunyi.Position = UDim2.new(0.5, 0, 1, -80)
btnKeluarSembunyi.Size = UDim2.fromOffset(204, 38); btnKeluarSembunyi.BackgroundColor3 = Color3.fromRGB(32, 38, 44)
btnKeluarSembunyi.Font = Enum.Font.GothamBold; btnKeluarSembunyi.TextSize = 14; btnKeluarSembunyi.TextColor3 = Color3.fromRGB(246, 242, 232)
btnKeluarSembunyi.Text = "Keluar [E]"; btnKeluarSembunyi.Visible = false; btnKeluarSembunyi.ZIndex = 75
Instance.new("UICorner", btnKeluarSembunyi).CornerRadius = UDim.new(0, 10)
local stKS = Instance.new("UIStroke", btnKeluarSembunyi); stKS.Color = Color3.fromRGB(238, 198, 112); stKS.Thickness = 1.8

local function mintaKeluarSembunyi()
	if not sedangSembunyi then return end
	remoteCerita:FireServer("keluar_sembunyi")
end
btnKeluarSembunyi.Activated:Connect(mintaKeluarSembunyi)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and sedangSembunyi and inp.KeyCode == Enum.KeyCode.E then
		mintaKeluarSembunyi()
	end
end)

-- DENAH 2 (Sektor Timur & Bengkel B-03 — proporsional tanpa jembatan/jalur evakuasi)
local modalPetaDalam = Instance.new("Frame", gui)
modalPetaDalam.Name = "ModalPetaSektorDalam"
modalPetaDalam.AnchorPoint = Vector2.new(0.5, 0.5); modalPetaDalam.Position = UDim2.fromScale(0.5, 0.50)
modalPetaDalam.Size = UDim2.fromScale(0.56, 0.64); modalPetaDalam.BackgroundColor3 = Color3.fromRGB(224, 212, 184)
modalPetaDalam.BorderSizePixel = 0; modalPetaDalam.Visible = false; modalPetaDalam.ZIndex = 70
Instance.new("UICorner", modalPetaDalam).CornerRadius = UDim.new(0, 12)
local scMPD = Instance.new("UISizeConstraint", modalPetaDalam)
scMPD.MinSize = Vector2.new(360, 240); scMPD.MaxSize = Vector2.new(600, 420)
local stPD = Instance.new("UIStroke", modalPetaDalam); stPD.Color = Color3.fromRGB(94, 76, 54); stPD.Thickness = 2.5

local judulPD = Instance.new("TextLabel", modalPetaDalam)
judulPD.Size = UDim2.new(1, -120, 0, 28); judulPD.Position = UDim2.fromOffset(12, 7)
judulPD.BackgroundTransparency = 1; judulPD.Font = Enum.Font.Antique; judulPD.TextScaled = true
judulPD.TextXAlignment = Enum.TextXAlignment.Left; judulPD.TextColor3 = Color3.fromRGB(42, 34, 24)
judulPD.Text = "PETA SEKTOR TIMUR — GEN 4–6 & BENGKEL B-03"; judulPD.ZIndex = 71
local tcPD = Instance.new("UITextSizeConstraint", judulPD); tcPD.MaxTextSize = 17

local btnTutupPD = Instance.new("TextButton", modalPetaDalam)
btnTutupPD.Name = "TombolTutupPetaDalam"
btnTutupPD.AnchorPoint = Vector2.new(1, 0); btnTutupPD.Position = UDim2.new(1, -10, 0, 7)
btnTutupPD.Size = UDim2.fromOffset(88, 24); btnTutupPD.BackgroundColor3 = Color3.fromRGB(136, 58, 50)
btnTutupPD.Font = Enum.Font.GothamBold; btnTutupPD.TextSize = 11; btnTutupPD.TextColor3 = Color3.fromRGB(250, 244, 236)
btnTutupPD.Text = "Tutup Peta"; btnTutupPD.Modal = true; btnTutupPD.ZIndex = 75
Instance.new("UICorner", btnTutupPD).CornerRadius = UDim.new(0, 5)
btnTutupPD.Activated:Connect(function() modalPetaDalam.Visible = false end)

local MISI_DALAM_ASLI = "Misi (0/6): Nyalakan 6 Generator (⚡1–6) agar Bengkel B-03 terbuka → Ambil Modul Relai untuk ujung menara atas."
local infoMisiPD = Instance.new("TextLabel", modalPetaDalam)
infoMisiPD.Name = "BannerMisiPetaDalam"
infoMisiPD.Size = UDim2.new(1, -24, 0, 22); infoMisiPD.Position = UDim2.fromOffset(12, 36)
infoMisiPD.BackgroundTransparency = 1; infoMisiPD.Font = Enum.Font.Gotham; infoMisiPD.TextScaled = true; infoMisiPD.TextWrapped = true
infoMisiPD.TextXAlignment = Enum.TextXAlignment.Center; infoMisiPD.TextColor3 = Color3.fromRGB(22, 22, 22); infoMisiPD.ZIndex = 74
infoMisiPD.Text = MISI_DALAM_ASLI
local tcPDInfo = Instance.new("UITextSizeConstraint", infoMisiPD); tcPDInfo.MaxTextSize = 11

local petaDBg = Instance.new("Frame", modalPetaDalam)
petaDBg.Name = "BingkaiPetaDalam"
petaDBg.Size = UDim2.new(1, -20, 1, -72); petaDBg.Position = UDim2.fromOffset(10, 62)
petaDBg.BackgroundColor3 = Color3.fromRGB(216, 203, 174); petaDBg.BorderSizePixel = 0; petaDBg.ClipsDescendants = true; petaDBg.ZIndex = 71
Instance.new("UICorner", petaDBg).CornerRadius = UDim.new(0, 8)
local stPD2 = Instance.new("UIStroke", petaDBg); stPD2.Color = Color3.fromRGB(112, 92, 68); stPD2.Thickness = 1.6

local legDalam2 = Instance.new("TextLabel", petaDBg)
legDalam2.Name = "LegendaPetaDalam"
legDalam2.Position = UDim2.fromScale(0.02, 0.025)
legDalam2.Size = UDim2.fromScale(0.28, 0.16)
legDalam2.BackgroundColor3 = Color3.fromRGB(228, 218, 194)
legDalam2.BackgroundTransparency = 0.28
legDalam2.BorderSizePixel = 0
legDalam2.Font = Enum.Font.Gotham
legDalam2.TextScaled = true
legDalam2.TextWrapped = true
legDalam2.TextXAlignment = Enum.TextXAlignment.Left
legDalam2.TextYAlignment = Enum.TextYAlignment.Top
legDalam2.TextColor3 = Color3.fromRGB(24, 24, 24)
legDalam2.Text = "⚡ = Generator (4–6)\n🔧 B-03 = Modul Relai"
legDalam2.ZIndex = 75
Instance.new("UICorner", legDalam2).CornerRadius = UDim.new(0, 5)
local padLeg2 = Instance.new("UIPadding", legDalam2)
padLeg2.PaddingLeft = UDim.new(0, 5); padLeg2.PaddingRight = UDim.new(0, 4); padLeg2.PaddingTop = UDim.new(0, 4); padLeg2.PaddingBottom = UDim.new(0, 4)
local tcLeg2 = Instance.new("UITextSizeConstraint", legDalam2); tcLeg2.MaxTextSize = 11

local petaD = Instance.new("Frame", petaDBg)
petaD.Name = "AreaPetaDalam"
petaD.AnchorPoint = Vector2.new(0.5, 0.5); petaD.Position = UDim2.fromScale(0.5, 0.5)
petaD.Size = UDim2.fromScale(0.94, 0.94); petaD.BackgroundTransparency = 1; petaD.ZIndex = 72
local arPD = Instance.new("UIAspectRatioConstraint", petaD)
arPD.AspectRatio = 0.72
arPD.AspectType = Enum.AspectType.ScaleWithParentSize
arPD.DominantAxis = Enum.DominantAxis.Height

local cDalam = gambarDenahBersatu(petaD, 6, 12, -6, 3, 0.05, 0.05, 0.04, 0.04)
do
	local x, y
	x, y = cDalam(12,-6); pinPeta(petaD, "NodeGen4D", x, y, 0.11, 0.075, Color3.fromRGB(178, 126, 44), "⚡4", true)
	x, y = cDalam(12, 0); pinPeta(petaD, "NodeGen5D", x, y, 0.11, 0.075, Color3.fromRGB(178, 126, 44), "⚡5", true)
	x, y = cDalam(6,  3); pinPeta(petaD, "NodeGen6D", x, y, 0.11, 0.075, Color3.fromRGB(178, 126, 44), "⚡6", true)
	x, y = cDalam(12, 3); pinPeta(petaD, "NodeB03D", x, y, 0.155, 0.095, Color3.fromRGB(148, 56, 46), "🔒🔧 B-03")
end

-- Overlay kisi ventilasi saat bersembunyi di dalam Lemari Hitam / Lemari Teknisi (berada di guiIntip agar di bawah HUD Objektif & Tombol Keluar)
local overlayIntip = Instance.new("Frame", guiIntip)
overlayIntip.Name = "OverlayIntipLemari"
overlayIntip.Size = UDim2.fromScale(1, 1)
overlayIntip.BackgroundTransparency = 1
overlayIntip.Visible = false
overlayIntip.ZIndex = 2

local vigAtas = Instance.new("Frame", overlayIntip)
vigAtas.Size = UDim2.new(1, 0, 0.24, 0); vigAtas.Position = UDim2.fromScale(0, 0)
vigAtas.BackgroundColor3 = Color3.fromRGB(8, 9, 11); vigAtas.BorderSizePixel = 0; vigAtas.ZIndex = 2
local vigBawah = Instance.new("Frame", overlayIntip)
vigBawah.Size = UDim2.new(1, 0, 0.25, 0); vigBawah.Position = UDim2.fromScale(0, 0.75)
vigBawah.BackgroundColor3 = Color3.fromRGB(8, 9, 11); vigBawah.BorderSizePixel = 0; vigBawah.ZIndex = 2
local vigKiri = Instance.new("Frame", overlayIntip)
vigKiri.Size = UDim2.new(0.11, 0, 0.51, 0); vigKiri.Position = UDim2.fromScale(0, 0.24)
vigKiri.BackgroundColor3 = Color3.fromRGB(8, 9, 11); vigKiri.BorderSizePixel = 0; vigKiri.ZIndex = 2
local vigKanan = Instance.new("Frame", overlayIntip)
vigKanan.Size = UDim2.new(0.11, 0, 0.51, 0); vigKanan.Position = UDim2.fromScale(0.89, 0.24)
vigKanan.BackgroundColor3 = Color3.fromRGB(8, 9, 11); vigKanan.BorderSizePixel = 0; vigKanan.ZIndex = 2

for _, yScale in ipairs({ 0.39, 0.59 }) do
	local kisi = Instance.new("Frame", overlayIntip)
	kisi.Size = UDim2.new(0.78, 0, 0.022, 0); kisi.Position = UDim2.fromScale(0.11, yScale)
	kisi.BackgroundColor3 = Color3.fromRGB(10, 12, 14); kisi.BackgroundTransparency = 0.12
	kisi.BorderSizePixel = 0; kisi.ZIndex = 3
end

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "tahap1_buka_soket_kabel" then
		resetSoketUI()
		modalSoket.Visible = true
	elseif aksi == "tahap1_tutup_labirin_pulang" then
		if arg == true then
			infoMisiPD.Text = "Modul Relai diambil! Ikuti jalur pulang ke ★ Pintu Utama → Naik sumur ke ujung menara atas."
		end
	elseif aksi == "tahap1_status_peta_gen" and type(arg) == "table" then
		local aktif = tonumber(arg.aktif) or 0
		local relaiTerbuka = arg.relaiTerbuka == true
		local relaiDiambil = arg.relaiDiambil == true
		if type(arg.nyala) == "table" then
			for iG = 1, 6 do
				local nG = peta:FindFirstChild("NodeGen" .. iG)
				if nG then
					local sudah = (arg.nyala[iG] == true)
					nG.BackgroundColor3 = sudah and Color3.fromRGB(58, 154, 82) or Color3.fromRGB(178, 126, 44)
					local lblG = nG:FindFirstChildOfClass("TextLabel")
					if lblG then
						lblG.Text = sudah and ("✓" .. tostring(iG)) or ("⚡" .. tostring(iG))
					end
				end
			end
		end
		local nB03 = peta:FindFirstChild("NodeBengkelB03")
		local nB03D = petaD:FindFirstChild("NodeB03D")
		if relaiDiambil then
			infoMisiD.Text = "Modul Relai diambil! Ikuti lorong pulang ke ★ Masuk/Keluar → Naik sumur & pasang di ujung menara atas."
			infoMisiPD.Text = "Modul Relai diambil! Ikuti jalur pulang ke ★ Pintu Utama → Naik sumur ke ujung menara atas."
			if nB03 then nB03.BackgroundColor3 = Color3.fromRGB(58, 134, 72); local l = nB03:FindFirstChildOfClass("TextLabel"); if l then l.Text = "✓🔧\nB-03" end end
			if nB03D then nB03D.BackgroundColor3 = Color3.fromRGB(58, 134, 72); local l = nB03D:FindFirstChildOfClass("TextLabel"); if l then l.Text = "✓🔧 B-03" end end
		elseif relaiTerbuka then
			infoMisiD.Text = "6/6 Generator aktif — Bengkel B-03 terbuka! Ambil Modul Relai di 🔓🔧 B-03 untuk memperbaiki ujung menara atas."
			infoMisiPD.Text = "6/6 Generator aktif — Bengkel B-03 terbuka! Ambil Modul Relai di 🔓🔧 B-03 untuk ujung menara atas."
			if nB03 then nB03.BackgroundColor3 = Color3.fromRGB(204, 148, 32); local l = nB03:FindFirstChildOfClass("TextLabel"); if l then l.Text = "🔓🔧\nB-03" end end
			if nB03D then nB03D.BackgroundColor3 = Color3.fromRGB(204, 148, 32); local l = nB03D:FindFirstChildOfClass("TextLabel"); if l then l.Text = "🔓🔧 B-03" end end
		else
			infoMisiD.Text = string.format("Misi (%d/6): Nyalakan 6 Generator (⚡1–6) agar Bengkel B-03 terbuka → Ambil Modul Relai untuk ujung menara atas.", aktif)
			infoMisiPD.Text = string.format("Misi (%d/6): Nyalakan 6 Generator (⚡1–6) agar Bengkel B-03 terbuka → Ambil Modul Relai untuk ujung menara atas.", aktif)
			if nB03 then nB03.BackgroundColor3 = Color3.fromRGB(148, 56, 46); local l = nB03:FindFirstChildOfClass("TextLabel"); if l then l.Text = "🔒🔧\nB-03" end end
			if nB03D then nB03D.BackgroundColor3 = Color3.fromRGB(148, 56, 46); local l = nB03D:FindFirstChildOfClass("TextLabel"); if l then l.Text = "🔒🔧 B-03" end end
		end
	elseif aksi == "tahap1_buka_peta_sektor_dalam" then
		modalCatatan.Visible = false
		modalGembok.Visible = false; sedangCek = false
		modalDenah.Visible = false
		modalPetaDalam.Visible = true
	elseif aksi == "tahap1_soket_kabel_selesai" then
		modalSoket.Visible = false
	elseif aksi == "tahap1_sembunyi_masuk" and type(arg) == "table" then
		modalCatatan.Visible = false
		modalGembok.Visible = false; sedangCek = false
		modalDenah.Visible = false
		modalPetaDalam.Visible = false
		sedangSembunyi = true
		sembunyiBaseCF = (typeof(arg.lookCF) == "CFrame") and arg.lookCF or nil
		sembunyiTweenAktif = false
		if _G._AturSembunyiTasUI then _G._AturSembunyiTasUI("sembunyi_lemari", true) end
		if _G._ConnSembunyiDesc then _G._ConnSembunyiDesc:Disconnect(); _G._ConnSembunyiDesc = nil end
		_G._EfekSembunyiDisimpan = _G._EfekSembunyiDisimpan or {}
		local function sembunyikanSatuDesc(bp)
			if bp:IsA("BasePart") then
				bp.LocalTransparencyModifier = 1
			elseif bp:IsA("ParticleEmitter") or bp:IsA("Sparkles") or bp:IsA("Fire") or bp:IsA("Smoke") or bp:IsA("Beam") or bp:IsA("Trail") or bp:IsA("Light") then
				if _G._EfekSembunyiDisimpan[bp] == nil then
					_G._EfekSembunyiDisimpan[bp] = bp.Enabled
				end
				bp.Enabled = false
				if bp:IsA("ParticleEmitter") then
					pcall(function() bp:Clear() end)
				end
			end
		end
		local kar = Players.LocalPlayer.Character
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				sembunyikanSatuDesc(bp)
			end
			_G._ConnSembunyiDesc = kar.DescendantAdded:Connect(function(bp)
				if sedangSembunyi then
					sembunyikanSatuDesc(bp)
				end
			end)
		end
		local cam = workspace.CurrentCamera
		if cam and typeof(arg.lookCF) == "CFrame" then
			cam.CameraType = Enum.CameraType.Scriptable
			if typeof(arg.entryCF) == "CFrame" then
				cam.CFrame = arg.entryCF
				sembunyiTweenAktif = true
				local twMasuk = TweenService:Create(cam, TweenInfo.new(0.46, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = arg.lookCF,
					FieldOfView = 64,
				})
				twMasuk.Completed:Connect(function()
					sembunyiTweenAktif = false
				end)
				twMasuk:Play()
			else
				cam.CFrame = arg.lookCF
				cam.FieldOfView = 64
			end
		end
		task.delay(arg.spot == "lemari" and 0.56 or 0.25, function()
			if sedangSembunyi then
				overlayIntip.Visible = (arg.spot == "lemari")
				btnKeluarSembunyi.Text = arg.label or "Keluar [E]"
				btnKeluarSembunyi.Visible = true
			end
		end)
	elseif aksi == "tahap1_sembunyi_keluar" or aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		overlayIntip.Visible = false
		btnKeluarSembunyi.Visible = false
		if sedangSembunyi then
			sedangSembunyi = false
			sembunyiBaseCF = nil
			sembunyiTweenAktif = false
			local kar = Players.LocalPlayer.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local cam = workspace.CurrentCamera
			local selesaiKeluar = function()
				if _G._AturSembunyiTasUI then _G._AturSembunyiTasUI("sembunyi_lemari", false) end
				if _G._ConnSembunyiDesc then _G._ConnSembunyiDesc:Disconnect(); _G._ConnSembunyiDesc = nil end
				if type(_G._EfekSembunyiDisimpan) == "table" then
					for ef, wasOn in pairs(_G._EfekSembunyiDisimpan) do
						if ef and ef.Parent then
							pcall(function() ef.Enabled = wasOn end)
						end
					end
					table.clear(_G._EfekSembunyiDisimpan)
				end
				if kar then
					for _, bp in ipairs(kar:GetDescendants()) do
						if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
					end
				end
				if cam then
					cam.FieldOfView = 70
					cam.CameraType = Enum.CameraType.Custom
					if hum then cam.CameraSubject = hum end
				end
			end
			if aksi == "tahap1_sembunyi_keluar" and type(arg) == "table" and typeof(arg.exitCF) == "CFrame" and cam then
				local tw = TweenService:Create(cam, TweenInfo.new(0.36, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					CFrame = arg.exitCF,
					FieldOfView = 70,
				})
				tw.Completed:Connect(selesaiKeluar)
				tw:Play()
			else
				selesaiKeluar()
			end
		else
			pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true) end)
		end
		if aksi ~= "tahap1_sembunyi_keluar" then
			modalSoket.Visible = false
			modalPetaDalam.Visible = false
			if leg2 then
				leg2.BackgroundColor3 = Color3.fromRGB(208, 194, 162)
				leg2.Text = LEG_DALAM_ASLI
			end
		end
	end
end)

-- 7. UI PERBAIKAN & SKILL CHECK GENERATOR (Lingkaran Melengkung Rapi & Halus)
local genAktif = nil
local skillCheckAktif = false
local skillCheckMulai = 0
local skillZoneStart = 180 -- derajat (awal zona Putih)
local skillGreatEnd = 196  -- derajat (akhir zona Putih / awal zona Kuning)
local skillZoneEnd = 242   -- derajat (akhir zona Kuning)
local DURASI_PUTARAN_SC = 1.38 -- detik per 360 derajat (lebih cepat dan menantang)
local connSkill = nil

local framePerbaikan = Instance.new("Frame", gui)
framePerbaikan.Name = "BarPerbaikanGenerator"
framePerbaikan.AnchorPoint = Vector2.new(0.5, 1); framePerbaikan.Position = UDim2.new(0.5, 0, 1, -104)
framePerbaikan.Size = UDim2.fromOffset(320, 32); framePerbaikan.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
framePerbaikan.BorderSizePixel = 0; framePerbaikan.Visible = false; framePerbaikan.ZIndex = 74
Instance.new("UICorner", framePerbaikan).CornerRadius = UDim.new(0, 8)
local stPB = Instance.new("UIStroke", framePerbaikan); stPB.Color = Color3.fromRGB(205, 76, 32); stPB.Thickness = 1.8

local fillPerbaikan = Instance.new("Frame", framePerbaikan)
fillPerbaikan.Size = UDim2.fromScale(0, 1); fillPerbaikan.BackgroundColor3 = Color3.fromRGB(224, 152, 54)
fillPerbaikan.BorderSizePixel = 0; fillPerbaikan.ZIndex = 75
Instance.new("UICorner", fillPerbaikan).CornerRadius = UDim.new(0, 7)

local lblPerbaikan = Instance.new("TextLabel", framePerbaikan)
lblPerbaikan.Size = UDim2.fromScale(1, 1); lblPerbaikan.BackgroundTransparency = 1
lblPerbaikan.Font = Enum.Font.GothamBold; lblPerbaikan.TextSize = 14; lblPerbaikan.TextColor3 = Color3.fromRGB(252, 250, 245)
lblPerbaikan.TextStrokeTransparency = 0.45
lblPerbaikan.Text = "PERBAIKAN · 0%"; lblPerbaikan.ZIndex = 76

local btnBerhentiGen = Instance.new("TextButton", gui)
btnBerhentiGen.Name = "TombolBerhentiGen"
btnBerhentiGen.AnchorPoint = Vector2.new(0.5, 1); btnBerhentiGen.Position = UDim2.new(0.5, 0, 1, -68)
btnBerhentiGen.Size = UDim2.fromOffset(164, 28); btnBerhentiGen.BackgroundColor3 = Color3.fromRGB(36, 40, 48)
btnBerhentiGen.Font = Enum.Font.GothamBold; btnBerhentiGen.TextSize = 12; btnBerhentiGen.TextColor3 = Color3.fromRGB(240, 240, 240)
btnBerhentiGen.Text = "Berhenti [F]"; btnBerhentiGen.Visible = false; btnBerhentiGen.ZIndex = 76
Instance.new("UICorner", btnBerhentiGen).CornerRadius = UDim.new(0, 7)
local stBtnStop = Instance.new("UIStroke", btnBerhentiGen); stBtnStop.Color = Color3.fromRGB(110, 118, 130); stBtnStop.Thickness = 1

-- Lingkaran Skill Check Bulat Minimalis (Cincin Abu Bersih + Busur Kuning/Putih + Jarum Merah + Tombol KLIK & Spasi)
local DIAL_SIZE = 176
local RING_RADIUS = 74
local RING_THICK = 10

local btnTapLayarSC = Instance.new("TextButton", gui)
btnTapLayarSC.Name = "TapLayarSkillCheck"
btnTapLayarSC.Size = UDim2.fromScale(1, 1)
btnTapLayarSC.Position = UDim2.fromScale(0, 0)
btnTapLayarSC.BackgroundTransparency = 1
btnTapLayarSC.Text = ""
btnTapLayarSC.AutoButtonColor = false
btnTapLayarSC.Visible = false
btnTapLayarSC.ZIndex = 72

local skillFrame = Instance.new("TextButton", gui)
skillFrame.Name = "SkillCheckDial"
skillFrame.AnchorPoint = Vector2.new(0.5, 0.5); skillFrame.Position = UDim2.fromScale(0.5, 0.34)
skillFrame.Size = UDim2.fromOffset(DIAL_SIZE, DIAL_SIZE)
skillFrame.BackgroundTransparency = 1; skillFrame.Text = ""; skillFrame.AutoButtonColor = false
skillFrame.Visible = false; skillFrame.ZIndex = 78

-- Jalur cincin gelap bersih tanpa kotak/lingkaran luar tambahan
local ringTrack = Instance.new("Frame", skillFrame)
ringTrack.Name = "RingTrack"
ringTrack.AnchorPoint = Vector2.new(0.5, 0.5); ringTrack.Position = UDim2.fromScale(0.5, 0.5)
ringTrack.Size = UDim2.fromOffset(RING_RADIUS * 2, RING_RADIUS * 2)
ringTrack.BackgroundTransparency = 1; ringTrack.ZIndex = 79
Instance.new("UICorner", ringTrack).CornerRadius = UDim.new(1, 0)
local stTrack = Instance.new("UIStroke", ringTrack)
stTrack.Color = Color3.fromRGB(62, 64, 70); stTrack.Thickness = RING_THICK

-- Wadah busur melengkung (segmen rapat setiap 0.8° agar benar-benar mulus mengikuti cincin)
local zonaMarker = Instance.new("Frame", skillFrame)
zonaMarker.Name = "ZonaArcRoot"
zonaMarker.AnchorPoint = Vector2.new(0.5, 0.5); zonaMarker.Position = UDim2.fromScale(0.5, 0.5)
zonaMarker.Size = UDim2.fromOffset(DIAL_SIZE, DIAL_SIZE); zonaMarker.BackgroundTransparency = 1; zonaMarker.Rotation = 0; zonaMarker.ZIndex = 80

local function bangunBusurMelengkung(mulaiDeg, akhirDeg, warna, zIdx)
	local cx, cy = DIAL_SIZE * 0.5, DIAL_SIZE * 0.5
	local step = 0.8
	local deg = mulaiDeg
	while deg <= akhirDeg do
		local rad = math.rad(deg)
		local seg = Instance.new("Frame", zonaMarker)
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.Position = UDim2.fromOffset(cx + RING_RADIUS * math.sin(rad), cy - RING_RADIUS * math.cos(rad))
		seg.Size = UDim2.fromOffset(3.5, RING_THICK)
		seg.Rotation = deg
		seg.BackgroundColor3 = warna
		seg.BorderSizePixel = 0
		seg.ZIndex = zIdx
		deg += step
	end
	for _, endDeg in ipairs({ mulaiDeg, akhirDeg }) do
		local rad = math.rad(endDeg)
		local cap = Instance.new("Frame", zonaMarker)
		cap.AnchorPoint = Vector2.new(0.5, 0.5)
		cap.Position = UDim2.fromOffset(cx + RING_RADIUS * math.sin(rad), cy - RING_RADIUS * math.cos(rad))
		cap.Size = UDim2.fromOffset(RING_THICK, RING_THICK)
		cap.BackgroundColor3 = warna
		cap.BorderSizePixel = 0
		cap.ZIndex = zIdx
		Instance.new("UICorner", cap).CornerRadius = UDim.new(1, 0)
	end
end

-- Busur relasi lokal [0° .. 54°]: [0°..14°] = PUTIH (Sempurna +12%), [14°..54°] = KUNING (Tepat +5%)
local GREAT_SPAN_DEG = 14
local TOTAL_ZONE_DEG = 54
bangunBusurMelengkung(GREAT_SPAN_DEG, TOTAL_ZONE_DEG, Color3.fromRGB(252, 214, 62), 80)
bangunBusurMelengkung(0, GREAT_SPAN_DEG, Color3.fromRGB(255, 255, 255), 85)

-- Jarum merah beroutline putih tipis yang memancar dari tengah ikon spasi tepat menyentuh cincin
local jarumPivot = Instance.new("Frame", skillFrame)
jarumPivot.Name = "JarumPivot"
jarumPivot.AnchorPoint = Vector2.new(0.5, 0.5); jarumPivot.Position = UDim2.fromScale(0.5, 0.5)
jarumPivot.Size = UDim2.fromOffset(DIAL_SIZE, DIAL_SIZE); jarumPivot.BackgroundTransparency = 1; jarumPivot.ZIndex = 82
local jarum = Instance.new("Frame", jarumPivot)
jarum.Name = "Jarum"
jarum.AnchorPoint = Vector2.new(0.5, 1); jarum.Position = UDim2.fromOffset(DIAL_SIZE * 0.5, DIAL_SIZE * 0.5)
jarum.Size = UDim2.fromOffset(4, RING_RADIUS); jarum.BackgroundColor3 = Color3.fromRGB(240, 62, 62); jarum.BorderSizePixel = 0; jarum.ZIndex = 83
Instance.new("UICorner", jarum).CornerRadius = UDim.new(1, 0)
local stJarum = Instance.new("UIStroke", jarum); stJarum.Color = Color3.fromRGB(255, 255, 255); stJarum.Thickness = 1.4

-- Ikon tengah: Tulisan "KLIK" di atas kotak tombol Spasi [ ⊔ ] menutupi pangkal jarum
local wadahTengahSC = Instance.new("Frame", skillFrame)
wadahTengahSC.Name = "WadahTengah"
wadahTengahSC.AnchorPoint = Vector2.new(0.5, 0.5); wadahTengahSC.Position = UDim2.fromScale(0.5, 0.5)
wadahTengahSC.Size = UDim2.fromOffset(96, 62); wadahTengahSC.BackgroundTransparency = 1; wadahTengahSC.ZIndex = 88

local lblSC = Instance.new("TextLabel", wadahTengahSC)
lblSC.Name = "LabelKlik"
lblSC.AnchorPoint = Vector2.new(0.5, 0); lblSC.Position = UDim2.new(0.5, 0, 0, 0)
lblSC.Size = UDim2.fromOffset(96, 24)
lblSC.BackgroundTransparency = 1; lblSC.Font = Enum.Font.GothamBlack; lblSC.TextSize = 20
lblSC.TextColor3 = Color3.fromRGB(255, 255, 255); lblSC.TextStrokeColor3 = Color3.fromRGB(8, 10, 14); lblSC.TextStrokeTransparency = 0.25
lblSC.Text = "KLIK"; lblSC.ZIndex = 89

local keycapSpasi = Instance.new("Frame", wadahTengahSC)
keycapSpasi.Name = "KeycapSpasi"
keycapSpasi.AnchorPoint = Vector2.new(0.5, 0); keycapSpasi.Position = UDim2.new(0.5, 0, 0, 29)
keycapSpasi.Size = UDim2.fromOffset(66, 25); keycapSpasi.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
keycapSpasi.BackgroundTransparency = 0.04; keycapSpasi.BorderSizePixel = 0; keycapSpasi.ZIndex = 89
Instance.new("UICorner", keycapSpasi).CornerRadius = UDim.new(0, 5)
local stKeycap = Instance.new("UIStroke", keycapSpasi)
stKeycap.Color = Color3.fromRGB(244, 245, 248); stKeycap.Thickness = 2

-- Simbol bar spasi [ ⊔ ] di tengah keycap
local ikonSpasiBawah = Instance.new("Frame", keycapSpasi)
ikonSpasiBawah.AnchorPoint = Vector2.new(0.5, 1); ikonSpasiBawah.Position = UDim2.new(0.5, 0, 1, -6)
ikonSpasiBawah.Size = UDim2.fromOffset(38, 2); ikonSpasiBawah.BackgroundColor3 = Color3.fromRGB(238, 240, 244)
ikonSpasiBawah.BorderSizePixel = 0; ikonSpasiBawah.ZIndex = 90
for _, side in ipairs({ -18, 18 }) do
	local tick = Instance.new("Frame", keycapSpasi)
	tick.AnchorPoint = Vector2.new(0.5, 1); tick.Position = UDim2.new(0.5, side, 1, -6)
	tick.Size = UDim2.fromOffset(2, 6); tick.BackgroundColor3 = Color3.fromRGB(238, 240, 244)
	tick.BorderSizePixel = 0; tick.ZIndex = 90
end

local lblHasilSC = Instance.new("TextLabel", gui)
lblHasilSC.Name = "FeedbackSkillCheck"
lblHasilSC.AnchorPoint = Vector2.new(0.5, 0.5); lblHasilSC.Position = UDim2.fromScale(0.5, 0.14)
lblHasilSC.Size = UDim2.fromOffset(260, 34); lblHasilSC.BackgroundTransparency = 1
lblHasilSC.Font = Enum.Font.GothamBlack; lblHasilSC.TextSize = 19; lblHasilSC.TextStrokeTransparency = 0.25
lblHasilSC.Text = ""; lblHasilSC.Visible = false; lblHasilSC.ZIndex = 92
local hasilSeq = 0
local function tampilkanHasilSC(teks, col)
	hasilSeq += 1
	local cur = hasilSeq
	lblHasilSC.Text = teks
	lblHasilSC.TextColor3 = col
	lblHasilSC.Visible = true
	task.delay(1.1, function()
		if hasilSeq == cur then lblHasilSC.Visible = false end
	end)
end

local function selesaikanSkillCheck(hasil)
	if not skillCheckAktif then return end
	skillCheckAktif = false
	skillFrame.Visible = false
	btnTapLayarSC.Visible = false
	if connSkill then connSkill:Disconnect(); connSkill = nil end
	if hasil == "great" then
		tampilkanHasilSC("SEMPURNA! +12%", Color3.fromRGB(255, 255, 255))
	elseif hasil == "good" then
		tampilkanHasilSC("TEPAT! +5%", Color3.fromRGB(252, 224, 94))
	else
		tampilkanHasilSC("MELESET! KORSLET 0%", Color3.fromRGB(255, 88, 76))
	end
	if genAktif then
		remoteCerita:FireServer("hasil_skillcheck_gen", { gen = genAktif, hasil = hasil })
	end
end

local function tekanSkillCheck()
	if not skillCheckAktif then return end
	local deg = jarumPivot.Rotation
	-- Toleransi tipis ±1.5° agar klik di tepi busur terasa adil dan menantang
	if deg >= (skillZoneStart - 1.5) and deg <= (skillGreatEnd + 1.0) then
		selesaikanSkillCheck("great")
	elseif deg > (skillGreatEnd + 1.0) and deg <= (skillZoneEnd + 1.5) then
		selesaikanSkillCheck("good")
	else
		selesaikanSkillCheck("miss")
	end
end

local function tanganiInputTap(inp)
	if not skillCheckAktif then return end
	if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
		tekanSkillCheck()
	end
end

btnTapLayarSC.InputBegan:Connect(tanganiInputTap)
btnTapLayarSC.Activated:Connect(tekanSkillCheck)
skillFrame.InputBegan:Connect(tanganiInputTap)
skillFrame.Activated:Connect(tekanSkillCheck)
btnBerhentiGen.Activated:Connect(function()
	if genAktif then remoteCerita:FireServer("berhenti_perbaiki_gen") end
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if skillCheckAktif and (inp.KeyCode == Enum.KeyCode.Space or inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
		tekanSkillCheck()
	elseif genAktif and (inp.KeyCode == Enum.KeyCode.F or inp.KeyCode == Enum.KeyCode.Escape) then
		remoteCerita:FireServer("berhenti_perbaiki_gen")
	end
end)

local function mulaiLoopSkillCheck()
	task.spawn(function()
		while genAktif do
			task.wait(2.1 + math.random() * 0.9)
			if not genAktif or skillCheckAktif then break end
			-- Bunyi peringatan sebelum jarum berputar
			mainkanSfx("rbxassetid://9119713951", 0.52, 1.65, false)
			task.wait(0.42)
			if not genAktif then break end

			local startDeg = math.random(95, 260)
			zonaMarker.Rotation = startDeg
			skillZoneStart = startDeg
			skillGreatEnd = startDeg + GREAT_SPAN_DEG
			skillZoneEnd = startDeg + TOTAL_ZONE_DEG
			skillCheckAktif = true
			jarumPivot.Rotation = 0
			btnTapLayarSC.Visible = true
			skillFrame.Visible = true
			skillCheckMulai = os.clock()

			if connSkill then connSkill:Disconnect() end
			connSkill = RunService.RenderStepped:Connect(function()
				if not skillCheckAktif or not genAktif then
					if connSkill then connSkill:Disconnect(); connSkill = nil end
					skillFrame.Visible = false
					btnTapLayarSC.Visible = false
					return
				end
				local deg = ((os.clock() - skillCheckMulai) / DURASI_PUTARAN_SC) * 360
				if deg >= 360 then
					selesaikanSkillCheck("miss")
				else
					jarumPivot.Rotation = deg
				end
			end)
		end
	end)
end

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "tahap1_gen_mulai" and type(arg) == "table" then
		genAktif = arg.gen
		local p = math.clamp(arg.progres or 0, 0, 100)
		fillPerbaikan.Size = UDim2.fromScale(p / 100, 1)
		lblPerbaikan.Text = string.format("PERBAIKAN GEN %d · %d%%", genAktif, math.floor(p))
		framePerbaikan.Visible = true
		btnBerhentiGen.Visible = true
		mulaiLoopSkillCheck()
	elseif aksi == "tahap1_gen_progres" and type(arg) == "table" then
		if genAktif == arg.gen then
			local p = math.clamp(arg.progres or 0, 0, 100)
			fillPerbaikan.Size = UDim2.fromScale(p / 100, 1)
			lblPerbaikan.Text = string.format("PERBAIKAN GEN %d · %d%%", genAktif, math.floor(p))
		end
	elseif aksi == "tahap1_gen_ledakan" and type(arg) == "table" then
		genAktif = nil
		skillCheckAktif = false
		if connSkill then connSkill:Disconnect(); connSkill = nil end
		framePerbaikan.Visible = false
		btnBerhentiGen.Visible = false
		skillFrame.Visible = false
		btnTapLayarSC.Visible = false
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if hrp and hum and hum.Health > 0 then
			local pushDir = -hrp.CFrame.LookVector
			if typeof(arg.origin) == "Vector3" then
				local away = Vector3.new(hrp.Position.X - arg.origin.X, 0, hrp.Position.Z - arg.origin.Z)
				if away.Magnitude > 0.08 then
					pushDir = away.Unit
				end
			else
				pushDir = Vector3.new(pushDir.X, 0, pushDir.Z)
				if pushDir.Magnitude > 0.01 then pushDir = pushDir.Unit else pushDir = Vector3.new(0, 0, 1) end
			end
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.JumpHeight = 7.2
			hum.PlatformStand = true
			hrp.AssemblyLinearVelocity = pushDir * 18 + Vector3.new(0, 11.5, 0)
			task.delay(0.28, function()
				if hum and hum.Parent then
					hum.PlatformStand = false
				end
				if hrp and hrp.Parent then
					hrp.AssemblyLinearVelocity = Vector3.new(
						hrp.AssemblyLinearVelocity.X * 0.28,
						hrp.AssemblyLinearVelocity.Y,
						hrp.AssemblyLinearVelocity.Z * 0.28
					)
				end
			end)
		end
	elseif aksi == "tahap1_gen_berhenti" or aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		genAktif = nil
		skillCheckAktif = false
		if connSkill then connSkill:Disconnect(); connSkill = nil end
		framePerbaikan.Visible = false
		btnBerhentiGen.Visible = false
		skillFrame.Visible = false
		btnTapLayarSC.Visible = false
	elseif aksi == "tahap1_dapat_denah" then
		tampilkanToast("Denah Labirin masuk ke tas! Klik Tool DenahLabirin atau tekan [M] kapan saja.")
	end
end)

-- 8. BAWA PETA KE MANA SAJA (Tool DenahLabirin & Tombol M)
local function hubungkanToolDenah(inst)
	if inst and inst:IsA("Tool") and inst.Name == "DenahLabirin" and not inst:GetAttribute("_TerhubungDenah") then
		inst:SetAttribute("_TerhubungDenah", true)
		inst.Activated:Connect(function()
			modalDenah.Visible = not modalDenah.Visible
		end)
	end
end

local function cekTutupModalDenahJikaHilang()
	if not modalDenah.Visible then return end
	local bpNow = pemain:FindFirstChildOfClass("Backpack")
	local karNow = pemain.Character
	local masihAda = (bpNow and bpNow:FindFirstChild("DenahLabirin")) or (karNow and karNow:FindFirstChild("DenahLabirin"))
	if not masihAda then
		modalDenah.Visible = false
	end
end

local function pantauTasDenah(kar)
	if kar then
		for _, ch in ipairs(kar:GetChildren()) do hubungkanToolDenah(ch) end
		kar.ChildAdded:Connect(hubungkanToolDenah)
		kar.ChildRemoved:Connect(function(ch)
			if ch and ch.Name == "DenahLabirin" then
				task.defer(cekTutupModalDenahJikaHilang)
			end
		end)
	end
end

local function pantauBackpackDenah(bpObj)
	if not (bpObj and bpObj:IsA("Backpack")) then return end
	for _, ch in ipairs(bpObj:GetChildren()) do hubungkanToolDenah(ch) end
	bpObj.ChildAdded:Connect(hubungkanToolDenah)
	bpObj.ChildRemoved:Connect(function(ch)
		if ch and ch.Name == "DenahLabirin" then
			task.defer(cekTutupModalDenahJikaHilang)
		end
	end)
end
local bpAwal = pemain:FindFirstChildOfClass("Backpack") or pemain:WaitForChild("Backpack", 10)
if bpAwal then pantauBackpackDenah(bpAwal) end
pemain.ChildAdded:Connect(function(ch)
	if ch:IsA("Backpack") then pantauBackpackDenah(ch) end
end)
if pemain.Character then pantauTasDenah(pemain.Character) end
pemain.CharacterAdded:Connect(pantauTasDenah)

UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and modalGembok.Visible and not sedangCek and inp.KeyCode == Enum.KeyCode.Backspace then
		if #kodeMasuk > 0 then
			mainkanSfx("rbxassetid://9119713951", 0.35, 1.15, false)
			kodeMasuk = string.sub(kodeMasuk, 1, #kodeMasuk - 1)
			statusG.Text = "Masukkan 3 angka sesuai urutan pipa"; statusG.TextColor3 = Color3.fromRGB(186, 194, 202)
			perbaruiLayarG()
		end
		return
	end
	if not gp and inp.KeyCode == Enum.KeyCode.M then
		local bpNow = pemain:FindFirstChildOfClass("Backpack")
		local punya = (bpNow and bpNow:FindFirstChild("DenahLabirin")) or (pemain.Character and pemain.Character:FindFirstChild("DenahLabirin"))
		if punya then
			modalDenah.Visible = not modalDenah.Visible
		end
	end
end)

-- 9. ANIMASI ARUS AIR SALURAN TENGAH AULA + EFEK TERPELESET GENANGAN AIR
local Debris = game:GetService("Debris")
local cacheFolderArus = nil
local cacheFolderCurah = nil
local cacheFolderRiakKolam = nil
local cacheLantaiAula = nil
local cacheGenanganLicin = {}
local nextScanArusAt = 0
local lastCeburAt = 0
local sedangTerpeleset = false
local lastTerpelesetAt = 0

local function picuTerpelesetGenangan(kar, hum, hrp)
	if sedangTerpeleset then return end
	sedangTerpeleset = true
	lastTerpelesetAt = os.clock()

	-- Arah meluncur mengikuti arah gerak karakter (atau hadap karakter)
	local velH = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
	local arahLuncur = velH.Magnitude > 1.5 and velH.Unit or Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if arahLuncur.Magnitude < 0.05 then arahLuncur = Vector3.new(0, 0, 1) end
	arahLuncur = arahLuncur.Unit

	-- Efek suara cipratan air + jatuh licin
	mainkanSfx("rbxassetid://9119713951", 0.58, 0.78, false)
	task.delay(0.14, function()
		mainkanSfx("rbxassetid://9119713951", 0.45, 0.52, false)
	end)

	-- Partikel cipratan air di kaki
	local splashPart = Instance.new("Part")
	splashPart.Name = "CipratanTerpeleset"
	splashPart.Size = Vector3.new(0.4, 0.4, 0.4)
	splashPart.Anchored = true
	splashPart.CanCollide = false
	splashPart.Transparency = 1
	splashPart.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.2, 0))
	splashPart.Parent = workspace
	local pe = Instance.new("ParticleEmitter", splashPart)
	pe.Color = ColorSequence.new(Color3.fromRGB(178, 218, 224), Color3.fromRGB(224, 244, 248))
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.08) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.32, 0.62)
	pe.Speed = NumberRange.new(7, 14)
	pe.SpreadAngle = Vector2.new(75, 75)
	pe.Acceleration = Vector3.new(0, -34, 0)
	pe.Rate = 0
	pe:Emit(28)
	Debris:AddItem(splashPart, 1.1)

	-- Fisika terpeleset seru (kaki terangkat + tubuh tergelincir jatuh ke belakang)
	pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true) end)
	hum.PlatformStand = true
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.FallingDown) end)
	hrp.AssemblyLinearVelocity = arahLuncur * 18.5 + Vector3.new(0, 10.5, 0)
	local sumbuPutar = hrp.CFrame.RightVector
	hrp.AssemblyAngularVelocity = sumbuPutar * 9.5 + Vector3.new(0, (math.random() < 0.5 and -2.6 or 2.6), 0)


	-- Guncangan singkat kamera biar terasa keplesetnya
	task.spawn(function()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local t0 = os.clock()
		local arahTilt = (math.random() < 0.5) and 1 or -1
		while os.clock() - t0 < 0.38 do
			local u = (os.clock() - t0) / 0.38
			local amp = math.sin(u * math.pi) * math.rad(9.5) * arahTilt
			if cam.CameraType == Enum.CameraType.Custom then
				cam.CFrame = cam.CFrame * CFrame.Angles(math.rad(-2.5 * math.sin(u * math.pi)), 0, amp)
			end
			RunService.RenderStepped:Wait()
		end
	end)

	-- Bangun kembali otomatis dengan mulus setelah 1.35 detik
	task.delay(1.35, function()
		if hum and hum.Parent and hum.Health > 0 then
			if hrp and hrp.Parent then
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
			hum.PlatformStand = false
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
		end
		sedangTerpeleset = false
	end)
end

local function aturDoronganArusKarakter(hrp, aktif, targetVZ)
	if not hrp then return end
	local att = hrp:FindFirstChild("_AttArusAir")
	local lv = hrp:FindFirstChild("_DoronganArusLV")
	if aktif then
		local vz = tonumber(targetVZ) or -15.5
		if not att then
			att = Instance.new("Attachment")
			att.Name = "_AttArusAir"
			att.Parent = hrp
		end
		if not lv then
			lv = Instance.new("LinearVelocity")
			lv.Name = "_DoronganArusLV"
			lv.Attachment0 = att
			lv.RelativeTo = Enum.ActuatorRelativeTo.World
			lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
			lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			lv.MaxAxesForce = Vector3.new(0, 0, 18000)
			lv.VectorVelocity = Vector3.new(0, 0, vz)
			lv.Parent = hrp
			if os.clock() - lastCeburAt > 1.2 then
				lastCeburAt = os.clock()
				mainkanSfx("rbxassetid://9119713951", 0.35, 0.72, false)
			end
		else
			lv.VectorVelocity = Vector3.new(0, 0, vz)
		end
	else
		if lv then lv:Destroy() end
		if att then att:Destroy() end
	end
end

local function kunciAntiJatuhHumanoid(kar)
	if not kar then return end
	local hum = kar:FindFirstChildOfClass("Humanoid") or kar:WaitForChild("Humanoid", 5)
	if hum and not sedangTerpeleset then
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		end)
	end
end
if pemain.Character then
	task.spawn(kunciAntiJatuhHumanoid, pemain.Character)
end
pemain.CharacterAdded:Connect(function(karBaru)
	sedangTerpeleset = false
	task.spawn(kunciAntiJatuhHumanoid, karBaru)
end)

RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	local kar = pemain.Character
	local humLoop = kar and kar:FindFirstChildOfClass("Humanoid")
	if humLoop and not sedangTerpeleset then
		if humLoop:GetStateEnabled(Enum.HumanoidStateType.FallingDown) then
			pcall(function() humLoop:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
		end
		if humLoop:GetStateEnabled(Enum.HumanoidStateType.Ragdoll) then
			pcall(function() humLoop:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end)
		end
	end
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp or hrp.Position.Y > 2 then
		aturDoronganArusKarakter(hrp, false)
		return
	end

	if (not cacheFolderArus or not cacheFolderArus.Parent) and now >= nextScanArusAt then
		nextScanArusAt = now + 1.5
		cacheFolderArus = nil
		cacheFolderCurah = nil
		cacheFolderRiakKolam = nil
		cacheLantaiAula = nil
		cacheGenanganLicin = {}
		for _, inst in ipairs(workspace:GetDescendants()) do
			if inst.Name == "ArusMengalirUtara" and inst:IsA("Folder") then
				local selokanMdl = inst.Parent
				local aulaMdl = selokanMdl and selokanMdl.Parent
				local lAula = aulaMdl and aulaMdl:FindFirstChild("LantaiAula")
				if lAula and (hrp.Position - lAula.Position).Magnitude < 215 then
					cacheFolderArus = inst
					cacheFolderCurah = selokanMdl:FindFirstChild("AnimasiCurahanPipa")
					cacheFolderRiakKolam = selokanMdl:FindFirstChild("RiakKolamJatuh")
					cacheLantaiAula = lAula
					local rbtRoot = aulaMdl.Parent or aulaMdl
					for _, gPart in ipairs(rbtRoot:GetDescendants()) do
						-- Hanya genangan bulat di bawah cucuran pipa aula (TIDAK termasuk area depan Ruang Arsip / Ruang Pompa)
						if gPart:IsA("BasePart") and (
							gPart.Name == "KolamJatuhAula_1"
							or gPart.Name == "KolamJatuhAula_2"
						) then
							table.insert(cacheGenanganLicin, gPart)
						end
					end
					break
				end
			end
		end
	end

	if cacheFolderArus and cacheFolderArus.Parent and cacheLantaiAula and cacheLantaiAula.Parent then
		local o = cacheLantaiAula.Position
		if (hrp.Position - o).Magnitude > 220 then
			aturDoronganArusKarakter(hrp, false)
			return
		end

		-- Dorong karakter mengikuti arus air (-Z menuju gorong-gorong utara) jika turun ke dalam saluran air!
		-- Khusus di ujung aliran air (muara utara: relP.Z <= -28.0), saat pemain LARI (WalkSpeed > 13.5) arus bisa dilawan agar tidak tersangkut di jeruji ujung.
		local relP = hrp.Position - o
		local dalamKanal = (not sedangSembunyi)
			and (pemain:GetAttribute("SprintTakTerbatas") ~= true)
			and (not hrp.Anchored)
			and math.abs(relP.X) < 5.05
			and relP.Z >= -50.0 and relP.Z <= 162.5
			and relP.Y < 4.45
		local targetVZ = -15.5
		if dalamKanal and relP.Z <= -28.0 then
			local humArus = kar:FindFirstChildOfClass("Humanoid")
			local sedangLariArus = (humArus ~= nil and humArus.WalkSpeed > 13.5)
			local moveDir = humArus and humArus.MoveDirection or Vector3.zero
			if sedangLariArus and moveDir.Z > 0.12 then
				-- Melawan arus saat sprint di ujung kanal (terasa berat tapi pasti bisa maju & keluar lewat celah pagar/jembatan!)
				targetVZ = math.max(5.5, (moveDir.Z * humArus.WalkSpeed) - 8.5)
			elseif sedangLariArus and math.abs(moveDir.X) > 0.35 and moveDir.Z >= -0.15 then
				-- Sedang sprint menyerong ke pinggir untuk melompat naik di ujung kanal
				targetVZ = -3.5
			else
				-- Jalan biasa atau diam di ujung aliran tetap terseret arus ke belakang
				targetVZ = -11.5
			end
		end
		aturDoronganArusKarakter(hrp, dalamKanal, targetVZ)

		-- Cek apakah pemain menginjak genangan air licin di lantai -> terpeleset/jatuh!
		if not sedangTerpeleset and not sedangSembunyi and not genAktif and not hrp.Anchored and (now - lastTerpelesetAt) >= 3.4 then
			local hum = kar:FindFirstChildOfClass("Humanoid")
			local speedH = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
			if hum and hum.Health > 0 and not hum.PlatformStand and speedH > 2.2 then
				for _, gPart in ipairs(cacheGenanganLicin) do
					if gPart and gPart.Parent then
						local gp = gPart.Position
						local gs = gPart.Size
						local dx = math.abs(hrp.Position.X - gp.X)
						local dz = math.abs(hrp.Position.Z - gp.Z)
						local dy = hrp.Position.Y - gp.Y
						if dx <= (gs.X * 0.46) and dz <= (gs.Z * 0.46) and dy >= -1.0 and dy <= 4.6 then
							picuTerpelesetGenangan(kar, hum, hrp)
							break
						end
					end
				end
			end
		end
		for _, p in ipairs(cacheFolderArus:GetChildren()) do
			if p:IsA("BasePart") then
				local spd = p:GetAttribute("KecepatanArus") or 6.5
				local xRel = p:GetAttribute("XRel") or 0
				local zRel = (p.Position.Z - o.Z) - spd * dt
				if zRel < -50.2 then
					zRel = 161.0
				end
				p.Position = Vector3.new(o.X + xRel + math.sin(now * 2.1 + zRel * 0.18) * 0.16, o.Y + 1.25, o.Z + zRel)
			end
		end

		-- Animasi 60 FPS pita air jatuh parabolik dari mulut pipa atas ke permukaan selokan!
		if cacheFolderCurah and cacheFolderCurah.Parent then
			for _, dp in ipairs(cacheFolderCurah:GetChildren()) do
				if dp:IsA("BasePart") then
					local sx = dp:GetAttribute("StartX") or 0
					local sy = dp:GetAttribute("StartY") or 9.75
					local sz = dp:GetAttribute("StartZ") or 0
					local ex = dp:GetAttribute("EndX") or 0
					local ey = dp:GetAttribute("EndY") or 1.22
					local ph = dp:GetAttribute("Phase") or 0
					local sm = dp:GetAttribute("SpeedMul") or 1.65

					local u = (now * sm + ph) % 1
					-- Gerak parabolik: keluar mendatar dari mulut pipa lalu jatuh makin cepat karena gravitasi (u^2)
					local xCur = sx + (ex - sx) * (u ^ 0.82)
					local yCur = sy + (ey - sy) * (u * u)
					-- Vektor kecepatan sesaat (turunan terhadap u) agar kemiringan pita air selalu sejajar arah jatuh!
					local vx = (ex - sx) * 0.82 * (math.max(u, 0.04) ^ -0.18)
					local vy = (ey - sy) * 2.0 * math.max(u, 0.05)
					local posW = o + Vector3.new(xCur, yCur, sz)
					local tanDir = Vector3.new(vx, vy, 0).Unit
					-- Sumbu Y lokal part sejajar dengan arah jatuh (tanDir), lebar part tetap di sumbu Z!
					local rightVec = tanDir:Cross(Vector3.new(0, 0, 1)).Unit
					dp.Size = Vector3.new(0.26, 0.95 + u * 1.55, 0.26)
					dp.CFrame = CFrame.fromMatrix(posW, rightVec, tanDir, Vector3.new(0, 0, 1))
				end
			end
		end

		if cacheFolderRiakKolam and cacheFolderRiakKolam.Parent then
			for _, pad in ipairs(cacheFolderRiakKolam:GetChildren()) do
				local sg = pad:FindFirstChildOfClass("SurfaceGui")
				if sg then
					for _, ring in ipairs(sg:GetChildren()) do
						if ring:IsA("Frame") then
							local ph = ring:GetAttribute("Phase") or 0
							local u = (now * 0.62 + ph) % 1
							local sc = 0.14 + u * 0.78
							ring.Size = UDim2.fromScale(sc, sc)
							local st = ring:FindFirstChildOfClass("UIStroke")
							if st then
								st.Transparency = 0.38 + u * 0.60
							end
						end
					end
				end
			end
		end
	end
end)

-- =====================================================================
-- 10. BAB 12 AULA: SOROTAN AWAL BEGU GANJANG, ANIMASI LANGKAH, RUANGAN MERAH & DARAH
-- =====================================================================
local Lighting = game:GetService("Lighting")
local BeguGanjangAnimService = nil
pcall(function()
	BeguGanjangAnimService = require(ReplicatedStorage:WaitForChild("BeguGanjangAnimService", 6))
end)

-- Efek tint ruangan merah mencekam saat Begu Ganjang mengejar
local chaseRedCC = Lighting:FindFirstChild("BeguChaseRedCC")
if not chaseRedCC then
	chaseRedCC = Instance.new("ColorCorrectionEffect")
	chaseRedCC.Name = "BeguChaseRedCC"
	chaseRedCC.TintColor = Color3.fromRGB(255, 255, 255)
	chaseRedCC.Contrast = 0
	chaseRedCC.Brightness = 0
	chaseRedCC.Saturation = 0
	chaseRedCC.Enabled = false
	chaseRedCC.Parent = Lighting
end

-- Vignette tepi merah berdenyut (tengah layar tetap bersih agar jalan & prompt [E] jelas terbaca)
local vignetteMerah = Instance.new("Frame", gui)
vignetteMerah.Name = "VignetteMerahKejar"
vignetteMerah.Size = UDim2.fromScale(1, 1)
vignetteMerah.BackgroundTransparency = 1
vignetteMerah.Visible = false
vignetteMerah.ZIndex = 42

local tepiVignette = {}
local function buatSisiVignette(nama, pos, sz, rot)
	local f = Instance.new("Frame", vignetteMerah)
	f.Name = nama
	f.Position = pos
	f.Size = sz
	f.BackgroundColor3 = Color3.fromRGB(165, 10, 14)
	f.BackgroundTransparency = 0.35
	f.BorderSizePixel = 0
	f.ZIndex = 42
	local grad = Instance.new("UIGradient", f)
	grad.Rotation = rot
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.55, 0.58),
		NumberSequenceKeypoint.new(1, 1),
	})
	table.insert(tepiVignette, f)
end
buatSisiVignette("TepiAtas", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.24), 90)
buatSisiVignette("TepiBawah", UDim2.fromScale(0, 0.76), UDim2.fromScale(1, 0.24), -90)
buatSisiVignette("TepiKiri", UDim2.fromScale(0, 0), UDim2.fromScale(0.18, 1), 0)
buatSisiVignette("TepiKanan", UDim2.fromScale(0.82, 0), UDim2.fromScale(0.18, 1), 180)

local flashTangkap = Instance.new("Frame", gui)
flashTangkap.Name = "FlashTertangkapBegu"
flashTangkap.Size = UDim2.fromScale(1, 1)
flashTangkap.BackgroundColor3 = Color3.fromRGB(145, 6, 8)
flashTangkap.BackgroundTransparency = 1
flashTangkap.BorderSizePixel = 0
flashTangkap.Visible = false
flashTangkap.ZIndex = 92

local layarHitamJumpscare = Instance.new("Frame", gui)
layarHitamJumpscare.Name = "LayarHitamJumpscareBegu"
layarHitamJumpscare.Size = UDim2.fromScale(1, 1)
layarHitamJumpscare.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
layarHitamJumpscare.BackgroundTransparency = 1
layarHitamJumpscare.BorderSizePixel = 0
layarHitamJumpscare.Visible = false
layarHitamJumpscare.ZIndex = 96

-- Audio kejar horor 3 lapis gelap & mencekam (Horror Chase + Timpani Heartbeat of Terror + The Screaming disonan!)
local sndKejarLoop = Instance.new("Sound", SoundService)
sndKejarLoop.Name = "SuaraKejarBeguLoop"
sndKejarLoop.SoundId = "rbxassetid://80586845389169" -- DistrokidOfficial: Horror Chase (144s kejar horor gelap murni)
sndKejarLoop.Looped = true
sndKejarLoop.PlaybackSpeed = 0.98
sndKejarLoop.Volume = 0
local revKejar = Instance.new("ReverbSoundEffect", sndKejarLoop)
revKejar.DecayTime = 2.0; revKejar.WetLevel = -10
local eqKejarLoop = Instance.new("EqualizerSoundEffect", sndKejarLoop)
eqKejarLoop.LowGain = 5; eqKejarLoop.MidGain = 2; eqKejarLoop.HighGain = 3

local sndKejarDrums = Instance.new("Sound", SoundService)
sndKejarDrums.Name = "SuaraDrumKejarBegu"
sndKejarDrums.SoundId = "rbxassetid://115912400861645" -- DistrokidOfficial: Timpani Heartbeat of Terror (190s timpani & detak teror)
sndKejarDrums.Looped = true
sndKejarDrums.PlaybackSpeed = 1.04
sndKejarDrums.Volume = 0
local eqDrumKejar = Instance.new("EqualizerSoundEffect", sndKejarDrums)
eqDrumKejar.LowGain = 7; eqDrumKejar.MidGain = 1; eqDrumKejar.HighGain = -3

local sndKejarStrings = Instance.new("Sound", SoundService)
sndKejarStrings.Name = "SuaraStringsKejarBegu"
sndKejarStrings.SoundId = "rbxassetid://1842342404" -- APMOfficial: The Screaming (62s klaster string horor disonan menyeramkan!)
sndKejarStrings.Looped = true
sndKejarStrings.PlaybackSpeed = 0.96
sndKejarStrings.Volume = 0
local distKejar = Instance.new("DistortionSoundEffect", sndKejarStrings)
distKejar.Level = 0.10

-- Cache SELURUH lampu aula (LampuBackroom, LampuDalamRuang, LampuPapan, dll.) + Lighting agar ruangan langsung berubah merah penuh saat Begu mengejar!
local cacheLampuAula = {}
local warnaLampuAsli = {}
local lampuAulaSedangMerah = false
local lightingAsli = nil
local function pindaiLampuAula(beguMdl)
	table.clear(cacheLampuAula)
	table.clear(warnaLampuAsli)
	local aulaM = (beguMdl and beguMdl.Parent) or nil
	if not aulaM then
		local menara = workspace:FindFirstChild("MenaraSinyal", true)
		aulaM = menara and menara:FindFirstChild("AulaPenyimpananBawahTanah", true)
	end
	if not aulaM then return end
	for _, d in ipairs(aulaM:GetDescendants()) do
		if beguMdl and d:IsDescendantOf(beguMdl) then
			continue
		end
		if d:IsA("Light") then
			table.insert(cacheLampuAula, d)
			warnaLampuAsli[d] = { col = d.Color, bri = d.Brightness }
		elseif d:IsA("BasePart") and d.Material == Enum.Material.Neon then
			table.insert(cacheLampuAula, d)
			warnaLampuAsli[d] = { col = d.Color }
		end
	end
end

local function simpanLightingAsliJikaBelum()
	if lightingAsli then return end
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	lightingAsli = {
		ambient = Lighting.Ambient,
		outdoor = Lighting.OutdoorAmbient,
		shiftTop = Lighting.ColorShift_Top,
		fogCol = Lighting.FogColor,
		atm = atm,
		atmCol = atm and atm.Color or nil,
		atmDecay = atm and atm.Decay or nil,
	}
end

local function pulihkanLampuAula()
	if not lampuAulaSedangMerah then return end
	lampuAulaSedangMerah = false
	for _, inst in ipairs(cacheLampuAula) do
		local orig = warnaLampuAsli[inst]
		if inst and inst.Parent and orig then
			inst.Color = orig.col
			if inst:IsA("Light") and orig.bri then
				inst.Brightness = orig.bri
			end
		end
	end
	if lightingAsli then
		Lighting.Ambient = lightingAsli.ambient
		Lighting.OutdoorAmbient = lightingAsli.outdoor
		Lighting.ColorShift_Top = lightingAsli.shiftTop
		Lighting.FogColor = lightingAsli.fogCol
		if lightingAsli.atm and lightingAsli.atm.Parent then
			if lightingAsli.atmCol then lightingAsli.atm.Color = lightingAsli.atmCol end
			if lightingAsli.atmDecay then lightingAsli.atm.Decay = lightingAsli.atmDecay end
		end
		lightingAsli = nil
	end
end

local beguAulaAktif = nil
local stopAnimBegu = nil
local sedangSorotanBegu = false
local idSorotanBegu = 0
local sedangJumpscareBegu = false
local idJumpscareBegu = 0
local connJumpscareBegu = nil
local panggungJumpscareLokal = nil
local stepShakeMag = 0
local stepShakeSeed = 0
local chaseRedAlpha = 0
local lastBeguModeClient = "off"
local lastHeartBeatAt = 0

local function hentikanJumpscareBegu(pulihkanKamera)
	idJumpscareBegu += 1
	sedangJumpscareBegu = false
	if connJumpscareBegu then
		connJumpscareBegu:Disconnect()
		connJumpscareBegu = nil
	end
	if panggungJumpscareLokal and panggungJumpscareLokal.Parent then
		panggungJumpscareLokal:Destroy()
	end
	panggungJumpscareLokal = nil
	if pulihkanKamera then
		layarHitamJumpscare.Visible = false
		layarHitamJumpscare.BackgroundTransparency = 1
		-- Jika pemain sedang masuk mode menonton teman setelah mati, jangan timpa CameraSubject kembali ke diri sendiri!
		if pemain:GetAttribute("SedangMenonton") ~= true then
			local cam = workspace.CurrentCamera
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			if cam then
				cam.FieldOfView = 70
				cam.CameraType = Enum.CameraType.Custom
				if hum then cam.CameraSubject = hum end
			end
		end
	end
end

-- BLOK ZONA ANTI-MUNDUR SAAT KEJARAN B-03 (per-pemain agar aman untuk Mabar & anti gocek-gocek!)
local blokAntiMundurPart = nil
local connBlokAntiMundur = nil

local function hapusBlokAntiMundurKejar()
	if connBlokAntiMundur then
		connBlokAntiMundur:Disconnect()
		connBlokAntiMundur = nil
	end
	if blokAntiMundurPart and blokAntiMundurPart.Parent then
		blokAntiMundurPart:Destroy()
	end
	blokAntiMundurPart = nil
end

local function mulaiBlokAntiMundurKejar(wps, floorYRef, batasMulutZ, batasSafeZ, corridorCenterX)
	hapusBlokAntiMundurKejar()
	if type(wps) ~= "table" or #wps < 2 then return end

	-- Hitung panjang kumulatif tiap segmen jalur 1 arah
	local segLen = {}
	local cumDist = { 0 }
	local totalLen = 0
	for i = 1, #wps - 1 do
		local a = Vector3.new(wps[i].X, 0, wps[i].Z)
		local b = Vector3.new(wps[i + 1].X, 0, wps[i + 1].Z)
		local d = (b - a).Magnitude
		segLen[i] = d
		totalLen += d
		cumDist[i + 1] = totalLen
	end
	if totalLen < 5 then return end

	local function proyeksiJarakMaju(pos3)
		local pXZ = Vector3.new(pos3.X, 0, pos3.Z)
		local bestDistSq = 1e18
		local bestProg = 0
		for i = 1, #wps - 1 do
			local a = Vector3.new(wps[i].X, 0, wps[i].Z)
			local b = Vector3.new(wps[i + 1].X, 0, wps[i + 1].Z)
			local ab = b - a
			local lSq = ab:Dot(ab)
			local t = (lSq > 1e-4) and math.clamp((pXZ - a):Dot(ab) / lSq, 0, 1) or 0
			local proj = a + ab * t
			local dSq = (pXZ - proj):Dot(pXZ - proj)
			if dSq < bestDistSq then
				bestDistSq = dSq
				bestProg = cumDist[i] + segLen[i] * t
			end
		end
		return bestProg
	end

	local function titikDanArahPadaJarak(distTarget)
		local d = math.clamp(distTarget, 0, totalLen)
		for i = 1, #wps - 1 do
			if d <= cumDist[i + 1] or i == #wps - 1 then
				local l = math.max(segLen[i], 0.001)
				local t = math.clamp((d - cumDist[i]) / l, 0, 1)
				local a = wps[i]
				local b = wps[i + 1]
				local pos = a:Lerp(b, t)
				local dir = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
				if dir.Magnitude < 0.001 then dir = Vector3.new(0, 0, 1) else dir = dir.Unit end
				return pos, dir
			end
		end
		return wps[1], Vector3.new(0, 0, 1)
	end

	local part = Instance.new("Part")
	part.Name = "BlokAntiMundurKejar"
	part.Size = Vector3.new(44, 28, 3.0)
	part.Anchored = true
	part.CanCollide = true
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.CastShadow = false
	part.Parent = workspace
	blokAntiMundurPart = part

	local baseY = (tonumber(floorYRef) or -20.2) + 10.5
	local maxJarakMaju = -1
	local corridorX = tonumber(corridorCenterX) or wps[#wps].X
	local sudahMasukLorong = false
	local sudahSelamatSumur = false

	connBlokAntiMundur = RunService.Heartbeat:Connect(function()
		if pemain:GetAttribute("DalamRombongan") ~= true then
			hapusBlokAntiMundurKejar()
			return
		end
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum and hum.Health > 0) then return end

		-- Hapus blok jika pemain sudah memanjat sumur naik ke Menara Sinyal
		if hrp.Position.Y > -5.5 then
			hapusBlokAntiMundurKejar()
			return
		end

		if batasMulutZ and hrp.Position.Z >= (batasMulutZ + 2.5) then
			sudahMasukLorong = true
		end
		if batasSafeZ and hrp.Position.Z >= batasSafeZ then
			sudahSelamatSumur = true
		end

		-- Jika pemain ini sudah selamat di ujung lorong sumur: boleh menunggu teman di area sumur, tapi TERKUNCI tidak bisa jalan mundur lagi ke lorong!
		if sudahSelamatSumur and batasSafeZ then
			part.CFrame = CFrame.new(corridorX, baseY, batasSafeZ - 1.5)
			return
		end

		local prog = proyeksiJarakMaju(hrp.Position)
		if maxJarakMaju < 0 or prog > maxJarakMaju then
			maxJarakMaju = prog
		end
		-- Tempatkan dinding penghalang tak terlihat 5.2 stud di belakang titik terjauh pemain (tidak bisa mundur / gocek!)
		local batasBelakang = math.max(0, maxJarakMaju - 5.2)
		local pt, dir = titikDanArahPadaJarak(batasBelakang)
		if sudahMasukLorong and batasMulutZ and pt.Z < (batasMulutZ - 1.5) then
			-- Sekali masuk lorong, langsung kunci di mulut lorong agar tidak bisa balik lagi ke Aula
			part.CFrame = CFrame.new(corridorX, baseY, batasMulutZ - 1.5)
		elseif batasMulutZ and pt.Z >= (batasMulutZ - 3.0) then
			-- Di dalam lorong batu bata, bentangkan rata selebar kedua sisi trotoar agar sisi kanan maupun kiri tertutup rapat
			part.CFrame = CFrame.new(corridorX, baseY, pt.Z)
		else
			part.CFrame = CFrame.lookAt(Vector3.new(pt.X, baseY, pt.Z), Vector3.new(pt.X + dir.X * 5, baseY, pt.Z + dir.Z * 5))
		end
	end)
end

local function hentikanAnimBeguClient()
	if stopAnimBegu then
		pcall(stopAnimBegu)
		stopAnimBegu = nil
	end
	beguAulaAktif = nil
	lastBeguModeClient = "off"
	stepShakeMag = 0
	chaseRedAlpha = 0
	pulihkanLampuAula()
	chaseRedCC.Enabled = false
	chaseRedCC.TintColor = Color3.fromRGB(255, 255, 255)
	chaseRedCC.Contrast = 0
	chaseRedCC.Brightness = 0
	chaseRedCC.Saturation = 0
	vignetteMerah.Visible = false
	if sndKejarLoop.IsPlaying then sndKejarLoop:Stop() end
	sndKejarLoop.Volume = 0
	if sndKejarDrums.IsPlaying then sndKejarDrums:Stop() end
	sndKejarDrums.Volume = 0
	if sndKejarStrings.IsPlaying then sndKejarStrings:Stop() end
	sndKejarStrings.Volume = 0
end

local ContentProvider = game:GetService("ContentProvider")
local SFX_LANGKAH_RAKSASA_BEGU = {
	"rbxassetid://124499547710959", -- Giant Footstep (0.52s tunggal)
	"rbxassetid://84714160152552",  -- Big Brute Footstep Walking (1.00s tunggal)
}
local SFX_BOOM_RAKSASA_BEGU = "rbxassetid://9125404769" -- ProSoundEffects Boomy Giant Footstep (potongan hentakan pertama 0.28s)
local SFX_LANGKAH_BERAT_BEGU = "rbxassetid://124499547710959"
local SFX_TUMBUKAN_LANTAI_BEGU = "rbxasset://sounds/action_jump_land.mp3"
local SFX_STING_KEJAR_MULAI = "rbxassetid://79245259143363"
local SFX_JS_SCREAM_1 = "rbxassetid://9043346352" -- APMOfficial / Epic Score: HORROR SCREAM 13 (meledak di 0.24s)
local SFX_JS_SCREAM_2 = "rbxassetid://9043346336" -- APMOfficial / Epic Score: HORROR SCREAM 14 (meledak di 0.06s)
local SFX_JS_FEAR_HIT = "rbxassetid://9043338333" -- APMOfficial / Epic Score: FEAR HIT 01 (meledak di 0.03s)
local SFX_JS_TERIAK_BEGU = "rbxassetid://6754147732" -- Teriak utama (hening 0.00-0.45s, meledak 755 di 0.46s!)
local SFX_JS_JERIT_BEGU = "rbxassetid://19003805011"
local SFX_JS_BENTUR_BEGU = "rbxassetid://119115114680552"
local beguStepVariantIdx = 0

-- 4 objek Sound PERMANEN di SoundService untuk jumpscare Begu (0ms latency tanpa Instance.new, potong jeda hening awal!)
local function buatSoundJumpscarePermanen(nama, id, eqMode, pakaiReverb)
	local s = Instance.new("Sound")
	s.Name = nama
	s.SoundId = id
	s.Volume = 0
	s.Looped = false
	if eqMode == "jumpscare_distort" then
		local dist = Instance.new("DistortionSoundEffect", s)
		dist.Level = 0.30
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.LowGain = 5; eq.MidGain = 2; eq.HighGain = 3
	elseif eqMode == "giant" then
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.HighGain = -20; eq.MidGain = -4; eq.LowGain = 8
	end
	if pakaiReverb then
		local r = Instance.new("ReverbSoundEffect", s)
		r.DecayTime = 1.6; r.WetLevel = -9
	end
	s.Parent = SoundService
	return s
end

local sndJsTeriakBegu = buatSoundJumpscarePermanen("BeguJS_TeriakPermanen", SFX_JS_TERIAK_BEGU, "jumpscare_distort", true)
local sndJsScream1    = buatSoundJumpscarePermanen("BeguJS_Scream1Permanen", SFX_JS_SCREAM_1, "jumpscare_distort", true)
local sndJsScream2    = buatSoundJumpscarePermanen("BeguJS_Scream2Permanen", SFX_JS_SCREAM_2, "jumpscare_distort", true)
local sndJsFearHit    = buatSoundJumpscarePermanen("BeguJS_FearHitPermanen", SFX_JS_FEAR_HIT, "giant", false)

local function mainkanSoundJsPermanen(snd, vol, spd, startPos, durasi, fadeDur)
	snd:Stop()
	snd.PlaybackSpeed = spd
	snd.TimePosition = startPos
	snd.Volume = vol
	snd:Play()
	local totalDur = math.max(0.25, durasi or 1.85)
	local myToken = idJumpscareBegu
	if fadeDur and fadeDur > 0 and totalDur > fadeDur then
		task.delay(totalDur - fadeDur, function()
			if idJumpscareBegu == myToken and snd and snd.Parent then
				TweenService:Create(snd, TweenInfo.new(fadeDur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Volume = 0,
				}):Play()
			end
		end)
	end
	task.delay(totalDur + 0.05, function()
		if idJumpscareBegu == myToken and snd and snd.Parent then
			snd:Stop()
			snd.Volume = 0
		end
	end)
end

task.spawn(function()
	local permanen = { sndKejarLoop, sndKejarDrums, sndKejarStrings, sndJsTeriakBegu, sndJsScream1, sndJsScream2, sndJsFearHit }
	local daftar = {}
	for _, s in ipairs(permanen) do table.insert(daftar, s) end
	local tempStart = #daftar + 1
	for _, id in ipairs(SFX_LANGKAH_RAKSASA_BEGU) do
		local s = Instance.new("Sound")
		s.SoundId = id
		table.insert(daftar, s)
	end
	for _, id in ipairs({ SFX_BOOM_RAKSASA_BEGU, SFX_TUMBUKAN_LANTAI_BEGU, SFX_STING_KEJAR_MULAI, SFX_JS_JERIT_BEGU, SFX_JS_BENTUR_BEGU }) do
		local s = Instance.new("Sound")
		s.SoundId = id
		table.insert(daftar, s)
	end
	pcall(function() ContentProvider:PreloadAsync(daftar) end)
	-- Pemanasan buffer senyap (Volume=0) agar dekoder 4 suara jumpscare 100% siap di RAM -> 0ms instan saat tertangkap!
	for _, s in ipairs({ sndJsTeriakBegu, sndJsScream1, sndJsScream2, sndJsFearHit }) do
		s.Volume = 0
		s:Play()
	end
	task.wait(0.06)
	for _, s in ipairs({ sndJsTeriakBegu, sndJsScream1, sndJsScream2, sndJsFearHit }) do
		s:Stop()
	end
	for i = tempStart, #daftar do
		daftar[i]:Destroy()
	end
end)

local function mainkanPotonganSfx(id, vol, spd, startPos, durasi, pakaiReverb, eqPreset, fadeDur)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.5
	s.PlaybackSpeed = spd or 1.0
	s.TimePosition = startPos or 0
	if eqPreset == "giant" then
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.HighGain = -20; eq.MidGain = -4; eq.LowGain = 8
	elseif eqPreset == "thud" then
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.HighGain = -36; eq.MidGain = -14; eq.LowGain = 9
	elseif eqPreset == "heartbeat" then
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.HighGain = -80; eq.MidGain = -48; eq.LowGain = 6
	elseif eqPreset == "jumpscare_distort" then
		local dist = Instance.new("DistortionSoundEffect", s)
		dist.Level = 0.30
		local eq = Instance.new("EqualizerSoundEffect", s)
		eq.LowGain = 5; eq.MidGain = 2; eq.HighGain = 3
	end
	if pakaiReverb then
		local r = Instance.new("ReverbSoundEffect", s)
		r.DecayTime = 1.6; r.WetLevel = -9
	end
	s.Parent = SoundService
	s:Play()
	local totalDur = math.max(0.15, durasi or 0.85)
	if fadeDur and fadeDur > 0 and totalDur > fadeDur then
		task.delay(totalDur - fadeDur, function()
			if s and s.Parent then
				TweenService:Create(s, TweenInfo.new(fadeDur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Volume = 0,
				}):Play()
			end
		end)
	end
	task.delay(totalDur, function()
		if s and s.Parent then
			s:Stop()
			s:Destroy()
		end
	end)
end

local function onBeguFootstep(mode, kakiSide)
	if not (beguAulaAktif and beguAulaAktif.Parent) then return end
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if pemain:GetAttribute("LolosKejarB03") == true or hrp.Position.Y > -5.5 then return end

	local bPos = beguAulaAktif:GetPivot().Position
	local dist = (hrp.Position - bPos).Magnitude
	local isChase = (mode == "chase")
	local isLimpFoot = (kakiSide == "R")
	local maxRange = isChase and 100 or 88
	if dist > maxRange then return end

	beguStepVariantIdx = (beguStepVariantIdx % #SFX_LANGKAH_RAKSASA_BEGU) + 1
	local stepId = SFX_LANGKAH_RAKSASA_BEGU[beguStepVariantIdx]

	local prox = math.clamp(1 - (dist / maxRange), 0, 1) ^ 0.70
	local hideScale = sedangSembunyi and 0.34 or 1.0
	local audioHide = sedangSembunyi and 0.65 or 1.0
	local stepFactor = isLimpFoot and 0.90 or 1.0
	local jitter = (math.random() * 0.05 - 0.025)
	local amp
	if isChase then
		-- Langkah monster raksasa "duggggg duggggg" cepat & menggelegar saat mengejar!
		amp = (0.30 + 0.44 * (prox * prox)) * hideScale * stepFactor
		mainkanPotonganSfx(stepId, (0.50 + 0.42 * prox) * audioHide * stepFactor, (isLimpFoot and 0.76 or 0.84) + jitter, 0, 0.95, true, "giant")
		mainkanPotonganSfx(SFX_BOOM_RAKSASA_BEGU, (0.34 + 0.34 * prox) * audioHide * stepFactor, (isLimpFoot and 0.82 or 0.90) + jitter, 0, 0.28, false, "giant", 0.09)
		mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, (0.28 + 0.28 * prox) * audioHide * stepFactor, (isLimpFoot and 0.38 or 0.44) + jitter, 0, 0.55, false, "thud")
	else
		-- Patroli pelan: langkah monster raksasa lambat "duggggg ..... duggggg" berat, dalam, & tidak terburu-buru
		amp = (0.095 + 0.145 * prox) * hideScale * stepFactor
		mainkanPotonganSfx(stepId, (0.38 + 0.44 * prox) * audioHide * stepFactor, (isLimpFoot and 0.58 or 0.66) + jitter, 0, 1.25, true, "giant")
		mainkanPotonganSfx(SFX_BOOM_RAKSASA_BEGU, (0.24 + 0.28 * prox) * audioHide * stepFactor, (isLimpFoot and 0.64 or 0.70) + jitter, 0, 0.32, false, "giant", 0.12)
		mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, (0.18 + 0.22 * prox) * audioHide * stepFactor, (isLimpFoot and 0.30 or 0.36) + jitter, 0, 0.60, false, "thud")
	end
	stepShakeMag = math.max(stepShakeMag, amp)
	stepShakeSeed = os.clock() * 17.3
end

local function pasangAnimBeguJikaAda(mdl)
	if not (mdl and mdl.Parent and mdl.Name == "BeguGanjangAula") then return end
	if beguAulaAktif == mdl and stopAnimBegu then return end
	if stopAnimBegu then pcall(stopAnimBegu); stopAnimBegu = nil end
	beguAulaAktif = mdl
	pindaiLampuAula(mdl)
	if BeguGanjangAnimService and BeguGanjangAnimService.mulaiAnimasiPatroliKejar then
		stopAnimBegu = BeguGanjangAnimService.mulaiAnimasiPatroliKejar(mdl, onBeguFootstep)
	end
end

workspace.DescendantAdded:Connect(function(desc)
	if desc.Name == "BeguGanjangAula" and desc:IsA("Model") then
		pasangAnimBeguJikaAda(desc)
	end
end)

-- Gangguan senter berkedip horor saat menyorot Begu Ganjang dari dekat
local senterLightOrigBri = {}
local senterSedangGanggu = false
local KonfigTokoSenter = nil
pcall(function()
	KonfigTokoSenter = require(game:GetService("ReplicatedStorage"):WaitForChild("KonfigurasiToko", 5)).SENTER_DEWA
end)
local PETA_SENTER_DEWA = { SorotUtama = "sorotUtama", SorotLebar = "sorotLebar", CahayaDekat = "cahayaDekat" }
local function pulihkanSenterJikaPerlu()
	if not senterSedangGanggu then return end
	senterSedangGanggu = false
	for lgt, origB in pairs(senterLightOrigBri) do
		if lgt and lgt.Parent then
			local tool = lgt.Parent.Parent
			local kunci = PETA_SENTER_DEWA[lgt.Name]
			-- Jika Senter Dewa aktif saat sedang berkedip, pulihkan ke kecerahan Senter Dewa (bukan nilai lama)
			if KonfigTokoSenter and kunci and tool and tool:GetAttribute("SenterDewa") == true and KonfigTokoSenter[kunci] then
				lgt.Brightness = KonfigTokoSenter[kunci].Brightness
			else
				lgt.Brightness = origB
			end
		end
	end
	table.clear(senterLightOrigBri)
end

-- Update Suasana Ruangan Merah saat dikejar, Gangguan Senter, & Getaran Kamera mengikuti hentakan langkah (Camera + 5)
RunService:BindToRenderStep("GetarLangkahBeguAula", Enum.RenderPriority.Camera.Value + 5, function(dt)
	if sedangJumpscareBegu then
		return
	end
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	local tNow = os.clock()

	local adaBegu = (beguAulaAktif ~= nil and beguAulaAktif.Parent ~= nil)
	local mode = adaBegu and tostring(beguAulaAktif:GetAttribute("BeguMode") or "patrol") or "off"
	lastBeguModeClient = mode
	local sudahLolosKejar = (pemain:GetAttribute("LolosKejarB03") == true) or (hrp ~= nil and hrp.Position.Y > -5.5)
	local isChase = (mode == "chase") and (not sedangSembunyi) and (not sedangSorotanBegu) and (not sudahLolosKejar)
	local dist = (adaBegu and hrp) and (hrp.Position - beguAulaAktif:GetPivot().Position).Magnitude or 999
	local prox = math.clamp(1 - (dist / 68), 0, 1)

	-- Jika pemain menyenter Begu Ganjang langsung dari jarak < 42 stud, senter berkedip-kedip mencekam!
	local senterTool = kar and kar:FindFirstChild("Senter")
	local sedangSorotBegu = false
	if adaBegu and senterTool and cam and dist < 42 and (not sedangSembunyi) then
		local bCenter = beguAulaAktif:GetPivot().Position + Vector3.new(0, 6.2, 0)
		local toB = bCenter - cam.CFrame.Position
		if toB.Magnitude > 0.1 and cam.CFrame.LookVector:Dot(toB.Unit) > 0.78 then
			sedangSorotBegu = true
		end
	end
	if sedangSorotBegu and senterTool then
		senterSedangGanggu = true
		local flk = (math.sin(tNow * 34.0) * math.cos(tNow * 19.3) > -0.32) and (0.72 + 0.28 * math.sin(tNow * 11.0)) or 0.14
		for _, d in ipairs(senterTool:GetDescendants()) do
			if d:IsA("SpotLight") or d:IsA("PointLight") then
				if senterLightOrigBri[d] == nil then
					senterLightOrigBri[d] = d.Brightness
				end
				if d.Enabled and senterLightOrigBri[d] > 0.05 then
					d.Brightness = senterLightOrigBri[d] * flk
				end
			end
		end
	else
		pulihkanSenterJikaPerlu()
	end

	-- Transisi halus ruangan merah & lampu berkedip merah saat Begu Ganjang mengejar!
	local targetRed = isChase and (0.58 + 0.42 * prox) or 0
	chaseRedAlpha = chaseRedAlpha + (targetRed - chaseRedAlpha) * math.min(1, dt * (isChase and 5.5 or 3.2))
	if chaseRedAlpha < 0.01 then chaseRedAlpha = 0 end

	local totalRed = math.clamp(chaseRedAlpha, 0, 1)

	if chaseRedAlpha > 0.02 then
		local pulse = 0.5 + 0.5 * math.sin(tNow * (6.5 + prox * 5.0))
		chaseRedCC.Enabled = true
		chaseRedCC.TintColor = Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(255, 52, 42), math.clamp(chaseRedAlpha * (0.82 + 0.18 * pulse), 0, 0.96))
		chaseRedCC.Contrast = 0.30 * chaseRedAlpha
		chaseRedCC.Brightness = -0.04 * chaseRedAlpha
		chaseRedCC.Saturation = 0.28 * chaseRedAlpha

		-- Ubah SELURUH lampu aula + pencahayaan ruangan menjadi merah darah berkedip mencekam!
		if #cacheLampuAula == 0 then pindaiLampuAula(beguAulaAktif) end
		simpanLightingAsliJikaBelum()
		lampuAulaSedangMerah = true
		local flicker = (math.sin(tNow * 23.0) * math.cos(tNow * 13.7) > -0.45) and 1.0 or 0.28
		local colMerah = Color3.fromRGB(255, 20, 14)
		local mixA = math.clamp(chaseRedAlpha * 1.25, 0, 1)
		for _, inst in ipairs(cacheLampuAula) do
			local orig = warnaLampuAsli[inst]
			if inst and inst.Parent and orig then
				inst.Color = orig.col:Lerp(colMerah, mixA)
				if inst:IsA("Light") and orig.bri then
					inst.Brightness = orig.bri * (0.85 + 1.05 * chaseRedAlpha * flicker)
				end
			end
		end
		if lightingAsli then
			local ambMerah = Color3.fromRGB(72, 8, 8)
			local shiftMerah = Color3.fromRGB(165, 18, 16)
			Lighting.Ambient = lightingAsli.ambient:Lerp(ambMerah, mixA * 0.85)
			Lighting.OutdoorAmbient = lightingAsli.outdoor:Lerp(ambMerah, mixA * 0.75)
			Lighting.ColorShift_Top = lightingAsli.shiftTop:Lerp(shiftMerah, mixA * 0.85)
			Lighting.FogColor = lightingAsli.fogCol:Lerp(Color3.fromRGB(48, 6, 6), mixA * 0.85)
			if lightingAsli.atm and lightingAsli.atm.Parent then
				if lightingAsli.atmCol then
					lightingAsli.atm.Color = lightingAsli.atmCol:Lerp(Color3.fromRGB(92, 12, 10), mixA * 0.85)
				end
				if lightingAsli.atmDecay then
					lightingAsli.atm.Decay = lightingAsli.atmDecay:Lerp(Color3.fromRGB(58, 6, 6), mixA * 0.85)
				end
			end
		end

		if isChase then
			if not sndKejarLoop.IsPlaying then sndKejarLoop:Play() end
			if not sndKejarDrums.IsPlaying then sndKejarDrums:Play() end
			if not sndKejarStrings.IsPlaying then sndKejarStrings:Play() end
			local targetChaseVol = 0.48 + 0.42 * prox
			local targetDrumVol = 0.30 + 0.42 * prox
			local targetStrVol = 0.24 + 0.40 * prox
			sndKejarLoop.Volume = sndKejarLoop.Volume + (targetChaseVol - sndKejarLoop.Volume) * math.min(1, dt * 8.0)
			sndKejarDrums.Volume = sndKejarDrums.Volume + (targetDrumVol - sndKejarDrums.Volume) * math.min(1, dt * 7.5)
			sndKejarStrings.Volume = sndKejarStrings.Volume + (targetStrVol - sndKejarStrings.Volume) * math.min(1, dt * 7.0)
			sndKejarLoop.PlaybackSpeed = 0.96 + 0.18 * prox
			sndKejarDrums.PlaybackSpeed = 1.04 + 0.22 * prox
			sndKejarStrings.PlaybackSpeed = 0.94 + 0.22 * prox
			distKejar.Level = 0.10 + 0.30 * (prox * prox)
		else
			for _, snd in ipairs({ sndKejarLoop, sndKejarDrums, sndKejarStrings }) do
				if snd.IsPlaying then
					snd.Volume = math.max(0, snd.Volume - dt * 2.4)
					if snd.Volume <= 0.01 then snd:Stop() end
				end
			end
		end

		-- Detak jantung panik dua-ketukan (dug-dug) makin cepat & keras memacu adrenalin saat Begu makin dekat!
		local beatInterval = 0.50 - 0.22 * prox
		if (tNow - lastHeartBeatAt) >= beatInterval then
			lastHeartBeatAt = tNow
			local hbVol = 0.24 + 0.30 * prox
			mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, hbVol, 0.48, 0, 0.28, false, "heartbeat")
			task.delay(0.14, function()
				mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, hbVol * 0.76, 0.40, 0, 0.30, false, "heartbeat")
			end)
		end
	else
		pulihkanLampuAula()
		if chaseRedCC.Enabled then
			chaseRedCC.Enabled = false
			chaseRedCC.TintColor = Color3.fromRGB(255, 255, 255)
			chaseRedCC.Contrast = 0
			chaseRedCC.Brightness = 0
			chaseRedCC.Saturation = 0
		end
		for _, snd in ipairs({ sndKejarLoop, sndKejarDrums, sndKejarStrings }) do
			if snd.IsPlaying then
				snd.Volume = math.max(0, snd.Volume - dt * 1.5)
				if snd.Volume <= 0.01 then snd:Stop() end
			end
		end
	end

	-- Vignette tepi merah saat dikejar atau darah sekarat
	if totalRed > 0.04 then
		vignetteMerah.Visible = true
		local pulseV = 0.5 + 0.5 * math.sin(tNow * 7.5)
		local tr = math.clamp(0.88 - totalRed * (0.48 + 0.16 * pulseV), 0.18, 0.92)
		for _, f in ipairs(tepiVignette) do
			f.BackgroundTransparency = tr
		end
	else
		vignetteMerah.Visible = false
	end

	if not adaBegu or sedangSorotanBegu or not cam or not hrp then
		stepShakeMag = math.max(0, stepShakeMag - dt * 2.8)
		if sedangSembunyi and sembunyiBaseCF and not sembunyiTweenAktif and cam and cam.CameraType == Enum.CameraType.Scriptable and not sedangSorotanBegu then
			cam.CFrame = sembunyiBaseCF
		end
		return
	end

	local decayRate = isChase and 5.2 or 8.0
	stepShakeMag = stepShakeMag * math.exp(-dt * decayRate)
	if stepShakeMag < 0.002 then stepShakeMag = 0 end

	-- Getaran ruangan terus-menerus + hentakan kaki berat saat dikejar (tetap terkendali agar jalan & [E] terbaca)
	local roomRumble = 0
	if isChase and dist < 68 then
		roomRumble = 0.065 + 0.14 * (prox * prox)
	end

	local totalAmp = math.min(0.62, stepShakeMag + roomRumble)
	if sedangSembunyi then
		totalAmp = math.min(0.08, totalAmp)
	end

	if sedangSembunyi and sembunyiBaseCF and not sembunyiTweenAktif and cam.CameraType == Enum.CameraType.Scriptable then
		-- Kunci ke sembunyiBaseCF agar getaran tidak pernah menumpuk/menurunkan kamera ke bawah lantai saat bersembunyi lama!
		if totalAmp > 0.002 then
			local offX = math.sin(tNow * 33.0 + stepShakeSeed) * totalAmp * 0.34
			local offY = -math.abs(math.cos(tNow * 26.0 + stepShakeSeed)) * totalAmp * 0.48
			local pitch = math.sin(tNow * 28.0 + stepShakeSeed) * math.rad(totalAmp * 4.2)
			local roll = math.cos(tNow * 23.0 + stepShakeSeed) * math.rad(totalAmp * 4.8)
			cam.CFrame = sembunyiBaseCF * CFrame.new(offX, offY, 0) * CFrame.Angles(pitch, 0, roll)
		else
			cam.CFrame = sembunyiBaseCF
		end
	elseif totalAmp > 0.002 and (not sedangSembunyi) and cam.CameraType == Enum.CameraType.Custom then
		local offX = math.sin(tNow * 33.0 + stepShakeSeed) * totalAmp * 0.34
		local offY = -math.abs(math.cos(tNow * 26.0 + stepShakeSeed)) * totalAmp * 0.48
		local pitch = math.sin(tNow * 28.0 + stepShakeSeed) * math.rad(totalAmp * 4.2)
		local roll = math.cos(tNow * 23.0 + stepShakeSeed) * math.rad(totalAmp * 4.8)
		cam.CFrame = cam.CFrame * CFrame.new(offX, offY, 0) * CFrame.Angles(pitch, 0, roll)
	end
end)

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		idSorotanBegu += 1
		sedangSorotanBegu = false
		hentikanJumpscareBegu(true)
		hentikanAnimBeguClient()
		flashTangkap.Visible = false
		flashTangkap.BackgroundTransparency = 1
	elseif aksi == "tahap1_hadapkan_kamera" and type(arg) == "table" and typeof(arg.arah) == "Vector3" then
		local dir = Vector3.new(arg.arah.X, 0, arg.arah.Z)
		if dir.Magnitude > 0.001 then
			dir = dir.Unit
			if _G._AturKameraFirstPerson then
				_G._AturKameraFirstPerson(true, { paksaCustom = true, arahPandang = dir })
			else
				local camH = workspace.CurrentCamera
				local hrpH = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
				if camH and hrpH then
					local mata = hrpH.Position + Vector3.new(0, 1.5, 0)
					local cfM = CFrame.lookAt(mata, mata + dir)
					camH.CFrame = cfM
					camH.Focus = cfM
					camH.CameraType = Enum.CameraType.Custom
				end
			end
		end
	elseif aksi == "tahap1_hapus_blok_mundur" then
		-- Tetap pertahankan blok belakang per-pemain sampai naik tangga sumur ke Menara
	elseif aksi == "tahap1_begu_status" and type(arg) == "table" then
		if typeof(arg.arahDepan) == "Vector3" and arg.arahDepan.Magnitude > 0.001 then
			local dirMaju = Vector3.new(arg.arahDepan.X, 0, arg.arahDepan.Z)
			if dirMaju.Magnitude > 0.001 then
				dirMaju = dirMaju.Unit
				local function hadapkanKeDepan()
					if sedangSorotanBegu then return end
					if _G._AturKameraFirstPerson then
						_G._AturKameraFirstPerson(true, { paksaCustom = true, arahPandang = dirMaju })
					else
						local camM = workspace.CurrentCamera
						local hrpM = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
						if camM and hrpM then
							local mata = hrpM.Position + Vector3.new(0, 1.5, 0)
							local cfM = CFrame.lookAt(mata, mata + dirMaju)
							camM.CFrame = cfM
							camM.Focus = cfM
							camM.CameraType = Enum.CameraType.Custom
						end
					end
				end
				hadapkanKeDepan()
				task.delay(0.08, hadapkanKeDepan)
			end
		end
		if arg.mode == "off" then
			hentikanAnimBeguClient()
			if arg.hapusBlokMundur == true then
				hapusBlokAntiMundurKejar()
			end
		elseif arg.mode == "chase" then
			if type(arg.escapeWPs) == "table" and #arg.escapeWPs >= 2 then
				mulaiBlokAntiMundurKejar(arg.escapeWPs, arg.floorY, arg.batasMulutLorongZ, arg.batasLorongNaikZ, arg.corridorCenterX)
			end
			if lastBeguModeClient ~= "chase" then
			lastBeguModeClient = "chase"
			-- Kejutan gesekan biola horor tajam & hentakan raksasa seketika saat Begu memergoki & mengejar!
			-- Ledakan horor gelap begitu Begu pertama kali melihat & mengejar!
			mainkanPotonganSfx(SFX_JS_FEAR_HIT, 0.72, 0.92, 0, 2.40, true, "giant", 0.90)
			mainkanPotonganSfx(SFX_STING_KEJAR_MULAI, 0.62, 0.84, 0.18, 1.60, true, nil, 0.50)
			mainkanPotonganSfx(SFX_LANGKAH_BERAT_BEGU, 0.55, 0.66, 0, 0.70, true, "giant")
			mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, 0.46, 0.42, 0, 0.55, false, "thud")
			stepShakeMag = math.max(stepShakeMag, 0.46)
			end
		elseif arg.mode == "patrol" then
			lastBeguModeClient = "patrol"
			hapusBlokAntiMundurKejar()
		end
	elseif aksi == "tahap1_begu_kena_serang" and type(arg) == "table" then
		hapusBlokAntiMundurKejar()
		local fatal = (arg.fatal == true)
		local durasiJs = math.clamp(tonumber(arg.durasi) or 1.45, 1.0, 2.2)

		-- Hentikan musik kejar seketika agar ledakan teriakan jumpscare mengagetkan maksimal!
		for _, snd in ipairs({ sndKejarLoop, sndKejarDrums, sndKejarStrings }) do
			if snd.IsPlaying then snd:Stop() end
			snd.Volume = 0
		end

		-- JUMPSCARE 3D PENUH WAJAH & CAKAR BEGU GANJANG DEPAN KAMERA!
		hentikanJumpscareBegu(false)
		idJumpscareBegu += 1
		local myJsId = idJumpscareBegu
		sedangJumpscareBegu = true

		-- Ledakan 4 lapis audio jumpscare PERMANEN 0ms (potong jeda hening awal tiap file -> langsung meledak bersamaan frame 1!)
		mainkanSoundJsPermanen(sndJsTeriakBegu, fatal and 1.0 or 0.72, fatal and 0.76 or 0.86, 0.46, 1.70, 0.35)
		mainkanSoundJsPermanen(sndJsScream1,    fatal and 1.0 or 0.78, fatal and 0.94 or 1.04, 0.24, 1.85, 0.40)
		mainkanSoundJsPermanen(sndJsScream2,    fatal and 0.96 or 0.72, fatal and 0.82 or 0.92, 0.06, 1.85, 0.40)
		mainkanSoundJsPermanen(sndJsFearHit,    fatal and 1.0 or 0.76, fatal and 0.88 or 0.96, 0.03, 1.80, 0.45)

		-- Kilatan gelap-merah awal seketika (tanpa menyilaukan putih terang)
		flashTangkap.Visible = true
		flashTangkap.BackgroundColor3 = Color3.fromRGB(145, 8, 8)
		flashTangkap.BackgroundTransparency = 0.18
		TweenService:Create(flashTangkap, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		local cam = workspace.CurrentCamera
		local tplBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
		if not (cam and tplBegu) then
			sedangJumpscareBegu = false
			return
		end

		-- Panggung gelap lokal terisolasi (anti tembus tembok/tiang, pencahayaan horor terkontrol 100%!)
		local stagePos = Vector3.new(0, 420, 0)
		local panggung = Instance.new("Folder")
		panggung.Name = "_JumpscareBeguLokal"
		panggung.Parent = workspace
		panggungJumpscareLokal = panggung

		local rig = tplBegu:Clone()
		rig.Name = "BeguJumpscareRig"
		local _, sz0 = rig:GetBoundingBox()
		if sz0.Y > 0.1 then
			rig:ScaleTo(rig:GetScale() * (13.0 / sz0.Y))
		end
		local jsMotors = {}
		local jsBaseC0 = {}
		local jsRoot = rig:FindFirstChild("RootPart")
		for _, d in ipairs(rig:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
				d.Anchored = (d == jsRoot)
			elseif d:IsA("Motor6D") then
				jsMotors[d.Name] = d
				jsBaseC0[d.Name] = d.C0
			end
		end
		-- Hadapkan wajah Begu (+Z) langsung ke arah kamera (kamera di stagePos + Z)
		rig:PivotTo(CFrame.lookAt(stagePos, stagePos + Vector3.new(0, 0, 10)))
		rig.Parent = panggung

		local headPart = rig:FindFirstChild("KepalaRealistisBegu", true) or rig:FindFirstChild("Head", true)
		local eyeCenter = headPart and headPart.Position or (stagePos + Vector3.new(0, 11.3, 0))
		local faceFwd = (jsRoot and jsRoot.CFrame.LookVector) or Vector3.new(0, 0, 1)

		-- Ruangan kotak 6 dinding hitam pekat tepat mengelilingi wajah & kamera (100% bebas bocor langit)
		local halfKotak = 18
		local dindingSpec = {
			{ Vector3.new(0, 0, -halfKotak), Vector3.new(halfKotak * 2, halfKotak * 2, 1) },
			{ Vector3.new(0, 0,  halfKotak), Vector3.new(halfKotak * 2, halfKotak * 2, 1) },
			{ Vector3.new(-halfKotak, 0, 0), Vector3.new(1, halfKotak * 2, halfKotak * 2) },
			{ Vector3.new( halfKotak, 0, 0), Vector3.new(1, halfKotak * 2, halfKotak * 2) },
			{ Vector3.new(0, -halfKotak, 0), Vector3.new(halfKotak * 2, 1, halfKotak * 2) },
			{ Vector3.new(0,  halfKotak, 0), Vector3.new(halfKotak * 2, 1, halfKotak * 2) },
		}
		for i, w in ipairs(dindingSpec) do
			local dp = Instance.new("Part", panggung)
			dp.Name = "LatarGelapJumpscare_" .. i
			dp.Anchored = true; dp.CanCollide = false; dp.CanQuery = false; dp.CanTouch = false
			dp.CastShadow = false
			dp.Color = Color3.fromRGB(2, 1, 2)
			dp.Material = Enum.Material.SmoothPlastic
			dp.Size = w[2]
			dp.Position = eyeCenter + w[1]
		end

		-- Dua titik pupil mata kecil menyala tajam di dalam rongga mata hitam pekat (tetap menatap saat layar berkedip gelap!)
		local mataPinpoint = {}
		if headPart then
			local hSz = headPart.Size
			for _, side in ipairs({ -1, 1 }) do
				local eye = Instance.new("Part")
				eye.Name = side < 0 and "MataHororJS_L" or "MataHororJS_R"
				eye.Shape = Enum.PartType.Ball
				eye.Material = Enum.Material.Neon
				eye.Color = Color3.fromRGB(255, 225, 215)
				eye.Size = Vector3.new(0.052, 0.052, 0.052)
				eye.CanCollide = false; eye.CanQuery = false; eye.CanTouch = false; eye.CastShadow = false; eye.Massless = true
				eye.CFrame = headPart.CFrame * CFrame.new(side * hSz.X * 0.105, hSz.Y * 0.125, -hSz.Z * 0.40)
				eye.Parent = headPart
				local w = Instance.new("WeldConstraint", eye)
				w.Part0 = headPart; w.Part1 = eye
				table.insert(mataPinpoint, eye)
			end
		end

		-- Lampu horor miring bawah dagu (oblique under-chin lighting agar setengah wajah tenggelam bayangan pekat!)
		local lampHolder = Instance.new("Part", panggung)
		lampHolder.Name = "LampuStroboJumpscare"
		lampHolder.Anchored = true; lampHolder.CanCollide = false; lampHolder.Transparency = 1
		lampHolder.Size = Vector3.new(0.2, 0.2, 0.2)
		lampHolder.Position = eyeCenter + faceFwd * 2.25 + Vector3.new(-0.55, -0.85, 0)

		local plMerah = Instance.new("PointLight", lampHolder)
		plMerah.Color = Color3.fromRGB(228, 22, 16)
		plMerah.Brightness = 6.5
		plMerah.Range = 13
		plMerah.Shadows = false

		local plPucat = Instance.new("PointLight", lampHolder)
		plPucat.Color = Color3.fromRGB(195, 212, 230)
		plPucat.Brightness = 5.0
		plPucat.Range = 13
		plPucat.Shadows = false

		-- Sorot redup mencekam di kedua tangan bertulang agar jari/cakar samar muncul dari kegelapan
		local plTanganKiri, plTanganKanan
		local lhPart = rig:FindFirstChild("LeftHand", true)
		local rhPart = rig:FindFirstChild("RightHand", true)
		if lhPart then
			plTanganKiri = Instance.new("PointLight", lhPart)
			plTanganKiri.Color = Color3.fromRGB(215, 42, 34)
			plTanganKiri.Brightness = 2.6
			plTanganKiri.Range = 4.5
			plTanganKiri.Shadows = false
		end
		if rhPart then
			plTanganKanan = Instance.new("PointLight", rhPart)
			plTanganKanan.Color = Color3.fromRGB(215, 42, 34)
			plTanganKanan.Brightness = 2.6
			plTanganKanan.Range = 4.5
			plTanganKanan.Shadows = false
		end

		local function setJsMotor(nama, delta)
			local m = jsMotors[nama]
			local b = jsBaseC0[nama]
			if m and b and m.Parent then
				m.C0 = b * delta
			end
		end

		chaseRedCC.Enabled = true
		vignetteMerah.Visible = true
		layarHitamJumpscare.Visible = true
		layarHitamJumpscare.BackgroundTransparency = 1
		cam.CameraType = Enum.CameraType.Scriptable

		local tStart = os.clock()
		local blackoutStarted = false

		connJumpscareBegu = RunService.RenderStepped:Connect(function()
			if idJumpscareBegu ~= myJsId then
				return
			end
			local el = os.clock() - tStart
			if el >= durasiJs then
				hentikanJumpscareBegu(false)
				-- Kembalikan kamera & efek normal saat layar masih tertutup hitam pekat, lalu fade-in mulus!
				local cNow = workspace.CurrentCamera
				local kar = pemain.Character
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				if cNow then
					cNow.FieldOfView = 70
					cNow.CameraType = Enum.CameraType.Custom
					if hum then cNow.CameraSubject = hum end
				end
				chaseRedCC.Enabled = false
				chaseRedCC.TintColor = Color3.fromRGB(255, 255, 255)
				chaseRedCC.Contrast = 0
				chaseRedCC.Brightness = 0
				chaseRedCC.Saturation = 0
				vignetteMerah.Visible = false
				for _, f in ipairs(tepiVignette) do
					f.BackgroundColor3 = Color3.fromRGB(165, 8, 8)
				end
				flashTangkap.Visible = false
				pulihkanLampuAula()

				layarHitamJumpscare.Visible = true
				layarHitamJumpscare.BackgroundTransparency = 0
				task.delay(0.18, function()
					local twFade = TweenService:Create(layarHitamJumpscare, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						BackgroundTransparency = 1,
					})
					twFade.Completed:Connect(function()
						if not sedangJumpscareBegu then
							layarHitamJumpscare.Visible = false
						end
					end)
					twFade:Play()
				end)
				return
			end

			-- Fase 1 (0..0.13s): Sergapan kilat sangat dekat | Fase 2 (0.13..1.05s): Kepala patah tersentak + strobo gelap-pucat-darah + tatapan mata di kegelapan | Fase 3 (1.05..1.45s): Menerkam lensa & hitam pekat!
			local distCam
			local fovNow
			if el < 0.13 then
				local u = el / 0.13
				local ease = 1 - (1 - u) * (1 - u) * (1 - u)
				distCam = 4.40 - 1.65 * ease -- 4.40 -> 2.75 stud seketika!
				fovNow = 68 - 22 * ease      -- 68 -> 46!
			elseif el < 1.05 then
				local u = (el - 0.13) / 0.92
				distCam = 2.75 - 0.60 * u + math.sin(el * 48.0) * 0.14 -- 2.75 -> 2.15 stud mendekat mencekam!
				fovNow = 46 - 6 * u + math.cos(el * 41.0) * 2.8
			else
				local u = math.clamp((el - 1.05) / 0.22, 0, 1)
				distCam = 2.15 - 0.67 * (u * u) -- menerkam sampai 1.48 stud (memenuhi layar tanpa tembus hidung!)
				fovNow = 40 - 8 * u
			end

			-- Sentakan kepala horor patah-patah (gaya Jacob's Ladder / P.T.: sudut patah acak setiap ~0.06s + tremor!)
			local thrash = (el >= 0.08) and 1 or (el / 0.08)
			local snapIdx = math.floor(el * 16.0)
			local snapRoll = math.sin(snapIdx * 12.9898) * math.rad(25.0) * thrash
			local snapYaw = math.cos(snapIdx * 78.233) * math.rad(16.0) * thrash
			local snapPitch = math.sin(snapIdx * 43.17) * math.rad(10.0) * thrash
			local lungeW = -math.rad(15.0 + 6.0 * math.min(1, el / 0.16))

			setJsMotor("Root", CFrame.new(math.sin(el * 42.0) * 0.12 * thrash, -0.30 + math.cos(el * 49.0) * 0.10 * thrash, 0))
			setJsMotor("Waist", CFrame.Angles(lungeW + math.sin(el * 44.0) * math.rad(3.5) * thrash, snapYaw * 0.35, snapRoll * 0.25))
			setJsMotor("Neck", CFrame.Angles(
				math.rad(10.0) + snapPitch + math.sin(el * 74.0) * math.rad(5.0) * thrash,
				snapYaw + math.sin(el * 63.0) * math.rad(6.0) * thrash,
				snapRoll + math.cos(el * 57.0) * math.rad(7.0) * thrash
			))
			-- Kedua tangan bertulang mengapit & mencakar di sisi kiri/kanan depan wajah
			local grabReach = math.min(1, el / 0.12)
			setJsMotor("LeftShoulder", CFrame.fromEulerAnglesYXZ(
				math.rad(110.0 * grabReach) + math.sin(el * 40.0) * math.rad(11.0) * thrash,
				math.rad(-60.0 * grabReach) + math.cos(el * 35.0) * math.rad(8.0) * thrash,
				math.rad(-20.0 * grabReach)
			))
			setJsMotor("RightShoulder", CFrame.fromEulerAnglesYXZ(
				math.rad(40.0 * grabReach) - math.sin(el * 43.0) * math.rad(11.0) * thrash,
				math.rad(40.0 * grabReach) - math.cos(el * 32.0) * math.rad(8.0) * thrash,
				math.rad(20.0 * grabReach)
			))
			setJsMotor("LeftElbow", CFrame.Angles(math.rad(48.0) + math.sin(el * 48.0) * math.rad(15.0) * thrash, 0, 0))
			setJsMotor("RightElbow", CFrame.Angles(math.rad(110.0) + math.cos(el * 51.0) * math.rad(15.0) * thrash, 0, 0))
			setJsMotor("LeftWrist", CFrame.Angles(math.rad(-25.0) + math.sin(el * 56.0) * math.rad(18.0) * thrash, 0, math.sin(el * 44.0) * math.rad(14.0)))
			setJsMotor("RightWrist", CFrame.Angles(math.rad(-25.0) + math.cos(el * 59.0) * math.rad(18.0) * thrash, 0, -math.sin(el * 46.0) * math.rad(14.0)))

			-- Kunci kamera tepat ke wajah pucat cekung + getaran panik ganas
			local liveHeadPos = headPart and headPart.Position or eyeCenter
			local lookTarget = liveHeadPos + Vector3.new(0, -0.10, 0)
			local baseCamPos = liveHeadPos + faceFwd * distCam + Vector3.new(0, -0.24, 0)

			local shX = math.sin(el * 71.0) * 0.22 * thrash
			local shY = math.cos(el * 67.0) * 0.20 * thrash
			local shRoll = math.sin(el * 47.0) * math.rad(15.0) * thrash + snapRoll * 0.22
			local shPitch = math.cos(el * 53.0) * math.rad(7.0) * thrash
			cam.FieldOfView = fovNow
			cam.CFrame = CFrame.lookAt(baseCamPos, lookTarget) * CFrame.new(shX, shY, 0) * CFrame.Angles(shPitch, 0, shRoll)

			-- Strobo DARK HORROR 3-kondisi:
			-- 1) Kedip gelap total subliminal (~0.036s tiap ~0.16s): semua lampu MATI -> hanya 2 titik mata menatap di gelap pekat!
			-- 2) Kilat pucat mayat setengah bayangan (lampu miring bawah dagu bolak-balik kiri/kanan!)
			-- 3) Bayangan merah darah gelap pekat!
			local sideSign = ((snapIdx % 2) == 0) and -1 or 1
			lampHolder.Position = liveHeadPos + faceFwd * 2.25 + Vector3.new(sideSign * 0.60, -0.85, 0)
			local flickerDark = (el > 0.16 and el < 1.05) and ((el % 0.16) < 0.036)
			local strobeCorpse = (not flickerDark) and (math.sin(el * 54.0) > 0.15)

			if flickerDark then
				plPucat.Brightness = 0
				plMerah.Brightness = 0
				if plTanganKiri then plTanganKiri.Brightness = 0 end
				if plTanganKanan then plTanganKanan.Brightness = 0 end
				chaseRedCC.Contrast = 0.55
				chaseRedCC.Saturation = -0.90
				chaseRedCC.Brightness = -0.18
				chaseRedCC.TintColor = Color3.fromRGB(165, 22, 18)
				for _, ep in ipairs(mataPinpoint) do
					ep.Color = Color3.fromRGB(255, 22, 14) -- titik mata merah menyala tajam di kegelapan total!
				end
			elseif strobeCorpse then
				plPucat.Brightness = 5.8
				plMerah.Brightness = 2.0
				if plTanganKiri then plTanganKiri.Color = Color3.fromRGB(190, 205, 220); plTanganKiri.Brightness = 2.8 end
				if plTanganKanan then plTanganKanan.Color = Color3.fromRGB(190, 205, 220); plTanganKanan.Brightness = 2.8 end
				chaseRedCC.Contrast = 0.44
				chaseRedCC.Saturation = -0.84
				chaseRedCC.Brightness = -0.02
				chaseRedCC.TintColor = Color3.fromRGB(212, 220, 232)
				for _, ep in ipairs(mataPinpoint) do
					ep.Color = Color3.fromRGB(255, 232, 224)
				end
			else
				plPucat.Brightness = 1.2
				plMerah.Brightness = 7.2
				if plTanganKiri then plTanganKiri.Color = Color3.fromRGB(220, 28, 22); plTanganKiri.Brightness = 2.4 end
				if plTanganKanan then plTanganKanan.Color = Color3.fromRGB(220, 28, 22); plTanganKanan.Brightness = 2.4 end
				chaseRedCC.Contrast = 0.50
				chaseRedCC.Saturation = 0.18
				chaseRedCC.Brightness = -0.04
				chaseRedCC.TintColor = Color3.fromRGB(228, 34, 28)
				for _, ep in ipairs(mataPinpoint) do
					ep.Color = Color3.fromRGB(255, 36, 24)
				end
			end

			for _, f in ipairs(tepiVignette) do
				f.BackgroundColor3 = Color3.fromRGB(8, 0, 2)
				f.BackgroundTransparency = flickerDark and 0.02 or 0.10
			end

			-- Banting ke layar hitam pekat pada 1.12s..1.24s (tepat sebelum teleport server 1.28s!)
			if el >= 1.10 then
				local bU = math.clamp((el - 1.10) / 0.14, 0, 1)
				layarHitamJumpscare.BackgroundTransparency = 1 - bU
			end
		end)
	elseif aksi == "tahap1_begu_sorotan_awal" and type(arg) == "table" then
		local bg = arg.begu or workspace:FindFirstChild("BeguGanjangAula", true)
		if bg then pasangAnimBeguJikaAda(bg) end
		local durasi = math.clamp(tonumber(arg.durasi) or 1.75, 1.1, 2.0)

		local hGuiS = pGui:FindFirstChild("HorrorDepartureGui")
		local ktS = hGuiS and hGuiS:FindFirstChild("KartuTujuan")
		if ktS and ktS:IsA("GuiObject") then ktS.Visible = false end

		idSorotanBegu += 1
		local myId = idSorotanBegu
		sedangSorotanBegu = true
		local t0 = os.clock()

		mainkanPotonganSfx(SFX_LANGKAH_BERAT_BEGU, 0.42, 0.66, 0, 0.65, true)
		mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, 0.34, 0.48, 0, 0.50, false, "thud")

		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if not cam or not hrp then
			sedangSorotanBegu = false
			return
		end

		local cfAwal = cam.CFrame
		local fovAwal = 70
		local fovZoom = 54
		cam.CameraType = Enum.CameraType.Scriptable

		local function smoothstep(x)
			x = math.clamp(x, 0, 1)
			return x * x * (3 - 2 * x)
		end

		local connSorot
		connSorot = RunService.RenderStepped:Connect(function()
			local el = os.clock() - t0
			if idSorotanBegu ~= myId or el >= durasi or not (kar and kar.Parent) then
				if connSorot then connSorot:Disconnect(); connSorot = nil end
				sedangSorotanBegu = false
				if ktS and ktS.Parent then ktS.Visible = true end
				if cam then
					cam.FieldOfView = fovAwal
					cam.CameraType = Enum.CameraType.Custom
					if hum then cam.CameraSubject = hum end
				end
				return
			end

			local bNow = beguAulaAktif or workspace:FindFirstChild("BeguGanjangAula", true)
			if bNow and not beguAulaAktif then pasangAnimBeguJikaAda(bNow) end

			local eyePos = hrp.Position + Vector3.new(0, 1.5, 0)
			local targetPt = eyePos + cfAwal.LookVector * 32
			if bNow then
				local headP = bNow:FindFirstChild("Head")
				local tubuh = bNow:FindFirstChild("BeguGanjang_Tubuh")
				if headP and headP:IsA("BasePart") then
					targetPt = headP.Position - Vector3.new(0, 0.8, 0)
				elseif tubuh and tubuh:IsA("BasePart") then
					targetPt = tubuh.Position + Vector3.new(0, tubuh.Size.Y * 0.32, 0)
				else
					local bCF = bNow:GetBoundingBox()
					targetPt = bCF.Position + Vector3.new(0, 2.2, 0)
				end
			end
			local cfLookBegu = CFrame.lookAt(eyePos, targetPt)
			local cfBaseNow = CFrame.new(eyePos) * (cfAwal - cfAwal.Position)

			local w
			if el < 0.45 then
				w = smoothstep(el / 0.45)
			elseif el < (durasi - 0.35) then
				w = 1
			else
				w = 1 - smoothstep((el - (durasi - 0.35)) / 0.35)
			end

			-- Menoleh sedikit (78% ke arah sosok) dan zoom halus 70 -> 54 -> 70
			cam.CFrame = cfBaseNow:Lerp(cfLookBegu, w * 0.78)
			cam.FieldOfView = fovAwal + (fovZoom - fovAwal) * w
		end)
	elseif aksi == "tahap1_trailer_muncul_begu" and type(arg) == "table" then
		local bg = arg.begu or workspace:FindFirstChild("BeguGanjangAula", true)
		if bg then pasangAnimBeguJikaAda(bg) end
		local durasi = math.clamp(tonumber(arg.durasi) or 3.9, 2.5, 5.0)
		local camStartPos = typeof(arg.camStartPos) == "Vector3" and arg.camStartPos or nil
		local fokusPos = typeof(arg.fokusPos) == "Vector3" and arg.fokusPos or nil
		local kabutPos = typeof(arg.kabutPos) == "Vector3" and arg.kabutPos or fokusPos
		local arahLari = typeof(arg.arahLari) == "Vector3" and arg.arahLari or nil
		local arahDepan = typeof(arg.arahDepan) == "Vector3" and arg.arahDepan or nil

		idSorotanBegu += 1
		local myId = idSorotanBegu
		sedangSorotanBegu = true
		local t0 = os.clock()

		local hGuiT = pGui:FindFirstChild("HorrorDepartureGui")
		local ktT = hGuiT and hGuiT:FindFirstChild("KartuTujuan")
		if ktT and ktT:IsA("GuiObject") then ktT.Visible = false end

		-- Bar letterbox sinematik atas & bawah ala trailer horor
		local barAtas = gui:FindFirstChild("BarSinemaTrailerAtas")
		if not barAtas then
			barAtas = Instance.new("Frame", gui)
			barAtas.Name = "BarSinemaTrailerAtas"
			barAtas.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			barAtas.BorderSizePixel = 0
			barAtas.ZIndex = 88
		end
		local barBawah = gui:FindFirstChild("BarSinemaTrailerBawah")
		if not barBawah then
			barBawah = Instance.new("Frame", gui)
			barBawah.Name = "BarSinemaTrailerBawah"
			barBawah.AnchorPoint = Vector2.new(0, 1)
			barBawah.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			barBawah.BorderSizePixel = 0
			barBawah.ZIndex = 88
		end
		barAtas.Size = UDim2.fromScale(1, 0); barAtas.Position = UDim2.fromScale(0, 0); barAtas.Visible = true
		barBawah.Size = UDim2.fromScale(1, 0); barBawah.Position = UDim2.fromScale(0, 1); barBawah.Visible = true
		TweenService:Create(barAtas, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 0.115) }):Play()
		TweenService:Create(barBawah, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 0.115) }):Play()

		-- Efek suara trailer horor bertahap (0.0s boom asap -> 1.15s ketegangan naik -> 2.65s hantaman & teriakan!)
		mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, 0.82, 0.42, 0, 1.4, true, "thud")
		mainkanPotonganSfx(SFX_LANGKAH_BERAT_BEGU, 0.58, 0.56, 0, 1.1, true)
		task.delay(1.15, function()
			if idSorotanBegu ~= myId then return end
			mainkanSfx("rbxassetid://9116604303", 0.65, 0.58, true)
		end)
		task.delay(2.62, function()
			if idSorotanBegu ~= myId then return end
			mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, 0.95, 0.52, 0, 1.1, true, "thud")
			mainkanSfx("rbxassetid://9119992790", 0.92, 0.62, true)
			flashTangkap.BackgroundColor3 = Color3.fromRGB(145, 6, 10)
			flashTangkap.BackgroundTransparency = 0.28
			flashTangkap.Visible = true
			TweenService:Create(flashTangkap, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
			}):Play()
		end)

		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if not cam or not hrp then
			sedangSorotanBegu = false
			barAtas.Visible = false; barBawah.Visible = false
			return
		end

		cam.CameraType = Enum.CameraType.Scriptable
		vignetteMerah.Visible = true

		local function smoothstep(x)
			x = math.clamp(x, 0, 1)
			return x * x * (3 - 2 * x)
		end

		local connTrailer
		connTrailer = RunService.RenderStepped:Connect(function()
			local el = os.clock() - t0
			if ktT and ktT.Parent and ktT.Visible then ktT.Visible = false end
			if idSorotanBegu ~= myId or el >= durasi or not (kar and kar.Parent) then
				if connTrailer then connTrailer:Disconnect(); connTrailer = nil end
				sedangSorotanBegu = false
				if ktT and ktT.Parent then ktT.Visible = true end
				TweenService:Create(barAtas, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromScale(1, 0) }):Play()
				TweenService:Create(barBawah, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromScale(1, 0) }):Play()
				task.delay(0.30, function()
					if barAtas then barAtas.Visible = false end
					if barBawah then barBawah.Visible = false end
				end)
				if cam then
					cam.FieldOfView = 70
					local dirDepan = arahDepan
					if (not dirDepan or dirDepan.Magnitude < 0.001) and arahLari and hrp and hrp.Parent then
						local delta = Vector3.new(arahLari.X - hrp.Position.X, 0, arahLari.Z - hrp.Position.Z)
						if delta.Magnitude > 0.001 then dirDepan = delta.Unit end
					end
					if dirDepan and dirDepan.Magnitude > 0.001 then
						dirDepan = Vector3.new(dirDepan.X, 0, dirDepan.Z).Unit
					end
					if _G._AturKameraFirstPerson and dirDepan then
						_G._AturKameraFirstPerson(true, { paksaCustom = true, arahPandang = dirDepan })
					else
						if dirDepan and hrp and hrp.Parent then
							local mata = hrp.Position + Vector3.new(0, 1.5, 0)
							local cfDepan = CFrame.lookAt(mata, mata + dirDepan)
							cam.CFrame = cfDepan
							cam.Focus = cfDepan
							hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dirDepan)
						end
						if hum then cam.CameraSubject = hum end
						cam.CameraType = Enum.CameraType.Custom
					end
				end
				-- Tampilkan peringatan cepat ala trailer saat mulai dikejar
				if idSorotanBegu == myId then
					local bannerLari = gui:FindFirstChild("BannerLariPelarian")
					if not bannerLari then
						bannerLari = Instance.new("TextLabel", gui)
						bannerLari.Name = "BannerLariPelarian"
						bannerLari.AnchorPoint = Vector2.new(0.5, 0)
						bannerLari.Position = UDim2.fromScale(0.5, 0.16)
						bannerLari.Size = UDim2.fromOffset(420, 44)
						bannerLari.BackgroundTransparency = 1
						bannerLari.Font = Enum.Font.GothamBlack
						bannerLari.TextScaled = true
						bannerLari.TextColor3 = Color3.fromRGB(255, 58, 48)
						bannerLari.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
						bannerLari.TextStrokeTransparency = 0.2
						bannerLari.ZIndex = 89
					end
					bannerLari.Text = "LARI!! MENUJU LORONG KE ATAS!!"
					bannerLari.TextTransparency = 0
					bannerLari.Visible = true
					task.delay(2.4, function()
						if bannerLari and bannerLari.Parent then
							TweenService:Create(bannerLari, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 }):Play()
							task.delay(0.55, function()
								if bannerLari then bannerLari.Visible = false end
							end)
						end
					end)
				end
				return
			end

			local bNow = bg or workspace:FindFirstChild("BeguGanjangAula", true)
			if bNow and not beguAulaAktif then pasangAnimBeguJikaAda(bNow) end

			local baseStart = camStartPos or (hrp.Position + Vector3.new(-2, 1.6, 1))
			local lookSmoke = kabutPos or (baseStart + Vector3.new(12, -1, 0))
			local lookFace = fokusPos or (lookSmoke + Vector3.new(0, 5.2, 0))
			if bNow and bNow.Parent then
				local headP = bNow:FindFirstChild("Head")
				local tubuh = bNow:FindFirstChild("BeguGanjang_Tubuh")
				if headP and headP:IsA("BasePart") then
					lookFace = headP.Position - Vector3.new(0, 0.4, 0)
				elseif tubuh and tubuh:IsA("BasePart") then
					lookFace = tubuh.Position + Vector3.new(0, tubuh.Size.Y * 0.34, 0)
				else
					local bCF = bNow:GetBoundingBox()
					lookFace = bCF.Position + Vector3.new(0, 2.5, 0)
				end
			end

			local camPos, lookAtPt, fov, rollRad, shakeAmp
			if el < 1.15 then
				-- Fase 1: Low-angle menatap asap gelap yang mulai menyembur dari lantai Bengkel B-03
				local u = smoothstep(el / 1.15)
				camPos = baseStart + Vector3.new(u * 1.4, -0.5 + u * 0.3, math.sin(el * 2.2) * 0.2)
				lookAtPt = lookSmoke:Lerp(lookSmoke + Vector3.new(0, 2.2, 0), u)
				fov = 66 - u * 4
				rollRad = math.rad(-2.0 * u)
				shakeAmp = 0.04 + u * 0.05
			elseif el < 2.65 then
				-- Fase 2: Dolly-in dramatis + Dutch-tilt mengikuti Begu Ganjang bangkit pelan dari kepulan asap
				local u = smoothstep((el - 1.15) / 1.50)
				camPos = baseStart + Vector3.new(1.4 + u * 2.6, -0.2 + u * 1.1, -u * 0.6)
				lookAtPt = (lookSmoke + Vector3.new(0, 2.2, 0)):Lerp(lookFace, u)
				fov = 62 - u * 15
				rollRad = math.rad(-2.0 - u * 3.8)
				shakeAmp = 0.08 + u * 0.06
			else
				-- Fase 3: Impact reveal! Snap-zoom & guncangan kuat saat Begu Ganjang menerjang maju
				local u = smoothstep((el - 2.65) / math.max(0.1, durasi - 2.65))
				camPos = baseStart + Vector3.new(4.0 - u * 1.4, 0.9, -0.6)
				lookAtPt = lookFace
				fov = 47 - math.sin(u * math.pi) * 7
				rollRad = math.rad(-5.8 + u * 8.5)
				shakeAmp = 0.34 * (1 - u * 0.45)
			end

			local shakeVec = Vector3.new(
				(math.random() - 0.5) * 2 * shakeAmp,
				(math.random() - 0.5) * 2 * shakeAmp,
				(math.random() - 0.5) * 2 * shakeAmp * 0.5
			)
			cam.CFrame = CFrame.lookAt(camPos + shakeVec, lookAtPt) * CFrame.Angles(0, 0, rollRad)
			cam.FieldOfView = fov
		end)
	elseif aksi == "tahap1_begu_hilang_lorong" then
		-- Suara asap lenyap & gema menjauh saat Begu Ganjang menghilang di mulut lorong naik
		mainkanSfx("rbxassetid://9119992790", 0.52, 0.44, true)
		pulihkanLampuAula()
	end
end)

-- =====================================================================
-- MODE MENONTON TEMAN (SPECTATOR) SAAT PEMAIN MATI TERTANGKAP SETAN
-- =====================================================================
local sedangMenonton = false
local daftarTargetTonton = {}
local idxTargetTonton = 1
local connTontonCam = nil

local panelTonton = Instance.new("Frame", gui)
panelTonton.Name = "PanelMenontonTeman"
panelTonton.AnchorPoint = Vector2.new(0.5, 1)
panelTonton.Position = UDim2.new(0.5, 0, 1, -20)
panelTonton.Size = UDim2.fromOffset(340, 118)
panelTonton.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
panelTonton.BackgroundTransparency = 0.14
panelTonton.BorderSizePixel = 0
panelTonton.Visible = false
panelTonton.ZIndex = 85
Instance.new("UICorner", panelTonton).CornerRadius = UDim.new(0, 10)
local stTonton = Instance.new("UIStroke", panelTonton)
stTonton.Color = Color3.fromRGB(168, 42, 42); stTonton.Thickness = 1.6

local lblStatusMati = Instance.new("TextLabel", panelTonton)
lblStatusMati.Size = UDim2.new(1, -16, 0, 18)
lblStatusMati.Position = UDim2.fromOffset(8, 5)
lblStatusMati.BackgroundTransparency = 1
lblStatusMati.Font = Enum.Font.GothamBold
lblStatusMati.TextSize = 11
lblStatusMati.TextColor3 = Color3.fromRGB(238, 86, 80)
lblStatusMati.Text = "KAMU TERTANGKAP · MODE MENONTON"
lblStatusMati.ZIndex = 86

local btnPrevTonton = Instance.new("TextButton", panelTonton)
btnPrevTonton.Name = "BtnPrevTeman"
btnPrevTonton.Position = UDim2.fromOffset(10, 26)
btnPrevTonton.Size = UDim2.fromOffset(32, 26)
btnPrevTonton.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
btnPrevTonton.Font = Enum.Font.GothamBold
btnPrevTonton.TextSize = 14
btnPrevTonton.TextColor3 = Color3.fromRGB(242, 236, 224)
btnPrevTonton.Text = "<"
btnPrevTonton.ZIndex = 86
Instance.new("UICorner", btnPrevTonton).CornerRadius = UDim.new(0, 6)

local btnNextTonton = Instance.new("TextButton", panelTonton)
btnNextTonton.Name = "BtnNextTeman"
btnNextTonton.AnchorPoint = Vector2.new(1, 0)
btnNextTonton.Position = UDim2.new(1, -10, 0, 26)
btnNextTonton.Size = UDim2.fromOffset(32, 26)
btnNextTonton.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
btnNextTonton.Font = Enum.Font.GothamBold
btnNextTonton.TextSize = 14
btnNextTonton.TextColor3 = Color3.fromRGB(242, 236, 224)
btnNextTonton.Text = ">"
btnNextTonton.ZIndex = 86
Instance.new("UICorner", btnNextTonton).CornerRadius = UDim.new(0, 6)

local lblNamaTeman = Instance.new("TextLabel", panelTonton)
lblNamaTeman.Name = "NamaTemanDitonton"
lblNamaTeman.Position = UDim2.fromOffset(48, 26)
lblNamaTeman.Size = UDim2.new(1, -96, 0, 26)
lblNamaTeman.BackgroundTransparency = 1
lblNamaTeman.Font = Enum.Font.GothamBold
lblNamaTeman.TextSize = 14
lblNamaTeman.TextTruncate = Enum.TextTruncate.AtEnd
lblNamaTeman.TextColor3 = Color3.fromRGB(248, 244, 236)
lblNamaTeman.Text = "Menonton..."
lblNamaTeman.ZIndex = 86

local lblHintTonton = Instance.new("TextLabel", panelTonton)
lblHintTonton.Size = UDim2.new(1, -16, 0, 14)
lblHintTonton.Position = UDim2.fromOffset(8, 54)
lblHintTonton.BackgroundTransparency = 1
lblHintTonton.Font = Enum.Font.Gotham
lblHintTonton.TextSize = 10
lblHintTonton.TextColor3 = Color3.fromRGB(178, 182, 192)
lblHintTonton.Text = "Klik < / > atau tekan [Q] / [E] untuk ganti teman"
lblHintTonton.ZIndex = 86

-- Tombol Hidup Lagi (15 Robux) langsung di panel menonton Mabar (spawn paling depan sedikit dari teman saat kejar-kejaran!)
local btnTontonHidup = Instance.new("TextButton", panelTonton)
btnTontonHidup.Name = "BtnTontonHidupLagi"
btnTontonHidup.AnchorPoint = Vector2.new(0.5, 1)
btnTontonHidup.Position = UDim2.new(0.5, 0, 1, -9)
btnTontonHidup.Size = UDim2.new(1, -24, 0, 34)
btnTontonHidup.BackgroundColor3 = Color3.fromRGB(32, 162, 80)
btnTontonHidup.AutoButtonColor = false
btnTontonHidup.Text = ""
btnTontonHidup.ZIndex = 87
Instance.new("UICorner", btnTontonHidup).CornerRadius = UDim.new(0, 8)
local gradTontonHidup = Instance.new("UIGradient", btnTontonHidup)
gradTontonHidup.Rotation = 90
gradTontonHidup.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 202, 100)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(28, 148, 72)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 106, 50)),
})
local stBtnTontonHidup = Instance.new("UIStroke", btnTontonHidup)
stBtnTontonHidup.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stBtnTontonHidup.Color = Color3.fromRGB(255, 222, 82)
stBtnTontonHidup.Thickness = 1.6

local lblTontonHidup = Instance.new("TextLabel", btnTontonHidup)
lblTontonHidup.AnchorPoint = Vector2.new(0, 0.5)
lblTontonHidup.Position = UDim2.new(0, 14, 0.5, 0)
lblTontonHidup.Size = UDim2.new(1, -92, 0, 22)
lblTontonHidup.BackgroundTransparency = 1
lblTontonHidup.Font = Enum.Font.GothamBlack
lblTontonHidup.TextSize = 13
lblTontonHidup.TextXAlignment = Enum.TextXAlignment.Left
lblTontonHidup.TextColor3 = Color3.fromRGB(255, 255, 255)
lblTontonHidup.Text = "HIDUP LAGI SEKARANG"
lblTontonHidup.ZIndex = 88

local kapsulTontonRobux = Instance.new("Frame", btnTontonHidup)
kapsulTontonRobux.AnchorPoint = Vector2.new(1, 0.5)
kapsulTontonRobux.Position = UDim2.new(1, -8, 0.5, 0)
kapsulTontonRobux.Size = UDim2.fromOffset(58, 24)
kapsulTontonRobux.BackgroundColor3 = Color3.fromRGB(14, 48, 26)
kapsulTontonRobux.BorderSizePixel = 0
kapsulTontonRobux.ZIndex = 88
Instance.new("UICorner", kapsulTontonRobux).CornerRadius = UDim.new(0, 6)
local stKapTonton = Instance.new("UIStroke", kapsulTontonRobux)
stKapTonton.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stKapTonton.Color = Color3.fromRGB(255, 224, 86)
stKapTonton.Thickness = 1.2

local ikonRobuxTonton = Instance.new("ImageLabel", kapsulTontonRobux)
ikonRobuxTonton.AnchorPoint = Vector2.new(0, 0.5)
ikonRobuxTonton.Position = UDim2.new(0, 7, 0.5, 0)
ikonRobuxTonton.Size = UDim2.fromOffset(15, 15)
ikonRobuxTonton.BackgroundTransparency = 1
ikonRobuxTonton.Image = "rbxasset://textures/ui/common/robux@3x.png"
ikonRobuxTonton.ImageColor3 = Color3.fromRGB(255, 226, 76)
ikonRobuxTonton.ScaleType = Enum.ScaleType.Fit
ikonRobuxTonton.ZIndex = 89

local lblHargaTonton = Instance.new("TextLabel", kapsulTontonRobux)
lblHargaTonton.AnchorPoint = Vector2.new(0, 0.5)
lblHargaTonton.Position = UDim2.new(0, 26, 0.5, 0)
lblHargaTonton.Size = UDim2.new(1, -28, 0, 18)
lblHargaTonton.BackgroundTransparency = 1
lblHargaTonton.Font = Enum.Font.GothamBlack
lblHargaTonton.TextSize = 13
lblHargaTonton.TextXAlignment = Enum.TextXAlignment.Left
lblHargaTonton.TextColor3 = Color3.fromRGB(255, 232, 96)
lblHargaTonton.Text = "15"
lblHargaTonton.ZIndex = 89

local kunciKlikTontonHidup = false
btnTontonHidup.Activated:Connect(function()
	if not sedangMenonton or kunciKlikTontonHidup then return end
	kunciKlikTontonHidup = true
	lblTontonHidup.Text = "MEMPROSES..."
	remoteCerita:FireServer("mati_beli_hidup_lagi")
	task.delay(2.0, function()
		kunciKlikTontonHidup = false
		if sedangMenonton then
			lblTontonHidup.Text = "HIDUP LAGI SEKARANG"
		end
	end)
end)

local function saringTargetHidup(listMasuk)
	local bersih = {}
	for _, pl in ipairs(listMasuk or {}) do
		if typeof(pl) == "Instance" and pl:IsA("Player") and pl.Parent == Players and pl ~= pemain then
			table.insert(bersih, pl)
		end
	end
	return bersih
end

local function gantiTargetMenonton(delta)
	if not sedangMenonton or #daftarTargetTonton == 0 then return end
	idxTargetTonton = ((idxTargetTonton - 1 + delta) % #daftarTargetTonton) + 1
	local tgt = daftarTargetTonton[idxTargetTonton]
	if tgt then
		lblNamaTeman.Text = tgt.DisplayName
	end
end

local function hentikanModeMenonton()
	sedangMenonton = false
	table.clear(daftarTargetTonton)
	panelTonton.Visible = false
	if connTontonCam then
		connTontonCam:Disconnect()
		connTontonCam = nil
	end
	local cam = workspace.CurrentCamera
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
end

btnPrevTonton.Activated:Connect(function() gantiTargetMenonton(-1) end)
btnNextTonton.Activated:Connect(function() gantiTargetMenonton(1) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp or not sedangMenonton then return end
	if inp.KeyCode == Enum.KeyCode.Q then
		gantiTargetMenonton(-1)
	elseif inp.KeyCode == Enum.KeyCode.E then
		gantiTargetMenonton(1)
	end
end)

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "tahap1_spectate_mulai" and type(arg) == "table" then
		daftarTargetTonton = saringTargetHidup(arg.daftarTarget)
		if #daftarTargetTonton == 0 then
			hentikanModeMenonton()
			return
		end
		sedangMenonton = true
		kunciKlikTontonHidup = false
		btnTontonHidup.Visible = (arg.bolehBeliHidupLagi == true)
		lblTontonHidup.Text = "HIDUP LAGI SEKARANG"
		if tonumber(arg.hargaRobux) then
			lblHargaTonton.Text = tostring(tonumber(arg.hargaRobux))
		end
		idxTargetTonton = math.clamp(idxTargetTonton, 1, #daftarTargetTonton)
		lblNamaTeman.Text = daftarTargetTonton[idxTargetTonton].DisplayName
		panelTonton.Visible = true
		btnPrevTonton.Visible = (#daftarTargetTonton > 1)
		btnNextTonton.Visible = (#daftarTargetTonton > 1)
		lblHintTonton.Text = (#daftarTargetTonton > 1)
			and "Klik < / > atau tekan [Q] / [E] untuk ganti teman"
			or "Menunggu rekan menyelesaikan pengejaran..."

		if not connTontonCam then
			connTontonCam = RunService.RenderStepped:Connect(function()
				if not sedangMenonton or sedangJumpscareBegu then return end
				-- Bersihkan teman yang keluar game
				for i = #daftarTargetTonton, 1, -1 do
					local pl = daftarTargetTonton[i]
					if not (pl and pl.Parent == Players) then
						table.remove(daftarTargetTonton, i)
					end
				end
				if #daftarTargetTonton == 0 then
					hentikanModeMenonton()
					return
				end
				if idxTargetTonton > #daftarTargetTonton then idxTargetTonton = 1 end
				local tgt = daftarTargetTonton[idxTargetTonton]
				local tKar = tgt and tgt.Character
				local tHum = tKar and tKar:FindFirstChildOfClass("Humanoid")
				local cam = workspace.CurrentCamera
				if cam and tHum then
					if cam.CameraType ~= Enum.CameraType.Custom then
						cam.CameraType = Enum.CameraType.Custom
					end
					if cam.CameraSubject ~= tHum then
						cam.CameraSubject = tHum
					end
					if lblNamaTeman.Text ~= tgt.DisplayName then
						lblNamaTeman.Text = tgt.DisplayName
					end
				end
			end)
		end
	elseif aksi == "tahap1_spectate_selesai" or aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		hentikanModeMenonton()
	end
end)

-- =====================================================================
-- LAYAR ANIMASI "KAMU MATI" (KIRI: KEMBALI KE LOBI | KANAN: HIDUP LAGI 20 ROBUX)
-- =====================================================================
local layarMati = Instance.new("Frame", gui)
layarMati.Name = "LayarKamuMati"
layarMati.Size = UDim2.fromScale(1, 1)
layarMati.BackgroundColor3 = Color3.fromRGB(5, 3, 5)
layarMati.BackgroundTransparency = 1
layarMati.BorderSizePixel = 0
layarMati.Visible = false
layarMati.ZIndex = 97

local gradMati = Instance.new("UIGradient", layarMati)
gradMati.Rotation = 90
gradMati.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 4, 8)),
	ColorSequenceKeypoint.new(0.45, Color3.fromRGB(6, 4, 6)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(6, 4, 6)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(42, 5, 9)),
})

local wadahMati = Instance.new("Frame", layarMati)
wadahMati.Name = "WadahKontenMati"
wadahMati.AnchorPoint = Vector2.new(0.5, 0.5)
wadahMati.Position = UDim2.fromScale(0.5, 0.48)
wadahMati.Size = UDim2.fromOffset(520, 290)
wadahMati.BackgroundTransparency = 1
wadahMati.ZIndex = 98

local judulMati = Instance.new("TextLabel", wadahMati)
judulMati.Name = "TeksKamuMati"
judulMati.AnchorPoint = Vector2.new(0.5, 0.5)
judulMati.Position = UDim2.new(0.5, 0, 0, 52)
judulMati.Size = UDim2.fromOffset(480, 76)
judulMati.BackgroundTransparency = 1
judulMati.Font = Enum.Font.Antique
judulMati.TextScaled = true
judulMati.TextColor3 = Color3.fromRGB(228, 34, 34)
judulMati.TextTransparency = 1
judulMati.Text = "KAMU MATI"
judulMati.ZIndex = 99
local stJudulMati = Instance.new("UIStroke", judulMati)
stJudulMati.Color = Color3.fromRGB(56, 4, 6); stJudulMati.Thickness = 2.6; stJudulMati.Transparency = 1
local skalaJudulMati = Instance.new("UIScale", judulMati)
skalaJudulMati.Scale = 1.34

local garisMati = Instance.new("Frame", wadahMati)
garisMati.Name = "GarisMerahMati"
garisMati.AnchorPoint = Vector2.new(0.5, 0.5)
garisMati.Position = UDim2.new(0.5, 0, 0, 98)
garisMati.Size = UDim2.fromOffset(0, 2)
garisMati.BackgroundColor3 = Color3.fromRGB(214, 34, 38)
garisMati.BackgroundTransparency = 0.10
garisMati.BorderSizePixel = 0
garisMati.ZIndex = 99

local subMati = Instance.new("TextLabel", wadahMati)
subMati.Name = "SubTeksMati"
subMati.AnchorPoint = Vector2.new(0.5, 0)
subMati.Position = UDim2.new(0.5, 0, 0, 110)
subMati.Size = UDim2.fromOffset(470, 42)
subMati.BackgroundTransparency = 1
subMati.Font = Enum.Font.GothamMedium
subMati.TextSize = 14
subMati.TextWrapped = true
subMati.TextColor3 = Color3.fromRGB(224, 214, 206)
subMati.TextTransparency = 1
subMati.Text = "Jangan biarkan progresmu hilang!\nHidup lagi sekarang & lanjut langsung tanpa mengulang dari lobi."
subMati.ZIndex = 99

local barisBtnMati = Instance.new("Frame", wadahMati)
barisBtnMati.Name = "BarisTombolMati"
barisBtnMati.AnchorPoint = Vector2.new(0.5, 0)
barisBtnMati.Position = UDim2.new(0.5, 0, 0, 206)
barisBtnMati.Size = UDim2.fromOffset(476, 74)
barisBtnMati.BackgroundTransparency = 1
barisBtnMati.ZIndex = 99

-- KIRI: Kembali ke Lobi (ukuran persis sama 228x56)
local btnMatiLobi = Instance.new("TextButton", barisBtnMati)
btnMatiLobi.Name = "BtnMatiKembaliLobi"
btnMatiLobi.AnchorPoint = Vector2.new(0, 0.5)
btnMatiLobi.Position = UDim2.new(0, 0, 0.5, 4)
btnMatiLobi.Size = UDim2.fromOffset(228, 56)
btnMatiLobi.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
btnMatiLobi.BackgroundTransparency = 1
btnMatiLobi.AutoButtonColor = false
btnMatiLobi.Text = ""
btnMatiLobi.Modal = true
btnMatiLobi.ZIndex = 100
Instance.new("UICorner", btnMatiLobi).CornerRadius = UDim.new(0, 10)
local stBtnLobi = Instance.new("UIStroke", btnMatiLobi)
stBtnLobi.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stBtnLobi.Color = Color3.fromRGB(98, 104, 120); stBtnLobi.Thickness = 1.4; stBtnLobi.Transparency = 1
local skalaBtnLobi = Instance.new("UIScale", btnMatiLobi)

local lblLobiUtama = Instance.new("TextLabel", btnMatiLobi)
lblLobiUtama.Size = UDim2.new(1, -12, 0, 22)
lblLobiUtama.Position = UDim2.fromOffset(6, 10)
lblLobiUtama.BackgroundTransparency = 1
lblLobiUtama.Font = Enum.Font.GothamBold
lblLobiUtama.TextSize = 14
lblLobiUtama.TextColor3 = Color3.fromRGB(224, 226, 232)
lblLobiUtama.TextTransparency = 1
lblLobiUtama.Text = "Kembali ke Lobi"
lblLobiUtama.ZIndex = 101

local lblLobiSub = Instance.new("TextLabel", btnMatiLobi)
lblLobiSub.Size = UDim2.new(1, -12, 0, 14)
lblLobiSub.Position = UDim2.fromOffset(6, 33)
lblLobiSub.BackgroundTransparency = 1
lblLobiSub.Font = Enum.Font.Gotham
lblLobiSub.TextSize = 10
lblLobiSub.TextColor3 = Color3.fromRGB(150, 154, 166)
lblLobiSub.TextTransparency = 1
lblLobiSub.Text = "Progres sesi akan direset"
lblLobiSub.ZIndex = 101

-- KANAN: HIDUP LAGI • 15 ROBUX (Ukuran persis sama 228x56, tetap super menarik dengan Logo Robux + badge + shimmer kilau!)
local btnMatiHidup = Instance.new("TextButton", barisBtnMati)
btnMatiHidup.Name = "BtnMatiHidupLagi"
btnMatiHidup.AnchorPoint = Vector2.new(1, 0.5)
btnMatiHidup.Position = UDim2.new(1, 0, 0.5, 4)
btnMatiHidup.Size = UDim2.fromOffset(228, 56)
btnMatiHidup.BackgroundColor3 = Color3.fromRGB(36, 168, 84)
btnMatiHidup.BackgroundTransparency = 1
btnMatiHidup.AutoButtonColor = false
btnMatiHidup.ClipsDescendants = false
btnMatiHidup.Text = ""
btnMatiHidup.Modal = true
btnMatiHidup.ZIndex = 100
Instance.new("UICorner", btnMatiHidup).CornerRadius = UDim.new(0, 10)
local gradHidup = Instance.new("UIGradient", btnMatiHidup)
gradHidup.Rotation = 90
gradHidup.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(54, 204, 102)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(30, 152, 74)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 108, 52)),
})
local stBtnHidup = Instance.new("UIStroke", btnMatiHidup)
stBtnHidup.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stBtnHidup.Color = Color3.fromRGB(255, 222, 82); stBtnHidup.Thickness = 2.2; stBtnHidup.Transparency = 1
local skalaBtnHidup = Instance.new("UIScale", btnMatiHidup)

-- Lapisan kilau shimmer berjalan di dalam tombol Hidup Lagi
local klipKilau = Instance.new("Frame", btnMatiHidup)
klipKilau.Name = "KlipKilau"
klipKilau.Size = UDim2.fromScale(1, 1)
klipKilau.BackgroundTransparency = 1
klipKilau.ClipsDescendants = true
klipKilau.ZIndex = 101
Instance.new("UICorner", klipKilau).CornerRadius = UDim.new(0, 10)

local kilauBar = Instance.new("Frame", klipKilau)
kilauBar.Name = "KilauSweep"
kilauBar.AnchorPoint = Vector2.new(0.5, 0.5)
kilauBar.Position = UDim2.fromScale(-0.35, 0.5)
kilauBar.Size = UDim2.fromScale(0.32, 1.8)
kilauBar.Rotation = 22
kilauBar.BackgroundColor3 = Color3.fromRGB(255, 252, 224)
kilauBar.BackgroundTransparency = 0.72
kilauBar.BorderSizePixel = 0
kilauBar.ZIndex = 101
local gradKilau = Instance.new("UIGradient", kilauBar)
gradKilau.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.45),
	NumberSequenceKeypoint.new(1, 1),
})

-- Badge emas kecil di tepi atas tombol ("★ LANJUT PROGRES")
local badgeLanjut = Instance.new("TextLabel", btnMatiHidup)
badgeLanjut.Name = "BadgeLanjutProgres"
badgeLanjut.AnchorPoint = Vector2.new(0.5, 0.5)
badgeLanjut.Position = UDim2.new(0.5, 0, 0, -2)
badgeLanjut.Size = UDim2.fromOffset(132, 18)
badgeLanjut.BackgroundColor3 = Color3.fromRGB(255, 212, 54)
badgeLanjut.BackgroundTransparency = 1
badgeLanjut.Font = Enum.Font.GothamBlack
badgeLanjut.TextSize = 9
badgeLanjut.TextColor3 = Color3.fromRGB(32, 20, 4)
badgeLanjut.TextTransparency = 1
badgeLanjut.Text = "★ LANJUT PROGRES"
badgeLanjut.ZIndex = 104
Instance.new("UICorner", badgeLanjut).CornerRadius = UDim.new(1, 0)

-- Judul kiri di dalam tombol Hidup Lagi
local lblHidupUtama = Instance.new("TextLabel", btnMatiHidup)
lblHidupUtama.Name = "TeksHidupLagi"
lblHidupUtama.AnchorPoint = Vector2.new(0, 0.5)
lblHidupUtama.Position = UDim2.new(0, 14, 0.5, 2)
lblHidupUtama.Size = UDim2.fromOffset(118, 24)
lblHidupUtama.BackgroundTransparency = 1
lblHidupUtama.Font = Enum.Font.GothamBlack
lblHidupUtama.TextSize = 15
lblHidupUtama.TextXAlignment = Enum.TextXAlignment.Left
lblHidupUtama.TextColor3 = Color3.fromRGB(255, 255, 255)
lblHidupUtama.TextTransparency = 1
lblHidupUtama.Text = "HIDUP LAGI"
lblHidupUtama.ZIndex = 102

-- Kapsul harga di kanan dengan LOGO ROBUX resmi + angka 15!
local kapsulHarga = Instance.new("Frame", btnMatiHidup)
kapsulHarga.Name = "KapsulHargaRobux"
kapsulHarga.AnchorPoint = Vector2.new(1, 0.5)
kapsulHarga.Position = UDim2.new(1, -12, 0.5, 2)
kapsulHarga.Size = UDim2.fromOffset(64, 30)
kapsulHarga.BackgroundColor3 = Color3.fromRGB(14, 48, 26)
kapsulHarga.BackgroundTransparency = 1
kapsulHarga.BorderSizePixel = 0
kapsulHarga.ZIndex = 102
Instance.new("UICorner", kapsulHarga).CornerRadius = UDim.new(0, 8)
local stKapsul = Instance.new("UIStroke", kapsulHarga)
stKapsul.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stKapsul.Color = Color3.fromRGB(255, 224, 86); stKapsul.Thickness = 1.4; stKapsul.Transparency = 1

local ikonRobux = Instance.new("ImageLabel", kapsulHarga)
ikonRobux.Name = "LogoRobux"
ikonRobux.AnchorPoint = Vector2.new(0, 0.5)
ikonRobux.Position = UDim2.new(0, 9, 0.5, 0)
ikonRobux.Size = UDim2.fromOffset(18, 18)
ikonRobux.BackgroundTransparency = 1
ikonRobux.Image = "rbxasset://textures/ui/common/robux@3x.png"
ikonRobux.ImageColor3 = Color3.fromRGB(255, 226, 76)
ikonRobux.ImageTransparency = 1
ikonRobux.ScaleType = Enum.ScaleType.Fit
ikonRobux.ZIndex = 103

local lblHargaRobux = Instance.new("TextLabel", kapsulHarga)
lblHargaRobux.Name = "AngkaHargaRobux"
lblHargaRobux.AnchorPoint = Vector2.new(0, 0.5)
lblHargaRobux.Position = UDim2.new(0, 31, 0.5, 0)
lblHargaRobux.Size = UDim2.new(1, -35, 0, 22)
lblHargaRobux.BackgroundTransparency = 1
lblHargaRobux.Font = Enum.Font.GothamBlack
lblHargaRobux.TextSize = 16
lblHargaRobux.TextXAlignment = Enum.TextXAlignment.Left
lblHargaRobux.TextColor3 = Color3.fromRGB(255, 232, 96)
lblHargaRobux.TextTransparency = 1
lblHargaRobux.Text = "15"
lblHargaRobux.ZIndex = 103

-- Efek hover halus di kedua tombol
btnMatiHidup.MouseEnter:Connect(function()
	TweenService:Create(skalaBtnHidup, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
end)
btnMatiHidup.MouseLeave:Connect(function()
	TweenService:Create(skalaBtnHidup, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
end)
btnMatiLobi.MouseEnter:Connect(function()
	TweenService:Create(skalaBtnLobi, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
end)
btnMatiLobi.MouseLeave:Connect(function()
	TweenService:Create(skalaBtnLobi, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
end)

local kunciKlikMati = false
local idAnimMati = 0
btnMatiLobi.Activated:Connect(function()
	if kunciKlikMati or not layarMati.Visible then return end
	kunciKlikMati = true
	lblLobiUtama.Text = "Kembali ke Lobi..."
	remoteCerita:FireServer("mati_kembali_lobi")
	task.delay(2.0, function() kunciKlikMati = false end)
end)

btnMatiHidup.Activated:Connect(function()
	if kunciKlikMati or not layarMati.Visible then return end
	kunciKlikMati = true
	TweenService:Create(skalaBtnHidup, TweenInfo.new(0.10), { Scale = 0.95 }):Play()
	task.delay(0.12, function()
		TweenService:Create(skalaBtnHidup, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)
	remoteCerita:FireServer("mati_beli_hidup_lagi")
	task.delay(1.2, function() kunciKlikMati = false end)
end)

local function tutupLayarKamuMati()
	idAnimMati += 1
	kunciKlikMati = false
	layarMati.Visible = false
	layarMati.BackgroundTransparency = 1
	lblLobiUtama.Text = "Kembali ke Lobi"
	local hGuiM = pGui:FindFirstChild("HorrorDepartureGui")
	local ktM = hGuiM and hGuiM:FindFirstChild("KartuTujuan")
	if ktM and ktM:IsA("GuiObject") then ktM.Visible = true end
end

local function tampilkanAnimasiKamuMati(hargaRobux)
	idAnimMati += 1
	local curAnimId = idAnimMati
	kunciKlikMati = false
	local hGuiM = pGui:FindFirstChild("HorrorDepartureGui")
	local ktM = hGuiM and hGuiM:FindFirstChild("KartuTujuan")
	if ktM and ktM:IsA("GuiObject") then ktM.Visible = false end
	local h = tonumber(hargaRobux) or 15
	lblHargaRobux.Text = tostring(h)
	lblLobiUtama.Text = "Kembali ke Lobi"

	-- Reset awal untuk animasi masuk dramatis
	layarMati.BackgroundTransparency = 1
	layarMati.Visible = true
	judulMati.TextTransparency = 1
	stJudulMati.Transparency = 1
	skalaJudulMati.Scale = 1.36
	garisMati.Size = UDim2.fromOffset(0, 2)
	subMati.TextTransparency = 1
	barisBtnMati.Position = UDim2.new(0.5, 0, 0, 214)

	btnMatiLobi.BackgroundTransparency = 1; stBtnLobi.Transparency = 1
	lblLobiUtama.TextTransparency = 1; lblLobiSub.TextTransparency = 1

	btnMatiHidup.BackgroundTransparency = 1; stBtnHidup.Transparency = 1
	badgeLanjut.BackgroundTransparency = 1; badgeLanjut.TextTransparency = 1
	lblHidupUtama.TextTransparency = 1
	kapsulHarga.BackgroundTransparency = 1; stKapsul.Transparency = 1
	ikonRobux.ImageTransparency = 1; lblHargaRobux.TextTransparency = 1
	skalaBtnHidup.Scale = 0.94

	for _, snd in ipairs({ sndKejarLoop, sndKejarDrums, sndKejarStrings }) do
		if snd.IsPlaying then snd:Stop() end
		snd.Volume = 0
	end
	mainkanPotonganSfx(SFX_TUMBUKAN_LANTAI_BEGU, 0.85, 0.38, 0, 1.4, true, "thud")

	-- Fase 1: Gelap merambat + judul "KAMU MATI" membanting halus ke tengah
	TweenService:Create(layarMati, TweenInfo.new(0.50, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.04 }):Play()
	TweenService:Create(judulMati, TweenInfo.new(0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
	TweenService:Create(stJudulMati, TweenInfo.new(0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 0.12 }):Play()
	TweenService:Create(skalaJudulMati, TweenInfo.new(0.82, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()

	-- Fase 2: Garis merah melebar & motivasi muncul
	task.delay(0.32, function()
		if idAnimMati ~= curAnimId or not layarMati.Visible then return end
		TweenService:Create(garisMati, TweenInfo.new(0.52, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(330, 2) }):Play()
		TweenService:Create(subMati, TweenInfo.new(0.52, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0.08 }):Play()
	end)

	-- Fase 3: Kedua tombol meluncur naik + loop kilau shimmer pada tombol Hidup Lagi 20 Robux!
	task.delay(0.62, function()
		if idAnimMati ~= curAnimId or not layarMati.Visible then return end
		TweenService:Create(barisBtnMati, TweenInfo.new(0.46, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 178) }):Play()
		TweenService:Create(btnMatiLobi, TweenInfo.new(0.40), { BackgroundTransparency = 0.14 }):Play()
		TweenService:Create(stBtnLobi, TweenInfo.new(0.40), { Transparency = 0.30 }):Play()
		TweenService:Create(lblLobiUtama, TweenInfo.new(0.40), { TextTransparency = 0 }):Play()
		TweenService:Create(lblLobiSub, TweenInfo.new(0.40), { TextTransparency = 0.15 }):Play()

		TweenService:Create(btnMatiHidup, TweenInfo.new(0.42), { BackgroundTransparency = 0.0 }):Play()
		TweenService:Create(stBtnHidup, TweenInfo.new(0.42), { Transparency = 0.05 }):Play()
		TweenService:Create(skalaBtnHidup, TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		TweenService:Create(badgeLanjut, TweenInfo.new(0.42), { BackgroundTransparency = 0.0, TextTransparency = 0 }):Play()
		TweenService:Create(lblHidupUtama, TweenInfo.new(0.42), { TextTransparency = 0 }):Play()
		TweenService:Create(kapsulHarga, TweenInfo.new(0.42), { BackgroundTransparency = 0.12 }):Play()
		TweenService:Create(stKapsul, TweenInfo.new(0.42), { Transparency = 0.15 }):Play()
		TweenService:Create(ikonRobux, TweenInfo.new(0.42), { ImageTransparency = 0 }):Play()
		TweenService:Create(lblHargaRobux, TweenInfo.new(0.42), { TextTransparency = 0 }):Play()

		-- Loop animasi kilau sweep menarik perhatian ke tombol Hidup Lagi
		task.spawn(function()
			while idAnimMati == curAnimId and layarMati.Visible do
				kilauBar.Position = UDim2.fromScale(-0.35, 0.5)
				TweenService:Create(kilauBar, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Position = UDim2.fromScale(1.38, 0.5),
				}):Play()
				task.wait(2.3)
			end
		end)
	end)
end

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "tahap1_tampil_layar_mati" then
		tampilkanAnimasiKamuMati(type(arg) == "table" and arg.hargaRobux or 15)
	elseif aksi == "tahap1_tutup_layar_mati" or aksi == "reset_state_bab_admin" or aksi == "bab9_kembali_lobi" then
		tutupLayarKamuMati()
	end
end)

