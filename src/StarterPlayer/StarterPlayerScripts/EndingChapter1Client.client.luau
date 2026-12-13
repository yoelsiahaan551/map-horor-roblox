-- EndingChapter1Client: Cutscene Ending Chapter 1 (Layar Gelap -> 1 Petugas Baju Kuning Menyoroti Senter & Kebingungan ->
-- Setan Mencekik & Menarik Kepala Petugas dengan 2 Tangan di Belakang -> Pintu Tertutup Sendiri & Player Dikunci -> TAMAT!)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local pemain = Players.LocalPlayer
local pGui = pemain:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteCerita = remotes:WaitForChild("AksiCeritaPos")

-- Sound IDs terverifikasi yang digunakan di seluruh game
local SFX_LANGKAH_RINGAN = "rbxasset://sounds/action_footsteps_plastic.mp3"
local SFX_RADIO_STATIS = "rbxassetid://9116604303"
local SFX_STING_HOROR = "rbxassetid://9043338333"
local SFX_TERIAK_1 = "rbxassetid://9043346352"
local SFX_TERIAK_2 = "rbxassetid://9043346336"
local SFX_BOOM_BERAT = "rbxassetid://9125404769"
local SFX_PINTU_BANTING = "rbxassetid://9119992790"
local SFX_KUNCI_KLAK = "rbxassetid://9119713951"
local SFX_SWITCH_KLIK = "rbxasset://sounds/switch.wav"
local SFX_DETAK = "rbxasset://sounds/action_jump_land.mp3"

local function mainkanSfx(id, vol, spd, dur, timePos)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.7
	s.PlaybackSpeed = spd or 1.0
	if timePos and timePos > 0 then s.TimePosition = timePos end
	s.Parent = SoundService
	s:Play()
	Debris:AddItem(s, dur or 3.5)
	return s
end

-- =====================================================================
-- UI ENDING CUTSCENE (Letterbox, Layar Gelap, Subtitle Dialog, & TAMAT!)
-- =====================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "EndingChapter1Gui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 140
gui.Parent = pGui

local barAtas = Instance.new("Frame", gui)
barAtas.Name = "BarSinemaAtas"
barAtas.Size = UDim2.fromScale(1, 0)
barAtas.Position = UDim2.fromScale(0, 0)
barAtas.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
barAtas.BorderSizePixel = 0
barAtas.Visible = false
barAtas.ZIndex = 10

local barBawah = Instance.new("Frame", gui)
barBawah.Name = "BarSinemaBawah"
barBawah.AnchorPoint = Vector2.new(0, 1)
barBawah.Size = UDim2.fromScale(1, 0)
barBawah.Position = UDim2.fromScale(0, 1)
barBawah.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
barBawah.BorderSizePixel = 0
barBawah.Visible = false
barBawah.ZIndex = 10

local layarGelap = Instance.new("Frame", gui)
layarGelap.Name = "LayarGelapEnding"
layarGelap.Size = UDim2.fromScale(1, 1)
layarGelap.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
layarGelap.BackgroundTransparency = 1
layarGelap.BorderSizePixel = 0
layarGelap.Visible = false
layarGelap.ZIndex = 20

local flashMerah = Instance.new("Frame", gui)
flashMerah.Name = "FlashMerahEnding"
flashMerah.Size = UDim2.fromScale(1, 1)
flashMerah.BackgroundColor3 = Color3.fromRGB(165, 8, 12)
flashMerah.BackgroundTransparency = 1
flashMerah.BorderSizePixel = 0
flashMerah.Visible = false
flashMerah.ZIndex = 18

local teksTransisi = Instance.new("TextLabel", layarGelap)
teksTransisi.Name = "TeksTransisiEnding"
teksTransisi.AnchorPoint = Vector2.new(0.5, 0.5)
teksTransisi.Position = UDim2.fromScale(0.5, 0.5)
teksTransisi.Size = UDim2.new(0.8, 0, 0, 56)
teksTransisi.BackgroundTransparency = 1
teksTransisi.Font = Enum.Font.GothamMedium
teksTransisi.TextSize = 28
teksTransisi.TextColor3 = Color3.fromRGB(238, 232, 224)
teksTransisi.ZIndex = 25
teksTransisi.TextTransparency = 1
teksTransisi.Text = ""
teksTransisi.ZIndex = 22

-- Teks subtitle polos ala film horor (tanpa kotak/gelembung/border!)
local kartuSub = Instance.new("Frame", gui)
kartuSub.Name = "KartuSubtitleEnding"
kartuSub.AnchorPoint = Vector2.new(0.5, 1)
kartuSub.Position = UDim2.new(0.5, 0, 1, -28)
kartuSub.Size = UDim2.new(0.66, 0, 0, 0)
kartuSub.AutomaticSize = Enum.AutomaticSize.Y
kartuSub.BackgroundTransparency = 1
kartuSub.BorderSizePixel = 0
kartuSub.Visible = false
kartuSub.ZIndex = 25
local batasSubEnd = Instance.new("UISizeConstraint", kartuSub)
batasSubEnd.MaxSize = Vector2.new(760, 180)

local lblDialog = Instance.new("TextLabel", kartuSub)
lblDialog.Size = UDim2.new(1, 0, 0, 0)
lblDialog.AutomaticSize = Enum.AutomaticSize.Y
lblDialog.BackgroundTransparency = 1
lblDialog.Font = Enum.Font.GothamBold
lblDialog.TextSize = 19
lblDialog.LineHeight = 1.18
lblDialog.TextWrapped = true
lblDialog.RichText = true
lblDialog.TextXAlignment = Enum.TextXAlignment.Center
lblDialog.TextYAlignment = Enum.TextYAlignment.Center
lblDialog.TextColor3 = Color3.fromRGB(248, 244, 236)
lblDialog.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
lblDialog.TextStrokeTransparency = 0.12
lblDialog.Text = ""
lblDialog.ZIndex = 26

-- Layar TAMAT sinematik
local layarTamat = Instance.new("Frame", gui)
layarTamat.Name = "LayarTamatChapter1"
layarTamat.Size = UDim2.fromScale(1, 1)
layarTamat.BackgroundColor3 = Color3.fromRGB(4, 3, 5)
layarTamat.BackgroundTransparency = 1
layarTamat.BorderSizePixel = 0
layarTamat.Visible = false
layarTamat.ZIndex = 40

local wadahTamat = Instance.new("Frame", layarTamat)
wadahTamat.Name = "WadahTamat"
wadahTamat.AnchorPoint = Vector2.new(0.5, 0.5)
wadahTamat.Position = UDim2.fromScale(0.5, 0.48)
wadahTamat.Size = UDim2.fromOffset(560, 340)
wadahTamat.BackgroundTransparency = 1
wadahTamat.ZIndex = 41

local lblBabSelesai = Instance.new("TextLabel", wadahTamat)
lblBabSelesai.AnchorPoint = Vector2.new(0.5, 0)
lblBabSelesai.Position = UDim2.new(0.5, 0, 0, 12)
lblBabSelesai.Size = UDim2.fromOffset(320, 24)
lblBabSelesai.BackgroundTransparency = 1
lblBabSelesai.Font = Enum.Font.GothamBold
lblBabSelesai.TextSize = 13
lblBabSelesai.TextColor3 = Color3.fromRGB(224, 186, 114)
lblBabSelesai.TextTransparency = 1
lblBabSelesai.Text = "CHAPTER 1  ·  SELESAI"
lblBabSelesai.ZIndex = 42

local judulTamat = Instance.new("TextLabel", wadahTamat)
judulTamat.AnchorPoint = Vector2.new(0.5, 0)
judulTamat.Position = UDim2.new(0.5, 0, 0, 42)
judulTamat.Size = UDim2.fromOffset(520, 96)
judulTamat.BackgroundTransparency = 1
judulTamat.Font = Enum.Font.Creepster
judulTamat.TextSize = 86
judulTamat.TextColor3 = Color3.fromRGB(218, 28, 28)
judulTamat.TextTransparency = 1
judulTamat.Text = "TAMAT"
judulTamat.ZIndex = 42
local stTamat = Instance.new("UIStroke", judulTamat)
stTamat.Color = Color3.fromRGB(48, 4, 4)
stTamat.Thickness = 3
stTamat.Transparency = 1
local skalaTamat = Instance.new("UIScale", judulTamat)

local garisTamat = Instance.new("Frame", wadahTamat)
garisTamat.AnchorPoint = Vector2.new(0.5, 0)
garisTamat.Position = UDim2.new(0.5, 0, 0, 146)
garisTamat.Size = UDim2.fromOffset(0, 2)
garisTamat.BackgroundColor3 = Color3.fromRGB(196, 36, 36)
garisTamat.BorderSizePixel = 0
garisTamat.ZIndex = 42

local subJudulGame = Instance.new("TextLabel", wadahTamat)
subJudulGame.AnchorPoint = Vector2.new(0.5, 0)
subJudulGame.Position = UDim2.new(0.5, 0, 0, 162)
subJudulGame.Size = UDim2.fromOffset(480, 26)
subJudulGame.BackgroundTransparency = 1
subJudulGame.Font = Enum.Font.GothamBlack
subJudulGame.TextSize = 17
subJudulGame.TextColor3 = Color3.fromRGB(242, 234, 222)
subJudulGame.TextTransparency = 1
subJudulGame.Text = "KERETA TERAKHIR: KM 20"
subJudulGame.ZIndex = 42

local teksCliffhanger = Instance.new("TextLabel", wadahTamat)
teksCliffhanger.AnchorPoint = Vector2.new(0.5, 0)
teksCliffhanger.Position = UDim2.new(0.5, 0, 0, 194)
teksCliffhanger.Size = UDim2.fromOffset(500, 44)
teksCliffhanger.BackgroundTransparency = 1
teksCliffhanger.Font = Enum.Font.Gotham
teksCliffhanger.TextSize = 14
teksCliffhanger.TextWrapped = true
teksCliffhanger.TextColor3 = Color3.fromRGB(186, 178, 170)
teksCliffhanger.TextTransparency = 1
teksCliffhanger.Text = "Pintu menara terkunci dari luar… kamu terjebak di KM 20.\nKisah akan berlanjut di Chapter 2."
teksCliffhanger.ZIndex = 42

local lblInfoMenangTamat = Instance.new("TextLabel", wadahTamat)
lblInfoMenangTamat.Name = "InfoMenangTamat"
lblInfoMenangTamat.AnchorPoint = Vector2.new(0.5, 0)
lblInfoMenangTamat.Position = UDim2.new(0.5, 0, 0, 240)
lblInfoMenangTamat.Size = UDim2.fromOffset(460, 24)
lblInfoMenangTamat.BackgroundTransparency = 1
lblInfoMenangTamat.Font = Enum.Font.GothamBold
lblInfoMenangTamat.TextSize = 15
lblInfoMenangTamat.TextColor3 = Color3.fromHex("#42F59B")
lblInfoMenangTamat.TextTransparency = 1
lblInfoMenangTamat.Text = ""
lblInfoMenangTamat.Visible = false
lblInfoMenangTamat.ZIndex = 42

local btnTamatLobi = Instance.new("TextButton", wadahTamat)
btnTamatLobi.Name = "BtnTamatKembaliLobi"
btnTamatLobi.AnchorPoint = Vector2.new(0.5, 0)
btnTamatLobi.Position = UDim2.new(0.5, 0, 0, 276)
btnTamatLobi.Size = UDim2.fromOffset(248, 52)
btnTamatLobi.BackgroundColor3 = Color3.fromRGB(178, 30, 30)
btnTamatLobi.BackgroundTransparency = 1
btnTamatLobi.AutoButtonColor = false
btnTamatLobi.Text = "Kembali ke Lobi"
btnTamatLobi.Font = Enum.Font.GothamBlack
btnTamatLobi.TextSize = 16
btnTamatLobi.TextColor3 = Color3.fromRGB(255, 250, 245)
btnTamatLobi.TextTransparency = 1
btnTamatLobi.Modal = true
btnTamatLobi.Visible = false
btnTamatLobi.ZIndex = 45
Instance.new("UICorner", btnTamatLobi).CornerRadius = UDim.new(0, 10)
local stBtnTamat = Instance.new("UIStroke", btnTamatLobi)
stBtnTamat.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stBtnTamat.Color = Color3.fromRGB(255, 188, 118)
stBtnTamat.Thickness = 1.6
stBtnTamat.Transparency = 1
local skalaBtnTamat = Instance.new("UIScale", btnTamatLobi)

btnTamatLobi.MouseEnter:Connect(function()
	TweenService:Create(skalaBtnTamat, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
end)
btnTamatLobi.MouseLeave:Connect(function()
	TweenService:Create(skalaBtnTamat, TweenInfo.new(0.14), { Scale = 1.0 }):Play()
end)

-- =====================================================================
-- BUILDER 2 PETUGAS PENJEMPUT BAJU KUNING BERARTIKULASI (SIKU + LUTUT!)
-- Tidak kaku & jarak sendi presisi sehingga tubuh/lengan tidak saling menembus!
-- =====================================================================
local function buatRigPetugasKuning(parent, nama, varian)
	local mdl = Instance.new("Model")
	mdl.Name = nama
	mdl.Parent = parent

	local function bp(n, sz, col, shape, mat)
		local p = Instance.new("Part")
		p.Name = n
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = true
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Color = col
		p.Size = sz
		if shape then p.Shape = shape end
		p.Parent = mdl
		return p
	end

	-- Seragam Baju Kuning khusus 2 Petugas Penjemput + strip reflektif perak & celana gelap
	local kuningBaju = (varian == 2) and Color3.fromRGB(224, 174, 24) or Color3.fromRGB(242, 194, 32)
	local kuningLengan = (varian == 2) and Color3.fromRGB(208, 160, 20) or Color3.fromRGB(228, 180, 28)
	local reflektif = Color3.fromRGB(218, 224, 232)
	local celanaGelap = Color3.fromRGB(24, 28, 36)
	local sepatuHitam = Color3.fromRGB(16, 16, 20)
	local topiGelap = Color3.fromRGB(28, 34, 46)
	local kulit = (varian == 2) and Color3.fromRGB(202, 164, 136) or Color3.fromRGB(222, 186, 158)
	local rambutGelap = Color3.fromRGB(24, 20, 18)

	local rig = {
		model = mdl,
		-- Badan & atribut baju kuning keselamatan kereta
		badan = bp("BajuKuning", Vector3.new(1.76, 2.50, 0.98), kuningBaju, nil, Enum.Material.Fabric),
		stripBawah = bp("StripReflektifBawah", Vector3.new(1.80, 0.20, 1.02), reflektif, nil, Enum.Material.SmoothPlastic),
		stripAtas = bp("StripReflektifAtas", Vector3.new(1.80, 0.16, 1.02), reflektif, nil, Enum.Material.SmoothPlastic),
		kerah = bp("KerahGelap", Vector3.new(0.70, 0.28, 0.22), topiGelap),
		resleting = bp("ResletingDepan", Vector3.new(0.10, 2.15, 0.06), Color3.fromRGB(40, 42, 48)),
		sabuk = bp("Sabuk", Vector3.new(1.82, 0.24, 1.04), sepatuHitam),
		lencana = bp("Lencana", Vector3.new(0.28, 0.28, 0.08), Color3.fromRGB(245, 206, 72), nil, Enum.Material.Metal),
		leher = bp("Leher", Vector3.new(0.56, 0.42, 0.56), kulit),
		-- Lengan 2-segmen (Bahu + Lengan Atas + Lengan Bawah + Tangan) agar lentur & anti-tembus
		bahuKiri = bp("BahuKiri", Vector3.new(0.54, 0.54, 0.54), kuningLengan, Enum.PartType.Ball),
		bahuKanan = bp("BahuKanan", Vector3.new(0.54, 0.54, 0.54), kuningLengan, Enum.PartType.Ball),
		lenganAtasKiri = bp("LenganAtasKiri", Vector3.new(0.48, 1.24, 0.48), kuningLengan, nil, Enum.Material.Fabric),
		lenganBawahKiri = bp("LenganBawahKiri", Vector3.new(0.44, 1.18, 0.44), kuningBaju, nil, Enum.Material.Fabric),
		tanganKiri = bp("TanganKiri", Vector3.new(0.44, 0.44, 0.44), kulit, Enum.PartType.Ball),
		lenganAtasKanan = bp("LenganAtasKanan", Vector3.new(0.48, 1.24, 0.48), kuningLengan, nil, Enum.Material.Fabric),
		lenganBawahKanan = bp("LenganBawahKanan", Vector3.new(0.44, 1.18, 0.44), kuningBaju, nil, Enum.Material.Fabric),
		tanganKanan = bp("TanganKanan", Vector3.new(0.44, 0.44, 0.44), kulit, Enum.PartType.Ball),
		-- Kaki 2-segmen (Paha + Betis + Sepatu) agar langkah & meronta alami
		pahaKiri = bp("PahaKiri", Vector3.new(0.64, 1.48, 0.64), celanaGelap),
		betisKiri = bp("BetisKiri", Vector3.new(0.58, 1.42, 0.58), celanaGelap),
		sepatuKiri = bp("SepatuKiri", Vector3.new(0.60, 0.34, 0.90), sepatuHitam),
		pahaKanan = bp("PahaKanan", Vector3.new(0.64, 1.48, 0.64), celanaGelap),
		betisKanan = bp("BetisKanan", Vector3.new(0.58, 1.42, 0.58), celanaGelap),
		sepatuKanan = bp("SepatuKanan", Vector3.new(0.60, 0.34, 0.90), sepatuHitam),
		-- Kepala & wajah ekspresif (terkejut & tersedak saat dicekik!)
		kepala = bp("Kepala", Vector3.new(1.14, 1.20, 1.14), kulit),
		rambut = bp("RambutBelakang", Vector3.new(1.16, 1.02, 0.70), rambutGelap),
		putihMataKiri = bp("PutihMataKiri", Vector3.new(0.20, 0.16, 0.05), Color3.fromRGB(246, 246, 248)),
		putihMataKanan = bp("PutihMataKanan", Vector3.new(0.20, 0.16, 0.05), Color3.fromRGB(246, 246, 248)),
		mataKiri = bp("MataKiri", Vector3.new(0.11, 0.11, 0.06), Color3.fromRGB(16, 18, 22), Enum.PartType.Ball),
		mataKanan = bp("MataKanan", Vector3.new(0.11, 0.11, 0.06), Color3.fromRGB(16, 18, 22), Enum.PartType.Ball),
		alisKiri = bp("AlisKiri", Vector3.new(0.22, 0.055, 0.06), rambutGelap),
		alisKanan = bp("AlisKanan", Vector3.new(0.22, 0.055, 0.06), rambutGelap),
		mulut = bp("Mulut", Vector3.new(0.22, 0.06, 0.08), Color3.fromRGB(24, 8, 10)),
		topi = bp("TopiPetugas", Vector3.new(1.36, 0.44, 1.36), topiGelap),
		lidahTopi = bp("LidahTopi", Vector3.new(1.14, 0.11, 0.68), Color3.fromRGB(18, 22, 30)),
		emblemTopi = bp("EmblemTopi", Vector3.new(0.28, 0.24, 0.08), kuningBaju, nil, Enum.Material.Metal),
		senter = bp("SenterPetugas", Vector3.new(0.24, 0.24, 0.76), Color3.fromRGB(34, 36, 42)),
		-- Ruas tulang leher/punggung bergaya Roblox horor (persis referensi video, muncul saat kepala ditarik keluar!)
		ronggaLeher = bp("RonggaLeher", Vector3.new(0.58, 0.14, 0.58), Color3.fromRGB(46, 6, 8), Enum.PartType.Cylinder, Enum.Material.SmoothPlastic),
		batangTulang = bp("BatangTulang", Vector3.new(0.24, 2.20, 0.24), Color3.fromRGB(238, 232, 214), nil, Enum.Material.SmoothPlastic),
		ruasTulang = {},
	}
	rig.ronggaLeher.Transparency = 1
	rig.batangTulang.Transparency = 1
	local plTulang = Instance.new("PointLight", rig.batangTulang)
	plTulang.Color = Color3.fromRGB(255, 236, 210)
	plTulang.Brightness = 0.65
	plTulang.Range = 5.0
	plTulang.Shadows = false
	plTulang.Enabled = false
	rig.plTulang = plTulang
	for iR = 1, 8 do
		local ruas = bp("TulangLeher_" .. iR, Vector3.new(0.56 - (iR % 2) * 0.08, 0.16, 0.42), Color3.fromRGB(248, 242, 226), nil, Enum.Material.SmoothPlastic)
		ruas.Transparency = 1
		rig.ruasTulang[iR] = ruas
	end

	local meshK = Instance.new("SpecialMesh", rig.kepala)
	meshK.MeshType = Enum.MeshType.Head
	local meshMulut = Instance.new("SpecialMesh", rig.mulut)
	meshMulut.MeshType = Enum.MeshType.Sphere

	local plWajah = Instance.new("PointLight", rig.kepala)
	plWajah.Color = Color3.fromRGB(255, 228, 184)
	plWajah.Brightness = 0.48
	plWajah.Range = 7
	plWajah.Shadows = false
	rig.plWajah = plWajah

	local plSenter = Instance.new("SpotLight", rig.senter)
	plSenter.Face = Enum.NormalId.Front
	plSenter.Angle = 54
	plSenter.Color = Color3.fromRGB(255, 242, 206)
	plSenter.Brightness = 3.2
	plSenter.Range = 36
	plSenter.Shadows = false
	rig.plSenter = plSenter

	-- Lensa menyala & berkas cahaya volumetrik agar arah sorotan senter petugas terlihat jelas menyapu ruangan!
	local lensa = bp("LensaSenter", Vector3.new(0.22, 0.22, 0.05), Color3.fromRGB(255, 248, 224), nil, Enum.Material.Neon)
	rig.lensaSenter = lensa
	local attS0 = Instance.new("Attachment", rig.senter)
	attS0.Position = Vector3.new(0, 0, -0.40)
	local attS1 = Instance.new("Attachment", rig.senter)
	attS1.Position = Vector3.new(0, 0, -9.5)
	local beamS = Instance.new("Beam", rig.senter)
	beamS.Name = "BerkasSorotSenter"
	beamS.Attachment0 = attS0
	beamS.Attachment1 = attS1
	beamS.Width0 = 0.28
	beamS.Width1 = 3.4
	beamS.FaceCamera = true
	beamS.LightEmission = 0.85
	beamS.Color = ColorSequence.new(Color3.fromRGB(255, 244, 210))
	beamS.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.72),
		NumberSequenceKeypoint.new(0.45, 0.86),
		NumberSequenceKeypoint.new(1, 1),
	})
	rig.beamSenter = beamS

	return rig
end

local function posisikanRigPetugas(rig, posKaki, arahHadap, opts)
	opts = opts or {}
	local cfBase = CFrame.lookAt(posKaki, posKaki + arahHadap)
	local walkPhase = opts.walkPhase or 0
	local walkAmp = opts.walkAmp or 0
	local talkAmp = opts.talkAmp or 0
	local idleT = opts.idleT or 0
	local headYaw = opts.headYaw or 0
	local headPitchExtra = opts.headPitchExtra or 0
	local flashYaw = opts.flashYaw or 0         -- arah ayunan senter kiri-kanan saat mencari
	local flashPitch = opts.flashPitch or 0     -- arah naik-turun senter saat menyapu ruangan
	local confusedAmt = opts.confusedAmt or 0   -- 0..1 gestur bingung (bahu & tangan kiri sedikit terangkat/mencari)
	local chokeAmt = opts.chokeAmt or 0
	local struggle = opts.struggle or 0
	local bodyPitch = opts.bodyPitch or 0
	local bodyRoll = opts.bodyRoll or 0
	local shakeX = opts.shakeX or 0
	local pullStretch = opts.pullStretch or 0 -- 0..1 panjang tarikan tulang leher
	local bodyLimp = opts.bodyLimp or 0       -- 0..1 lemes total seperti boneka ragdoll!
	local bodyDropY = opts.bodyDropY or 0     -- jatuh ke bawah setelah kepala & tulang lepas dari badan!
	local headWorldPos = opts.headWorldPos    -- opsional: posisi dunia kepala di tangan Begu saat badan jatuh!

	-- Jalan tegap & normal (tanpa bergoyang kiri-kanan / tanpa miring pinggul!)
	local walkBob = math.abs(math.sin(walkPhase)) * 0.045 * walkAmp
	local idleBreath = math.sin(idleT * 2.2) * 0.02 * (1 - chokeAmt) * (1 - walkAmp)

	local twistBadan = (math.sin(struggle * 16.0) * math.rad(7) * chokeAmt * (1 - bodyLimp))

	local cfBodyRoot = cfBase
		* CFrame.new(shakeX, 4.30 + walkBob + idleBreath - bodyDropY, 0)
		* CFrame.Angles(bodyPitch, twistBadan, bodyRoll)

	rig.badan.CFrame = cfBodyRoot
	rig.stripBawah.CFrame = cfBodyRoot * CFrame.new(0, -0.58, 0)
	rig.stripAtas.CFrame = cfBodyRoot * CFrame.new(0, 0.36, 0)
	rig.kerah.CFrame = cfBodyRoot * CFrame.new(0, 1.18, -0.44)
	rig.resleting.CFrame = cfBodyRoot * CFrame.new(0, -0.02, -0.50)
	rig.sabuk.CFrame = cfBodyRoot * CFrame.new(0, -1.16, 0)
	rig.lencana.CFrame = cfBodyRoot * CFrame.new(0.46, 0.68, -0.51)

	-- Kepala: mengikuti badan saat normal, atau tetap tertahan di tangan Begu saat tulang leher ditarik & badan jatuh!
	local talkNod = (talkAmp > 0) and (math.sin(talkAmp * 7.2) * math.rad(4.5)) or 0
	local talkTurn = (talkAmp > 0 and confusedAmt < 0.05) and (math.sin(talkAmp * 3.1) * math.rad(6)) or 0
	local headPitch = talkNod + headPitchExtra + (math.rad(24) * (1 - bodyLimp * 0.5) + math.sin(struggle * 18.0) * math.rad(10) * (1 - bodyLimp)) * chokeAmt
	local headRoll = (confusedAmt * math.sin(idleT * 1.45) * math.rad(7) * (1 - chokeAmt))
		+ math.sin(struggle * 13.0) * math.rad(14) * chokeAmt * (1 - bodyLimp)
		+ math.sin(idleT * 3.2) * math.rad(5) * bodyLimp

	local cfKepala
	if headWorldPos then
		local cfHeadBase = CFrame.lookAt(headWorldPos, headWorldPos + arahHadap)
		cfKepala = cfHeadBase * CFrame.Angles(headPitch, headYaw, headRoll)
	else
		cfKepala = cfBodyRoot * CFrame.new(0, 1.98 + pullStretch * 2.25, 0) * CFrame.Angles(headPitch, headYaw + talkTurn, headRoll)
	end

	-- Leher kulit (sembunyi saat tulang leher tertarik keluar) + RonggaLeher + Ruas Tulang Leher (BatangTulang & TulangLeher_1..8)!
	if pullStretch > 0.04 or headWorldPos then
		rig.leher.Transparency = 1
		rig.ronggaLeher.Transparency = 0
		rig.ronggaLeher.CFrame = cfBodyRoot * CFrame.new(0, 1.24, 0) * CFrame.Angles(0, 0, math.rad(90))
		local pTop = (cfKepala * CFrame.new(0, -0.56, 0)).Position
		local spineLen = headWorldPos and 2.45 or (0.35 + pullStretch * 2.25)
		local swaySpine = math.sin((idleT + struggle) * 5.2) * 0.16 * (headWorldPos and 1 or 0.25)
		local pBot = headWorldPos
			and (pTop + Vector3.new(swaySpine, -spineLen, swaySpine * 0.5))
			or (cfBodyRoot * CFrame.new(0, 1.20, 0)).Position
		local spanVec = pTop - pBot
		local spanLen = math.max(0.28, spanVec.Magnitude)
		local midPt = (pTop + pBot) * 0.5
		local upDir = spanVec.Unit
		local rightRef = cfKepala.RightVector
		local backRef = rightRef:Cross(upDir)
		if backRef.Magnitude < 0.01 then backRef = Vector3.new(0, 0, 1) else backRef = backRef.Unit end
		local cfSpine = CFrame.fromMatrix(midPt, rightRef, upDir, backRef)

		rig.batangTulang.Transparency = 0
		rig.batangTulang.Size = Vector3.new(0.22, spanLen, 0.22)
		rig.batangTulang.CFrame = cfSpine
		if rig.plTulang then rig.plTulang.Enabled = true end
		local jumlahTampil = math.clamp(math.floor(spanLen / 0.28), 3, 8)
		for iR = 1, 8 do
			local ruas = rig.ruasTulang[iR]
			if iR <= jumlahTampil then
				local frac = (iR - 0.5) / jumlahTampil
				local rPos = pTop:Lerp(pBot, frac)
				local curveX = headWorldPos and (math.sin(frac * math.pi + idleT * 4.8) * 0.10 * frac) or 0
				ruas.Transparency = 0
				ruas.CFrame = CFrame.fromMatrix(rPos + Vector3.new(curveX, 0, 0), rightRef, upDir, backRef)
			else
				ruas.Transparency = 1
			end
		end
	else
		rig.leher.Transparency = 0
		rig.leher.Size = Vector3.new(0.56, 0.42, 0.56)
		rig.leher.CFrame = cfBodyRoot * CFrame.new(0, 1.44, 0)
		rig.ronggaLeher.Transparency = 1
		rig.batangTulang.Transparency = 1
		if rig.plTulang then rig.plTulang.Enabled = false end
		for iR = 1, 8 do rig.ruasTulang[iR].Transparency = 1 end
	end

	rig.kepala.CFrame = cfKepala
	rig.rambut.CFrame = cfKepala * CFrame.new(0, -0.05, 0.25)

	local eyeScale = 1 + chokeAmt * 0.45
	rig.putihMataKiri.Size = Vector3.new(0.20, 0.14 * eyeScale, 0.05)
	rig.putihMataKanan.Size = Vector3.new(0.20, 0.14 * eyeScale, 0.05)
	rig.putihMataKiri.CFrame = cfKepala * CFrame.new(-0.21, 0.08, -0.55)
	rig.putihMataKanan.CFrame = cfKepala * CFrame.new(0.21, 0.08, -0.55)
	rig.mataKiri.CFrame = cfKepala * CFrame.new(-0.21, 0.08, -0.575)
	rig.mataKanan.CFrame = cfKepala * CFrame.new(0.21, 0.08, -0.575)
	rig.alisKiri.CFrame = cfKepala * CFrame.new(-0.21, 0.23 + chokeAmt * 0.08, -0.56) * CFrame.Angles(0, 0, math.rad(-14) * chokeAmt)
	rig.alisKanan.CFrame = cfKepala * CFrame.new(0.21, 0.23 + chokeAmt * 0.08, -0.56) * CFrame.Angles(0, 0, math.rad(14) * chokeAmt)
	rig.mulut.Size = Vector3.new(0.20 + chokeAmt * 0.10, 0.05 + chokeAmt * 0.24 + (talkAmp > 0 and math.abs(math.sin(talkAmp * 11)) * 0.08 or 0), 0.08)
	rig.mulut.CFrame = cfKepala * CFrame.new(0, -0.24, -0.55)

	if opts.topiJatuhCF then
		rig.topi.CFrame = opts.topiJatuhCF
		rig.lidahTopi.CFrame = opts.topiJatuhCF * CFrame.new(0, -0.18, -0.68)
		rig.emblemTopi.CFrame = opts.topiJatuhCF * CFrame.new(0, 0.04, -0.68)
	else
		rig.topi.CFrame = cfKepala * CFrame.new(0, 0.66, 0)
		rig.lidahTopi.CFrame = cfKepala * CFrame.new(0, 0.47, -0.74)
		rig.emblemTopi.CFrame = cfKepala * CFrame.new(0, 0.70, -0.68)
	end

	-- Kaki 2-segmen + engkel sepatu:
	-- Berjalan: ayunan paha + tekukan lutut 52° saat langkah maju + engkel sepatu alami!
	-- Cekik awal: meronta liar; saat pullStretch / bodyLimp: langsung LEMES menggantung ke bawah!
	local activeStruggle = chokeAmt * (1 - bodyLimp)
	local hipWalkL = math.sin(walkPhase) * math.rad(24) * walkAmp
	local hipWalkR = -math.sin(walkPhase) * math.rad(24) * walkAmp
	local kneeWalkL = -math.max(0, -math.cos(walkPhase)) * math.rad(24) * walkAmp
	local kneeWalkR = -math.max(0, math.cos(walkPhase)) * math.rad(24) * walkAmp
	local ankleWalkL = math.cos(walkPhase) * math.rad(6) * walkAmp
	local ankleWalkR = -math.cos(walkPhase) * math.rad(6) * walkAmp

	local hipL = hipWalkL + math.sin(struggle * 19.0) * math.rad(42) * activeStruggle + math.rad(-6) * bodyLimp
	local hipR = hipWalkR - math.sin(struggle * 19.0 + 0.85) * math.rad(42) * activeStruggle + math.rad(-4) * bodyLimp
	local kneeL = kneeWalkL - (math.rad(24) + math.abs(math.sin(struggle * 17.0)) * math.rad(46)) * activeStruggle - math.rad(10) * bodyLimp
	local kneeR = kneeWalkR - (math.rad(24) + math.abs(math.cos(struggle * 17.0)) * math.rad(46)) * activeStruggle - math.rad(8) * bodyLimp

	local function posKakiSeg(paha, betis, sepatu, sideX, hipAng, kneeAng, ankleAng)
		local limpSway = math.sin(idleT * 3.5 + sideX * 2) * math.rad(4) * bodyLimp
		local pHip = cfBodyRoot * CFrame.new(sideX, -1.25, 0) * CFrame.Angles(hipAng, 0, sideX * activeStruggle * math.rad(12) + limpSway)
		paha.CFrame = pHip * CFrame.new(0, -0.74, 0)
		local pKnee = pHip * CFrame.new(0, -1.46, 0) * CFrame.Angles(kneeAng, 0, 0)
		betis.CFrame = pKnee * CFrame.new(0, -0.70, 0)
		sepatu.CFrame = pKnee * CFrame.new(0, -1.44, -0.14) * CFrame.Angles(ankleAng - math.rad(16) * bodyLimp, 0, 0)
	end
	posKakiSeg(rig.pahaKiri, rig.betisKiri, rig.sepatuKiri, -0.44, hipL, kneeL, ankleWalkL)
	posKakiSeg(rig.pahaKanan, rig.betisKanan, rig.sepatuKanan, 0.44, hipR, kneeR, ankleWalkR)

	-- Lengan 2-segmen: ayunan bahu & siku natural saat jalan, menyapu senter mencari saat bingung, lalu LANGSUNG LEMES saat leher ditarik!
	local function posLenganSeg(bahu, atas, bawah, tangan, sideX, shX, shY, shZ, elX, elZ)
		local pSh = cfBodyRoot * CFrame.new(sideX, 0.96, 0)
		bahu.CFrame = pSh
		local cfUpper = pSh * CFrame.Angles(0, shY or 0, 0) * CFrame.Angles(shX, 0, shZ)
		atas.CFrame = cfUpper * CFrame.new(0, -0.62, 0)
		local pEl = cfUpper * CFrame.new(0, -1.22, 0) * CFrame.Angles(elX, 0, elZ)
		bawah.CFrame = pEl * CFrame.new(0, -0.58, 0)
		tangan.CFrame = pEl * CFrame.new(0, -1.18, 0)
	end

	if chokeAmt > 0.05 then
		local rontaL = math.sin(struggle * 16.0) * math.rad(18) * activeStruggle
		local rontaR = math.cos(struggle * 15.0) * math.rad(18) * activeStruggle
		local limpSway = math.sin(idleT * 4.2) * math.rad(5) * bodyLimp
		-- Saat bodyLimp -> 1, kedua lengan langsung terkulai lurus lemas ke bawah mengikuti gravitasi!
		local shL = math.rad(38) * activeStruggle + rontaL + math.rad(-6) * bodyLimp
		local shR = math.rad(38) * activeStruggle + rontaR + math.rad(-4) * bodyLimp
		local rollOut = math.rad(18) * activeStruggle + math.rad(6) * bodyLimp
		local elFlex = math.rad(52) * activeStruggle + math.rad(8) * bodyLimp
		posLenganSeg(rig.bahuKiri, rig.lenganAtasKiri, rig.lenganBawahKiri, rig.tanganKiri, -1.16, shL, 0, -rollOut + limpSway, elFlex, 0)
		posLenganSeg(rig.bahuKanan, rig.lenganAtasKanan, rig.lenganBawahKanan, rig.tanganKanan, 1.16, shR, 0, rollOut - limpSway, elFlex, 0)
	else
		-- Lengan kiri: mengayun normal saat jalan, lalu sedikit terangkat/gestur bingung saat mencari pemain
		local walkArmL = -math.sin(walkPhase) * math.rad(22) * walkAmp
		local walkElL = (math.rad(10) + math.max(0, -math.sin(walkPhase)) * math.rad(12)) * walkAmp
		local confShL = confusedAmt * (math.rad(20) + math.sin(idleT * 2.2) * math.rad(8))
		local confElL = confusedAmt * (math.rad(44) + math.cos(idleT * 2.6) * math.rad(10))
		local talkShL = (talkAmp > 0) and (math.rad(12) + math.sin(talkAmp * 4.5) * math.rad(8)) or 0
		posLenganSeg(rig.bahuKiri, rig.lenganAtasKiri, rig.lenganBawahKiri, rig.tanganKiri, -1.16,
			walkArmL + confShL + talkShL, 0, math.rad(-8 - confusedAmt * 8),
			walkElL + confElL + (talkAmp > 0 and math.rad(16) or 0), math.rad(4))

		-- Lengan kanan: mengangkat & menyapu senter ke kiri-kanan menyoroti ruangan gelap!
		local senterSwing = math.sin(walkPhase) * math.rad(4) * walkAmp
		posLenganSeg(rig.bahuKanan, rig.lenganAtasKanan, rig.lenganBawahKanan, rig.tanganKanan, 1.16,
			math.rad(36) + senterSwing + flashPitch * 0.65, flashYaw * 0.85, math.rad(8),
			math.rad(48) + flashPitch * 0.35, math.rad(-4))
	end

	if opts.senterJatuhCF then
		rig.senter.CFrame = opts.senterJatuhCF
	else
		-- Orientasikan bodi senter, lensa, & berkas cahaya lurus ke DEPAN (arah ruangan menara) mengikuti ayunan flashYaw & flashPitch!
		local senterAimCF = CFrame.new(rig.tanganKanan.Position)
			* (cfBodyRoot - cfBodyRoot.Position)
			* CFrame.Angles(flashPitch, flashYaw, 0)
		rig.senter.CFrame = senterAimCF * CFrame.new(0, 0, -0.36)
	end
	if rig.lensaSenter then
		rig.lensaSenter.CFrame = rig.senter.CFrame * CFrame.new(0, 0, -0.39)
	end
end

-- =====================================================================
-- KONTROL CUTSCENE ENDING CHAPTER 1
-- =====================================================================
local idEnding = 0
local connEnding = nil
local folderScene = nil
local kunciKlikLobi = false
local sedangEnding = false

local idKetikSub = 0
local suaraKetikEnding = SoundService:FindFirstChild("SuaraKetikEndingLoop")
if not suaraKetikEnding then
	suaraKetikEnding = Instance.new("Sound")
	suaraKetikEnding.Name = "SuaraKetikEndingLoop"
	suaraKetikEnding.SoundId = "rbxassetid://102395108287439"
	suaraKetikEnding.Looped = true
	suaraKetikEnding.Volume = 0.42
	suaraKetikEnding.Parent = SoundService
end

local function hentikanSuaraKetikEnding()
	if suaraKetikEnding and suaraKetikEnding.Parent then
		suaraKetikEnding:Stop()
	end
end

local function bersihkanEnding(pulihkanKamera)
	idEnding += 1
	idKetikSub += 1
	hentikanSuaraKetikEnding()
	sedangEnding = false
	kunciKlikLobi = false
	if connEnding then
		connEnding:Disconnect()
		connEnding = nil
	end
	if folderScene and folderScene.Parent then
		folderScene:Destroy()
	end
	folderScene = nil

	barAtas.Visible = false; barBawah.Visible = false
	layarGelap.Visible = false; layarGelap.BackgroundTransparency = 1
	flashMerah.Visible = false; flashMerah.BackgroundTransparency = 1
	teksTransisi.TextTransparency = 1; teksTransisi.Text = ""
	kartuSub.Visible = false
	layarTamat.Visible = false; layarTamat.BackgroundTransparency = 1
	btnTamatLobi.Visible = false

	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true) end)
	local hGui = pGui:FindFirstChild("HorrorDepartureGui")
	local kt = hGui and hGui:FindFirstChild("KartuTujuan")
	if kt and kt:IsA("GuiObject") then kt.Visible = true end

	if pulihkanKamera then
		local cam = workspace.CurrentCamera
		local hum = pemain.Character and pemain.Character:FindFirstChildOfClass("Humanoid")
		if cam then
			cam.FieldOfView = 70
			cam.CameraType = Enum.CameraType.Custom
			if hum then cam.CameraSubject = hum end
		end
	end
end

btnTamatLobi.Activated:Connect(function()
	if kunciKlikLobi or not layarTamat.Visible or not wadahTamat.Visible then return end
	kunciKlikLobi = true
	btnTamatLobi.Text = "Kembali ke Lobi..."
	remoteCerita:FireServer("ending_kembali_lobi")
	task.delay(2.5, function() kunciKlikLobi = false end)
end)

local function tampilkanSubtitle(pembicara, isi, warnaNama)
	idKetikSub += 1
	local myKetik = idKetikSub
	if not isi or isi == "" then
		hentikanSuaraKetikEnding()
		kartuSub.Visible = false
		lblDialog.Text = ""
		return
	end
	local col = warnaNama or Color3.fromRGB(246, 204, 114)
	local hex = string.format("#%02X%02X%02X", math.floor(col.R * 255), math.floor(col.G * 255), math.floor(col.B * 255))
	local prefix = (pembicara and pembicara ~= "") and string.format('<font color="%s">%s :</font> ', hex, pembicara) or ""
	lblDialog.Text = prefix .. isi
	lblDialog.MaxVisibleGraphemes = 0
	kartuSub.Visible = true
	local totalLen = utf8.len(((pembicara and pembicara ~= "") and (pembicara .. " : ") or "") .. isi) or (#isi + 15)
	local tanpaSuara = (string.find(string.upper(isi), "AARGHH", 1, true) ~= nil)
	if tanpaSuara then
		hentikanSuaraKetikEnding()
	elseif suaraKetikEnding and suaraKetikEnding.Parent then
		suaraKetikEnding.PlaybackSpeed = (pembicara == "Petugas") and 0.90 or 1.06
		suaraKetikEnding.TimePosition = 0
		suaraKetikEnding:Play()
	end
	task.spawn(function()
		for i = 1, totalLen do
			if idKetikSub ~= myKetik or not kartuSub.Visible then
				if idKetikSub == myKetik then hentikanSuaraKetikEnding() end
				return
			end
			lblDialog.MaxVisibleGraphemes = i
			task.wait(0.022)
		end
		if idKetikSub == myKetik then
			hentikanSuaraKetikEnding()
			lblDialog.MaxVisibleGraphemes = -1
		end
	end)
end

local infoMenangTerakhir = nil
local function tampilkanLayarTamat(myId)
	if idEnding ~= myId then return end
	kartuSub.Visible = false
	gui.Enabled = true
	layarTamat.Visible = true
	layarTamat.BackgroundTransparency = 1
	wadahTamat.Visible = true
	lblBabSelesai.Visible = true
	judulTamat.Visible = true
	garisTamat.Visible = true
	subJudulGame.Visible = true
	teksCliffhanger.Visible = true
	lblBabSelesai.TextTransparency = 1
	judulTamat.TextTransparency = 1
	stTamat.Transparency = 1
	skalaTamat.Scale = 1.32
	garisTamat.Size = UDim2.fromOffset(0, 2)
	subJudulGame.TextTransparency = 1
	teksCliffhanger.TextTransparency = 1
	lblInfoMenangTamat.TextTransparency = 1
	if infoMenangTerakhir and infoMenangTerakhir.menangBaru then
		local okHex, colW = pcall(Color3.fromHex, tostring(infoMenangTerakhir.hexWarna or "#42F59B"))
		lblInfoMenangTamat.TextColor3 = okHex and colW or Color3.fromHex("#42F59B")
		local tambahan = infoMenangTerakhir.naikWarna and "  ★ Warna baru terbuka!" or ""
		lblInfoMenangTamat.Text = string.format("+1 Kemenangan  •  Total: %d Menang%s", infoMenangTerakhir.menangBaru, tambahan)
		lblInfoMenangTamat.Visible = true
	else
		lblInfoMenangTamat.Visible = false
	end
	btnTamatLobi.Text = "Kembali ke Lobi"
	btnTamatLobi.Visible = true
	btnTamatLobi.BackgroundTransparency = 1
	btnTamatLobi.TextTransparency = 1
	stBtnTamat.Transparency = 1

	TweenService:Create(layarTamat, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
	task.delay(0.45, function()
		if idEnding ~= myId then return end
		TweenService:Create(lblBabSelesai, TweenInfo.new(0.65), { TextTransparency = 0 }):Play()
		TweenService:Create(judulTamat, TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
		TweenService:Create(stTamat, TweenInfo.new(0.95), { Transparency = 0.1 }):Play()
		TweenService:Create(skalaTamat, TweenInfo.new(1.05, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		mainkanSfx(SFX_BOOM_BERAT, 0.85, 0.42, 2.5, 0)
	end)
	task.delay(1.25, function()
		if idEnding ~= myId then return end
		TweenService:Create(garisTamat, TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(360, 2) }):Play()
		TweenService:Create(subJudulGame, TweenInfo.new(0.65), { TextTransparency = 0 }):Play()
		TweenService:Create(teksCliffhanger, TweenInfo.new(0.80), { TextTransparency = 0.08 }):Play()
		if lblInfoMenangTamat.Visible then
			TweenService:Create(lblInfoMenangTamat, TweenInfo.new(0.75), { TextTransparency = 0 }):Play()
		end
	end)
	task.delay(2.2, function()
		if idEnding ~= myId then return end
		TweenService:Create(btnTamatLobi, TweenInfo.new(0.55), { BackgroundTransparency = 0.05, TextTransparency = 0 }):Play()
		TweenService:Create(stBtnTamat, TweenInfo.new(0.55), { Transparency = 0.15 }):Play()
	end)
end

local function jalankanCutsceneEnding(data)
	bersihkanEnding(false)
	idEnding += 1
	local myId = idEnding
	sedangEnding = true
	if tonumber(data.kemenanganBaru) then
		infoMenangTerakhir = {
			menangBaru = tonumber(data.kemenanganBaru),
			hexWarna = data.hexWarnaMenang,
			naikWarna = data.naikWarnaMenang == true,
		}
	else
		infoMenangTerakhir = nil
	end

	local baseX = tonumber(data.baseX) or -215.0
	local floorY = tonumber(data.floorY) or 22.95
	local doorZ = tonumber(data.doorZ) or -533.8
	local porchY = floorY - 0.45
	local pintu = (typeof(data.pintu) == "Instance" and data.pintu:IsA("BasePart")) and data.pintu or nil
	local gagang = (typeof(data.gagang) == "Instance" and data.gagang:IsA("BasePart")) and data.gagang or nil

	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) end)
	local hGui = pGui:FindFirstChild("HorrorDepartureGui")
	local kt = hGui and hGui:FindFirstChild("KartuTujuan")
	if kt and kt:IsA("GuiObject") then kt.Visible = false end

	barAtas.Size = UDim2.fromScale(1, 0); barAtas.Visible = true
	barBawah.Size = UDim2.fromScale(1, 0); barBawah.Visible = true
	TweenService:Create(barAtas, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 0.105) }):Play()
	TweenService:Create(barBawah, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 0.105) }):Play()

	layarGelap.BackgroundTransparency = 1
	layarGelap.Visible = true
	teksTransisi.Text = "2 jam kemudian…"
	teksTransisi.TextTransparency = 1
	TweenService:Create(layarGelap, TweenInfo.new(0.70, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
	task.delay(0.55, function()
		if idEnding ~= myId then return end
		TweenService:Create(teksTransisi, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()
		mainkanSfx(SFX_RADIO_STATIS, 0.32, 0.92, 2.2, 0)
	end)

	folderScene = Instance.new("Folder")
	folderScene.Name = "EndingChapter1SceneLokal"
	folderScene.Parent = workspace

	-- 1 Petugas Penjemput Baju Kuning bersenter (sembunyikan penuh selama layar sedang fade ke hitam di awal!)
	local petugas1 = buatRigPetugasKuning(folderScene, "PetugasPenjemput1", 1)
	local function setPetugasTampil(rig, tampil)
		for _, d in ipairs(rig.model:GetDescendants()) do
			if d:IsA("BasePart") then
				if d.Name == "BatangTulang" or d.Name == "RonggaLeher" or string.sub(d.Name, 1, 12) == "TulangLeher_" then
					d.Transparency = 1
				else
					d.Transparency = tampil and 0 or 1
				end
			elseif d:IsA("Light") then
				d.Enabled = (d.Parent and d.Parent.Name == "BatangTulang") and false or tampil
			elseif d:IsA("Beam") then
				d.Enabled = tampil
			end
		end
	end
	setPetugasTampil(petugas1, false)

	local lampuAnchor = Instance.new("Part", folderScene)
	lampuAnchor.Name = "LampuTerasEnding"
	lampuAnchor.Anchored = true; lampuAnchor.CanCollide = false; lampuAnchor.Transparency = 1
	lampuAnchor.Size = Vector3.new(1, 1, 1)
	lampuAnchor.CFrame = CFrame.new(baseX, floorY + 7.2, doorZ + 1.8)
	local plTeras = Instance.new("PointLight", lampuAnchor)
	plTeras.Color = Color3.fromRGB(255, 224, 174)
	plTeras.Brightness = 0
	plTeras.Range = 24
	plTeras.Shadows = false

	local plInterior = Instance.new("PointLight", lampuAnchor)
	plInterior.Color = Color3.fromRGB(165, 185, 210)
	plInterior.Brightness = 0
	plInterior.Range = 18
	plInterior.Shadows = false

	-- Klon Begu Ganjang (R15 realistis dengan pencahayaan merah & mata menyala mengerikan!)
	local templateBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
	local bg = nil
	local bgPivotY = porchY + 5.2
	local bgMotors = {}
	local bgOrigC0 = {}
	local bgVisibleParts = {}
	local bgLeftHand = nil
	local bgRightHand = nil
	local plMerahBegu = nil
	local auraP = nil

	if templateBegu then
		templateBegu.PrimaryPart = nil
		bg = templateBegu:Clone()
		bg.Name = "BeguGanjangEnding"
		local rpBg = bg:FindFirstChild("RootPart")
		if rpBg and rpBg:IsA("BasePart") then bg.PrimaryPart = rpBg end
		local _, sz0 = bg:GetBoundingBox()
		if sz0.Y > 0.1 then
			bg:ScaleTo(bg:GetScale() * (10.8 / sz0.Y))
		end
		local cf1, sz1 = bg:GetBoundingBox()
		local minFootY = cf1.Position.Y - sz1.Y * 0.5
		bgPivotY = porchY - (minFootY - bg:GetPivot().Position.Y) - 0.05

		for _, d in ipairs(bg:GetDescendants()) do
			if d:IsA("BasePart") then
				local isRoot = (d.Name == "RootPart" or d.Name == "RootPivot" or d.Name == "HumanoidRootPart")
				local isHiddenHead = (d.Name == "Head" and d:FindFirstChild("KepalaRealistisBegu") ~= nil)
				local isHiddenHand = ((d.Name == "LeftHand" or d.Name == "RightHand") and d:FindFirstChild("TanganRealistisBegu") ~= nil)
				d.Anchored = isRoot
				d.Massless = not isRoot
				d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
				if isRoot or isHiddenHead or isHiddenHand then
					d.Transparency = 1
				else
					d.Transparency = 1
					table.insert(bgVisibleParts, d)
				end
			elseif d:IsA("Motor6D") then
				bgMotors[d.Name] = d
				bgOrigC0[d.Name] = d.C0
			end
			if d:IsA("BasePart") then
				if d.Name == "LeftHand" then bgLeftHand = d
				elseif d.Name == "RightHand" then bgRightHand = d end
			end
		end

		auraP = Instance.new("Part", bg)
		auraP.Anchored = true; auraP.CanCollide = false; auraP.Transparency = 1
		auraP.Size = Vector3.new(1, 1, 1)
		auraP.CFrame = CFrame.new(baseX, porchY + 6.4, doorZ + 5.8)
		plMerahBegu = Instance.new("PointLight", auraP)
		plMerahBegu.Color = Color3.fromRGB(255, 18, 14)
		plMerahBegu.Brightness = 0
		plMerahBegu.Range = 30
		plMerahBegu.Shadows = false
		bg.Parent = folderScene
	end

	-- Asap hitam-merah pekat di belakang kedua petugas
	local asapAnchor = Instance.new("Part", folderScene)
	asapAnchor.Anchored = true; asapAnchor.CanCollide = false; asapAnchor.Transparency = 1
	asapAnchor.Size = Vector3.new(7.5, 0.6, 7.5)
	asapAnchor.CFrame = CFrame.new(baseX, porchY + 0.4, doorZ + 5.8)
	local peAsap = Instance.new("ParticleEmitter", asapAnchor)
	peAsap.Color = ColorSequence.new(Color3.fromRGB(10, 6, 10), Color3.fromRGB(130, 12, 14))
	peAsap.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.4),
		NumberSequenceKeypoint.new(0.5, 6.0),
		NumberSequenceKeypoint.new(1, 8.8),
	})
	peAsap.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(1, 1),
	})
	peAsap.Lifetime = NumberRange.new(1.2, 2.2)
	peAsap.Speed = NumberRange.new(2.6, 6.4)
	peAsap.SpreadAngle = Vector2.new(38, 38)
	peAsap.Rate = 54
	peAsap.Enabled = false

	local pintuSizeX = pintu and pintu.Size.X or 4.6
	local cfTutupP = CFrame.new(baseX, floorY + 3.55, doorZ)
	local engselP = cfTutupP * CFrame.new(-pintuSizeX * 0.5, 0, 0)
	local offsetGagang = CFrame.new(1.6, -0.1, 0.3)
	local function setSudutPintu(deg)
		if not (pintu and pintu.Parent) then return end
		local cfP = engselP * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(pintuSizeX * 0.5, 0, 0)
		pintu.CFrame = cfP
		if gagang and gagang.Parent then
			gagang.CFrame = cfP * offsetGagang
		end
	end

	local cam = workspace.CurrentCamera
	local kameraSudahPindahBawah = false

	local fired = {}
	local function once(key, cond, fn)
		if cond and not fired[key] then
			fired[key] = true
			fn()
		end
	end

	local function smoothstep(x)
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end

	local t0 = os.clock()
	local lastStepSfx = 0
	local lastBeatSfx = 0
	local senterJatuh1CF = CFrame.new(baseX + 0.85, porchY + 0.14, doorZ + 2.55) * CFrame.Angles(0, math.rad(-24), math.rad(14))
	local topiJatuh1CF = CFrame.new(baseX - 1.15, porchY + 0.22, doorZ + 3.10) * CFrame.Angles(math.rad(165), math.rad(35), math.rad(12))

	connEnding = RunService.RenderStepped:Connect(function()
		if idEnding ~= myId then
			if connEnding then connEnding:Disconnect(); connEnding = nil end
			return
		end
		local el = os.clock() - t0
		if kt and kt.Parent and kt.Visible then kt.Visible = false end
		-- Selama el < 0.88, biarkan kamera di Lantai 2 sambil layar gelap penuh menutupi 100% frame!
		if el >= 0.88 and not kameraSudahPindahBawah then
			kameraSudahPindahBawah = true
			if cam then cam.CameraType = Enum.CameraType.Scriptable end
		end
		if kameraSudahPindahBawah and cam and cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end

		once("buka_pintu_awal", el >= 1.5, function()
			setSudutPintu(-102)
		end)
		once("tampilkan_petugas_di_balik_gelap", el >= 2.15, function()
			setPetugasTampil(petugas1, true)
			plTeras.Brightness = 1.65
			plInterior.Brightness = 0.45
		end)
		once("fade_in_adegan", el >= 2.35, function()
			TweenService:Create(teksTransisi, TweenInfo.new(0.45), { TextTransparency = 1 }):Play()
			TweenService:Create(layarGelap, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 1 }):Play()
		end)

		once("dlg_ketemu", el >= 6.5, function()
			tampilkanSubtitle("Petugas", "Syukurlah kamu masih selamat! Ayo cepat ikut keluar, tim evakuasi sudah menunggu di bawah.", Color3.fromRGB(255, 224, 108))
		end)
		once("dlg_tenang_tidak_sadar", el >= 9.6, function()
			-- Petugas sama sekali tidak sadar ada Begu Ganjang muncul di belakangnya -> tetap bicara tenang menatap pemain (super creepy!)
			tampilkanSubtitle("Petugas", "Tenang aja, sekarang sudah aman kok. Pelan-pelan jalan ke sini, saya bantu—", Color3.fromRGB(255, 224, 108))
		end)

		once("setan_muncul", el >= 10.6, function()
			peAsap.Enabled = true
			mainkanSfx(SFX_BOOM_BERAT, 0.72, 0.42, 2.2, 0)
			mainkanSfx(SFX_RADIO_STATIS, 0.48, 0.50, 2.4, 0)
			for _, vp in ipairs(bgVisibleParts) do
				if vp and vp.Parent then
					TweenService:Create(vp, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 0 }):Play()
				end
			end
			if plMerahBegu then
				TweenService:Create(plMerahBegu, TweenInfo.new(0.85), { Brightness = 4.6 }):Play()
			end
		end)

		once("mulai_cekik", el >= 12.5, function()
			mainkanSfx(SFX_STING_HOROR, 1.0, 0.86, 2.8, 0)
			mainkanSfx(SFX_TERIAK_1, 0.98, 0.90, 2.8, 0.20)
			mainkanSfx(SFX_BOOM_BERAT, 0.95, 0.48, 1.8, 0)
			tampilkanSubtitle("Petugas", "AARGHH—!! TOLONG—!! JANGAN KELUAR!!", Color3.fromRGB(255, 76, 66))
			flashMerah.Visible = true
			flashMerah.BackgroundTransparency = 0.22
			TweenService:Create(flashMerah, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		end)

		once("guncang_cekik", el >= 14.2, function()
			mainkanSfx(SFX_TERIAK_2, 0.92, 0.78, 2.5, 0.06)
			mainkanSfx(SFX_STING_HOROR, 0.72, 0.72, 2.0, 0)
			flashMerah.BackgroundTransparency = 0.36
			TweenService:Create(flashMerah, TweenInfo.new(0.38), { BackgroundTransparency = 1 }):Play()
		end)

		once("seret_petugas", el >= 16.0, function()
			mainkanSfx(SFX_PINTU_BANTING, 0.90, 0.48, 2.0, 0)
			tampilkanSubtitle("", "")
		end)

		once("setan_tatap_pintu", el >= 17.6, function()
			peAsap.Enabled = false
			mainkanSfx(SFX_RADIO_STATIS, 0.62, 0.44, 2.5, 0)
		end)

		once("banting_pintu", el >= 19.35, function()
			mainkanSfx(SFX_PINTU_BANTING, 1.0, 0.62, 2.2, 0)
			mainkanSfx(SFX_BOOM_BERAT, 1.0, 0.40, 2.0, 0)
			flashMerah.BackgroundTransparency = 0.35
			TweenService:Create(flashMerah, TweenInfo.new(0.42), { BackgroundTransparency = 1 }):Play()
		end)

		once("kunci_pintu_1", el >= 20.15, function()
			mainkanSfx(SFX_KUNCI_KLAK, 0.95, 0.72, 1.8, 0)
			mainkanSfx(SFX_SWITCH_KLIK, 0.85, 0.62, 0.9, 0)
		end)
		once("kunci_pintu_2", el >= 20.65, function()
			mainkanSfx(SFX_KUNCI_KLAK, 0.95, 0.64, 1.8, 0)
			tampilkanSubtitle("Aku", "Pintunya… pintunya dikunci dari luar!! Aku terjebak di dalam menara ini…!", Color3.fromRGB(246, 226, 178))
		end)

		once("mulai_tamat", el >= 22.6, function()
			TweenService:Create(layarGelap, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
			task.delay(0.95, function()
				tampilkanLayarTamat(myId)
			end)
		end)

		-- Pencahayaan horor: mulai memerah sunyi saat Begu bangkit diam-diam di belakang (10.6s), lalu strobo brutal saat menyergap (12.5s)
		if el >= 10.6 and el < 19.6 then
			local strobo = (el >= 12.5 and el < 16.2)
			local flk = strobo
				and ((math.sin(el * 42.0) * math.cos(el * 23.7) > -0.25) and 1.0 or 0.08)
				or ((math.sin(el * 18.0) * math.cos(el * 11.3) > -0.45) and 1.0 or 0.42)
			plTeras.Brightness = (strobo and 2.3 or 1.45) * flk
			plTeras.Color = (el >= 12.5) and Color3.fromRGB(255, 42, 32) or Color3.fromRGB(220, 128, 92)
			petugas1.plSenter.Brightness = 3.0 * (strobo and flk or 1.0)
		elseif el >= 19.6 then
			plTeras.Brightness = 0
			plInterior.Brightness = 0.22
		end

		-- 1 Petugas berdiri tepat di tengah ambang pintu (baseX) sambil menyoroti senter ke dalam menara yang gelap
		local p1X = baseX
		local pZ = doorZ + 3.55
		local handLWorld = Vector3.new(p1X - 0.65, floorY + 5.2, pZ)
		local handRWorld = Vector3.new(p1X + 0.65, floorY + 5.2, pZ)

		-- 1) UPDATE BEGU GANJANG DULU (FULL 15-SENDI R15 ORGANIK: pinggul, lutut, napas dada, pergelangan cakar, & langkah mengendap!)
		if bg and bg.Parent then
			local bgPos = Vector3.new(baseX, bgPivotY - 4.0, doorZ + 6.8)
			local rootX, rootY, rootZ = 0, 0, 0
			local waistX, waistY, waistZ = 0, 0, 0
			local neckX, neckY, neckZ = 0, 0, 0
			local lShX, lShY, lShZ = 0, 0, math.rad(9)
			local rShX, rShY, rShZ = 0, 0, math.rad(-9)
			local lElX, rElX = 0, 0
			local lWrX, lWrZ, rWrX, rWrZ = 0, 0, 0, 0
			local lHipX, rHipX, lKneeX, rKneeX, lAnkX, rAnkX = 0, 0, 0, 0, 0, 0

			if el >= 10.6 and el < 12.5 then
				-- Bangkit perlahan & sunyi tepat di belakang punggung petugas (petugas tidak sadar!), lengan melebar bersiap menyergap kepala
				local u = smoothstep((el - 10.6) / 1.85)
				local creep = math.sin(el * 3.1)
				bgPos = Vector3.new(baseX + creep * 0.06 * u, bgPivotY - 3.2 + 1.75 * u, doorZ + 7.4 - 1.15 * u)
				rootZ = math.rad(creep * 2.5 * u)
				waistX = math.rad(8 + 14 * u)
				waistZ = math.rad(-creep * 3.2 * u)
				neckX = math.rad(-14 * u)
				neckZ = math.rad(14 * u + creep * 4 * u)
				-- Catatan rig Begu (A-pose bawaan miring ~20°): +9°/-9° = lurus samping tubuh; -4°/+4° = sedikit melebar siap menerkam kepala!
				lShX = math.rad(2 + 38 * u); rShX = math.rad(2 + 38 * u)
				lShZ = math.rad(9 - 13 * u); rShZ = math.rad(-9 + 13 * u)
				lElX = math.rad(6 + 28 * u); rElX = math.rad(6 + 28 * u)
				lWrX = math.rad(-3 - 17 * u); rWrX = math.rad(-3 - 17 * u)
				lHipX = math.rad(22 - 4 * u); rHipX = math.rad(20 - 4 * u)
				lKneeX = math.rad(-34 + 6 * u); rKneeX = math.rad(-32 + 6 * u)
				lAnkX = math.rad(12 - 2 * u); rAnkX = math.rad(12 - 2 * u)
			elseif el >= 12.5 and el < 16.0 then
				-- SERGAP MENDADAK -> ANCANG-ANCANG -> TARIKAN BRUTAL (TENSION-THEN-SNAP) DENGAN TENAGA SELURUH TUBUH + RECOIL ALAMI!
				local tG = math.clamp((el - 12.5) / 0.36, 0, 1)
				local uGrab = 1 - (1 - tG) * (1 - tG) * (1 - tG) -- cubic ease-out: menyergap cepat & mengunci kepala!
				local uPrep = math.sin(math.clamp((el - 13.08) / 0.44, 0, 1) * math.pi) -- ancang-ancang turun mengumpulkan tenaga
				local tRipRaw = math.clamp((el - 13.45) / 1.35, 0, 1)
				local uPull = (tRipRaw < 0.42)
					and ((tRipRaw / 0.42) * 0.22)
					or (0.22 + 0.78 * smoothstep((tRipRaw - 0.42) / 0.58))
				local uRecoil = math.sin(math.clamp((el - 14.55) / 0.55, 0, 1) * math.pi) -- hentakan follow-through saat tercabut!
				local uHold = smoothstep((el - 14.85) / 0.55)
				local tensionEnv = math.sin(tRipRaw * math.pi)
				local strain = math.sin((el - 13.45) * 16.0) * tensionEnv
				local heave = math.sin((el - 12.5) * 3.8)
				local breath = math.sin((el - 14.8) * 3.2) * uHold
				local twitch = (math.sin(el * 34.0) > 0.78) and math.rad(11) or 0

				bgPos = Vector3.new(
					baseX + heave * 0.06,
					bgPivotY - 1.45 - 0.22 * uPrep + 0.44 * uPull + 0.08 * uRecoil + breath * 0.04,
					doorZ + 6.25 - 0.16 * uPull
				)
				rootX = math.rad(-5 * uPull - 2 * uRecoil + heave * 1.5)
				rootZ = math.rad(heave * 2.8)
				-- Bungkuk mencengkeram (+22°) -> merunduk ancang-ancang (+28°) -> menyentak melengkung ke belakang (-10°) saat mencabut kepala!
				waistX = math.rad(22 + 6 * uPrep - 32 * uPull - 6 * uRecoil + breath * 3.5 + strain * 2.0)
				waistY = math.rad(heave * 4.0 + strain * 2.5)
				waistZ = math.rad(-heave * 3.5)
				neckX = math.rad(-14 * (1 - uPull) + 12 * uPull + 4 * uRecoil - breath * 2.5)
				neckY = math.rad(math.sin(el * 2.2) * 7.0) * uGrab
				neckZ = (math.rad(14) * math.sin((el - 12.5) * 2.3) + twitch) * uGrab
				-- Lengan menutup cepat dari lebar (-4°/+4°) -> mencengkeram rapat sisi kepala (+19°/-19°) lalu menyentak tinggi ke atas!
				local asym = math.sin(el * 3.4) * math.rad(2.0) * (0.35 + 0.65 * uHold)
				local tremor = math.sin(el * 26.0) * math.rad(2.4) * tensionEnv
				lShX = math.rad(40 - 4 * uPrep + 38 * uPull + 6 * uRecoil) + tremor + asym
				rShX = math.rad(40 - 4 * uPrep + 38 * uPull + 6 * uRecoil) - tremor - asym
				lShY = math.rad(-20 * uGrab)
				rShY = math.rad(20 * uGrab)
				lShZ = math.rad(-4 + 23 * uGrab)
				rShZ = math.rad(4 - 23 * uGrab)
				lElX = math.rad(34 + 10 * uGrab + 8 * uPrep - 14 * uPull + 6 * uRecoil + breath * 2.5)
				rElX = math.rad(34 + 10 * uGrab + 8 * uPrep - 14 * uPull + 6 * uRecoil - breath * 2.5)
				lWrX = math.rad(-20 - 8 * uGrab + strain * 6 + breath * 4)
				rWrX = math.rad(-20 - 8 * uGrab - strain * 6 - breath * 4)
				lWrZ = math.rad(7 * uHold * math.sin(el * 3.0))
				rWrZ = math.rad(-7 * uHold * math.cos(el * 3.0))
				-- Kaki menekuk ancang-ancang lalu mendorong tegak penuh tenaga ke atas!
				lHipX = math.rad(18 + 6 * uPrep - 14 * uPull); rHipX = math.rad(16 + 6 * uPrep - 12 * uPull)
				lKneeX = math.rad(-28 - 10 * uPrep + 22 * uPull); rKneeX = math.rad(-26 - 10 * uPrep + 20 * uPull)
				lAnkX = math.rad(10 + 4 * uPrep - 8 * uPull); rAnkX = math.rad(10 + 4 * uPrep - 8 * uPull)
			elseif el >= 16.0 and el < 17.6 then
				-- MELEPAS KEPALA & MELANGKAH BERAT MENUJU AMBANG PINTU (transisi 100% mulus -> lengan terjuntai lurus alami di samping tubuh!)
				local u = smoothstep((el - 16.0) / 1.55)
				local walkAmpBg = math.sin(u * math.pi)
				local wPhase = (el - 16.0) * 5.6
				local stepBob = math.abs(math.sin(wPhase)) * 0.14 * walkAmpBg
				bgPos = Vector3.new(
					baseX + math.sin(wPhase) * 0.10 * walkAmpBg,
					bgPivotY - 1.01 - 0.14 * u + stepBob,
					(doorZ + 6.09) + (doorZ + 2.35 - (doorZ + 6.09)) * u
				)
				rootZ = math.rad(math.sin(wPhase) * 3.5 * walkAmpBg)
				waistX = math.rad(-10 * (1 - u) + 16 * u + math.cos(wPhase * 2) * 2.0 * walkAmpBg)
				waistY = math.rad(-math.sin(wPhase) * 6.5 * walkAmpBg)
				waistZ = math.rad(-math.sin(wPhase) * 3.2 * walkAmpBg)
				neckX = math.rad(12 * (1 - u) - 16 * u)
				neckY = math.rad(math.sin(wPhase) * 5.0 * walkAmpBg)
				neckZ = math.rad(12 * math.sin(el * 2.0))
				-- Lengan turun mulus dari atas (+78°) -> terjuntai lurus lemas di samping paha (+9°/-9°)!
				local uDropArm = smoothstep((el - 16.0) / 0.72)
				lShX = math.rad(78 * (1 - uDropArm) + 3 * uDropArm) - math.sin(wPhase) * math.rad(9) * walkAmpBg
				rShX = math.rad(78 * (1 - uDropArm) + 2 * uDropArm) + math.sin(wPhase) * math.rad(9) * walkAmpBg
				lShY = math.rad(-20 * (1 - uDropArm))
				rShY = math.rad(20 * (1 - uDropArm))
				lShZ = math.rad(19 * (1 - uDropArm) + 9 * uDropArm)
				rShZ = math.rad(-19 * (1 - uDropArm) - 9 * uDropArm)
				lElX = math.rad(30 * (1 - uDropArm) + 5 * uDropArm) + math.max(0, -math.sin(wPhase)) * math.rad(7) * walkAmpBg
				rElX = math.rad(30 * (1 - uDropArm) + 5 * uDropArm) + math.max(0, math.sin(wPhase)) * math.rad(7) * walkAmpBg
				lWrX = math.rad(-28 * (1 - uDropArm) - 3 * uDropArm)
				rWrX = math.rad(-28 * (1 - uDropArm) - 3 * uDropArm)
				-- Siklus kaki melangkah
				lHipX = math.rad(4 * (1 - u) + 8 * u) + math.sin(wPhase) * math.rad(22) * walkAmpBg
				rHipX = math.rad(4 * (1 - u) - 6 * u) - math.sin(wPhase) * math.rad(22) * walkAmpBg
				lKneeX = math.rad(-6 * (1 - u) - 12 * u) - math.max(0, -math.cos(wPhase)) * math.rad(34) * walkAmpBg
				rKneeX = math.rad(-6 * (1 - u) - 8 * u) - math.max(0, math.cos(wPhase)) * math.rad(34) * walkAmpBg
				lAnkX = math.rad(2 * (1 - u) + 4 * u) + math.cos(wPhase) * math.rad(10) * walkAmpBg
				rAnkX = math.rad(2 * (1 - u) + 3 * u) - math.cos(wPhase) * math.rad(10) * walkAmpBg
			elseif el >= 17.6 and el < 20.5 then
				-- BERDIRI MENATAP DINGIN DI AMBANG PINTU SEBELUM PINTU TERTUTUP SENDIRI:
				-- Kepala terlihat penuh di dalam bingkai pintu, kedua lengan terjuntai lurus & lemas alami di samping paha!
				local tStand = el - 17.6
				local breath = math.sin(tStand * 2.6)
				local slowSway = math.sin(tStand * 1.25)
				local twitch = (math.sin(el * 29.0) > 0.84) and math.rad(-12) or ((math.cos(el * 23.0) > 0.87) and math.rad(9) or 0)
				local fingerTwitch = (math.sin(el * 17.0) > 0.76) and math.rad(-5) or 0

				bgPos = Vector3.new(baseX + slowSway * 0.10, bgPivotY - 1.15 + breath * 0.04, doorZ + 2.35)
				rootX = math.rad(breath * 1.5)
				rootZ = math.rad(slowSway * 2.6)
				waistX = math.rad(16 + breath * 2.8)
				waistY = math.rad(slowSway * 3.8)
				waistZ = math.rad(-slowSway * 3.0 + breath * 1.0)
				neckX = math.rad(-16 - breath * 2.2)
				neckY = math.rad(math.sin(tStand * 1.4) * 7.0)
				neckZ = math.rad(16) * math.sin(tStand * 1.55) + twitch
				-- Lengan menggantung lurus & lemas di sisi tubuh (lShZ=+9° & rShZ=-9° = pas vertikal alami tanpa A-pose & tanpa menyilang perut!)
				lShX = math.rad(3 + breath * 2.0 + slowSway * 1.4)
				rShX = math.rad(2 + breath * 1.8 - slowSway * 1.4)
				lShY = 0
				rShY = 0
				lShZ = math.rad(9 + breath * 1.2)
				rShZ = math.rad(-9 - breath * 1.2)
				lElX = math.rad(5 + breath * 1.8)
				rElX = math.rad(5 + breath * 1.6)
				lWrX = math.rad(-3 + breath * 1.2 + fingerTwitch)
				rWrX = math.rad(-3 + breath * 1.2 - fingerTwitch)
				-- Posisi kaki tenang sedikit asimetris
				lHipX = math.rad(8 + breath * 1.5); rHipX = math.rad(-6 - breath * 1.2)
				lKneeX = math.rad(-12 - breath * 2.2); rKneeX = math.rad(-8 - breath * 1.5)
				lAnkX = math.rad(4); rAnkX = math.rad(3)
			else
				bgPos = Vector3.new(baseX, bgPivotY - 12, doorZ + 18)
			end

			bg:PivotTo(CFrame.lookAt(bgPos, Vector3.new(baseX, bgPos.Y, doorZ - 8.0)))
			if auraP and auraP.Parent then
				auraP.CFrame = CFrame.new(bgPos.X, porchY + 6.2, bgPos.Z - 0.8)
			end
			local function rotM(name, rx, ry, rz)
				if bgMotors[name] and bgOrigC0[name] then
					bgMotors[name].C0 = bgOrigC0[name] * CFrame.Angles(rx or 0, ry or 0, rz or 0)
				end
			end
			rotM("Root", rootX, rootY, rootZ)
			rotM("Waist", waistX, waistY, waistZ)
			rotM("Neck", neckX, neckY, neckZ)
			rotM("LeftShoulder", lShX, lShY, lShZ)
			rotM("RightShoulder", rShX, rShY, rShZ)
			rotM("LeftElbow", lElX, 0, 0)
			rotM("RightElbow", rElX, 0, 0)
			rotM("LeftWrist", lWrX, 0, lWrZ)
			rotM("RightWrist", rWrX, 0, rWrZ)
			rotM("LeftHip", lHipX, 0, 0)
			rotM("RightHip", rHipX, 0, 0)
			rotM("LeftKnee", lKneeX, 0, 0)
			rotM("RightKnee", rKneeX, 0, 0)
			rotM("LeftAnkle", lAnkX, 0, 0)
			rotM("RightAnkle", rAnkX, 0, 0)

			-- Hitung posisi dunia aktual LeftHand & RightHand via rantai penuh RootPart -> Root -> Waist -> Shoulder -> Elbow -> Wrist (0-frame lag sejati!)
			local upperCF = nil
			local rootPartBg = bg.PrimaryPart or bg:FindFirstChild("RootPart")
			if rootPartBg and bgMotors.Root and bgMotors.Waist then
				upperCF = rootPartBg.CFrame
					* bgMotors.Root.C0 * bgMotors.Root.C1:Inverse()
					* bgMotors.Waist.C0 * bgMotors.Waist.C1:Inverse()
			end
			if bgMotors.LeftShoulder and bgMotors.LeftElbow and bgMotors.LeftWrist then
				local p0CF = upperCF or bgMotors.LeftShoulder.Part0.CFrame
				handLWorld = (p0CF * bgMotors.LeftShoulder.C0 * bgMotors.LeftShoulder.C1:Inverse()
					* bgMotors.LeftElbow.C0 * bgMotors.LeftElbow.C1:Inverse()
					* bgMotors.LeftWrist.C0 * bgMotors.LeftWrist.C1:Inverse()).Position
			elseif bgLeftHand and bgLeftHand.Parent then
				handLWorld = bgLeftHand.Position
			end
			if bgMotors.RightShoulder and bgMotors.RightElbow and bgMotors.RightWrist then
				local p0CF = upperCF or bgMotors.RightShoulder.Part0.CFrame
				handRWorld = (p0CF * bgMotors.RightShoulder.C0 * bgMotors.RightShoulder.C1:Inverse()
					* bgMotors.RightElbow.C0 * bgMotors.RightElbow.C1:Inverse()
					* bgMotors.RightWrist.C0 * bgMotors.RightWrist.C1:Inverse()).Position
			elseif bgRightHand and bgRightHand.Parent then
				handRWorld = bgRightHand.Position
			end
		end

		-- 2) UPDATE 1 PETUGAS BAJU KUNING (Datang normal sambil menyenter mengecek ruangan tanpa bicara -> begitu melihat pemain baru bicara -> dicekik Begu!)
		if el < 5.0 then
			local u = smoothstep((el - 2.3) / 2.7)
			local curZ = (doorZ + 11.5) + (pZ - (doorZ + 11.5)) * u
			local walkAmp = (el < 2.3) and 0 or (el < 4.35 and 1 or smoothstep(1 - (el - 4.35) / 0.65))
			if walkAmp > 0.25 and (el - lastStepSfx) >= 0.38 then
				lastStepSfx = el
				mainkanSfx(SFX_LANGKAH_RINGAN, 0.34 * walkAmp, 0.86 + math.sin(el * 7) * 0.08, 0.5)
			end
			-- Berjalan wajar sambil menyorot senter mengecek sisi kiri-kanan (diam, tanpa gestur berlebihan)
			local scanWalk = math.sin((el - 2.3) * 1.35) * math.rad(16)
			posisikanRigPetugas(petugas1, Vector3.new(p1X, porchY, curZ), Vector3.new(0, 0, -1), {
				walkPhase = el * 7.2,
				walkAmp = walkAmp,
				idleT = el,
				headYaw = scanWalk * 0.65,
				flashYaw = scanWalk,
				flashPitch = math.rad(-4),
				confusedAmt = 0,
			})
		elseif el < 12.5 then
			-- 5.0..6.4s: Cek singkat kiri -> kanan dengan senter (diam tanpa ngomong)
			-- 6.4..12.5s: Begitu melihat pemain -> pandangan & senter tetap lurus ke pemain, berbicara santai & SAMA SEKALI TIDAK SADAR ada Begu di belakangnya!
			local foundU = smoothstep((el - 6.1) / 0.55)
			local checkSweep = math.sin((el - 5.0) * 2.2) * math.rad(24) * (1 - foundU)
			local gentleNod = (el >= 6.5) and (math.sin((el - 6.5) * 2.2) * math.rad(3.5)) or 0
			posisikanRigPetugas(petugas1, Vector3.new(p1X, porchY, pZ), Vector3.new(0, 0, -1), {
				talkAmp = (el >= 6.5 and el < 12.45) and el or 0,
				idleT = el,
				headYaw = checkSweep,
				headPitchExtra = gentleNod,
				flashYaw = checkSweep * 1.05,
				flashPitch = math.rad(-4),
				confusedAmt = 0,
			})
		elseif el < 16.0 then
			-- FASE A (12.5-13.45): Kedua tangan Begu menyergap mendadak dari belakang & mengunci kepala petugas!
			-- FASE B (13.45-14.80): Tarikan brutal tension-then-snap ke atas -> tulang leher tertarik & tubuh LANGSUNG LEMES!
			-- FASE C (14.80-16.0): Badan lemas jatuh ke bawah, kedua tangan Begu masih menahan kepala + tulang leher menggantung!
			local tG = math.clamp((el - 12.5) / 0.36, 0, 1)
			local uGrab = 1 - (1 - tG) * (1 - tG) * (1 - tG)
			local tRipRaw = math.clamp((el - 13.45) / 1.35, 0, 1)
			local uPull = (tRipRaw < 0.42)
				and ((tRipRaw / 0.42) * 0.22)
				or (0.22 + 0.78 * smoothstep((tRipRaw - 0.42) / 0.58))
			local uLimp = smoothstep((el - 13.95) / 0.25)
			local uDrop = smoothstep((el - 14.85) / 0.65)

			-- Kepala tepat di tengah antara kedua tangan Begu Ganjang!
			local midHands = (handLWorld + handRWorld) * 0.5
			local headPt = Vector3.new(midHands.X, midHands.Y - 0.08, midHands.Z - 0.14)
			local targetKaki1 = Vector3.new(headPt.X, headPt.Y - 6.28 - uPull * 2.25, headPt.Z)
			local pos1 = Vector3.new(p1X, porchY, pZ):Lerp(targetKaki1, uGrab)
			local joltX = math.sin((el - 12.5) * 28.0) * 0.06 * uPull * (1 - uDrop)
			local bodyDropDist = (uDrop * uDrop) * 9.5

			posisikanRigPetugas(petugas1, pos1, Vector3.new(0, 0, -1), {
				chokeAmt = uGrab,
				struggle = el - 12.5,
				idleT = el,
				pullStretch = uPull,
				bodyLimp = uLimp,
				bodyDropY = bodyDropDist,
				headWorldPos = (uDrop > 0.02) and headPt or nil,
				bodyPitch = math.rad(-8 * (1 - uLimp) + 6 * uLimp) * uGrab,
				bodyRoll = math.rad(5 * (1 - uLimp)) * uGrab,
				shakeX = joltX,
				senterJatuhCF = (uGrab > 0.3) and senterJatuh1CF or nil,
				topiJatuhCF = (uGrab > 0.35) and topiJatuh1CF or nil,
			})
		elseif el < 16.8 then
			local uDropHead = smoothstep((el - 16.0) / 0.65)
			local midHands = (handLWorld + handRWorld) * 0.5
			local hDropY = (uDropHead * uDropHead) * 9.5
			posisikanRigPetugas(petugas1, Vector3.new(baseX - 25, porchY - 14, doorZ + 35), Vector3.new(0, 0, -1), {
				chokeAmt = 1, bodyLimp = 1, pullStretch = 1, idleT = el,
				headWorldPos = Vector3.new(midHands.X, midHands.Y - 0.12 - hDropY, midHands.Z - 0.14),
				senterJatuhCF = senterJatuh1CF, topiJatuhCF = topiJatuh1CF,
			})
		else
			posisikanRigPetugas(petugas1, Vector3.new(baseX - 25, porchY - 12, doorZ + 35), Vector3.new(0, 0, -1), { senterJatuhCF = senterJatuh1CF, topiJatuhCF = topiJatuh1CF })
		end

		if el >= 19.35 and el < 19.72 then
			local uClose = smoothstep((el - 19.35) / 0.28)
			setSudutPintu(-102 * (1 - uClose))
		elseif el >= 19.72 then
			setSudutPintu(0)
			if el >= 20.15 and el <= 20.95 and gagang and gagang.Parent then
				local rattle = math.sin(el * 52.0) * math.rad(16)
				gagang.CFrame = cfTutupP * offsetGagang * CFrame.Angles(0, 0, rattle)
			end
		end

		if el >= 11.1 and el < 22.5 and (el - lastBeatSfx) >= 0.36 then
			lastBeatSfx = el
			mainkanSfx(SFX_DETAK, 0.42, 0.46, 0.32)
		end

		if cam and kameraSudahPindahBawah then
			local camPos = Vector3.new(baseX, floorY + 4.85, doorZ - 8.2)
			local lookAt = Vector3.new(baseX, floorY + 4.55, doorZ + 3.8)
			local fov = 64
			local roll = 0
			local shake = 0

			if el < 11.1 then
				local drift = math.sin(el * 0.9) * 0.14
				camPos = Vector3.new(baseX + drift, floorY + 4.85, doorZ - 8.1)
				lookAt = Vector3.new(baseX, floorY + 4.65, doorZ + 3.6)
				fov = 62
				if el >= 9.8 then shake = 0.06 end
			elseif el < 16.2 then
				-- Low-angle push-in horor yang mencekam + getaran kencang saat mencekik!
				local u = smoothstep((el - 11.1) / 1.2)
				camPos = Vector3.new(baseX, floorY + 4.35, (doorZ - 8.1) + 1.20 * u)
				lookAt = Vector3.new(baseX, floorY + 4.95 + 0.35 * u, doorZ + 4.2)
				fov = 62 - 10 * u
				roll = math.rad(-4.5 * u) + ((el >= 14.0) and math.sin(el * 18) * math.rad(1.4) or 0)
				shake = (el >= 12.5) and ((el >= 14.0) and 0.28 or 0.18) or 0.09
			elseif el < 22.6 then
				local uBack = smoothstep((el - 16.2) / 2.4)
				camPos = Vector3.new(baseX, floorY + 4.70, (doorZ - 6.55) - 2.45 * uBack)
				lookAt = Vector3.new(baseX, floorY + 4.95 - 0.55 * uBack, doorZ + 1.8)
				fov = 46 + 14 * uBack
				roll = math.rad(-4.5 * (1 - uBack))
				if el >= 19.35 and el <= 20.0 then
					shake = 0.45 * (1 - (el - 19.35) / 0.65)
				else
					shake = 0.06
				end
			else
				shake = 0
			end

			local sX = shake > 0 and (math.sin(el * 63.3) * shake) or 0
			local sY = shake > 0 and (math.cos(el * 55.7) * shake) or 0
			cam.CFrame = CFrame.lookAt(camPos + Vector3.new(sX, sY, 0), lookAt) * CFrame.Angles(0, 0, roll)
			cam.FieldOfView = fov
		end

		if el >= 24.5 then
			if connEnding then connEnding:Disconnect(); connEnding = nil end
		end
	end)
end

remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "mulai_cutscene_ending_chapter1" and type(arg) == "table" then
		jalankanCutsceneEnding(arg)
	elseif aksi == "bab9_kembali_lobi" or aksi == "reset_state_bab_admin" then
		if sedangEnding then
			bersihkanEnding(true)
		end
	end
end)
