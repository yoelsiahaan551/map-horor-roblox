local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteCerita = remotes:WaitForChild("AksiCeritaPos")
local GayaKertas = require(ReplicatedStorage:WaitForChild("GayaKertasUsang"))

local gui = Instance.new("ScreenGui")
gui.Name = "PosKM20Gui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 30
gui.Parent = playerGui

local ContentProvider = game:GetService("ContentProvider")
local suaraKlikPutar = Instance.new("Sound", SoundService)
suaraKlikPutar.Name = "SuaraKlikRodaTelepon"
suaraKlikPutar.SoundId = "rbxasset://sounds/switch.wav"
suaraKlikPutar.Volume = 0.55
suaraKlikPutar.PlaybackSpeed = 1.45

-- Preload seluruh audio jumpscare sejak awal masuk game agar langsung meledak 0ms tanpa telat!
local jsHit = Instance.new("Sound", SoundService)
jsHit.Name = "JumpscareHitPreload"
jsHit.SoundId = "rbxassetid://119115114680552"
jsHit.Volume = 3.0

local jsScreech = Instance.new("Sound", SoundService)
jsScreech.Name = "JumpscareScreechPreload"
jsScreech.SoundId = "rbxassetid://9114022102"
jsScreech.Volume = 2.2

local jsString = Instance.new("Sound", SoundService)
jsString.Name = "JumpscareStringPreload"
jsString.SoundId = "rbxassetid://79245259143363"
jsString.Volume = 1.9

local jsLemariSeram = Instance.new("Sound", SoundService)
jsLemariSeram.Name = "JumpscareLemariSeramPreload"
jsLemariSeram.SoundId = "rbxassetid://6754147732" -- Horror Jumpscare Sound Effect
jsLemariSeram.Volume = 3.2

local jsLemariScp = Instance.new("Sound", SoundService)
jsLemariScp.Name = "JumpscareLemariScpPreload"
jsLemariScp.SoundId = "rbxassetid://19003805011" -- Horror screech/sting
jsLemariScp.Volume = 2.4

-- Suara khusus jumpscare jendela Begu Ganjang Pos KM 20:
-- 1) Satu hentakan logam tajam (jsMetalHit) + dentuman rendah (jsLowThud) dengan volume nyaman di headphone
-- 2) Denging pendek (jsDengingPendek) setelah sosok menghilang sebelum suara hutan kembali
local jsMetalHit = Instance.new("Sound", SoundService)
jsMetalHit.Name = "JumpscareMetalHitPreload"
jsMetalHit.SoundId = "rbxasset://sounds/metal.ogg"
jsMetalHit.Volume = 3.0
jsMetalHit.PlaybackSpeed = 0.78

local jsLowThud = Instance.new("Sound", SoundService)
jsLowThud.Name = "JumpscareLowThudPreload"
jsLowThud.SoundId = "rbxassetid://119115114680552"
jsLowThud.Volume = 4.0
jsLowThud.PlaybackSpeed = 0.72

local jsDengingPendek = Instance.new("Sound", SoundService)
jsDengingPendek.Name = "JumpscareDengingPendekPreload"
jsDengingPendek.SoundId = "rbxassetid://71033223432168"
jsDengingPendek.Looped = true
jsDengingPendek.Volume = 0
jsDengingPendek.PlaybackSpeed = 1.05

task.spawn(function()
	local daftarPreload = { jsHit, jsScreech, jsString, jsLemariSeram, jsLemariScp, jsMetalHit, jsLowThud, jsDengingPendek }
	local idUnik = {}
	local function tambahId(idStr)
		if type(idStr) == "string" and #idStr > 0 and not idUnik[idStr] then
			idUnik[idStr] = true
			table.insert(daftarPreload, idStr)
		end
	end
	local tplBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan") or ReplicatedStorage:WaitForChild("BeguGanjang_Penampakan", 10)
	if tplBegu then
		table.insert(daftarPreload, tplBegu)
		for _, d in ipairs(tplBegu:GetDescendants()) do
			if d:IsA("MeshPart") then
				-- Kirim Instance MeshPart langsung (bukan string MeshId!) agar PreloadAsync memuat tipe Mesh tanpa warning
				table.insert(daftarPreload, d)
				tambahId(d.TextureID)
			elseif d:IsA("SurfaceAppearance") then
				table.insert(daftarPreload, d)
				tambahId("rbxassetid://110934020350287")
				tambahId("rbxassetid://114756406032061")
				tambahId("rbxassetid://134485549688790")
			elseif d:IsA("SpecialMesh") then
				table.insert(daftarPreload, d)
				tambahId(d.TextureId)
			elseif d:IsA("Texture") or d:IsA("Decal") then
				table.insert(daftarPreload, d)
				tambahId(d.Texture)
			end
		end
	end
	pcall(function()
		ContentProvider:PreloadAsync(daftarPreload)
	end)
	-- GPU VRAM warm-up via ViewportFrame terselubung (rasterisasi langsung di GPU agar tidak kena frustum culling!)
	if tplBegu then
		pcall(function()
			local vp = Instance.new("ViewportFrame")
			vp.Name = "_WarmupBeguVRAM"
			vp.Size = UDim2.fromOffset(48, 48)
			vp.Position = UDim2.fromOffset(0, 0)
			vp.BackgroundTransparency = 1
			vp.ImageTransparency = 0.99
			vp.ZIndex = -10
			vp.Active = false
			local wm = Instance.new("WorldModel", vp)
			local warm = tplBegu:Clone()
			for _, d in ipairs(warm:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false
				elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Highlight") then
					d.Enabled = false
				end
			end
			warm:PivotTo(CFrame.new(0, 0, 0))
			warm.Parent = wm
			local cfB, szB = warm:GetBoundingBox()
			local vpCam = Instance.new("Camera", vp)
			vpCam.CFrame = CFrame.lookAt(cfB.Position + Vector3.new(0, 0, math.max(szB.Magnitude * 1.15, 6)), cfB.Position)
			vp.CurrentCamera = vpCam
			vp.Parent = gui
			task.delay(2.0, function()
				if vp and vp.Parent then vp:Destroy() end
			end)
		end)
	end
end)

local function putarHentakanMataJumpscare()
	jsMetalHit.Volume = 3.0
	jsMetalHit.PlaybackSpeed = 0.78
	jsMetalHit.TimePosition = 0
	jsMetalHit:Play()

	jsLowThud.Volume = 4.0
	jsLowThud.PlaybackSpeed = 0.72
	jsLowThud.TimePosition = 0
	jsLowThud:Play()

	jsHit.Volume = 3.6
	jsHit.PlaybackSpeed = 0.98
	jsHit.TimePosition = 0
	jsHit:Play()

	jsString.Volume = 2.5
	jsString.PlaybackSpeed = 1.03
	jsString.TimePosition = 0
	jsString:Play()
end

local function aturRedamSuaraHutanJumpscare(redam, lampuTiang)
	local dur = redam and 0.26 or 1.8
	local info = TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local s1 = SoundService:FindFirstChild("AmbienJangkrikMalam")
	local s2 = SoundService:FindFirstChild("AmbienJangkrikLapis2")
	local s3 = SoundService:FindFirstChild("AmbienSeranggaHutan")
	if s1 and s1:IsA("Sound") then
		TweenService:Create(s1, info, { Volume = redam and 0 or 1.25 }):Play()
	end
	if s2 and s2:IsA("Sound") then
		TweenService:Create(s2, info, { Volume = redam and 0 or 0.95 }):Play()
	end
	if s3 and s3:IsA("Sound") then
		TweenService:Create(s3, info, { Volume = redam and 0 or 0.80 }):Play()
	end
	if redam and suaraAnginServis and suaraAnginServis.IsPlaying then
		TweenService:Create(suaraAnginServis, info, { Volume = 0 }):Play()
	end
	local lt = lampuTiang or workspace:FindFirstChild("LampuTiangBelokan", true)
	local dengung = lt and lt:FindFirstChild("SuaraDengungLampu")
	if dengung and dengung:IsA("Sound") then
		TweenService:Create(dengung, info, { Volume = redam and 0 or 0.14 }):Play()
	end
end

local function putarJumpscareInstan(skalaVol)
	local s = skalaVol or 1.0
	jsHit.Volume = 3.0 * s
	jsHit.PlaybackSpeed = 0.98
	jsHit.TimePosition = 0
	jsHit:Play()

	jsScreech.Volume = 2.2 * s
	jsScreech.PlaybackSpeed = 1.16
	jsScreech.TimePosition = 0
	jsScreech:Play()

	jsString.Volume = 1.9 * s
	jsString.PlaybackSpeed = 1.03
	jsString.TimePosition = 0
	jsString:Play()
end

-- ===== 1. MODAL KERTAS KODE ("SAMBUNGAN DARURAT — PEMATANG SIANTAR — 0417") =====
local modalKertas = Instance.new("Frame", gui)
modalKertas.Name = "ModalKertasKode"
modalKertas.Visible = false
modalKertas.ZIndex = 40
GayaKertas.terapkan(modalKertas, { stempel = "DARURAT // 0417" })

local judulKertas = Instance.new("TextLabel", modalKertas)
judulKertas.ZIndex = 41
GayaKertas.gayaJudul(judulKertas, "KERTAS KODE // RAK GERBONG")

local isiKertas = Instance.new("TextLabel", modalKertas)
isiKertas.Name = "IsiKertasKode"
isiKertas.Size = UDim2.new(1, -40, 1, -110); isiKertas.Position = UDim2.fromOffset(20, 56)
isiKertas.BackgroundTransparency = 1; isiKertas.Font = GayaKertas.FONT_JADUL; isiKertas.TextSize = 24; isiKertas.TextWrapped = true
isiKertas.TextColor3 = GayaKertas.WARNA_TINTA_ISI
isiKertas.Text = "SAMBUNGAN DARURAT\nPEMATANG SIANTAR\n\nKODE : 0417"
isiKertas.ZIndex = 41

local btnTutupKertas = Instance.new("TextButton", modalKertas)
btnTutupKertas.Name = "TombolTutupKertas"
btnTutupKertas.Modal = true
btnTutupKertas.ZIndex = 42
GayaKertas.gayaTombolTutup(btnTutupKertas, "TUTUP")
btnTutupKertas.Activated:Connect(function()
	modalKertas.Visible = false
end)

-- ===== 2. MODAL CATATAN MEJA POS KM 20 =====
local modalCatatan = Instance.new("Frame", gui)
modalCatatan.Name = "ModalCatatanPos"
modalCatatan.Visible = false
modalCatatan.ZIndex = 35
GayaKertas.terapkan(modalCatatan, { stempel = "POS JAGA // KM 20" })

local judulCat = Instance.new("TextLabel", modalCatatan)
judulCat.ZIndex = 36
GayaKertas.gayaJudul(judulCat, "CATATAN PETUGAS // POS KM 20")

local isiCat = Instance.new("TextLabel", modalCatatan)
isiCat.Name = "IsiCatatanPos"
isiCat.Size = UDim2.new(1, -64, 1, -138); isiCat.Position = UDim2.fromOffset(32, 56)
isiCat.BackgroundTransparency = 1; isiCat.Font = GayaKertas.FONT_JADUL; isiCat.TextSize = 18; isiCat.TextWrapped = true
isiCat.TextXAlignment = Enum.TextXAlignment.Left; isiCat.TextYAlignment = Enum.TextYAlignment.Top
isiCat.TextColor3 = GayaKertas.WARNA_TINTA_ISI
isiCat.Text = "Jika ada gerbong berhenti di KM 20, hubungi Stasiun Pematang Siantar lewat sambungan darurat. Jika sambungan putus, tunggu di pos. Pemeriksaan jalur pagi dijadwalkan pukul 05.30."
isiCat.ZIndex = 36

local infoCat = Instance.new("TextLabel", modalCatatan)
infoCat.Size = UDim2.new(1, -64, 0, 26); infoCat.Position = UDim2.new(0, 32, 1, -84)
infoCat.BackgroundTransparency = 1; infoCat.Font = GayaKertas.FONT_JADUL; infoCat.TextSize = 15; infoCat.TextWrapped = true
infoCat.TextColor3 = Color3.fromRGB(134, 42, 30); infoCat.Text = ""; infoCat.ZIndex = 36

local btnTutupCat = Instance.new("TextButton", modalCatatan)
btnTutupCat.Modal = true; btnTutupCat.ZIndex = 37
GayaKertas.gayaTombolTutup(btnTutupCat, "TUTUP")
local sudahBacaCatatanSekali = false
local kunciTutupCatatan = false
btnTutupCat.Activated:Connect(function()
	if kunciTutupCatatan then return end
	modalCatatan.Visible = false
end)

-- ===== 3. TELEPON PUTAR JADUL POS KM 20 (BENTUK FISIK TELEPON HITAM BAKELIT + 4 MENU TEKS POLOS) =====
local panelTel = Instance.new("Frame", gui)
panelTel.Name = "PanelTeleponJadul"
panelTel.AnchorPoint = Vector2.new(0.5, 0.5)
panelTel.Position = UDim2.fromScale(0.5, 0.50)
panelTel.Size = UDim2.fromOffset(356, 404)
panelTel.BackgroundTransparency = 1
panelTel.BorderSizePixel = 0
panelTel.Visible = false
panelTel.ZIndex = 25

local judulTel = Instance.new("TextLabel", panelTel)
judulTel.Size = UDim2.new(1, 0, 0, 15); judulTel.Position = UDim2.fromOffset(0, 0)
judulTel.BackgroundTransparency = 1; judulTel.Font = Enum.Font.Code; judulTel.TextSize = 11
judulTel.TextColor3 = Color3.fromRGB(218, 206, 180)
judulTel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); judulTel.TextStrokeTransparency = 0.20
judulTel.Text = "TELEPON POS KM 20  //  DARURAT"; judulTel.ZIndex = 26

local layarAngka = Instance.new("TextLabel", panelTel)
layarAngka.Name = "LayarNomor"
layarAngka.AnchorPoint = Vector2.new(0.5, 0); layarAngka.Position = UDim2.new(0.5, 0, 0, 17)
layarAngka.Size = UDim2.fromOffset(220, 32)
layarAngka.BackgroundTransparency = 1
layarAngka.Font = Enum.Font.Code; layarAngka.TextSize = 26; layarAngka.TextColor3 = Color3.fromRGB(246, 238, 214)
layarAngka.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); layarAngka.TextStrokeTransparency = 0.14
layarAngka.Text = "_  _  _  _"; layarAngka.ZIndex = 26

local garisAngka = Instance.new("Frame", panelTel)
garisAngka.AnchorPoint = Vector2.new(0.5, 0); garisAngka.Position = UDim2.new(0.5, 0, 0, 50)
garisAngka.Size = UDim2.fromOffset(148, 1)
garisAngka.BackgroundColor3 = Color3.fromRGB(162, 144, 108)
garisAngka.BackgroundTransparency = 0.35; garisAngka.BorderSizePixel = 0; garisAngka.ZIndex = 26

local statusTel = Instance.new("TextLabel", panelTel)
statusTel.Name = "StatusTelepon"
statusTel.Size = UDim2.new(1, 0, 0, 16); statusTel.Position = UDim2.fromOffset(0, 54)
statusTel.BackgroundTransparency = 1; statusTel.Font = Enum.Font.Code; statusTel.TextSize = 11
statusTel.TextColor3 = Color3.fromRGB(212, 204, 186)
statusTel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); statusTel.TextStrokeTransparency = 0.18
statusTel.Text = "Putar 4 digit kode darurat"; statusTel.ZIndex = 26

-- ===== BENTUK FISIK TELEPON MEJA PUTAR HITAM BAKELIT KLASIK =====
local bodiTel = Instance.new("Frame", panelTel)
bodiTel.Name = "BodiTeleponHitam"
bodiTel.AnchorPoint = Vector2.new(0.5, 0)
bodiTel.Position = UDim2.new(0.5, 0, 0, 76)
bodiTel.Size = UDim2.fromOffset(336, 290)
bodiTel.BackgroundTransparency = 1
bodiTel.BorderSizePixel = 0
bodiTel.ZIndex = 26

-- Bayangan halus di bawah alas telepon
local bayanganTel = Instance.new("Frame", bodiTel)
bayanganTel.AnchorPoint = Vector2.new(0.5, 1)
bayanganTel.Position = UDim2.new(0.5, 0, 1, -2)
bayanganTel.Size = UDim2.fromOffset(310, 18)
bayanganTel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bayanganTel.BackgroundTransparency = 0.45
bayanganTel.BorderSizePixel = 0; bayanganTel.ZIndex = 25
Instance.new("UICorner", bayanganTel).CornerRadius = UDim.new(0.5, 0)

-- Kabel spiral hitam melingkar keluar di sisi kiri bawah telepon
for iK = 0, 4 do
	local koil = Instance.new("Frame", bodiTel)
	koil.Position = UDim2.fromOffset(10 - iK * 1.5, 198 + iK * 12)
	koil.Size = UDim2.fromOffset(22, 13)
	koil.Rotation = -14
	koil.BackgroundColor3 = Color3.fromRGB(16, 15, 15)
	koil.BorderSizePixel = 0; koil.ZIndex = 25
	Instance.new("UICorner", koil).CornerRadius = UDim.new(0.5, 0)
	local stKoil = Instance.new("UIStroke", koil)
	stKoil.Color = Color3.fromRGB(54, 50, 46); stKoil.Thickness = 1.2
end

-- Sepasang garpu dudukan gagang (cradle forks) & tombol sakelar logam di atas bahu telepon
for _, sx in ipairs({ 84, 214 }) do
	local garpu = Instance.new("Frame", bodiTel)
	garpu.Position = UDim2.fromOffset(sx, 8)
	garpu.Size = UDim2.fromOffset(38, 42)
	garpu.BackgroundColor3 = Color3.fromRGB(18, 17, 17)
	garpu.BorderSizePixel = 0; garpu.ZIndex = 26
	Instance.new("UICorner", garpu).CornerRadius = UDim.new(0, 10)
	local stG = Instance.new("UIStroke", garpu)
	stG.Color = Color3.fromRGB(56, 52, 48); stG.Thickness = 1.4

	-- Ceruk lengkung dudukan gagang di bagian atas garpu
	local ceruk = Instance.new("Frame", garpu)
	ceruk.AnchorPoint = Vector2.new(0.5, 0)
	ceruk.Position = UDim2.new(0.5, 0, 0, -4)
	ceruk.Size = UDim2.fromOffset(18, 12)
	ceruk.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	ceruk.BorderSizePixel = 0; ceruk.ZIndex = 27
	Instance.new("UICorner", ceruk).CornerRadius = UDim.new(0.5, 0)
end

-- Sepasang tombol pengait (hook-switch plungers) kuningan/krom di tengah dudukan atas
for _, px in ipairs({ 134, 190 }) do
	local plunger = Instance.new("Frame", bodiTel)
	plunger.Position = UDim2.fromOffset(px, 14)
	plunger.Size = UDim2.fromOffset(12, 22)
	plunger.BackgroundColor3 = Color3.fromRGB(118, 110, 96)
	plunger.BorderSizePixel = 0; plunger.ZIndex = 26
	Instance.new("UICorner", plunger).CornerRadius = UDim.new(0, 4)
	local stPl = Instance.new("UIStroke", plunger)
	stPl.Color = Color3.fromRGB(34, 30, 26); stPl.Thickness = 1.2
end

-- Puncak mahkota bodi telepon bakelit (penghubung garpu ke badan utama)
local mahkotaTel = Instance.new("Frame", bodiTel)
mahkotaTel.AnchorPoint = Vector2.new(0.5, 0)
mahkotaTel.Position = UDim2.new(0.5, 0, 0, 24)
mahkotaTel.Size = UDim2.fromOffset(200, 48)
mahkotaTel.BackgroundColor3 = Color3.fromRGB(20, 19, 19)
mahkotaTel.BorderSizePixel = 0; mahkotaTel.ZIndex = 26
Instance.new("UICorner", mahkotaTel).CornerRadius = UDim.new(0, 18)
local stMah = Instance.new("UIStroke", mahkotaTel)
stMah.Color = Color3.fromRGB(58, 54, 48); stMah.Thickness = 1.4

-- Kaki karet telepon di kiri & kanan bawah
for _, kx in ipairs({ 36, 254 }) do
	local kaki = Instance.new("Frame", bodiTel)
	kaki.Position = UDim2.fromOffset(kx, 272)
	kaki.Size = UDim2.fromOffset(46, 11)
	kaki.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
	kaki.BorderSizePixel = 0; kaki.ZIndex = 25
	Instance.new("UICorner", kaki).CornerRadius = UDim.new(0, 4)
end

-- Badan atas miring bakelit hitam
local badanAtasTel = Instance.new("Frame", bodiTel)
badanAtasTel.AnchorPoint = Vector2.new(0.5, 0)
badanAtasTel.Position = UDim2.new(0.5, 0, 0, 38)
badanAtasTel.Size = UDim2.fromOffset(252, 146)
badanAtasTel.BackgroundColor3 = Color3.fromRGB(22, 21, 21)
badanAtasTel.BorderSizePixel = 0; badanAtasTel.ZIndex = 26
Instance.new("UICorner", badanAtasTel).CornerRadius = UDim.new(0, 34)
local stBAtas = Instance.new("UIStroke", badanAtasTel)
stBAtas.Color = Color3.fromRGB(56, 52, 48); stBAtas.Thickness = 1.4

-- Alas bawah melebar khas telepon meja bakelit hitam klasik
local badanBawahTel = Instance.new("Frame", bodiTel)
badanBawahTel.AnchorPoint = Vector2.new(0.5, 0)
badanBawahTel.Position = UDim2.new(0.5, 0, 0, 114)
badanBawahTel.Size = UDim2.fromOffset(304, 162)
badanBawahTel.BackgroundColor3 = Color3.fromRGB(16, 15, 15)
badanBawahTel.BorderSizePixel = 0; badanBawahTel.ZIndex = 26
Instance.new("UICorner", badanBawahTel).CornerRadius = UDim.new(0, 26)
local gradBawahTel = Instance.new("UIGradient", badanBawahTel)
gradBawahTel.Rotation = 90
gradBawahTel.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 162, 158))
local stBBawah = Instance.new("UIStroke", badanBawahTel)
stBBawah.Color = Color3.fromRGB(60, 56, 50); stBBawah.Thickness = 1.6

-- Penutup sambungan mulus agar seluruh bodi bakelit hitam tampak 1 cetakan utuh tanpa garis sambungan di dalam
local penutupSambungan1 = Instance.new("Frame", bodiTel)
penutupSambungan1.AnchorPoint = Vector2.new(0.5, 0)
penutupSambungan1.Position = UDim2.new(0.5, 0, 0, 34)
penutupSambungan1.Size = UDim2.fromOffset(196, 42)
penutupSambungan1.BackgroundColor3 = Color3.fromRGB(20, 19, 19)
penutupSambungan1.BorderSizePixel = 0; penutupSambungan1.ZIndex = 27
Instance.new("UICorner", penutupSambungan1).CornerRadius = UDim.new(0, 14)

local penutupSambungan2 = Instance.new("Frame", bodiTel)
penutupSambungan2.AnchorPoint = Vector2.new(0.5, 0)
penutupSambungan2.Position = UDim2.new(0.5, 0, 0, 96)
penutupSambungan2.Size = UDim2.fromOffset(250, 56)
penutupSambungan2.BackgroundColor3 = Color3.fromRGB(19, 18, 18)
penutupSambungan2.BorderSizePixel = 0; penutupSambungan2.ZIndex = 27
Instance.new("UICorner", penutupSambungan2).CornerRadius = UDim.new(0, 18)

-- Kilau bakelit halus di bahu atas bodi hitam + garis lis bibir bawah
local kilauBodi = Instance.new("Frame", bodiTel)
kilauBodi.AnchorPoint = Vector2.new(0.5, 0)
kilauBodi.Position = UDim2.new(0.5, 0, 0, 42)
kilauBodi.Size = UDim2.fromOffset(186, 3)
kilauBodi.BackgroundColor3 = Color3.fromRGB(255, 248, 232)
kilauBodi.BackgroundTransparency = 0.86
kilauBodi.BorderSizePixel = 0; kilauBodi.ZIndex = 27
Instance.new("UICorner", kilauBodi).CornerRadius = UDim.new(1, 0)

local lisBawahTel = Instance.new("Frame", bodiTel)
lisBawahTel.AnchorPoint = Vector2.new(0.5, 0)
lisBawahTel.Position = UDim2.new(0.5, 0, 0, 266)
lisBawahTel.Size = UDim2.fromOffset(274, 3)
lisBawahTel.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
lisBawahTel.BorderSizePixel = 0; lisBawahTel.ZIndex = 27
Instance.new("UICorner", lisBawahTel).CornerRadius = UDim.new(1, 0)

-- Pelat kuningan mungil di bibir depan telepon tepat di bawah piringan putar
local platDepan = Instance.new("Frame", bodiTel)
platDepan.AnchorPoint = Vector2.new(0.5, 0)
platDepan.Position = UDim2.new(0.5, 0, 0, 260)
platDepan.Size = UDim2.fromOffset(48, 4)
platDepan.BackgroundColor3 = Color3.fromRGB(132, 114, 82)
platDepan.BackgroundTransparency = 0.25
platDepan.BorderSizePixel = 0; platDepan.ZIndex = 27
Instance.new("UICorner", platDepan).CornerRadius = UDim.new(1, 0)

-- Piringan putar terpasang mantap di wajah depan bodi telepon hitam (208x208)
local roda = Instance.new("Frame", bodiTel)
roda.Name = "RodaAngka"
roda.AnchorPoint = Vector2.new(0.5, 0); roda.Position = UDim2.new(0.5, 0, 0, 48)
roda.Size = UDim2.fromOffset(212, 212)
roda.BackgroundColor3 = Color3.fromRGB(22, 20, 19)
roda.BorderSizePixel = 0; roda.ZIndex = 28
Instance.new("UICorner", roda).CornerRadius = UDim.new(0.5, 0)
local stR = Instance.new("UIStroke", roda); stR.Color = Color3.fromRGB(128, 112, 82); stR.Thickness = 2.4

local piringanDalam = Instance.new("Frame", roda)
piringanDalam.AnchorPoint = Vector2.new(0.5, 0.5); piringanDalam.Position = UDim2.fromScale(0.5, 0.5)
piringanDalam.Size = UDim2.fromOffset(194, 194)
piringanDalam.BackgroundColor3 = Color3.fromRGB(34, 31, 28)
piringanDalam.BorderSizePixel = 0; piringanDalam.ZIndex = 28
Instance.new("UICorner", piringanDalam).CornerRadius = UDim.new(0.5, 0)
local stPD = Instance.new("UIStroke", piringanDalam); stPD.Color = Color3.fromRGB(68, 62, 52); stPD.Thickness = 1.2

local rodaPutar = Instance.new("Frame", roda)
rodaPutar.Name = "RodaPutarMekanis"
rodaPutar.AnchorPoint = Vector2.new(0.5, 0.5); rodaPutar.Position = UDim2.fromScale(0.5, 0.5)
rodaPutar.Size = UDim2.fromOffset(194, 194)
rodaPutar.BackgroundTransparency = 1; rodaPutar.BorderSizePixel = 0; rodaPutar.ZIndex = 29

-- Kait penahan jari kuningan di celah kanan terbuka (jam 3:30)
local penahanJari = Instance.new("Frame", roda)
penahanJari.Name = "PenahanJariKuningan"
penahanJari.AnchorPoint = Vector2.new(0.5, 0.5)
penahanJari.Position = UDim2.fromOffset(189, 118)
penahanJari.Size = UDim2.fromOffset(28, 8)
penahanJari.Rotation = 10
penahanJari.BackgroundColor3 = Color3.fromRGB(168, 146, 104)
penahanJari.BorderSizePixel = 0; penahanJari.ZIndex = 33
Instance.new("UICorner", penahanJari).CornerRadius = UDim.new(0, 4)
local stPJ = Instance.new("UIStroke", penahanJari); stPJ.Color = Color3.fromRGB(34, 28, 20); stPJ.Thickness = 1.3

-- Medali kertas tengah berbingkai kuningan
local ringPusat = Instance.new("Frame", roda)
ringPusat.AnchorPoint = Vector2.new(0.5, 0.5); ringPusat.Position = UDim2.fromScale(0.5, 0.5)
ringPusat.Size = UDim2.fromOffset(74, 74)
ringPusat.BackgroundColor3 = Color3.fromRGB(98, 86, 64)
ringPusat.BorderSizePixel = 0; ringPusat.ZIndex = 31
Instance.new("UICorner", ringPusat).CornerRadius = UDim.new(0.5, 0)
local stRP = Instance.new("UIStroke", ringPusat); stRP.Color = Color3.fromRGB(20, 18, 15); stRP.Thickness = 1.6

local pusatRoda = Instance.new("Frame", ringPusat)
pusatRoda.AnchorPoint = Vector2.new(0.5, 0.5); pusatRoda.Position = UDim2.fromScale(0.5, 0.5)
pusatRoda.Size = UDim2.fromOffset(66, 66)
pusatRoda.BackgroundColor3 = Color3.fromRGB(230, 220, 194)
pusatRoda.BorderSizePixel = 0; pusatRoda.ZIndex = 32
Instance.new("UICorner", pusatRoda).CornerRadius = UDim.new(0.5, 0)
local stPR = Instance.new("UIStroke", pusatRoda); stPR.Color = Color3.fromRGB(136, 122, 96); stPR.Thickness = 1

local lblPusatAtas = Instance.new("TextLabel", pusatRoda)
lblPusatAtas.Size = UDim2.new(1, -6, 0, 12); lblPusatAtas.Position = UDim2.fromOffset(3, 12)
lblPusatAtas.BackgroundTransparency = 1; lblPusatAtas.Font = Enum.Font.Code; lblPusatAtas.TextSize = 8
lblPusatAtas.TextColor3 = Color3.fromRGB(108, 96, 76); lblPusatAtas.Text = "JALUR REL"; lblPusatAtas.ZIndex = 33

local lblPusatUtama = Instance.new("TextLabel", pusatRoda)
lblPusatUtama.Size = UDim2.new(1, -4, 0, 20); lblPusatUtama.Position = UDim2.fromOffset(2, 25)
lblPusatUtama.BackgroundTransparency = 1; lblPusatUtama.Font = Enum.Font.Code; lblPusatUtama.TextSize = 11
lblPusatUtama.TextColor3 = Color3.fromRGB(30, 26, 20); lblPusatUtama.Text = "POS KM 20"; lblPusatUtama.ZIndex = 33

local lblPusatBawah = Instance.new("TextLabel", pusatRoda)
lblPusatBawah.Size = UDim2.new(1, -6, 0, 12); lblPusatBawah.Position = UDim2.fromOffset(3, 45)
lblPusatBawah.BackgroundTransparency = 1; lblPusatBawah.Font = Enum.Font.Code; lblPusatBawah.TextSize = 8
lblPusatBawah.TextColor3 = Color3.fromRGB(146, 52, 42); lblPusatBawah.Text = "DARURAT"; lblPusatBawah.ZIndex = 33

local nomorMasuk = ""
local sedangMenghubungi = false
local wsSebelum, jpSebelum, jhSebelum = 16, 50, 7.2
local twPutarAktif = nil

local btnTelepon = nil
local function perbaruiLayarNomor()
	local chars = {}
	for i = 1, 4 do
		local c = string.sub(nomorMasuk, i, i)
		table.insert(chars, (c ~= "") and c or "_")
	end
	layarAngka.Text = table.concat(chars, "  ")
	if btnTelepon then
		local siap = (#nomorMasuk == 4) and (not sedangMenghubungi)
		btnTelepon.TextColor3 = siap and Color3.fromRGB(132, 236, 158) or Color3.fromRGB(168, 184, 170)
	end
end

local function animasiPutarRoda(idx)
	if twPutarAktif then twPutarAktif:Cancel() end
	local sudutPutar = 18 + idx * 5
	rodaPutar.Rotation = 0
	local twGo = TweenService:Create(rodaPutar, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = sudutPutar })
	twPutarAktif = twGo
	twGo:Play()
	twGo.Completed:Connect(function(st)
		if st == Enum.PlaybackState.Completed then
			local twBack = TweenService:Create(rodaPutar, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Rotation = 0 })
			twPutarAktif = twBack
			twBack:Play()
		end
	end)
end

local subHurufPutar = {
	["1"] = "", ["2"] = "ABC", ["3"] = "DEF",
	["4"] = "GHI", ["5"] = "JKL", ["6"] = "MNO",
	["7"] = "PRS", ["8"] = "TUV", ["9"] = "WXY",
	["0"] = "OPR",
}

local urutanAngka = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
local function inputDigitPutar(digit, idx)
	if sedangMenghubungi then return end
	if #nomorMasuk < 4 then
		nomorMasuk = nomorMasuk .. digit
		suaraKlikPutar.PlaybackSpeed = 1.28 + ((idx or 1) * 0.04)
		suaraKlikPutar:Play()
		animasiPutarRoda(idx or 1)
		statusTel.Text = (#nomorMasuk == 4) and "Tekan PANGGIL untuk menyambung" or "Putar 4 digit kode darurat"
		statusTel.TextColor3 = Color3.fromRGB(212, 204, 186)
		perbaruiLayarNomor()
	end
end

for idx, digit in ipairs(urutanAngka) do
	-- Susunan asli telepon putar dengan jarak lega (r=73, step 30°, diameter 30px -> celah bersih ~4.2px, ZERO nempel/nabrak!)
	local sudut = math.rad(-50 - (idx - 1) * 30.0)
	local r = 73
	local bx = 97 + math.cos(sudut) * r
	local by = 97 + math.sin(sudut) * r
	local b = Instance.new("TextButton", rodaPutar)
	b.Name = "Digit_" .. digit
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromOffset(bx, by)
	b.Size = UDim2.fromOffset(30, 30)
	b.BackgroundColor3 = Color3.fromRGB(234, 224, 198)
	b.AutoButtonColor = false; b.BorderSizePixel = 0
	b.Text = ""; b.Modal = true; b.ZIndex = 30
	Instance.new("UICorner", b).CornerRadius = UDim.new(0.5, 0)
	local stb = Instance.new("UIStroke", b); stb.Color = Color3.fromRGB(16, 15, 13); stb.Thickness = 1.8

	local subTxt = subHurufPutar[digit] or ""
	local lblD = Instance.new("TextLabel", b)
	lblD.Size = UDim2.new(1, 0, 0, 16); lblD.Position = UDim2.fromOffset(0, (subTxt == "") and 7 or 2)
	lblD.BackgroundTransparency = 1; lblD.Font = Enum.Font.Code; lblD.TextSize = 14
	lblD.TextColor3 = Color3.fromRGB(24, 21, 17); lblD.Text = digit; lblD.ZIndex = 31

	if subTxt ~= "" then
		local lblS = Instance.new("TextLabel", b)
		lblS.Size = UDim2.new(1, 0, 0, 8); lblS.Position = UDim2.new(0, 0, 1, -10)
		lblS.BackgroundTransparency = 1; lblS.Font = Enum.Font.Code; lblS.TextSize = 7
		lblS.TextColor3 = Color3.fromRGB(108, 98, 82); lblS.Text = subTxt; lblS.ZIndex = 31
	end

	b.MouseButton1Down:Connect(function() b.BackgroundColor3 = Color3.fromRGB(204, 194, 168) end)
	b.MouseButton1Up:Connect(function() b.BackgroundColor3 = Color3.fromRGB(234, 224, 198) end)
	b.MouseLeave:Connect(function() b.BackgroundColor3 = Color3.fromRGB(234, 224, 198) end)
	b.Activated:Connect(function()
		inputDigitPutar(digit, idx)
	end)
end

-- 4 MENU DIBUNGKUS 1 KARTU GELAP RAMPING DI BAWAH TELEPON HITAM AGAR JELAS TERBACA!
local barisBtn = Instance.new("Frame", panelTel)
barisBtn.AnchorPoint = Vector2.new(0.5, 1); barisBtn.Position = UDim2.new(0.5, 0, 1, -1)
barisBtn.Size = UDim2.fromOffset(312, 32)
barisBtn.BackgroundColor3 = Color3.fromRGB(14, 13, 13)
barisBtn.BackgroundTransparency = 0.04
barisBtn.BorderSizePixel = 0; barisBtn.ZIndex = 27
Instance.new("UICorner", barisBtn).CornerRadius = UDim.new(0, 6)
local stBarisMenu = Instance.new("UIStroke", barisBtn)
stBarisMenu.Color = Color3.fromRGB(78, 70, 56); stBarisMenu.Thickness = 1.2

local layoutBaris = Instance.new("UIListLayout", barisBtn)
layoutBaris.FillDirection = Enum.FillDirection.Horizontal
layoutBaris.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutBaris.VerticalAlignment = Enum.VerticalAlignment.Center
layoutBaris.Padding = UDim.new(0, 6)
layoutBaris.SortOrder = Enum.SortOrder.LayoutOrder

local function buatPemisahTeks(order)
	local sep = Instance.new("TextLabel", barisBtn)
	sep.LayoutOrder = order
	sep.Size = UDim2.fromOffset(10, 26)
	sep.BackgroundTransparency = 1
	sep.Font = Enum.Font.Code; sep.TextSize = 13
	sep.TextColor3 = Color3.fromRGB(132, 124, 110)
	sep.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); sep.TextStrokeTransparency = 0.25
	sep.Text = "·"; sep.ZIndex = 28
end

local function buatTombolTeksPolos(nama, teks, order, width, warnaNorm, warnaHover)
	local b = Instance.new("TextButton", barisBtn)
	b.Name = nama; b.LayoutOrder = order
	b.Size = UDim2.fromOffset(width, 28)
	b.BackgroundTransparency = 1; b.BorderSizePixel = 0; b.AutoButtonColor = false
	b.Font = Enum.Font.Code; b.TextSize = 14
	b.TextColor3 = warnaNorm
	b.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); b.TextStrokeTransparency = 0.14
	b.Text = teks; b.Modal = true; b.ZIndex = 28
	b.MouseEnter:Connect(function()
		if b ~= btnTelepon then b.TextColor3 = warnaHover end
	end)
	b.MouseLeave:Connect(function()
		if b ~= btnTelepon then b.TextColor3 = warnaNorm end
	end)
	return b
end

local btnHapus = buatTombolTeksPolos("TombolHapus", "HAPUS", 1, 58, Color3.fromRGB(234, 152, 144), Color3.fromRGB(255, 194, 188))
buatPemisahTeks(2)
btnTelepon = buatTombolTeksPolos("TombolTelepon", "PANGGIL", 3, 72, Color3.fromRGB(168, 184, 170), Color3.fromRGB(178, 255, 196))
buatPemisahTeks(4)
local btnKertas = buatTombolTeksPolos("TombolLihatKertas", "KERTAS", 5, 64, Color3.fromRGB(236, 222, 184), Color3.fromRGB(255, 246, 214))
buatPemisahTeks(6)
local btnTutupTel = buatTombolTeksPolos("TombolTutupTelepon", "TUTUP", 7, 56, Color3.fromRGB(214, 210, 202), Color3.fromRGB(255, 255, 255))

-- Support ketik langsung dari keyboard saat panel telepon putar terbuka
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp or not panelTel.Visible or sedangMenghubungi then return end
	local kc = inp.KeyCode
	local digitMap = {
		[Enum.KeyCode.One] = { "1", 1 }, [Enum.KeyCode.KeypadOne] = { "1", 1 },
		[Enum.KeyCode.Two] = { "2", 2 }, [Enum.KeyCode.KeypadTwo] = { "2", 2 },
		[Enum.KeyCode.Three] = { "3", 3 }, [Enum.KeyCode.KeypadThree] = { "3", 3 },
		[Enum.KeyCode.Four] = { "4", 4 }, [Enum.KeyCode.KeypadFour] = { "4", 4 },
		[Enum.KeyCode.Five] = { "5", 5 }, [Enum.KeyCode.KeypadFive] = { "5", 5 },
		[Enum.KeyCode.Six] = { "6", 6 }, [Enum.KeyCode.KeypadSix] = { "6", 6 },
		[Enum.KeyCode.Seven] = { "7", 7 }, [Enum.KeyCode.KeypadSeven] = { "7", 7 },
		[Enum.KeyCode.Eight] = { "8", 8 }, [Enum.KeyCode.KeypadEight] = { "8", 8 },
		[Enum.KeyCode.Nine] = { "9", 9 }, [Enum.KeyCode.KeypadNine] = { "9", 9 },
		[Enum.KeyCode.Zero] = { "0", 10 }, [Enum.KeyCode.KeypadZero] = { "0", 10 },
	}
	if digitMap[kc] then
		inputDigitPutar(digitMap[kc][1], digitMap[kc][2])
	elseif kc == Enum.KeyCode.Backspace and #nomorMasuk > 0 then
		nomorMasuk = string.sub(nomorMasuk, 1, #nomorMasuk - 1)
		perbaruiLayarNomor()
	elseif (kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter) and #nomorMasuk == 4 then
		sedangMenghubungi = true
		perbaruiLayarNomor()
		statusTel.Text = "Menghubungi " .. nomorMasuk .. "..."
		statusTel.TextColor3 = Color3.fromRGB(246, 218, 138)
		remoteCerita:FireServer("panggil_nomor", nomorMasuk)
	end
end)

local koneksiPoseTelepon = nil
local modelGagangTangan = nil
local sedangPegangTelepon = false
local gagangMejaDisembunyikan = {}

local function aturVisibilitasGagangMeja(sembunyi)
	if sembunyi then
		gagangMejaDisembunyikan = {}
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, d in ipairs(workspace:GetDescendants()) do
				if d.Name == "GagangTelepon" and d:IsA("BasePart") and (d.Position - hrp.Position).Magnitude < 16 then
					table.insert(gagangMejaDisembunyikan, d)
					d.LocalTransparencyModifier = 1
					for _, ch in ipairs(d:GetDescendants()) do
						if ch:IsA("BasePart") then
							table.insert(gagangMejaDisembunyikan, ch)
							ch.LocalTransparencyModifier = 1
						end
					end
				end
			end
		end
	else
		for _, pt in ipairs(gagangMejaDisembunyikan) do
			if pt and pt.Parent then
				pt.LocalTransparencyModifier = 0
			end
		end
		gagangMejaDisembunyikan = {}
	end
end

local function bersihkanGagangTangan()
	sedangPegangTelepon = false
	aturVisibilitasGagangMeja(false)
	if koneksiPoseTelepon then
		koneksiPoseTelepon:Disconnect()
		koneksiPoseTelepon = nil
	end
	if modelGagangTangan and modelGagangTangan.Parent then
		modelGagangTangan:Destroy()
		modelGagangTangan = nil
	end
	local kar = pemain.Character
	if not kar then return end
	-- Pulihkan motor lengan kanan (R15 AnimationConstraint/Motor6D & R6)
	local ut = kar:FindFirstChild("UpperTorso")
	local rua = kar:FindFirstChild("RightUpperArm")
	local rla = kar:FindFirstChild("RightLowerArm")
	local rSh = rua and rua:FindFirstChild("RightShoulder")
	local rEl = rla and rla:FindFirstChild("RightElbow")
	local rShAtt = ut and ut:FindFirstChild("RightShoulderRigAttachment")
	local rElAtt = rua and rua:FindFirstChild("RightElbowRigAttachment")
	if rShAtt and typeof(rShAtt:GetAttribute("BaseCFTel")) == "CFrame" then
		rShAtt.CFrame = rShAtt:GetAttribute("BaseCFTel")
	end
	if rElAtt and typeof(rElAtt:GetAttribute("BaseCFTel")) == "CFrame" then
		rElAtt.CFrame = rElAtt:GetAttribute("BaseCFTel")
	end
	if rSh and rSh:IsA("Motor6D") then
		local b = rSh:GetAttribute("BaseC0Tel")
		if typeof(b) == "CFrame" then rSh.C0 = b end
	end
	if rEl and rEl:IsA("Motor6D") then
		local b = rEl:GetAttribute("BaseC0Tel")
		if typeof(b) == "CFrame" then rEl.C0 = b end
	end
	local torso = kar:FindFirstChild("Torso")
	local rs6 = torso and torso:FindFirstChild("Right Shoulder")
	if rs6 and rs6:IsA("Motor6D") then
		local b = rs6:GetAttribute("BaseC0Tel")
		if typeof(b) == "CFrame" then rs6.C0 = b end
		rs6.MaxVelocity = 0.1
		rs6.DesiredAngle = 0
	end
end

local function aturPegangTeleponKeTelinga(aktif)
	bersihkanGagangTangan()
	if not aktif then return end
	local kar = pemain.Character
	if not kar then return end
	sedangPegangTelepon = true

	-- Sembunyikan gagang telepon di meja supaya tampak benar-benar diangkat ke tangan pemain
	aturVisibilitasGagangMeja(true)

	-- Buat model gagang telepon putar jadul hitam (melengkung klasik dengan corong telinga, corong mulut, & kabel spiral) yang DIPEGANG langsung oleh tangan kanan!
	local tanganKanan = kar:FindFirstChild("RightHand") or kar:FindFirstChild("Right Arm")
	local adalahR6 = (tanganKanan and tanganKanan.Name == "Right Arm")
	if tanganKanan and tanganKanan:IsA("BasePart") then
		local mdl = Instance.new("Model")
		mdl.Name = "GagangTeleponJadul"

		local function buatPartGagang(nama, ukuran, warna, bentuk, mat)
			local p = Instance.new("Part")
			p.Name = nama
			p.Size = ukuran
			p.Color = warna
			p.Material = mat or Enum.Material.SmoothPlastic
			p.Reflectance = 0.12
			p.CanCollide = false
			p.Massless = true
			p.CastShadow = false
			if bentuk then p.Shape = bentuk end
			p.Parent = mdl
			return p
		end

		local hitamKilap = Color3.fromRGB(20, 20, 24)
		local hitamCorong = Color3.fromRGB(16, 16, 20)

		-- Batang gagang melengkung klasik (bagian tengah digenggam tangan, atas & bawah sedikit menekuk ke arah telinga/mulut)
		local pegangan = buatPartGagang("Pegangan", Vector3.new(0.22, 0.72, 0.24), hitamKilap)
		local leherAtas = buatPartGagang("LeherAtas", Vector3.new(0.21, 0.36, 0.22), hitamKilap)
		local leherBawah = buatPartGagang("LeherBawah", Vector3.new(0.21, 0.36, 0.22), hitamKilap)
		-- Corong telinga & corong mulut bulat khas telepon putar jadul
		local bolaAtas = buatPartGagang("BolaTelinga", Vector3.new(0.38, 0.38, 0.38), hitamCorong, Enum.PartType.Ball)
		local cupAtas = buatPartGagang("CupTelinga", Vector3.new(0.14, 0.44, 0.44), hitamCorong, Enum.PartType.Cylinder)
		local kisiAtas = buatPartGagang("KisiTelinga", Vector3.new(0.04, 0.28, 0.28), Color3.fromRGB(68, 70, 76), Enum.PartType.Cylinder)
		local bolaBawah = buatPartGagang("BolaMulut", Vector3.new(0.36, 0.36, 0.36), hitamCorong, Enum.PartType.Ball)
		local cupBawah = buatPartGagang("CupMulut", Vector3.new(0.14, 0.42, 0.42), hitamCorong, Enum.PartType.Cylinder)
		-- Kabel spiral hitam menggantung pendek dari ujung corong mulut
		local kabel1 = buatPartGagang("KabelSpiral1", Vector3.new(0.11, 0.42, 0.11), Color3.fromRGB(14, 14, 18), Enum.PartType.Cylinder)

		local function las(p0, p1, cf)
			local w = Instance.new("Weld")
			w.Part0 = p0
			w.Part1 = p1
			w.C0 = cf
			w.Parent = p1
		end

		-- Las gagang LANGSUNG ke telapak tangan kanan (RightHand untuk R15, ujung bawah Right Arm untuk R6)
		local offTangan = adalahR6
			and (CFrame.new(-0.22, -0.92, -0.14) * CFrame.Angles(math.rad(-22), math.rad(16), math.rad(14)))
			or (CFrame.new(-0.08, -0.06, -0.06) * CFrame.Angles(math.rad(-112), math.rad(10), math.rad(-8)))
		las(tanganKanan, pegangan, offTangan)
		las(pegangan, leherAtas, CFrame.new(-0.06, 0.46, 0) * CFrame.Angles(0, 0, math.rad(18)))
		las(pegangan, leherBawah, CFrame.new(-0.06, -0.46, 0) * CFrame.Angles(0, 0, math.rad(-18)))
		las(leherAtas, bolaAtas, CFrame.new(-0.14, 0.14, 0))
		las(bolaAtas, cupAtas, CFrame.new(-0.16, 0, 0))
		las(cupAtas, kisiAtas, CFrame.new(-0.07, 0, 0))
		las(leherBawah, bolaBawah, CFrame.new(-0.14, -0.14, 0))
		las(bolaBawah, cupBawah, CFrame.new(-0.15, 0, 0))
		las(bolaBawah, kabel1, CFrame.new(0.06, -0.28, 0.04) * CFrame.Angles(0, 0, math.rad(90)))

		mdl.Parent = kar
		modelGagangTangan = mdl
	end

	-- Pose lengan kanan mengangkat tangan & gagang telepon ke samping telinga kanan (R15 & R6) + sembunyikan Tool (Senter/KertasKode)
	local humAwal = kar:FindFirstChildOfClass("Humanoid")
	if humAwal then humAwal:UnequipTools() end
	koneksiPoseTelepon = RunService.Stepped:Connect(function()
		if not sedangPegangTelepon then return end
		local c = pemain.Character
		if not c or not c.Parent then return end
		local hum = c:FindFirstChildOfClass("Humanoid")
		if hum then
			if c:FindFirstChildOfClass("Tool") then hum:UnequipTools() end
		end
		-- R15 (AnimationConstraint & Motor6D): bahu naik & siku menekuk rapi membawa telapak tangan + gagang tepat ke telinga kanan
		local ut = c:FindFirstChild("UpperTorso")
		local rua = c:FindFirstChild("RightUpperArm")
		local rla = c:FindFirstChild("RightLowerArm")
		local rSh = rua and rua:FindFirstChild("RightShoulder")
		local rEl = rla and rla:FindFirstChild("RightElbow")
		local rShAtt = ut and ut:FindFirstChild("RightShoulderRigAttachment")
		local rElAtt = rua and rua:FindFirstChild("RightElbowRigAttachment")
		local rotRSh = CFrame.Angles(math.rad(48), 0, math.rad(-12)) * CFrame.Angles(0, math.rad(34), 0)
		local rotREl = CFrame.Angles(math.rad(96), 0, 0)
		if rSh and rSh:IsA("AnimationConstraint") and rShAtt then
			local b = rShAtt:GetAttribute("BaseCFTel")
			if typeof(b) ~= "CFrame" then
				b = rShAtt.CFrame
				rShAtt:SetAttribute("BaseCFTel", b)
			end
			rShAtt.CFrame = b * rotRSh * rSh.Transform:Inverse()
		elseif rSh and rSh:IsA("Motor6D") then
			local b = rSh:GetAttribute("BaseC0Tel")
			if typeof(b) ~= "CFrame" then
				b = rSh.C0
				rSh:SetAttribute("BaseC0Tel", b)
			end
			rSh.Transform = CFrame.identity
			rSh.C0 = b * rotRSh
		end
		if rEl and rEl:IsA("AnimationConstraint") and rElAtt then
			local b = rElAtt:GetAttribute("BaseCFTel")
			if typeof(b) ~= "CFrame" then
				b = rElAtt.CFrame
				rElAtt:SetAttribute("BaseCFTel", b)
			end
			rElAtt.CFrame = b * rotREl * rEl.Transform:Inverse()
		elseif rEl and rEl:IsA("Motor6D") then
			local b = rEl:GetAttribute("BaseC0Tel")
			if typeof(b) ~= "CFrame" then
				b = rEl.C0
				rEl:SetAttribute("BaseC0Tel", b)
			end
			rEl.Transform = CFrame.identity
			rEl.C0 = b * rotREl
		end
		-- R6: angkat lengan kanan ke atas-samping pipi/telinga kanan agar tangan kanan benar-benar menggenggam gagang di samping telinga!
		local torso = c:FindFirstChild("Torso")
		local rs6 = torso and torso:FindFirstChild("Right Shoulder")
		if rs6 and rs6:IsA("Motor6D") then
			local b = rs6:GetAttribute("BaseC0Tel")
			if typeof(b) ~= "CFrame" then
				b = rs6.C0
				rs6:SetAttribute("BaseC0Tel", b)
			end
			rs6.MaxVelocity = 0
			rs6.DesiredAngle = 0
			rs6.CurrentAngle = 0
			rs6.Transform = CFrame.identity
			rs6.C0 = b * CFrame.Angles(math.rad(-26), math.rad(18), math.rad(132))
		end
	end)
end

local function kunciGerakTelepon(kunci)
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if kunci then
		-- Karakter tetap bebas berjalan/bergerak saat menelepon di Pos (hanya angkat gagang ke telinga)!
		if hrp and hrp.Anchored then
			hrp.Anchored = false
		end
		if hum and hum.WalkSpeed <= 0 then
			hum.WalkSpeed = 12
		end
		aturPegangTeleponKeTelinga(true)
	else
		aturPegangTeleponKeTelinga(false)
		if hrp then
			hrp.Anchored = false
		end
		if hum then
			if hum.WalkSpeed <= 0 then hum.WalkSpeed = 12 end
			if hum.JumpPower <= 0 then hum.JumpPower = 50 end
			if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		end
	end
end

btnHapus.Activated:Connect(function()
	if sedangMenghubungi then return end
	if #nomorMasuk > 0 then
		nomorMasuk = string.sub(nomorMasuk, 1, #nomorMasuk - 1)
		perbaruiLayarNomor()
	end
end)

btnTelepon.Activated:Connect(function()
	if sedangMenghubungi or #nomorMasuk ~= 4 then return end
	sedangMenghubungi = true
	perbaruiLayarNomor()
	statusTel.Text = "Menghubungi " .. nomorMasuk .. "…"
	statusTel.TextColor3 = Color3.fromRGB(255, 224, 142)
	remoteCerita:FireServer("panggil_nomor", nomorMasuk)
end)

-- Buka kembali kertas kode TANPA menghapus angka yang sudah dimasukkan!
btnKertas.Activated:Connect(function()
	if pemain:GetAttribute("PunyaKertasKode") == true or pemain:GetAttribute("PunyaKertasKodeRombongan") == true then
		modalKertas.Visible = true
	end
end)

btnTutupTel.Activated:Connect(function()
	if sedangMenghubungi then return end
	panelTel.Visible = false
	modalKertas.Visible = false
	kunciGerakTelepon(false)
	remoteCerita:FireServer("tutup_telepon")
end)

-- ===== 3B. MODAL SURAT TERLIPAT DI LUAR PINTU POS KM 20 =====
local modalSurat = Instance.new("Frame", gui)
modalSurat.Name = "ModalSuratPos"
modalSurat.Visible = false
modalSurat.ZIndex = 45
GayaKertas.terapkan(modalSurat, { stempel = "TERLIPAT // KM 20" })

local judulSurat = Instance.new("TextLabel", modalSurat)
judulSurat.ZIndex = 46
GayaKertas.gayaJudul(judulSurat, "KERTAS DI DEPAN POS")

local scrollSurat = Instance.new("ScrollingFrame", modalSurat)
scrollSurat.Size = UDim2.new(1, -64, 1, -118)
scrollSurat.Position = UDim2.fromOffset(32, 56)
scrollSurat.BackgroundTransparency = 1
scrollSurat.BorderSizePixel = 0
scrollSurat.ScrollBarThickness = 5
scrollSurat.ScrollBarImageColor3 = Color3.fromRGB(108, 88, 60)
scrollSurat.ScrollingDirection = Enum.ScrollingDirection.Y
scrollSurat.Active = true
scrollSurat.CanvasSize = UDim2.new(0, 0, 0, 210)
scrollSurat.ZIndex = 46

local isiSurat = Instance.new("TextLabel", scrollSurat)
isiSurat.Size = UDim2.new(1, -12, 0, 200)
isiSurat.Position = UDim2.fromOffset(2, 2)
isiSurat.BackgroundTransparency = 1
isiSurat.Font = GayaKertas.FONT_JADUL
isiSurat.TextSize = 18
isiSurat.TextColor3 = GayaKertas.WARNA_TINTA_ISI
isiSurat.TextWrapped = true
isiSurat.TextXAlignment = Enum.TextXAlignment.Left
isiSurat.TextYAlignment = Enum.TextYAlignment.Top
isiSurat.Text = "“Kalau kau mencari gerbong yang berhenti tadi malam, buka buku jaga di lantai dua menara. Cari halaman bertanda KM 20. Pintu bawah terkunci. Kuncinya ada di kotak kecil di belakang dinding menara.”"
isiSurat.ZIndex = 46

local btnTutupSurat = Instance.new("TextButton", modalSurat)
btnTutupSurat.Name = "TombolTutupSurat"
btnTutupSurat.Modal = true
btnTutupSurat.ZIndex = 46
GayaKertas.gayaTombolTutup(btnTutupSurat, "TUTUP")

local bolehTutupSurat = true
local tokenBacaSurat = 0

btnTutupSurat.Activated:Connect(function()
	if not modalSurat.Visible or not bolehTutupSurat then return end
	modalSurat.Visible = false
	remoteCerita:FireServer("tutup_surat_pos")
end)

-- Penahan kursor khusus PC/laptop saat modal terbuka dalam mode First-Person:
-- Modal=true membebaskan kursor mouse agar bisa klik tombol Tutup/Telepon tanpa memutar kamera belakang
local penahanKursorModal = Instance.new("TextButton", gui)
penahanKursorModal.Name = "PenahanKursorModalPos"
penahanKursorModal.Size = UDim2.fromScale(1, 1)
penahanKursorModal.Position = UDim2.fromScale(0, 0)
penahanKursorModal.BackgroundTransparency = 1
penahanKursorModal.BorderSizePixel = 0
penahanKursorModal.Text = ""
penahanKursorModal.AutoButtonColor = false
penahanKursorModal.Modal = true
penahanKursorModal.Visible = false
penahanKursorModal.ZIndex = 1

local function perbaruiTasModalPos()
	local adaModal = modalKertas.Visible or modalCatatan.Visible or panelTel.Visible or modalSurat.Visible
	penahanKursorModal.Visible = adaModal
	if adaModal then
		UserInputService.MouseIconEnabled = true
	end
	if _G._AturSembunyiTasUI then
		_G._AturSembunyiTasUI("modal_pos", adaModal)
	else
		pcall(function()
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not adaModal)
		end)
	end
end
modalKertas:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalPos)
modalCatatan:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalPos)
panelTel:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalPos)
modalSurat:GetPropertyChangedSignal("Visible"):Connect(perbaruiTasModalPos)

-- ===== 4. TIRAI FADE TIDUR & CAHAYA SENJA LOKAL =====
local tiraiTidur = Instance.new("Frame", gui)
tiraiTidur.Name = "TiraiTidurPos"
tiraiTidur.Size = UDim2.fromScale(1, 1)
tiraiTidur.BackgroundColor3 = Color3.fromRGB(4, 4, 6)
tiraiTidur.BackgroundTransparency = 1
tiraiTidur.BorderSizePixel = 0
tiraiTidur.ZIndex = 50

local teksTidur = Instance.new("TextLabel", tiraiTidur)
teksTidur.AnchorPoint = Vector2.new(0.5, 0.5); teksTidur.Position = UDim2.fromScale(0.5, 0.5)
teksTidur.Size = UDim2.new(0.88, 0, 0, 88); teksTidur.BackgroundTransparency = 1
teksTidur.Font = Enum.Font.GothamBold; teksTidur.TextSize = 36; teksTidur.TextWrapped = true
teksTidur.TextColor3 = Color3.fromRGB(240, 234, 218); teksTidur.TextTransparency = 1
teksTidur.Text = "Menunggu petugas giliran pagi pukul 05.30…"; teksTidur.ZIndex = 51

local function aturCahayaSenjaLokal(posModel, spotBr, ptBr, enabled)
	if not posModel then return end
	local partSenja = posModel:FindFirstChild("CahayaSenjaJendela")
	if not partSenja then return end
	local sp = partSenja:FindFirstChild("SorotSenja")
	local pt = partSenja:FindFirstChild("PendarSenja")
	local dur = enabled and 1.2 or 4.8
	if sp and sp:IsA("SpotLight") then
		if enabled then sp.Enabled = true end
		local tw = TweenService:Create(sp, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Brightness = spotBr,
		})
		tw:Play()
		if not enabled then
			tw.Completed:Connect(function() sp.Enabled = false end)
		end
	end
	if pt and pt:IsA("PointLight") then
		if enabled then pt.Enabled = true end
		local tw = TweenService:Create(pt, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Brightness = ptBr,
		})
		tw:Play()
		if not enabled then
			tw.Completed:Connect(function() pt.Enabled = false end)
		end
	end
end

local function aturLampuTiangLokal(lampuTiang, menyala)
	if not lampuTiang or not lampuTiang:IsA("BasePart") then return end
	local pl = lampuTiang:FindFirstChildOfClass("PointLight")
	local sp = lampuTiang:FindFirstChildOfClass("SpotLight")
	local bb = lampuTiang:FindFirstChild("TitikCahayaJauh")
	local bm = lampuTiang:FindFirstChild("SorotVolumetrikLampu")
	if menyala then
		lampuTiang.Material = Enum.Material.Neon
		lampuTiang.Color = Color3.fromRGB(255, 214, 118)
		if pl then pl.Brightness = 1.65 end
		if sp then sp.Brightness = 2.75 end
		if bb then bb.Enabled = true; bb.Brightness = 1.15 end
		if bm and bm:IsA("Beam") then bm.Enabled = false end
	else
		lampuTiang.Material = Enum.Material.SmoothPlastic
		lampuTiang.Color = Color3.fromRGB(64, 58, 52)
		if pl then pl.Brightness = 0.08 end
		if sp then sp.Brightness = 0.1 end
		if bb then bb.Enabled = false end
		if bm and bm:IsA("Beam") then bm.Enabled = false end
	end
end

local function terapkanSuasanaSoreOranye()
	Lighting.ClockTime = 17.80
	Lighting.Brightness = 0.65
	Lighting.ExposureCompensation = -0.05
	Lighting.OutdoorAmbient = Color3.fromRGB(115, 62, 32)
	Lighting.Ambient = Color3.fromRGB(58, 34, 20)
	Lighting.ColorShift_Top = Color3.fromRGB(255, 138, 48)
	Lighting.FogColor = Color3.fromRGB(175, 88, 38)
	Lighting.FogStart = 35
	Lighting.FogEnd = 450
	local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmos then
		atmos.Density = 0.28
		atmos.Haze = 0.85
		atmos.Color = Color3.fromRGB(255, 120, 42)
		atmos.Decay = Color3.fromRGB(150, 52, 20)
	end
end

local function terapkanSuasanaMalamGelap()
	Lighting.ClockTime = 20.80
	Lighting.Brightness = 0.22
	Lighting.ExposureCompensation = -0.18
	Lighting.Ambient = Color3.fromRGB(8, 11, 18)
	Lighting.OutdoorAmbient = Color3.fromRGB(12, 17, 28)
	Lighting.ColorShift_Top = Color3.fromRGB(32, 46, 76)
	Lighting.FogColor = Color3.fromRGB(6, 9, 15)
	Lighting.FogStart = 22
	Lighting.FogEnd = 310
	local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmos then
		atmos.Density = 0.34
		atmos.Offset = 0.14
		atmos.Color = Color3.fromRGB(14, 20, 34)
		atmos.Decay = Color3.fromRGB(6, 9, 16)
		atmos.Glare = 0.02
		atmos.Haze = 2.0
	end
end

local koneksiJalurServis = nil
local suaraAnginServis = Instance.new("Sound", SoundService)
suaraAnginServis.Name = "SuaraAnginJalurServis"
suaraAnginServis.SoundId = "rbxassetid://9112775175" -- ProSoundEffects: Eerie Ambience (tanpa uuhhh.wav!)
suaraAnginServis.Looped = true
suaraAnginServis.PlaybackSpeed = 1.0
suaraAnginServis.Volume = 0

local function hentikanEfekJalurServis()
	if koneksiJalurServis then
		koneksiJalurServis:Disconnect()
		koneksiJalurServis = nil
	end
	if suaraAnginServis.IsPlaying then
		suaraAnginServis:Stop()
	end
end

_G._HentikanEfekPosKM20 = function()
	hentikanEfekJalurServis()
	kunciGerakTelepon(false)
	if _G._KoneksiLockPetugas then
		_G._KoneksiLockPetugas:Disconnect()
		_G._KoneksiLockPetugas = nil
	end
	sudahBacaCatatanSekali = false
	kunciTutupCatatan = false
	sedangMenghubungi = false
	tiraiTidur.BackgroundTransparency = 1
	tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	tiraiTidur.Visible = false
	teksTidur.TextTransparency = 1
	panelTel.Visible = false
	modalKertas.Visible = false
	modalCatatan.Visible = false
	modalSurat.Visible = false
end

	-- ===== 5. HUBUNGKAN TOOL KertasKode DI INVENTARIS (PC & HP) =====
local terhubung = {}
local function pantauToolKertas(tool)
	if not tool or not tool:IsA("Tool") or tool.Name ~= "KertasKode" or terhubung[tool] then return end
	terhubung[tool] = true
	tool.Activated:Connect(function()
		modalKertas.Visible = true
	end)
end

local function pasangPantauContainer(container)
	if not container then return end
	for _, ch in ipairs(container:GetChildren()) do pantauToolKertas(ch) end
	container.ChildAdded:Connect(pantauToolKertas)
end

pasangPantauContainer(pemain:WaitForChild("Backpack"))
if pemain.Character then pasangPantauContainer(pemain.Character) end
pemain.CharacterAdded:Connect(function(kar)
	pasangPantauContainer(kar)
	tiraiTidur.BackgroundTransparency = 1
	teksTidur.TextTransparency = 1
	panelTel.Visible = false
	modalKertas.Visible = false
	modalCatatan.Visible = false
end)

-- ===== 6. EVENT DARI SERVER (AksiCeritaPos) =====
remoteCerita.OnClientEvent:Connect(function(aksi, arg)
	if aksi == "buka_kertas" then
		if _G._HentikanArahanKertas then _G._HentikanArahanKertas() end
		modalKertas.Visible = true
		local prK = workspace:FindFirstChild("PromptAmbilKertas", true)
		if prK and prK:IsA("ProximityPrompt") then
			prK.Enabled = false
		end
	elseif aksi == "buka_catatan" then
		local punyaK = (arg == true)
		infoCat.Text = punyaK and "" or "Kamu belum mengambil kertas kode! Kembali ke rak darurat gerbong."
		modalCatatan.Visible = true
		if not sudahBacaCatatanSekali then
			sudahBacaCatatanSekali = true
			kunciTutupCatatan = true
			btnTutupCat.Text = "Membaca…"
			btnTutupCat.BackgroundColor3 = Color3.fromRGB(92, 74, 52)
			task.delay(4.0, function()
				kunciTutupCatatan = false
				btnTutupCat.Text = "Tutup"
				btnTutupCat.BackgroundColor3 = Color3.fromRGB(54, 40, 28)
			end)
		end
	elseif aksi == "buka_telepon" then
		nomorMasuk = ""
		sedangMenghubungi = false
		statusTel.Text = "Putar 4 digit nomor sambungan darurat"
		statusTel.TextColor3 = Color3.fromRGB(204, 198, 184)
		perbaruiLayarNomor()
		kunciGerakTelepon(true)
		roda.Visible = true
		panelTel.Visible = true
	elseif aksi == "telepon_gagal" then
		sedangMenghubungi = false
		statusTel.Text = "Nomor tidak terdaftar, coba lagi"
		statusTel.TextColor3 = Color3.fromRGB(255, 118, 108)
		perbaruiLayarNomor()
	elseif aksi == "telepon_menyambung" then
		panelTel.Visible = false
		modalKertas.Visible = false
	elseif aksi == "telepon_tekan_kait" then
		local cam = workspace.CurrentCamera
		if cam then
			local cf0 = cam.CFrame
			TweenService:Create(cam, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = cf0 * CFrame.Angles(math.rad(-2.2), 0, 0),
			}):Play()
		end
	elseif aksi == "telepon_letak_gemetar" then
		local cam = workspace.CurrentCamera
		if cam then
			task.spawn(function()
				local cfBase = cam.CFrame
				for i = 1, 7 do
					local dx = (i % 2 == 0 and 0.045 or -0.045)
					local dy = (i % 2 == 0 and -0.025 or 0.025)
					cam.CFrame = cfBase * CFrame.new(dx, dy, 0) * CFrame.Angles(0, 0, math.rad(i % 2 == 0 and 0.65 or -0.65))
					task.wait(0.08)
				end
				cam.CFrame = cfBase
			end)
		end
	elseif aksi == "telepon_tutup_tahan_gerak" then
		-- Telepon sudah diletakkan -> tutup panel, lepas gagang dari tangan, karakter tetap bebas berjalan!
		sedangMenghubungi = false
		panelTel.Visible = false
		modalKertas.Visible = false
		kunciGerakTelepon(false)
	elseif aksi == "layar_gelap_teks" and type(arg) == "table" then
		local kalimat = tostring(arg.teks or "5 menit kemudian…")
		local tahan = tonumber(arg.durasiTahan) or 2.6
		gui.Enabled = true
		panelTel.Visible = false
		modalKertas.Visible = false
		modalCatatan.Visible = false
		modalSurat.Visible = false
		tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		tiraiTidur.BackgroundTransparency = 1
		tiraiTidur.Visible = true
		teksTidur.Text = kalimat
		teksTidur.TextTransparency = 1
		task.spawn(function()
			local twIn = TweenService:Create(tiraiTidur, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { BackgroundTransparency = 0 })
			twIn:Play()
			twIn.Completed:Wait()
			task.wait(0.2)
			TweenService:Create(teksTidur, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
			task.wait(0.55 + tahan)
			TweenService:Create(teksTidur, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
			task.wait(0.55)
			local twOut = TweenService:Create(tiraiTidur, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
			twOut:Play()
			twOut.Completed:Wait()
			tiraiTidur.Visible = false
		end)
	elseif aksi == "transisi_gelap_singkat" then
		local durMasuk = (type(arg) == "table" and tonumber(arg.durasiMasuk)) or 0.16
		local durTahan = (type(arg) == "table" and tonumber(arg.durasiTahan)) or 0.18
		local durKeluar = (type(arg) == "table" and tonumber(arg.durasiKeluar)) or 0.24
		local lepasOtomatis = not (type(arg) == "table" and arg.tungguSelesai == true)
		if type(arg) == "table" and arg.tutupModal ~= false then
			modalKertas.Visible = false
			modalCatatan.Visible = false
			modalSurat.Visible = false
			if not sedangMenghubungi then panelTel.Visible = false end
		end
		gui.Enabled = true
		tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		tiraiTidur.Visible = true
		teksTidur.TextTransparency = 1
		TweenService:Create(tiraiTidur, TweenInfo.new(durMasuk, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.04,
		}):Play()
		if lepasOtomatis then
			task.delay(durMasuk + durTahan, function()
				local twOut = TweenService:Create(tiraiTidur, TweenInfo.new(durKeluar, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					BackgroundTransparency = 1,
				})
				twOut:Play()
				twOut.Completed:Connect(function()
					if tiraiTidur.BackgroundTransparency >= 0.99 then
						tiraiTidur.Visible = false
					end
				end)
			end)
		end
	elseif aksi == "transisi_gelap_buka" then
		local durKeluar = (type(arg) == "table" and tonumber(arg.durasiKeluar)) or 0.28
		local twOut = TweenService:Create(tiraiTidur, TweenInfo.new(durKeluar, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		})
		twOut:Play()
		twOut.Completed:Connect(function()
			if tiraiTidur.BackgroundTransparency >= 0.99 then
				tiraiTidur.Visible = false
			end
		end)
	elseif aksi == "tutup_modal_surat_paksa" then
		modalSurat.Visible = false
	elseif aksi == "telepon_selesai" then
		sedangMenghubungi = false
		panelTel.Visible = false
		modalKertas.Visible = false
		kunciGerakTelepon(false)
	elseif aksi == "berbaring_dipan" then
		local cam = workspace.CurrentCamera
		if cam and typeof(arg) == "Vector3" then
			cam.CameraType = Enum.CameraType.Scriptable
			if _G._TwBerbaringPos then _G._TwBerbaringPos:Cancel() end
			_G._TwBerbaringPos = TweenService:Create(cam, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(arg + Vector3.new(-4.8, 3.2, -3.5), arg + Vector3.new(0.5, 0.8, 0)),
			})
			_G._TwBerbaringPos:Play()
		end
	elseif aksi == "mulai_tidur_pos" then
		panelTel.Visible = false
		modalKertas.Visible = false
		modalCatatan.Visible = false
		TweenService:Create(tiraiTidur, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			BackgroundTransparency = 0,
		}):Play()
		task.delay(1.8, function()
			TweenService:Create(teksTidur, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				TextTransparency = 0,
			}):Play()
		end)
	elseif aksi == "bangun_0530_mulai" and type(arg) == "table" then
		-- Terapkan suasana sore ke-oranye-an hangat redup (tidak terlalu terang)
		terapkanSuasanaSoreOranye()
		aturCahayaSenjaLokal(arg.posPos, 0.85, 0.55, true)
		aturLampuTiangLokal(arg.lampuTiang, false)

		local cam = workspace.CurrentCamera
		local posJam = arg.posJam or Vector3.new(72.02, 5.55, -233.30)
		local posDipan = arg.posDipan or Vector3.new(82.4, -1.5, -233.2)
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(Vector3.new(posDipan.X - 1.5, posDipan.Y + 2.4, posJam.Z), posJam)
			TweenService:Create(cam, TweenInfo.new(4.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = CFrame.lookAt(Vector3.new(posJam.X + 4.3, posJam.Y - 0.65, posJam.Z), posJam),
			}):Play()
		end

		TweenService:Create(teksTidur, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			TextTransparency = 1,
		}):Play()
		task.delay(0.35, function()
			TweenService:Create(tiraiTidur, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
			}):Play()
		end)
	elseif aksi == "bangun_0530_jendela" and type(arg) == "table" then
		-- Mendekati jendela: kamera tepat di depan kaca (di depan kepala pemain) agar tidak pernah menembus kepala/rambut
		local cam = workspace.CurrentCamera
		local posJen = arg.posJendela or Vector3.new(71.6, 2.2, -233.3)
		local kar = pemain.Character
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			TweenService:Create(cam, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = CFrame.lookAt(Vector3.new(posJen.X + 1.05, posJen.Y + 0.25, posJen.Z), Vector3.new(posJen.X - 30, posJen.Y + 2.4, posJen.Z)),
			}):Play()
		end
		local atmosSore = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmosSore then
			TweenService:Create(atmosSore, TweenInfo.new(5.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Density = 0.28,
				Haze = 0.85,
				Color = Color3.fromRGB(255, 120, 42),
				Decay = Color3.fromRGB(150, 52, 20),
			}):Play()
		end
		TweenService:Create(Lighting, TweenInfo.new(5.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			ClockTime = 17.80,
			Brightness = 0.65,
			ExposureCompensation = -0.05,
			OutdoorAmbient = Color3.fromRGB(115, 62, 32),
			Ambient = Color3.fromRGB(58, 34, 20),
			ColorShift_Top = Color3.fromRGB(255, 138, 48),
			FogColor = Color3.fromRGB(175, 88, 38),
			FogStart = 35,
			FogEnd = 450,
		}):Play()
		aturCahayaSenjaLokal(arg.posPos, 0.25, 0.15, false)
	elseif aksi == "bangun_0530_selesai" then
		tiraiTidur.BackgroundTransparency = 1
		teksTidur.TextTransparency = 1
		terapkanSuasanaSoreOranye()
		if type(arg) == "table" then
			aturLampuTiangLokal(arg.lampuTiang, true)
			if arg.posPos then aturCahayaSenjaLokal(arg.posPos, 0.25, 0.15, false) end
		end
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 0
				end
			end
		end
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			if hum then
				cam.CameraSubject = hum
			end
		end
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.JumpHeight = 7.2
		end
	elseif aksi == "cutscene_sosok_jendela_siap" then
		modalKertas.Visible = false
		modalCatatan.Visible = false
		panelTel.Visible = false
		modalSurat.Visible = false
		gui.Enabled = true
		tiraiTidur.Visible = true
		tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		TweenService:Create(tiraiTidur, TweenInfo.new(0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.04,
		}):Play()
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:UnequipTools()
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
		end
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
		end
	elseif aksi == "cutscene_sosok_jendela_mulai" and type(arg) == "table" then
		-- Sembunyikan tubuh lokal pemain selama menatap keluar jendela pos agar tidak menghalangi frame kamera
		local kar = pemain.Character
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end

		-- Arahkan kamera LEBIH DULU di balik tirai hitam agar GPU merender 100% wujud Begu Ganjang (semua MeshPart & PBR) sebelum tirai terbuka!
		local camPre = workspace.CurrentCamera
		local cfTargetPre = (camPre and typeof(arg.posKam) == "Vector3" and typeof(arg.posLihat) == "Vector3")
			and CFrame.lookAt(arg.posKam, arg.posLihat) or nil
		local fovAkhirPre = tonumber(arg.fovTarget) or 23
		if camPre and cfTargetPre then
			camPre.CameraType = Enum.CameraType.Scriptable
			camPre.CFrame = cfTargetPre
			camPre.FieldOfView = arg.jumpscare and math.max(16, fovAkhirPre - 6) or fovAkhirPre
		end
		-- Pastikan model SosokPetugasJendela sudah ada di klien & sempat ter-rasterisasi beberapa frame di balik tirai hitam
		local tTungguMdl = os.clock()
		local mdlSiap = (typeof(arg.modelSosok) == "Instance" and arg.modelSosok.Parent) and arg.modelSosok or workspace:FindFirstChild("SosokPetugasJendela", true)
		while not (mdlSiap and mdlSiap.Parent) and (os.clock() - tTungguMdl < 0.35) do
			RunService.RenderStepped:Wait()
			mdlSiap = (typeof(arg.modelSosok) == "Instance" and arg.modelSosok.Parent) and arg.modelSosok or workspace:FindFirstChild("SosokPetugasJendela", true)
		end

		for _ = 1, 5 do
			RunService.RenderStepped:Wait()
		end

		-- Setelah 100% ter-render utuh di GPU, baru buka tirai hitam & ledakkan jumpscare secara serempak!
		TweenService:Create(tiraiTidur, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		-- Redupkan cahaya sekitar secukupnya agar pohon & rumput di luar tetap terbaca samar namun tidak terlalu gelap
		local infoRedup = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		TweenService:Create(Lighting, infoRedup, {
			ClockTime = 3.28,
			Brightness = 0.17,
			ExposureCompensation = -0.24,
			Ambient = Color3.fromRGB(7, 10, 16),
			OutdoorAmbient = Color3.fromRGB(10, 14, 24),
			ColorShift_Top = Color3.fromRGB(26, 38, 62),
			FogColor = Color3.fromRGB(6, 9, 15),
			FogStart = 20,
			FogEnd = 265,
		}):Play()
		local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmos then
			TweenService:Create(atmos, infoRedup, {
				Density = 0.34,
				Offset = 0.14,
				Color = Color3.fromRGB(13, 19, 32),
				Decay = Color3.fromRGB(6, 9, 15),
				Glare = 0.02,
				Haze = 2.0,
			}):Play()
		end

		-- Redam suara angin dan serangga sesaat untuk memberi jeda hening pendek saat lampu tiang berkedip
		aturRedamSuaraHutanJumpscare(true, arg.lampuTiang)

		-- Gerakkan napas pelan & kemiringan kepala mencekam pada Begu Ganjang desain Ruang Bawah Tanah (menatap tajam ke jendela pos)
		task.spawn(function()
			local mdl = (typeof(arg.modelSosok) == "Instance") and arg.modelSosok or nil
			if not (mdl and mdl.Parent) then
				local tWait = os.clock()
				while os.clock() - tWait < 1.2 do
					mdl = workspace:FindFirstChild("SosokPetugasJendela", true)
					if mdl then break end
					task.wait(0.03)
				end
			end
			if mdl and mdl.Parent then
				local isRealistis = (mdl:GetAttribute("IsR15Realistis") == true)
				if isRealistis then
					local mNeck = mdl:FindFirstChild("Neck", true)
					local mWaist = mdl:FindFirstChild("Waist", true)
					local mLS = mdl:FindFirstChild("LeftShoulder", true)
					local mRS = mdl:FindFirstChild("RightShoulder", true)
					local baseNeck = (mNeck and mNeck:IsA("Motor6D")) and mNeck.C0 or nil
					local baseWaist = (mWaist and mWaist:IsA("Motor6D")) and mWaist.C0 or nil
					local baseLS = (mLS and mLS:IsA("Motor6D")) and mLS.C0 or nil
					local baseRS = (mRS and mRS:IsA("Motor6D")) and mRS.C0 or nil

					local tAnim0 = os.clock()
					local connB5
					connB5 = RunService.RenderStepped:Connect(function()
						if not (mdl and mdl.Parent) then
							if connB5 then connB5:Disconnect() end
							return
						end
						local el = os.clock() - tAnim0
						local breath = math.sin(el * 2.1)
						local cock = math.sin(el * 1.15)
						local twitch = (math.sin(el * 29.0) > 0.88) and math.rad(5.5) or 0
						if baseWaist and mWaist and mWaist.Parent then
							mWaist.C0 = baseWaist * CFrame.Angles(math.rad(-2.2 * breath), 0, math.rad(1.4 * cock))
						end
						if baseNeck and mNeck and mNeck.Parent then
							mNeck.C0 = baseNeck * CFrame.Angles(math.rad(3.0 * breath), math.rad(3.5 * cock), math.rad(6.0 * cock) + twitch)
						end
						if baseLS and mLS and mLS.Parent then
							mLS.C0 = baseLS * CFrame.Angles(math.rad(4.0 * breath), 0, math.rad(2.0 * cock))
						end
						if baseRS and mRS and mRS.Parent then
							mRS.C0 = baseRS * CFrame.Angles(math.rad(-3.5 * breath), 0, math.rad(-2.0 * cock))
						end
					end)
				else
					for _, d in ipairs(mdl:GetDescendants()) do
						if d:IsA("Bone") then
							d.Transform = CFrame.identity
						end
					end
				end
			end
		end)

		local cam = workspace.CurrentCamera
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posLihat) == "Vector3" then
			cam.CameraType = Enum.CameraType.Scriptable
			local cfTarget = CFrame.lookAt(arg.posKam, arg.posLihat)
			local fovAkhir = tonumber(arg.fovTarget) or 23
			cam.CFrame = cfTarget
			if arg.jumpscare then
				-- Langsung ledakkan suara jumpscare kencang 0ms & sentakan kamera tepat saat sosok Begu Ganjang muncul di jendela!
				putarHentakanMataJumpscare()
				cam.FieldOfView = math.max(16, fovAkhir - 6)
				TweenService:Create(cam, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					FieldOfView = fovAkhir,
				}):Play()

				local tGetar0 = os.clock()
				local connGetar
				connGetar = RunService.RenderStepped:Connect(function()
					local el = os.clock() - tGetar0
					if el >= 0.85 or cam.CameraType ~= Enum.CameraType.Scriptable then
						if connGetar then connGetar:Disconnect() end
						if cam.CameraType == Enum.CameraType.Scriptable then
							cam.CFrame = cfTarget
						end
						return
					end
					local amp = (el < 0.30) and (1.0 - el * 0.8) or math.max(0, (0.85 - el) / 0.55) * 0.40
					local dx = (math.sin(el * 76) * 0.28 + math.cos(el * 112) * 0.10) * amp
					local dy = (math.cos(el * 66) * 0.20 + math.sin(el * 96) * 0.08) * amp
					local rot = math.rad((math.sin(el * 60) * 4.2) * amp)
					cam.CFrame = cfTarget * CFrame.new(dx, dy, 0) * CFrame.Angles(0, 0, rot)
				end)
			else
				cam.FieldOfView = fovAkhir
			end
		end
	elseif aksi == "cutscene_sosok_jendela_mata_muncul" and type(arg) == "table" then
		-- Tepat saat dua mata merah muncul di bawah lampu tiang: mainkan satu hentakan logam tajam + dentuman rendah & sentakan kamera pendek
		putarHentakanMataJumpscare()

		local cam = workspace.CurrentCamera
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posLihat) == "Vector3" then
			cam.CameraType = Enum.CameraType.Scriptable
			local cfTarget = CFrame.lookAt(arg.posKam, arg.posLihat)
			local fovAkhir = tonumber(arg.fovTarget) or 23
			TweenService:Create(cam, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				FieldOfView = fovAkhir,
			}):Play()

			local tGetar0 = os.clock()
			local connGetar
			connGetar = RunService.RenderStepped:Connect(function()
				local el = os.clock() - tGetar0
				if el >= 0.55 or cam.CameraType ~= Enum.CameraType.Scriptable then
					if connGetar then connGetar:Disconnect() end
					if cam.CameraType == Enum.CameraType.Scriptable then
						cam.CFrame = cfTarget
					end
					return
				end
				local amp = (el < 0.22) and (1.0 - el * 1.2) or math.max(0, (0.55 - el) / 0.33) * 0.35
				local dx = (math.sin(el * 72) * 0.20 + math.cos(el * 108) * 0.08) * amp
				local dy = (math.cos(el * 64) * 0.16 + math.sin(el * 94) * 0.06) * amp
				local rot = math.rad((math.sin(el * 58) * 2.8) * amp)
				cam.CFrame = cfTarget * CFrame.new(dx, dy, 0) * CFrame.Angles(0, 0, rot)
			end)
		end
	elseif aksi == "cutscene_sosok_jendela_hilang" and type(arg) == "table" then
		-- Kedipan gelap sangat singkat saat sosok tinggi di luar jendela menghilang
		tiraiTidur.Visible = true
		tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		TweenService:Create(tiraiTidur, TweenInfo.new(0.11, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.08,
		}):Play()
		task.delay(0.18, function()
			TweenService:Create(tiraiTidur, TweenInfo.new(0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				BackgroundTransparency = 1,
			}):Play()
		end)

		-- Setelah sosok hilang, sisakan denging pendek sebelum suara hutan kembali
		jsDengingPendek.TimePosition = 0
		jsDengingPendek.Volume = 0.24
		if not jsDengingPendek.IsPlaying then
			jsDengingPendek:Play()
		end
		task.delay(0.55, function()
			TweenService:Create(jsDengingPendek, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Volume = 0,
			}):Play()
			task.delay(1.40, function()
				if jsDengingPendek.IsPlaying and jsDengingPendek.Volume <= 0.02 then
					jsDengingPendek:Stop()
				end
				aturRedamSuaraHutanJumpscare(false)
			end)
		end)

		local cam = workspace.CurrentCamera
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posLihat) == "Vector3" then
			TweenService:Create(cam, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(arg.posKam + Vector3.new(-0.35, 0.05, 0), arg.posLihat),
				FieldOfView = tonumber(arg.fovTarget) or 60,
			}):Play()
		end
	elseif aksi == "cutscene_cek_lampu_kiri_kanan" and type(arg) == "table" then
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.lihatKiri) == "Vector3" and typeof(arg.lihatKanan) == "Vector3" then
			cam.CameraType = Enum.CameraType.Scriptable
			local posKam = arg.posKam
			local cfTengah = CFrame.lookAt(posKam, arg.lihatTengah or arg.lihatKiri)
			local cfKiri = CFrame.lookAt(posKam, arg.lihatKiri)
			local cfKanan = CFrame.lookAt(posKam, arg.lihatKanan)
			-- Suara embusan angin malam mencekam selama menoleh kanan -> kiri -> refleks lock ke Petugas!
			local sAngin = Instance.new("Sound", SoundService)
			sAngin.Name = "SuaraAnginCekLampu"
			sAngin.SoundId = "rbxassetid://9112775175" -- ProSoundEffects: Eerie Ambience (angin malam asli)
			sAngin.Looped = true
			sAngin.PlaybackSpeed = 1.0
			sAngin.Volume = 0.05
			sAngin:Play()
			TweenService:Create(sAngin, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.45 }):Play()

			local function mainkanWhooshAngin(speed)
				local sw = Instance.new("Sound", SoundService)
				sw.SoundId = "rbxassetid://98988586485880" -- Wind Whoosh SFX asli
				sw.PlaybackSpeed = math.clamp((speed or 0.55) * 1.8, 0.8, 1.35)
				sw.Volume = 0.55
				sw:Play()
				TweenService:Create(sw, TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play()
				game:GetService("Debris"):AddItem(sw, 1.1)
			end

			task.spawn(function()
				-- 1) Menoleh pelan ke KANAN dulu (arah jalur Menara Sinyal di seberang rel — masih sepi)
				mainkanWhooshAngin(0.48)
				TweenService:Create(cam, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = cfKanan,
					FieldOfView = 62,
				}):Play()
				task.wait(1.85)
				if cam.CameraType ~= Enum.CameraType.Scriptable then sAngin:Destroy(); return end
				-- 2) Menoleh pelan ke KIRI rel (mengecek arah gerbong)
				mainkanWhooshAngin(0.42)
				TweenService:Create(cam, TweenInfo.new(1.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = cfKiri,
					FieldOfView = 62,
				}):Play()
				task.wait(1.95)
				if cam.CameraType ~= Enum.CameraType.Scriptable then sAngin:Destroy(); return end
				-- 3) Kembali menoleh ke KANAN -> langsung refleks LOCK mengikuti Petugas yang sedang berjalan datang dari seberang rel!
				mainkanWhooshAngin(0.62)
				TweenService:Create(cam, TweenInfo.new(0.72, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
					CFrame = cfTengah,
					FieldOfView = 54,
				}):Play()
				task.delay(3.5, function()
					if sAngin and sAngin.Parent then
						TweenService:Create(sAngin, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0 }):Play()
						game:GetService("Debris"):AddItem(sAngin, 1.6)
					end
				end)
			end)
		end
	elseif aksi == "cutscene_dialog_petugas" and type(arg) == "table" then
		-- Simpan sementara tool yang dipegang (KertasKode / Senter) & sembunyikan tubuh + SurfaceGui/BillboardGui lokal agar tidak melayang di samping Petugas
		local kar = pemain.Character
		if kar then
			local hum = kar:FindFirstChildOfClass("Humanoid")
			if hum then hum:UnequipTools() end
			for _, inst in ipairs(kar:GetDescendants()) do
				if inst:IsA("BasePart") then
					inst.LocalTransparencyModifier = 1
				elseif inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
					if inst:GetAttribute("_AsliCutscene") == nil then
						inst:SetAttribute("_AsliCutscene", inst.Enabled)
					end
					inst.Enabled = false
				end
			end
			-- Cegah tool (KertasKode/Senter) muncul melayang jika pemain menekan angka 1/2 saat dialog berlangsung
			if not kar:GetAttribute("_GuardToolPetugas") then
				kar:SetAttribute("_GuardToolPetugas", true)
				kar.ChildAdded:Connect(function(ch)
					if kar:GetAttribute("_SedangCutscenePetugas") and ch:IsA("Tool") then
						task.defer(function()
							local h = kar:FindFirstChildOfClass("Humanoid")
							if h then h:UnequipTools() end
						end)
					end
				end)
			end
			kar:SetAttribute("_SedangCutscenePetugas", true)
		end
		-- Kunci kamera (refleks lock) mengikuti Petugas yang sedang berjalan dari seberang rel sampai berhenti di depan pemain!
		local cam = workspace.CurrentCamera
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posLihat) == "Vector3" then
			cam.CameraType = Enum.CameraType.Scriptable
			if _G._KoneksiLockPetugas then
				_G._KoneksiLockPetugas:Disconnect()
				_G._KoneksiLockPetugas = nil
			end
			local targetPart = arg.targetPart
			if targetPart and targetPart:IsA("BasePart") then
				TweenService:Create(cam, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					FieldOfView = 52,
				}):Play()
				_G._KoneksiLockPetugas = RunService.RenderStepped:Connect(function(dt)
					if not (targetPart and targetPart.Parent) or cam.CameraType ~= Enum.CameraType.Scriptable then
						if _G._KoneksiLockPetugas then
							_G._KoneksiLockPetugas:Disconnect()
							_G._KoneksiLockPetugas = nil
						end
						return
					end
					local cfIngin = CFrame.lookAt(arg.posKam, targetPart.Position + Vector3.new(0, 0.75, 0))
					cam.CFrame = cam.CFrame:Lerp(cfIngin, math.min(1, dt * 7.5))
				end)
			else
				TweenService:Create(cam, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(arg.posKam, arg.posLihat),
					FieldOfView = 54,
				}):Play()
			end
		end
	elseif aksi == "cutscene_lirik_gerbong_usap_mata" and type(arg) == "table" then
		if _G._KoneksiLockPetugas then
			_G._KoneksiLockPetugas:Disconnect()
			_G._KoneksiLockPetugas = nil
		end
		-- Karakter menoleh ke arah gerbong di kejauhan lalu menoleh kembali dengan mulus ke arah Petugas (tanpa layar gelap)
		tiraiTidur.BackgroundTransparency = 1
		local cam = workspace.CurrentCamera
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posGerbong) == "Vector3" and typeof(arg.posPetugas) == "Vector3" then
			task.spawn(function()
				cam.CameraType = Enum.CameraType.Scriptable
				TweenService:Create(cam, TweenInfo.new(1.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(arg.posKam, arg.posGerbong),
					FieldOfView = 52,
				}):Play()
				task.wait(1.75)
				if cam and cam.CameraType == Enum.CameraType.Scriptable then
					TweenService:Create(cam, TweenInfo.new(1.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						CFrame = CFrame.lookAt(arg.posKam, arg.posPetugas),
						FieldOfView = 56,
					}):Play()
				end
			end)
		end
	elseif aksi == "reset_state_bab_admin" then
		if _G._HentikanEfekPosKM20 then
			_G._HentikanEfekPosKM20()
		end
		if jsDengingPendek and jsDengingPendek.IsPlaying then
			jsDengingPendek:Stop()
		end
		aturRedamSuaraHutanJumpscare(false, type(arg) == "table" and arg.lampuTiang or nil)
		local blurLama = Lighting:FindFirstChild("BlurKetindihan")
		if blurLama then blurLama:Destroy() end
		for _, sndNama in ipairs({ "SuaraKeretaKetindihan", "SuaraDengingKetindihan", "SuaraAnginCekLampu" }) do
			local sLama = SoundService:FindFirstChild(sndNama)
			if sLama then sLama:Destroy() end
		end
		local kar = pemain.Character
		if kar then
			kar:SetAttribute("_SedangCutscenePetugas", false)
			for _, inst in ipairs(kar:GetDescendants()) do
				if inst:IsA("BasePart") then
					inst.LocalTransparencyModifier = 0
				elseif inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
					local asli = inst:GetAttribute("_AsliCutscene")
					if asli ~= nil then
						inst.Enabled = asli
						inst:SetAttribute("_AsliCutscene", nil)
					end
				end
			end
		end
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.Anchored = false
		end
		if hum then
			hum.PlatformStand = false
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.JumpHeight = 7.2
		end
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = 70
			if hum then
				cam.CameraSubject = hum
			end
		end
		local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
		if type(arg) == "table" and arg.sore == true then
			terapkanSuasanaSoreOranye()
		elseif type(arg) == "table" and arg.malam == true then
			Lighting.ClockTime = 3.28
			Lighting.Brightness = 0.22
			Lighting.ExposureCompensation = -0.22
			Lighting.Ambient = Color3.fromRGB(8, 11, 18)
			Lighting.OutdoorAmbient = Color3.fromRGB(12, 17, 28)
			Lighting.ColorShift_Top = Color3.fromRGB(32, 46, 76)
			Lighting.FogColor = Color3.fromRGB(6, 9, 15)
			Lighting.FogStart = 22
			Lighting.FogEnd = 310
			if atmos then
				atmos.Density = 0.34
				atmos.Offset = 0.14
				atmos.Color = Color3.fromRGB(14, 20, 34)
				atmos.Decay = Color3.fromRGB(6, 9, 16)
				atmos.Glare = 0.02
				atmos.Haze = 2.0
			end
		end
	elseif aksi == "cutscene_sosok_jendela_selesai" then
		if _G._KoneksiLockPetugas then
			_G._KoneksiLockPetugas:Disconnect()
			_G._KoneksiLockPetugas = nil
		end
		tiraiTidur.BackgroundTransparency = 1
		-- Pulihkan pencahayaan malam normal & suara hutan ketika pemain mendapat kontrol kembali
		if Lighting.ClockTime < 6 or Lighting.ClockTime > 18 then
			local infoPulih = TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			TweenService:Create(Lighting, infoPulih, {
				ClockTime = 3.28,
				Brightness = 0.22,
				ExposureCompensation = -0.22,
				Ambient = Color3.fromRGB(8, 11, 18),
				OutdoorAmbient = Color3.fromRGB(12, 17, 28),
				ColorShift_Top = Color3.fromRGB(32, 46, 76),
				FogColor = Color3.fromRGB(6, 9, 15),
				FogStart = 22,
				FogEnd = 310,
			}):Play()
			local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmos then
				TweenService:Create(atmos, infoPulih, {
					Density = 0.34,
					Offset = 0.14,
					Color = Color3.fromRGB(14, 20, 34),
					Decay = Color3.fromRGB(6, 9, 16),
					Glare = 0.02,
					Haze = 2.0,
				}):Play()
			end
		end
		aturRedamSuaraHutanJumpscare(false, type(arg) == "table" and arg.lampuTiang or nil)
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		if kar then
			kar:SetAttribute("_SedangCutscenePetugas", false)
			for _, inst in ipairs(kar:GetDescendants()) do
				if inst:IsA("BasePart") then
					inst.LocalTransparencyModifier = 0
				elseif inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
					local asli = inst:GetAttribute("_AsliCutscene")
					if asli ~= nil then
						inst.Enabled = asli
						inst:SetAttribute("_AsliCutscene", nil)
					end
				end
			end
		end
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if cam then
			TweenService:Create(cam, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FieldOfView = 70,
			}):Play()
			cam.CameraType = Enum.CameraType.Custom
			if hum then
				cam.CameraSubject = hum
			end
		end
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.JumpHeight = 7.2
		end
	elseif aksi == "kedip_lampu_tiang_sekali" and type(arg) == "table" then
		-- Lampu tiang berkedip sekali saat siluet mulai berjalan menuju pos (pemain tetap bebas bergerak & kamera bebas)
		local lt = arg.lampuTiang
		if lt then
			local snd = Instance.new("Sound")
			snd.SoundId = "rbxasset://sounds/switch.wav"
			snd.Volume = 0.55
			snd.PlaybackSpeed = 1.45
			snd.Parent = game:GetService("SoundService")
			snd:Play()
			game:GetService("Debris"):AddItem(snd, 2)
			aturLampuTiangLokal(lt, false)
			task.delay(0.24, function()
				aturLampuTiangLokal(lt, true)
			end)
		end
	elseif aksi == "cutscene_zoom_rel_kosong" and type(arg) == "table" then
		-- Animasi kamera zoom menyusuri rel kosong tempat gerbong yang hilang
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posTarget) == "Vector3" then
			if kar then
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(arg.posKam, arg.posTarget)
			cam.FieldOfView = 66
			TweenService:Create(cam, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.lookAt(arg.posKam + Vector3.new(0, 0.25, 3.0), arg.posTarget),
				FieldOfView = 26,
			}):Play()
			task.delay(3.45, function()
				TweenService:Create(cam, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					FieldOfView = 70,
				}):Play()
				cam.CameraType = Enum.CameraType.Custom
				if hum then cam.CameraSubject = hum end
				if kar then
					for _, bp in ipairs(kar:GetDescendants()) do
						if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
					end
				end
			end)
		end
	elseif aksi == "cutscene_cek_lemari_darah" and type(arg) == "table" then
		-- Kamera zoom ke dalam lemari melihat selimut penuh bercak darah + suara kaget singkat
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local posKam = typeof(arg.posKam) == "Vector3" and arg.posKam or nil
		local posTarget = typeof(arg.posTarget) == "Vector3" and arg.posTarget or nil
		local durasi = tonumber(arg.durasi) or 7.4
		if cam and posKam and posTarget then
			if kar then
				if hum then hum:UnequipTools() end
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end
			local cfTarget = CFrame.lookAt(posKam, posTarget)
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = cfTarget
			cam.FieldOfView = 58

			-- Begitu pintu lemari terbuka (0.38s): putar suara jumpscare horor mencekam + sentakan zoom & getaran kamera!
			task.delay(0.38, function()
				jsLemariSeram.Volume = 3.2
				jsLemariSeram.PlaybackSpeed = 0.96
				jsLemariSeram.TimePosition = 0
				jsLemariSeram:Play()

				jsLowThud.Volume = 3.4
				jsLowThud.PlaybackSpeed = 0.72
				jsLowThud.TimePosition = 0
				jsLowThud:Play()

				jsScreech.Volume = 1.9
				jsScreech.PlaybackSpeed = 0.88
				jsScreech.TimePosition = 0
				jsScreech:Play()

				jsLemariScp.Volume = 2.1
				jsLemariScp.PlaybackSpeed = 0.95
				jsLemariScp.TimePosition = 0
				jsLemariScp:Play()

				if cam and cam.CameraType == Enum.CameraType.Scriptable then
					TweenService:Create(cam, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
						FieldOfView = 34,
					}):Play()
					for i = 1, 8 do
						if cam.CameraType ~= Enum.CameraType.Scriptable then break end
						local amp = 1 - (i / 9)
						local dx = (i % 2 == 0 and 0.14 or -0.14) * amp
						local dy = (i % 3 == 0 and 0.10 or -0.09) * amp
						local rot = math.rad((i % 2 == 0 and 2.2 or -2.2) * amp)
						cam.CFrame = cfTarget * CFrame.new(dx, dy, 0) * CFrame.Angles(0, 0, rot)
						task.wait(0.035)
					end
					if cam.CameraType == Enum.CameraType.Scriptable then
						cam.CFrame = cfTarget
					end
				end
			end)

			task.delay(durasi, function()
				if cam then
					TweenService:Create(cam, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						FieldOfView = 70,
					}):Play()
					cam.CameraType = Enum.CameraType.Custom
					if hum then cam.CameraSubject = hum end
				end
				if kar then
					for _, bp in ipairs(kar:GetDescendants()) do
						if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
					end
				end
			end)
		end
	elseif aksi == "cutscene_ketindihan_kereta" and type(arg) == "table" then
		-- Cutscene tidur ketindihan: penglihatan samar-samar (blur + kelopak mata setengah terbuka tidak bisa gerak) + cahaya & suara kereta melintas di luar jendela!
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local posDipan = typeof(arg.posDipan) == "Vector3" and arg.posDipan or nil
		local posJen = typeof(arg.posJendela) == "Vector3" and arg.posJendela or nil
		if cam and posDipan and posJen then
			if kar then
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end
			cam.CameraType = Enum.CameraType.Scriptable
			local posMata = posDipan + Vector3.new(1.2, 1.55, 0)
			local titikLihat = posJen + Vector3.new(0, 1.1, 0)
			cam.CFrame = CFrame.lookAt(posMata, titikLihat)
			cam.FieldOfView = 64

			local blur = Instance.new("BlurEffect")
			blur.Name = "BlurKetindihan"
			blur.Size = 14
			blur.Parent = game:GetService("Lighting")

			-- Suara deru kereta samar-samar melintas di luar pos saat ketindihan
			local sKereta = Instance.new("Sound")
			sKereta.Name = "SuaraKeretaKetindihan"
			sKereta.SoundId = "rbxassetid://9113116638"
			sKereta.Volume = 0
			sKereta.PlaybackSpeed = 0.80
			local rev = Instance.new("ReverbSoundEffect")
			rev.DecayTime = 2.6
			rev.WetLevel = -3
			rev.Parent = sKereta
			sKereta.Parent = SoundService
			sKereta:Play()

			-- Suara denging telinga / sakit kepala ("niiiittt...") saat ketindihan
			local sDenging = Instance.new("Sound")
			sDenging.Name = "SuaraDengingKetindihan"
			sDenging.SoundId = "rbxassetid://71033223432168"
			sDenging.Looped = true
			sDenging.Volume = 0
			sDenging.PlaybackSpeed = 1.85 -- ~2 kHz nada denging telinga sakit kepala yang realistis
			local revD = Instance.new("ReverbSoundEffect")
			revD.DecayTime = 1.8
			revD.WetLevel = -5
			revD.Parent = sDenging
			sDenging.Parent = SoundService
			sDenging:Play()

			if _G._TwBerbaringPos then _G._TwBerbaringPos:Cancel() end
			gui.Enabled = true
			panelTel.Visible = false
			modalKertas.Visible = false
			modalCatatan.Visible = false
			tiraiTidur.Visible = true
			tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			-- Fase 1 (0.0..3.4s): Langsung tutup mata rapat ke GELAP PENUH (0.55s) lalu jeda tidur gelap tenang sebelum ketindihan
			tiraiTidur.BackgroundTransparency = 0.85
			teksTidur.TextTransparency = 1

			task.spawn(function()
				local function tampilTeksGelap(kalimat, durasiTahan)
					teksTidur.Text = kalimat
					teksTidur.TextTransparency = 1
					TweenService:Create(teksTidur, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
					task.wait(0.6 + durasiTahan)
					TweenService:Create(teksTidur, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
					task.wait(0.65)
				end

				-- Fase 1 (0.0..7.8s): Tutup mata rapat ke GELAP PENUH + narasi layar gelap agar pemain paham alurnya
				local twTutup = TweenService:Create(tiraiTidur, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { BackgroundTransparency = 0 })
				twTutup:Play()
				twTutup.Completed:Wait()
				tiraiTidur.BackgroundTransparency = 0
				task.wait(0.35)
				tampilTeksGelap("Aku pun tertidur…", 2.2)
				-- Mulai suara denging telinga ("niiiittt...") perlahan saat teks ketindihan muncul
				TweenService:Create(sDenging, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0.24 }):Play()
				tampilTeksGelap("Tetapi saat tidur, tubuhku seperti ditindih sesuatu…", 2.6)

				-- Fase 2 (7.8..9.8s): Mulai ketindihan — kelopak mata perlahan terbuka samar-samar, penglihatan buram, denging menguat
				TweenService:Create(sDenging, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.46 }):Play()
				TweenService:Create(tiraiTidur, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 0.46 }):Play()
				TweenService:Create(blur, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = 7 }):Play()
				task.wait(1.4)
				-- Kedip berat karena ketindihan
				TweenService:Create(tiraiTidur, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.14 }):Play()
				task.wait(0.45)

				-- Fase 3 (9.65..15.2s): Sorot cahaya lampu kereta melintas -> roda mendekat, melambat -> 1 benturan logam sambungan -> hening sebentar -> menjauh
				TweenService:Create(tiraiTidur, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 0.64 }):Play()
				TweenService:Create(blur, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = 3 }):Play()
				TweenService:Create(sKereta, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = 0.56, PlaybackSpeed = 0.85 }):Play()
				TweenService:Create(sDenging, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = 0.36 }):Play()
				task.wait(1.5)
				-- Melambat
				TweenService:Create(sKereta, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0.16, PlaybackSpeed = 0.38 }):Play()
				task.wait(1.15)
				-- Satu benturan logam sambungan gerbong + hening sebentar
				do
					local sBentur = Instance.new("Sound")
					sBentur.SoundId = "rbxassetid://9119992790"
					sBentur.Volume = 0.72
					sBentur.PlaybackSpeed = 0.78
					sBentur.Parent = SoundService
					sBentur:Play()
					game:GetService("Debris"):AddItem(sBentur, 2.0)
				end
				sKereta.Volume = 0.02
				task.wait(1.05)
				-- Suara roda kembali berjalan menjauh
				TweenService:Create(sKereta, TweenInfo.new(1.0, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0.42, PlaybackSpeed = 0.88 }):Play()
				task.wait(1.7)

				-- Fase 4 (15.1..18.2s): Cahaya kereta berlalu pergi, suara deru & denging meredup, kelopak mata menutup lelah kembali tertidur ke GELAP PENUH
				TweenService:Create(sKereta, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0 }):Play()
				TweenService:Create(sDenging, TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0 }):Play()
				TweenService:Create(blur, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Size = 20 }):Play()
				TweenService:Create(tiraiTidur, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { BackgroundTransparency = 0 }):Play()
				task.wait(2.4)

				-- Fase 5 (17.6..22.4s): Narasi layar gelap sebelum bangun agar pemain paham transisi ke sore hari
				tampilTeksGelap("Aku pun bangun setelah mengalami hal buruk semalam…", 3.1)
				task.wait(0.6)
				if blur and blur.Parent then blur:Destroy() end
				if sKereta and sKereta.Parent then sKereta:Destroy() end
				if sDenging and sDenging.Parent then sDenging:Destroy() end
			end)

			-- Getaran halus kamera (berusaha gerak tapi tubuh terkunci ketindihan)
			local t0 = os.clock()
			local connKet
			connKet = RunService.RenderStepped:Connect(function()
				local el = os.clock() - t0
				if el >= 22.4 or cam.CameraType ~= Enum.CameraType.Scriptable then
					if connKet then connKet:Disconnect() end
					if blur and blur.Parent then blur:Destroy() end
					return
				end
				local goyangX = math.sin(el * 3.1) * 0.04 + math.sin(el * 11.0) * 0.012
				local goyangY = math.cos(el * 2.4) * 0.035
				cam.CFrame = CFrame.lookAt(posMata, titikLihat + Vector3.new(0, goyangY * 4, goyangX * 6))
			end)
		end
	elseif aksi == "cutscene_senja_malam_menara" and type(arg) == "table" then
		-- Cutscene saat tiba di Menara Sinyal: hentikan loop cahaya jalur servis agar tidak menimpa malam gelap
		hentikanEfekJalurServis()
		local Lighting = game:GetService("Lighting")
		local cam = workspace.CurrentCamera
		local posPintu = typeof(arg.posPintu) == "Vector3" and arg.posPintu or nil
		if cam and posPintu then
			panelTel.Visible = false
			modalKertas.Visible = false
			modalCatatan.Visible = false
			cam.CameraType = Enum.CameraType.Scriptable

			local posKam1 = posPintu + Vector3.new(12.5, 4.2, 22.0)
			local lihatLangit = posPintu + Vector3.new(-35.0, 26.0, -35.0)
			local lihatPuncak = posPintu + Vector3.new(0, 38.0, -10.0)
			local lihatPintu = posPintu + Vector3.new(0, 1.5, 0)

			cam.CFrame = CFrame.lookAt(posKam1, lihatLangit)
			cam.FieldOfView = 68

			-- Fase 1 (0..3.4s): Kamera menyapu ke atas langit menara sinyal, matahari terbenam cepat menyelesaikan transisi ke malam gelap pekat
			local atmosMenara = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmosMenara then
				TweenService:Create(atmosMenara, TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Density = 0.34,
					Haze = 2.0,
					Color = Color3.fromRGB(14, 20, 34),
					Decay = Color3.fromRGB(6, 9, 16),
				}):Play()
			end
			TweenService:Create(Lighting, TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				ClockTime = 20.80,
				Brightness = 0.22,
				ExposureCompensation = -0.18,
				Ambient = Color3.fromRGB(8, 11, 18),
				OutdoorAmbient = Color3.fromRGB(12, 17, 28),
				ColorShift_Top = Color3.fromRGB(32, 46, 76),
				FogColor = Color3.fromRGB(6, 9, 15),
				FogStart = 22,
				FogEnd = 310,
			}):Play()

			task.spawn(function()
				TweenService:Create(cam, TweenInfo.new(3.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(posKam1 + Vector3.new(-3.0, 2.0, -2.5), lihatPuncak),
					FieldOfView = 64,
				}):Play()
				task.wait(3.5)

				-- Fase 2 (3.5..6.4s): Langit sudah malam gelap pekat, kamera turun menyorot gedung bawah & pintu menara yang terkunci
				TweenService:Create(cam, TweenInfo.new(2.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(posPintu + Vector3.new(7.5, 3.6, 16.5), lihatPintu),
					FieldOfView = 66,
				}):Play()
				task.wait(2.8)

				-- Fase 3 (6.3..8.8s): Geser sedikit ke samping memberi petunjuk jalan memutar ke belakang dinding menara
				TweenService:Create(cam, TweenInfo.new(2.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(posPintu + Vector3.new(15.0, 4.0, 8.0), posPintu + Vector3.new(0, 1.5, -12.0)),
					FieldOfView = 70,
				}):Play()
				task.wait(2.45)

				cam.CameraType = Enum.CameraType.Custom
				cam.FieldOfView = 70
				-- Kondisi malam tetap bertahan setelah cutscene selesai
				terapkanSuasanaMalamGelap()
			end)
		end
	elseif aksi == "cutscene_noleh_ke_pos" and type(arg) == "table" then
		-- Cutscene santai: kamera tetap di posisi pemain, hanya menoleh perlahan ke arah Pos KM 20 tanpa letterbox dramatis
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local posPos = typeof(arg.posPos) == "Vector3" and arg.posPos or nil
		if cam and posPos then
			local cfAwal = cam.CFrame
			local fovAwal = cam.FieldOfView
			local camPos = cfAwal.Position
			local cfLihatPos = CFrame.lookAt(camPos, posPos)

			local function smootherstep(x)
				x = math.clamp(x, 0, 1)
				return x * x * x * (x * (x * 6 - 15) + 10)
			end

			cam.CameraType = Enum.CameraType.Scriptable
			local tMulai = os.clock()
			local totalDur = 3.85
			local connNoleh
			connNoleh = RunService.RenderStepped:Connect(function()
				local el = os.clock() - tMulai
				if el >= totalDur or cam.CameraType ~= Enum.CameraType.Scriptable then
					if connNoleh then connNoleh:Disconnect() end
					if cam then
						cam.FieldOfView = 70
						cam.CameraType = Enum.CameraType.Custom
						if hum then cam.CameraSubject = hum end
					end
					return
				end

				if el < 1.15 then
					-- Menoleh pelan dari arah pandang sekarang langsung ke Pos KM 20
					local w = smootherstep(el / 1.15)
					cam.CFrame = cfAwal:Lerp(cfLihatPos, w)
					cam.FieldOfView = fovAwal + (64 - fovAwal) * w
				elseif el < 3.15 then
					-- Diam santai melihat ke arah Pos KM 20 sambil karakter menjelaskan
					cam.CFrame = cfLihatPos
					cam.FieldOfView = 64
				else
					-- Kembali halus ke sudut pandang normal
					local w = smootherstep((el - 3.15) / 0.70)
					cam.CFrame = cfLihatPos
					cam.FieldOfView = 64 + (70 - 64) * w
				end
			end)
		end
	elseif aksi == "cutscene_masuk_pos_sepi" and type(arg) == "table" then
		-- Cutscene santai saat masuk pos: kamera masuk ke sudut pandang mata & menoleh kiri-kanan melihat ruangan kosong
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local posKiri = typeof(arg.posKiri) == "Vector3" and arg.posKiri or nil
		local posKanan = typeof(arg.posKanan) == "Vector3" and arg.posKanan or nil
		local posTengah = typeof(arg.posTengah) == "Vector3" and arg.posTengah or nil
		if cam and posKiri and posKanan and posTengah then
			local cfAwal = cam.CFrame
			local fovAwal = cam.FieldOfView
			local eyePos = (hrp and (hrp.Position + Vector3.new(0, 1.55, 0))) or cfAwal.Position
			local cfKiri = CFrame.lookAt(eyePos, posKiri)
			local cfKanan = CFrame.lookAt(eyePos, posKanan)
			local cfTengah = CFrame.lookAt(eyePos, posTengah)

			if kar then
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then
						bp.LocalTransparencyModifier = 1
					end
				end
			end

			local function smootherstep(x)
				x = math.clamp(x, 0, 1)
				return x * x * x * (x * (x * 6 - 15) + 10)
			end

			cam.CameraType = Enum.CameraType.Scriptable
			local tMulai = os.clock()
			local totalDur = 4.6
			local connMasuk
			connMasuk = RunService.RenderStepped:Connect(function()
				local el = os.clock() - tMulai
				if el >= totalDur or cam.CameraType ~= Enum.CameraType.Scriptable then
					if connMasuk then connMasuk:Disconnect() end
					if kar then
						for _, bp in ipairs(kar:GetDescendants()) do
							if bp:IsA("BasePart") then
								bp.LocalTransparencyModifier = 0
							end
						end
					end
					if cam then
						cam.FieldOfView = 70
						cam.CameraType = Enum.CameraType.Custom
						if hum then cam.CameraSubject = hum end
					end
					return
				end

				if el < 1.15 then
					local w = smootherstep(el / 1.15)
					cam.CFrame = cfAwal:Lerp(cfKiri, w)
					cam.FieldOfView = fovAwal + (66 - fovAwal) * w
				elseif el < 1.65 then
					cam.CFrame = cfKiri
					cam.FieldOfView = 66
				elseif el < 3.05 then
					local w = smootherstep((el - 1.65) / 1.40)
					cam.CFrame = cfKiri:Lerp(cfKanan, w)
					cam.FieldOfView = 66
				elseif el < 3.55 then
					cam.CFrame = cfKanan
					cam.FieldOfView = 66
				else
					local w = smootherstep((el - 3.55) / 1.05)
					cam.CFrame = cfKanan:Lerp(cfTengah, w)
					cam.FieldOfView = 66 + (70 - 66) * w
				end
			end)
		end
	elseif aksi == "cutscene_zoom_siluet_ke_pos" and type(arg) == "table" then
		-- Animasi kamera tetap di posisi jauh (lokasi biskuit) lalu zoom in telefoto (FOV 68 -> 15) melihat sosok melintas di bawah lampu ujung rel
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local posKam = typeof(arg.posKam) == "Vector3" and arg.posKam or nil
		local posAwal = typeof(arg.posAwal) == "Vector3" and arg.posAwal or nil
		local posAkhir = typeof(arg.posAkhir) == "Vector3" and arg.posAkhir or posAwal
		local targetPart = arg.targetPart
		local durasi = tonumber(arg.durasi) or 4.8
		if cam and posKam and (posAwal or (targetPart and targetPart:IsA("BasePart"))) then
			if kar then
				if hum then hum:UnequipTools() end
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end
			local titikLihatAwal = (targetPart and targetPart:IsA("BasePart") and targetPart.Parent)
				and (targetPart.Position + Vector3.new(0, 0.4, 0))
				or posAwal
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(posKam, titikLihatAwal)
			cam.FieldOfView = 68
			TweenService:Create(cam, TweenInfo.new(0.75, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				FieldOfView = 15,
			}):Play()

			-- Efek jumpscare horor INSTAN (0ms, audio preload) saat melihat sosok melintas di bawah lampu ("Tunggu… itu siapa?!")
			do
				local Debris = game:GetService("Debris")
				putarJumpscareInstan(0.85)

				-- Kilatan merah-gelap singkat + kontras horor tajam saat kamera menyentak zoom
				gui.Enabled = true
				tiraiTidur.Visible = true
				tiraiTidur.BackgroundColor3 = Color3.fromRGB(145, 14, 14)
				tiraiTidur.BackgroundTransparency = 0.50
				TweenService:Create(tiraiTidur, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundTransparency = 1,
				}):Play()
				task.delay(0.45, function()
					tiraiTidur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					tiraiTidur.Visible = false
				end)

				local ccZ = Instance.new("ColorCorrectionEffect")
				ccZ.Name = "ShockSiluetCC"
				ccZ.Contrast = 0.42
				ccZ.Saturation = -0.35
				ccZ.TintColor = Color3.fromRGB(255, 212, 208)
				ccZ.Parent = Lighting
				TweenService:Create(ccZ, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Contrast = 0,
					Saturation = 0,
					TintColor = Color3.fromRGB(255, 255, 255),
				}):Play()
				Debris:AddItem(ccZ, 1.6)
			end

			local tMulai = os.clock()
			local conn
			conn = RunService.RenderStepped:Connect(function()
				local elapsed = os.clock() - tMulai
				if elapsed >= durasi then
					if conn then conn:Disconnect() end
					TweenService:Create(cam, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						FieldOfView = 70,
					}):Play()
					cam.CameraType = Enum.CameraType.Custom
					if hum then
						cam.CameraSubject = hum
					end
					if kar then
						for _, bp in ipairs(kar:GetDescendants()) do
							if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
						end
					end
					return
				end
				local u = math.clamp(elapsed / math.max(0.1, durasi), 0, 1)
				local targetPos = (targetPart and targetPart:IsA("BasePart") and targetPart.Parent)
					and (targetPart.Position + Vector3.new(0, 0.4, 0))
					or posAwal:Lerp(posAkhir, u)
				-- Getaran kaget di 0.65 detik awal saat zoom menyentak ke sosok di bawah lampu!
				local cfLook = CFrame.lookAt(posKam, targetPos)
				if elapsed < 0.65 then
					local amp = (1 - elapsed / 0.65)
					local rot = math.rad(math.sin(elapsed * 55) * 2.6 * amp)
					local ox = math.cos(elapsed * 48) * 0.14 * amp
					local oy = math.sin(elapsed * 62) * 0.11 * amp
					cfLook = cfLook * CFrame.new(ox, oy, 0) * CFrame.Angles(0, 0, rot)
				end
				cam.CFrame = cfLook
			end)
		end
	elseif aksi == "buka_surat_pos" then
		gui.Enabled = true
		modalSurat.Visible = true
		tokenBacaSurat += 1
		local tokIni = tokenBacaSurat
		local durKunci = (type(arg) == "table" and tonumber(arg.kunciTutupDetik)) or 0
		if durKunci > 0 then
			bolehTutupSurat = false
			btnTutupSurat.AutoButtonColor = false
			btnTutupSurat.BackgroundColor3 = Color3.fromRGB(110, 98, 84)
			btnTutupSurat.TextColor3 = Color3.fromRGB(204, 196, 180)
			task.spawn(function()
				local sisa = math.ceil(durKunci)
				while sisa > 0 and modalSurat.Visible and tokenBacaSurat == tokIni do
					btnTutupSurat.Text = "Membaca… (" .. tostring(sisa) .. ")"
					task.wait(1)
					sisa -= 1
				end
				if tokenBacaSurat == tokIni then
					bolehTutupSurat = true
					btnTutupSurat.AutoButtonColor = true
					btnTutupSurat.BackgroundColor3 = Color3.fromRGB(62, 50, 38)
					btnTutupSurat.TextColor3 = Color3.fromRGB(246, 240, 224)
					btnTutupSurat.Text = "Tutup"
				end
			end)
		else
			bolehTutupSurat = true
			btnTutupSurat.AutoButtonColor = true
			btnTutupSurat.BackgroundColor3 = Color3.fromRGB(62, 50, 38)
			btnTutupSurat.TextColor3 = Color3.fromRGB(246, 240, 224)
			btnTutupSurat.Text = "Tutup"
		end
	elseif aksi == "lihat_menara_dari_serambi" and type(arg) == "table" then
		-- Setelah surat ditutup: tutup modal surat di semua anggota & kamera terbang dari serambi menuju Menara Sinyal
		modalSurat.Visible = false
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if cam and typeof(arg.posKam) == "Vector3" and typeof(arg.posMenara) == "Vector3" then
			if kar then
				if hum then hum:UnequipTools() end
				for _, bp in ipairs(kar:GetDescendants()) do
					if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 1 end
				end
			end
			local posAwal = arg.posKam
			local posTengah = typeof(arg.posTengah) == "Vector3" and arg.posTengah or posAwal:Lerp(arg.posMenara, 0.4) + Vector3.new(0, 90, 0)
			local posDekat = typeof(arg.posDekat) == "Vector3" and arg.posDekat or posAwal:Lerp(arg.posMenara, 0.72) + Vector3.new(0, 60, 0)
			local titikLihatMenara = arg.posMenara - Vector3.new(0, 48, 0)

			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(posAwal, arg.posMenara)

			task.spawn(function()
				-- Tahap 1: Kamera meluncur naik dari serambi melewati atas pepohonan hutan sawit
				TweenService:Create(cam, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.lookAt(posTengah, titikLihatMenara),
					FieldOfView = 62,
				}):Play()
				task.wait(2.55)
				if cam.CameraType ~= Enum.CameraType.Scriptable then return end

				-- Tahap 2: Kamera terus berjalan mendekati Menara Sinyal & lampu merah berkedip di puncaknya
				TweenService:Create(cam, TweenInfo.new(2.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					CFrame = CFrame.lookAt(posDekat, arg.posMenara - Vector3.new(0, 22, 0)),
					FieldOfView = 54,
				}):Play()
				task.wait(4.15)

				-- Kembalikan kamera & kontrol ke pemain
				TweenService:Create(cam, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					FieldOfView = 70,
				}):Play()
				cam.CameraType = Enum.CameraType.Custom
				if hum then
					cam.CameraSubject = hum
				end
				if kar then
					for _, bp in ipairs(kar:GetDescendants()) do
						if bp:IsA("BasePart") then bp.LocalTransparencyModifier = 0 end
					end
				end
			end)
		end
	elseif aksi == "kedip_putaran" then
		-- Kedipan gelap sangat singkat saat jalur berputar kembali ke tiang yang sama
		TweenService:Create(tiraiTidur, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.12,
		}):Play()
		task.delay(0.22, function()
			TweenService:Create(tiraiTidur, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				BackgroundTransparency = 1,
			}):Play()
		end)
	elseif aksi == "mulai_jalur_servis" and type(arg) == "table" then
		hentikanEfekJalurServis()
		local posMulai = typeof(arg.posMulai) == "Vector3" and arg.posMulai or Vector3.new(11.5, -3.2, -248)
		local posTujuan = typeof(arg.posTujuan) == "Vector3" and arg.posTujuan or Vector3.new(-215, 22, -545)
		suaraAnginServis.Volume = 0.06
		suaraAnginServis:Play()

		-- Titik keluar jembatan lembah (ujung jembatan seberang menuju hutan sawit/pohon tiwas): Z sekitar -375.0
		local zKeluarJembatan = -375.0
		local zDepanMenara = posTujuan.Z + 15.0 -- mendekati kaki/depan menara

		koneksiJalurServis = RunService.RenderStepped:Connect(function()
			local kar = pemain.Character
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local zPemain = hrp.Position.Z

			if zPemain > zKeluarJembatan then
				-- 1. Sebelum & saat melewati jembatan: Suasana sore ke-oranye-an redup yang hangat
				suaraAnginServis.Volume = 0.08
				terapkanSuasanaSoreOranye()
			else
				-- 2. Pas sudah ngelewatin jembatan (Z <= -375): Matahari bergerak terbenam cepat menuju malam!
				local jarakMalam = math.abs(zDepanMenara - zKeluarJembatan) -- ~155 studs
				local u = math.clamp((zKeluarJembatan - zPemain) / math.max(1, jarakMalam), 0, 1)

				suaraAnginServis.Volume = 0.08 + u * 0.22
				Lighting.ClockTime = 17.80 + u * (20.80 - 17.80)
				Lighting.Brightness = 0.65 - u * (0.65 - 0.22)
				Lighting.ExposureCompensation = -0.05 - u * 0.13
				Lighting.OutdoorAmbient = Color3.fromRGB(115, 62, 32):Lerp(Color3.fromRGB(12, 17, 28), u)
				Lighting.Ambient = Color3.fromRGB(58, 34, 20):Lerp(Color3.fromRGB(8, 11, 18), u)
				Lighting.ColorShift_Top = Color3.fromRGB(255, 138, 48):Lerp(Color3.fromRGB(32, 46, 76), u)
				Lighting.FogColor = Color3.fromRGB(175, 88, 38):Lerp(Color3.fromRGB(6, 9, 15), u)
				Lighting.FogStart = 35 - u * 13
				Lighting.FogEnd = 450 - u * 140
				local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
				if atmos then
					atmos.Density = 0.28 + u * 0.06
					atmos.Haze = 0.85 + u * 1.15
					atmos.Color = Color3.fromRGB(255, 120, 42):Lerp(Color3.fromRGB(14, 20, 34), u)
					atmos.Decay = Color3.fromRGB(150, 52, 20):Lerp(Color3.fromRGB(6, 9, 16), u)
				end
			end
		end)
	end
end)
