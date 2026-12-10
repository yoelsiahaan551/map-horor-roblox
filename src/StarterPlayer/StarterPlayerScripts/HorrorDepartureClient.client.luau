local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")

local kunciSembunyiTas = {}
local function perbaruiStatusTas()
	local camNow = workspace.CurrentCamera
	local sedangCutsceneKam = (camNow ~= nil and camNow.CameraType == Enum.CameraType.Scriptable)
	local adaKunci = (_G._SedangCutsceneZoomLampu == true) or sedangCutsceneKam
	if not adaKunci then
		for _, aktif in pairs(kunciSembunyiTas) do
			if aktif then
				adaKunci = true
				break
			end
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not adaKunci)
	end)
end
_G._AturSembunyiTasUI = function(kunci, sembunyi)
	kunciSembunyiTas[kunci] = sembunyi and true or nil
	perbaruiStatusTas()
end

-- Otomatis sembunyikan item hotbar bawah selama SEMUA cutscene (CameraType == Scriptable) & kembalikan saat selesai
local connCamTypeTas = nil
local function pantauKameraCutsceneTas()
	if connCamTypeTas then connCamTypeTas:Disconnect(); connCamTypeTas = nil end
	local camNow = workspace.CurrentCamera
	if camNow then
		connCamTypeTas = camNow:GetPropertyChangedSignal("CameraType"):Connect(perbaruiStatusTas)
	end
	perbaruiStatusTas()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(pantauKameraCutsceneTas)
pantauKameraCutsceneTas()

local folderRemotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteStatus = folderRemotes:WaitForChild("StatusKeberangkatan")
local remoteSenter = folderRemotes:WaitForChild("AksiSenter")

local panjangSiklusPemandangan = 160

local gui = Instance.new("ScreenGui")
gui.Name = "HorrorDepartureGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 35
gui.Parent = playerGui

local tirai = Instance.new("Frame")
tirai.Name = "TiraiHitam"
tirai.Size = UDim2.fromScale(1, 1)
tirai.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
tirai.BackgroundTransparency = 1
tirai.BorderSizePixel = 0
tirai.ZIndex = 10
tirai.Parent = gui

local labelWaktuLewat = Instance.new("TextLabel")
labelWaktuLewat.Name = "TeksWaktuLewat"
labelWaktuLewat.AnchorPoint = Vector2.new(0.5, 0.5)
labelWaktuLewat.Position = UDim2.fromScale(0.5, 0.5)
labelWaktuLewat.Size = UDim2.new(0.86, 0, 0, 84)
labelWaktuLewat.BackgroundTransparency = 1
labelWaktuLewat.Font = Enum.Font.GothamBold
labelWaktuLewat.TextSize = 38
labelWaktuLewat.TextColor3 = Color3.fromRGB(242, 236, 222)
labelWaktuLewat.TextStrokeColor3 = Color3.fromRGB(4, 6, 10)
labelWaktuLewat.TextStrokeTransparency = 0.25
labelWaktuLewat.TextTransparency = 1
labelWaktuLewat.Text = ""
labelWaktuLewat.ZIndex = 14
labelWaktuLewat.Parent = gui

local kartuSubtitel = Instance.new("Frame")
kartuSubtitel.Name = "KartuSubtitel"
kartuSubtitel.AnchorPoint = Vector2.new(0.5, 1)
kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -62)
kartuSubtitel.Size = UDim2.new(0.84, 0, 0, 68)
kartuSubtitel.AutomaticSize = Enum.AutomaticSize.Y
kartuSubtitel.BackgroundColor3 = Color3.fromRGB(8, 10, 14)
kartuSubtitel.BackgroundTransparency = 1
kartuSubtitel.BorderSizePixel = 0
kartuSubtitel.ZIndex = 12
kartuSubtitel.Parent = gui

local batasUkuranSubtitel = Instance.new("UISizeConstraint")
batasUkuranSubtitel.MinSize = Vector2.new(0, 74)
batasUkuranSubtitel.MaxSize = Vector2.new(1240, 260)
batasUkuranSubtitel.Parent = kartuSubtitel

local paddingSubtitel = Instance.new("UIPadding")
paddingSubtitel.PaddingLeft = UDim.new(0, 14)
paddingSubtitel.PaddingRight = UDim.new(0, 14)
paddingSubtitel.PaddingTop = UDim.new(0, 6)
paddingSubtitel.PaddingBottom = UDim.new(0, 6)
paddingSubtitel.Parent = kartuSubtitel

local layoutSubtitel = Instance.new("UIListLayout")
layoutSubtitel.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutSubtitel.VerticalAlignment = Enum.VerticalAlignment.Center
layoutSubtitel.SortOrder = Enum.SortOrder.LayoutOrder
layoutSubtitel.Parent = kartuSubtitel

local sudutSubtitel = Instance.new("UICorner")
sudutSubtitel.CornerRadius = UDim.new(0, 8)
sudutSubtitel.Parent = kartuSubtitel

local garisSubtitel = Instance.new("UIStroke")
garisSubtitel.Color = Color3.fromRGB(92, 86, 76)
garisSubtitel.Thickness = 1
garisSubtitel.Transparency = 1
garisSubtitel.Enabled = false
garisSubtitel.Parent = kartuSubtitel

local labelSubtitel = Instance.new("TextLabel")
labelSubtitel.Name = "Teks"
labelSubtitel.LayoutOrder = 1
labelSubtitel.Size = UDim2.new(1, 0, 0, 0)
labelSubtitel.Position = UDim2.fromOffset(0, 0)
labelSubtitel.AutomaticSize = Enum.AutomaticSize.Y
labelSubtitel.BackgroundTransparency = 1
labelSubtitel.Font = Enum.Font.GothamMedium
labelSubtitel.TextSize = 21
labelSubtitel.TextWrapped = true
labelSubtitel.TextXAlignment = Enum.TextXAlignment.Center
labelSubtitel.TextYAlignment = Enum.TextYAlignment.Center
labelSubtitel.TextTransparency = 1
labelSubtitel.TextStrokeColor3 = Color3.fromRGB(6, 8, 12)
labelSubtitel.TextStrokeTransparency = 1
labelSubtitel.TextColor3 = Color3.fromRGB(246, 246, 248)
labelSubtitel.Text = ""
labelSubtitel.ZIndex = 13
labelSubtitel.Parent = kartuSubtitel

local strokeTeksSubtitel = Instance.new("UIStroke")
strokeTeksSubtitel.Name = "OutlineTeksSubtitel"
strokeTeksSubtitel.Color = Color3.fromRGB(6, 8, 12)
strokeTeksSubtitel.Thickness = 1.45
strokeTeksSubtitel.Transparency = 1
strokeTeksSubtitel.Parent = labelSubtitel

local targetTextStrokeTransSubtitel = 0.45
local targetStrokeTransSubtitel = 0.18

local function adalahLayarHPSubtitel(vw, vh)
	if not UserInputService.TouchEnabled then
		return false
	end
	if not UserInputService.KeyboardEnabled then
		return math.min(vw, vh) <= 680
	end
	return (vw <= 980 and vh <= 560) or vw <= 540
end

local function sesuaikanUkuranSubtitelLayar()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or gui.AbsoluteSize
	local vw = (vp and vp.X > 0) and vp.X or 1280
	local vh = (vp and vp.Y > 0) and vp.Y or 720

	if adalahLayarHPSubtitel(vw, vh) then
		-- Pertahankan ukuran dan tata letak HP karena sudah nyaman dibaca
		labelSubtitel.TextSize = 21
		kartuSubtitel.Size = UDim2.new(0.84, 0, 0, 74)
		kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -74)
		batasUkuranSubtitel.MinSize = Vector2.new(0, 74)
		batasUkuranSubtitel.MaxSize = Vector2.new(860, 160)
		paddingSubtitel.PaddingLeft = UDim.new(0, 12)
		paddingSubtitel.PaddingRight = UDim.new(0, 12)
		paddingSubtitel.PaddingTop = UDim.new(0, 4)
		paddingSubtitel.PaddingBottom = UDim.new(0, 4)
		sudutSubtitel.CornerRadius = UDim.new(0, 6)
		strokeTeksSubtitel.Thickness = 1.45
		targetTextStrokeTransSubtitel = 0.45
		targetStrokeTransSubtitel = 0.18
	elseif vh >= 900 or vw >= 1680 then
		-- PC Fullscreen (1920x1080 ke atas): 27 px dengan ruang baris lega
		labelSubtitel.TextSize = 27
		kartuSubtitel.Size = UDim2.new(0.76, 0, 0, 94)
		kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -92)
		batasUkuranSubtitel.MinSize = Vector2.new(0, 94)
		batasUkuranSubtitel.MaxSize = Vector2.new(1240, 260)
		paddingSubtitel.PaddingLeft = UDim.new(0, 22)
		paddingSubtitel.PaddingRight = UDim.new(0, 22)
		paddingSubtitel.PaddingTop = UDim.new(0, 10)
		paddingSubtitel.PaddingBottom = UDim.new(0, 10)
		sudutSubtitel.CornerRadius = UDim.new(0, 8)
		strokeTeksSubtitel.Thickness = 1.75
		targetTextStrokeTransSubtitel = 0.30
		targetStrokeTransSubtitel = 0.10
	elseif vw >= 1150 and vh >= 640 then
		-- Laptop (1366x768 & desktop menengah): 25 px
		labelSubtitel.TextSize = 25
		kartuSubtitel.Size = UDim2.new(0.82, 0, 0, 86)
		kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -84)
		batasUkuranSubtitel.MinSize = Vector2.new(0, 86)
		batasUkuranSubtitel.MaxSize = Vector2.new(1080, 240)
		paddingSubtitel.PaddingLeft = UDim.new(0, 18)
		paddingSubtitel.PaddingRight = UDim.new(0, 18)
		paddingSubtitel.PaddingTop = UDim.new(0, 9)
		paddingSubtitel.PaddingBottom = UDim.new(0, 9)
		sudutSubtitel.CornerRadius = UDim.new(0, 8)
		strokeTeksSubtitel.Thickness = 1.65
		targetTextStrokeTransSubtitel = 0.30
		targetStrokeTransSubtitel = 0.10
	elseif vh >= 520 then
		-- Jendela Studio desktop ukuran sedang/kecil
		labelSubtitel.TextSize = 24
		kartuSubtitel.Size = UDim2.new(0.86, 0, 0, 78)
		kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -76)
		batasUkuranSubtitel.MinSize = Vector2.new(0, 78)
		batasUkuranSubtitel.MaxSize = Vector2.new(980, 210)
		paddingSubtitel.PaddingLeft = UDim.new(0, 16)
		paddingSubtitel.PaddingRight = UDim.new(0, 16)
		paddingSubtitel.PaddingTop = UDim.new(0, 8)
		paddingSubtitel.PaddingBottom = UDim.new(0, 8)
		sudutSubtitel.CornerRadius = UDim.new(0, 8)
		strokeTeksSubtitel.Thickness = 1.55
		targetTextStrokeTransSubtitel = 0.30
		targetStrokeTransSubtitel = 0.10
	else
		-- Jendela Studio sangat kecil pada desktop
		labelSubtitel.TextSize = 22
		kartuSubtitel.Size = UDim2.new(0.88, 0, 0, 70)
		kartuSubtitel.Position = UDim2.new(0.5, 0, 1, -68)
		batasUkuranSubtitel.MinSize = Vector2.new(0, 70)
		batasUkuranSubtitel.MaxSize = Vector2.new(900, 180)
		paddingSubtitel.PaddingLeft = UDim.new(0, 14)
		paddingSubtitel.PaddingRight = UDim.new(0, 14)
		paddingSubtitel.PaddingTop = UDim.new(0, 7)
		paddingSubtitel.PaddingBottom = UDim.new(0, 7)
		sudutSubtitel.CornerRadius = UDim.new(0, 7)
		strokeTeksSubtitel.Thickness = 1.50
		targetTextStrokeTransSubtitel = 0.30
		targetStrokeTransSubtitel = 0.10
	end
end
sesuaikanUkuranSubtitelLayar()
local koneksiViewportSubtitel = nil
local function ikatViewportSubtitel()
	if koneksiViewportSubtitel then
		koneksiViewportSubtitel:Disconnect()
		koneksiViewportSubtitel = nil
	end
	if workspace.CurrentCamera then
		koneksiViewportSubtitel = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(sesuaikanUkuranSubtitelLayar)
	end
end
ikatViewportSubtitel()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	ikatViewportSubtitel()
	sesuaikanUkuranSubtitelLayar()
end)
UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(sesuaikanUkuranSubtitelLayar)
UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(sesuaikanUkuranSubtitelLayar)

local tujuanAktif = false
local tujuanTertutup = false
local tujuanAdaUpdate = false

local kartuTujuan = Instance.new("Frame")
kartuTujuan.Name = "KartuTujuan"
kartuTujuan.AnchorPoint = Vector2.new(1, 0)
kartuTujuan.Position = UDim2.new(1, -14, 0, 12)
kartuTujuan.Size = UDim2.fromOffset(360, 0)
kartuTujuan.AutomaticSize = Enum.AutomaticSize.Y
kartuTujuan.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
kartuTujuan.BackgroundTransparency = 1
kartuTujuan.BorderSizePixel = 0
kartuTujuan.Visible = false
kartuTujuan.ZIndex = 8
kartuTujuan.Parent = gui

local batasTujuan = Instance.new("UISizeConstraint")
batasTujuan.MinSize = Vector2.new(280, 52)
batasTujuan.MaxSize = Vector2.new(380, 220)
batasTujuan.Parent = kartuTujuan

local paddingTujuan = Instance.new("UIPadding")
paddingTujuan.PaddingLeft = UDim.new(0, 12)
paddingTujuan.PaddingRight = UDim.new(0, 12)
paddingTujuan.PaddingTop = UDim.new(0, 8)
paddingTujuan.PaddingBottom = UDim.new(0, 10)
paddingTujuan.Parent = kartuTujuan

local sudutTujuan = Instance.new("UICorner")
sudutTujuan.CornerRadius = UDim.new(0, 6)
sudutTujuan.Parent = kartuTujuan

local garisTujuan = Instance.new("UIStroke")
garisTujuan.Color = Color3.fromRGB(64, 60, 54)
garisTujuan.Thickness = 1
garisTujuan.Transparency = 1
garisTujuan.Parent = kartuTujuan

local layoutTujuan = Instance.new("UIListLayout")
layoutTujuan.FillDirection = Enum.FillDirection.Vertical
layoutTujuan.SortOrder = Enum.SortOrder.LayoutOrder
layoutTujuan.Padding = UDim.new(0, 6)
layoutTujuan.Parent = kartuTujuan

local headerTujuan = Instance.new("Frame")
headerTujuan.Name = "HeaderTujuan"
headerTujuan.LayoutOrder = 1
headerTujuan.Size = UDim2.new(1, 0, 0, 20)
headerTujuan.BackgroundTransparency = 1
headerTujuan.ZIndex = 9
headerTujuan.Parent = kartuTujuan

local titikUpdateTujuan = Instance.new("Frame")
titikUpdateTujuan.Name = "TitikUpdateTujuan"
titikUpdateTujuan.AnchorPoint = Vector2.new(0, 0.5)
titikUpdateTujuan.Position = UDim2.new(0, 0, 0.5, 0)
titikUpdateTujuan.Size = UDim2.fromOffset(7, 7)
titikUpdateTujuan.BackgroundColor3 = Color3.fromRGB(238, 198, 72)
titikUpdateTujuan.BorderSizePixel = 0
titikUpdateTujuan.Visible = false
titikUpdateTujuan.ZIndex = 10
Instance.new("UICorner", titikUpdateTujuan).CornerRadius = UDim.new(1, 0)
titikUpdateTujuan.Parent = headerTujuan

local lblJudulTujuan = Instance.new("TextLabel")
lblJudulTujuan.Name = "JudulTujuan"
lblJudulTujuan.Position = UDim2.fromOffset(0, 0)
lblJudulTujuan.Size = UDim2.new(1, -56, 1, 0)
lblJudulTujuan.BackgroundTransparency = 1
lblJudulTujuan.Font = Enum.Font.Code
lblJudulTujuan.TextSize = 11
lblJudulTujuan.TextXAlignment = Enum.TextXAlignment.Left
lblJudulTujuan.TextColor3 = Color3.fromRGB(168, 160, 144)
lblJudulTujuan.Text = "OBJEKTIF"
lblJudulTujuan.ZIndex = 10
lblJudulTujuan.Parent = headerTujuan

local btnToggleTujuan = Instance.new("TextButton")
btnToggleTujuan.Name = "TombolToggleTujuan"
btnToggleTujuan.AnchorPoint = Vector2.new(1, 0.5)
btnToggleTujuan.Position = UDim2.new(1, 0, 0.5, 0)
btnToggleTujuan.Size = UDim2.fromOffset(48, 20)
btnToggleTujuan.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
btnToggleTujuan.BorderSizePixel = 0
btnToggleTujuan.AutoButtonColor = false
btnToggleTujuan.Font = Enum.Font.Code
btnToggleTujuan.TextSize = 11
btnToggleTujuan.TextColor3 = Color3.fromRGB(224, 218, 204)
btnToggleTujuan.Text = "Tutup"
btnToggleTujuan.ZIndex = 11
Instance.new("UICorner", btnToggleTujuan).CornerRadius = UDim.new(0, 4)
local stToggleTuj = Instance.new("UIStroke", btnToggleTujuan)
stToggleTuj.Color = Color3.fromRGB(68, 64, 58); stToggleTuj.Thickness = 1
btnToggleTujuan.Parent = headerTujuan

local labelTujuan = Instance.new("TextLabel")
labelTujuan.Name = "TeksTujuan"
labelTujuan.LayoutOrder = 2
labelTujuan.Size = UDim2.new(1, 0, 0, 0)
labelTujuan.AutomaticSize = Enum.AutomaticSize.Y
labelTujuan.BackgroundTransparency = 1
labelTujuan.Font = Enum.Font.GothamBold
labelTujuan.TextXAlignment = Enum.TextXAlignment.Left
labelTujuan.TextYAlignment = Enum.TextYAlignment.Top
labelTujuan.TextSize = 17
labelTujuan.TextWrapped = true
labelTujuan.TextTransparency = 1
labelTujuan.TextColor3 = Color3.fromRGB(246, 242, 232)
labelTujuan.Text = ""
labelTujuan.ZIndex = 9
labelTujuan.Parent = kartuTujuan

local function perbaruiModeKartuTujuan()
	if not tujuanAktif then return end
	if tujuanTertutup then
		labelTujuan.Visible = false
		batasTujuan.MinSize = Vector2.new(136, 32)
		batasTujuan.MaxSize = Vector2.new(152, 36)
		kartuTujuan.Size = UDim2.fromOffset(142, 0)
		paddingTujuan.PaddingLeft = UDim.new(0, 10)
		paddingTujuan.PaddingRight = UDim.new(0, 8)
		paddingTujuan.PaddingTop = UDim.new(0, 6)
		paddingTujuan.PaddingBottom = UDim.new(0, 6)
		lblJudulTujuan.Position = UDim2.fromOffset(tujuanAdaUpdate and 12 or 0, 0)
		lblJudulTujuan.Size = UDim2.new(1, -48, 1, 0)
		titikUpdateTujuan.Visible = tujuanAdaUpdate
		btnToggleTujuan.Size = UDim2.fromOffset(44, 20)
		btnToggleTujuan.Text = "Buka"
	else
		tujuanAdaUpdate = false
		titikUpdateTujuan.Visible = false
		labelTujuan.Visible = true
		batasTujuan.MinSize = Vector2.new(280, 52)
		batasTujuan.MaxSize = Vector2.new(380, 220)
		kartuTujuan.Size = UDim2.fromOffset(360, 0)
		paddingTujuan.PaddingLeft = UDim.new(0, 12)
		paddingTujuan.PaddingRight = UDim.new(0, 12)
		paddingTujuan.PaddingTop = UDim.new(0, 8)
		paddingTujuan.PaddingBottom = UDim.new(0, 10)
		lblJudulTujuan.Position = UDim2.fromOffset(0, 0)
		lblJudulTujuan.Size = UDim2.new(1, -56, 1, 0)
		btnToggleTujuan.Size = UDim2.fromOffset(48, 20)
		btnToggleTujuan.Text = "Tutup"
	end
end

btnToggleTujuan.MouseEnter:Connect(function() btnToggleTujuan.BackgroundColor3 = Color3.fromRGB(38, 38, 38) end)
btnToggleTujuan.MouseLeave:Connect(function() btnToggleTujuan.BackgroundColor3 = Color3.fromRGB(22, 22, 22) end)
btnToggleTujuan.Activated:Connect(function()
	if not tujuanAktif then return end
	tujuanTertutup = not tujuanTertutup
	perbaruiModeKartuTujuan()
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if gp or not tujuanAktif or not kartuTujuan.Visible then return end
	if inp.KeyCode == Enum.KeyCode.J then
		tujuanTertutup = not tujuanTertutup
		perbaruiModeKartuTujuan()
	end
end)

local koneksiRender = nil
local koneksiKameraSambungan = nil
local koneksiKeretaDepan = nil
local koneksiGoyangRumput = nil
local dataKeretaDepan = nil
local folderHutanAktif = nil
local folderPemandangan = nil
local dataLapisan = {}
local dataKedungrejo = {}
local modeKedungrejo = "sembunyi" -- "sembunyi" | "siap" | "masuk" | "berhenti" | "berangkat"
local waktuMulaiKedungrejo = 0
local durasiKedungrejo = 4.2
local sembunyikanPohonLoop = false
local modePemandangan = "kota" -- "kota" (awal berangkat menuju Kedungrejo) | "hutan" (setelah Kedungrejo)
local dataTanahUtama = {}
local dataBantalanRel = {}
local jarakTanah = 0
local kecepatanTanah = 32
local kecepatanSkala = 0
local targetKecepatanSkala = 0
local lajuPerubahanKecepatan = 0.45
local waktuMulaiGoyang = os.clock()
local waktuAkhirSentakan = 0
local tokenSubtitel = 0
local perjalananAktif = false
local sedangTidur = false
local kameraCutsceneAktif = false
local modeKameraDuduk = "depan_samping"
local kameraFokusSekarang = Vector3.new(1.95, 1.35, -2.75)
local kameraLihatSekarang = Vector3.new(-0.35, 0.25, -0.35)
local offsetTidurTarget = Vector3.zero
local offsetTidurSekarang = Vector3.zero
local pusatXGerbong = 0
local propertiPerKarakter = {}

-- Cutscene lokal per klien: pemain menonton selalu tampil di kursi acuan SOLO (Kursi1),
-- sementara avatar teman di rombongan yang sama duduk diam di bangku terpisah tanpa properti/animasi pribadi.
local petaKursiAktif = {} -- [userId] = seatIdx (1..4)
local gerbongAktif = nil
local folderVisualCutscene = nil
local avatarCutsceneSaya = nil
local rigTemanCutscene = {} -- [userId] = { clone = Model, seatIdx = number }
local karakterDisembunyikanStatus = {} -- [Instance] = origValue
local karakterTersembunyiSet = {} -- [Model] = true

local function pulihkanSatuKarakterReal(kar)
	if not kar then return end
	karakterTersembunyiSet[kar] = nil
	if not kar.Parent then return end
	for _, d in ipairs(kar:GetDescendants()) do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 0
		end
	end
	for inst, orig in pairs(karakterDisembunyikanStatus) do
		if inst and inst.Parent and inst:IsDescendantOf(kar) then
			if inst:IsA("Decal") or inst:IsA("Texture") then
				inst.Transparency = orig
			elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
				inst.Enabled = orig
			elseif inst:IsA("Humanoid") then
				inst.DisplayDistanceType = orig
			end
			karakterDisembunyikanStatus[inst] = nil
		end
	end
end

local function sembunyikanSatuKarakterReal(kar, sembunyi)
	if not kar or not kar.Parent then return end
	if not sembunyi then
		pulihkanSatuKarakterReal(kar)
		return
	end
	karakterTersembunyiSet[kar] = true
	for _, d in ipairs(kar:GetDescendants()) do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		elseif d:IsA("Decal") or d:IsA("Texture") then
			if karakterDisembunyikanStatus[d] == nil then
				karakterDisembunyikanStatus[d] = d.Transparency
			end
			d.Transparency = 1
		elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
			if karakterDisembunyikanStatus[d] == nil then
				karakterDisembunyikanStatus[d] = d.Enabled
			end
			d.Enabled = false
		elseif d:IsA("Humanoid") then
			if karakterDisembunyikanStatus[d] == nil then
				karakterDisembunyikanStatus[d] = d.DisplayDistanceType
			end
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
end

local function ambilKarakterCutsceneLokal()
	if avatarCutsceneSaya and avatarCutsceneSaya.Parent then
		return avatarCutsceneSaya
	end
	return pemain.Character
end

local function bersihkanRigVisualCutscene()
	if avatarCutsceneSaya then
		local klon = avatarCutsceneSaya
		avatarCutsceneSaya = nil
		if klon.Parent then
			klon:Destroy()
		end
	end
	for uid, info in pairs(rigTemanCutscene) do
		if info and info.clone and info.clone.Parent then
			info.clone:Destroy()
		end
		rigTemanCutscene[uid] = nil
	end
	if folderVisualCutscene and folderVisualCutscene.Parent then
		folderVisualCutscene:Destroy()
	end
	folderVisualCutscene = nil
	if pemain.Character and karakterTersembunyiSet[pemain.Character] then
		pulihkanSatuKarakterReal(pemain.Character)
	end
end

-- Sembunyikan avatar teman asli (dan avatar sendiri asli jika duduk di kursi != 1) saat cutscene duduk berlangsung
local temanSedangDisembunyikan = false

local function sembunyikanAvatarTemanLokal(sembunyi)
	sembunyi = (sembunyi == true)
	if sembunyi then
		temanSedangDisembunyikan = true
		for _, pLain in ipairs(Players:GetPlayers()) do
			if pLain ~= pemain and pLain.Character then
				sembunyikanSatuKarakterReal(pLain.Character, true)
			end
		end
		if avatarCutsceneSaya and avatarCutsceneSaya.Parent and pemain.Character then
			sembunyikanSatuKarakterReal(pemain.Character, true)
		end
	elseif temanSedangDisembunyikan then
		temanSedangDisembunyikan = false
		bersihkanRigVisualCutscene()
		for _, pLain in ipairs(Players:GetPlayers()) do
			if pLain ~= pemain and pLain.Character then
				pulihkanSatuKarakterReal(pLain.Character)
			end
		end
		for kar, _ in pairs(karakterTersembunyiSet) do
			pulihkanSatuKarakterReal(kar)
		end
		table.clear(karakterDisembunyikanStatus)
		table.clear(karakterTersembunyiSet)
	end
end
_G._SembunyikanAvatarTemanLokal = sembunyikanAvatarTemanLokal

-- Sistem Sorot Senter: mengikuti arah pandang pemain (kamera) secara mulus dan dapat dinyalakan/dimatikan
local partSorotKamera = nil
local spotUtamaKamera = nil
local spotLebarKamera = nil
local pointDekatKamera = nil

local function pastikanPartSorotKamera()
	if partSorotKamera and partSorotKamera.Parent then
		return partSorotKamera
	end
	local p = Instance.new("Part")
	p.Name = "SorotSenterPandang"
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = workspace.CurrentCamera or workspace

	local s1 = Instance.new("SpotLight")
	s1.Name = "SorotFokus"
	s1.Face = Enum.NormalId.Front
	s1.Color = Color3.fromRGB(245, 232, 206)
	s1.Brightness = 4.2
	s1.Range = 82
	s1.Angle = 52
	s1.Shadows = false
	s1.Enabled = false
	s1.Parent = p

	local s2 = Instance.new("SpotLight")
	s2.Name = "SorotHalo"
	s2.Face = Enum.NormalId.Front
	s2.Color = Color3.fromRGB(218, 224, 240)
	s2.Brightness = 1.4
	s2.Range = 42
	s2.Angle = 82
	s2.Shadows = false
	s2.Enabled = false
	s2.Parent = p

	local p1 = Instance.new("PointLight")
	p1.Name = "CahayaSekitarKaki"
	p1.Color = Color3.fromRGB(240, 226, 198)
	p1.Brightness = 0.85
	p1.Range = 16
	p1.Shadows = false
	p1.Enabled = false
	p1.Parent = p

	partSorotKamera = p
	spotUtamaKamera = s1
	spotLebarKamera = s2
	pointDekatKamera = p1
	return p
end

local function cariSenterDipakai()
	local karakter = pemain.Character
	if not karakter then return nil end
	local tool = karakter:FindFirstChild("Senter")
	if tool and tool:IsA("Tool") then
		return tool
	end
	return nil
end

local arahSorotHalus = nil

RunService.RenderStepped:Connect(function(dt)
	local tool = cariSenterDipakai()
	local aktif = (tool ~= nil) and (tool:GetAttribute("Menyala") ~= false)
	local p = pastikanPartSorotKamera()
	local cam = workspace.CurrentCamera
	local karakter = pemain.Character

	if aktif and cam and karakter then
		local lensa = tool:FindFirstChild("Lensa")
		if lensa then
			for _, ch in ipairs(lensa:GetChildren()) do
				if ch:IsA("Light") then
					ch.Enabled = false
				end
			end
		end
		for _, bp in ipairs(tool:GetDescendants()) do
			if bp:IsA("BasePart") and bp.CastShadow then
				bp.CastShadow = false
			end
		end

		-- Posisi sorot menempel langsung sedikit di depan kamera (tanpa lag saat berlari & tidak ikut ayunan tangan agar tidak berantakan/berbayang)
		local camCF = cam.CFrame
		local asal = camCF.Position + camCF.LookVector * 0.70 + camCF.RightVector * 0.12 - camCF.UpVector * 0.14
		local targetArah = camCF.LookVector
		if not arahSorotHalus then
			arahSorotHalus = targetArah
		else
			local lerped = arahSorotHalus:Lerp(targetArah, math.min(1, dt * 20))
			arahSorotHalus = (lerped.Magnitude > 0.001) and lerped.Unit or targetArah
		end
		p.CFrame = CFrame.lookAt(asal, asal + arahSorotHalus * 25)

		spotUtamaKamera.Enabled = true
		spotLebarKamera.Enabled = true
		pointDekatKamera.Enabled = true
	else
		arahSorotHalus = nil
		if spotUtamaKamera then spotUtamaKamera.Enabled = false end
		if spotLebarKamera then spotLebarKamera.Enabled = false end
		if pointDekatKamera then pointDekatKamera.Enabled = false end
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		local tool = cariSenterDipakai()
		if tool then
			local menyalaSekarang = tool:GetAttribute("Menyala") ~= false
			remoteSenter:FireServer("toggle", not menyalaSekarang)
		end
	end
end)

local function ambilHumanoid()
	local karakter = pemain.Character
	if not karakter then
		return nil
	end
	return karakter:FindFirstChildOfClass("Humanoid")
end

local function ambilMotorKepalaDanPinggang(karakter)
	if not karakter then return nil, nil, nil, nil end
	local head = karakter:FindFirstChild("Head")
	local upperTorso = karakter:FindFirstChild("UpperTorso")
	local lowerTorso = karakter:FindFirstChild("LowerTorso")
	local torso = upperTorso or karakter:FindFirstChild("Torso")

	local neck = (head and head:FindFirstChild("Neck")) or (torso and torso:FindFirstChild("Neck"))
	local waist = torso and torso:FindFirstChild("Waist")
	if neck and not neck:IsA("Motor6D") then neck = nil end
	if waist and not waist:IsA("Motor6D") then waist = nil end

	local neckAtt = upperTorso and upperTorso:FindFirstChild("NeckRigAttachment")
	local waistAtt = lowerTorso and lowerTorso:FindFirstChild("WaistRigAttachment")
	if neckAtt and not neckAtt:IsA("Attachment") then neckAtt = nil end
	if waistAtt and not waistAtt:IsA("Attachment") then waistAtt = nil end

	return neck, waist, neckAtt, waistAtt
end

local function hitungTargetCF(inst, propName, attrName, pitchDeg, yawDeg, rollDeg)
	local baseCF = inst:GetAttribute(attrName)
	if typeof(baseCF) ~= "CFrame" then
		baseCF = inst[propName]
		inst:SetAttribute(attrName, baseCF)
	end
	local rot = CFrame.Angles(math.rad(pitchDeg), math.rad(yawDeg), math.rad(rollDeg))
	return CFrame.new(baseCF.Position) * rot * (baseCF - baseCF.Position)
end

local function animasikanPoseKepalaLokal(pitchDeg, yawDeg, rollDeg, waistPitchDeg, waistRollDeg, durasi)
	local karakter = ambilKarakterCutsceneLokal()
	if not karakter then return end
	local root = karakter:FindFirstChild("HumanoidRootPart")
	local neck, waist, neckAtt, waistAtt = ambilMotorKepalaDanPinggang(karakter)
	local tandaSisi = (root and root.Position.X < pusatXGerbong) and 1 or -1

	local info = TweenInfo.new(math.max(0.05, durasi or 1.0), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	if neck then
		TweenService:Create(neck, info, {
			C0 = hitungTargetCF(neck, "C0", "BaseC0", pitchDeg, yawDeg * tandaSisi, rollDeg * tandaSisi),
		}):Play()
	end
	if waist then
		TweenService:Create(waist, info, {
			C0 = hitungTargetCF(waist, "C0", "BaseC0", waistPitchDeg or 0, 0, (waistRollDeg or 0) * tandaSisi),
		}):Play()
	end
	if neckAtt then
		TweenService:Create(neckAtt, info, {
			CFrame = hitungTargetCF(neckAtt, "CFrame", "BaseCF", pitchDeg, yawDeg * tandaSisi, rollDeg * tandaSisi),
		}):Play()
	end
	if waistAtt then
		TweenService:Create(waistAtt, info, {
			CFrame = hitungTargetCF(waistAtt, "CFrame", "BaseCF", waistPitchDeg or 0, 0, (waistRollDeg or 0) * tandaSisi),
		}):Play()
	end
end

local poseLenganAktif = {}

local function aturVisibilitasProperti(part, terlihat)
	if not part then return end
	part.Transparency = terlihat and 0 or 1
	for _, ch in ipairs(part:GetDescendants()) do
		if ch:IsA("SurfaceGui") or ch:IsA("BillboardGui") then
			ch.Enabled = terlihat
		end
	end
end

local function animasikanLenganKarakter(karakter, rShP, rShY, rShR, rElP, lShP, lShY, lShR, lElP, durasi)
	if not karakter then return end
	local state = poseLenganAktif[karakter]
	if not state then
		state = {
			aktif = true,
			sekarang = { 22, 14, -8, 42, 22, -14, 8, 42 },
			target = { 22, 14, -8, 42, 22, -14, 8, 42 },
			laju = 7,
		}
		poseLenganAktif[karakter] = state
	end
	state.aktif = true
	state.target = {
		rShP or 0, rShY or 0, rShR or 0, rElP or 0,
		lShP or 0, lShY or 0, lShR or 0, lElP or 0,
	}
	state.laju = math.clamp(3.2 / math.max(0.12, durasi or 0.5), 3.5, 18)
end

local function ambilBaseProp(inst, propName, attrName)
	local base = inst:GetAttribute(attrName)
	if typeof(base) ~= "CFrame" then
		base = inst[propName]
		inst:SetAttribute(attrName, base)
	end
	return base
end

local function pulihkanMotorLengan(karakter)
	if not karakter then return end
	for _, info in ipairs({
		{ "RightUpperArm", "RightShoulder", "Motor6D", "C0", "BaseC0Lengan" },
		{ "RightLowerArm", "RightElbow", "Motor6D", "C0", "BaseC0Lengan" },
		{ "LeftUpperArm", "LeftShoulder", "Motor6D", "C0", "BaseC0Lengan" },
		{ "LeftLowerArm", "LeftElbow", "Motor6D", "C0", "BaseC0Lengan" },
		{ "Torso", "Right Shoulder", "Motor6D", "C0", "BaseC0Lengan" },
		{ "Torso", "Left Shoulder", "Motor6D", "C0", "BaseC0Lengan" },
		{ "UpperTorso", "RightShoulderRigAttachment", "Attachment", "CFrame", "BaseCFLengan" },
		{ "RightUpperArm", "RightElbowRigAttachment", "Attachment", "CFrame", "BaseCFLengan" },
		{ "UpperTorso", "LeftShoulderRigAttachment", "Attachment", "CFrame", "BaseCFLengan" },
		{ "LeftUpperArm", "LeftElbowRigAttachment", "Attachment", "CFrame", "BaseCFLengan" },
	}) do
		local p = karakter:FindFirstChild(info[1])
		local m = p and p:FindFirstChild(info[2])
		if m and m:IsA(info[3]) then
			local base = m:GetAttribute(info[5])
			if typeof(base) == "CFrame" then
				m[info[4]] = base
			end
			if info[2] == "Right Shoulder" or info[2] == "Left Shoulder" then
				m.MaxVelocity = 0.1
				m.DesiredAngle = 0
			end
		end
	end
end

local function lepaskanPoseLengan(karakter)
	if karakter then
		poseLenganAktif[karakter] = nil
		pulihkanMotorLengan(karakter)
	end
end

local function terapkanPoseLengan(dt)
	for kar, state in pairs(poseLenganAktif) do
		if not kar or not kar.Parent or not state.aktif then
			poseLenganAktif[kar] = nil
		else
			local a = math.min(1, dt * (state.laju or 7))
			local cur = state.sekarang
			local tgt = state.target
			for i = 1, 8 do
				cur[i] = cur[i] + (tgt[i] - cur[i]) * a
			end

			local ut = kar:FindFirstChild("UpperTorso")
			local rua = kar:FindFirstChild("RightUpperArm")
			local rla = kar:FindFirstChild("RightLowerArm")
			local lua = kar:FindFirstChild("LeftUpperArm")
			local lla = kar:FindFirstChild("LeftLowerArm")
			local rSh = rua and rua:FindFirstChild("RightShoulder")
			local rEl = rla and rla:FindFirstChild("RightElbow")
			local lSh = lua and lua:FindFirstChild("LeftShoulder")
			local lEl = lla and lla:FindFirstChild("LeftElbow")

			-- Urutan rotasi R15: pitch (X) dulu lalu putar bahu ke dalam (Y) agar saat siku ditekuk tangan langsung mengarah ke mulut, bukan ke luar/atas
			local rotRSh = CFrame.Angles(math.rad(cur[1]), 0, math.rad(cur[3])) * CFrame.Angles(0, math.rad(cur[2]), 0)
			local rotREl = CFrame.Angles(math.rad(cur[4]), 0, 0)
			local rotLSh = CFrame.Angles(math.rad(cur[5]), 0, math.rad(cur[7])) * CFrame.Angles(0, math.rad(cur[6]), 0)
			local rotLEl = CFrame.Angles(math.rad(cur[8]), 0, 0)

			-- Modern R15 (AnimationConstraint + RigAttachments): batalkan animasi duduk (SitAnim) dengan Transform:Inverse() agar sudut tidak menumpuk ke atas kepala!
			local rShAtt = ut and ut:FindFirstChild("RightShoulderRigAttachment")
			local rElAtt = rua and rua:FindFirstChild("RightElbowRigAttachment")
			local lShAtt = ut and ut:FindFirstChild("LeftShoulderRigAttachment")
			local lElAtt = lua and lua:FindFirstChild("LeftElbowRigAttachment")

			if rSh and rSh:IsA("AnimationConstraint") and rShAtt and rShAtt:IsA("Attachment") then
				rShAtt.CFrame = ambilBaseProp(rShAtt, "CFrame", "BaseCFLengan") * rotRSh * rSh.Transform:Inverse()
			elseif rSh and rSh:IsA("Motor6D") then
				rSh.C0 = ambilBaseProp(rSh, "C0", "BaseC0Lengan") * rotRSh * rSh.Transform:Inverse()
			end

			if rEl and rEl:IsA("AnimationConstraint") and rElAtt and rElAtt:IsA("Attachment") then
				rElAtt.CFrame = ambilBaseProp(rElAtt, "CFrame", "BaseCFLengan") * rotREl * rEl.Transform:Inverse()
			elseif rEl and rEl:IsA("Motor6D") then
				rEl.C0 = ambilBaseProp(rEl, "C0", "BaseC0Lengan") * rotREl * rEl.Transform:Inverse()
			end

			if lSh and lSh:IsA("AnimationConstraint") and lShAtt and lShAtt:IsA("Attachment") then
				lShAtt.CFrame = ambilBaseProp(lShAtt, "CFrame", "BaseCFLengan") * rotLSh * lSh.Transform:Inverse()
			elseif lSh and lSh:IsA("Motor6D") then
				lSh.C0 = ambilBaseProp(lSh, "C0", "BaseC0Lengan") * rotLSh * lSh.Transform:Inverse()
			end

			if lEl and lEl:IsA("AnimationConstraint") and lElAtt and lElAtt:IsA("Attachment") then
				lElAtt.CFrame = ambilBaseProp(lElAtt, "CFrame", "BaseCFLengan") * rotLEl * lEl.Transform:Inverse()
			elseif lEl and lEl:IsA("Motor6D") then
				lEl.C0 = ambilBaseProp(lEl, "C0", "BaseC0Lengan") * rotLEl * lEl.Transform:Inverse()
			end

			-- Classic R6 fallback: cegah animasi duduk bawaan R6 mengangkat tangan 90°, namun tetap izinkan lengan naik & masuk ke dalam saat pegang tiket/makan biskuit
			local torso = kar:FindFirstChild("Torso")
			if torso then
				local rs6 = torso:FindFirstChild("Right Shoulder")
				local ls6 = torso:FindFirstChild("Left Shoulder")
				if rs6 and rs6:IsA("Motor6D") then
					-- Batasi sudut angkat R6 maksimal 84° saat interaksi; saat santai/berbicara turunkan rapat ke bawah (0°..26°)
					local sudutKanan = (cur[1] > 42)
						and math.clamp(44 + (cur[1] - 42) * 0.68, 44, 84)
						or math.clamp(cur[1] * 0.62, 0, 26)
					local masukKanan = (cur[1] > 42) and math.clamp(cur[2] * 0.92, -25, 36) or 0
					rs6.MaxVelocity = 0
					rs6.DesiredAngle = 0
					rs6.CurrentAngle = 0
					rs6.Transform = CFrame.identity
					rs6.C0 = ambilBaseProp(rs6, "C0", "BaseC0Lengan") * CFrame.Angles(0, math.rad(masukKanan), 0) * CFrame.Angles(0, 0, math.rad(sudutKanan))
				end
				if ls6 and ls6:IsA("Motor6D") then
					local sudutKiri = (cur[5] > 42)
						and math.clamp(44 + (cur[5] - 42) * 0.65, 44, 80)
						or math.clamp(cur[5] * 0.62, 0, 26)
					local masukKiri = (cur[5] > 42) and math.clamp(-cur[6] * 0.85, -25, 32) or 0
					ls6.MaxVelocity = 0
					ls6.DesiredAngle = 0
					ls6.CurrentAngle = 0
					ls6.Transform = CFrame.identity
					ls6.C0 = ambilBaseProp(ls6, "C0", "BaseC0Lengan") * CFrame.Angles(0, math.rad(-masukKiri), 0) * CFrame.Angles(0, 0, math.rad(-sudutKiri))
				end
			end
		end
	end
end

RunService.Stepped:Connect(function(_, dt)
	terapkanPoseLengan(dt)
end)
RunService.RenderStepped:Connect(function(dt)
	terapkanPoseLengan(0)
end)

local function bersihkanPropertiKarakter(karakter)
	if not karakter then return end
	local old = karakter:FindFirstChild("PropertiPerjalanan")
	if old then old:Destroy() end
	propertiPerKarakter[karakter] = nil
	lepaskanPoseLengan(karakter)
end

local function pulihkanSendiKepalaLokal(karakter)
	if not karakter then return end
	local neck, waist, neckAtt, waistAtt = ambilMotorKepalaDanPinggang(karakter)
	if neck and typeof(neck:GetAttribute("BaseC0")) == "CFrame" then
		neck.C0 = neck:GetAttribute("BaseC0")
	end
	if waist and typeof(waist:GetAttribute("BaseC0")) == "CFrame" then
		waist.C0 = waist:GetAttribute("BaseC0")
	end
	if neckAtt and typeof(neckAtt:GetAttribute("BaseCF")) == "CFrame" then
		neckAtt.CFrame = neckAtt:GetAttribute("BaseCF")
	end
	if waistAtt and typeof(waistAtt:GetAttribute("BaseCF")) == "CFrame" then
		waistAtt.CFrame = waistAtt:GetAttribute("BaseCF")
	end
end

local function bersihkanSemuaProperti()
	for kar, _ in pairs(propertiPerKarakter) do
		if kar and kar.Parent then
			local old = kar:FindFirstChild("PropertiPerjalanan")
			if old then old:Destroy() end
			lepaskanPoseLengan(kar)
			pulihkanSendiKepalaLokal(kar)
		end
	end
	propertiPerKarakter = {}
	poseLenganAktif = {}
	for _, karCek in ipairs({ pemain.Character, avatarCutsceneSaya }) do
		if karCek and karCek.Parent then
			local old = karCek:FindFirstChild("PropertiPerjalanan")
			if old then old:Destroy() end
			lepaskanPoseLengan(karCek)
			pulihkanSendiKepalaLokal(karCek)
		end
	end
end

local function buatPartProperti(parent, name, size, color, mat, trans)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = trans or 0
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local daftarLasProperti = {}

local function lasKeRoot(root, part, cfOffset)
	part.Anchored = true
	local nv = Instance.new("CFrameValue")
	nv.Name = "Las_" .. part.Name
	nv.Value = cfOffset
	nv.Parent = part
	table.insert(daftarLasProperti, { root = root, part = part, cf = nv })
	part.CFrame = root.CFrame * cfOffset
	return nv
end

local function gantiIndukLas(part, rootBaru, cfBaru)
	if not part then return end
	for _, item in ipairs(daftarLasProperti) do
		if item.part == part then
			item.root = rootBaru
			if typeof(cfBaru) == "CFrame" then
				item.cf.Value = cfBaru
			end
			if rootBaru and rootBaru.Parent then
				part.CFrame = rootBaru.CFrame * item.cf.Value
			end
			break
		end
	end
end

RunService.RenderStepped:Connect(function()
	for i = #daftarLasProperti, 1, -1 do
		local item = daftarLasProperti[i]
		if not item.part or not item.part.Parent or not item.root or not item.root.Parent then
			table.remove(daftarLasProperti, i)
		else
			item.part.CFrame = item.root.CFrame * item.cf.Value
		end
	end
end)

local function pastikanPropertiKarakter(karakter)
	if not karakter then return nil end
	local root = karakter:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	if propertiPerKarakter[karakter] and propertiPerKarakter[karakter].folder.Parent == karakter then
		return propertiPerKarakter[karakter]
	end
	local old = karakter:FindFirstChild("PropertiPerjalanan")
	if old then old:Destroy() end

	local folder = Instance.new("Model")
	folder.Name = "PropertiPerjalanan"
	folder.Parent = karakter

	-- 1. Tas Kerja di pangkuan (BadanTas + TutupTas yang bisa dibuka)
	local badanTas = buatPartProperti(folder, "BadanTas", Vector3.new(1.55, 0.28, 1.05), Color3.fromRGB(46, 34, 26), Enum.Material.SmoothPlastic, 0)
	local lasBadanTas = lasKeRoot(root, badanTas, CFrame.new(0, -0.48, -1.18))

	local dalamTas = buatPartProperti(folder, "DalamTas", Vector3.new(1.42, 0.06, 0.92), Color3.fromRGB(22, 18, 15), Enum.Material.SmoothPlastic, 0)
	lasKeRoot(badanTas, dalamTas, CFrame.new(0, 0.12, 0))

	local lampuProperti = Instance.new("PointLight")
	lampuProperti.Name = "CahayaPangkuan"
	lampuProperti.Color = Color3.fromRGB(255, 232, 196)
	lampuProperti.Brightness = 0.65
	lampuProperti.Range = 5.5
	lampuProperti.Shadows = false
	lampuProperti.Parent = badanTas

	local tutupTas = buatPartProperti(folder, "TutupTas", Vector3.new(1.56, 0.08, 1.06), Color3.fromRGB(54, 40, 30), Enum.Material.SmoothPlastic, 0)
	local lasTutupTas = lasKeRoot(badanTas, tutupTas, CFrame.new(0, 0.17, 0))

	local kunciKiri = buatPartProperti(folder, "KunciTasKiri", Vector3.new(0.14, 0.12, 0.08), Color3.fromRGB(214, 178, 92), Enum.Material.Metal, 0)
	lasKeRoot(tutupTas, kunciKiri, CFrame.new(-0.45, -0.04, -0.52))
	local kunciKanan = buatPartProperti(folder, "KunciTasKanan", Vector3.new(0.14, 0.12, 0.08), Color3.fromRGB(214, 178, 92), Enum.Material.Metal, 0)
	lasKeRoot(tutupTas, kunciKanan, CFrame.new(0.45, -0.04, -0.52))

	local tanganKanan = karakter:FindFirstChild("RightHand") or karakter:FindFirstChild("Right Arm") or root
	local tanganKiri = karakter:FindFirstChild("LeftHand") or karakter:FindFirstChild("Left Arm") or root
	local dadaPart = karakter:FindFirstChild("UpperTorso") or karakter:FindFirstChild("Torso") or root
	local adalahR6Prop = (tanganKanan.Name == "Right Arm")

	-- 2. Kartu Pegawai + Penjepit Tipis (menempel pas di bagian depan dada, lalu dipegang tangan kanan saat dilepas)
	local cfKartuDada = CFrame.new(0.18, 0.04, -(dadaPart.Size.Z * 0.5 + 0.02))
	local cfKartuTangan = adalahR6Prop
		and (CFrame.new(0, -1.12, -0.34) * CFrame.Angles(math.rad(-65), math.rad(10), 0))
		or (CFrame.new(-0.04, -0.22, -0.18) * CFrame.Angles(math.rad(-65), math.rad(12), 0))
	local kartuPegawai = buatPartProperti(folder, "KartuPegawai", Vector3.new(0.34, 0.44, 0.03), Color3.fromRGB(240, 242, 246), Enum.Material.SmoothPlastic, 0)
	local lasKartu = lasKeRoot(dadaPart, kartuPegawai, cfKartuDada)

	local taliKartu = buatPartProperti(folder, "TaliKartu", Vector3.new(0.08, 0.14, 0.03), Color3.fromRGB(52, 62, 78), Enum.Material.Metal, 0)
	local lasTali = lasKeRoot(kartuPegawai, taliKartu, CFrame.new(0, 0.24, 0))

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui", kartuPegawai)
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 80
		local topBar = Instance.new("Frame", sg)
		topBar.Size = UDim2.fromScale(1, 0.28)
		topBar.BackgroundColor3 = Color3.fromRGB(34, 86, 164)
		topBar.BorderSizePixel = 0
		local lbl = Instance.new("TextLabel", sg)
		lbl.Size = UDim2.fromScale(0.9, 0.45)
		lbl.Position = UDim2.fromScale(0.05, 0.42)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = "ID PEGAWAI"
		lbl.TextColor3 = Color3.fromRGB(28, 34, 44)
		lbl.TextScaled = true
	end

	-- 3. Tiket Kereta bertuliskan "PEMATANG SIANTAR" (dipegang langsung oleh tangan kanan!)

	local cfTiketTangan = adalahR6Prop
		and (CFrame.new(0, -1.16, -0.46) * CFrame.Angles(math.rad(-75), math.rad(10), 0))
		or (CFrame.new(-0.08, -0.18, -0.24) * CFrame.Angles(math.rad(-75), math.rad(10), 0))
	local tiket = buatPartProperti(folder, "TiketPematangSiantar", Vector3.new(0.92, 0.48, 0.03), Color3.fromRGB(244, 234, 206), Enum.Material.SmoothPlastic, 1)
	local lasTiket = lasKeRoot(tanganKanan, tiket, cfTiketTangan)

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui", tiket)
		sg.Enabled = false
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 100
		sg.LightInfluence = 0.15
		sg.Brightness = 1.25

		local bg = Instance.new("Frame", sg)
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(244, 234, 206)
		bg.BorderSizePixel = 0

		local header = Instance.new("Frame", bg)
		header.Size = UDim2.fromScale(1, 0.26)
		header.BackgroundColor3 = Color3.fromRGB(148, 48, 36)
		header.BorderSizePixel = 0

		local hText = Instance.new("TextLabel", header)
		hText.Size = UDim2.fromScale(0.92, 0.85)
		hText.Position = UDim2.fromScale(0.04, 0.07)
		hText.BackgroundTransparency = 1
		hText.Font = Enum.Font.GothamBold
		hText.Text = "TIKET KERETA • 03:17"
		hText.TextColor3 = Color3.fromRGB(252, 242, 222)
		hText.TextScaled = true

		local dest = Instance.new("TextLabel", bg)
		dest.Name = "TujuanPematangSiantar"
		dest.Size = UDim2.fromScale(0.92, 0.48)
		dest.Position = UDim2.fromScale(0.04, 0.32)
		dest.BackgroundTransparency = 1
		dest.Font = Enum.Font.GothamBlack
		dest.Text = "PEMATANG SIANTAR"
		dest.TextColor3 = Color3.fromRGB(24, 20, 16)
		dest.TextScaled = true

		local sub = Instance.new("TextLabel", bg)
		sub.Size = UDim2.fromScale(0.92, 0.18)
		sub.Position = UDim2.fromScale(0.04, 0.78)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamMedium
		sub.Text = "STASIUN BALIGE • EKONOMI MALAM"
		sub.TextColor3 = Color3.fromRGB(88, 76, 64)
		sub.TextScaled = true
	end

	-- 4. Bungkus Biskuit (dipegang tangan kiri) & Keping Biskuit (dipegang tangan kanan ke mulut!)
	local cfBungkusTangan = adalahR6Prop
		and (CFrame.new(0, -1.15, -0.36) * CFrame.Angles(math.rad(-68), math.rad(-10), 0))
		or (CFrame.new(0.08, -0.16, -0.22) * CFrame.Angles(math.rad(-68), math.rad(-10), 0))
	local bungkus = buatPartProperti(folder, "BungkusBiskuit", Vector3.new(0.46, 0.62, 0.22), Color3.fromRGB(168, 44, 36), Enum.Material.SmoothPlastic, 1)
	local lasBungkus = lasKeRoot(tanganKiri, bungkus, cfBungkusTangan)

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui", bungkus)
		sg.Enabled = false
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 80
		local lbl = Instance.new("TextLabel", sg)
		lbl.Size = UDim2.fromScale(0.9, 0.5)
		lbl.Position = UDim2.fromScale(0.05, 0.25)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.Text = "BISKUIT"
		lbl.TextColor3 = Color3.fromRGB(252, 224, 142)
		lbl.TextScaled = true

		local tear = Instance.new("Frame", sg)
		tear.Name = "SobekanMiring"
		tear.Size = UDim2.fromScale(0.45, 0.45)
		tear.Position = UDim2.fromScale(0.68, -0.15)
		tear.Rotation = 38
		tear.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
		tear.BorderSizePixel = 0
		tear.Visible = false
		tear.ZIndex = 5

		local foil = Instance.new("Frame", sg)
		foil.Name = "FoilSobekan"
		foil.Size = UDim2.fromScale(0.42, 0.08)
		foil.Position = UDim2.fromScale(0.60, 0.14)
		foil.Rotation = 38
		foil.BackgroundColor3 = Color3.fromRGB(225, 228, 232)
		foil.BorderSizePixel = 0
		foil.Visible = false
		foil.ZIndex = 6
	end

	local cfKepingTangan = adalahR6Prop
		and (CFrame.new(-0.18, -1.16, -0.24) * CFrame.Angles(math.rad(-72), math.rad(15), 0))
		or (CFrame.new(-0.06, -0.20, -0.24) * CFrame.Angles(math.rad(-78), 0, 0))
	local keping = buatPartProperti(folder, "KepingBiskuit", Vector3.new(0.46, 0.46, 0.14), Color3.fromRGB(232, 180, 102), Enum.Material.SmoothPlastic, 1)
	local lasKeping = lasKeRoot(tanganKanan, keping, cfKepingTangan)

	local prop = {
		folder = folder,
		tanganKanan = tanganKanan,
		dadaPart = dadaPart,
		cfKartuDada = cfKartuDada,
		cfKartuTangan = cfKartuTangan,
		cfTiketTangan = cfTiketTangan,
		cfBungkusTangan = cfBungkusTangan,
		cfKepingTangan = cfKepingTangan,
		badanTas = badanTas,
		lasBadanTas = lasBadanTas,
		tutupTas = tutupTas,
		lasTutupTas = lasTutupTas,
		kartuPegawai = kartuPegawai,
		lasKartu = lasKartu,
		taliKartu = taliKartu,
		lasTali = lasTali,
		tiket = tiket,
		lasTiket = lasTiket,
		bungkus = bungkus,
		lasBungkus = lasBungkus,
		keping = keping,
		lasKeping = lasKeping,
	}
	propertiPerKarakter[karakter] = prop
	return prop
end

local function aturTutupTas(prop, terbuka, durasi)
	if not prop or not prop.lasTutupTas then return end
	local info = TweenInfo.new(durasi or 0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local targetCF = terbuka
		and (CFrame.new(0, 0.62, 0.48) * CFrame.Angles(math.rad(82), 0, 0))
		or CFrame.new(0, 0.17, 0)
	TweenService:Create(prop.lasTutupTas, info, { Value = targetCF }):Play()
end

local function cariAnimasiDuduk(origKar, origHum)
	local animScript = origKar and origKar:FindFirstChild("Animate")
	local sitVal = animScript and animScript:FindFirstChild("sit")
	local animObj = sitVal and sitVal:FindFirstChildOfClass("Animation")
	if animObj and animObj.AnimationId ~= "" then
		return animObj.AnimationId
	end
	if origHum and origHum.RigType == Enum.HumanoidRigType.R6 then
		return "rbxassetid://178130996"
	end
	return "rbxassetid://2506281703"
end

local function buatCloneDudukDiKursi(origKar, kursiTujuan, kursiAsal, adalahTeman)
	if not origKar or not origKar.Parent or not kursiTujuan or not kursiTujuan:IsA("BasePart") then
		return nil
	end
	local origRoot = origKar:FindFirstChild("HumanoidRootPart")
	local origHum = origKar:FindFirstChildOfClass("Humanoid")
	if not origRoot or not origHum then
		return nil
	end

	local relCF = CFrame.new(0, 1.65, 0)
	if kursiAsal and kursiAsal:IsA("BasePart") then
		local measured = kursiAsal.CFrame:ToObjectSpace(origRoot.CFrame)
		if math.abs(measured.Position.X) < 1.2 and math.abs(measured.Position.Z) < 1.2 and measured.Position.Y > 0.35 and measured.Position.Y < 4.5 then
			relCF = CFrame.new(0, measured.Position.Y, 0)
		end
	end

	local oldArch = origKar.Archivable
	origKar.Archivable = true
	local klon = origKar:Clone()
	origKar.Archivable = oldArch
	if not klon then
		return nil
	end

	klon.Name = adalahTeman and ("RigTeman_" .. origKar.Name) or ("RigCutsceneSaya_" .. origKar.Name)
	for _, d in ipairs(klon:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("Sound") then
			d:Destroy()
		elseif d.Name == "PropertiPerjalanan" or d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("Motor6D") or d:IsA("AnimationConstraint") or d:IsA("Attachment") then
			for _, attrNm in ipairs({ "BaseC0", "BaseCF", "BaseC0Lengan", "BaseCFLengan" }) do
				local baseVal = d:GetAttribute(attrNm)
				if typeof(baseVal) == "CFrame" then
					if attrNm == "BaseC0" or attrNm == "BaseC0Lengan" then
						pcall(function() d.C0 = baseVal end)
					else
						pcall(function() d.CFrame = baseVal end)
					end
					d:SetAttribute(attrNm, nil)
				end
			end
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.CastShadow = false
			d.LocalTransparencyModifier = 0
		end
	end

	local klonRoot = klon:FindFirstChild("HumanoidRootPart")
	local klonHum = klon:FindFirstChildOfClass("Humanoid")
	if not klonRoot or not klonHum then
		klon:Destroy()
		return nil
	end
	klonHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	klonHum.PlatformStand = false
	klonHum.AutoRotate = false
	klonHum.Sit = true
	klonRoot.Anchored = true
	klonRoot.CFrame = kursiTujuan.CFrame * relCF
	klon.Parent = folderVisualCutscene

	local animator = klonHum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = klonHum
	end
	local animInst = Instance.new("Animation")
	animInst.AnimationId = cariAnimasiDuduk(origKar, origHum)
	animInst.Parent = klon
	pcall(function()
		local track = animator:LoadAnimation(animInst)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Core
		track:Play(0)
	end)

	-- Jika teman R6, pastikan lengan tetap turun santai di pangkuan (tidak lurus 90 derajat) dan tidak menjalankan animasi pribadi
	if adalahTeman and klonHum.RigType == Enum.HumanoidRigType.R6 then
		animasikanLenganKarakter(klon, 4, 4, -2, 8, 4, -4, 2, 8, 0.05)
	end

	return klon
end

local function deteksiPetaKursiDariGerbong(gerbong)
	local hasil = {}
	if not gerbong then return hasil end
	local kursiParts = {}
	for i = 1, 4 do
		kursiParts[i] = gerbong:FindFirstChild("Kursi" .. tostring(i))
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hrp and hum and hum.Sit then
			local bestIdx, bestDist = nil, 7.5
			for i = 1, 4 do
				local k = kursiParts[i]
				if k and k:IsA("BasePart") then
					local dist = (hrp.Position - k.Position).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestIdx = i
					end
				end
			end
			if bestIdx then
				hasil[plr.UserId] = bestIdx
			end
		end
	end
	return hasil
end

local function siapkanVisualCutsceneKelompok(gerbong, kursiMapRaw)
	if gerbong and gerbong.Parent then
		gerbongAktif = gerbong
	end
	if type(kursiMapRaw) == "table" then
		local baru = {}
		for k, v in pairs(kursiMapRaw) do
			local uid = tonumber(k)
			local idx = tonumber(v)
			if uid and idx then
				baru[uid] = idx
			end
		end
		if next(baru) ~= nil then
			petaKursiAktif = baru
		end
	end
	if next(petaKursiAktif) == nil and gerbongAktif then
		petaKursiAktif = deteksiPetaKursiDariGerbong(gerbongAktif)
	end
	if not gerbongAktif or not gerbongAktif.Parent then
		return
	end

	bersihkanSemuaProperti()
	bersihkanRigVisualCutscene()
	folderVisualCutscene = Instance.new("Model")
	folderVisualCutscene.Name = "_VisualCutsceneKeretaLokal"
	folderVisualCutscene.Parent = workspace

	local kursi1 = gerbongAktif:FindFirstChild("Kursi1")
	local myServerSeatIdx = petaKursiAktif[pemain.UserId] or tonumber(pemain:GetAttribute("IndeksKursiCutscene")) or 1
	pemain:SetAttribute("CutsceneKursiServer", myServerSeatIdx)
	pemain:SetAttribute("CutsceneKursiVisual", 1)

	-- Jika pemain berada di kursi server != 1 (DUO/TRIO/SQUAD), tampilkan avatar aslinya di Kursi1 (acuan SOLO) lewat klon lokal
	if myServerSeatIdx ~= 1 and pemain.Character and kursi1 then
		local kursiAsalSaya = gerbongAktif:FindFirstChild("Kursi" .. tostring(myServerSeatIdx))
		avatarCutsceneSaya = buatCloneDudukDiKursi(pemain.Character, kursi1, kursiAsalSaya, false)
		sembunyikanSatuKarakterReal(pemain.Character, true)
	elseif pemain.Character then
		pulihkanSatuKarakterReal(pemain.Character)
	end

	-- Tampilkan teman satu rombongan duduk diam di bangku masing-masing (tukar Kursi1 -> myServerSeatIdx agar tidak bertumpuk)
	local function pasangTemanUntukPlayer(pLain, friendServerIdx)
		if not pLain or pLain == pemain or not pLain.Character then return end
		local visualIdx = (friendServerIdx == 1) and myServerSeatIdx or friendServerIdx
		if visualIdx == 1 then
			visualIdx = 2
		end
		local kursiTujuan = gerbongAktif:FindFirstChild("Kursi" .. tostring(visualIdx))
		local kursiAsal = gerbongAktif:FindFirstChild("Kursi" .. tostring(friendServerIdx))
		sembunyikanSatuKarakterReal(pLain.Character, true)
		if kursiTujuan then
			local cloneT = buatCloneDudukDiKursi(pLain.Character, kursiTujuan, kursiAsal, true)
			if cloneT then
				rigTemanCutscene[pLain.UserId] = { clone = cloneT, seatIdx = visualIdx }
			end
		end
	end

	for uid, friendIdx in pairs(petaKursiAktif) do
		if uid ~= pemain.UserId then
			local pLain = Players:GetPlayerByUserId(uid)
			if pLain then
				pasangTemanUntukPlayer(pLain, friendIdx)
			end
		end
	end

	task.spawn(function()
		local batas = os.clock() + 2.5
		while kameraCutsceneAktif and os.clock() < batas do
			for uid, friendIdx in pairs(petaKursiAktif) do
				if uid ~= pemain.UserId and not rigTemanCutscene[uid] then
					local pLain = Players:GetPlayerByUserId(uid)
					if pLain and pLain.Character and pLain.Character:FindFirstChild("HumanoidRootPart") then
						pasangTemanUntukPlayer(pLain, friendIdx)
					end
				end
			end
			task.wait(0.2)
		end
	end)
end

_G._InfoVisualCutscene = function()
	local karLokal = ambilKarakterCutsceneLokal()
	local hrpLokal = karLokal and karLokal:FindFirstChild("HumanoidRootPart")
	local temanInfo = {}
	for uid, info in pairs(rigTemanCutscene) do
		local c = info.clone
		local hrpT = c and c:FindFirstChild("HumanoidRootPart")
		temanInfo[tostring(uid)] = {
			seatIdx = info.seatIdx,
			pos = hrpT and { hrpT.Position.X, hrpT.Position.Y, hrpT.Position.Z } or nil,
			hasProperti = c and (c:FindFirstChild("PropertiPerjalanan") ~= nil) or false,
			animLengan = poseLenganAktif[c] ~= nil,
			visibleParts = c and c.Parent ~= nil or false,
		}
	end
	return {
		isCloneSelf = (avatarCutsceneSaya ~= nil),
		selfVisualSeat = 1,
		selfServerSeat = pemain:GetAttribute("CutsceneKursiServer"),
		selfPos = hrpLokal and { hrpLokal.Position.X, hrpLokal.Position.Y, hrpLokal.Position.Z } or nil,
		selfHasProperti = karLokal and (karLokal:FindFirstChild("PropertiPerjalanan") ~= nil) or false,
		friends = temanInfo,
		hiddenRealFriends = temanSedangDisembunyikan,
	}
end

local function jalankanAksiPropertiLokal(fn)
	if not perjalananAktif or not kameraCutsceneAktif then
		return
	end
	local karLokal = ambilKarakterCutsceneLokal()
	if not karLokal or not karLokal.Parent then
		return
	end
	local prop = pastikanPropertiKarakter(karLokal)
	if prop then
		fn(karLokal, prop)
	end
end

local function fadeTirai(transparansiTarget, durasi)
	TweenService:Create(
		tirai,
		TweenInfo.new(durasi or 0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ BackgroundTransparency = transparansiTarget }
	):Play()
end

local function sembunyikanSubtitel(cepat)
	local durasi = cepat and 0.14 or 0.45
	kartuSubtitel.BackgroundTransparency = 1
	labelSubtitel.BackgroundTransparency = 1
	garisSubtitel.Transparency = 1
	TweenService:Create(labelSubtitel, TweenInfo.new(durasi), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	TweenService:Create(strokeTeksSubtitel, TweenInfo.new(durasi), {
		Transparency = 1,
	}):Play()
	if _G._AturSembunyiTasUI then
		_G._AturSembunyiTasUI("subtitel", false)
	end
end

local function escapeRichText(str)
	return tostring(str or "")
		:gsub("&", "&amp;")
		:gsub("<", "&lt;")
		:gsub(">", "&gt;")
end

local function adalahInfoSistemSubtitel(teksStr, gaya)
	if gaya == "suara" or gaya == "pengumuman" or gaya == "sistem" then
		return true
	end
	if string.sub(teksStr, 1, 1) == "[" then
		return true
	end
	if string.find(teksStr, "^Perhatian")
		or string.find(teksStr, "^Menunggu ")
		or string.find(teksStr, "^Sambungan ")
		or string.find(teksStr, "^Telepon sedang ")
		or string.find(teksStr, "^Tutup pintu pos dulu")
		or string.find(teksStr, "^Tekan ")
		or string.find(teksStr, "^Senter ")
		or string.find(teksStr, "^Kertas kode ")
		or string.find(teksStr, "^Kamu belum ")
	then
		return true
	end
	local awal = string.sub(teksStr, 1, 22)
	if string.find(awal, ":") then
		return true
	end
	return false
end

local function tampilkanSubtitel(teks, gaya, durasiOpsional)
	tokenSubtitel += 1
	local tokenIni = tokenSubtitel
	local teksStr = tostring(teks or "")
	local teksPolos = teksStr
	local awalKetik = 0

	sesuaikanUkuranSubtitelLayar()
	if gaya == "suara" or gaya == "pengumuman" or string.find(teksStr, "^Perhatian") or string.find(teksStr, "^%[?Pengumuman%]?%s*:") then
		local isiPeng = string.gsub(teksStr, "^%[?Pengumuman%]?%s*:%s*", "")
		teksPolos = "Pengumuman : " .. isiPeng
		awalKetik = 13
		labelSubtitel.RichText = false
		labelSubtitel.Text = teksPolos
		labelSubtitel.Font = Enum.Font.GothamSemibold
		labelSubtitel.TextColor3 = Color3.fromRGB(246, 246, 248)
	elseif string.find(teksStr, "^Petugas%s*:") then
		local isiPetugas = string.gsub(teksStr, "^Petugas%s*:%s*", "")
		teksPolos = "Petugas : " .. isiPetugas
		awalKetik = 10
		labelSubtitel.RichText = false
		labelSubtitel.Text = teksPolos
		labelSubtitel.Font = Enum.Font.GothamSemibold
		labelSubtitel.TextColor3 = Color3.fromRGB(246, 246, 248)
	elseif adalahInfoSistemSubtitel(teksStr, gaya) then
		teksPolos = teksStr
		awalKetik = 0
		labelSubtitel.RichText = false
		labelSubtitel.Text = teksStr
		labelSubtitel.Font = Enum.Font.GothamSemibold
		labelSubtitel.TextColor3 = Color3.fromRGB(246, 246, 248)
	else
		local isiAku = string.gsub(teksStr, "^Aku%s*:%s*", "")
		teksPolos = "Aku : " .. isiAku
		awalKetik = 6
		labelSubtitel.RichText = false
		labelSubtitel.Text = teksPolos
		labelSubtitel.Font = Enum.Font.GothamSemibold
		labelSubtitel.TextColor3 = Color3.fromRGB(246, 246, 248)
	end

	labelSubtitel.MaxVisibleGraphemes = awalKetik
	kartuSubtitel.BackgroundTransparency = 1
	labelSubtitel.BackgroundTransparency = 1
	garisSubtitel.Transparency = 1
	TweenService:Create(labelSubtitel, TweenInfo.new(0.20), {
		TextTransparency = 0,
		TextStrokeTransparency = targetTextStrokeTransSubtitel,
	}):Play()
	TweenService:Create(strokeTeksSubtitel, TweenInfo.new(0.20), {
		Transparency = targetStrokeTransSubtitel,
	}):Play()

	-- Khusus momen kaget/jumpscare ("itu siapa", "astaga", "hah?!", gaya="kaget"): JANGAN bunyikan suara ketikan "terititit" agar jumpscare makin menegangkan!
	local teksKecil = string.lower(teksStr)
	local tanpaSuaraKetik = (gaya == "kaget")
		or (string.find(teksKecil, "itu siapa", 1, true) ~= nil)
		or (string.find(teksKecil, "astaga", 1, true) ~= nil)
		or (string.find(teksKecil, "bujang", 1, true) ~= nil)
		or (string.find(teksKecil, "hah?!", 1, true) ~= nil)

	-- Suara efek ketikan mengalir ("terititit-tit-tit...") bergaya Among Us: menyala mulus selama teks mengetik, langsung berhenti begitu huruf terakhir selesai!
	local suaraKetikLoop = SoundService:FindFirstChild("SuaraKetikAlurLoop")
	if not suaraKetikLoop then
		suaraKetikLoop = Instance.new("Sound")
		suaraKetikLoop.Name = "SuaraKetikAlurLoop"
		suaraKetikLoop.SoundId = "rbxassetid://102395108287439" -- among us ejected text sound (1.509s)
		suaraKetikLoop.Looped = true
		suaraKetikLoop.Volume = 0.42
		suaraKetikLoop.Parent = SoundService
	end
	if tanpaSuaraKetik then
		suaraKetikLoop:Stop()
	else
		if string.find(teksStr, "^Petugas%s*:") then
			suaraKetikLoop.PlaybackSpeed = 0.90
		elseif adalahInfoSistemSubtitel(teksStr, gaya) or gaya == "peringatan" then
			suaraKetikLoop.PlaybackSpeed = 1.00
		else
			suaraKetikLoop.PlaybackSpeed = 1.06
		end
		suaraKetikLoop.TimePosition = 0
		suaraKetikLoop:Play()
	end

	-- Animasi ketikan halus menggunakan MaxVisibleGraphemes (aman dengan RichText, tidak loncat baris!)
	task.spawn(function()
		local idx = 0
		for first, last in utf8.graphemes(teksPolos) do
			if tokenSubtitel ~= tokenIni then
				return
			end
			idx += 1
			if idx > awalKetik then
				labelSubtitel.MaxVisibleGraphemes = idx
				local ch = string.sub(teksPolos, first, last)
				if ch == "." or ch == "?" or ch == "!" or ch == "…" or ch == "—" then
					task.wait(0.14)
				elseif ch == "," then
					task.wait(0.095)
				elseif ch == " " then
					task.wait(0.024)
				else
					task.wait(0.040)
				end
			end
		end
		if tokenSubtitel ~= tokenIni then
			return
		end
		if suaraKetikLoop and suaraKetikLoop.Parent then
			suaraKetikLoop:Stop()
		end
		labelSubtitel.MaxVisibleGraphemes = -1

		local jedaBaca = tonumber(durasiOpsional) or math.clamp(4.4 + #teksStr * 0.045, 5.0, 8.8)
		task.wait(jedaBaca)
		if tokenSubtitel ~= tokenIni then
			return
		end
		sembunyikanSubtitel(false)
	end)
end

local function tampilkanTujuan(teks)
	local teksStr = tostring(teks or "")
	if teksStr == "" then
		tujuanAktif = false
		tujuanAdaUpdate = false
		kartuTujuan.Visible = false
		kartuTujuan.BackgroundTransparency = 1
		garisTujuan.Transparency = 1
		labelTujuan.TextTransparency = 1
		labelTujuan.Text = ""
		return
	end
	if tujuanAktif and tujuanTertutup and labelTujuan.Text ~= teksStr then
		tujuanAdaUpdate = true
	end
	tujuanAktif = true
	labelTujuan.Text = teksStr
	kartuTujuan.Visible = true
	perbaruiModeKartuTujuan()
	TweenService:Create(kartuTujuan, TweenInfo.new(0.25), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(garisTujuan, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
	TweenService:Create(labelTujuan, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	lblJudulTujuan.TextTransparency = 0
	btnToggleTujuan.TextTransparency = 0
	btnToggleTujuan.BackgroundTransparency = 0
	stToggleTuj.Transparency = 0.2
end

local function sembunyikanTujuan()
	tujuanAktif = false
	tujuanAdaUpdate = false
	local tw = TweenService:Create(kartuTujuan, TweenInfo.new(0.22), { BackgroundTransparency = 1 })
	tw:Play()
	TweenService:Create(garisTujuan, TweenInfo.new(0.22), { Transparency = 1 }):Play()
	TweenService:Create(labelTujuan, TweenInfo.new(0.22), { TextTransparency = 1 }):Play()
	lblJudulTujuan.TextTransparency = 1
	btnToggleTujuan.TextTransparency = 1
	btnToggleTujuan.BackgroundTransparency = 1
	stToggleTuj.Transparency = 1
	task.delay(0.24, function()
		if not tujuanAktif then
			kartuTujuan.Visible = false
		end
	end)
end

local function adalahBagianTanahAtauRel(nama)
	return string.find(nama, "Tanah") ~= nil
		or string.find(nama, "PeronLantai") ~= nil
		or string.find(nama, "GarisKuning") ~= nil
		or string.find(nama, "Ballast") ~= nil
		or string.find(nama, "^Rel") ~= nil
		or string.find(nama, "^Bantalan") ~= nil
end

local function siapkanPemandangan(folder)
	folderPemandangan = folder
	dataLapisan = {}
	dataTanahUtama = {}
	dataBantalanRel = {}
	jarakTanah = 0
	if not folderPemandangan then
		return
	end

	local paket = folderPemandangan.Parent
	local hutanAwal = paket and paket:FindFirstChild("HutanAwal")
	folderHutanAktif = hutanAwal
	if hutanAwal then
		for _, namaTanah in ipairs({
			"TanahKiri", "TanahKanan", "TanahTengah", "Ballast",
			"BahuBallastKiri", "BahuBallastKanan",
			"TanahLembapKiri", "TanahLembapKanan",
			"LerengTanahKiri", "LerengTanahKanan",
		}) do
			local p = hutanAwal:FindFirstChild(namaTanah)
			if p and p:IsA("BasePart") then
				table.insert(dataTanahUtama, { part = p, awal = p.CFrame })
			end
		end
		for _, d in ipairs(hutanAwal:GetChildren()) do
			if d:IsA("BasePart") and string.find(d.Name, "^Bantalan") then
				table.insert(dataBantalanRel, { part = d, awal = d.CFrame })
			end
		end
	end

	dataKedungrejo = {}
	modeKedungrejo = "sembunyi"
	sembunyikanPohonLoop = false
	modePemandangan = "kota"

	for _, lapisan in ipairs(folderPemandangan:GetChildren()) do
		if lapisan.Name == "StasiunPondokSimalungun" or lapisan.Name == "StasiunKedungrejo" then
			for _, p in ipairs(lapisan:GetDescendants()) do
				if p:IsA("BasePart") then
					local awal = p.CFrame
					table.insert(dataKedungrejo, { part = p, awal = awal })
					p.CFrame = awal + Vector3.new(0, -260, 0)
				end
			end
			continue
		end
		local kecepatan = tonumber(lapisan:GetAttribute("Kecepatan")) or 22
		local bukanLoop = lapisan:GetAttribute("BukanLoop") == true
		local hutanLayer = lapisan:GetAttribute("HutanLayer") == true
		local kotaLayer = lapisan:GetAttribute("KotaLayer") == true
		local units = {}

		if bukanLoop then
			-- PeronAwal: gerakkan setiap tiang & lampu peron secara konsisten ke arah +Z tanpa menggerakkan lantai/tanah
			for _, objek in ipairs(lapisan:GetDescendants()) do
				if objek:IsA("BasePart") and not adalahBagianTanahAtauRel(objek.Name) then
					table.insert(units, {
						zRef = objek.Position.Z,
						bagian = { { part = objek, awal = objek.CFrame } },
					})
				end
			end
		else
			-- Lapisan pohon berulang: bungkus per pohon/unit pada siklus 160 stud [-80..+80] jauh di luar jendela agar tidak pernah melompat di depan jendela
			for _, anak in ipairs(lapisan:GetChildren()) do
				if anak:IsA("Model") then
					if string.find(anak.Name, "^Salinan") then
						for _, sub in ipairs(anak:GetChildren()) do
							if sub:IsA("BasePart") and not adalahBagianTanahAtauRel(sub.Name) then
								table.insert(units, {
									zRef = sub.Position.Z,
									bagian = { { part = sub, awal = sub.CFrame } },
								})
							end
						end
					else
						local bagianUnit = {}
						local sumZ, nZ = 0, 0
						for _, p in ipairs(anak:GetDescendants()) do
							if p:IsA("BasePart") and not adalahBagianTanahAtauRel(p.Name) then
								table.insert(bagianUnit, { part = p, awal = p.CFrame })
								sumZ += p.Position.Z
								nZ += 1
							end
						end
						if nZ > 0 then
							table.insert(units, {
								zRef = sumZ / nZ,
								bagian = bagianUnit,
							})
						end
					end
				elseif anak:IsA("BasePart") and not adalahBagianTanahAtauRel(anak.Name) then
					table.insert(units, {
						zRef = anak.Position.Z,
						bagian = { { part = anak, awal = anak.CFrame } },
					})
				end
			end
		end

		table.insert(dataLapisan, {
			nama = lapisan.Name,
			kecepatan = kecepatan,
			bukanLoop = bukanLoop,
			hutanLayer = hutanLayer,
			kotaLayer = kotaLayer,
			jarak = 0,
			units = units,
		})
	end
end

local function hentikanKameraSambungan()
	if koneksiKameraSambungan then
		koneksiKameraSambungan:Disconnect()
		koneksiKameraSambungan = nil
	end
end

local function hentikanAnimasiKeretaDepan(sembunyikan)
	if koneksiKeretaDepan then
		koneksiKeretaDepan:Disconnect()
		koneksiKeretaDepan = nil
	end
	if sembunyikan and dataKeretaDepan then
		for _, info in ipairs(dataKeretaDepan.bagian) do
			if info.part and info.part.Parent then
				info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
			end
		end
		for _, lampu in ipairs(dataKeretaDepan.lampuMerah) do
			local p = lampu.part
			if p and p.Parent then
				p.Transparency = 1
				if lampu.pl then lampu.pl.Brightness = 0 end
				for _, sg in ipairs(p:GetChildren()) do
					if sg:IsA("SurfaceGui") then sg.Enabled = false end
				end
			end
		end
	end
end

local function siapkanKeretaDepanLepas(paket)
	hentikanAnimasiKeretaDepan(false)
	if not paket then
		local gerbong = folderHutanAktif and folderHutanAktif.Parent
		paket = gerbong
	end
	if not paket then return nil end

	local bagian = {}
	for _, namaModel in ipairs({ "GerbongPenumpang2", "Lokomotif" }) do
		local mdl = paket:FindFirstChild(namaModel)
		if mdl then
			for _, d in ipairs(mdl:GetDescendants()) do
				if d:IsA("BasePart") then
					local cfAwal = d:GetAttribute("CFAwalClient")
					if typeof(cfAwal) ~= "CFrame" then
						cfAwal = d.CFrame
						d:SetAttribute("CFAwalClient", cfAwal)
					end
					table.insert(bagian, { part = d, awal = cfAwal })
				end
			end
		end
	end
	local koplerModel = paket:FindFirstChild("Kopler")
	if koplerModel then
		for _, d in ipairs(koplerModel:GetDescendants()) do
			if d:IsA("BasePart") and string.find(d.Name, "KoplerLoko") then
				local cfAwal = d:GetAttribute("CFAwalClient")
				if typeof(cfAwal) ~= "CFrame" then
					cfAwal = d.CFrame
					d:SetAttribute("CFAwalClient", cfAwal)
				end
				table.insert(bagian, { part = d, awal = cfAwal })
			end
		end
	end

	local lampuMerah = {}
	local rangkaianDepan = paket:FindFirstChild("RangkaianDepanJauh")
	if rangkaianDepan then
		for _, namaLampu in ipairs({ "LampuMerahKiri", "LampuMerahKanan" }) do
			local p = rangkaianDepan:FindFirstChild(namaLampu)
			if p and p:IsA("BasePart") then
				local cfAwal = p:GetAttribute("CFAwalClient")
				if typeof(cfAwal) ~= "CFrame" then
					cfAwal = p.CFrame
					p:SetAttribute("CFAwalClient", cfAwal)
				end
				local sizeAwal = p:GetAttribute("SizeAwalClient")
				if typeof(sizeAwal) ~= "Vector3" then
					sizeAwal = p.Size
					p:SetAttribute("SizeAwalClient", sizeAwal)
				end
				table.insert(lampuMerah, {
					part = p,
					awal = cfAwal,
					sizeAwal = sizeAwal,
					pl = p:FindFirstChildOfClass("PointLight"),
				})
			end
		end
	end

	dataKeretaDepan = {
		paket = paket,
		bagian = bagian,
		lampuMerah = lampuMerah,
		waktuMulai = nil,
	}

	-- Posisikan awal celah lepas (-8 stud) saat layar masih gelap sebelum terbangun
	local geserAwal = Vector3.new(0, 0, -8)
	for _, info in ipairs(bagian) do
		if info.part and info.part.Parent then
			info.part.CFrame = info.awal + geserAwal
		end
	end
	for _, lampu in ipairs(lampuMerah) do
		local p = lampu.part
		if p and p.Parent then
			p.CFrame = lampu.awal + geserAwal
			p.Size = lampu.sizeAwal
			p.Transparency = 0
			if lampu.pl then lampu.pl.Brightness = 0.65 end
			for _, sg in ipairs(p:GetChildren()) do
				if sg:IsA("SurfaceGui") then
					sg.Enabled = true
					local fr = sg:FindFirstChild("Cahaya")
					if fr then
						fr.BackgroundTransparency = 0
						local inti = fr:FindFirstChild("Inti")
						if inti then inti.BackgroundTransparency = 0 end
					end
				end
			end
		end
	end

	return dataKeretaDepan
end

local function mulaiAnimasiKeretaDepanLepas(paket)
	if not dataKeretaDepan or (paket and dataKeretaDepan.paket ~= paket) then
		siapkanKeretaDepanLepas(paket)
	end
	if not dataKeretaDepan then return end
	if koneksiKeretaDepan then return end -- Sudah berjalan mulus, jangan direset!

	dataKeretaDepan.waktuMulai = os.clock()
	local durasiTotal = 7.80 -- Mencakup gerbong_lepas (25.40s) -> lihat_sambungan (26.70..31.60s) -> berhenti_hutan (31.60..33.20s)

	koneksiKeretaDepan = RunService.RenderStepped:Connect(function()
		if not dataKeretaDepan or not dataKeretaDepan.paket or not dataKeretaDepan.paket.Parent then
			hentikanAnimasiKeretaDepan(false)
			return
		end
		local elapsed = math.max(0, os.clock() - dataKeretaDepan.waktuMulai)
		local u = math.clamp(elapsed / durasiTotal, 0, 1)

		-- Kecepatan kontinu tanpa pernah berhenti: mulai dari 11.5 stud/detik saat terlepas dan terus menjauh di rel yang sama
		local jarakZ = 6 + 11.5 * elapsed + 0.85 * elapsed * elapsed
		local geser = Vector3.new(0, 0, -jarakZ)

		for _, info in ipairs(dataKeretaDepan.bagian) do
			if info.part and info.part.Parent then
				info.part.CFrame = info.awal + geser
			end
		end

		local skalaLampu = math.clamp(1 - u * 0.62, 0.28, 1)
		local alphaHilang = (u > 0.74) and ((u - 0.74) / 0.26) or 0
		local trLampu = math.clamp(alphaHilang, 0, 1)
		local brLampu = 0.65 * (1 - trLampu)

		for _, lampu in ipairs(dataKeretaDepan.lampuMerah) do
			local p = lampu.part
			if p and p.Parent then
				p.Size = lampu.sizeAwal * skalaLampu
				p.CFrame = lampu.awal + geser
				p.Transparency = trLampu
				if lampu.pl then lampu.pl.Brightness = brLampu end
				for _, sg in ipairs(p:GetChildren()) do
					if sg:IsA("SurfaceGui") then
						sg.Enabled = (trLampu < 0.98)
						local fr = sg:FindFirstChild("Cahaya")
						if fr then
							fr.BackgroundTransparency = trLampu
							local inti = fr:FindFirstChild("Inti")
							if inti then inti.BackgroundTransparency = trLampu end
						end
					end
				end
			end
		end

		if u >= 1 then
			hentikanAnimasiKeretaDepan(true)
		end
	end)
end

local function hentikanLoopEfek(kembaliKeLobi)
	perjalananAktif = false
	sedangTidur = false
	kameraCutsceneAktif = false
	_G._KameraDudukKeretaAktif = false
	sembunyikanAvatarTemanLokal(false)
	offsetTidurTarget = Vector3.zero
	offsetTidurSekarang = Vector3.zero
	hentikanKameraSambungan()
	if koneksiRender then
		koneksiRender:Disconnect()
		koneksiRender = nil
	end
	local humanoid = ambilHumanoid()
	if humanoid then
		humanoid.CameraOffset = Vector3.zero
	end
	local cam = workspace.CurrentCamera
	if cam then
		if not kembaliKeLobi then
			_G._SedangDalamPerjalananChapter1 = true
			if _G._AturKameraFirstPerson then
				local kar = pemain.Character
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				local arahDepan = (hrp and hrp.CFrame.LookVector) or Vector3.new(0, 0, -1)
				_G._AturKameraFirstPerson(true, {
					paksaCustom = true,
					arahPandang = arahDepan,
				})
			else
				cam.CameraType = Enum.CameraType.Custom
				if humanoid then
					cam.CameraSubject = humanoid
				end
			end
		else
			cam.CameraType = Enum.CameraType.Custom
			if humanoid then
				cam.CameraSubject = humanoid
			end
		end
	end
end

local function mulaiLoopEfek()
	if koneksiRender then
		koneksiRender:Disconnect()
	end

	waktuMulaiGoyang = os.clock()
	koneksiRender = RunService.RenderStepped:Connect(function(dt)
		local langkah = math.min(1, dt * lajuPerubahanKecepatan)
		kecepatanSkala = kecepatanSkala + (targetKecepatanSkala - kecepatanSkala) * langkah

		local setengahSiklus = panjangSiklusPemandangan / 2
		jarakTanah = jarakTanah + (dt * kecepatanTanah * kecepatanSkala)
		-- Tanah & rel tetap menyambung diam di tempat tanpa potongan lantai yang meluncur
		for _, info in ipairs(dataTanahUtama) do
			if info.part and info.part.Parent then
				info.part.CFrame = info.awal
			end
		end

		-- Animasi Stasiun Kedungrejo: melambat masuk -> berhenti di depan jendela -> menjauh saat berangkat
		if #dataKedungrejo > 0 then
			if modeKedungrejo == "sembunyi" then
				-- tetap di bawah tanah
			elseif modeKedungrejo == "siap" then
				local geser = Vector3.new(0, 0, -48)
				for _, info in ipairs(dataKedungrejo) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal + geser
					end
				end
			elseif modeKedungrejo == "masuk" then
				local u = math.clamp((os.clock() - waktuMulaiKedungrejo) / math.max(0.1, durasiKedungrejo), 0, 1)
				local easeOut = 1 - (1 - u) * (1 - u) * (1 - u)
				local zOff = -48 * (1 - easeOut)
				local geser = Vector3.new(0, 0, zOff)
				for _, info in ipairs(dataKedungrejo) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal + geser
					end
				end
				kecepatanSkala = 0.78 * (1 - u) * (1 - u)
				targetKecepatanSkala = kecepatanSkala
			elseif modeKedungrejo == "berhenti" then
				for _, info in ipairs(dataKedungrejo) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal
					end
				end
				kecepatanSkala = 0
				targetKecepatanSkala = 0
			elseif modeKedungrejo == "berangkat" then
				local u = math.clamp((os.clock() - waktuMulaiKedungrejo) / math.max(0.1, durasiKedungrejo), 0, 1)
				if u >= 1 then
					modeKedungrejo = "sembunyi"
					for _, info in ipairs(dataKedungrejo) do
						if info.part and info.part.Parent then
							info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
						end
					end
				else
					local zOff = 118 * (u ^ 2.15)
					local geser = Vector3.new(0, 0, zOff)
					for _, info in ipairs(dataKedungrejo) do
						if info.part and info.part.Parent then
							info.part.CFrame = info.awal + geser
						end
					end
				end
			end
		end
		local geserBantalanZ = Vector3.new(0, 0, jarakTanah % 2.0)
		for _, info in ipairs(dataBantalanRel) do
			if info.part and info.part.Parent then
				info.part.CFrame = info.awal + geserBantalanZ
			end
		end

		for _, lapisan in ipairs(dataLapisan) do
			lapisan.jarak = lapisan.jarak + (dt * lapisan.kecepatan * kecepatanSkala)
			if lapisan.bukanLoop then
				local geserZ = lapisan.jarak
				for _, unit in ipairs(lapisan.units) do
					local zSekarang = unit.zRef + geserZ
					for _, info in ipairs(unit.bagian) do
						if info.part and info.part.Parent then
							if zSekarang > 85 then
								info.part.CFrame = info.awal + Vector3.new(0, -120, 0)
							else
								info.part.CFrame = info.awal + Vector3.new(0, 0, geserZ)
							end
						end
					end
				end
			else
				local harusSembunyi = sembunyikanPohonLoop
					or (modePemandangan == "kota" and not lapisan.kotaLayer)
					or (modePemandangan == "hutan" and lapisan.kotaLayer)
				if harusSembunyi then
					for _, unit in ipairs(lapisan.units) do
						for _, info in ipairs(unit.bagian) do
							if info.part and info.part.Parent then
								info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
							end
						end
					end
				else
					for _, unit in ipairs(lapisan.units) do
						local zBaru = ((unit.zRef + lapisan.jarak + setengahSiklus) % panjangSiklusPemandangan) - setengahSiklus
						local deltaZ = zBaru - unit.zRef
						for _, info in ipairs(unit.bagian) do
							if info.part and info.part.Parent then
								info.part.CFrame = info.awal + Vector3.new(0, 0, deltaZ)
							end
						end
					end
				end
			end
		end

		local humanoid = ambilHumanoid()
		if humanoid then
			local t = os.clock() - waktuMulaiGoyang
			local skalaGoyang = sedangTidur and (kecepatanSkala * 0.35) or kecepatanSkala
			local goyangX = (math.sin(t * 6.4) * 0.048 + math.sin(t * 14.5) * 0.015) * skalaGoyang
			local goyangY = (math.abs(math.cos(t * 12.8)) * 0.038 + math.sin(t * 3.1) * 0.014) * skalaGoyang
			local goyangZ = (math.sin(t * 4.2) * 0.022) * skalaGoyang

			local sentakX, sentakY, sentakZ = 0, 0, 0
			local sisaSentak = waktuAkhirSentakan - os.clock()
			if sisaSentak > 0 then
				local kekuatan = math.clamp(sisaSentak / 0.45, 0, 1)
				sentakX = math.sin(t * 42) * 0.18 * kekuatan
				sentakY = math.cos(t * 36) * 0.22 * kekuatan
				sentakZ = -0.32 * kekuatan
			end

			offsetTidurSekarang = offsetTidurSekarang:Lerp(offsetTidurTarget, math.min(1, dt * 1.45))
			local targetOffset = Vector3.new(goyangX + sentakX, goyangY + sentakY, goyangZ + sentakZ) + offsetTidurSekarang
			if kameraCutsceneAktif and not koneksiKameraSambungan then
				_G._KameraDudukKeretaAktif = true
				sembunyikanAvatarTemanLokal(true)
				local cam = workspace.CurrentCamera
				local karakter = ambilKarakterCutsceneLokal()
				local root = karakter and karakter:FindFirstChild("HumanoidRootPart")
				local humCutscene = karakter and karakter:FindFirstChildOfClass("Humanoid")
				if cam and root then
					cam.CameraType = Enum.CameraType.Scriptable
					for _, bp in ipairs(karakter:GetDescendants()) do
						if bp:IsA("BasePart") then
							bp.LocalTransparencyModifier = 0
						end
					end
					if avatarCutsceneSaya and avatarCutsceneSaya.Parent and pemain.Character then
						for _, bp in ipairs(pemain.Character:GetDescendants()) do
							if bp:IsA("BasePart") then
								bp.LocalTransparencyModifier = 1
							end
						end
					end
					local lantaiGerbong = folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong") and folderHutanAktif.Parent.Gerbong:FindFirstChild("GerbongLantai")
					if lantaiGerbong then
						pusatXGerbong = lantaiGerbong.Position.X
					end
					local tandaKiri = (root.Position.X < pusatXGerbong) and -1 or 1
					local offsetEfek = Vector3.new(goyangX + sentakX, goyangY + sentakY, goyangZ + sentakZ) + offsetTidurSekarang
					local targetKamRel, targetLihatRel
					if modeKameraDuduk == "tiket" then
						-- Kamera dekat dari lorong depan menyorot karakter, tas kerja di pangkuan, dan tiket "PEMATANG SIANTAR" di tangan
						targetKamRel = Vector3.new(-tandaKiri * 1.95, 0.65, -2.65)
						targetLihatRel = Vector3.new(tandaKiri * 0.12, -0.05, -0.55)
					elseif modeKameraDuduk == "biskuit" then
						-- Kamera depan-samping dekat menyorot tas terbuka, bungkus biskuit, dan karakter makan 1 gigitan biskuit dengan pepohonan malam di jendela
						targetKamRel = Vector3.new(-tandaKiri * 2.25, 0.80, -2.85)
						targetLihatRel = Vector3.new(tandaKiri * 0.18, 0.14, -0.35)
					elseif modeKameraDuduk == "tidur" then
						-- Kamera samping-depan saat karakter bersandar & kepala menunduk tidur tanpa menembus kursi/jendela
						targetKamRel = Vector3.new(-tandaKiri * 2.15, 0.88, -2.65)
						targetLihatRel = Vector3.new(tandaKiri * 0.40, 0.05 + offsetTidurSekarang.Y * 0.6, -0.15)
					elseif modeKameraDuduk == "kedungrejo" then
						-- Kamera di lorong sedikit di depan karakter menghadap langsung ke jendela luar (papan "PONDOK SIMALUNGUN", bangku besi, lampu kuning)
						targetKamRel = Vector3.new(-tandaKiri * 2.15, 0.72, -1.75)
						targetLihatRel = Vector3.new(tandaKiri * 8.50, 0.35, -3.65)
					elseif modeKameraDuduk == "jendela_malam" then
						-- Kamera samping-depan tenang memperlihatkan karakter bersandar & pepohonan malam melintas di jendela
						targetKamRel = Vector3.new(-tandaKiri * 2.20, 0.85, -2.55)
						targetLihatRel = Vector3.new(tandaKiri * 0.85, 0.20, -0.45)
					elseif modeKameraDuduk == "hutan_tinggi" then
						-- Cutscene melintasi hutan tinggi: kamera rendah di lorong mendongak keluar jendela menyorot pohon pinus raksasa melintas cepat
						local gerakMendongak = math.sin(t * 0.65) * 0.35
						targetKamRel = Vector3.new(-tandaKiri * 2.05, 0.42, -1.35)
						targetLihatRel = Vector3.new(tandaKiri * 11.50, 2.85 + gerakMendongak, -5.20)
					elseif modeKameraDuduk == "hutan_ngeri" then
						-- Cutscene reaksi ngeri: kamera dekat menyorot karakter gelisah sambil siluet pepohonan gelap melintas di kaca jendela
						targetKamRel = Vector3.new(-tandaKiri * 2.25, 0.92, -2.35)
						targetLihatRel = Vector3.new(tandaKiri * 1.45, 0.52, -0.55)
					elseif modeKameraDuduk == "tersentak" then
						-- Kamera dari lorong depan-samping saat karakter tersentak & menoleh ke sambungan depan
						targetKamRel = Vector3.new(-tandaKiri * 2.15, 0.90, -2.55)
						targetLihatRel = Vector3.new(tandaKiri * 0.20, 0.25, -0.20)
					else
						-- "depan_samping": terlihat jelas karakter duduk dengan tas kerja di pangkuan, kartu pegawai, serta peron/pohon melintas di jendela
						targetKamRel = Vector3.new(-tandaKiri * 2.25, 0.90, -2.70)
						targetLihatRel = Vector3.new(tandaKiri * 0.30, -0.12, -0.30)
					end
					if (humCutscene or humanoid).RigType == Enum.HumanoidRigType.R6 and modeKameraDuduk ~= "hutan_tinggi" and modeKameraDuduk ~= "kedungrejo" then
						targetKamRel = targetKamRel + Vector3.new(-tandaKiri * 0.28, 0.16, -0.15)
					end
					kameraFokusSekarang = kameraFokusSekarang:Lerp(targetKamRel, math.min(1, dt * 4.2))
					kameraLihatSekarang = kameraLihatSekarang:Lerp(targetLihatRel, math.min(1, dt * 4.2))
					local posKam = root.Position + kameraFokusSekarang + offsetEfek
					local posLihat = root.Position + kameraLihatSekarang
					cam.CFrame = CFrame.lookAt(posKam, posLihat)
				end
				humanoid.CameraOffset = Vector3.zero
			else
				_G._KameraDudukKeretaAktif = false
				humanoid.CameraOffset = humanoid.CameraOffset:Lerp(targetOffset, math.min(1, dt * 12))
			end
		end
	end)
end

local function resetPenuhKeLobiKlien()
	perjalananAktif = false
	sedangTidur = false
	kameraCutsceneAktif = false
	_G._KameraDudukKeretaAktif = false
	_G._SedangDalamPerjalananChapter1 = false
	_G._SudahCutsceneCahayaJauh = false
	_G._SudahCutscenePapanPos = false
	_G._SedangCutsceneZoomLampu = false
	if _G._KoneksiCekPapanPos then
		_G._KoneksiCekPapanPos:Disconnect()
		_G._KoneksiCekPapanPos = nil
	end
	if _G._HentikanArahanSenter then _G._HentikanArahanSenter() end
	if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
	if _G._HentikanEfekPosKM20 then _G._HentikanEfekPosKM20() end
	petaKursiAktif = {}
	gerbongAktif = nil
	bersihkanSemuaProperti()
	bersihkanRigVisualCutscene()
	hentikanLoopEfek(true)
	sembunyikanAvatarTemanLokal(false)
	tirai.BackgroundTransparency = 1
	labelWaktuLewat.TextTransparency = 1
	sembunyikanSubtitel(true)
	sembunyikanTujuan()
	if _G._AturKameraFirstPerson then
		_G._AturKameraFirstPerson(false)
	end
end

pemain.CharacterAdded:Connect(function()
	resetPenuhKeLobiKlien()
end)

remoteStatus.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then
		return
	end

	if payload.jenis == "reset_lobi_penuh" then
		resetPenuhKeLobiKlien()
		return
	end

	if payload.jenis == "pengumuman" and type(payload.teks) == "string" then
		tampilkanSubtitel(payload.teks, payload.gaya)
		return
	end

	if payload.jenis ~= "fase" then
		return
	end

	if payload.nama == "naik" then
		perjalananAktif = true
		_G._SedangDalamPerjalananChapter1 = true
		_G._KameraDudukKeretaAktif = true
		if _G._AturKameraFirstPerson then
			_G._AturKameraFirstPerson(true)
		end
		_G._SudahCutsceneCahayaJauh = false
		if _G._KoneksiCekTurunKereta then
			_G._KoneksiCekTurunKereta:Disconnect()
			_G._KoneksiCekTurunKereta = nil
		end
		_G._SudahCutscenePapanPos = false
		if _G._KoneksiCekPapanPos then
			_G._KoneksiCekPapanPos:Disconnect()
			_G._KoneksiCekPapanPos = nil
		end
		if _G._PenghalangBelumSenter and _G._PenghalangBelumSenter.Parent then
			_G._PenghalangBelumSenter:Destroy()
			_G._PenghalangBelumSenter = nil
		end
		sedangTidur = false
		kameraCutsceneAktif = true
		petaKursiAktif = {}
		if type(payload.kursiMap) == "table" then
			for k, v in pairs(payload.kursiMap) do
				local uid, idx = tonumber(k), tonumber(v)
				if uid and idx then petaKursiAktif[uid] = idx end
			end
		end
		if payload.gerbong then
			gerbongAktif = payload.gerbong
		end
		sembunyikanAvatarTemanLokal(true)
		offsetTidurTarget = Vector3.zero
		offsetTidurSekarang = Vector3.zero
		for _, g in ipairs(playerGui:GetChildren()) do
			if g:IsA("ScreenGui") and g.Name ~= "HorrorDepartureGui" then
				for _, f in ipairs(g:GetDescendants()) do
					if f:IsA("Frame") and (string.find(f.Name, "Panel") or string.find(f.Name, "Modal") or string.find(f.Name, "Window") or f.Size.X.Offset >= 350) then
						f.Visible = false
					end
				end
			end
		end
		sembunyikanTujuan()
		fadeTirai(0, payload.durasi or 0.55)

	elseif payload.nama == "berangkat" then
		perjalananAktif = true
		_G._SedangDalamPerjalananChapter1 = true
		sedangTidur = false
		kameraCutsceneAktif = true
		_G._KameraDudukKeretaAktif = true
		if _G._AturKameraFirstPerson then
			_G._AturKameraFirstPerson(true)
		end
		modeKameraDuduk = "depan_samping"
		offsetTidurTarget = Vector3.zero
		local lantai = payload.gerbong and payload.gerbong:FindFirstChild("GerbongLantai")
		pusatXGerbong = tonumber(payload.pusatX) or (lantai and lantai.Position.X) or 0
		siapkanVisualCutsceneKelompok(payload.gerbong, payload.kursiMap)
		local karLokal = ambilKarakterCutsceneLokal()
		local root = karLokal and karLokal:FindFirstChild("HumanoidRootPart")
		local tandaKiri = (root and root.Position.X < pusatXGerbong) and -1 or 1
		kameraFokusSekarang = Vector3.new(-tandaKiri * 2.25, 0.90, -2.70)
		kameraLihatSekarang = Vector3.new(tandaKiri * 0.30, -0.12, -0.30)
		fadeTirai(1, payload.durasi or 0.65)
		siapkanPemandangan(payload.pemandangan)
		kecepatanSkala = 0.25
		targetKecepatanSkala = 1.0
		lajuPerubahanKecepatan = 0.48
		mulaiLoopEfek()

		jalankanAksiPropertiLokal(function(kar, prop)
			aturTutupTas(prop, false, 0.1)
			gantiIndukLas(prop.kartuPegawai, prop.dadaPart, prop.cfKartuDada)
			aturVisibilitasProperti(prop.kartuPegawai, true)
			aturVisibilitasProperti(prop.taliKartu, true)
			aturVisibilitasProperti(prop.tiket, false)
			aturVisibilitasProperti(prop.bungkus, false)
			aturVisibilitasProperti(prop.keping, false)
			animasikanLenganKarakter(kar, 22, 14, -8, 42, 22, -14, 8, 42, 0.35)
		end)

		fadeTirai(1, payload.durasi or 0.65)

	elseif payload.nama == "lepas_kartu" then
		modeKameraDuduk = "depan_samping"
		if type(payload.subtitel) == "string" and payload.subtitel ~= "" then
			tampilkanSubtitel(payload.subtitel, "normal")
		end
		animasikanPoseKepalaLokal(-10, -6, 0, 0, 0, 0.6)
		jalankanAksiPropertiLokal(function(kar, prop)
			-- 1) Tangan kanan meraih kartu pegawai di dada pada ketinggian normal, tangan kiri bersiap di pengait tas
			animasikanLenganKarakter(kar, 36, 26, -8, 48, 24, -14, 8, 42, 0.48)
			task.delay(0.55, function()
				if not prop.folder.Parent then return end
				-- 2) Tangan kiri membuka tutup tas kerja & kartu pegawai langsung menempel dipegang tangan kanan
				aturTutupTas(prop, true, 0.42)
				gantiIndukLas(prop.kartuPegawai, prop.tanganKanan, prop.cfKartuTangan)
				animasikanLenganKarakter(kar, 38, 22, -8, 44, 34, -14, 6, 44, 0.50)
			end)
			task.delay(1.35, function()
				if not prop.folder.Parent then return end
				-- 3) Tangan kanan menurunkan kartu pegawai ke dalam tas kerja yang terbuka
				animasikanLenganKarakter(kar, 26, 20, -6, 34, 34, -14, 6, 44, 0.55)
			end)
			task.delay(2.05, function()
				if not prop.folder.Parent then return end
				-- Sembunyikan kartu + SurfaceGui sepenuhnya SEBELUM tutup tas ditutup agar tidak pernah tembus
				aturVisibilitasProperti(prop.kartuPegawai, false)
				aturVisibilitasProperti(prop.taliKartu, false)
				aturTutupTas(prop, false, 0.40)
				animasikanLenganKarakter(kar, 22, 14, -8, 42, 22, -14, 8, 42, 0.45)
			end)
		end)

	elseif payload.nama == "lihat_tiket" then
		modeKameraDuduk = "tiket"
		animasikanPoseKepalaLokal(-14, 4, 0, -1.0, 0, 0.70)
		jalankanAksiPropertiLokal(function(kar, prop)
			local root = kar:FindFirstChild("HumanoidRootPart")
			local tandaKiri = (root and root.Position.X < pusatXGerbong) and -1 or 1
			-- 1) Buka tutup koper terlebih dahulu sebelum mengambil tiket
			aturTutupTas(prop, true, 0.34)
			animasikanLenganKarakter(kar, 32, 20, -8, 42, 34, -14, 8, 44, 0.32)

			-- 2) Angkat tiket "PEMATANG SIANTAR" ke ketinggian dada/baca yang wajar (tangan tidak mengangkat tinggi ke atas kepala)
			task.delay(0.28, function()
				if not prop.folder.Parent then return end
				aturVisibilitasProperti(prop.tiket, true)
				prop.lasTiket.Value = prop.cfTiketTangan
				animasikanLenganKarakter(kar, 44, 28, -10, 48, 24, -14, 8, 42, 0.55)
			end)

			-- 3) Tutup kembali koper saat sedang membaca tiket
			task.delay(0.88, function()
				if not prop.folder.Parent then return end
				aturTutupTas(prop, false, 0.35)
			end)

			-- 4) Buka koper lagi sebelum menyimpan tiket kembali ke dalam koper
			task.delay(4.05, function()
				if not prop.folder.Parent then return end
				aturTutupTas(prop, true, 0.32)
				animasikanLenganKarakter(kar, 44, 20, -10, 56, 46, -16, 8, 58, 0.32)
			end)

			task.delay(4.32, function()
				if not prop.folder.Parent then return end
				prop.lasTiket.Value = prop.cfTiketTangan
				animasikanLenganKarakter(kar, 32, 18, -10, 46, 42, -14, 8, 52, 0.45)
			end)

			-- 5) Sembunyikan tiket di dalam koper lalu tutup koper rapat kembali
			task.delay(4.82, function()
				if not prop.folder.Parent then return end
				aturVisibilitasProperti(prop.tiket, false)
				aturTutupTas(prop, false, 0.36)
				animasikanLenganKarakter(kar, 24, 14, -8, 42, 24, -14, 8, 42, 0.45)
			end)
		end)

	elseif payload.nama == "mulai_tidur" then
		sedangTidur = true
		modeKameraDuduk = "tidur"
		pusatXGerbong = tonumber(payload.pusatX) or pusatXGerbong
		targetKecepatanSkala = 0.82
		lajuPerubahanKecepatan = 0.35

		local karakter = ambilKarakterCutsceneLokal()
		local root = karakter and karakter:FindFirstChild("HumanoidRootPart")
		local tandaKiri = (root and root.Position.X < pusatXGerbong) and -1 or 1
		offsetTidurTarget = Vector3.new(tandaKiri * 0.14, -0.32, -0.10)

		jalankanAksiPropertiLokal(function(kar, prop)
			aturVisibilitasProperti(prop.tiket, false)
			aturTutupTas(prop, false, 0.35)
			animasikanLenganKarakter(kar, 14, 10, -6, 32, 14, -10, 6, 32, 0.90)
		end)

		-- Pose tidur aman: kepala menunduk & miring sedikit tanpa pernah menembus sandaran kursi atau jendela
		animasikanPoseKepalaLokal(-20, 0, 0, -2.0, 0, 1.15)
		task.delay(1.25, function()
			if sedangTidur then
				animasikanPoseKepalaLokal(-17, 7, 12, -2.2, 2.5, 1.30)
			end
		end)

	elseif payload.nama == "fade_tidur" then
		fadeTirai(0, payload.durasi or 1.85)

	elseif payload.nama == "malam_masuk_kedungrejo" then
		-- Sembunyikan PeronAwal & pohon dekat sementara agar Stasiun Kedungrejo bersih di luar jendela
		for _, lapisan in ipairs(dataLapisan) do
			if lapisan.bukanLoop then
				for _, unit in ipairs(lapisan.units) do
					for _, info in ipairs(unit.bagian) do
						if info.part and info.part.Parent then
							info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
						end
					end
				end
			end
		end
		sembunyikanPohonLoop = true
		modeKedungrejo = "siap"
		kecepatanSkala = 0.78
		targetKecepatanSkala = 0.78

	elseif payload.nama == "bangun_kedungrejo" then
		sedangTidur = false
		modeKameraDuduk = "kedungrejo"
		offsetTidurTarget = Vector3.zero
		waktuMulaiKedungrejo = os.clock()
		durasiKedungrejo = tonumber(payload.durasiRem) or 4.20
		modeKedungrejo = "masuk"
		animasikanPoseKepalaLokal(-4, 24, 0, 0, 0, 0.65)
		jalankanAksiPropertiLokal(function(kar, prop)
			aturTutupTas(prop, false, 0.25)
			animasikanLenganKarakter(kar, 24, 14, -8, 42, 24, -14, 8, 42, 0.55)
		end)
		fadeTirai(1, payload.durasi or 0.65)

		-- Bel kereta saat melambat masuk ke peron Stasiun Kedungrejo
		task.spawn(function()
			local sBel = Instance.new("Sound")
			sBel.Name = "BelMasukKedungrejo"
			sBel.SoundId = "rbxassetid://7796326244" -- Commuter Train E-Bell
			sBel.Volume = 0.26
			sBel.PlaybackSpeed = 0.96
			sBel.Parent = SoundService
			sBel:Play()
			task.delay(2.4, function()
				if sBel and sBel.Parent then
					TweenService:Create(sBel, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play()
					task.delay(0.85, function()
						if sBel and sBel.Parent then sBel:Destroy() end
					end)
				end
			end)
		end)

	elseif payload.nama == "berhenti_kedungrejo" then
		modeKameraDuduk = "kedungrejo"
		modeKedungrejo = "berhenti"
		kecepatanSkala = 0
		targetKecepatanSkala = 0
		animasikanPoseKepalaLokal(-2, 28, 0, 0, 0, 0.55)

		-- Bel penyampaian stasiun (Arrival Chime bergema) + suasana kedatangan stasiun saat tiba di Kedungrejo
		task.spawn(function()
			local sChime = Instance.new("Sound")
			sChime.Name = "BelStasiunKedungrejo"
			sChime.SoundId = "rbxassetid://105332059693497" -- Station Arrival Announcement Chime
			sChime.Volume = 0.88
			sChime.PlaybackSpeed = 0.96
			local rev = Instance.new("ReverbSoundEffect")
			rev.DecayTime = 2.0
			rev.WetLevel = -4
			rev.DryLevel = 0
			rev.Parent = sChime
			sChime.Parent = SoundService
			sChime:Play()
			sChime.Ended:Connect(function()
				if sChime and sChime.Parent then sChime:Destroy() end
			end)

			task.wait(0.45)
			if modeKedungrejo ~= "berhenti" then return end
			local sStasiun = Instance.new("Sound")
			sStasiun.Name = "SuasanaStasiunKedungrejo"
			sStasiun.SoundId = "rbxassetid://9119665183" -- ProSoundEffects: Train Station Arrival / Air Release / P.A.
			sStasiun.Volume = 0.28
			sStasiun.Parent = SoundService
			sStasiun:Play()
			sStasiun.Ended:Connect(function()
				if sStasiun and sStasiun.Parent then sStasiun:Destroy() end
			end)
		end)

	elseif payload.nama == "berangkat_kedungrejo" then
		modeKameraDuduk = "kedungrejo"
		waktuMulaiKedungrejo = os.clock()
		durasiKedungrejo = tonumber(payload.durasi) or 5.40
		modeKedungrejo = "berangkat"
		kecepatanSkala = 0.08
		targetKecepatanSkala = 0.96
		lajuPerubahanKecepatan = 0.65
		animasikanPoseKepalaLokal(-4, 12, 0, 0, 0, 0.80)
		-- Hentikan halus suara suasana Stasiun Kedungrejo saat kereta kembali berangkat
		for _, nm in ipairs({ "BelMasukKedungrejo", "BelStasiunKedungrejo", "SuasanaStasiunKedungrejo" }) do
			local snd = SoundService:FindFirstChild(nm)
			if snd and snd:IsA("Sound") then
				TweenService:Create(snd, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play()
				task.delay(0.85, function()
					if snd and snd.Parent then snd:Destroy() end
				end)
			end
		end
		-- Munculkan kembali pepohonan malam (ganti dari perkotaan -> hutan gelap) setelah peron Kedungrejo mulai menjauh dari jendela depan
		modePemandangan = "hutan"
		task.delay(1.80, function()
			if perjalananAktif and modeKedungrejo ~= "berhenti" then
				sembunyikanPohonLoop = false
			end
		end)

	elseif payload.nama == "buka_tas_camilan" or payload.nama == "bangun_buka_tas" then
		sedangTidur = false
		modeKameraDuduk = "biskuit"
		offsetTidurTarget = Vector3.zero
		kecepatanSkala = 0.92
		targetKecepatanSkala = 0.92
		animasikanPoseKepalaLokal(-12, 0, 0, -1.0, 0, 0.55)
		fadeTirai(1, payload.durasi or 0.65)

		jalankanAksiPropertiLokal(function(kar, prop)
			-- Karakter bangun, tangan kiri membuka tas kerja, lalu tangan kanan merogoh mencari camilan
			task.delay(0.40, function()
				if not prop.folder.Parent then return end
				aturTutupTas(prop, true, 0.40)
				animasikanLenganKarakter(kar, 46, 30, -14, 68, 56, -22, 10, 72, 0.38)
			end)
			task.delay(0.92, function()
				if not prop.folder.Parent then return end
				animasikanLenganKarakter(kar, 38, 8, -2, 78, 54, -22, 10, 70, 0.34)
			end)
			task.delay(1.38, function()
				if not prop.folder.Parent then return end
				animasikanLenganKarakter(kar, 48, 36, -16, 62, 54, -22, 10, 70, 0.34)
			end)
		end)

	elseif payload.nama == "ambil_biskuit" then
		modeKameraDuduk = "biskuit"
		animasikanPoseKepalaLokal(-10, -4, 0, -0.5, 0, 0.50)
		jalankanAksiPropertiLokal(function(kar, prop)
			aturVisibilitasProperti(prop.bungkus, true)
			prop.lasBungkus.Value = prop.cfBungkusTangan
			animasikanLenganKarakter(kar, 44, 34, 0, 62, 46, -38, 0, 66, 0.55)
			task.delay(0.55, function()
				if not prop.folder.Parent then return end
				aturTutupTas(prop, false, 0.40)
			end)
		end)

	elseif payload.nama == "buka_bungkus_biskuit" then
		modeKameraDuduk = "biskuit"
		jalankanAksiPropertiLokal(function(kar, prop)
			for _, d in ipairs(prop.bungkus:GetDescendants()) do
				if d.Name == "SobekanMiring" or d.Name == "FoilSobekan" then
					d.Visible = true
				end
			end
			-- Kedua tangan merobek/membuka bungkus biskuit seirama dengan 3 suara kresek (bungkus tetap menempel di tangan kiri)
			for i = 1, 3 do
				task.delay((i - 1) * 0.22, function()
					if not prop.folder.Parent then return end
					local goyang = (i % 2 == 1) and 10 or -8
					TweenService:Create(prop.lasBungkus, TweenInfo.new(0.16), {
						Value = prop.cfBungkusTangan * CFrame.Angles(math.rad(goyang), 0, math.rad(goyang * 0.7)),
					}):Play()
					if i % 2 == 1 then
						animasikanLenganKarakter(kar, 52, 46, 0, 74, 48, -44, 0, 70, 0.16)
					else
						animasikanLenganKarakter(kar, 44, 36, 0, 64, 44, -36, 0, 62, 0.16)
					end
				end)
			end
		end)

	elseif payload.nama == "makan_biskuit" then
		modeKameraDuduk = "biskuit"
		animasikanPoseKepalaLokal(-7, 4, 0, 0, 0, 0.55)
		jalankanAksiPropertiLokal(function(kar, prop)
			aturVisibilitasProperti(prop.keping, true)
			prop.keping.Size = Vector3.new(0.42, 0.42, 0.12)
			prop.lasBungkus.Value = prop.cfBungkusTangan
			prop.lasKeping.Value = prop.cfKepingTangan
			-- Tangan kiri memegang bungkus santai di depan dada, tangan kanan mengangkat keping biskuit tepat ke mulut
			animasikanLenganKarakter(kar, 76, 68, 0, 90, 42, -40, 0, 64, 0.60)
		end)

	elseif payload.nama == "gigit_biskuit" then
		modeKameraDuduk = "biskuit"
		animasikanPoseKepalaLokal(-11, 2, 0, 0, 0, 0.22)
		jalankanAksiPropertiLokal(function(kar, prop)
			-- Gigitan pertama dengan tenang (biskuit tetap jelas terlihat di ujung tangan kanan)
			prop.keping.Size = Vector3.new(0.28, 0.34, 0.12)
			prop.lasKeping.Value = prop.cfKepingTangan
			animasikanLenganKarakter(kar, 48, 42, 0, 66, 40, -38, 0, 62, 0.35)
		end)
		task.delay(0.25, function()
			animasikanPoseKepalaLokal(-4, 0, 0, 0, 0, 0.30)
		end)

	elseif payload.nama == "gigit_biskuit_2" then
		modeKameraDuduk = "biskuit"
		animasikanPoseKepalaLokal(-10, 2, 0, 0, 0, 0.22)
		jalankanAksiPropertiLokal(function(kar, prop)
			-- Gigitan kedua hingga biskuit habis (tangan kanan naik lagi tepat ke mulut)
			prop.lasKeping.Value = prop.cfKepingTangan
			animasikanLenganKarakter(kar, 76, 68, 0, 90, 40, -38, 0, 62, 0.32)
			task.delay(0.42, function()
				if not prop.folder.Parent then return end
				aturVisibilitasProperti(prop.keping, false)
				animasikanLenganKarakter(kar, 38, 30, 0, 52, 38, -30, 0, 52, 0.45)
			end)
		end)
		task.delay(0.32, function()
			animasikanPoseKepalaLokal(-4, 0, 0, 0, 0, 0.35)
		end)

	elseif payload.nama == "simpan_biskuit" then
		modeKameraDuduk = "biskuit"
		animasikanPoseKepalaLokal(-12, -2, 0, -0.8, 0, 0.45)
		jalankanAksiPropertiLokal(function(kar, prop)
			aturVisibilitasProperti(prop.keping, false)
			-- 1) Lipat bungkus biskuit di tangan kiri
			TweenService:Create(prop.bungkus, TweenInfo.new(0.40, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Size = Vector3.new(0.44, 0.34, 0.14),
			}):Play()
			prop.lasBungkus.Value = prop.cfBungkusTangan
			animasikanLenganKarakter(kar, 52, 24, -14, 66, 52, -24, 14, 66, 0.40)

			-- 2) Buka tutup tas kerja & masukkan bungkus terlipat ke dalam tas
			task.delay(0.48, function()
				if not prop.folder.Parent then return end
				aturTutupTas(prop, true, 0.38)
				animasikanLenganKarakter(kar, 40, 22, -10, 52, 46, -16, 8, 58, 0.42)
			end)
			task.delay(0.95, function()
				if not prop.folder.Parent then return end
				TweenService:Create(prop.lasBungkus, TweenInfo.new(0.50, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Value = CFrame.new(0.02, -0.26, -1.18) * CFrame.Angles(math.rad(-82), 0, 0),
				}):Play()
				animasikanLenganKarakter(kar, 32, 20, -10, 46, 42, -14, 8, 52, 0.50)
			end)
			task.delay(1.52, function()
				if not prop.folder.Parent then return end
				aturVisibilitasProperti(prop.bungkus, false)
				prop.bungkus.Size = Vector3.new(0.46, 0.62, 0.22)
				aturTutupTas(prop, false, 0.38)
				animasikanLenganKarakter(kar, 22, 14, -8, 40, 22, -14, 8, 40, 0.45)
			end)
		end)

	elseif payload.nama == "santai_lihat_jendela" then
		modeKameraDuduk = "hutan_tinggi"
		kecepatanSkala = 1.05
		targetKecepatanSkala = 1.05
		animasikanPoseKepalaLokal(12, 38, 0, 2.5, 3.5, 0.85)
		jalankanAksiPropertiLokal(function(kar, prop)
			aturVisibilitasProperti(prop.bungkus, false)
			aturVisibilitasProperti(prop.keping, false)
			aturTutupTas(prop, false, 0.30)
			-- Turunkan kedua tangan santai saat berbicara & melihat jendela
			animasikanLenganKarakter(kar, 4, 4, -2, 8, 4, -4, 2, 8, 0.55)
		end)

	elseif payload.nama == "fade_15_menit" then
		sembunyikanSubtitel(true)
		fadeTirai(0, payload.durasi or 0.80)
		labelWaktuLewat.Text = payload.teks or "15 menit kemudian…"
		labelWaktuLewat.TextTransparency = 1
		task.delay(0.55, function()
			TweenService:Create(
				labelWaktuLewat,
				TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ TextTransparency = 0 }
			):Play()
		end)

	elseif payload.nama == "buka_setelah_15_menit" then
		modeKameraDuduk = "jendela_malam"
		kecepatanSkala = 0.96
		targetKecepatanSkala = 0.96
		-- Hilangkan koper/tas kerja di pangkuan setelah 15 menit (sebelum gerbong terlepas)
		jalankanAksiPropertiLokal(function(_, prop)
			if prop and prop.folder then
				for _, p in ipairs(prop.folder:GetDescendants()) do
					if p:IsA("BasePart") then
						p.Transparency = 1
					end
				end
			end
		end)
		TweenService:Create(
			labelWaktuLewat,
			TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
			{ TextTransparency = 1 }
		):Play()
		task.delay(0.25, function()
			fadeTirai(1, payload.durasi or 0.70)
		end)
		animasikanPoseKepalaLokal(-2, 16, 0, -0.8, 0, 0.60)

	elseif payload.nama == "cutscene_hutan_ngeri" then
		modeKameraDuduk = "hutan_ngeri"
		kecepatanSkala = 1.02
		targetKecepatanSkala = 1.02
		-- Karakter menatap ngeri keluar jendela dengan kedua tangan tetap turun di pangkuan (baru bergerak saat kaget gerbong terlepas)
		animasikanPoseKepalaLokal(8, 44, -3, 1.5, 2.0, 0.75)
		jalankanAksiPropertiLokal(function(kar, prop)
			animasikanLenganKarakter(kar, 4, 4, -2, 8, 4, -4, 2, 8, 0.55)
		end)
		task.delay(2.20, function()
			if perjalananAktif and modeKameraDuduk == "hutan_ngeri" then
				animasikanPoseKepalaLokal(-2, -16, 0, 0, 0, 0.80)
			end
		end)
		task.delay(3.85, function()
			if perjalananAktif and modeKameraDuduk == "hutan_ngeri" then
				animasikanPoseKepalaLokal(6, 32, -2, 0.8, 1.2, 0.75)
			end
		end)

	elseif payload.nama == "gerbong_lepas" then
		sembunyikanPohonLoop = false
		sedangTidur = false
		modeKameraDuduk = "tersentak"
		offsetTidurTarget = Vector3.zero
		waktuAkhirSentakan = os.clock() + 0.55
		-- Gerbong pemain masih meluncur sebentar lalu melambat secara bertahap sampai berhenti di hutan (25.40s -> 31.60s)
		targetKecepatanSkala = 0
		lajuPerubahanKecepatan = 0.42
		siapkanKeretaDepanLepas(payload.paket or (payload.gerbong and payload.gerbong.Parent))
		mulaiAnimasiKeretaDepanLepas(payload.paket or (payload.gerbong and payload.gerbong.Parent))

		-- Suara percikan logam/listrik ("kricikkkkkkk") + decitan rem besi kereta berhenti saat gerbong terlepas!
		task.spawn(function()
			local sPercik = Instance.new("Sound")
			sPercik.Name = "PercikanGerbongLepas"
			sPercik.SoundId = "rbxassetid://9119992790" -- ProSoundEffects: Electric/Metal Sparks Crackle
			sPercik.Volume = 0.82
			sPercik.PlaybackSpeed = 1.05
			sPercik.Parent = SoundService
			sPercik:Play()

			local sDecit = Instance.new("Sound")
			sDecit.Name = "DecitRemGerbongLepas"
			sDecit.SoundId = "rbxassetid://115235942061332" -- Train Brake Metallic Screech
			sDecit.Looped = true
			sDecit.Volume = 0.65
			sDecit.PlaybackSpeed = 1.04
			sDecit.Parent = SoundService
			sDecit:Play()
			TweenService:Create(sDecit, TweenInfo.new(5.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				PlaybackSpeed = 0.72,
				Volume = 0.28,
			}):Play()
		end)
		animasikanPoseKepalaLokal(-12, -28, -8, 0, 0, 0.16)
		jalankanAksiPropertiLokal(function(kar, prop)
			-- Bungkus biskuit bersobekan miring jatuh ke lantai dekat kaki pemain saat benturan keras
			aturVisibilitasProperti(prop.keping, false)
			aturVisibilitasProperti(prop.bungkus, true)
			prop.bungkus.Size = Vector3.new(0.46, 0.62, 0.14)
			for _, d in ipairs(prop.bungkus:GetDescendants()) do
				if d.Name == "SobekanMiring" or d.Name == "FoilSobekan" then
					d.Visible = true
				end
			end
			local rootChar = kar:FindFirstChild("HumanoidRootPart")
			if rootChar and prop.lasBungkus then
				-- lasBungkus adalah CFrameValue, bukan WeldConstraint - root sudah tracked di daftarLasProperti
				prop.lasBungkus.Value = CFrame.new(0.32, -0.75, -0.45) * CFrame.Angles(math.rad(20), math.rad(15), 0)
				TweenService:Create(prop.lasBungkus, TweenInfo.new(0.42, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
					Value = CFrame.new(0.42, -2.55, -0.82) * CFrame.Angles(math.rad(88), math.rad(28), math.rad(-14)),
				}):Play()
			end
			-- Kedua tangan refleks menarik rapat ke dada/depan badan (postur kaget & panik bertahan)
			animasikanLenganKarakter(kar, 62, 48, -8, 102, 52, -44, 8, 96, 0.16)
			task.delay(0.75, function()
				if kar and kar.Parent and modeKameraDuduk == "tersentak" then
					-- Lalu mencengkeram erat ke bawah/kursi menahan guncangan gerbong yang mengerem
					animasikanLenganKarakter(kar, 34, 18, -4, 68, 34, -18, 4, 68, 0.35)
				end
			end)
		end)

	elseif payload.nama == "berhenti_hutan" then
		-- Redupkan & hentikan suara percikan + decit rem saat gerbong benar-benar berhenti di hutan
		for _, nm in ipairs({ "PercikanGerbongLepas", "DecitRemGerbongLepas" }) do
			local snd = SoundService:FindFirstChild(nm)
			if snd and snd:IsA("Sound") then
				TweenService:Create(snd, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play()
				task.delay(0.90, function()
					if snd and snd.Parent then snd:Destroy() end
				end)
			end
		end
		fadeTirai(1, 0.35)
		labelWaktuLewat.TextTransparency = 1
		modeKedungrejo = "sembunyi"
		sembunyikanPohonLoop = true
		for _, info in ipairs(dataKedungrejo) do
			if info.part and info.part.Parent then
				info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
			end
		end
		dataKedungrejo = {}
		dataLapisan = {}
		sedangTidur = false
		modeKedungrejo = "sembunyi"
		sembunyikanPohonLoop = false
		kecepatanSkala = 0
		targetKecepatanSkala = 0
		for _, lapisan in ipairs(dataLapisan) do
			for _, unit in ipairs(lapisan.units) do
				for _, info in ipairs(unit.bagian) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
					end
				end
			end
		end
		dataLapisan = {}
		if type(payload.subtitel) == "string" and payload.subtitel ~= "" then
			tampilkanSubtitel(payload.subtitel, "normal")
		end

	elseif payload.nama == "lihat_sambungan" then
		sembunyikanPohonLoop = false
		kameraCutsceneAktif = false
		_G._KameraDudukKeretaAktif = false
		bersihkanSemuaProperti()
		sembunyikanAvatarTemanLokal(false)
		if avatarCutsceneSaya == nil and pemain.Character then
			for _, bp in ipairs(pemain.Character:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end
		hentikanKameraSambungan()
		mulaiAnimasiKeretaDepanLepas(payload.paket or (payload.kacaDepan and payload.kacaDepan.Parent and payload.kacaDepan.Parent.Parent))
		local kacaDepan = payload.kacaDepan
		local durasi = tonumber(payload.durasi) or 3.30
		local cam = workspace.CurrentCamera
		if cam and kacaDepan and kacaDepan:IsA("BasePart") then
			cam.CameraType = Enum.CameraType.Scriptable
			local cfAwal = kacaDepan.CFrame * CFrame.new(0, 0.35, 3.40)
			local cfAkhir = kacaDepan.CFrame * CFrame.new(0, 0.22, 1.65)
			local t0 = os.clock()
			koneksiKameraSambungan = RunService.RenderStepped:Connect(function()
				if not kacaDepan.Parent then
					hentikanKameraSambungan()
					return
				end
				local u = math.clamp((os.clock() - t0) / durasi, 0, 1)
				local s = u * u * (3 - 2 * u)
				local posKam = cfAwal.Position:Lerp(cfAkhir.Position, s)
				local targetLihat = kacaDepan.Position + Vector3.new(0, -1.85 - 0.15 * s, -28 - 38 * s)
				cam.CFrame = CFrame.lookAt(posKam, targetLihat)
			end)
		end

	elseif payload.nama == "buka_pintu" then
		_G._SedangDalamPerjalananChapter1 = true
		_G._KameraDudukKeretaAktif = false
		local humKontrol = ambilHumanoid()
		if humKontrol then
			humKontrol.AutoRotate = false
			humKontrol.WalkSpeed = 0
			if humKontrol.UseJumpPower then
				humKontrol.JumpPower = 0
			else
				humKontrol.JumpHeight = 0
			end
		end
		bersihkanSemuaProperti()
		bersihkanRigVisualCutscene()
		hentikanAnimasiKeretaDepan(true)
		if pemain.Character then
			for _, bp in ipairs(pemain.Character:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end
		sembunyikanAvatarTemanLokal(false)
		hentikanLoopEfek(false)
		if _G._AturKameraFirstPerson then
			_G._AturKameraFirstPerson(true, {
				paksaCustom = true,
				arahPandang = Vector3.new(0, 0, -1),
			})
		end
		tirai.BackgroundTransparency = 1
		if humKontrol then
			humKontrol.Sit = false
			humKontrol.AutoRotate = true
			humKontrol.WalkSpeed = 14
			if humKontrol.UseJumpPower then
				humKontrol.JumpPower = 50
			else
				humKontrol.JumpHeight = 7.2
			end
		end
		if koneksiGoyangRumput then
			koneksiGoyangRumput:Disconnect()
			koneksiGoyangRumput = nil
		end
		local vegFolder = folderHutanAktif and folderHutanAktif:FindFirstChild("VegetasiTepi")
		if vegFolder then
			local daftarDaun = {}
			for _, d in ipairs(vegFolder:GetDescendants()) do
				if d:IsA("BasePart") then
					local p = d.Position
					table.insert(daftarDaun, {
						part = d,
						awal = d.CFrame,
						fase = p.X * 0.35 + p.Z * 0.25,
						amp = (d.Name:find("DaunPakis") and 0.095 or 0.13),
					})
				end
			end
			if #daftarDaun > 0 then
				koneksiGoyangRumput = RunService.RenderStepped:Connect(function()
					if not vegFolder.Parent then
						if koneksiGoyangRumput then
							koneksiGoyangRumput:Disconnect()
							koneksiGoyangRumput = nil
						end
						return
					end
					local t = os.clock()
					for _, item in ipairs(daftarDaun) do
						local p = item.part
						if p and p.Parent then
							local s1 = math.sin(t * 2.4 + item.fase) * item.amp
							local s2 = math.cos(t * 1.7 + item.fase * 0.7) * (item.amp * 0.65)
							p.CFrame = item.awal * CFrame.Angles(s1, 0, s2)
						end
					end
				end)
			end
		end
		animasikanPoseKepalaLokal(0, 0, 0, 0, 0, 0.15)
		if type(payload.subtitel) == "string" and payload.subtitel ~= "" then
			tampilkanSubtitel(payload.subtitel, "normal")
		end
		if type(payload.tujuan) == "string" then
			tampilkanTujuan(payload.tujuan)
		end

		-- Arahan berurutan: Kertas Kode dulu -> Senter -> Penghalang pintu terbuka otomatis per pemain
		if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
		if _G._HentikanArahanSenter then _G._HentikanArahanSenter() end
		if _G._PenghalangBelumSenter and _G._PenghalangBelumSenter.Parent then
			_G._PenghalangBelumSenter:Destroy()
			_G._PenghalangBelumSenter = nil
		end

		local gerbongAktif = payload.gerbong or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))

		local function sudahPunyaKertasKodeLokal()
			if pemain:GetAttribute("PunyaKertasKode") == true or pemain:GetAttribute("PunyaKertasKodeRombongan") == true then
				return true
			end
			if pemain.Character and pemain.Character:FindFirstChild("KertasKode") then return true end
			if pemain.Backpack and pemain.Backpack:FindFirstChild("KertasKode") then return true end
			return false
		end

		local function sudahPunyaSenterLokal()
			if pemain:GetAttribute("PunyaSenter") == true then return true end
			if cariSenterDipakai() then return true end
			if pemain.Backpack and pemain.Backpack:FindFirstChild("Senter") then return true end
			return false
		end

		_G._CekBukaPintuGerbong = function()
			if sudahPunyaKertasKodeLokal() and sudahPunyaSenterLokal() then
				if _G._PenghalangBelumSenter and _G._PenghalangBelumSenter.Parent then
					_G._PenghalangBelumSenter:Destroy()
					_G._PenghalangBelumSenter = nil
				end
				return true
			end
			return false
		end

		local function pasangPenghalangPintuGerbong(g)
			if not (g and g.Parent) or _G._CekBukaPintuGerbong() then return end
			if _G._PenghalangBelumSenter and _G._PenghalangBelumSenter.Parent then return end
			local pintuDepan = g:FindFirstChild("DindingDepan_Kiri")
			local lantaiG = g:FindFirstChild("GerbongLantai")
			local pintuZ = pintuDepan and pintuDepan.Position.Z or -16.85
			local pintuX = lantaiG and lantaiG.Position.X or 0
			local pintuY = lantaiG and (lantaiG.Position.Y + 4.5) or 3.5

			local penghalang = Instance.new("Part")
			penghalang.Name = "PenghalangPintuGerbong"
			penghalang.Size = Vector3.new(9.5, 10.5, 1.4)
			penghalang.CFrame = CFrame.new(pintuX, pintuY, pintuZ + 0.35)
			penghalang.Anchored = true
			penghalang.CanCollide = true
			penghalang.CanQuery = false
			penghalang.Transparency = 1
			penghalang.CastShadow = false
			penghalang.Parent = g
			_G._PenghalangBelumSenter = penghalang

			local lastWarnAt = 0
			penghalang.Touched:Connect(function(hit)
				if not hit or not pemain.Character or not hit:IsDescendantOf(pemain.Character) then return end
				if _G._CekBukaPintuGerbong() then return end
				local now = os.clock()
				if (now - lastWarnAt) < 2.8 then return end
				lastWarnAt = now
				if sudahPunyaKertasKodeLokal() then
					tampilkanSubtitel("Ambil senter di rak darurat dulu sebelum turun dari kereta.", "normal")
				else
					tampilkanSubtitel("Ambil kertas kode di rak darurat dulu, lalu senter sebelum turun.", "normal")
				end
			end)
		end

		_G._MulaiArahanKertas = function(g)
			if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
			local gTarget = g or gerbongAktif or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
			local kertasPart = gTarget and gTarget:FindFirstChild("KertasKode", true)
			if not (kertasPart and kertasPart:IsA("BasePart")) then return end
			local objs = {}
			local koneksiKertas = nil

			local hlK = Instance.new("Highlight")
			hlK.Name = "SorotKertasKode"
			hlK.Adornee = kertasPart
			hlK.FillColor = Color3.fromRGB(255, 224, 142)
			hlK.FillTransparency = 0.72
			hlK.OutlineColor = Color3.fromRGB(255, 232, 162)
			hlK.OutlineTransparency = 0.05
			hlK.Parent = kertasPart
			table.insert(objs, hlK)


			local attTargetK = Instance.new("Attachment", kertasPart)
			attTargetK.Name = "AttArahanKertas"
			table.insert(objs, attTargetK)

			local rootPemainK = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if rootPemainK then
				local attPemainK = Instance.new("Attachment", rootPemainK)
				attPemainK.Name = "AttPemainArahanKertas"
				table.insert(objs, attPemainK)

				local beamK = Instance.new("Beam")
				beamK.Name = "GarisArahanKertas"
				beamK.Attachment0 = attPemainK
				beamK.Attachment1 = attTargetK
				beamK.FaceCamera = true
				beamK.Width0 = 0.14
				beamK.Width1 = 0.22
				beamK.LightEmission = 0.85
				beamK.Color = ColorSequence.new(Color3.fromRGB(255, 214, 128))
				beamK.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.72),
					NumberSequenceKeypoint.new(0.5, 0.42),
					NumberSequenceKeypoint.new(1, 0.20),
				})
				beamK.Parent = kertasPart
				table.insert(objs, beamK)
			end

			koneksiKertas = RunService.RenderStepped:Connect(function()
				if sudahPunyaKertasKodeLokal() then
					if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
					if not sudahPunyaSenterLokal() and _G._MulaiArahanSenter then
						_G._MulaiArahanSenter(gTarget)
					end
					if _G._CekBukaPintuGerbong then _G._CekBukaPintuGerbong() end
					return
				end
			end)

			_G._HentikanArahanKertas = function()
				if koneksiKertas then
					koneksiKertas:Disconnect()
					koneksiKertas = nil
				end
				for _, o in ipairs(objs) do
					if o and o.Parent then o:Destroy() end
				end
				objs = {}
			end
		end

		_G._MulaiArahanSenter = function(g)
			if _G._HentikanArahanSenter then _G._HentikanArahanSenter() end
			local gTarget = g or gerbongAktif or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
			local rak = gTarget and gTarget:FindFirstChild("RakSenter")
			local titikSenter = rak and rak:FindFirstChild("TitikAmbilSenter")
			if not (rak and titikSenter and titikSenter:IsA("BasePart")) then return end
			local prSenterLokal = titikSenter:FindFirstChild("PromptAmbilSenter")
			if prSenterLokal and prSenterLokal:IsA("ProximityPrompt") and not sudahPunyaSenterLokal() then
				prSenterLokal.Enabled = true
			end

			local objekArahan = {}
			local koneksiArahan = nil

			local hl = Instance.new("Highlight")
			hl.Name = "SorotRakSenter"
			hl.Adornee = rak
			hl.FillColor = Color3.fromRGB(255, 206, 118)
			hl.FillTransparency = 0.86
			hl.OutlineColor = Color3.fromRGB(255, 224, 146)
			hl.OutlineTransparency = 0.12
			hl.Parent = rak
			table.insert(objekArahan, hl)


			local attTarget = Instance.new("Attachment", titikSenter)
			attTarget.Name = "AttArahanSenter"
			table.insert(objekArahan, attTarget)

			local rootPemain = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if rootPemain then
				local attPemain = Instance.new("Attachment", rootPemain)
				attPemain.Name = "AttPemainArahanSenter"
				table.insert(objekArahan, attPemain)

				local beam = Instance.new("Beam")
				beam.Name = "GarisArahanSenter"
				beam.Attachment0 = attPemain
				beam.Attachment1 = attTarget
				beam.FaceCamera = true
				beam.Width0 = 0.14
				beam.Width1 = 0.24
				beam.LightEmission = 0.85
				beam.Color = ColorSequence.new(Color3.fromRGB(255, 214, 128))
				beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.72),
					NumberSequenceKeypoint.new(0.5, 0.42),
					NumberSequenceKeypoint.new(1, 0.20),
				})
				beam.Parent = titikSenter
				table.insert(objekArahan, beam)
			end

			koneksiArahan = RunService.RenderStepped:Connect(function()
				if sudahPunyaSenterLokal() then
					if _G._HentikanArahanSenter then _G._HentikanArahanSenter() end
					if _G._CekBukaPintuGerbong then _G._CekBukaPintuGerbong() end
					return
				end
			end)

			_G._HentikanArahanSenter = function()
				if koneksiArahan then
					koneksiArahan:Disconnect()
					koneksiArahan = nil
				end
				for _, obj in ipairs(objekArahan) do
					if obj and obj.Parent then
						obj:Destroy()
					end
				end
				objekArahan = {}
			end
		end

		if not sudahPunyaKertasKodeLokal() then
			pasangPenghalangPintuGerbong(gerbongAktif)
			_G._MulaiArahanKertas(gerbongAktif)
			tampilkanTujuan("Ambil kertas kode di rak darurat.")
		elseif not sudahPunyaSenterLokal() then
			pasangPenghalangPintuGerbong(gerbongAktif)
			_G._MulaiArahanSenter(gerbongAktif)
			tampilkanTujuan("Ambil senter di rak darurat.")
		else
			tampilkanTujuan("Turun dari gerbong dan ikuti cahaya.")
		end

	elseif payload.nama == "perbarui_objektif" then
		local gerbongAktif = payload.gerbong or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
		if payload.arahkanKertasKode == true and pemain:GetAttribute("PunyaKertasKode") ~= true and pemain:GetAttribute("PunyaKertasKodeRombongan") ~= true then
			tampilkanTujuan("Ambil kertas kode di rak darurat.")
			tampilkanSubtitel("Ambil kertas kode di rak darurat terlebih dahulu sebelum turun.", "normal")
			if _G._HentikanArahanSenter then _G._HentikanArahanSenter() end
			if _G._MulaiArahanKertas then _G._MulaiArahanKertas(gerbongAktif) end
		elseif payload.arahkanSenter == true and pemain:GetAttribute("PunyaSenter") ~= true then
			if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
			if _G._MulaiArahanSenter then _G._MulaiArahanSenter(gerbongAktif) end
			if not _G._SedangCutsceneZoomLampu then
				tampilkanTujuan("Ambil senter di rak darurat.")
			end
		elseif type(payload.tujuan) == "string" and payload.tujuan ~= "" then
			if payload.objektifUtama == true and _G._KoneksiCekPapanPos then
				_G._SudahCutscenePapanPos = true
				_G._KoneksiCekPapanPos:Disconnect()
				_G._KoneksiCekPapanPos = nil
			end
			tampilkanTujuan(payload.tujuan)
		end
		if _G._CekBukaPintuGerbong then
			_G._CekBukaPintuGerbong()
		end

	elseif payload.nama == "ambil_senter" then
		if _G._HentikanArahanSenter then
			_G._HentikanArahanSenter()
		end
		if _G._CekBukaPintuGerbong then
			_G._CekBukaPintuGerbong()
		elseif _G._PenghalangBelumSenter and _G._PenghalangBelumSenter.Parent then
			_G._PenghalangBelumSenter:Destroy()
			_G._PenghalangBelumSenter = nil
		end
		local gerbongAktif = payload.gerbong or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
		local prSenter = gerbongAktif and gerbongAktif:FindFirstChild("PromptAmbilSenter", true)
		if prSenter and prSenter:IsA("ProximityPrompt") then
			prSenter.Enabled = false
		end
		if type(payload.tujuan) == "string" and payload.tujuan ~= "" and not _G._SudahCutsceneCahayaJauh then
			tampilkanTujuan(payload.tujuan)
		end

	elseif payload.nama == "buka_kertas_rombongan" then
		if _G._HentikanArahanKertas then
			_G._HentikanArahanKertas()
		end
		local gerbongAktif = payload.gerbong or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
		local punyaSenterKini = (pemain:GetAttribute("PunyaSenter") == true) or (cariSenterDipakai() ~= nil) or ((pemain.Backpack and pemain.Backpack:FindFirstChild("Senter")) ~= nil)
		if not punyaSenterKini and _G._MulaiArahanSenter then
			_G._MulaiArahanSenter(gerbongAktif)
		end
		if _G._CekBukaPintuGerbong then
			_G._CekBukaPintuGerbong()
		end
		if type(payload.tujuan) == "string" and payload.tujuan ~= "" and not _G._SudahCutsceneCahayaJauh then
			tampilkanTujuan(payload.tujuan)
		end

	elseif payload.nama == "cutscene_lampu_turun" then
		if _G._SudahCutsceneCahayaJauh then return end
		_G._SudahCutsceneCahayaJauh = true

		local gerbongAktif = payload.gerbong or (folderHutanAktif and folderHutanAktif.Parent and folderHutanAktif.Parent:FindFirstChild("Gerbong"))
		local hutanAktif = folderHutanAktif or (gerbongAktif and gerbongAktif.Parent and gerbongAktif.Parent:FindFirstChild("HutanAwal"))
		local lampuJauh = payload.lampuJauh or (hutanAktif and hutanAktif:FindFirstChild("LampuTiangBelokan", true))
		local pintuZ = tonumber(payload.pintuZ) or -16.85

		-- Fungsi pemantau papan POS 20 M -> di bawah tiang lampu
		local function mulaiPantauPapanPos()
			if _G._KoneksiCekPapanPos then
				_G._KoneksiCekPapanPos:Disconnect()
				_G._KoneksiCekPapanPos = nil
			end
			local jalurKM = hutanAktif and hutanAktif:FindFirstChild("JalurKM20")
			local papanPos20 = jalurKM and (jalurKM:FindFirstChild("PapanPos20M") or jalurKM:FindFirstChild("PapanPos10M"))
			if papanPos20 and papanPos20:IsA("BasePart") then
				_G._KoneksiCekPapanPos = RunService.Heartbeat:Connect(function()
					if _G._SudahCutscenePapanPos or not papanPos20.Parent then
						if _G._KoneksiCekPapanPos then
							_G._KoneksiCekPapanPos:Disconnect()
							_G._KoneksiCekPapanPos = nil
						end
						return
					end
					local kar = pemain.Character
					local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
					if not hrp then return end
					local jarak = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(papanPos20.Position.X, 0, papanPos20.Position.Z)).Magnitude
					if jarak <= 14.5 then
						_G._SudahCutscenePapanPos = true
						if _G._KoneksiCekPapanPos then
							_G._KoneksiCekPapanPos:Disconnect()
							_G._KoneksiCekPapanPos = nil
						end
						tampilkanSubtitel("“POS 20 M”… berarti pos jaganya ada di sebelah kanan.", "normal")
						tampilkanTujuan("Masuk ke Pos KM 20 di depan.")
					end
				end)
			end
		end

		if not (lampuJauh and lampuJauh:IsA("BasePart")) then
			tampilkanTujuan("Ikuti cahaya lampu di kejauhan.")
			mulaiPantauPapanPos()
			return
		end

		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		local hum = ambilHumanoid()
		local wsLama = 12
		local jpLama = hum and hum.JumpPower or 50
		local jhLama = hum and hum.JumpHeight or 7.2
		_G._SedangCutsceneZoomLampu = true
		if hum then
			hum:UnequipTools()
			hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
		end
		if _G._AturSembunyiTasUI then
			_G._AturSembunyiTasUI("cutscene_lampu", true)
		end
		local pg = pemain:FindFirstChild("PlayerGui")
		if pg then
			for _, g in ipairs(pg:GetDescendants()) do
				if g:IsA("Frame") and (g.Name == "ModalKertasKode" or g.Name == "ModalCatatanPos" or g.Name == "ModalSuratPos") then
					g.Visible = false
				end
			end
		end

		local targetLampu = lampuJauh.Position
		local karLokal = pemain.Character
		local function aturTransparansiLokal(nilai)
			if not karLokal then return end
			local sembunyi = (nilai >= 0.99)
			for _, bp in ipairs(karLokal:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = nilai
				elseif bp:IsA("SurfaceGui") or bp:IsA("BillboardGui") then
					if sembunyi then
						if bp:GetAttribute("_AsliLampuCut") == nil then
							bp:SetAttribute("_AsliLampuCut", bp.Enabled)
						end
						bp.Enabled = false
					else
						local asli = bp:GetAttribute("_AsliLampuCut")
						if asli ~= nil then
							bp.Enabled = asli
							bp:SetAttribute("_AsliLampuCut", nil)
						end
					end
				end
			end
		end
		aturTransparansiLokal(1)

		-- Teman yang masih di gerbong tetap di tempatnya (tidak diputar/dipindah); kamera memakai titik pandang di luar gerbong agar pandangan ke lampu bersih
		local sudahDiLuar = hrp and (hrp.Position.Z < (pintuZ - 3.0)) and (hrp.Position.Y < 1.5)
		local twPutar = nil
		if hrp and sudahDiLuar then
			twPutar = TweenService:Create(hrp, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetLampu.X, hrp.Position.Y, targetLampu.Z)),
			})
			twPutar:Play()
		end

		local dasarPosKam = (typeof(payload.posKamLuar) == "Vector3") and payload.posKamLuar or (hrp and hrp.Position or targetLampu + Vector3.new(0, 0, 20))
		local arahKeLampu = Vector3.new(targetLampu.X - dasarPosKam.X, 0, targetLampu.Z - dasarPosKam.Z)
		arahKeLampu = (arahKeLampu.Magnitude > 0.01) and arahKeLampu.Unit or Vector3.new(0, 0, -1)
		local posKam = dasarPosKam + arahKeLampu * 1.8 + Vector3.new(0, 2.2, 0)
		local cfAwal = cam and cam.CFrame or CFrame.lookAt(posKam, targetLampu)
		local cfZoom = CFrame.lookAt(posKam, targetLampu)
		local fovAwal = cam and cam.FieldOfView or 70
		local twZoom1, twZoom2, twZoom3 = nil, nil, nil

		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = cfAwal
			twZoom1 = TweenService:Create(cam, TweenInfo.new(1.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
				CFrame = cfZoom,
				FieldOfView = 26,
			})
			twZoom1:Play()
		end

		local selesaiCutsceneLampu = false
		local function akhiriCutsceneLampu()
			if selesaiCutsceneLampu then return end
			selesaiCutsceneLampu = true
			_G._SedangCutsceneZoomLampu = false
			if _G._AturSembunyiTasUI then
				_G._AturSembunyiTasUI("cutscene_lampu", false)
			end
			if twPutar then twPutar:Cancel() end
			if twZoom1 then twZoom1:Cancel() end
			if twZoom2 then twZoom2:Cancel() end
			if twZoom3 then twZoom3:Cancel() end
			aturTransparansiLokal(0)
			if cam then
				cam.FieldOfView = fovAwal
			end
			if _G._AturKameraFirstPerson then
				_G._AturKameraFirstPerson(true, {
					paksaCustom = true,
					arahPandang = arahKeLampu,
				})
			elseif cam then
				cam.CameraType = Enum.CameraType.Custom
				if hum then cam.CameraSubject = hum end
			end
			sembunyikanAvatarTemanLokal(false)
			if hum then
				hum.WalkSpeed = wsLama; hum.JumpPower = jpLama; hum.JumpHeight = jhLama
			end
			if _G._CekBukaPintuGerbong and not _G._CekBukaPintuGerbong() then
				local punyaK = (pemain:GetAttribute("PunyaKertasKode") == true) or (pemain:GetAttribute("PunyaKertasKodeRombongan") == true)
				tampilkanTujuan(punyaK and "Ambil senter di rak darurat." or "Ambil kertas kode di rak darurat.")
			else
				tampilkanTujuan("Ikuti cahaya lampu di kejauhan.")
			end
			mulaiPantauPapanPos()
		end

		task.delay(1.45, function()
			if selesaiCutsceneLampu then return end
			tampilkanSubtitel("Tunggu… di kejauhan itu cahaya apa?", "normal")
		end)

		task.delay(3.90, function()
			if selesaiCutsceneLampu then return end
			if cam then
				twZoom2 = TweenService:Create(cam, TweenInfo.new(1.60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					FieldOfView = 19,
				})
				twZoom2:Play()
			end
			tampilkanSubtitel("Kayaknya ada lampu jalan di depan sana… ayo kita telusuri.", "normal")
		end)

		task.delay(6.95, function()
			if selesaiCutsceneLampu then return end
			if cam then
				twZoom3 = TweenService:Create(cam, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					FieldOfView = fovAwal,
				})
				twZoom3:Play()
			end
		end)

		task.delay(7.85, akhiriCutsceneLampu)
	end
end)