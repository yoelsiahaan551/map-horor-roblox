-- Bab9SampaiTamatClient: Kertas PIN Saku -> Keypad Lantai 2 -> Kotak Jimat & Surat Desa -> Sorot Desa Kosong dari Puncak
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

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
		kotakListrik = data.kotakListrik,
		prKotakListrik = data.prKotakListrik,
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
	local kotakListrik = (data.kotakListrik and data.kotakListrik.Parent) and data.kotakListrik
		or (hrp and cariPartTerdekatDiWorkspace("KotakListrikPuncak", hrp.Position, 650))
	local prKotakListrik = (data.prKotakListrik and data.prKotakListrik.Parent) and data.prKotakListrik
		or (kotakListrik and kotakListrik:FindFirstChild("PromptKotakListrik", true))
	local prTelMenara = (data.prTelMenara and data.prTelMenara.Parent) and data.prTelMenara
		or (hrp and cariPartTerdekatDiWorkspace("PromptTeleponMenara", hrp.Position, 650))

	local colInd, colCah, brtCah, rngCah, colBg, colSt, colTxt, txtStatus
	local colPanelLt2 = Color3.fromRGB(210, 160, 48)
	local matPanelLt2 = Enum.Material.Neon
	local trRelai = 1
	if tahap == "terpasang" then
		trRelai = 0
		colInd = Color3.fromRGB(246, 184, 54)
		colCah = Color3.fromRGB(255, 198, 72)
		brtCah, rngCah = 1.35, 17
		colBg = Color3.fromRGB(28, 22, 12)
		colSt = Color3.fromRGB(246, 184, 54)
		colTxt = Color3.fromRGB(255, 212, 102)
		txtStatus = "RELAI TERPASANG\nKABEL LISTRIK KONSLET!"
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
		colInd = Color3.fromRGB(246, 184, 54)
		colCah = Color3.fromRGB(255, 198, 72)
		brtCah, rngCah = 1.10, 15
		colBg = Color3.fromRGB(26, 22, 12)
		colSt = Color3.fromRGB(246, 184, 54)
		colTxt = Color3.fromRGB(255, 212, 102)
		txtStatus = "MENUNGGU RELAI\nPASANG MODUL B-03"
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
	if kotakListrik and kotakListrik.Parent then
		local sudahRapi = (tahap == "aktif")
		local fldKusut = kotakListrik:FindFirstChild("KabelBerantakan")
		local fldRapi = kotakListrik:FindFirstChild("KabelRapi")
		local lampK = kotakListrik:FindFirstChild("LampuKotakListrik")
		local cahK = lampK and lampK:FindFirstChild("CahayaKotakListrik")
		if fldKusut then
			for _, d in ipairs(fldKusut:GetDescendants()) do
				if d:IsA("BasePart") and d.Name ~= "TitikKonslet" then
					d.Transparency = sudahRapi and 1 or 0
				elseif d:IsA("ParticleEmitter") then
					d.Enabled = not sudahRapi
				elseif d:IsA("Sound") then
					if sudahRapi then
						if d.IsPlaying then d:Stop() end
					else
						if not d.IsPlaying then d:Play() end
					end
				end
			end
		end
		if fldRapi then
			for _, d in ipairs(fldRapi:GetChildren()) do
				if d:IsA("BasePart") then
					d.Transparency = sudahRapi and 0 or 1
				end
			end
		end
		if lampK and lampK:IsA("BasePart") then
			lampK.Color = sudahRapi and Color3.fromRGB(64, 242, 120) or Color3.fromRGB(246, 184, 54)
		end
		if cahK and cahK:IsA("PointLight") then
			cahK.Color = sudahRapi and Color3.fromRGB(80, 255, 138) or Color3.fromRGB(255, 198, 72)
			cahK.Brightness = sudahRapi and 1.8 or 1.2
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
		if tahap == "mati" and data.aksesPuncakTerbuka == true then
			prPemancar.ActionText = "Pasang Modul Relai"
			prPemancar.Enabled = true
		else
			prPemancar.Enabled = false
		end
	end
	if prKotakListrik and prKotakListrik:IsA("ProximityPrompt") then
		if tahap == "aktif" or data.aksesPuncakTerbuka ~= true then
			prKotakListrik.Enabled = false
		else
			prKotakListrik.ActionText = "Perbaiki Kabel Listrik"
			prKotakListrik.ObjectText = (tahap == "terpasang") and "Kotak Listrik Puncak · Konslet (Sambungkan 4 Kabel)" or "Kotak Listrik Puncak · Konslet"
			prKotakListrik.Enabled = true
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
		if desc.Name == "PanelPemancarPuncak" or desc.Name == "PromptPanelPemancar" or desc.Name == "KotakListrikPuncak" or desc.Name == "PromptKotakListrik" or desc.Name == "PanelSinyalLama" or desc.Name == "PromptTeleponMenara" then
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

local function pasangSkalaModalHP(frame, lebarTarget, tinggiTarget)
	local sk = Instance.new("UIScale", frame)
	sk.Name = "SkalaModalHP"
	local function perbarui()
		local cam = workspace.CurrentCamera
		local vw = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize.X or 1280
		local vh = (cam and cam.ViewportSize.Y > 0) and cam.ViewportSize.Y or 720
		local f = math.min(1, (vw - 24) / lebarTarget, (vh - 24) / tinggiTarget)
		sk.Scale = math.clamp(f, 0.56, 1)
	end
	perbarui()
	task.spawn(function()
		local cam = workspace.CurrentCamera or workspace:WaitForChild("Camera", 5)
		if cam then
			perbarui()
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(perbarui)
		end
	end)
	frame:GetPropertyChangedSignal("Visible"):Connect(function()
		if frame.Visible then perbarui() end
	end)
end
pasangSkalaModalHP(modalKeypad, 290, 356)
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
		subjudul = "14 OKTOBER 2019 — DINI HARI",
		isi = "Kalau pintu ruangan ini berhasil kau buka dan aku sudah tidak ada di pos bawah, berarti firasatku benar. Namaku Hadi, penjaga jalur malam di lintas KM 20. Aku tulis ini buru-buru sambil menunggu lampu darurat di atas kepala berhenti berkedip. Tidak ada yang percaya waktu aku melapor ke stasiun Pematang Siantar—semua mengira aku cuma kurang tidur.",
	},
	{
		subjudul = "TENTANG BEGU GANJANG",
		isi = "Orang-orang tua di Tapanuli dan Simalungun sudah lama mewanti-wanti soal Begu Ganjang—dalam bahasa Batak, begu itu roh dan ganjang itu panjang. Dulu sekali, di tanah ini ia bukan sekadar hantu hutan. Lewat ilmu hadatuon lama, ada orang-orang yang memeliharanya untuk menjaga kebun karet dan ladang dari maling. Tapi makin lama, niatnya berubah jadi pesugihan dan alat buat mencelakakan musuh.",
	},
	{
		isi = "Pantangannya satu: jangan pernah terpaku melihatnya dari bawah ke atas. Konon, makin lama kau tatap, tubuhnya bakal terus memanjang sampai melewati pucuk pohon enau, lalu tenagamu habis begitu saja. Di kampung-kampung dulu, orang yang ketemu langsung sering ditemukan tumbang mendadak dengan bekas lebam biru gelap di leher.",
	},
	{
		subjudul = "KAMPUNG KOSONG HUTA DOLOK SIHOL",
		isi = "Di balik bukit sebelah timur menara ini dulu ada kampung ramai bernama Huta Dolok Sihol. Warganya hidup dari menyadap karet dan mengolah gula aren. Awal tahun 1980-an, kampung itu mendadak mencekam. Satu per satu warga dan anak-anak jatuh sakit tak wajar lalu meninggal dengan lebam di leher.",
	},
	{
		isi = "Kabar soal sigumoang—sebutan orang yang memelihara Begu Ganjang—langsung meledak. Warga mulai saling curiga, saling tuding, sampai akhirnya satu rumah di pinggir lembah dibakar massa. Pemiliknya hilang entah ke mana, tapi konon 'peliharaannya' tidak pernah ikut mati. Ia malah lepas tanpa tuan dan berkeliaran di lembah gelap tempat jalur rel ini lewat. Tak sampai setahun, semua warga Huta Dolok Sihol angkat kaki. Kampungnya kosong, rumah-rumahnya lapuk ditelan hutan.",
	},
	{
		subjudul = "KENAPA KERETA BERHENTI DI KM 20",
		isi = "Sejak kampung itu kosong, gangguannya pindah ke rel. Sudah sering masinis kereta malam mengaku melihat sosok setinggi tiang lampu berdiri diam di tengah rel berkabut, atau gerbong belakang yang tiba-tiba terlepas sendiri tepat di tikungan KM 20. Kemarin malam aku melihatnya sendiri—gerbong tua berhenti di depan pos tanpa lokomotif, lalu subuh-subuh sudah hilang begitu saja. Dan sekarang, suara langkah beratnya sudah terdengar dari gorong-gorong di bawah menara ini.",
	},
	{
		subjudul = "CARA KELUAR DARI SINI",
		isi = "Kabel telepon di Pos KM 20 sudah putus. Satu-satunya jalan panggil bantuan cuma lewat telepon darurat di meja lantai dua ini, tapi listrik menara mati dan pemancar di puncak rusak. Kunci gembok saluran bawah sudah kugantung di papan gantungan kunci di dinding ruangan ini:\n\n• Turun ke halaman samping menara, buka gembok tutup saluran besi, lalu masuk ke terowongan bawah tanah.\n• Nyalakan 6 generator di lorong labirin supaya listrik menara hidup lagi. Kalau dengar langkah berat atau napasnya mendekat, langsung sembunyi di lemari besi atau ceruk dinding—jangan berdiri di tengah lorong.\n• Begitu 6 generator menyala, ambil Modul Relai di Bengkel B-03, lalu lari secepatnya naik ke menara. Jangan menoleh ke belakang.\n• Pasang Modul Relai di puncak menara sampai lampu pemancar hijau, lalu turun lagi ke sini dan hubungi 0417 lewat telepon meja.",
	},
	{
		isi = "Jangan lama-lama di ruangan ini. Kalau ada yang mengetuk dari bawah sebelum bantuan datang, jangan pernah dibukakan.\n\n— Hadi, Penjaga Jalur KM 20",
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
pasangSkalaModalHP(modalTeleponMenara, 308, 400)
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
	local adaModal = modalKertasPin.Visible or modalKeypad.Visible or modalSuratDesa.Visible or modalBukuJaga.Visible or modalSuratIdentitas.Visible or modalTeleponMenara.Visible or (gui:FindFirstChild("ModalKabelListrikPuncak") and gui.ModalKabelListrikPuncak.Visible) or sedangCutsceneSeragam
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

-- ===================== MINIGAME 4 KABEL KOTAK LISTRIK PUNCAK (REALISTIS TANPA CARD/TEKS/CLOSE) =====================
local WARNA_KABEL_PUNCAK = {
	{ id = "merah", col = Color3.fromRGB(220, 44, 40), hi = Color3.fromRGB(255, 138, 128), lo = Color3.fromRGB(108, 16, 16) },
	{ id = "biru", col = Color3.fromRGB(40, 128, 236), hi = Color3.fromRGB(138, 200, 255), lo = Color3.fromRGB(16, 52, 116) },
	{ id = "kuning", col = Color3.fromRGB(234, 188, 36), hi = Color3.fromRGB(255, 242, 152), lo = Color3.fromRGB(122, 86, 10) },
	{ id = "hijau", col = Color3.fromRGB(44, 188, 94), hi = Color3.fromRGB(136, 248, 172), lo = Color3.fromRGB(16, 82, 36) },
}
local POLA_ACAK_KABEL = {
	{ 2, 1, 4, 3 },
	{ 2, 4, 1, 3 },
	{ 3, 1, 4, 2 },
	{ 4, 3, 2, 1 },
	{ 3, 4, 1, 2 },
	{ 4, 1, 2, 3 },
}

local function warnaSeqSilinder(cfg)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, cfg.lo),
		ColorSequenceKeypoint.new(0.24, cfg.hi),
		ColorSequenceKeypoint.new(0.56, cfg.col),
		ColorSequenceKeypoint.new(1.00, cfg.lo),
	})
end

local modalKabelPuncak = Instance.new("Frame", gui)
modalKabelPuncak.Name = "ModalKabelListrikPuncak"
modalKabelPuncak.Size = UDim2.fromScale(1, 1)
modalKabelPuncak.BackgroundColor3 = Color3.fromRGB(4, 5, 8)
modalKabelPuncak.BackgroundTransparency = 0.44
modalKabelPuncak.BorderSizePixel = 0
modalKabelPuncak.Active = true
modalKabelPuncak.Visible = false
modalKabelPuncak.ZIndex = 115

-- Langsung pelat kotak listrik logam gelap (tanpa card, tanpa judul, tanpa penjelasan, tanpa tombol close)
local panelKabelUtama = Instance.new("Frame", modalKabelPuncak)
panelKabelUtama.Name = "PanelKabelUtama"
panelKabelUtama.AnchorPoint = Vector2.new(0.5, 0.5)
panelKabelUtama.Position = UDim2.fromScale(0.5, 0.5)
panelKabelUtama.Size = UDim2.fromScale(0.76, 0.74)
panelKabelUtama.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
panelKabelUtama.BorderSizePixel = 0
panelKabelUtama.ClipsDescendants = true
panelKabelUtama.ZIndex = 116
Instance.new("UICorner", panelKabelUtama).CornerRadius = UDim.new(0, 14)
local arPanelKabel = Instance.new("UIAspectRatioConstraint", panelKabelUtama)
arPanelKabel.AspectRatio = 1.44
local szPanelKabel = Instance.new("UISizeConstraint", panelKabelUtama)
szPanelKabel.MinSize = Vector2.new(300, 208)
szPanelKabel.MaxSize = Vector2.new(640, 444)

local gradPelat = Instance.new("UIGradient", panelKabelUtama)
gradPelat.Rotation = 112
gradPelat.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(28, 31, 37)),
	ColorSequenceKeypoint.new(0.38, Color3.fromRGB(14, 16, 20)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(11, 13, 16)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(24, 27, 33)),
})
local stPanelKabel = Instance.new("UIStroke", panelKabelUtama)
stPanelKabel.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stPanelKabel.Color = Color3.fromRGB(64, 70, 80)
stPanelKabel.Thickness = 3.2

-- Rongga logam bagian dalam + alur tulang besi biar tampak nyata seperti box listrik asli
local ronggaPanel = Instance.new("Frame", panelKabelUtama)
ronggaPanel.Name = "RonggaPanel"
ronggaPanel.AnchorPoint = Vector2.new(0.5, 0.5)
ronggaPanel.Position = UDim2.fromScale(0.5, 0.5)
ronggaPanel.Size = UDim2.new(1, -14, 1, -14)
ronggaPanel.BackgroundColor3 = Color3.fromRGB(10, 12, 15)
ronggaPanel.BorderSizePixel = 0
ronggaPanel.ZIndex = 117
Instance.new("UICorner", ronggaPanel).CornerRadius = UDim.new(0, 9)
local stRongga = Instance.new("UIStroke", ronggaPanel)
stRongga.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stRongga.Color = Color3.fromRGB(36, 40, 48)
stRongga.Thickness = 1.5
local gradRongga = Instance.new("UIGradient", ronggaPanel)
gradRongga.Rotation = 90
gradRongga.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(15, 17, 21)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(9, 11, 14)),
	ColorSequenceKeypoint.new(0.84, Color3.fromRGB(8, 10, 13)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(18, 20, 25)),
})

-- Tekstur halus alur pelat baja & noda usang di latar kotak listrik
for rIdx = 1, 5 do
	local alur = Instance.new("Frame", ronggaPanel)
	alur.Name = "AlurBaja_" .. rIdx
	alur.AnchorPoint = Vector2.new(0.5, 0.5)
	alur.Position = UDim2.fromScale(0.24 + rIdx * 0.088, 0.5)
	alur.Size = UDim2.new(0, 6, 0.90, 0)
	alur.BackgroundColor3 = Color3.fromRGB(24, 27, 33)
	alur.BackgroundTransparency = 0.62
	alur.BorderSizePixel = 0
	alur.ZIndex = 117
	Instance.new("UICorner", alur).CornerRadius = UDim.new(1, 0)
end

-- 4 sekrup logam realistis di sudut pelat
local posSekrupSudut = {
	{ 0.032, 0.048, 32 },
	{ 0.968, 0.048, -22 },
	{ 0.032, 0.952, -40 },
	{ 0.968, 0.952, 18 },
}
for sIdx, sPos in ipairs(posSekrupSudut) do
	local ring = Instance.new("Frame", panelKabelUtama)
	ring.Name = "SekrupSudut_" .. sIdx
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(sPos[1], sPos[2])
	ring.Size = UDim2.fromOffset(14, 14)
	ring.BackgroundColor3 = Color3.fromRGB(8, 10, 12)
	ring.BorderSizePixel = 0
	ring.ZIndex = 128
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local kepala = Instance.new("Frame", ring)
	kepala.AnchorPoint = Vector2.new(0.5, 0.5)
	kepala.Position = UDim2.fromScale(0.5, 0.5)
	kepala.Size = UDim2.fromOffset(10, 10)
	kepala.BackgroundColor3 = Color3.fromRGB(118, 124, 134)
	kepala.BorderSizePixel = 0
	kepala.ZIndex = 129
	Instance.new("UICorner", kepala).CornerRadius = UDim.new(1, 0)
	local gSek = Instance.new("UIGradient", kepala)
	gSek.Rotation = 135
	gSek.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(172, 178, 190)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(92, 98, 108)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 52, 60)),
	})
	local celah1 = Instance.new("Frame", kepala)
	celah1.AnchorPoint = Vector2.new(0.5, 0.5)
	celah1.Position = UDim2.fromScale(0.5, 0.5)
	celah1.Size = UDim2.fromOffset(8, 2)
	celah1.Rotation = sPos[3]
	celah1.BackgroundColor3 = Color3.fromRGB(28, 31, 36)
	celah1.BorderSizePixel = 0
	celah1.ZIndex = 130
	local celah2 = Instance.new("Frame", kepala)
	celah2.AnchorPoint = Vector2.new(0.5, 0.5)
	celah2.Position = UDim2.fromScale(0.5, 0.5)
	celah2.Size = UDim2.fromOffset(8, 2)
	celah2.Rotation = sPos[3] + 90
	celah2.BackgroundColor3 = Color3.fromRGB(28, 31, 36)
	celah2.BorderSizePixel = 0
	celah2.ZIndex = 130
end

local ROW_Y = { 0.165, 0.388, 0.612, 0.835 }
local SEG_KUSUT = 9
local SEG_RAPI = 14
local SEG_DRAG = 9
local tombolKiriKabel = {}   -- [idxWarna] = { btn, blok, stroke, pin, kusutSegs, ujungTembaga, percikTunggal }
local tombolKananKabel = {}  -- [baris] = { btn, blok, stroke, sleeve, sleeveGrad, ring, ringGrad, holeStroke, kontak, pin, warnaIdx }
local garisTerpasang = {}    -- [idxWarna] = { segs, konektor }
local percikPersimpangan = {} -- [1] = merah+biru, [2] = kuning+hijau
local urutanKananAktif = { 2, 1, 4, 3 }
local tersambungMap = {}
local jumlahTersambung = 0
local pilihanKiriIdx = nil
local sedangSeretKabel = false
local sudahGeserSeret = false
local posisiMulaiSeret = Vector2.zero
local kunciSelesaiKabel = false

-- Helper bikin segmen kabel 3D silinder + bayangan
local function buatKumpulanSegmenKabel(parent, jumlah, cfgWarna, zBase, namaPrefix)
	local daftar = {}
	for s = 1, jumlah do
		local bay = Instance.new("Frame", parent)
		bay.Name = namaPrefix .. "_Bay_" .. s
		bay.AnchorPoint = Vector2.new(0.5, 0.5)
		bay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		bay.BackgroundTransparency = 0.54
		bay.BorderSizePixel = 0
		bay.Visible = false
		bay.ZIndex = zBase
		Instance.new("UICorner", bay).CornerRadius = UDim.new(1, 0)

		local seg = Instance.new("Frame", parent)
		seg.Name = namaPrefix .. "_Seg_" .. s
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		seg.BorderSizePixel = 0
		seg.Visible = false
		seg.ZIndex = zBase + 1
		Instance.new("UICorner", seg).CornerRadius = UDim.new(1, 0)

		local gr = Instance.new("UIGradient", seg)
		gr.Rotation = 90
		if cfgWarna then
			gr.Color = warnaSeqSilinder(cfgWarna)
		end
		daftar[s] = { seg = seg, bay = bay, grad = gr }
	end
	return daftar
end

local function buatUjungTembaga(parent, zBase, nama)
	local wadah = Instance.new("Frame", parent)
	wadah.Name = nama
	wadah.AnchorPoint = Vector2.new(0.5, 0.5)
	wadah.Size = UDim2.fromOffset(18, 12)
	wadah.BackgroundTransparency = 1
	wadah.BorderSizePixel = 0
	wadah.Visible = false
	wadah.ZIndex = zBase

	local inti = Instance.new("Frame", wadah)
	inti.AnchorPoint = Vector2.new(0, 0.5)
	inti.Position = UDim2.fromScale(0.15, 0.5)
	inti.Size = UDim2.fromOffset(9, 6)
	inti.BackgroundColor3 = Color3.fromRGB(216, 134, 68)
	inti.BorderSizePixel = 0
	inti.ZIndex = zBase + 1
	Instance.new("UICorner", inti).CornerRadius = UDim.new(1, 0)
	local gInti = Instance.new("UIGradient", inti)
	gInti.Rotation = 90
	gInti.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(134, 72, 28)),
		ColorSequenceKeypoint.new(0.32, Color3.fromRGB(255, 198, 134)),
		ColorSequenceKeypoint.new(0.68, Color3.fromRGB(204, 118, 52)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 56, 20)),
	})

	local sudutSerat = { -26, 2, 28 }
	for k, rot in ipairs(sudutSerat) do
		local serat = Instance.new("Frame", wadah)
		serat.AnchorPoint = Vector2.new(0, 0.5)
		serat.Position = UDim2.fromScale(0.45, 0.5 + (k - 2) * 0.12)
		serat.Size = UDim2.fromOffset(10, 2)
		serat.Rotation = rot
		serat.BackgroundColor3 = (k == 2) and Color3.fromRGB(246, 180, 112) or Color3.fromRGB(196, 114, 52)
		serat.BorderSizePixel = 0
		serat.ZIndex = zBase + 2
		Instance.new("UICorner", serat).CornerRadius = UDim.new(1, 0)
	end
	return wadah
end

local function evaluasiBezierKubik(p0, p1, p2, p3, t)
	local u = 1 - t
	return (u * u * u) * p0
		+ (3 * u * u * t) * p1
		+ (3 * u * t * t) * p2
		+ (t * t * t) * p3
end

local function aturKurvaKabel(daftarSeg, p0, p1, p2, p3, tebal, tampil)
	local n = #daftarSeg
	if not tampil then
		for s = 1, n do
			daftarSeg[s].seg.Visible = false
			daftarSeg[s].bay.Visible = false
		end
		return p3, 0
	end
	local base = panelKabelUtama.AbsolutePosition
	local prev = p0
	local lastAng = 0
	for s = 1, n do
		local t = s / n
		local cur = evaluasiBezierKubik(p0, p1, p2, p3, t)
		local x1, y1 = prev.X - base.X, prev.Y - base.Y
		local x2, y2 = cur.X - base.X, cur.Y - base.Y
		local dx, dy = x2 - x1, y2 - y1
		local len = math.max(3, math.sqrt(dx * dx + dy * dy))
		local ang = math.deg(math.atan2(dy, dx))
		lastAng = ang
		local mx, my = (x1 + x2) * 0.5, (y1 + y2) * 0.5
		local overlap = tebal * 0.56
		local item = daftarSeg[s]
		item.bay.Position = UDim2.fromOffset(mx, my + 4)
		item.bay.Size = UDim2.fromOffset(len + overlap + 1, tebal + 2)
		item.bay.Rotation = ang
		item.bay.Visible = true
		item.seg.Position = UDim2.fromOffset(mx, my)
		item.seg.Size = UDim2.fromOffset(len + overlap, tebal)
		item.seg.Rotation = ang
		item.seg.Visible = true
		prev = cur
	end
	return p3, lastAng
end

-- Kabel drag 3D elastis + ujung tembaga saat menyeret
local segsDrag = buatKumpulanSegmenKabel(panelKabelUtama, SEG_DRAG, WARNA_KABEL_PUNCAK[1], 125, "Drag")
local ujungTembagaDrag = buatUjungTembaga(panelKabelUtama, 127, "UjungTembagaDrag")

local function sembunyikanDragKabel()
	aturKurvaKabel(segsDrag, Vector2.zero, Vector2.zero, Vector2.zero, Vector2.zero, 12, false)
	ujungTembagaDrag.Visible = false
end

local function pusatGui(obj)
	return obj.AbsolutePosition + obj.AbsoluteSize * 0.5
end

local function tebalKabelDinamis()
	local h = panelKabelUtama.AbsoluteSize.Y
	if h <= 0 then return 12 end
	return math.clamp(math.floor(h * 0.036 + 0.5), 9, 16)
end

-- Kilatan korslet di titik salah sambung
local kilatSalah = Instance.new("Frame", panelKabelUtama)
kilatSalah.Name = "KilatSalah"
kilatSalah.AnchorPoint = Vector2.new(0.5, 0.5)
kilatSalah.Size = UDim2.fromOffset(42, 42)
kilatSalah.BackgroundColor3 = Color3.fromRGB(255, 242, 166)
kilatSalah.BackgroundTransparency = 0.15
kilatSalah.BorderSizePixel = 0
kilatSalah.Visible = false
kilatSalah.ZIndex = 135
Instance.new("UICorner", kilatSalah).CornerRadius = UDim.new(1, 0)
local intiKilatSalah = Instance.new("Frame", kilatSalah)
intiKilatSalah.AnchorPoint = Vector2.new(0.5, 0.5)
intiKilatSalah.Position = UDim2.fromScale(0.5, 0.5)
intiKilatSalah.Size = UDim2.fromOffset(20, 20)
intiKilatSalah.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
intiKilatSalah.BorderSizePixel = 0
intiKilatSalah.ZIndex = 136
Instance.new("UICorner", intiKilatSalah).CornerRadius = UDim.new(1, 0)

-- Efek percikan konslet di 2 titik persimpangan kabel kusut (Merah+Biru dan Kuning+Hijau)
local function buatWadahPercik(nama, zBase)
	local w = Instance.new("Frame", panelKabelUtama)
	w.Name = nama
	w.AnchorPoint = Vector2.new(0.5, 0.5)
	w.Size = UDim2.fromOffset(30, 30)
	w.BackgroundTransparency = 1
	w.Visible = false
	w.ZIndex = zBase

	local halo = Instance.new("Frame", w)
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromScale(0.5, 0.5)
	halo.Size = UDim2.fromOffset(26, 26)
	halo.BackgroundColor3 = Color3.fromRGB(255, 208, 96)
	halo.BackgroundTransparency = 0.55
	halo.BorderSizePixel = 0
	halo.ZIndex = zBase
	Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)

	local inti = Instance.new("Frame", w)
	inti.AnchorPoint = Vector2.new(0.5, 0.5)
	inti.Position = UDim2.fromScale(0.5, 0.5)
	inti.Size = UDim2.fromOffset(10, 10)
	inti.BackgroundColor3 = Color3.fromRGB(255, 252, 224)
	inti.BorderSizePixel = 0
	inti.ZIndex = zBase + 1
	Instance.new("UICorner", inti).CornerRadius = UDim.new(1, 0)

	local sinar = {}
	for r = 1, 3 do
		local g = Instance.new("Frame", w)
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5)
		g.Size = UDim2.fromOffset(18, 2)
		g.Rotation = (r - 1) * 60 + 15
		g.BackgroundColor3 = Color3.fromRGB(255, 238, 148)
		g.BorderSizePixel = 0
		g.ZIndex = zBase + 1
		Instance.new("UICorner", g).CornerRadius = UDim.new(1, 0)
		sinar[r] = g
	end
	return { wadah = w, halo = halo, inti = inti, sinar = sinar }
end

percikPersimpangan[1] = buatWadahPercik("PercikAtas", 129)
percikPersimpangan[2] = buatWadahPercik("PercikBawah", 129)

local function gambarUlangKabelKusut()
	local base = panelKabelUtama.AbsolutePosition
	local sz = panelKabelUtama.AbsoluteSize
	if sz.X < 40 or sz.Y < 40 then return end
	local tebal = tebalKabelDinamis()

	-- Titik pertemuan konslet atas (Merah & Biru) dan bawah (Kuning & Hijau)
	local titikTemu = {
		[1] = base + Vector2.new(sz.X * 0.362, sz.Y * ((ROW_Y[1] + ROW_Y[2]) * 0.5 - 0.008)),
		[2] = base + Vector2.new(sz.X * 0.354, sz.Y * ((ROW_Y[1] + ROW_Y[2]) * 0.5 + 0.006)),
		[3] = base + Vector2.new(sz.X * 0.362, sz.Y * ((ROW_Y[3] + ROW_Y[4]) * 0.5 - 0.008)),
		[4] = base + Vector2.new(sz.X * 0.354, sz.Y * ((ROW_Y[3] + ROW_Y[4]) * 0.5 + 0.006)),
	}

	for i = 1, 4 do
		local info = tombolKiriKabel[i]
		if info then
			local sembunyi = tersambungMap[i] or (sedangSeretKabel and sudahGeserSeret and pilihanKiriIdx == i)
			if sembunyi then
				aturKurvaKabel(info.kusutSegs, Vector2.zero, Vector2.zero, Vector2.zero, Vector2.zero, tebal, false)
				info.ujungTembaga.Visible = false
			else
				local p0 = pusatGui(info.pin)
				local p3 = titikTemu[i]
				local dx = p3.X - p0.X
				local arah = (i == 1 or i == 3) and 1 or -1
				local p1 = p0 + Vector2.new(dx * 0.44, arah * sz.Y * 0.015)
				local p2 = p3 + Vector2.new(-dx * 0.38, -arah * sz.Y * 0.020)
				local tipPos, tipAng = aturKurvaKabel(info.kusutSegs, p0, p1, p2, p3, tebal, true)
				info.ujungTembaga.Position = UDim2.fromOffset(tipPos.X - base.X, tipPos.Y - base.Y)
				info.ujungTembaga.Rotation = tipAng
				info.ujungTembaga.Visible = true
			end
		end
	end

	-- Posisikan 2 titik percikan persimpangan
	local midAtas = (titikTemu[1] + titikTemu[2]) * 0.5
	percikPersimpangan[1].wadah.Position = UDim2.fromOffset(midAtas.X - base.X + 4, midAtas.Y - base.Y)
	local midBawah = (titikTemu[3] + titikTemu[4]) * 0.5
	percikPersimpangan[2].wadah.Position = UDim2.fromOffset(midBawah.X - base.X + 4, midBawah.Y - base.Y)
end

local function gambarUlangKabelTerpasang()
	local base = panelKabelUtama.AbsolutePosition
	local sz = panelKabelUtama.AbsoluteSize
	if sz.X < 40 or sz.Y < 40 then return end
	local tebal = tebalKabelDinamis()

	for idxWarna = 1, 4 do
		local g = garisTerpasang[idxWarna]
		if tersambungMap[idxWarna] then
			local infoKiri = tombolKiriKabel[idxWarna]
			local infoKanan = nil
			for baris = 1, 4 do
				if tombolKananKabel[baris].warnaIdx == idxWarna then
					infoKanan = tombolKananKabel[baris]
					break
				end
			end
			if infoKiri and infoKanan and g then
				local p0 = pusatGui(infoKiri.pin)
				local p3 = pusatGui(infoKanan.pin)
				local dx = p3.X - p0.X
				local p1 = p0 + Vector2.new(dx * 0.36, 0)
				local p2 = p3 - Vector2.new(dx * 0.36, 0)
				aturKurvaKabel(g.segs, p0, p1, p2, p3, tebal, true)
			end
		elseif g then
			aturKurvaKabel(g.segs, Vector2.zero, Vector2.zero, Vector2.zero, Vector2.zero, tebal, false)
		end
	end
end

local function gambarUlangSemuaKabel()
	gambarUlangKabelKusut()
	gambarUlangKabelTerpasang()
end

panelKabelUtama:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if modalKabelPuncak.Visible then
		gambarUlangSemuaKabel()
	end
end)
panelKabelUtama:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
	if modalKabelPuncak.Visible then
		gambarUlangSemuaKabel()
	end
end)

local function perbaruiSorotanKiri()
	for i = 1, 4 do
		local info = tombolKiriKabel[i]
		if info then
			if tersambungMap[i] then
				info.stroke.Color = Color3.fromRGB(78, 176, 108)
				info.stroke.Thickness = 1.7
			elseif i == pilihanKiriIdx then
				info.stroke.Color = Color3.fromRGB(238, 242, 250)
				info.stroke.Thickness = 2.4
			else
				info.stroke.Color = Color3.fromRGB(76, 82, 94)
				info.stroke.Thickness = 1.5
			end
		end
	end
end

local function pilihKiriKabel(idxWarna)
	if kunciSelesaiKabel or tersambungMap[idxWarna] then return end
	pilihanKiriIdx = idxWarna
	perbaruiSorotanKiri()
	sndKlikTombol.PlaybackSpeed = 1.15
	sndKlikTombol.Volume = 0.42
	sndKlikTombol:Play()
end

local function sambungkanKeBarisKanan(barisKanan)
	if kunciSelesaiKabel or not pilihanKiriIdx then return end
	local infoKanan = tombolKananKabel[barisKanan]
	if not infoKanan then return end
	local targetWarna = infoKanan.warnaIdx
	if tersambungMap[targetWarna] then return end

	if pilihanKiriIdx == targetWarna then
		tersambungMap[pilihanKiriIdx] = true
		jumlahTersambung += 1
		infoKanan.kontak.Visible = true
		infoKanan.stroke.Color = Color3.fromRGB(78, 176, 108)
		infoKanan.stroke.Thickness = 1.7
		pilihanKiriIdx = nil
		sedangSeretKabel = false
		sudahGeserSeret = false
		sembunyikanDragKabel()
		perbaruiSorotanKiri()
		gambarUlangSemuaKabel()

		sndKunciBuka.TimePosition = 0
		sndKunciBuka.PlaybackSpeed = 1.05 + jumlahTersambung * 0.08
		sndKunciBuka:Play()

		if jumlahTersambung >= 4 then
			kunciSelesaiKabel = true
			percikPersimpangan[1].wadah.Visible = false
			percikPersimpangan[2].wadah.Visible = false
			stPanelKabel.Color = Color3.fromRGB(68, 224, 122)
			task.delay(0.58, function()
				modalKabelPuncak.Visible = false
				kunciSelesaiKabel = false
				stPanelKabel.Color = Color3.fromRGB(64, 70, 80)
				remoteCerita:FireServer("selesai_kabel_puncak")
			end)
		end
	else
		-- Salah warna: kilat korslet visual + suara listrik + getar singkat pelat (tanpa teks)
		pilihanKiriIdx = nil
		sedangSeretKabel = false
		sudahGeserSeret = false
		sembunyikanDragKabel()
		perbaruiSorotanKiri()
		gambarUlangKabelKusut()

		local pSalah = pusatGui(infoKanan.pin) - panelKabelUtama.AbsolutePosition
		kilatSalah.Position = UDim2.fromOffset(pSalah.X, pSalah.Y)
		kilatSalah.Visible = true
		stPanelKabel.Color = Color3.fromRGB(238, 72, 60)

		local sZ = Instance.new("Sound", SoundService)
		sZ.SoundId = "rbxassetid://9119992790"
		sZ.Volume = 0.58; sZ.PlaybackSpeed = 1.48
		sZ:Play()
		game:GetService("Debris"):AddItem(sZ, 0.9)

		task.spawn(function()
			local ofs = { 6, -6, 4, -4, 2, 0 }
			for _, dx in ipairs(ofs) do
				panelKabelUtama.Position = UDim2.new(0.5, dx, 0.5, 0)
				task.wait(0.032)
			end
			panelKabelUtama.Position = UDim2.fromScale(0.5, 0.5)
			kilatSalah.Visible = false
			if not kunciSelesaiKabel then
				stPanelKabel.Color = Color3.fromRGB(64, 70, 80)
			end
		end)
	end
end

-- Helper bikin blok terminal logam industrial + baut tanam (kiri & kanan)
local function buatBlokTerminalLogam(parent, nama, anchorX, posX, y, sisiBautX)
	local blok = Instance.new("Frame", parent)
	blok.Name = nama
	blok.AnchorPoint = Vector2.new(anchorX, 0.5)
	blok.Position = UDim2.fromScale(posX, y)
	blok.Size = UDim2.fromScale(0.142, 0.185)
	blok.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
	blok.BorderSizePixel = 0
	blok.ZIndex = 119
	Instance.new("UICorner", blok).CornerRadius = UDim.new(0, 8)
	local gBlok = Instance.new("UIGradient", blok)
	gBlok.Rotation = 90
	gBlok.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(64, 69, 79)),
		ColorSequenceKeypoint.new(0.18, Color3.fromRGB(48, 52, 60)),
		ColorSequenceKeypoint.new(0.84, Color3.fromRGB(34, 37, 44)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(24, 27, 32)),
	})
	local st = Instance.new("UIStroke", blok)
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Color = Color3.fromRGB(76, 82, 94)
	st.Thickness = 1.5

	-- Lubang baut bundar logam tertanam seperti referensi
	local lubang = Instance.new("Frame", blok)
	lubang.Name = "LubangBaut"
	lubang.AnchorPoint = Vector2.new(0.5, 0.5)
	lubang.Position = UDim2.fromScale(sisiBautX, 0.5)
	lubang.Size = UDim2.fromScale(0.36, 0.36)
	lubang.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
	lubang.BorderSizePixel = 0
	lubang.ZIndex = 120
	Instance.new("UIAspectRatioConstraint", lubang).AspectRatio = 1
	Instance.new("UICorner", lubang).CornerRadius = UDim.new(1, 0)
	local stLub = Instance.new("UIStroke", lubang)
	stLub.Color = Color3.fromRGB(124, 130, 142)
	stLub.Thickness = 1.8
	local dalamLub = Instance.new("Frame", lubang)
	dalamLub.AnchorPoint = Vector2.new(0.5, 0.5)
	dalamLub.Position = UDim2.fromScale(0.5, 0.5)
	dalamLub.Size = UDim2.fromScale(0.54, 0.54)
	dalamLub.BackgroundColor3 = Color3.fromRGB(8, 9, 12)
	dalamLub.BorderSizePixel = 0
	dalamLub.ZIndex = 121
	Instance.new("UICorner", dalamLub).CornerRadius = UDim.new(1, 0)

	return blok, st
end

-- Buat 4 terminal kiri, 4 kabel kusut melengkung + ujung tembaga, 4 kabel terpasang 3D, dan 4 terminal kanan + cincin konektor
for i = 1, 4 do
	local cfg = WARNA_KABEL_PUNCAK[i]
	local y = ROW_Y[i]

	-- Kabel terpasang 3D (Bezier mulus dengan bayangan)
	garisTerpasang[i] = {
		segs = buatKumpulanSegmenKabel(panelKabelUtama, SEG_RAPI, cfg, 122 + (i % 2), "Terpasang_" .. cfg.id),
	}

	-- Blok terminal kiri + lubang baut kiri + karet pangkal kabel (gland)
	local blokL, stL = buatBlokTerminalLogam(panelKabelUtama, "BlokKiri_" .. cfg.id, 0, 0.056, y, 0.36)
	local glandL = Instance.new("Frame", blokL)
	glandL.Name = "Kelenjar"
	glandL.AnchorPoint = Vector2.new(0.5, 0.5)
	glandL.Position = UDim2.fromScale(0.95, 0.5)
	glandL.Size = UDim2.fromOffset(10, 18)
	glandL.BackgroundColor3 = Color3.fromRGB(26, 28, 34)
	glandL.BorderSizePixel = 0
	glandL.ZIndex = 121
	Instance.new("UICorner", glandL).CornerRadius = UDim.new(0, 3)
	local stGl = Instance.new("UIStroke", glandL)
	stGl.Color = Color3.fromRGB(72, 78, 88); stGl.Thickness = 1

	local pinL = Instance.new("Frame", blokL)
	pinL.Name = "Pin"
	pinL.AnchorPoint = Vector2.new(0.5, 0.5)
	pinL.Position = UDim2.fromScale(0.96, 0.5)
	pinL.Size = UDim2.fromOffset(6, 6)
	pinL.BackgroundTransparency = 1
	pinL.ZIndex = 122

	-- Kabel kusut melengkung + ujung tembaga terbuka
	local kusutSegs = buatKumpulanSegmenKabel(panelKabelUtama, SEG_KUSUT, cfg, 120 + (i % 2), "Kusut_" .. cfg.id)
	local ujungTembaga = buatUjungTembaga(panelKabelUtama, 125 + (i % 2), "Tembaga_" .. cfg.id)

	-- Area klik/seret transparan luas mencakup blok terminal kiri & kabelnya
	local btnL = Instance.new("TextButton", panelKabelUtama)
	btnL.Name = "Kiri_" .. cfg.id
	btnL.AnchorPoint = Vector2.new(0, 0.5)
	btnL.Position = UDim2.fromScale(0.045, y)
	btnL.Size = UDim2.fromScale(0.34, 0.205)
	btnL.BackgroundTransparency = 1
	btnL.Text = ""
	btnL.AutoButtonColor = false
	btnL.Modal = true
	btnL.ZIndex = 132

	tombolKiriKabel[i] = {
		btn = btnL,
		blok = blokL,
		stroke = stL,
		pin = pinL,
		kusutSegs = kusutSegs,
		ujungTembaga = ujungTembaga,
	}

	btnL.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pilihKiriKabel(i)
			if pilihanKiriIdx == i then
				sedangSeretKabel = true
				sudahGeserSeret = false
				posisiMulaiSeret = Vector2.new(inp.Position.X, inp.Position.Y)
				local seq = warnaSeqSilinder(cfg)
				for _, sItem in ipairs(segsDrag) do
					sItem.grad.Color = seq
				end
			end
		end
	end)
	btnL.Activated:Connect(function()
		pilihKiriKabel(i)
	end)

	-- Blok terminal kanan + lubang baut kanan + selongsong warna + ring-lug konektor seperti referensi
	local blokR, stR = buatBlokTerminalLogam(panelKabelUtama, "BlokKanan_" .. i, 1, 0.944, y, 0.64)

	local baySel = Instance.new("Frame", panelKabelUtama)
	baySel.AnchorPoint = Vector2.new(1, 0.5)
	baySel.Position = UDim2.new(0.845, 0, y, 4)
	baySel.Size = UDim2.fromScale(0.115, 0.042)
	baySel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	baySel.BackgroundTransparency = 0.54
	baySel.BorderSizePixel = 0
	baySel.ZIndex = 120
	Instance.new("UICorner", baySel).CornerRadius = UDim.new(1, 0)

	local selongsongR = Instance.new("Frame", panelKabelUtama)
	selongsongR.Name = "SelongsongKanan_" .. i
	selongsongR.AnchorPoint = Vector2.new(1, 0.5)
	selongsongR.Position = UDim2.fromScale(0.845, y)
	selongsongR.Size = UDim2.fromScale(0.112, 0.038)
	selongsongR.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	selongsongR.BorderSizePixel = 0
	selongsongR.ZIndex = 121
	Instance.new("UICorner", selongsongR).CornerRadius = UDim.new(1, 0)
	local gradSelR = Instance.new("UIGradient", selongsongR)
	gradSelR.Rotation = 90
	gradSelR.Color = warnaSeqSilinder(cfg)

	local cincinR = Instance.new("Frame", panelKabelUtama)
	cincinR.Name = "CincinKanan_" .. i
	cincinR.AnchorPoint = Vector2.new(0.5, 0.5)
	cincinR.Position = UDim2.fromScale(0.735, y)
	cincinR.Size = UDim2.fromScale(0.056, 0.056)
	cincinR.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	cincinR.BorderSizePixel = 0
	cincinR.ZIndex = 124
	Instance.new("UIAspectRatioConstraint", cincinR).AspectRatio = 1
	Instance.new("UICorner", cincinR).CornerRadius = UDim.new(1, 0)
	local gradCincinR = Instance.new("UIGradient", cincinR)
	gradCincinR.Rotation = 120
	gradCincinR.Color = warnaSeqSilinder(cfg)
	local stCincinR = Instance.new("UIStroke", cincinR)
	stCincinR.Color = Color3.fromRGB(22, 24, 30); stCincinR.Thickness = 1.4

	local lubangCincin = Instance.new("Frame", cincinR)
	lubangCincin.AnchorPoint = Vector2.new(0.5, 0.5)
	lubangCincin.Position = UDim2.fromScale(0.5, 0.5)
	lubangCincin.Size = UDim2.fromScale(0.46, 0.46)
	lubangCincin.BackgroundColor3 = Color3.fromRGB(10, 12, 15)
	lubangCincin.BorderSizePixel = 0
	lubangCincin.ZIndex = 125
	Instance.new("UICorner", lubangCincin).CornerRadius = UDim.new(1, 0)
	local stLubCincin = Instance.new("UIStroke", lubangCincin)
	stLubCincin.Color = Color3.fromRGB(168, 174, 184); stLubCincin.Thickness = 1.1

	-- Pin kuningan/tembaga menyala saat tersambung rapi
	local kontakR = Instance.new("Frame", cincinR)
	kontakR.Name = "KontakAktif"
	kontakR.AnchorPoint = Vector2.new(0.5, 0.5)
	kontakR.Position = UDim2.fromScale(0.5, 0.5)
	kontakR.Size = UDim2.fromScale(0.56, 0.56)
	kontakR.BackgroundColor3 = Color3.fromRGB(246, 198, 112)
	kontakR.BorderSizePixel = 0
	kontakR.Visible = false
	kontakR.ZIndex = 126
	Instance.new("UICorner", kontakR).CornerRadius = UDim.new(1, 0)

	-- Area klik/lepas seret transparan luas mencakup cincin konektor & blok kanan
	local btnR = Instance.new("TextButton", panelKabelUtama)
	btnR.Name = "Kanan_" .. i
	btnR.AnchorPoint = Vector2.new(1, 0.5)
	btnR.Position = UDim2.fromScale(0.955, y)
	btnR.Size = UDim2.fromScale(0.275, 0.205)
	btnR.BackgroundTransparency = 1
	btnR.Text = ""
	btnR.AutoButtonColor = false
	btnR.Modal = true
	btnR.ZIndex = 132

	tombolKananKabel[i] = {
		btn = btnR,
		blok = blokR,
		stroke = stR,
		sleeveGrad = gradSelR,
		ringGrad = gradCincinR,
		kontak = kontakR,
		pin = cincinR,
		warnaIdx = i,
	}

	btnR.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			sambungkanKeBarisKanan(i)
		end
	end)
	btnR.Activated:Connect(function()
		sambungkanKeBarisKanan(i)
	end)
end

-- Drag kabel 3D elastis untuk mouse & layar sentuh HP
UserInputService.InputChanged:Connect(function(inp)
	if not modalKabelPuncak.Visible or not sedangSeretKabel or not pilihanKiriIdx then return end
	if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
		local curPos = Vector2.new(inp.Position.X, inp.Position.Y)
		if not sudahGeserSeret and (curPos - posisiMulaiSeret).Magnitude >= 8 then
			sudahGeserSeret = true
			gambarUlangKabelKusut()
		end
		if sudahGeserSeret then
			local infoKiri = tombolKiriKabel[pilihanKiriIdx]
			if infoKiri then
				local p0 = pusatGui(infoKiri.pin)
				local p3 = curPos
				local dx = math.max(36, math.abs(p3.X - p0.X))
				local p1 = p0 + Vector2.new(dx * 0.35, 0)
				local p2 = p3 + Vector2.new(-dx * 0.28, 12)
				local tipPos, tipAng = aturKurvaKabel(segsDrag, p0, p1, p2, p3, tebalKabelDinamis(), true)
				local base = panelKabelUtama.AbsolutePosition
				ujungTembagaDrag.Position = UDim2.fromOffset(tipPos.X - base.X, tipPos.Y - base.Y)
				ujungTembagaDrag.Rotation = tipAng
				ujungTembagaDrag.Visible = true
			end
		end
	end
end)

UserInputService.InputEnded:Connect(function(inp)
	if not modalKabelPuncak.Visible or not sedangSeretKabel then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		local wasDragged = sudahGeserSeret
		sedangSeretKabel = false
		sudahGeserSeret = false
		sembunyikanDragKabel()
		local px, py = inp.Position.X, inp.Position.Y
		for baris = 1, 4 do
			local b = tombolKananKabel[baris].btn
			local bp, bs = b.AbsolutePosition, b.AbsoluteSize
			if px >= bp.X - 20 and px <= bp.X + bs.X + 20 and py >= bp.Y - 12 and py <= bp.Y + bs.Y + 12 then
				sambungkanKeBarisKanan(baris)
				return
			end
		end
		if wasDragged then
			pilihanKiriIdx = nil
			perbaruiSorotanKiri()
		end
		gambarUlangKabelKusut()
	end
end)

-- Animasi percikan listrik konslet di titik pertemuan kabel kusut (Merah+Biru dan Kuning+Hijau)
task.spawn(function()
	local f = 0
	while true do
		task.wait(0.11)
		if modalKabelPuncak.Visible and not kunciSelesaiKabel then
			f += 1
			local pasangan = { { 1, 2 }, { 3, 4 } }
			for pIdx, pair in ipairs(pasangan) do
				local prc = percikPersimpangan[pIdx]
				local aBebas = not tersambungMap[pair[1]] and not (sedangSeretKabel and sudahGeserSeret and pilihanKiriIdx == pair[1])
				local bBebas = not tersambungMap[pair[2]] and not (sedangSeretKabel and sudahGeserSeret and pilihanKiriIdx == pair[2])
				if aBebas and bBebas then
					local nyala = ((f + pIdx * 2) % 3 ~= 0)
					prc.wadah.Visible = nyala
					if nyala then
						local besar = ((f + pIdx) % 2 == 0)
						prc.halo.Size = besar and UDim2.fromOffset(30, 30) or UDim2.fromOffset(18, 18)
						prc.inti.Size = besar and UDim2.fromOffset(11, 11) or UDim2.fromOffset(7, 7)
						for r, sBar in ipairs(prc.sinar) do
							sBar.Rotation = (f * 37 + r * 58 + pIdx * 25) % 180
							sBar.Size = besar and UDim2.fromOffset(22, 2) or UDim2.fromOffset(13, 2)
						end
					end
				else
					prc.wadah.Visible = false
				end
			end
		end
	end
end)

local function bukaModalKabelPuncak()
	if kunciSelesaiKabel then return end
	tersambungMap = {}
	jumlahTersambung = 0
	pilihanKiriIdx = nil
	sedangSeretKabel = false
	sudahGeserSeret = false
	sembunyikanDragKabel()
	kilatSalah.Visible = false
	stPanelKabel.Color = Color3.fromRGB(64, 70, 80)
	panelKabelUtama.Position = UDim2.fromScale(0.5, 0.5)

	urutanKananAktif = POLA_ACAK_KABEL[math.random(1, #POLA_ACAK_KABEL)]
	for i = 1, 4 do
		local wIdx = urutanKananAktif[i]
		local cfgR = WARNA_KABEL_PUNCAK[wIdx]
		local seqR = warnaSeqSilinder(cfgR)
		local infoR = tombolKananKabel[i]
		infoR.warnaIdx = wIdx
		infoR.sleeveGrad.Color = seqR
		infoR.ringGrad.Color = seqR
		infoR.kontak.Visible = false
		infoR.stroke.Color = Color3.fromRGB(76, 82, 94)
		infoR.stroke.Thickness = 1.5
	end
	perbaruiSorotanKiri()
	modalKabelPuncak.Visible = true
	task.defer(function()
		if modalKabelPuncak.Visible then
			gambarUlangSemuaKabel()
		end
	end)
end

modalKabelPuncak:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalBab9)

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "reset_state_bab_admin" then
		akhiriCutsceneSeragam(false)
		modalKertasPin.Visible = false
		modalKeypad.Visible = false
		modalSuratDesa.Visible = false
		modalBukuJaga.Visible = false
		modalSuratIdentitas.Visible = false
		modalTeleponMenara.Visible = false
		modalKabelPuncak.Visible = false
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
			if not ketikCutsceneLemari(myId, "Aku : Petugas yang jaga Pos KM 20… sudah meninggal sejak 2019? Dan seragamnya masih disimpan di sini…", 3.2) then return end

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
		sndNadaTelLokal:Stop()
		local sRing = Instance.new("Sound")
		sRing.SoundId = "rbxassetid://9119452434"
		sRing.Volume = 0.52
		sRing.PlaybackSpeed = 1.0
		sRing.Looped = false
		sRing.Parent = SoundService
		sRing:Play()
		task.delay(1.40, function()
			if sRing and sRing.Parent then
				sRing:Stop()
				sRing:Destroy()
			end
			sndNadaTelLokal:Stop()
			local sPick = Instance.new("Sound")
			sPick.SoundId = "rbxasset://sounds/switch.wav"
			sPick.Volume = 0.65
			sPick.Parent = SoundService
			sPick:Play()
			game:GetService("Debris"):AddItem(sPick, 1.0)
		end)
	elseif aksi == "buka_puzzle_kabel_puncak" then
		bukaModalKabelPuncak()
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
		modalKeypad.Visible = false; modalKertasPin.Visible = false; modalSuratDesa.Visible = false; modalBukuJaga.Visible = false; modalSuratIdentitas.Visible = false; modalTeleponMenara.Visible = false; modalKabelPuncak.Visible = false
		btnBacaUlang.Visible = false
	end
end)

-- Bantuan traksi agar berjalan naik/diam di RampTanggaDalam Menara tidak pernah kepleset/tersangkut
do
	local rpTanggaDalam = RaycastParams.new()
	rpTanggaDalam.FilterType = Enum.RaycastFilterType.Exclude
	rpTanggaDalam.RespectCanCollide = true
	RunService.Heartbeat:Connect(function()
		local kar = pemain.Character
		if not kar then return end
		local hrp = kar:FindFirstChild("HumanoidRootPart")
		local hum = kar:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) or hum.Health <= 0 or hum.Sit then return end
		local st = hum:GetState()
		if st ~= Enum.HumanoidStateType.Running and st ~= Enum.HumanoidStateType.Climbing and st ~= Enum.HumanoidStateType.Landed then
			return
		end
		rpTanggaDalam.FilterDescendantsInstances = { kar }
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -5.2, 0), rpTanggaDalam)
		if hit and hit.Instance and hit.Instance.Name == "RampTanggaDalam" then
			hum.MaxSlopeAngle = 89
			local rampLook = hit.Instance.CFrame.LookVector
			local horiz = Vector3.new(rampLook.X, 0, rampLook.Z)
			if horiz.Magnitude > 0.01 then horiz = horiz.Unit end
			local moveDir = hum.MoveDirection
			if moveDir.Magnitude > 0.08 then
				if moveDir:Dot(horiz) > 0.20 then
					local laju = math.max(hum.WalkSpeed * 1.15, 14.5)
					hrp.AssemblyLinearVelocity = rampLook * laju + Vector3.new(moveDir.X * 4.5, 0, 0)
				end
			else
				local v = hrp.AssemblyLinearVelocity
				if v.Y < 0.25 and v.Magnitude < 6.0 then
					hrp.AssemblyLinearVelocity = Vector3.zero
				end
			end
		end
	end)
end

