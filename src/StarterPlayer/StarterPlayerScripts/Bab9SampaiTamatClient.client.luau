-- Bab9SampaiTamatClient: Kertas PIN Saku -> Keypad Lantai 2 -> Kotak Jimat & Surat Desa -> Sorot Desa Kosong dari Puncak
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteCerita = remotes:WaitForChild("AksiCeritaPos")
local GayaKertas = require(ReplicatedStorage:WaitForChild("GayaKertasUsang"))

local gui = Instance.new("ScreenGui")
gui.Name = "Bab9SampaiTamatGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local sndDeritLemari = Instance.new("Sound", SoundService)
sndDeritLemari.Name = "SuaraDeritLemariMenara"
sndDeritLemari.SoundId = "rbxassetid://9125660488" -- ProSoundEffects: Metal Cabinet/Locker Open (1.56s)
sndDeritLemari.Volume = 0.50
sndDeritLemari.PlaybackSpeed = 1.0

local sndBukaPintu = Instance.new("Sound", SoundService)
sndBukaPintu.Name = "SuaraBukaPintuMenara"
sndBukaPintu.SoundId = "rbxassetid://7274931838" -- Wood Door Open (1.02s)
sndBukaPintu.Volume = 0.56
sndBukaPintu.PlaybackSpeed = 1.0

local sndKlikTombol = Instance.new("Sound", SoundService)
sndKlikTombol.Name = "SuaraKlikKeypadLantai2"
sndKlikTombol.SoundId = "rbxasset://sounds/switch.wav"
sndKlikTombol.Volume = 0.65

local sndKunciBuka = Instance.new("Sound", SoundService)
sndKunciBuka.Name = "SuaraKunciTerbukaLantai2"
sndKunciBuka.SoundId = "rbxassetid://9119713951"
sndKunciBuka.Volume = 0.9

local sndNadaTelLokal = Instance.new("Sound", SoundService)
sndNadaTelLokal.Name = "SuaraNadaSambungTelMenaraLokal"
sndNadaTelLokal.SoundId = "rbxassetid://9119452434"
sndNadaTelLokal.Volume = 0.42
sndNadaTelLokal.Looped = true

local statusPuncakPribadiTerakhir = nil

local function cariPartTerdekatDiWorkspace(nama, hrpPos, maxDist)
	local terbaik, jarakTerbaik = nil, maxDist or 600
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == nama then
			local pos = nil
			if d:IsA("BasePart") then
				pos = d.Position
			elseif d:IsA("Model") then
				pos = d:GetPivot().Position
			elseif d:IsA("ProximityPrompt") and d.Parent then
				if d.Parent:IsA("BasePart") then pos = d.Parent.Position
				elseif d.Parent:IsA("Attachment") then pos = d.Parent.WorldPosition end
			end
			if pos then
				local j = (pos - hrpPos).Magnitude
				if j < jarakTerbaik then
					jarakTerbaik = j
					terbaik = d
				end
			end
		end
	end
	return terbaik
end

local function terapkanVisualPuncakLokal(data)
	if type(data) ~= "table" then return end
	statusPuncakPribadiTerakhir = {
		tahap = data.tahap or "mati",
		telSelesai = (data.telSelesai == true),
		pintuLantai2Terbuka = (data.pintuLantai2Terbuka == true),
		aksesPuncakTerbuka = (data.aksesPuncakTerbuka == true),
		panelPemancar = data.panelPemancar,
		panelSinyalLama = data.panelSinyalLama,
		prPemancar = data.prPemancar,
		prTelMenara = data.prTelMenara,
	}
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local tahap = statusPuncakPribadiTerakhir.tahap
	local telSelesai = statusPuncakPribadiTerakhir.telSelesai
	local panelPemancar = (data.panelPemancar and data.panelPemancar.Parent) and data.panelPemancar
		or (hrp and cariPartTerdekatDiWorkspace("PanelPemancarPuncak", hrp.Position, 650))
	local panelSinyalLama = (data.panelSinyalLama and data.panelSinyalLama.Parent) and data.panelSinyalLama
		or (hrp and cariPartTerdekatDiWorkspace("PanelSinyalLama", hrp.Position, 650))
	local prPemancar = (data.prPemancar and data.prPemancar.Parent) and data.prPemancar
		or (panelPemancar and panelPemancar:FindFirstChild("PromptPanelPemancar", true))
	local prTelMenara = (data.prTelMenara and data.prTelMenara.Parent) and data.prTelMenara
		or (hrp and cariPartTerdekatDiWorkspace("PromptTeleponMenara", hrp.Position, 650))

	local colInd, colCah, brtCah, rngCah, colBg, colSt, colTxt, txtStatus
	local colPanelLt2 = Color3.fromRGB(140, 44, 38)
	local matPanelLt2 = Enum.Material.SmoothPlastic
	local trRelai = 1
	if tahap == "terpasang" then
		trRelai = 0
		colInd = Color3.fromRGB(246, 184, 54)
		colCah = Color3.fromRGB(255, 198, 72)
		brtCah, rngCah = 1.25, 16
		colBg = Color3.fromRGB(28, 22, 12)
		colSt = Color3.fromRGB(246, 184, 54)
		colTxt = Color3.fromRGB(255, 212, 102)
		txtStatus = "RELAI TERPASANG\nAKTIFKAN PEMANCAR"
		colPanelLt2 = Color3.fromRGB(224, 168, 52)
		matPanelLt2 = Enum.Material.Neon
	elseif tahap == "aktif" then
		trRelai = 0
		colInd = Color3.fromRGB(64, 242, 120)
		colCah = Color3.fromRGB(80, 255, 138)
		brtCah, rngCah = 2.2, 24
		colBg = Color3.fromRGB(12, 32, 20)
		colSt = Color3.fromRGB(72, 240, 126)
		colTxt = Color3.fromRGB(116, 255, 158)
		txtStatus = "PEMANCAR AKTIF\nSINYAL 0417 PULIH"
		colPanelLt2 = Color3.fromRGB(68, 238, 122)
		matPanelLt2 = Enum.Material.Neon
	else
		trRelai = 1
		colInd = Color3.fromRGB(220, 56, 48)
		colCah = Color3.fromRGB(255, 76, 66)
		brtCah, rngCah = 0.7, 12
		colBg = Color3.fromRGB(16, 20, 24)
		colSt = Color3.fromRGB(210, 62, 54)
		colTxt = Color3.fromRGB(246, 102, 92)
		txtStatus = "PEMANCAR MATI\nRELAI B-03 KOSONG"
	end

	if panelPemancar and panelPemancar.Parent then
		local rel = panelPemancar:FindFirstChild("ModulRelaiTerpasang")
		local koil = panelPemancar:FindFirstChild("KoilRelaiTerpasang")
		local lamp = panelPemancar:FindFirstChild("LampuIndikatorPemancar")
		local cah = lamp and lamp:FindFirstChild("CahayaIndikatorPemancar")
		local layar = panelPemancar:FindFirstChild("LayarStatusPemancar")
		local bgL = layar and layar:FindFirstChild("BgLayarPemancar", true)
		local stL = layar and layar:FindFirstChild("StrokeLayar", true)
		local txtL = layar and layar:FindFirstChild("TeksStatusPemancar", true)
		if rel and rel:IsA("BasePart") then rel.Transparency = trRelai end
		if koil and koil:IsA("BasePart") then koil.Transparency = trRelai end
		if lamp and lamp:IsA("BasePart") then lamp.Color = colInd end
		if cah and cah:IsA("PointLight") then
			cah.Color = colCah; cah.Brightness = brtCah; cah.Range = rngCah
		end
		if bgL and bgL:IsA("Frame") then bgL.BackgroundColor3 = colBg end
		if stL and stL:IsA("UIStroke") then stL.Color = colSt end
		if txtL and txtL:IsA("TextLabel") then
			txtL.Text = txtStatus; txtL.TextColor3 = colTxt
		end
	end
	if panelSinyalLama and panelSinyalLama.Parent then
		for i = 1, 4 do
			local lp = panelSinyalLama:FindFirstChild("LampuPanel_" .. i)
			if lp and lp:IsA("BasePart") then
				lp.Color = colPanelLt2
				lp.Material = matPanelLt2
			end
		end
	end
	if prPemancar and prPemancar:IsA("ProximityPrompt") then
		if tahap == "aktif" then
			prPemancar.Enabled = false
		elseif data.aksesPuncakTerbuka == true then
			prPemancar.ActionText = (tahap == "terpasang") and "Aktifkan Pemancar" or "Pasang Modul Relai"
			prPemancar.Enabled = true
		else
			prPemancar.Enabled = false
		end
	end
	if prTelMenara and prTelMenara:IsA("ProximityPrompt") then
		if telSelesai then
			prTelMenara.Enabled = false
		elseif data.pintuLantai2Terbuka == true then
			prTelMenara.ObjectText = "Telepon Darurat Menara"
			prTelMenara.ActionText = (tahap == "aktif") and "Gunakan Telepon Darurat" or "Periksa Telepon"
			prTelMenara.Enabled = true
		else
			prTelMenara.Enabled = false
		end
	end
end

local statusKunciSumurClient = nil -- "kunci" | "buka" | nil
local function terapkanStatusSumurClient(tbtTarget)
	if not statusKunciSumurClient then return end
	local tbt = tbtTarget or workspace:FindFirstChild("TanggaBawahTanah", true)
	if not tbt then return end
	local terkunci = (statusKunciSumurClient == "kunci")
	local block = tbt:FindFirstChild("PenghalangNaikSumur")
	if block and block:IsA("BasePart") then block.CanCollide = terkunci end
	local truss = tbt:FindFirstChild("TrussTanggaSumur")
	if truss and truss:IsA("BasePart") then truss.CanCollide = not terkunci end
end

workspace.DescendantAdded:Connect(function(desc)
	if statusKunciSumurClient then
		if desc.Name == "TanggaBawahTanah" then
			terapkanStatusSumurClient(desc)
		elseif desc.Name == "PenghalangNaikSumur" or desc.Name == "TrussTanggaSumur" then
			terapkanStatusSumurClient(desc.Parent)
		end
	end
	if statusPuncakPribadiTerakhir then
		if desc.Name == "PanelPemancarPuncak" or desc.Name == "PromptPanelPemancar" or desc.Name == "PanelSinyalLama" or desc.Name == "PromptTeleponMenara" then
			task.defer(function()
				if statusPuncakPribadiTerakhir then
					terapkanVisualPuncakLokal(statusPuncakPribadiTerakhir)
				end
			end)
		end
	end
end)

-- Blokir lokal satu-arah di lubang tangga Puncak Menara (agar pemain bisa panjat manual ke atas,
-- tetapi begitu sampai puncak tidak bisa loncat/turun lewat lubang tangga tanpa tekan [E];
-- karena lokal per-klien, teman satu tim yang masih memanjat tetap bisa naik mulus!)
local lantaiPuncakClientRef = nil
local blokPuncakAktifClient = false
local tahanDeteksiPuncakSampai = 0
local folderBlokPuncakLokal = nil
local partBlokPintuPuncak = nil
local partBlokTutupPuncak = nil
local partBlokBawahPuncakLokal = nil
local kunciTanggaBawahClient = false

local function bersihkanBlokPuncakLokal()
	blokPuncakAktifClient = false
	if partBlokPintuPuncak then
		partBlokPintuPuncak.CanCollide = false
	end
	if partBlokTutupPuncak then
		partBlokTutupPuncak.CanCollide = false
	end
end

local function aturKunciTanggaBawahLokal(terkunci, blokBawahRef)
	kunciTanggaBawahClient = (terkunci == true)
	if not terkunci then
		if partBlokBawahPuncakLokal then
			partBlokBawahPuncakLokal.CanCollide = false
		end
		return
	end
	local ref = (blokBawahRef and blokBawahRef:IsA("BasePart") and blokBawahRef.Parent) and blokBawahRef or nil
	if not ref then
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hrp then
			local terbaik, jarakTerbaik = nil, 400
			for _, d in ipairs(workspace:GetDescendants()) do
				if d.Name == "BlokAksesTanggaPuncakBawah" and d:IsA("BasePart") then
					local j = (d.Position - hrp.Position).Magnitude
					if j < jarakTerbaik then
						jarakTerbaik = j
						terbaik = d
					end
				end
			end
			ref = terbaik
		end
	end
	if not ref then return end
	if not (folderBlokPuncakLokal and folderBlokPuncakLokal.Parent) then
		folderBlokPuncakLokal = Instance.new("Folder")
		folderBlokPuncakLokal.Name = "BlokZonaPuncakLokal"
		folderBlokPuncakLokal.Parent = workspace
	end
	if not (partBlokBawahPuncakLokal and partBlokBawahPuncakLokal.Parent) then
		local pb = Instance.new("Part")
		pb.Name = "BlokTanggaPuncakBawahLokal"
		pb.Anchored = true
		pb.CanCollide = false
		pb.CanTouch = false
		pb.CanQuery = false
		pb.CastShadow = false
		pb.Transparency = 1
		pb.Parent = folderBlokPuncakLokal
		partBlokBawahPuncakLokal = pb
	end
	partBlokBawahPuncakLokal.Size = ref.Size
	partBlokBawahPuncakLokal.CFrame = ref.CFrame
	partBlokBawahPuncakLokal.CanCollide = true
end

local function pastikanBlokPuncakLokal(lp)
	if not (lp and lp:IsA("BasePart") and lp.Parent) then return end
	lantaiPuncakClientRef = lp
	if not (folderBlokPuncakLokal and folderBlokPuncakLokal.Parent) then
		folderBlokPuncakLokal = Instance.new("Folder")
		folderBlokPuncakLokal.Name = "BlokZonaPuncakLokal"
		folderBlokPuncakLokal.Parent = workspace
	end
	if not (partBlokPintuPuncak and partBlokPintuPuncak.Parent) then
		local p = Instance.new("Part")
		p.Name = "BlokPintuTanggaPuncakLokal"
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(5.60, 22.00, 0.50)
		p.Parent = folderBlokPuncakLokal
		partBlokPintuPuncak = p
	end
	if not (partBlokTutupPuncak and partBlokTutupPuncak.Parent) then
		local p2 = Instance.new("Part")
		p2.Name = "BlokTutupLubangTanggaLokal"
		p2.Anchored = true
		p2.CanCollide = false
		p2.CanTouch = false
		p2.CanQuery = false
		p2.CastShadow = false
		p2.Transparency = 1
		p2.Size = Vector3.new(5.60, 0.50, 4.10)
		p2.Parent = folderBlokPuncakLokal
		partBlokTutupPuncak = p2
	end
	partBlokPintuPuncak.CFrame = lp.CFrame * CFrame.new(0, 11.20, -7.25)
	partBlokTutupPuncak.CFrame = lp.CFrame * CFrame.new(0, 0.00, -9.15)
end

local function aturBlokPuncakLokal(aktif, lpArg)
	if lpArg and lpArg:IsA("BasePart") then
		lantaiPuncakClientRef = lpArg
	end
	if aktif then
		if lantaiPuncakClientRef and lantaiPuncakClientRef.Parent then
			pastikanBlokPuncakLokal(lantaiPuncakClientRef)
			blokPuncakAktifClient = true
			if partBlokPintuPuncak then partBlokPintuPuncak.CanCollide = true end
			if partBlokTutupPuncak then partBlokTutupPuncak.CanCollide = true end
		end
	else
		tahanDeteksiPuncakSampai = os.clock() + 1.8
		bersihkanBlokPuncakLokal()
	end
end

local function cariLantaiPuncakTerdekat(hrpPos)
	if lantaiPuncakClientRef and lantaiPuncakClientRef.Parent then
		if (lantaiPuncakClientRef.Position - hrpPos).Magnitude <= 45 then
			return lantaiPuncakClientRef
		end
	end
	local terbaik, jarakTerbaik = nil, 45
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == "LantaiPelataranUtama" and d:IsA("BasePart") then
			local j = (d.Position - hrpPos).Magnitude
			if j < jarakTerbaik then
				jarakTerbaik = j
				terbaik = d
			end
		end
	end
	if terbaik then lantaiPuncakClientRef = terbaik end
	return terbaik
end

local accumCekPuncak = 0
RunService.Heartbeat:Connect(function(dt)
	accumCekPuncak += dt
	if accumCekPuncak < 0.10 then return end
	accumCekPuncak = 0
	if os.clock() < tahanDeteksiPuncakSampai then return end
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if hrp.Position.Y < 275 then
		if blokPuncakAktifClient then
			bersihkanBlokPuncakLokal()
		end
		return
	end
	if blokPuncakAktifClient then return end
	local lp = cariLantaiPuncakTerdekat(hrp.Position)
	if not lp then return end
	local rel = lp.CFrame:PointToObjectSpace(hrp.Position)
	-- Aktifkan blokir satu-arah begitu pemain sudah menapak masuk ke pelataran puncak (aman 1.6 stud di dalam pagar tangga)
	if rel.Y >= 0.4 and rel.Y <= 25.0 and math.abs(rel.X) <= 4.1 and rel.Z >= -5.6 and rel.Z <= 7.4 then
		aturBlokPuncakLokal(true, lp)
	end
end)

local sudahPunyaPin = false
local pinMasuk = ""
local sedangCekPin = false

-- ===== 1. MODAL KERTAS PIN SAKU SERAGAM =====
local modalKertasPin = Instance.new("Frame", gui)
modalKertasPin.Name = "ModalKertasPin"
modalKertasPin.Visible = false
modalKertasPin.ZIndex = 60
GayaKertas.terapkan(modalKertasPin, { stempel = "SAKU SERAGAM" })

local judulPin = Instance.new("TextLabel", modalKertasPin)
judulPin.ZIndex = 61
GayaKertas.gayaJudul(judulPin, "KERTAS DI SAKU SERAGAM")

local isiPin = Instance.new("TextLabel", modalKertasPin)
isiPin.Name = "IsiKertasPin"
isiPin.Size = UDim2.new(1, -40, 1, -110); isiPin.Position = UDim2.fromOffset(20, 56)
isiPin.BackgroundTransparency = 1; isiPin.Font = GayaKertas.FONT_JADUL; isiPin.TextSize = 23; isiPin.TextWrapped = true
isiPin.TextColor3 = GayaKertas.WARNA_TINTA_ISI
isiPin.Text = "Kode pintu ruang kendali (Lantai 2):\n\n6204"
isiPin.ZIndex = 61

local btnTutupPin = Instance.new("TextButton", modalKertasPin)
btnTutupPin.Name = "TombolTutupPin"
btnTutupPin.Modal = true; btnTutupPin.ZIndex = 62
GayaKertas.gayaTombolTutup(btnTutupPin, "TUTUP")
btnTutupPin.Activated:Connect(function()
	modalKertasPin.Visible = false
end)

-- ===== 2. MODAL KEYPAD PINTU LANTAI 2 (HARDWARE BAJA INDUSTRIAL) =====
local function tambahSekrupSudut(parent, zIdx)
	local posList = {
		{ UDim2.fromOffset(7, 7), Vector2.new(0, 0) },
		{ UDim2.new(1, -7, 0, 7), Vector2.new(1, 0) },
		{ UDim2.new(0, 7, 1, -7), Vector2.new(0, 1) },
		{ UDim2.new(1, -7, 1, -7), Vector2.new(1, 1) },
	}
	for _, info in ipairs(posList) do
		local sc = Instance.new("Frame", parent)
		sc.AnchorPoint = info[2]; sc.Position = info[1]
		sc.Size = UDim2.fromOffset(7, 7)
		sc.BackgroundColor3 = Color3.fromRGB(48, 46, 42)
		sc.BorderSizePixel = 0; sc.ZIndex = zIdx
		Instance.new("UICorner", sc).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke", sc); st.Color = Color3.fromRGB(20, 19, 18); st.Thickness = 1
		local slot = Instance.new("Frame", sc)
		slot.AnchorPoint = Vector2.new(0.5, 0.5); slot.Position = UDim2.fromScale(0.5, 0.5)
		slot.Size = UDim2.fromOffset(5, 1); slot.BackgroundColor3 = Color3.fromRGB(22, 20, 19)
		slot.BorderSizePixel = 0; slot.ZIndex = zIdx + 1
	end
end

local modalKeypad = Instance.new("Frame", gui)
modalKeypad.Name = "ModalKeypadLantai2"
modalKeypad.AnchorPoint = Vector2.new(0.5, 0.5)
modalKeypad.Position = UDim2.fromScale(0.5, 0.44)
modalKeypad.Size = UDim2.fromOffset(278, 344)
modalKeypad.BackgroundColor3 = Color3.fromRGB(30, 29, 27)
modalKeypad.BorderSizePixel = 0
modalKeypad.Visible = false
modalKeypad.ZIndex = 45
Instance.new("UICorner", modalKeypad).CornerRadius = UDim.new(0, 6)
local gradKP = Instance.new("UIGradient", modalKeypad)
gradKP.Rotation = 90
gradKP.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(195, 192, 188))
local scKP = Instance.new("UISizeConstraint", modalKeypad); scKP.MaxSize = Vector2.new(288, 354)
local stKP = Instance.new("UIStroke", modalKeypad); stKP.Color = Color3.fromRGB(68, 64, 58); stKP.Thickness = 1.5
tambahSekrupSudut(modalKeypad, 46)

local panelDalamKP = Instance.new("Frame", modalKeypad)
panelDalamKP.AnchorPoint = Vector2.new(0.5, 0.5); panelDalamKP.Position = UDim2.fromScale(0.5, 0.5)
panelDalamKP.Size = UDim2.new(1, -18, 1, -18)
panelDalamKP.BackgroundColor3 = Color3.fromRGB(21, 20, 19)
panelDalamKP.BorderSizePixel = 0; panelDalamKP.ZIndex = 45
Instance.new("UICorner", panelDalamKP).CornerRadius = UDim.new(0, 4)
local stDalamKP = Instance.new("UIStroke", panelDalamKP); stDalamKP.Color = Color3.fromRGB(46, 43, 39); stDalamKP.Thickness = 1

local judulKP = Instance.new("TextLabel", modalKeypad)
judulKP.Size = UDim2.new(1, -44, 0, 18); judulKP.Position = UDim2.fromOffset(22, 14)
judulKP.BackgroundTransparency = 1; judulKP.Font = Enum.Font.Code; judulKP.TextSize = 12
judulKP.TextXAlignment = Enum.TextXAlignment.Left
judulKP.TextColor3 = Color3.fromRGB(196, 186, 166); judulKP.Text = "KUNCI AKSES  //  LT. 2"; judulKP.ZIndex = 46

local ledKP = Instance.new("Frame", modalKeypad)
ledKP.AnchorPoint = Vector2.new(1, 0.5); ledKP.Position = UDim2.new(1, -22, 0, 23)
ledKP.Size = UDim2.fromOffset(8, 8); ledKP.BackgroundColor3 = Color3.fromRGB(196, 142, 54)
ledKP.BorderSizePixel = 0; ledKP.ZIndex = 46
Instance.new("UICorner", ledKP).CornerRadius = UDim.new(1, 0)
local stLedKP = Instance.new("UIStroke", ledKP); stLedKP.Color = Color3.fromRGB(14, 12, 10); stLedKP.Thickness = 1.2

local bezelPin = Instance.new("Frame", modalKeypad)
bezelPin.AnchorPoint = Vector2.new(0.5, 0); bezelPin.Position = UDim2.new(0.5, 0, 0, 38)
bezelPin.Size = UDim2.new(1, -36, 0, 56); bezelPin.BackgroundColor3 = Color3.fromRGB(14, 15, 12)
bezelPin.BorderSizePixel = 0; bezelPin.ZIndex = 46
Instance.new("UICorner", bezelPin).CornerRadius = UDim.new(0, 3)
local stLP = Instance.new("UIStroke", bezelPin); stLP.Color = Color3.fromRGB(52, 50, 44); stLP.Thickness = 1.2

local layarPin = Instance.new("TextLabel", bezelPin)
layarPin.Name = "LayarPin"
layarPin.Size = UDim2.new(1, -12, 0, 34); layarPin.Position = UDim2.fromOffset(6, 2)
layarPin.BackgroundTransparency = 1
layarPin.Font = Enum.Font.Code; layarPin.TextSize = 24; layarPin.TextColor3 = Color3.fromRGB(224, 198, 134)
layarPin.Text = "_  _  _  _"; layarPin.ZIndex = 47

local statusKP = Instance.new("TextLabel", bezelPin)
statusKP.Name = "StatusKeypad"
statusKP.Size = UDim2.new(1, -12, 0, 16); statusKP.Position = UDim2.new(0, 6, 1, -18)
statusKP.BackgroundTransparency = 1; statusKP.Font = Enum.Font.Code; statusKP.TextSize = 11
statusKP.TextColor3 = Color3.fromRGB(152, 142, 118); statusKP.Text = "MASUKKAN 4 DIGIT PIN"; statusKP.ZIndex = 47

local grid = Instance.new("Frame", modalKeypad)
grid.AnchorPoint = Vector2.new(0.5, 0); grid.Position = UDim2.new(0.5, 0, 0, 104)
grid.Size = UDim2.new(1, -36, 0, 182); grid.BackgroundTransparency = 1; grid.ZIndex = 46

local layout = Instance.new("UIGridLayout", grid)
layout.CellSize = UDim2.new(0.312, 0, 0, 40); layout.CellPadding = UDim2.new(0.032, 0, 0, 7)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center; layout.SortOrder = Enum.SortOrder.LayoutOrder

local function perbaruiLayarPin()
	local chars = {}
	for i = 1, 4 do
		local c = string.sub(pinMasuk, i, i)
		table.insert(chars, (c ~= "") and c or "_")
	end
	layarPin.Text = table.concat(chars, "  ")
end

local tombolUrutan = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "Hapus", "0", "Buka" }
for idx, label in ipairs(tombolUrutan) do
	local btn = Instance.new("TextButton", grid)
	btn.Name = "Key_" .. label; btn.LayoutOrder = idx
	btn.AutoButtonColor = false; btn.BorderSizePixel = 0
	btn.Font = Enum.Font.Code; btn.TextSize = (label == "Hapus" or label == "Buka") and 12 or 18
	btn.Text = (label == "Hapus") and "HAPUS" or ((label == "Buka") and "BUKA" or label)
	btn.ZIndex = 47
	local bgTop, bgBot, stCol, txtCol
	if label == "Buka" then
		bgTop, bgBot = Color3.fromRGB(48, 86, 56), Color3.fromRGB(32, 58, 38)
		stCol, txtCol = Color3.fromRGB(78, 126, 86), Color3.fromRGB(224, 240, 224)
	elseif label == "Hapus" then
		bgTop, bgBot = Color3.fromRGB(84, 42, 38), Color3.fromRGB(58, 28, 26)
		stCol, txtCol = Color3.fromRGB(118, 62, 56), Color3.fromRGB(236, 206, 200)
	else
		bgTop, bgBot = Color3.fromRGB(52, 50, 46), Color3.fromRGB(36, 34, 32)
		stCol, txtCol = Color3.fromRGB(76, 72, 66), Color3.fromRGB(232, 226, 212)
	end
	btn.BackgroundColor3 = bgTop; btn.TextColor3 = txtCol
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
	local stB = Instance.new("UIStroke", btn); stB.Color = stCol; stB.Thickness = 1

	btn.MouseButton1Down:Connect(function() btn.BackgroundColor3 = bgBot end)
	btn.MouseButton1Up:Connect(function() btn.BackgroundColor3 = bgTop end)
	btn.MouseLeave:Connect(function() btn.BackgroundColor3 = bgTop end)

	btn.Activated:Connect(function()
		if sedangCekPin then return end
		sndKlikTombol.PlaybackSpeed = 1.15; sndKlikTombol:Play()
		if label == "Hapus" then
			if #pinMasuk > 0 then
				pinMasuk = string.sub(pinMasuk, 1, #pinMasuk - 1)
			end
			statusKP.Text = "MASUKKAN 4 DIGIT PIN"; statusKP.TextColor3 = Color3.fromRGB(152, 142, 118)
			perbaruiLayarPin()
		elseif label == "Buka" then
			if #pinMasuk < 4 then
				statusKP.Text = "BUTUH 4 DIGIT PIN"
				statusKP.TextColor3 = Color3.fromRGB(218, 168, 76)
				return
			end
			sedangCekPin = true
			remoteCerita:FireServer("cek_pin_lantai2", pinMasuk)
		else
			if #pinMasuk < 4 then
				pinMasuk = pinMasuk .. label
				statusKP.Text = "MASUKKAN 4 DIGIT PIN"; statusKP.TextColor3 = Color3.fromRGB(152, 142, 118)
				perbaruiLayarPin()
			end
		end
	end)
end

local btnBacaUlang = Instance.new("TextButton", modalKeypad)
btnBacaUlang.Name = "TombolBacaUlangPin"
btnBacaUlang.AnchorPoint = Vector2.new(0, 1); btnBacaUlang.Position = UDim2.new(0, 18, 1, -16)
btnBacaUlang.Size = UDim2.fromOffset(116, 28); btnBacaUlang.BackgroundColor3 = Color3.fromRGB(128, 106, 66)
btnBacaUlang.BorderSizePixel = 0; btnBacaUlang.Font = Enum.Font.Code; btnBacaUlang.TextSize = 12; btnBacaUlang.TextColor3 = Color3.fromRGB(24, 20, 14)
btnBacaUlang.Text = "LIHAT CATATAN"; btnBacaUlang.Visible = false; btnBacaUlang.ZIndex = 47
Instance.new("UICorner", btnBacaUlang).CornerRadius = UDim.new(0, 4)
btnBacaUlang.Activated:Connect(function()
	remoteCerita:FireServer("baca_ulang_kertas_pin")
end)

local btnTutupKP = Instance.new("TextButton", modalKeypad)
btnTutupKP.Name = "TombolTutupKeypad"
btnTutupKP.AnchorPoint = Vector2.new(1, 1); btnTutupKP.Position = UDim2.new(1, -18, 1, -16)
btnTutupKP.Size = UDim2.fromOffset(96, 28); btnTutupKP.BackgroundColor3 = Color3.fromRGB(40, 38, 36)
btnTutupKP.BorderSizePixel = 0; btnTutupKP.Font = Enum.Font.Code; btnTutupKP.TextSize = 12; btnTutupKP.TextColor3 = Color3.fromRGB(198, 192, 180)
btnTutupKP.Text = "TUTUP"; btnTutupKP.Modal = true; btnTutupKP.ZIndex = 47
Instance.new("UICorner", btnTutupKP).CornerRadius = UDim.new(0, 4)
local stTKP = Instance.new("UIStroke", btnTutupKP); stTKP.Color = Color3.fromRGB(64, 60, 55); stTKP.Thickness = 1
btnTutupKP.Activated:Connect(function()
	modalKeypad.Visible = false
	sedangCekPin = false
end)

game:GetService("UserInputService").InputBegan:Connect(function(inp, gp)
	if gp or not modalKeypad.Visible or sedangCekPin then return end
	if inp.KeyCode == Enum.KeyCode.Backspace and #pinMasuk > 0 then
		sndKlikTombol.PlaybackSpeed = 1.15; sndKlikTombol:Play()
		pinMasuk = string.sub(pinMasuk, 1, #pinMasuk - 1)
		statusKP.Text = "MASUKKAN 4 DIGIT PIN"; statusKP.TextColor3 = Color3.fromRGB(152, 142, 118)
		perbaruiLayarPin()
	end
end)

-- ===== 3. MODAL SURAT DESA DI DALAM KOTAK =====
local modalSuratDesa = Instance.new("Frame", gui)
modalSuratDesa.Name = "ModalSuratDesa"
modalSuratDesa.Visible = false
modalSuratDesa.ZIndex = 55
GayaKertas.terapkan(modalSuratDesa, { stempel = "14 OKT 2019" })

local judulSD = Instance.new("TextLabel", modalSuratDesa)
judulSD.ZIndex = 56
GayaKertas.gayaJudul(judulSD, "SURAT PENJAGA // 14 OKT 2019")

local TextService = game:GetService("TextService")

local scrollSD = Instance.new("ScrollingFrame", modalSuratDesa)
scrollSD.Size = UDim2.new(1, -60, 1, -118); scrollSD.Position = UDim2.fromOffset(30, 56)
scrollSD.BackgroundTransparency = 1; scrollSD.BorderSizePixel = 0; scrollSD.ScrollBarThickness = 6
scrollSD.ScrollBarImageColor3 = Color3.fromRGB(108, 88, 60)
scrollSD.ScrollingDirection = Enum.ScrollingDirection.Y
scrollSD.Active = true
scrollSD.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollSD.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollSD.ZIndex = 56

local laySD = Instance.new("UIListLayout", scrollSD)
laySD.SortOrder = Enum.SortOrder.LayoutOrder
laySD.Padding = UDim.new(0, 11)

local padSD = Instance.new("UIPadding", scrollSD)
padSD.PaddingTop = UDim.new(0, 4)
padSD.PaddingBottom = UDim.new(0, 18)
padSD.PaddingLeft = UDim.new(0, 2)
padSD.PaddingRight = UDim.new(0, 14)

local BAGIAN_SURAT_PENJAGA = {
	{
		subjudul = "ARSIP CATATAN LAPANGAN LENGKAP — MENARA SINYAL KM 20 (14 OKTOBER 2019)",
		isi = "Untuk siapa pun yang berhasil membuka pintu ruang kendali lantai dua ini dan menemukan kotak kayu berisi catatan ini: namaku Hadi, petugas jaga jalur cadangan yang ditugaskan melakukan inspeksi berkala di lintas mati KM 20 sejak awal Agustus 2019. Aku sengaja menuliskan seluruh hasil penelusuranku secara rinci dari awal sejarah kawasan ini hingga catatan teknis menara—bukan sekadar cerita kosong atau takhayul, melainkan karena empat laporan resmi yang kukirim ke kantor wilayah perkeretaapian selalu dikembalikan tanpa tanda tangan dengan alasan tidak masuk akal dan dianggap kelelahan dinas malam.",
	},
	{
		isi = "Jika sampai pagi hari aku tidak lagi berada di Pos KM 20 maupun di bangunan menara ini, anggap saja seluruh dokumen ini adalah bukti tertulis terakhirku. Bacalah pelan-pelan bila masih sempat, atau langsung gulir ke bagian akhir jika keadaan di luar sudah tidak aman. Aku sudah menyusunnya secara kronologis mulai dari riwayat kampung tua yang hilang di balik bukit, rangkaian peristiwa penculikan anak-anak pada akhir 1970-an, laporan-laporan masinis mengenai kereta yang berhenti sendiri di tengah rel, hingga petunjuk teknis untuk menghidupkan kembali sinyal pemancar dan telepon darurat di meja ruangan ini.",
	},
	{
		subjudul = "BAB I — LATAR BELAKANG GEOGRAFIS & SEJARAH KAMPUNG TUA DOLOK SIHOL (1950 – 1968)",
		isi = "Sebagian besar petugas baru yang ditempatkan di lintas menuju Pematang Siantar mengira bahwa kawasan Kilometer 20 sejak dahulu memang berupa hutan belantara kosong yang hanya dilalui satu jalur rel tunggal. Anggapan itu keliru. Berdasarkan peta topografi lama tahun 1956 yang pernah kutemukan di gudang arsip stasiun serta penuturan beberapa orang tua di desa tetangga, sekitar satu setengah kilometer di balik punggung bukit sebelah timur menara sinyal ini pernah berdiri sebuah kampung tua yang cukup ramai bernama Kampung Dolok Sihol.",
	},
	{
		isi = "Kampung Dolok Sihol mulai dibuka pada awal 1950-an oleh sekitar empat puluh hingga lima puluh kepala keluarga yang merantau mencari lahan subur di kaki bukit. Sebagian besar warga hidup dari menyadap karet, mengolah gula aren dari pohon enau di tepi lembah, dan menanam padi ladang. Di tengah kampung dulu terdapat balai papan beratap seng, sebuah surau kecil di dekat pancuran air bukit, serta jalan setapak tanah liat yang menghubungkan ladang mereka ke arah pasar kecamatan.",
	},
	{
		isi = "Di sebelah barat kampung—persis di cekungan lembah tempat jembatan kayu dan lintasan KM 20 sekarang berdiri—terdapat rumpun hutan tua dengan pepohonan beringin, meranti, dan kayu keras berumur ratusan tahun. Sejak generasi pertama kampung itu berdiri, para tetua adat sudah menetapkan aturan tak tertulis bahwa tak seorang pun boleh menebang kayu besar di cekungan lembah itu atau melintas sendirian di sana selepas pukul lima sore. Anak-anak selalu dipanggil pulang jauh sebelum matahari tenggelam di balik bukit.",
	},
	{
		isi = "Alasannya bukan sekadar binatang buas seperti babi hutan atau ular tanah. Warga kampung secara turun-temurun meyakini bahwa lereng barat lembah tersebut merupakan jalur perlintasan sosok jangkung yang mereka sebut Begu Ganjang. Dalam cerita lisan masyarakat setempat, sosok itu digambarkan bertubuh sangat tinggi dan kurus pucat seperti rangka dibalut kain gelap lusuh, berambut panjang kusut yang menutup sebagian pelipis, dengan sepasang lengan kurus yang terjuntai panjang melampaui lututnya.",
	},
	{
		isi = "Menurut penuturan tetua kampung sebelah yang kini sudah berusia delapan puluhan tahun, jauh sebelum Kampung Dolok Sihol ramai, sosok jangkung tersebut konon bukan makhluk liar penghuni hutan biasa. Ia dulunya adalah peliharaan gaib milik seorang tuan tanah kaya di tepi perbukitan yang digunakan untuk menjaga batas kebun dan menakuti pencuri hasil bumi. Malangnya, ketika tuan tanah itu meninggal dunia secara mendadak tanpa meninggalkan pewaris yang bersedia melanjutkan atau memutus ikatan adatnya lewat upacara, makhluk itu terlepas tanpa tuan. Sejak saat itu ia berkeliaran bebas di lembah barat, tetapi masih jarang masuk ke permukiman selama hutan tempat persembunyiannya tidak diganggu.",
	},
	{
		subjudul = "BAB II — PEMBANGUNAN JALUR REL CABANG & PELANGGARAN PANTANGAN (1969 – 1977)",
		isi = "Keseimbangan lama itu hancur pada akhir tahun 1969 ketika proyek pembukaan jalur rel cabang baru mulai masuk membelah hutan menuju arah Pematang Siantar. Demi menghemat biaya pengerukan bukit, pihak pelaksana proyek memutuskan menarik jalur rel lurus melewati cekungan lembah barat—tepat menebas rumpun pohon tua yang selama puluhan tahun dipantangkan oleh warga Kampung Dolok Sihol.",
	},
	{
		isi = "Kepala dusun dan beberapa tetua kampung sempat mendatangi barak pekerja proyek untuk meminta rute digeser sedikit ke sisi utara bukit, atau setidaknya diadakan upacara permisi adat sebelum pohon-pohon besar di dekat aliran sungai ditebang. Namun permintaan itu ditolak mentah-mentah oleh mandor proyek dengan alasan mengejar jadwal penyelesaian. Dalam tiga minggu, belasan pohon tua tumbang, tanah rawa diuruk dengan batu balas, dan fondasi beton untuk pos jaga serta menara sinyal mulai ditanam dalam-dalam ke perut tanah lembah.",
	},
	{
		isi = "Sejak bulan pertama pembabatan hutan, berbagai keanehan mulai menimpa para pekerja proyek. Dua orang kuli rel yang bertugas berjaga malam di dekat tumpukan bantalan kayu mengalami demam tinggi mendadak setelah mengaku melihat seseorang berdiri diam di ujung lintasan yang belum selesai; saat mereka mendekat membawa lentera minyak, tinggi orang itu tampak terus bertambah hingga kepalanya sejajar dengan tajuk pohon karet di samping rel.",
	},
	{
		isi = "Tidak lama berselang, seorang juru ukur lapangan terjatuh ke dasar saluran air saat membangun gorong-gorong beton di bawah menara sinyal. Teman-temannya bersaksi ia tidak terpeleset—melainkan seperti tersentak mundur ketakutan setelah melihat dua tangan kurus panjang menjulur dari mulut terowongan yang gelap. Proyek sempat tertunda hampir empat bulan karena banyak pekerja memilih pulang kampung sebelum kontrak selesai.",
	},
	{
		isi = "Ketika jalur rel akhirnya resmi beroperasi pada pertengahan 1970-an, deru mesin diesel, decit roda baja, dan suara peluit lokomotif setiap malam memecah keheningan lembah. Anehnya, dalam dua tahun sejak rel itu dilalui kereta, pepohonan di kanan-kiri jalur sepanjang hampir satu kilometer mulai mengering satu per satu tanpa sebab penyakit maupun kemarau panjang. Batang-batangnya tetap berdiri kaku berwarna kelabu hangus tanpa daun—oleh penduduk setempat disebut pohon tiwas, yang dipercaya sebagai tanda tanah yang telah tercemar hawa buruk dan tidak lagi cocok dihuni manusia.",
	},
	{
		subjudul = "BAB III — KRONOLOGI TRAGEDI PENCULIKAN ANAK-ANAK KAMPUNG (1978 – 1984)",
		isi = "Apa yang paling ditakuti para tetua kampung akhirnya benar-benar terjadi menjelang akhir tahun 1978. Karena habitatnya di lembah barat sudah dibelah jalur rel dan bising setiap malam, warga percaya sosok jangkung itu mulai bergerak masuk mendekati tepian permukiman Kampung Dolok Sihol. Dan sasaran pertamanya hampir selalu adalah anak-anak kampung yang masih bermain di luar rumah ketika hari mulai gelap.",
	},
	{
		isi = "Peristiwa pertama terjadi pada November 1978 di musim hujan. Seorang bocah laki-laki berusia sembilan tahun—anak seorang penyadap karet—tidak kunjung pulang selepas bermain layangan bersama teman-temannya di padang rumput dekat tanggul rel. Teman-temannya mengaku terakhir melihat bocah itu mengejar layangan putus yang tersangkut di semak dekat jembatan kayu. Warga menyisir seluruh kebun dan pinggir rel membawa obor bambu sampai pukul tiga pagi, tetapi tak menemukan jejak sedikit pun.",
	},
	{
		isi = "Bocah itu baru ditemukan keesokan paginya oleh seorang pencari kayu bakar dalam keadaan duduk termenung di atas dahan pohon tinggi yang berjarak lebih dari enam meter dari permukaan tanah, tepat di tepi saluran air tua menuju menara sinyal. Batang pohon itu licin dan lurus tanpa cabang rendah, sehingga mustahil dipanjat bocah sembilan tahun tanpa tangga. Ketika diturunkan, seluruh tubuhnya dingin seperti es, matanya kosong, dan ia terus mengigau dengan kalimat yang sama: ada orang tinggi sekali berdiri di antara batang pohon memanggil namanya dengan suara pelan, lalu mengangkat tubuhnya seolah tak berbobot sambil memanjang ke atas.",
	},
	{
		isi = "Enam bulan kemudian, pada Mei 1979, dua bocah perempuan yang berjalan pulang dari tempat mengaji melewati jalan setapak di belakang kebun karet mendadak lenyap sebelum sampai di rumah. Lampu minyak yang mereka bawa ditemukan masih menyala redup tergeletak di pinggir parit, sementara sepasang sandal mereka tertata rapi berdampingan di tengah-tengah bantalan besi rel KM 20, seolah sengaja diletakkan di sana sebagai pertanda. Kedua anak itu baru ditemukan dua hari kemudian di semak dekat pos penjaga dalam kondisi demam tinggi, tak sanggup berbicara selama lebih dari tiga minggu, dan sejak saat itu selalu menjerit histeris setiap kali melihat bayangan panjang di dinding rumah.",
	},
	{
		isi = "Memasuki tahun 1980 hingga 1982, suasana Kampung Dolok Sihol berubah total menjadi mencekam. Orang tua tidak lagi mengizinkan anak-anak keluar pekarangan selepas pukul empat sore. Pintu dan jendela papan selalu dipalang sebelum magrib. Meski begitu, teror tidak berhenti. Beberapa warga bersaksi kerap mendengar suara ketukan pelan di papan jendela lantai atas atau atap rumah pada malam hari, padahal tidak ada tangga di luar rumah. Ketika ada yang memberanikan diri mengintip lewat celah kayu, mereka hanya melihat sepasang mata cekung yang menatap balik dari ketinggian setara genteng rumah.",
	},
	{
		isi = "Tragedi yang jauh lebih mengerikan terjadi sepanjang 1981 sampai akhir 1983. Dalam rentang waktu hampir tiga tahun itu, lima anak kampung—berusia antara enam hingga sebelas tahun—diculik dan menghilang tanpa pernah kembali lagi. Satu anak hilang saat menimba air di pancuran belakang rumah ketika ibunya hanya berpaling sebentar ke dapur. Anak lainnya lenyap dari serambi rumah saat hujan deras mengguyur kampung. Pencarian besar-besaran dilakukan hingga melibatkan warga dari dua desa tetangga dan petugas keamanan kecamatan, tetapi tidak satu pun dari kelima anak itu pernah ditemukan hidup maupun mati.",
	},
	{
		isi = "Yang berhasil ditemukan warga dari kelima bocah yang hilang itu hanyalah potongan benda-benda kecil yang selalu mengarah ke titik yang sama: sebuah gasing kayu tersangkut di kawat pagar jalur servis menara, ikat rambut kain terikat di tiang lampu tikungan rel, serta sobekan baju lusuh yang tersangkut di jeruji besi mulut gorong-gorong saluran bawah tanah di samping Menara Sinyal KM 20. Sejak penemuan sobekan baju di mulut gorong-gorong itu, warga mulai yakin bahwa sosok jangkung tersebut menyeret korbannya ke arah bangunan bawah tanah menara dan terowongan gelap di bawah rel.",
	},
	{
		isi = "Puncak dari seluruh malapetaka terjadi pada Februari 1984 ketika anak bungsu kepala dusun sendiri dilaporkan hilang menjelang magrib. Dikuasai amarah dan keputusasaan, delapan orang lelaki dewasa dari kampung membawa parang, tombak kayu, dan obor untuk menyisir hutan berkabut menuju arah jalur rel dan menara sinyal malam itu juga. Sekitar pukul sepuluh malam, warga yang menunggu di kampung mendengar teriakan panjang bergema dari arah lembah, disusul keheningan pekat yang terasa tidak wajar karena bahkan suara jangkrik pun mendadak mati total.",
	},
	{
		isi = "Menjelang subuh, lima orang dari rombongan pencari itu berlari pulang dalam keadaan luka-luka dan hampir kehilangan akal sehat. Tiga orang lainnya—termasuk paman dari bocah yang hilang—ditemukan tewas di pinggir jalur rel tak jauh dari Pos KM 20. Kondisi ketiganya membuat seluruh kampung membeku ketakutan: tidak ada bekas gigitan binatang buas atau luka senjata tajam, melainkan tulang leher mereka remuk tertarik paksa ke atas dengan wajah kaku mendongak ke langit dan mata terbelalak penuh kengerian.",
	},
	{
		isi = "Peristiwa subuh berdarah itu menjadi lonceng kematian bagi Kampung Dolok Sihol. Dalam kurun waktu kurang dari empat bulan sejak kejadian tersebut, tidak ada lagi satu pun keluarga yang sanggup bertahan tinggal di sana. Satu per satu warga mengemasi barang seadanya di siang bolong dan pindah jauh meninggalkan lembah. Pada pertengahan 1984, kampung itu resmi kosong tak berpenghuni. Rumah-rumah papan dibiarkan terbuka begitu saja, kebun karet berubah menjadi semak belukar, dan nama Kampung Dolok Sihol perlahan dihapus dari peta administrasi baru.",
	},
	{
		subjudul = "BAB IV — KONON KERETA BERHENTI SENDIRI & SOSOK DI TENGAH REL (1985 – 2010)",
		isi = "Orang-orang luar mengira setelah kampung di balik bukit itu kosong, segala gangguan di KM 20 akan ikut mereda. Kenyataannya justru sebaliknya. Tanpa lagi ada kampung dan anak-anak di balik bukit, gangguan berpindah sepenuhnya ke jalur kereta api yang melintasi lembah KM 20. Aku berkesempatan membaca salinan bundel laporan gangguan perjalanan lama dari tahun 1985 sampai 2010 yang tersimpan di lemari arsip stasiun sebelum dipindahkan ke gudang. Apa yang tertulis di sana membuatku merinding.",
	},
	{
		isi = "Selama lebih dari dua dekade, puluhan masinis dan asisten masinis yang membawa jadwal kereta malam terakhir melaporkan kejadian yang polanya nyaris identik. Setiap kali rangkaian kereta melintas mendekati tikungan KM 20 selepas pukul sebelas malam saat kabut lembah turun rapat, jarum penunjuk tekanan dan daya lokomotif mendadak bergetar tidak stabil, lampu di dalam gerbong penumpang berkedip-kedip redup, lalu kecepatan kereta melambat sendiri hingga akhirnya berhenti total di tengah-tengah rel tanpa ada perintah pengereman dari ruang masinis.",
	},
	{
		isi = "Lebih mengerikan lagi adalah pengakuan pribadi beberapa masinis senior yang hanya berani diceritakan di luar catatan resmi karena takut dianggap gila. Setidaknya tujuh masinis berbeda mengaku pernah menginjak rem darurat di lintasan KM 20 bukan karena mesin mati, melainkan karena di ujung sorot lampu depan lokomotif mereka melihat dengan sangat jelas sosok manusia luar biasa tinggi berdiri tegak dan diam persis di tengah-tengah rel. Klakson panjang dibunyikan berkali-kali, tetapi sosok itu sama sekali tidak menyingkir—justru menoleh perlahan ke arah kabin masinis dengan kepala miring. Begitu lokomotif berhenti sempurna dan lampu sorot berkedip sekali, sosok di tengah rel itu lenyap ditelan gelap.",
	},
	{
		isi = "Dalam beberapa kasus yang lebih ganjil pada tahun 1994, 2001, dan 2007, kondektur melaporkan bahwa sambungan kopling gerbong paling belakang terlepas dengan sendirinya tepat saat kereta melambat di KM 20. Saat teknisi memeriksa di bengkel besar keesokan harinya, tidak ditemukan pin pengunci yang patah atau aus—seolah ada tangan yang membuka tuas pengait gerbong dari luar saat kereta masih melaju pelan. Gerbong yang terlepas itu tertinggal sendirian di tengah hutan KM 20 sementara bagian depan rangkaian terus melaju masuk ke kabut.",
	},
	{
		isi = "Warga desa baru di seberang bukit yang jaraknya sekitar lima kilometer dari jalur rel juga menyimpan cerita rakyat yang tidak kalah ganjil. Mereka mengatakan bahwa pada malam-malam berkabut tertentu—ketika jadwal resmi stasiun jelas-jelas kosong dan tidak ada kereta yang melintas—suara gesekan roda besi yang melambat sering terdengar jelas dari arah lembah KM 20, diikuti bunyi peluit panjang yang terputus di tengah jalan. Konon, ada kereta yang memang suka berhenti sendiri di tengah rel KM 20 di malam hari, berdiri diam berjam-jam di tengah kabut sebelum akhirnya menghilang tanpa jejak begitu menjelang pagi.",
	},
	{
		isi = "Dari catatan orang hilang yang pernah kucocokkan dengan kliping koran lama daerah, sedikitnya empat penumpang perjalanan malam dalam dua puluh tahun terakhir dilaporkan turun dari gerbong yang berhenti darurat di sekitar KM 20 karena mengira sudah dekat peron atau berniat mencari bantuan ke pos jaga. Mereka tidak pernah kembali ke stasiun tujuan. Menurut cerita dua saksi yang berhasil selamat pada tahun 2004, begitu seseorang berjalan melewati tiang lampu pertama di tikungan jalur rel, jalan di depan terasa berputar-putar kembali ke tiang yang sama berulang kali, seakan hutan itu sengaja menggiring mangsanya masuk ke Pos KM 20 atau mendekati Menara Sinyal.",
	},
	{
		subjudul = "BAB V — RIWAYAT PENJAGA POS KM 20 & PENONAKTIFAN MENARA SINYAL (2011 – 2018)",
		isi = "Untuk menjaga keamanan jalur rawan tersebut, pihak jawatan kereta sebenarnya masih menempatkan penjaga bergiliran di Pos KM 20 dan Menara Sinyal hingga tahun 2015. Namun dari buku mutasi pegawai, tidak ada satu pun penjaga yang bertahan lebih dari enam bulan di pos ini. Penjaga pertama pada 2011 mengajukan pengunduran diri mendadak setelah mengaku melihat seseorang mengintip diam-diam dari balik kaca jendela pos setiap kali ia hendak memejamkan mata di dipan lipat.",
	},
	{
		isi = "Penjaga kedua pada 2013 melaporkan fenomena aneh pada jam dinding dan jadwal pengecekan pagi. Meski sudah diganti baterai baru berkali-kali, jarum jam di pos sering berhenti atau melompat mundur ke angka 05.30, sementara langit di luar jendela tetap gelap pekat meski arloji tangannya sudah menunjukkan pukul setengah enam sore. Ia juga mengaku berkali-kali terbangun dalam keadaan tubuh kaku seperti ditindih beban berat, sembari mendengar cahaya dan deru kereta melintas di depan pos padahal rel di luar kosong melompong.",
	},
	{
		isi = "Penjaga ketiga yang bertugas di Menara Sinyal pada akhir 2015 suatu pagi ditemukan linglung duduk di sudut ruang kendali lantai dua dengan pintu terkunci dari dalam. Ia bersikeras bahwa semalam ia mendengar langkah kaki menyeret naik dari selokan bawah tanah, lalu ada dua petugas yang datang mengetuk pintu bawah—namun ketika ia mengintip dari jendela atas, sosok yang berdiri di belakang mereka bukan manusia. Setelah kejadian itu, pada awal 2016 Menara Sinyal KM 20 resmi dinonaktifkan secara diam-diam. Seluruh aliran listrik bawah tanah diputus, keenam generator dimatikan, dan menara dibiarkan kosong terkunci.",
	},
	{
		subjudul = "BAB VI — CATATAN HARIAN PENYELIDIKANKU SEBELUM TERJEBAK (11 – 14 OKTOBER 2019)",
		isi = "11 Oktober 2019 — Hari ketiga tugas inspeksiku di KM 20. Aku memeriksa papan jadwal lama di Pos KM 20 dan mengecek tiang-tiang kabel telepon menuju Stasiun Pematang Siantar. Kondisi kabel tampak utuh, tetapi setiap kali kuangkat gagang telepon pos selepas pukul sepuluh malam, hanya terdengar desis statis berat seperti napas panjang dari ujung sambungan.",
	},
	{
		isi = "12 Oktober 2019 — Sekitar pukul 23.40 malam, aku melihat sorot cahaya samar melintas di luar jendela pos disertai suara gemuruh roda besi. Aku keluar membawa senter ke arah lintasan. Benar saja, ada satu gerbong penumpang tua berhenti diam di tengah rel depan pos tanpa lokomotif. Lampunya redup kekuningan, pintunya setengah terbuka, tetapi di dalamnya tidak ada satu pun penumpang. Hanya sebungkus biskuit setengah dimakan tergeletak di lantai dekat kursi. Aku tidak berani masuk terlalu lama dan segera kembali ke pos mengunci pintu.",
	},
	{
		isi = "13 Oktober 2019 — Begitu fajar menyingsing dan aku keluar mengecek lintasan, gerbong itu sudah lenyap total dari atas rel. Rel benar-benar kosong, hanya tersisa bungkus biskuit yang terjatuh di atas batu balas. Aku langsung berjalan menyusuri jalur hingga mendapat sinyal lemah untuk menghubungi kantor pusat Pematang Siantar. Petugas jaga kantor pusat bersumpah bahwa semalam tidak ada satu pun jadwal rangkaian di lintas KM 20 dan tidak pernah ada lokomotif penarik yang dikirim ke sini. Saat itulah aku sadar catatan masinis tahun 1985–2010 bukan bualan.",
	},
	{
		isi = "14 Oktober 2019 (Dini Hari) — Aku memutuskan mengecek Menara Sinyal KM 20 untuk mencari arsip teknis lama serta mengecek apakah telepon darurat cadangan di ruang kendali lantai dua masih bisa dipakai. Saat aku berdiri di dekat fondasi menara, terdengar jelas bunyi sambungan besi gerbong beradu bergema dari arah gorong-gorong bawah tanah—seolah sesuatu menyimpan atau menyeret sisa-sisa dari rel ke bawah sana. Tak lama kemudian, saluran telepon di pos benar-benar mati terputus. Aku mendaki ke lantai dua, mengunci pintu ruang kendali dengan PIN seragamku, dan menuliskan catatan panjang ini sambil menunggu kesempatan turun memperbaiki daya menara.",
	},
	{
		subjudul = "BAB VII — POLA KEMUNCULAN SOSOK & PERINGATAN BERTAHAN HIDUP",
		isi = "Dari seluruh kesaksian lama serta apa yang kulihat sendiri selama tiga malam terakhir di KM 20, ada beberapa pola yang harus diingat siapa pun yang terpaksa bertahan hidup di sini. Sosok Begu Ganjang sangat peka terhadap suara gaduh dan getaran langkah yang berlari kencang di lorong tertutup. Bila ia sedang berpatroli di koridor bawah tanah dan kau terlalu dekat di depan pandangannya, ia akan langsung menyadari keberadaanmu dan mengejar jauh lebih cepat daripada langkah jalannya yang biasa.",
	},
	{
		isi = "Di dalam aula bawah tanah maupun lorong labirin generator terdapat beberapa lemari besi dan ceruk persembunyian sempit. Jika terdengar langkah berat, napas serak, atau detak jantungmu mulai terasa keras, segera masuk ke tempat persembunyian sebelum ia melihatmu masuk. Jangan pernah terpaku diam menatapnya di ruang terbuka, karena konon siapa pun yang terlalu lama menatap wajahnya akan kehilangan tenaga untuk berlari. Ingat juga bahwa setelah keenam generator menyala penuh dan arus listrik bawah tanah pulih, gangguan cahayanya cenderung memaksa sosok itu mundur sementara—tetapi jangan pernah lengah saat mengambil komponen terakhir di bengkel, karena lorong bisa runtuh dan ia akan mengejar hingga ujung saluran naik.",
	},
	{
		subjudul = "BAB VIII — ARSITEKTUR BAWAH TANAH & CARA MEMPERBAIKI SINYAL TELEPON DARURAT",
		isi = "Sekarang masuk ke bagian terpenting agar siapa pun yang terjebak di KM 20 bisa memanggil bantuan resmi. Karena kabel telepon darat di Pos KM 20 sudah terputus, satu-satunya alat komunikasi yang tersisa adalah telepon darurat cadangan yang berada di atas meja ruang kendali lantai dua ini. Telepon tersebut tidak memakai kabel tiang biasa, melainkan terhubung langsung ke antena pemancar radio di puncak menara sinyal.",
	},
	{
		isi = "Saat ini telepon darurat di meja belum memiliki nada sambung karena dua kerusakan utama: pertama, seluruh aliran listrik bawah tanah menara mati karena keenam generator cadangan di sektor labirin sudah lama dimatikan; kedua, modul relai pada panel pemancar di puncak menara sudah hangus terbakar sehingga sinyal radio tidak bisa dipancarkan menuju pos pengatur Stasiun Pematang Siantar.",
	},
	{
		isi = "Untuk memperbaiki semuanya, ikuti langkah berikut secara berurutan:\n1. Ambil kunci gembok besi yang sudah kusimpan di dalam kotak kayu ini bersama surat ini.\n2. Turun ke halaman samping Menara Sinyal, cari tutup saluran besi gorong-gorong yang tergembok, lalu buka gemboknya menggunakan kunci tersebut untuk turun masuk ke selokan ruang bawah tanah.",
	},
	{
		isi = "3. Susuri terowongan selokan air (hati-hati dengan arus air deras di bagian ujung selokan; larilah melawan arus bila terseret) sampai menembus Aula Penyimpanan bawah tanah. Periksa laci-laci meja di aula untuk mencari kunci gudang alat bila jalur menuju pintu besi masih terkunci, lalu masuk ke Ruang Pengawas untuk mengambil Denah Labirin Bawah Tanah.\n4. Denah tersebut menandai posisi keenam generator (simbol petir) dan ruang Bengkel B-03 di dalam labirin bawah tanah. Hidupkan seluruh enam generator satu per satu agar pasokan listrik menara pulih.",
	},
	{
		isi = "5. Begitu keenam generator aktif, kunci elektrik Bengkel B-03 akan terbuka otomatis. Masuk ke Bengkel B-03 dan ambil Modul Relai cadangan yang kusimpan di sana bersama catatan pemeriksaanku. Segera keluar kembali ke menara begitu modul sudah di tangan.\n6. Dari lantai dua menara, keluar lewat pintu tangga belakang dan panjat menuju Puncak Menara. Pasang Modul Relai pada panel pemancar, lalu aktifkan pemancarnya hingga lampu indikator berubah menyala hijau.",
	},
	{
		isi = "7. Setelah sinyal pemancar puncak menara kembali hijau, turun kembali ke ruang kendali lantai dua. Angkat gagang telepon darurat di meja dan masukkan kode sambungan darurat kereta (0417) yang tercatat pada kertas kode darurat dari gerbong untuk menghubungi pos pengatur Stasiun Pematang Siantar.",
	},
	{
		subjudul = "LAMPIRAN — RINGKASAN ARSIP SAKSI & PESAN TERAKHIR",
		isi = "Daftar rujukan arsip lapangan yang sempat kusimpan sebelum listrik padam: (1) Buku Peta Topografi Lintas Cabang Pematang Siantar 1956, Lembar KM 18–KM 24; (2) Catatan Laporan Gangguan Lokomotif Malam 1985–2010, Kotak Arsip D-4; (3) Wawancara lisan Pak T. (79 th, mantan warga Kampung Dolok Sihol) dan Ibu R. (72 th, desa seberang lembah) pada September 2019; (4) Buku Mutasi Penjaga Pos KM 20 periode 2011–2016.",
	},
	{
		isi = "Jika kau sudah membaca sampai baris terakhir ini, berarti kau benar-benar teliti—atau mungkin terlalu berani berlama-lama di ruangan gelap ini. Jangan tunda lagi. Suara di bawah tanah terdengar makin dekat setiap jam berganti. Ambil kuncinya, perbaiki sinyalnya, panggil bantuan, dan jangan pernah sekali pun keluar dari menara sebelum petugas resmi benar-benar tiba di depan pintu.\n\n— Hadi, Penjaga Jalur Cadangan KM 20\nTertulis di Ruang Kendali Lantai 2, 14 Oktober 2019, pukul 02.15 WIB.",
	},
}

for idx, bag in ipairs(BAGIAN_SURAT_PENJAGA) do
	if bag.subjudul then
		local lblSub = Instance.new("TextLabel", scrollSD)
		lblSub.Name = "Subjudul_" .. idx
		lblSub.LayoutOrder = idx * 2 - 1
		lblSub.Size = UDim2.new(1, 0, 0, 0)
		lblSub.AutomaticSize = Enum.AutomaticSize.Y
		lblSub.BackgroundTransparency = 1
		lblSub.Font = GayaKertas.FONT_JADUL_TEBAL or Enum.Font.Antique
		lblSub.TextSize = 15
		lblSub.TextWrapped = true
		lblSub.TextXAlignment = Enum.TextXAlignment.Left
		lblSub.TextYAlignment = Enum.TextYAlignment.Top
		lblSub.TextColor3 = Color3.fromRGB(102, 34, 24)
		lblSub.Text = bag.subjudul
		lblSub.ZIndex = 56
	end
	local lblPar = Instance.new("TextLabel", scrollSD)
	lblPar.Name = "Paragraf_" .. idx
	lblPar.LayoutOrder = idx * 2
	lblPar.Size = UDim2.new(1, 0, 0, 0)
	lblPar.AutomaticSize = Enum.AutomaticSize.Y
	lblPar.BackgroundTransparency = 1
	lblPar.Font = GayaKertas.FONT_JADUL
	lblPar.TextSize = 16
	lblPar.TextWrapped = true
	lblPar.TextXAlignment = Enum.TextXAlignment.Left
	lblPar.TextYAlignment = Enum.TextYAlignment.Top
	lblPar.TextColor3 = GayaKertas.WARNA_TINTA_ISI
	lblPar.Text = bag.isi
	lblPar.ZIndex = 56
end

local sudahSampaiBarisTerakhir = true

local btnTutupSD = Instance.new("TextButton", modalSuratDesa)
btnTutupSD.Name = "TombolTutupSuratDesa"
btnTutupSD.Modal = true; btnTutupSD.ZIndex = 57
GayaKertas.gayaTombolTutup(btnTutupSD, "TUTUP")
btnTutupSD.Size = UDim2.fromOffset(158, 30)

local function perbaruiStatusTutupSuratDesa()
	btnTutupSD.Text = "TUTUP"
	btnTutupSD.BackgroundColor3 = Color3.fromRGB(54, 40, 28)
end

local function hitungTinggiCanvasSuratDesa()
	perbaruiStatusTutupSuratDesa()
end

scrollSD:GetPropertyChangedSignal("AbsoluteSize"):Connect(hitungTinggiCanvasSuratDesa)
scrollSD:GetPropertyChangedSignal("CanvasPosition"):Connect(perbaruiStatusTutupSuratDesa)

btnTutupSD.Activated:Connect(function()
	modalSuratDesa.Visible = false
	remoteCerita:FireServer("tutup_surat_desa")
end)

-- ===== 4. MODAL BUKU JAGA MENARA =====
local modalBukuJaga = Instance.new("Frame", gui)
modalBukuJaga.Name = "ModalBukuJagaMenara"
modalBukuJaga.Visible = false
modalBukuJaga.ZIndex = 58
GayaKertas.terapkan(modalBukuJaga, { stempel = "BUKU JAGA // KM 20" })

local judulBJ = Instance.new("TextLabel", modalBukuJaga)
judulBJ.ZIndex = 59
GayaKertas.gayaJudul(judulBJ, "BUKU JAGA KM 20 // 14 OKT 2019")

local scrollBJ = Instance.new("ScrollingFrame", modalBukuJaga)
scrollBJ.Size = UDim2.new(1, -64, 1, -118); scrollBJ.Position = UDim2.fromOffset(32, 56)
scrollBJ.BackgroundTransparency = 1; scrollBJ.BorderSizePixel = 0; scrollBJ.ScrollBarThickness = 5
scrollBJ.ScrollBarImageColor3 = Color3.fromRGB(108, 88, 60)
scrollBJ.ScrollingDirection = Enum.ScrollingDirection.Y
scrollBJ.Active = true
scrollBJ.CanvasSize = UDim2.new(0, 0, 0, 360); scrollBJ.ZIndex = 59

local isiBJ = Instance.new("TextLabel", scrollBJ)
isiBJ.Name = "IsiBukuJaga"
isiBJ.Size = UDim2.new(1, -14, 0, 140); isiBJ.Position = UDim2.fromOffset(2, 2)
isiBJ.BackgroundTransparency = 1; isiBJ.Font = GayaKertas.FONT_JADUL; isiBJ.TextSize = 17
isiBJ.TextWrapped = true; isiBJ.TextXAlignment = Enum.TextXAlignment.Left; isiBJ.TextYAlignment = Enum.TextYAlignment.Top
isiBJ.TextColor3 = GayaKertas.WARNA_TINTA_ISI; isiBJ.ZIndex = 59
isiBJ.Text = [[05.30 - Satu gerbong belakang ditemukan berhenti di KM 20. Kosong saat diperiksa.
17.30 - Rel sudah kosong. Stasiun mengonfirmasi tidak ada rangkaian yang dikirim untuk menjemput gerbong.
19.10 - Suara roda dan benturan sambungan terdengar dari bawah menara, padahal tidak ada rangkaian di rel atas. Saya tinggalkan surat di kotak kayu sebelum turun memeriksa.]]

local kotakPengganti = Instance.new("Frame", scrollBJ)
kotakPengganti.Name = "CatatanPetugasPengganti"
kotakPengganti.Position = UDim2.fromOffset(2, 160)
kotakPengganti.Size = UDim2.new(1, -14, 0, 120)
kotakPengganti.BackgroundColor3 = Color3.fromRGB(204, 188, 154)
kotakPengganti.BorderSizePixel = 0
kotakPengganti.Visible = false
kotakPengganti.ZIndex = 59
Instance.new("UICorner", kotakPengganti).CornerRadius = UDim.new(0, 2)

local aksenKiri = Instance.new("Frame", kotakPengganti)
aksenKiri.Size = UDim2.new(0, 3, 1, 0)
aksenKiri.BackgroundColor3 = Color3.fromRGB(124, 46, 36)
aksenKiri.BorderSizePixel = 0
aksenKiri.ZIndex = 60

local judulPengganti = Instance.new("TextLabel", kotakPengganti)
judulPengganti.Size = UDim2.new(1, -18, 0, 20); judulPengganti.Position = UDim2.fromOffset(10, 6)
judulPengganti.BackgroundTransparency = 1; judulPengganti.Font = GayaKertas.FONT_JADUL; judulPengganti.TextSize = 16
judulPengganti.TextXAlignment = Enum.TextXAlignment.Left; judulPengganti.TextColor3 = Color3.fromRGB(118, 42, 32)
judulPengganti.Text = "15 OKT 2019 // CATATAN PENGGANTI"; judulPengganti.ZIndex = 60

local isiPengganti = Instance.new("TextLabel", kotakPengganti)
isiPengganti.Name = "IsiCatatanPengganti"
isiPengganti.Size = UDim2.new(1, -18, 0, 80); isiPengganti.Position = UDim2.fromOffset(10, 28)
isiPengganti.BackgroundTransparency = 1; isiPengganti.Font = GayaKertas.FONT_JADUL; isiPengganti.TextSize = 16
isiPengganti.TextWrapped = true; isiPengganti.TextXAlignment = Enum.TextXAlignment.Left; isiPengganti.TextYAlignment = Enum.TextYAlignment.Top
isiPengganti.TextColor3 = Color3.fromRGB(40, 30, 22); isiPengganti.ZIndex = 60
isiPengganti.Text = "Penjaga giliran malam tidak pernah kembali setelah turun memeriksa ruang bawah menara. Seragam dan topi dinasnya sudah disimpan di lemari lantai bawah."

local btnTutupBJ = Instance.new("TextButton", modalBukuJaga)
btnTutupBJ.Name = "TombolTutupBukuJaga"
btnTutupBJ.Modal = true; btnTutupBJ.ZIndex = 60
GayaKertas.gayaTombolTutup(btnTutupBJ, "TUTUP")

local function hitungTinggiBukuJaga()
	local w = math.max(220, scrollBJ.AbsoluteSize.X - 18)
	local sz1 = TextService:GetTextSize(isiBJ.Text, isiBJ.TextSize, isiBJ.Font, Vector2.new(w, 10000))
	local h1 = sz1.Y + 12
	isiBJ.Size = UDim2.new(1, -14, 0, h1)

	local w2 = math.max(200, w - 18)
	local sz2 = TextService:GetTextSize(isiPengganti.Text, isiPengganti.TextSize, isiPengganti.Font, Vector2.new(w2, 10000))
	local h2 = sz2.Y + 38
	isiPengganti.Size = UDim2.new(1, -18, 0, sz2.Y + 6)
	kotakPengganti.Position = UDim2.fromOffset(2, h1 + 14)
	kotakPengganti.Size = UDim2.new(1, -14, 0, h2)

	scrollBJ.CanvasSize = UDim2.new(0, 0, 0, h1 + 24)
end
scrollBJ:GetPropertyChangedSignal("AbsoluteSize"):Connect(hitungTinggiBukuJaga)

btnTutupBJ.Activated:Connect(function()
	modalBukuJaga.Visible = false
	remoteCerita:FireServer("tutup_buku_jaga")
end)

-- ===== 5. MODAL SURAT IDENTITAS PETUGAS (LANTAI DASAR DEKAT SERAGAM) =====
local modalSuratIdentitas = Instance.new("Frame", gui)
modalSuratIdentitas.Name = "ModalSuratIdentitas"
modalSuratIdentitas.Visible = false
modalSuratIdentitas.ZIndex = 58
GayaKertas.terapkan(modalSuratIdentitas, { stempel = "15 OKT 2019" })

local judulSI = Instance.new("TextLabel", modalSuratIdentitas)
judulSI.Name = "JudulSuratIdentitas"
judulSI.ZIndex = 59
GayaKertas.gayaJudul(judulSI, "CATATAN PENGGANTI // 15 OKT 2019")

local scrollSI = Instance.new("ScrollingFrame", modalSuratIdentitas)
scrollSI.Size = UDim2.new(1, -64, 1, -118); scrollSI.Position = UDim2.fromOffset(32, 56)
scrollSI.BackgroundTransparency = 1; scrollSI.BorderSizePixel = 0; scrollSI.ScrollBarThickness = 5
scrollSI.ScrollBarImageColor3 = Color3.fromRGB(108, 88, 60)
scrollSI.ScrollingDirection = Enum.ScrollingDirection.Y; scrollSI.Active = true
scrollSI.CanvasSize = UDim2.new(0, 0, 0, 180); scrollSI.ZIndex = 59

local isiSI = Instance.new("TextLabel", scrollSI)
isiSI.Name = "IsiSuratIdentitas"
isiSI.Size = UDim2.new(1, -12, 0, 160); isiSI.Position = UDim2.fromOffset(2, 2)
isiSI.BackgroundTransparency = 1; isiSI.Font = GayaKertas.FONT_JADUL; isiSI.TextSize = 17
isiSI.TextWrapped = true; isiSI.TextXAlignment = Enum.TextXAlignment.Left; isiSI.TextYAlignment = Enum.TextYAlignment.Top
isiSI.TextColor3 = GayaKertas.WARNA_TINTA_ISI; isiSI.ZIndex = 59
isiSI.Text = [[Petugas jaga Pos KM 20 yang turun untuk menyelidiki kejadian malam itu ditemukan meninggal keesokan paginya. Seragam dinas dan topinya saya simpan di lemari lantai dasar menara. Lambang kuningan di topinya sudah miring sejak sebelum kejadian.]]

local function hitungTinggiSuratIdentitas()
	local w = math.max(220, scrollSI.AbsoluteSize.X - 16)
	local sz = TextService:GetTextSize(isiSI.Text, isiSI.TextSize, isiSI.Font, Vector2.new(w, 10000))
	isiSI.Size = UDim2.new(1, -12, 0, sz.Y + 10)
	scrollSI.CanvasSize = UDim2.new(0, 0, 0, sz.Y + 18)
end
scrollSI:GetPropertyChangedSignal("AbsoluteSize"):Connect(hitungTinggiSuratIdentitas)

local btnTutupSI = Instance.new("TextButton", modalSuratIdentitas)
btnTutupSI.Name = "TombolTutupSuratIdentitas"
btnTutupSI.Modal = true; btnTutupSI.ZIndex = 60
GayaKertas.gayaTombolTutup(btnTutupSI, "TUTUP")
btnTutupSI.Activated:Connect(function()
	modalSuratIdentitas.Visible = false
	remoteCerita:FireServer("tutup_surat_identitas")
end)

-- ===== 5B. MODAL TELEPON DARURAT LANTAI 2 (INTERKOM REL KERETA INDUSTRIAL) =====
local modalTeleponMenara = Instance.new("Frame", gui)
modalTeleponMenara.Name = "ModalTeleponMenara"
modalTeleponMenara.AnchorPoint = Vector2.new(0.5, 0.5)
modalTeleponMenara.Position = UDim2.fromScale(0.5, 0.5)
modalTeleponMenara.Size = UDim2.fromOffset(296, 388)
modalTeleponMenara.BackgroundColor3 = Color3.fromRGB(38, 36, 33)
modalTeleponMenara.BorderSizePixel = 0
modalTeleponMenara.Visible = false
modalTeleponMenara.ZIndex = 62
Instance.new("UICorner", modalTeleponMenara).CornerRadius = UDim.new(0, 6)
local gradTel = Instance.new("UIGradient", modalTeleponMenara)
gradTel.Rotation = 90
gradTel.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(188, 184, 178))
local stTelM = Instance.new("UIStroke", modalTeleponMenara)
stTelM.Color = Color3.fromRGB(82, 77, 70); stTelM.Thickness = 1.5
tambahSekrupSudut(modalTeleponMenara, 63)

-- Panel plat besi bagian dalam (recessed faceplate)
local platDalamTel = Instance.new("Frame", modalTeleponMenara)
platDalamTel.AnchorPoint = Vector2.new(0.5, 0.5)
platDalamTel.Position = UDim2.fromScale(0.5, 0.5)
platDalamTel.Size = UDim2.new(1, -18, 1, -18)
platDalamTel.BackgroundColor3 = Color3.fromRGB(24, 23, 21)
platDalamTel.BorderSizePixel = 0
platDalamTel.ZIndex = 62
Instance.new("UICorner", platDalamTel).CornerRadius = UDim.new(0, 4)
local stPlatTel = Instance.new("UIStroke", platDalamTel)
stPlatTel.Color = Color3.fromRGB(54, 50, 45); stPlatTel.Thickness = 1

-- Header perangkat: kisi-kisi speaker kiri + pelat nama + LED indikator + tombol silang kanan
local headerTel = Instance.new("Frame", modalTeleponMenara)
headerTel.Position = UDim2.fromOffset(18, 15)
headerTel.Size = UDim2.new(1, -36, 0, 32)
headerTel.BackgroundTransparency = 1
headerTel.ZIndex = 63

for iS = 0, 3 do
	local slit = Instance.new("Frame", headerTel)
	slit.Position = UDim2.fromOffset(2, 4 + iS * 6)
	slit.Size = UDim2.fromOffset(24, 2)
	slit.BackgroundColor3 = Color3.fromRGB(10, 9, 9)
	slit.BorderSizePixel = 0
	slit.ZIndex = 64
	local stSlit = Instance.new("UIStroke", slit)
	stSlit.Color = Color3.fromRGB(52, 49, 44); stSlit.Thickness = 0.6
end

local judulTelM = Instance.new("TextLabel", headerTel)
judulTelM.Position = UDim2.fromOffset(34, 1)
judulTelM.Size = UDim2.new(1, -88, 0, 15)
judulTelM.BackgroundTransparency = 1
judulTelM.Font = Enum.Font.Code; judulTelM.TextSize = 13
judulTelM.TextXAlignment = Enum.TextXAlignment.Left
judulTelM.TextColor3 = Color3.fromRGB(224, 214, 194)
judulTelM.Text = "INTERKOM DARURAT"
judulTelM.ZIndex = 64

local subPlatTel = Instance.new("TextLabel", headerTel)
subPlatTel.Position = UDim2.fromOffset(34, 16)
subPlatTel.Size = UDim2.new(1, -88, 0, 13)
subPlatTel.BackgroundTransparency = 1
subPlatTel.Font = Enum.Font.Code; subPlatTel.TextSize = 10
subPlatTel.TextXAlignment = Enum.TextXAlignment.Left
subPlatTel.TextColor3 = Color3.fromRGB(132, 124, 110)
subPlatTel.Text = "MENARA KM 20 // LT.2"
subPlatTel.ZIndex = 64

local ledTelBg = Instance.new("Frame", headerTel)
ledTelBg.AnchorPoint = Vector2.new(1, 0.5)
ledTelBg.Position = UDim2.new(1, -32, 0.5, 0)
ledTelBg.Size = UDim2.fromOffset(12, 12)
ledTelBg.BackgroundColor3 = Color3.fromRGB(12, 11, 10)
ledTelBg.BorderSizePixel = 0; ledTelBg.ZIndex = 64
Instance.new("UICorner", ledTelBg).CornerRadius = UDim.new(1, 0)
local stLedBg = Instance.new("UIStroke", ledTelBg); stLedBg.Color = Color3.fromRGB(72, 68, 60); stLedBg.Thickness = 1

local ledTelDot = Instance.new("Frame", ledTelBg)
ledTelDot.AnchorPoint = Vector2.new(0.5, 0.5)
ledTelDot.Position = UDim2.fromScale(0.5, 0.5)
ledTelDot.Size = UDim2.fromOffset(7, 7)
ledTelDot.BackgroundColor3 = Color3.fromRGB(98, 188, 120)
ledTelDot.BorderSizePixel = 0; ledTelDot.ZIndex = 65
Instance.new("UICorner", ledTelDot).CornerRadius = UDim.new(1, 0)

local btnSilangTel = Instance.new("TextButton", headerTel)
btnSilangTel.Name = "TombolSilangTelepon"
btnSilangTel.AnchorPoint = Vector2.new(1, 0.5)
btnSilangTel.Position = UDim2.new(1, 0, 0.5, 0)
btnSilangTel.Size = UDim2.fromOffset(24, 24)
btnSilangTel.BackgroundColor3 = Color3.fromRGB(46, 43, 40)
btnSilangTel.BorderSizePixel = 0; btnSilangTel.AutoButtonColor = false
btnSilangTel.Font = Enum.Font.Code; btnSilangTel.TextSize = 14
btnSilangTel.TextColor3 = Color3.fromRGB(204, 196, 184)
btnSilangTel.Text = "X"; btnSilangTel.Modal = true; btnSilangTel.ZIndex = 65
Instance.new("UICorner", btnSilangTel).CornerRadius = UDim.new(0, 4)
local stSilang = Instance.new("UIStroke", btnSilangTel); stSilang.Color = Color3.fromRGB(74, 69, 62); stSilang.Thickness = 1

-- Layar LCD monokrom jadul (recessed bezel gelap + baris info + 4 digit + status di dalam layar!)
local bezelLayarTel = Instance.new("Frame", modalTeleponMenara)
bezelLayarTel.Position = UDim2.fromOffset(18, 53)
bezelLayarTel.Size = UDim2.new(1, -36, 0, 72)
bezelLayarTel.BackgroundColor3 = Color3.fromRGB(16, 22, 15)
bezelLayarTel.BorderSizePixel = 0
bezelLayarTel.ZIndex = 63
Instance.new("UICorner", bezelLayarTel).CornerRadius = UDim.new(0, 4)
local stLayarTM = Instance.new("UIStroke", bezelLayarTel)
stLayarTM.Color = Color3.fromRGB(64, 68, 58); stLayarTM.Thickness = 1.4

local infoAtasLcd = Instance.new("TextLabel", bezelLayarTel)
infoAtasLcd.Position = UDim2.fromOffset(9, 4)
infoAtasLcd.Size = UDim2.new(1, -18, 0, 12)
infoAtasLcd.BackgroundTransparency = 1
infoAtasLcd.Font = Enum.Font.Code; infoAtasLcd.TextSize = 10
infoAtasLcd.TextXAlignment = Enum.TextXAlignment.Left
infoAtasLcd.TextColor3 = Color3.fromRGB(122, 160, 112)
infoAtasLcd.Text = "SINYAL: PULIH"
infoAtasLcd.ZIndex = 64

local infoKananLcd = Instance.new("TextLabel", bezelLayarTel)
infoKananLcd.Position = UDim2.fromOffset(9, 4)
infoKananLcd.Size = UDim2.new(1, -18, 0, 12)
infoKananLcd.BackgroundTransparency = 1
infoKananLcd.Font = Enum.Font.Code; infoKananLcd.TextSize = 10
infoKananLcd.TextXAlignment = Enum.TextXAlignment.Right
infoKananLcd.TextColor3 = Color3.fromRGB(98, 128, 92)
infoKananLcd.Text = "SALURAN DARURAT"
infoKananLcd.ZIndex = 64

local garisLcd = Instance.new("Frame", bezelLayarTel)
garisLcd.Position = UDim2.fromOffset(8, 18)
garisLcd.Size = UDim2.new(1, -16, 0, 1)
garisLcd.BackgroundColor3 = Color3.fromRGB(40, 54, 38)
garisLcd.BorderSizePixel = 0; garisLcd.ZIndex = 64

local layarTelM = Instance.new("TextLabel", bezelLayarTel)
layarTelM.Name = "LayarNomorTeleponMenara"
layarTelM.Position = UDim2.fromOffset(8, 20)
layarTelM.Size = UDim2.new(1, -16, 0, 32)
layarTelM.BackgroundTransparency = 1
layarTelM.Font = Enum.Font.Code; layarTelM.TextSize = 25
layarTelM.TextColor3 = Color3.fromRGB(204, 234, 184)
layarTelM.Text = "_  _  _  _"; layarTelM.ZIndex = 64

local statusTelM = Instance.new("TextLabel", bezelLayarTel)
statusTelM.Name = "StatusTeleponMenara"
statusTelM.Position = UDim2.fromOffset(8, 53)
statusTelM.Size = UDim2.new(1, -16, 0, 14)
statusTelM.BackgroundTransparency = 1
statusTelM.Font = Enum.Font.Code; statusTelM.TextSize = 11
statusTelM.TextColor3 = Color3.fromRGB(142, 178, 130)
statusTelM.Text = "Masukkan 4 digit kode darurat"
statusTelM.ZIndex = 64

local nomorTelMasuk = ""
local sedangPanggilTelM = false
local btnPanggilTelM = nil

local function perbaruiLayarTelMenara()
	local chars = {}
	for i = 1, 4 do
		local c = string.sub(nomorTelMasuk, i, i)
		table.insert(chars, c ~= "" and c or "_")
	end
	layarTelM.Text = table.concat(chars, "  ")
	if btnPanggilTelM then
		local siap = (#nomorTelMasuk == 4) and (not sedangPanggilTelM)
		btnPanggilTelM.BackgroundColor3 = siap and Color3.fromRGB(46, 108, 64) or Color3.fromRGB(38, 52, 42)
		btnPanggilTelM.TextColor3 = siap and Color3.fromRGB(238, 252, 240) or Color3.fromRGB(154, 178, 158)
		local st = btnPanggilTelM:FindFirstChildOfClass("UIStroke")
		if st then
			st.Color = siap and Color3.fromRGB(92, 164, 108) or Color3.fromRGB(64, 86, 68)
		end
	end
end

-- Grid tombol standar telepon: 1 2 3 / 4 5 6 / 7 8 9 / HAPUS 0 PANGGIL (SortOrder = LayoutOrder!)
local gridTelM = Instance.new("Frame", modalTeleponMenara)
gridTelM.Position = UDim2.fromOffset(18, 136)
gridTelM.Size = UDim2.new(1, -36, 0, 190)
gridTelM.BackgroundTransparency = 1; gridTelM.ZIndex = 63

local layoutTelM = Instance.new("UIGridLayout", gridTelM)
layoutTelM.CellSize = UDim2.new(0.312, 0, 0, 42)
layoutTelM.CellPadding = UDim2.new(0.032, 0, 0, 7)
layoutTelM.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutTelM.SortOrder = Enum.SortOrder.LayoutOrder

local subHurufTel = {
	["1"] = "", ["2"] = "ABC", ["3"] = "DEF",
	["4"] = "GHI", ["5"] = "JKL", ["6"] = "MNO",
	["7"] = "PQRS", ["8"] = "TUV", ["9"] = "WXYZ",
	["0"] = "+",
}

local function aksiInputTelMenara(labelT)
	if sedangPanggilTelM then return end
	sndKlikTombol.PlaybackSpeed = (labelT == "Hapus") and 0.92 or ((labelT == "Panggil") and 1.18 or 1.04)
	sndKlikTombol.Volume = 0.42
	sndKlikTombol:Play()
	if labelT == "Hapus" then
		nomorTelMasuk = string.sub(nomorTelMasuk, 1, math.max(0, #nomorTelMasuk - 1))
		statusTelM.Text = "Masukkan 4 digit kode darurat"
		statusTelM.TextColor3 = Color3.fromRGB(142, 178, 130)
		ledTelDot.BackgroundColor3 = Color3.fromRGB(98, 188, 120)
		perbaruiLayarTelMenara()
	elseif labelT == "Panggil" then
		if #nomorTelMasuk < 4 then
			statusTelM.Text = "Kode harus 4 digit"
			statusTelM.TextColor3 = Color3.fromRGB(228, 180, 88)
			ledTelDot.BackgroundColor3 = Color3.fromRGB(218, 162, 66)
			return
		end
		sedangPanggilTelM = true
		statusTelM.Text = "Menghubungi " .. nomorTelMasuk .. "..."
		statusTelM.TextColor3 = Color3.fromRGB(232, 212, 138)
		ledTelDot.BackgroundColor3 = Color3.fromRGB(230, 190, 78)
		perbaruiLayarTelMenara()
		remoteCerita:FireServer("panggil_telepon_menara", nomorTelMasuk)
	else
		if #nomorTelMasuk < 4 then
			nomorTelMasuk ..= labelT
			statusTelM.Text = (#nomorTelMasuk == 4) and "Tekan PANGGIL untuk menyambung" or "Masukkan 4 digit kode darurat"
			statusTelM.TextColor3 = Color3.fromRGB(142, 178, 130)
			ledTelDot.BackgroundColor3 = Color3.fromRGB(98, 188, 120)
			perbaruiLayarTelMenara()
		end
	end
end

local tombolTelUrutan = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "Hapus", "0", "Panggil" }
for idx, labelT in ipairs(tombolTelUrutan) do
	local btn = Instance.new("TextButton", gridTelM)
	btn.Name = "TombolTel_" .. labelT
	btn.LayoutOrder = idx
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Modal = true
	btn.ZIndex = 64

	local isAction = (labelT == "Hapus" or labelT == "Panggil")
	local bgNorm, bgDown, stCol, txtCol
	if labelT == "Panggil" then
		bgNorm, bgDown = Color3.fromRGB(38, 52, 42), Color3.fromRGB(28, 38, 31)
		stCol, txtCol = Color3.fromRGB(64, 86, 68), Color3.fromRGB(154, 178, 158)
		btn.Font = Enum.Font.Code; btn.TextSize = 13; btn.Text = "PANGGIL"
		btnPanggilTelM = btn
	elseif labelT == "Hapus" then
		bgNorm, bgDown = Color3.fromRGB(88, 46, 42), Color3.fromRGB(64, 32, 29)
		stCol, txtCol = Color3.fromRGB(132, 74, 68), Color3.fromRGB(246, 222, 218)
		btn.Font = Enum.Font.Code; btn.TextSize = 13; btn.Text = "HAPUS"
	else
		bgNorm, bgDown = Color3.fromRGB(48, 46, 43), Color3.fromRGB(34, 32, 30)
		stCol, txtCol = Color3.fromRGB(78, 74, 68), Color3.fromRGB(240, 234, 222)
		btn.Text = ""
		local lblAngka = Instance.new("TextLabel", btn)
		lblAngka.Size = UDim2.new(1, 0, 0, 22); lblAngka.Position = UDim2.fromOffset(0, 4)
		lblAngka.BackgroundTransparency = 1; lblAngka.Font = Enum.Font.Code; lblAngka.TextSize = 19
		lblAngka.TextColor3 = txtCol; lblAngka.Text = labelT; lblAngka.ZIndex = 65

		local subH = subHurufTel[labelT] or ""
		if subH ~= "" then
			local lblSub = Instance.new("TextLabel", btn)
			lblSub.Size = UDim2.new(1, 0, 0, 11); lblSub.Position = UDim2.new(0, 0, 1, -14)
			lblSub.BackgroundTransparency = 1; lblSub.Font = Enum.Font.Code; lblSub.TextSize = 9
			lblSub.TextColor3 = Color3.fromRGB(142, 136, 124); lblSub.Text = subH; lblSub.ZIndex = 65
		end
	end

	btn.BackgroundColor3 = bgNorm
	btn.TextColor3 = txtCol
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
	local stKey = Instance.new("UIStroke", btn)
	stKey.Color = stCol; stKey.Thickness = 1

	-- Highlight atas tipis & bibir bawah gelap untuk kesan tuts fisik mekanis
	local sheen = Instance.new("Frame", btn)
	sheen.Position = UDim2.fromOffset(2, 1); sheen.Size = UDim2.new(1, -4, 0, 1)
	sheen.BackgroundColor3 = Color3.fromRGB(255, 250, 240); sheen.BackgroundTransparency = 0.88
	sheen.BorderSizePixel = 0; sheen.ZIndex = 65

	local bibir = Instance.new("Frame", btn)
	bibir.AnchorPoint = Vector2.new(0.5, 1); bibir.Position = UDim2.new(0.5, 0, 1, 0)
	bibir.Size = UDim2.new(1, -2, 0, 2)
	bibir.BackgroundColor3 = Color3.fromRGB(12, 11, 10)
	bibir.BackgroundTransparency = 0.35; bibir.BorderSizePixel = 0; bibir.ZIndex = 65

	btn.MouseButton1Down:Connect(function()
		if labelT ~= "Panggil" then btn.BackgroundColor3 = bgDown end
	end)
	btn.MouseButton1Up:Connect(function()
		if labelT ~= "Panggil" then btn.BackgroundColor3 = bgNorm end
	end)
	btn.MouseLeave:Connect(function()
		if labelT ~= "Panggil" then btn.BackgroundColor3 = bgNorm end
	end)

	btn.Activated:Connect(function()
		aksiInputTelMenara(labelT)
	end)
end

-- Garis pemisah tipis + tombol letakkan gagang yang rapi & seimbang
local garisBawahTel = Instance.new("Frame", modalTeleponMenara)
garisBawahTel.Position = UDim2.new(0, 18, 1, -54)
garisBawahTel.Size = UDim2.new(1, -36, 0, 1)
garisBawahTel.BackgroundColor3 = Color3.fromRGB(54, 50, 45)
garisBawahTel.BorderSizePixel = 0; garisBawahTel.ZIndex = 63

local function tutupModalTeleponMenara()
	if sedangPanggilTelM then return end
	modalTeleponMenara.Visible = false
	nomorTelMasuk = ""
	perbaruiLayarTelMenara()
	remoteCerita:FireServer("tutup_telepon_menara")
end

local btnTutupTelM = Instance.new("TextButton", modalTeleponMenara)
btnTutupTelM.Name = "TombolTutupTeleponMenara"
btnTutupTelM.AnchorPoint = Vector2.new(0.5, 1); btnTutupTelM.Position = UDim2.new(0.5, 0, 1, -15)
btnTutupTelM.Size = UDim2.new(1, -36, 0, 30); btnTutupTelM.BackgroundColor3 = Color3.fromRGB(44, 42, 39)
btnTutupTelM.BorderSizePixel = 0; btnTutupTelM.AutoButtonColor = false
btnTutupTelM.Font = Enum.Font.Code; btnTutupTelM.TextSize = 12; btnTutupTelM.TextColor3 = Color3.fromRGB(214, 206, 194)
btnTutupTelM.Text = "LETAKKAN GAGANG"; btnTutupTelM.Modal = true; btnTutupTelM.ZIndex = 64
Instance.new("UICorner", btnTutupTelM).CornerRadius = UDim.new(0, 4)
local stTutupTel = Instance.new("UIStroke", btnTutupTelM); stTutupTel.Color = Color3.fromRGB(72, 68, 60); stTutupTel.Thickness = 1
btnTutupTelM.MouseEnter:Connect(function() btnTutupTelM.BackgroundColor3 = Color3.fromRGB(54, 51, 47) end)
btnTutupTelM.MouseLeave:Connect(function() btnTutupTelM.BackgroundColor3 = Color3.fromRGB(44, 42, 39) end)
btnTutupTelM.Activated:Connect(tutupModalTeleponMenara)
btnSilangTel.Activated:Connect(tutupModalTeleponMenara)

-- Support ketik langsung dari keyboard (0-9, Numpad, Backspace, Enter, Escape)
game:GetService("UserInputService").InputBegan:Connect(function(inp, gp)
	if gp or not modalTeleponMenara.Visible or sedangPanggilTelM then return end
	local kc = inp.KeyCode
	local digitMap = {
		[Enum.KeyCode.Zero] = "0", [Enum.KeyCode.KeypadZero] = "0",
		[Enum.KeyCode.One] = "1", [Enum.KeyCode.KeypadOne] = "1",
		[Enum.KeyCode.Two] = "2", [Enum.KeyCode.KeypadTwo] = "2",
		[Enum.KeyCode.Three] = "3", [Enum.KeyCode.KeypadThree] = "3",
		[Enum.KeyCode.Four] = "4", [Enum.KeyCode.KeypadFour] = "4",
		[Enum.KeyCode.Five] = "5", [Enum.KeyCode.KeypadFive] = "5",
		[Enum.KeyCode.Six] = "6", [Enum.KeyCode.KeypadSix] = "6",
		[Enum.KeyCode.Seven] = "7", [Enum.KeyCode.KeypadSeven] = "7",
		[Enum.KeyCode.Eight] = "8", [Enum.KeyCode.KeypadEight] = "8",
		[Enum.KeyCode.Nine] = "9", [Enum.KeyCode.KeypadNine] = "9",
	}
	if digitMap[kc] then
		aksiInputTelMenara(digitMap[kc])
	elseif kc == Enum.KeyCode.Backspace then
		aksiInputTelMenara("Hapus")
	elseif kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter then
		aksiInputTelMenara("Panggil")
	elseif kc == Enum.KeyCode.Escape then
		tutupModalTeleponMenara()
	end
end)

local overlayTransisi = Instance.new("Frame", gui)
overlayTransisi.Name = "OverlayTransisiBab9"
overlayTransisi.Size = UDim2.fromScale(1, 1)
overlayTransisi.BackgroundColor3 = Color3.fromRGB(4, 6, 10)
overlayTransisi.BackgroundTransparency = 1
overlayTransisi.BorderSizePixel = 0
overlayTransisi.Visible = false
overlayTransisi.ZIndex = 120

local teksTransisi = Instance.new("TextLabel", overlayTransisi)
teksTransisi.Name = "TeksTransisiBab9"
teksTransisi.AnchorPoint = Vector2.new(0.5, 0.5)
teksTransisi.Position = UDim2.fromScale(0.5, 0.5)
teksTransisi.Size = UDim2.new(0.8, 0, 0, 36)
teksTransisi.BackgroundTransparency = 1
teksTransisi.Font = Enum.Font.GothamSemibold
teksTransisi.TextSize = 18
teksTransisi.TextColor3 = Color3.fromRGB(236, 240, 244)
teksTransisi.TextTransparency = 1
teksTransisi.Text = ""
teksTransisi.ZIndex = 121

local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")

-- ===== 6. CUTSCENE TANGAN CEK SAKU, BACA SURAT, RANGKUM & LIHAT KODE DI LEMARI SERAGAM =====
local sedangCutsceneSeragam = false
local idCutsceneSeragam = 0
local savedSpeedCutscene, savedJumpCutscene = nil, nil
local connTanganCutscene = nil
local modelTanganCutscene = nil

-- Wadah transparan tanpa kartu/kotak/gelembung agar teks subtitel melayang bersih!
local barAtas = Instance.new("Frame", gui)
barAtas.Name = "LetterboxAtasLemari"
barAtas.Size = UDim2.new(1, 0, 0, 56)
barAtas.Position = UDim2.new(0, 0, 0, 0)
barAtas.BackgroundTransparency = 1
barAtas.BorderSizePixel = 0
barAtas.Visible = false
barAtas.ZIndex = 90

local barBawah = Instance.new("Frame", gui)
barBawah.Name = "LetterboxBawahLemari"
barBawah.AnchorPoint = Vector2.new(0.5, 1)
barBawah.Size = UDim2.new(0.66, 0, 0, 112)
barBawah.Position = UDim2.new(0.5, 0, 1, -28)
barBawah.BackgroundTransparency = 1
barBawah.BorderSizePixel = 0
barBawah.Visible = false
barBawah.ZIndex = 90
local batasLemariSub = Instance.new("UISizeConstraint", barBawah)
batasLemariSub.MaxSize = Vector2.new(740, 160)

local pembicaraCutscene = Instance.new("TextLabel", barBawah)
pembicaraCutscene.Name = "JudulCutsceneLemari"
pembicaraCutscene.Size = UDim2.new(1, -24, 0, 22)
pembicaraCutscene.Position = UDim2.fromOffset(12, 4)
pembicaraCutscene.BackgroundTransparency = 1
pembicaraCutscene.Font = Enum.Font.GothamBlack
pembicaraCutscene.TextSize = 13
pembicaraCutscene.TextColor3 = Color3.fromRGB(246, 214, 142)
pembicaraCutscene.TextStrokeColor3 = Color3.fromRGB(6, 8, 12)
pembicaraCutscene.TextStrokeTransparency = 0.25
pembicaraCutscene.TextXAlignment = Enum.TextXAlignment.Center
pembicaraCutscene.Text = ""
pembicaraCutscene.ZIndex = 92
local stPembCut = Instance.new("UIStroke", pembicaraCutscene)
stPembCut.Color = Color3.fromRGB(6, 8, 12); stPembCut.Thickness = 1.3; stPembCut.Transparency = 0.18

local teksCutscene = Instance.new("TextLabel", barBawah)
teksCutscene.Name = "SubtitelCutsceneLemari"
teksCutscene.Size = UDim2.new(1, -24, 1, -28)
teksCutscene.Position = UDim2.fromOffset(12, 28)
teksCutscene.BackgroundTransparency = 1
teksCutscene.Font = Enum.Font.GothamSemibold
teksCutscene.TextSize = 18
teksCutscene.LineHeight = 1.18
teksCutscene.TextWrapped = true
teksCutscene.TextColor3 = Color3.fromRGB(248, 246, 240)
teksCutscene.TextStrokeColor3 = Color3.fromRGB(6, 8, 12)
teksCutscene.TextStrokeTransparency = 0.25
teksCutscene.TextXAlignment = Enum.TextXAlignment.Center
teksCutscene.TextYAlignment = Enum.TextYAlignment.Top
teksCutscene.Text = ""
teksCutscene.ZIndex = 92
local stTeksCut = Instance.new("UIStroke", teksCutscene)
stTeksCut.Color = Color3.fromRGB(6, 8, 12); stTeksCut.Thickness = 1.6; stTeksCut.Transparency = 0.15

local btnLewatiCutscene = Instance.new("TextButton", barAtas)
btnLewatiCutscene.Name = "TombolLewatiCutscene"
btnLewatiCutscene.AnchorPoint = Vector2.new(1, 0.5)
btnLewatiCutscene.Position = UDim2.new(1, -18, 0.5, 0)
btnLewatiCutscene.Size = UDim2.fromOffset(104, 30)
btnLewatiCutscene.BackgroundColor3 = Color3.fromRGB(22, 26, 32)
btnLewatiCutscene.BackgroundTransparency = 0.35
btnLewatiCutscene.Font = Enum.Font.GothamBold
btnLewatiCutscene.TextSize = 12
btnLewatiCutscene.TextColor3 = Color3.fromRGB(236, 238, 242)
btnLewatiCutscene.Text = "Lewati >>"
btnLewatiCutscene.ZIndex = 95
Instance.new("UICorner", btnLewatiCutscene).CornerRadius = UDim.new(0, 6)

local function perbaruiTasModalBab9()
	local adaModal = modalKertasPin.Visible or modalKeypad.Visible or modalSuratDesa.Visible or modalBukuJaga.Visible or modalSuratIdentitas.Visible or modalTeleponMenara.Visible or sedangCutsceneSeragam
	if _G._AturSembunyiTasUI then
		_G._AturSembunyiTasUI("modal_bab9", adaModal)
	else
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not adaModal)
		end)
	end
end

-- Kartu Catatan 2D bersih (tanpa model tangan!) yang muncul saat Shot 2 membaca catatan petugas
local kartuSuratCutscene = Instance.new("Frame", gui)
kartuSuratCutscene.Name = "KartuSuratCutsceneLemari"
kartuSuratCutscene.AnchorPoint = Vector2.new(0.5, 0.5)
kartuSuratCutscene.Position = UDim2.fromScale(0.5, 0.42)
kartuSuratCutscene.Size = UDim2.fromOffset(390, 224)
kartuSuratCutscene.BackgroundColor3 = Color3.fromRGB(236, 224, 194)
kartuSuratCutscene.BorderSizePixel = 0
kartuSuratCutscene.Visible = false
kartuSuratCutscene.ZIndex = 93
Instance.new("UICorner", kartuSuratCutscene).CornerRadius = UDim.new(0, 10)
local stKS = Instance.new("UIStroke", kartuSuratCutscene); stKS.Color = Color3.fromRGB(108, 86, 58); stKS.Thickness = 2
local padKS = Instance.new("UIPadding", kartuSuratCutscene)
padKS.PaddingLeft = UDim.new(0, 18); padKS.PaddingRight = UDim.new(0, 18); padKS.PaddingTop = UDim.new(0, 14); padKS.PaddingBottom = UDim.new(0, 14)
local jKS = Instance.new("TextLabel", kartuSuratCutscene)
jKS.Size = UDim2.new(1, 0, 0, 36); jKS.BackgroundTransparency = 1; jKS.Font = Enum.Font.GothamBlack; jKS.TextSize = 14; jKS.TextWrapped = true
jKS.TextColor3 = Color3.fromRGB(116, 42, 32); jKS.TextXAlignment = Enum.TextXAlignment.Left; jKS.Text = "CATATAN PETUGAS PENGGANTI · 15 OKTOBER 2019"; jKS.ZIndex = 94
local iKS = Instance.new("TextLabel", kartuSuratCutscene)
iKS.Size = UDim2.new(1, 0, 1, -44); iKS.Position = UDim2.fromOffset(0, 44); iKS.BackgroundTransparency = 1; iKS.Font = Enum.Font.GothamSemibold; iKS.TextSize = 15; iKS.TextWrapped = true
iKS.TextColor3 = Color3.fromRGB(32, 26, 20); iKS.TextXAlignment = Enum.TextXAlignment.Left; iKS.TextYAlignment = Enum.TextYAlignment.Top; iKS.ZIndex = 94
iKS.Text = "Petugas jaga Pos KM 20 yang turun menyelidiki kejadian malam itu ditemukan meninggal keesokan paginya.\n\nSeragam dinas & topi berlambang miring miliknya kusimpan di lemari ini."

-- Kartu Kertas Kode 2D bersih (tanpa model tangan!) untuk Shot 4 KODE PINTU LANTAI 2: 6204
local kartuKodeCutscene = Instance.new("Frame", gui)
kartuKodeCutscene.Name = "KartuKodeCutsceneLemari"
kartuKodeCutscene.AnchorPoint = Vector2.new(0.5, 0.5)
kartuKodeCutscene.Position = UDim2.fromScale(0.5, 0.42)
kartuKodeCutscene.Size = UDim2.fromOffset(296, 152)
kartuKodeCutscene.BackgroundColor3 = Color3.fromRGB(244, 236, 210)
kartuKodeCutscene.BorderSizePixel = 0
kartuKodeCutscene.Visible = false
kartuKodeCutscene.ZIndex = 93
Instance.new("UICorner", kartuKodeCutscene).CornerRadius = UDim.new(0, 10)
local stKK = Instance.new("UIStroke", kartuKodeCutscene); stKK.Color = Color3.fromRGB(118, 92, 62); stKK.Thickness = 2
local jKK = Instance.new("TextLabel", kartuKodeCutscene)
jKK.Size = UDim2.new(1, -20, 0, 32); jKK.Position = UDim2.fromOffset(10, 16); jKK.BackgroundTransparency = 1
jKK.Font = Enum.Font.GothamBold; jKK.TextSize = 15; jKK.TextColor3 = Color3.fromRGB(86, 62, 40); jKK.Text = "KODE PINTU LANTAI 2"; jKK.ZIndex = 94
local nKK = Instance.new("TextLabel", kartuKodeCutscene)
nKK.Size = UDim2.new(1, -20, 0, 74); nKK.Position = UDim2.fromOffset(10, 52); nKK.BackgroundTransparency = 1
nKK.Font = Enum.Font.GothamBlack; nKK.TextSize = 52; nKK.TextColor3 = Color3.fromRGB(152, 34, 26); nKK.Text = "6204"; nKK.ZIndex = 94

local function bersihkanTanganCutscene()
	if connTanganCutscene then
		connTanganCutscene:Disconnect()
		connTanganCutscene = nil
	end
	if modelTanganCutscene then
		modelTanganCutscene:Destroy()
		modelTanganCutscene = nil
	end
	kartuSuratCutscene.Visible = false
	kartuKodeCutscene.Visible = false
end

local function ambilSuaraKetikLemari()
	local ss = game:GetService("SoundService")
	local s = ss:FindFirstChild("SuaraKetikCutsceneLemari")
	if not s then
		s = Instance.new("Sound")
		s.Name = "SuaraKetikCutsceneLemari"
		s.SoundId = "rbxassetid://102395108287439"
		s.Looped = true
		s.Volume = 0.40
		s.PlaybackSpeed = 1.04
		s.Parent = ss
	end
	return s
end

local function ketikCutsceneLemari(myId, teksPenuh, jedaSetelahKetik)
	teksCutscene.Text = teksPenuh
	teksCutscene.MaxVisibleGraphemes = 0
	local sKetik = ambilSuaraKetikLemari()
	sKetik.TimePosition = 0
	sKetik:Play()
	local idx = 0
	for first, last in utf8.graphemes(teksPenuh) do
		if not sedangCutsceneSeragam or idCutsceneSeragam ~= myId then
			sKetik:Stop()
			return false
		end
		idx += 1
		teksCutscene.MaxVisibleGraphemes = idx
		local ch = string.sub(teksPenuh, first, last)
		if ch == "." or ch == "?" or ch == "!" or ch == "…" or ch == "—" then
			task.wait(0.14)
		elseif ch == "," then
			task.wait(0.095)
		elseif ch == " " then
			task.wait(0.024)
		else
			task.wait(0.042)
		end
	end
	sKetik:Stop()
	if not sedangCutsceneSeragam or idCutsceneSeragam ~= myId then return false end
	teksCutscene.MaxVisibleGraphemes = -1
	local tHold = os.clock()
	local durHold = jedaSetelahKetik or 3.2
	while os.clock() - tHold < durHold do
		if not sedangCutsceneSeragam or idCutsceneSeragam ~= myId then return false end
		task.wait(0.05)
	end
	return sedangCutsceneSeragam and idCutsceneSeragam == myId
end

local function akhiriCutsceneSeragam(kirimKeServer)
	if not sedangCutsceneSeragam then return end
	sedangCutsceneSeragam = false
	idCutsceneSeragam += 1
	local sK = game:GetService("SoundService"):FindFirstChild("SuaraKetikCutsceneLemari")
	if sK and sK:IsA("Sound") then sK:Stop() end
	bersihkanTanganCutscene()
	local cam = workspace.CurrentCamera
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = savedSpeedCutscene or 16
		if hum.UseJumpPower then
			hum.JumpPower = savedJumpCutscene or 50
		else
			hum.JumpHeight = savedJumpCutscene or 7.2
		end
	end
	if kar then
		for _, bp in ipairs(kar:GetDescendants()) do
			if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
		end
	end
	if cam then
		TweenService:Create(cam, TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			FieldOfView = 70,
		}):Play()
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
	barAtas.Visible = false
	barBawah.Visible = false
	pembicaraCutscene.Text = ""
	teksCutscene.Text = ""
	sudahPunyaPin = true
	btnBacaUlang.Visible = true
	perbaruiTasModalBab9()
	if kirimKeServer then
		remoteCerita:FireServer("cutscene_seragam_selesai")
	end
end

btnLewatiCutscene.Activated:Connect(function()
	akhiriCutsceneSeragam(true)
end)
modalKertasPin:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)
modalKeypad:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)
modalSuratDesa:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)
modalBukuJaga:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)
modalSuratIdentitas:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)
modalTeleponMenara:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)

-- Saat pemain memanjat ke atas menara (Y > 55), perluas jarak pandang & hilangkan kabut abu-abu tebal agar hutan luas & lampu desa terlihat jelas dari puncak!
task.spawn(function()
	while task.wait(0.35) do
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hrp and hrp.Position.Y > 55 then
			Lighting.ClockTime = 3.28
			Lighting.Brightness = 0.26
			Lighting.ExposureCompensation = -0.10
			Lighting.Ambient = Color3.fromRGB(12, 16, 26)
			Lighting.OutdoorAmbient = Color3.fromRGB(18, 24, 38)
			Lighting.ColorShift_Top = Color3.fromRGB(36, 52, 84)
			Lighting.FogStart = 450
			Lighting.FogEnd = 2800
			Lighting.FogColor = Color3.fromRGB(8, 11, 18)
			local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmos then
				atmos.Density = 0.14
				atmos.Haze = 0.45
				atmos.Color = Color3.fromRGB(14, 20, 34)
				atmos.Decay = Color3.fromRGB(6, 9, 16)
			end
		end
	end
end)

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "reset_state_bab_admin" then
		akhiriCutsceneSeragam(false)
		modalKertasPin.Visible = false
		modalKeypad.Visible = false
		modalSuratDesa.Visible = false
		modalBukuJaga.Visible = false
		modalSuratIdentitas.Visible = false
		modalTeleponMenara.Visible = false
		sedangPanggilTelM = false
		nomorTelMasuk = ""
		perbaruiLayarTelMenara()
		sedangCekPin = false
		pinMasuk = ""
		perbaruiLayarPin()
		sudahPunyaPin = (type(arg) == "table" and arg.sudahPunyaPin == true)
		btnBacaUlang.Visible = sudahPunyaPin
	elseif aksi == "cutscene_seragam_lemari_menara" and type(arg) == "table" then
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local basisCF = typeof(arg.basisCF) == "CFrame" and arg.basisCF or nil
		local posTopi = typeof(arg.posTopi) == "Vector3" and arg.posTopi or nil
		local posSaku = typeof(arg.posSaku) == "Vector3" and arg.posSaku or nil
		local posSurat = typeof(arg.posSurat) == "Vector3" and arg.posSurat or nil
		if not (cam and basisCF and posTopi and posSaku and posSurat) then
			sudahPunyaPin = true
			btnBacaUlang.Visible = true
			remoteCerita:FireServer("cutscene_seragam_selesai")
			return
		end

		akhiriCutsceneSeragam(false)
		idCutsceneSeragam += 1
		local myId = idCutsceneSeragam
		sedangCutsceneSeragam = true
		perbaruiTasModalBab9()

		if hum then
			hum:UnequipTools()
			savedSpeedCutscene = hum.WalkSpeed
			savedJumpCutscene = hum.UseJumpPower and hum.JumpPower or hum.JumpHeight
			hum.WalkSpeed = 0
			if hum.UseJumpPower then hum.JumpPower = 0 else hum.JumpHeight = 0 end
		end
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
			end
		end

		barAtas.Visible = true
		barBawah.Visible = true

		local fwdOut = -basisCF.LookVector
		local rightV = basisCF.RightVector
		-- Posisi kamera First-Person tepat di depan lemari seragam petugas!
		local camPosSaku  = posSaku + fwdOut * 2.45 + rightV * 0.18 + Vector3.new(0, 0.22, 0)
		local camPosBaca  = posSaku + fwdOut * 2.85 + rightV * 0.12 + Vector3.new(0, 0.28, 0)
		local camPosTopi  = posTopi + fwdOut * 2.75 + rightV * 0.25 + Vector3.new(0, 0.10, 0)
		local camPosKode  = posSaku + fwdOut * 2.65 + rightV * 0.10 + Vector3.new(0, 0.25, 0)

		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.lookAt(camPosSaku + fwdOut * 0.65, posSaku)
		cam.FieldOfView = 58

		-- Cutscene sinematik TANPA TANGAN: kamera menyorot halus isi lemari + kartu catatan/kode bersih + ketikan pelan nyaman dibaca!
		local function mainkanBunyi(id, vol, spd)
			local s = Instance.new("Sound")
			s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = spd; s.Parent = SoundService
			s:Play()
			game:GetService("Debris"):AddItem(s, 2.0)
		end

		kartuSuratCutscene.Visible = false
		kartuKodeCutscene.Visible = false

		task.spawn(function()
			-- Shot 1: Kamera mendekat halus ke saku seragam petugas (tanpa model tangan!)
			pembicaraCutscene.Text = ""
			TweenService:Create(cam, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(camPosSaku, posSaku),
				FieldOfView = 48,
			}):Play()
			task.delay(0.85, function()
				if sedangCutsceneSeragam and idCutsceneSeragam == myId then
					mainkanBunyi("rbxassetid://9116604303", 0.42, 1.12)
				end
			end)
			if not ketikCutsceneLemari(myId, "Aku : Sebentar… ada sesuatu terselip di saku seragam petugas ini.", 2.2) then return end

			-- Shot 2: Menampilkan kartu catatan petugas 15 Oktober 2019 (bersih tanpa tangan, jeda baca nyaman!)
			mainkanBunyi("rbxassetid://9116604303", 0.48, 1.28)
			kartuSuratCutscene.Visible = true
			kartuKodeCutscene.Visible = false
			pembicaraCutscene.Text = "CATATAN PETUGAS PENGGANTI · 15 OKTOBER 2019"
			TweenService:Create(cam, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = CFrame.lookAt(camPosBaca, posSurat),
				FieldOfView = 52,
			}):Play()
			if not ketikCutsceneLemari(myId, "“Petugas Pos KM 20 yang turun menyelidiki kejadian malam itu ditemukan meninggal keesokan paginya. Seragam dinas dan topi berlambang miringnya kusimpan di lemari ini.”", 3.4) then return end

			-- Shot 3a: Tutup kartu catatan, kamera menyorot topi berlambang miring sambil pemain merangkum isi catatan secara pelan!
			kartuSuratCutscene.Visible = false
			pembicaraCutscene.Text = ""
			TweenService:Create(cam, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = CFrame.lookAt(camPosTopi, posTopi),
				FieldOfView = 42,
			}):Play()
			if not ketikCutsceneLemari(myId, "Aku : Jadi intinya, petugas yang jaga Pos KM 20 sudah meninggal sejak 2019… dan topi berlambang miringnya disimpan di sini.", 3.2) then return end

			-- Shot 3b: Kalimat kesimpulan kedua (ketikan pelan & jeda baca jelas!)
			if not ketikCutsceneLemari(myId, "Aku : Kalau dia sudah nggak ada… berarti yang nunjukin selimut semalam bukan manusia.", 3.0) then return end

			-- Shot 4: Menampilkan kartu kode PIN 6204 khusus Pintu Keypad Lantai 2 (bersih tanpa tangan!)
			mainkanBunyi("rbxassetid://9119992790", 0.42, 1.42)
			kartuKodeCutscene.Visible = true
			pembicaraCutscene.Text = ""
			TweenService:Create(cam, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = CFrame.lookAt(camPosKode, posSaku + Vector3.new(0, 0.12, 0)),
				FieldOfView = 45,
			}):Play()
			if not ketikCutsceneLemari(myId, "Aku : Di sakunya juga terselip kertas kode ini — 6204. Ini pasti kode untuk membuka pintu keypad di lantai 2.", 3.4) then return end

			akhiriCutsceneSeragam(true)
		end)
	elseif aksi == "bab9_lemari_dibuka" then
		sndDeritLemari.PlaybackSpeed = 1.0; sndDeritLemari.Volume = 0.50
		sndDeritLemari.TimePosition = 0; sndDeritLemari:Play()
	elseif aksi == "buka_surat_identitas" then
		scrollSI.CanvasPosition = Vector2.new(0, 0)
		modalSuratIdentitas.Visible = true
		task.defer(hitungTinggiSuratIdentitas)
	elseif aksi == "buka_buku_jaga" then
		scrollBJ.CanvasPosition = Vector2.new(0, 0)
		modalBukuJaga.Visible = true
		task.defer(hitungTinggiBukuJaga)
	elseif aksi == "bab9_kotak_dibuka" then
		sndDeritLemari.PlaybackSpeed = 1.08; sndDeritLemari.Volume = 0.46
		sndDeritLemari.TimePosition = 0; sndDeritLemari:Play()
	elseif aksi == "bab9_rak_digeser" then
		local sRak = Instance.new("Sound")
		sRak.SoundId = "rbxassetid://9119992790"
		sRak.Volume = 0.55
		sRak.PlaybackSpeed = 0.62
		sRak.Parent = SoundService
		sRak:Play()
		game:GetService("Debris"):AddItem(sRak, 2.2)
	elseif aksi == "suara_roda_pintu_besi" then
		task.spawn(function()
			local sRoda = Instance.new("Sound")
			sRoda.SoundId = "rbxassetid://9113116638"
			sRoda.Volume = 0
			sRoda.PlaybackSpeed = 0.72
			local rev = Instance.new("ReverbSoundEffect", sRoda)
			rev.DecayTime = 2.4; rev.WetLevel = -4
			sRoda.Parent = SoundService
			sRoda:Play()
			game:GetService("TweenService"):Create(sRoda, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.42 }):Play()
			task.wait(1.3)
			local sBentur = Instance.new("Sound")
			sBentur.SoundId = "rbxassetid://9119992790"
			sBentur.Volume = 0.62
			sBentur.PlaybackSpeed = 0.76
			sBentur.Parent = SoundService
			sBentur:Play()
			game:GetService("Debris"):AddItem(sBentur, 2.0)
			task.wait(1.0)
			game:GetService("TweenService"):Create(sRoda, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0 }):Play()
			game:GetService("Debris"):AddItem(sRoda, 1.6)
		end)
	elseif aksi == "bab9_buka_gembok_bawah" then
		sndKunciBuka.TimePosition = 0
		sndKunciBuka.PlaybackSpeed = 1.0
		sndKunciBuka:Play()
		task.delay(0.28, function()
			sndDeritLemari.PlaybackSpeed = 0.72
			sndDeritLemari.Volume = 0.62
			sndDeritLemari.TimePosition = 0
			sndDeritLemari:Play()
		end)
	elseif aksi == "bab9_pintu_belakang_buka" then
		sndBukaPintu.PlaybackSpeed = 1.0; sndBukaPintu.Volume = 0.56
		sndBukaPintu.TimePosition = 0; sndBukaPintu:Play()
	elseif aksi == "bab9_akses_pin_lantai2" then
		sudahPunyaPin = true
		btnBacaUlang.Visible = true
	elseif aksi == "buka_kertas_pin" then
		sudahPunyaPin = true
		btnBacaUlang.Visible = true
		modalKertasPin.Visible = true
	elseif aksi == "buka_surat_desa" then
		sudahSampaiBarisTerakhir = (type(arg) == "table" and arg.sudahPernahDibaca == true)
		scrollSD.CanvasPosition = Vector2.new(0, 0)
		modalSuratDesa.Visible = true
		task.defer(hitungTinggiCanvasSuratDesa)
	elseif aksi == "buka_keypad_lantai2" then
		if type(arg) == "table" and arg.sudahPunyaPin then sudahPunyaPin = true end
		btnBacaUlang.Visible = sudahPunyaPin
		pinMasuk = ""; sedangCekPin = false
		statusKP.Text = "Masukkan 4 digit PIN"; statusKP.TextColor3 = Color3.fromRGB(186, 194, 204)
		perbaruiLayarPin()
		modalKeypad.Visible = true
	elseif aksi == "pin_lantai2_salah" then
		sedangCekPin = false; pinMasuk = ""; perbaruiLayarPin()
		statusKP.Text = "PIN salah. Coba lagi."; statusKP.TextColor3 = Color3.fromRGB(242, 86, 86)
		sndKlikTombol.PlaybackSpeed = 0.55; sndKlikTombol:Play()
	elseif aksi == "pin_lantai2_benar" then
		sedangCekPin = false
		modalKeypad.Visible = false; modalKertasPin.Visible = false
		sndKunciBuka.TimePosition = 0; sndKunciBuka:Play()
		task.delay(0.15, function()
			sndBukaPintu.PlaybackSpeed = 1.0; sndBukaPintu.Volume = 0.56
			sndBukaPintu.TimePosition = 0; sndBukaPintu:Play()
		end)
	elseif aksi == "cutscene_turun_selokan" and type(arg) == "table" then
		-- Cutscene realistis turun tangga: kamera berbalik menghadap anak tangga lalu turun sedikit demi sedikit tanpa dialog
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local topPos = typeof(arg.topPos) == "Vector3" and arg.topPos or nil
		local bottomPos = typeof(arg.bottomPos) == "Vector3" and arg.bottomPos or nil
		local lookPos = typeof(arg.lookPos) == "Vector3" and arg.lookPos or nil
		local ladderXZ = typeof(arg.ladderXZ) == "Vector3" and arg.ladderXZ or nil
		if cam and topPos and bottomPos and lookPos then
			local cfAwal = cam.CFrame
			local lx = ladderXZ and ladderXZ.X or (topPos.X - 2.95)
			local lz = ladderXZ and ladderXZ.Z or topPos.Z
			local cfFaceTop = CFrame.lookAt(topPos, Vector3.new(lx, topPos.Y - 3.2, lz))
			local cfBotTunnel = CFrame.lookAt(bottomPos + Vector3.new(0, 1.2, 0), lookPos)

			if kar then
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end

			local function smootherstep(x)
				x = math.clamp(x, 0, 1)
				return x * x * x * (x * (x * 6 - 15) + 10)
			end

			cam.CameraType = Enum.CameraType.Scriptable
			local tMulai = os.clock()
			local totalDur = 3.50
			local lastStep = -1
			local RunSvc = game:GetService("RunService")
			local connTurun
			connTurun = RunSvc.RenderStepped:Connect(function()
				local el = os.clock() - tMulai
				if el >= totalDur or cam.CameraType ~= Enum.CameraType.Scriptable then
					if connTurun then connTurun:Disconnect() end
					if kar then
						for _, bp in ipairs(kar:GetDescendants()) do
							if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
						end
					end
					if cam then
						cam.CameraType = Enum.CameraType.Custom
						if hum then cam.CameraSubject = hum end
					end
					return
				end

				if el < 0.70 then
					-- Berbalik menghadap anak tangga besi di mulut sumur
					local w = smootherstep(el / 0.70)
					cam.CFrame = cfAwal:Lerp(cfFaceTop, w)
				elseif el < 2.85 then
					-- Turun sedikit demi sedikit (6 langkah anak tangga dengan ayunan tangan kiri-kanan)
					local u = (el - 0.70) / 2.15
					local stepCount = 6
					local curStep = math.floor(u * stepCount)
					if curStep > lastStep and curStep < stepCount then
						lastStep = curStep
						sndKlikTombol.PlaybackSpeed = 0.70 + (curStep % 2) * 0.14
						sndKlikTombol.Volume = 0.36
						sndKlikTombol:Play()
					end
					local stepProg = u + math.sin(u * stepCount * math.pi * 2) * 0.014
					local curPos = topPos:Lerp(bottomPos + Vector3.new(0, 1.2, 0), math.clamp(stepProg, 0, 1))
					local sway = math.sin(u * stepCount * math.pi)
					local swayVec = Vector3.new(0, 0, sway * 0.14)
					local cfBase = CFrame.lookAt(curPos + swayVec, Vector3.new(lx, curPos.Y - 2.6, lz))
					cam.CFrame = cfBase * CFrame.Angles(math.abs(sway) * math.rad(-3.5), 0, sway * math.rad(2.2))
				else
					-- Sampai di dasar sumur, berbalik menghadap lorong gelap
					local w = smootherstep((el - 2.85) / 0.65)
					local cfFaceBot = CFrame.lookAt(bottomPos + Vector3.new(0, 1.2, 0), Vector3.new(lx, bottomPos.Y - 1.2, lz))
					cam.CFrame = cfFaceBot:Lerp(cfBotTunnel, w)
				end
			end)
		end
	elseif aksi == "kunci_sumur_tidak_bisa_naik" then
		statusKunciSumurClient = "kunci"
		terapkanStatusSumurClient()
	elseif aksi == "buka_sumur_untuk_naik" then
		statusKunciSumurClient = "buka"
		terapkanStatusSumurClient()
	elseif aksi == "buka_telepon_menara" then
		nomorTelMasuk = ""
		sedangPanggilTelM = false
		statusTelM.Text = "Masukkan 4 digit kode darurat"
		statusTelM.TextColor3 = Color3.fromRGB(132, 166, 122)
		ledTelDot.BackgroundColor3 = Color3.fromRGB(92, 176, 112)
		perbaruiLayarTelMenara()
		modalTeleponMenara.Visible = true
	elseif aksi == "telepon_menara_salah" then
		sedangPanggilTelM = false
		nomorTelMasuk = ""
		perbaruiLayarTelMenara()
		statusTelM.Text = "Nomor tidak terdaftar"
		statusTelM.TextColor3 = Color3.fromRGB(224, 108, 98)
		ledTelDot.BackgroundColor3 = Color3.fromRGB(198, 66, 58)
		sndKlikTombol.PlaybackSpeed = 0.55; sndKlikTombol:Play()
	elseif aksi == "telepon_menara_tersambung" then
		sedangPanggilTelM = false
		modalTeleponMenara.Visible = false
		nomorTelMasuk = ""
		perbaruiLayarTelMenara()
		local sRing = Instance.new("Sound")
		sRing.SoundId = "rbxassetid://9119452434"
		sRing.Volume = 0.52
		sRing.PlaybackSpeed = 1.0
		sRing.Parent = SoundService
		sRing:Play()
		game:GetService("Debris"):AddItem(sRing, 1.55)
		task.delay(1.45, function()
			local sPick = Instance.new("Sound")
			sPick.SoundId = "rbxasset://sounds/switch.wav"
			sPick.Volume = 0.65
			sPick.Parent = SoundService
			sPick:Play()
			game:GetService("Debris"):AddItem(sPick, 1.0)
		end)
	elseif aksi == "bab9_pemancar_aktif" then
		local sOn = Instance.new("Sound")
		sOn.SoundId = "rbxassetid://9119992790"
		sOn.Volume = 0.6
		sOn.PlaybackSpeed = 1.25
		sOn.Parent = SoundService
		sOn:Play()
		game:GetService("Debris"):AddItem(sOn, 2.2)
		task.delay(0.28, function()
			sndKunciBuka.TimePosition = 0
			sndKunciBuka:Play()
		end)
	elseif aksi == "bab9_transisi_fade" then
		local lbl = (type(arg) == "table" and type(arg.label) == "string") and arg.label or ""
		overlayTransisi.Visible = true
		overlayTransisi.BackgroundTransparency = 1
		teksTransisi.Text = lbl
		teksTransisi.TextTransparency = 1
		TweenService:Create(overlayTransisi, TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
		TweenService:Create(teksTransisi, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
		for i = 0, 2 do
			task.delay(0.14 * i, function()
				sndKlikTombol.PlaybackSpeed = 0.72 + (i % 2) * 0.14
				sndKlikTombol.Volume = 0.30
				sndKlikTombol:Play()
			end)
		end
		task.delay(0.68, function()
			TweenService:Create(teksTransisi, TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
			local twOut = TweenService:Create(overlayTransisi, TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
			twOut:Play()
			twOut.Completed:Connect(function()
				if overlayTransisi.BackgroundTransparency >= 0.98 then
					overlayTransisi.Visible = false
				end
			end)
		end)
	elseif aksi == "bab9_daftar_lantai_puncak" and type(arg) == "table" then
		if arg.lantaiPuncak and arg.lantaiPuncak:IsA("BasePart") then
			pastikanBlokPuncakLokal(arg.lantaiPuncak)
		end
	elseif aksi == "bab9_atur_blok_puncak" and type(arg) == "table" then
		aturBlokPuncakLokal(arg.aktif == true, arg.lantaiPuncak)
	elseif aksi == "bab9_kunci_tangga_bawah" and type(arg) == "table" then
		aturKunciTanggaBawahLokal(arg.terkunci == true, arg.blokBawah)
	elseif aksi == "bab9_sinkron_status_puncak_pribadi" and type(arg) == "table" then
		terapkanVisualPuncakLokal(arg)
	elseif aksi == "bab9_tel_suara" and type(arg) == "string" then
		if arg == "angkat" or arg == "tutup" then
			sndKlikTombol.PlaybackSpeed = (arg == "angkat") and 0.95 or 0.78
			sndKlikTombol.Volume = 0.55
			sndKlikTombol:Play()
		elseif arg == "nada_mulai" then
			sndNadaTelLokal.TimePosition = 0
			sndNadaTelLokal:Play()
		elseif arg == "nada_stop" then
			sndNadaTelLokal:Stop()
		elseif arg == "gagal" then
			sndKlikTombol.PlaybackSpeed = 0.52
			sndKlikTombol.Volume = 0.6
			sndKlikTombol:Play()
		end
	elseif aksi == "bab9_kembali_lobi" then
		akhiriCutsceneSeragam(false)
		sndNadaTelLokal:Stop()
		statusKunciSumurClient = nil
		statusPuncakPribadiTerakhir = nil
		lantaiPuncakClientRef = nil
		aturBlokPuncakLokal(false)
		aturKunciTanggaBawahLokal(false)
		sudahPunyaPin = false; sedangCekPin = false; pinMasuk = ""
		sedangPanggilTelM = false; nomorTelMasuk = ""
		modalKeypad.Visible = false; modalKertasPin.Visible = false; modalSuratDesa.Visible = false; modalBukuJaga.Visible = false; modalSuratIdentitas.Visible = false; modalTeleponMenara.Visible = false
		btnBacaUlang.Visible = false
	end
end)
