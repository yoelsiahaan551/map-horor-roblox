local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local PosKM20StoryService = require(game:GetService("ServerScriptService"):WaitForChild("PosKM20StoryService"))
local ChatSesiService = require(game:GetService("ServerScriptService"):WaitForChild("ChatSesiService"))
local HutanTerrainService = require(game:GetService("ServerScriptService"):WaitForChild("HutanTerrainService"))

local namaFolderRemotes = "HorrorRemotes"
local namaRemoteMulai = "MulaiKeberangkatan"
local namaRemoteStatus = "StatusKeberangkatan"
local namaRemoteSenter = "AksiSenter"
local namaFolderStorage = "StasiunTerakhir"
local namaTemplate = "KeretaTemplate"
local namaToolSenter = "Senter"
local jarakAntarVarian = 3000

local folderRemotes = ReplicatedStorage:FindFirstChild(namaFolderRemotes)
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = namaFolderRemotes
	folderRemotes.Parent = ReplicatedStorage
end

local remoteMulai = folderRemotes:FindFirstChild(namaRemoteMulai)
if not remoteMulai then
	remoteMulai = Instance.new("RemoteEvent")
	remoteMulai.Name = namaRemoteMulai
	remoteMulai.Parent = folderRemotes
end

local remoteStatus = folderRemotes:FindFirstChild(namaRemoteStatus)
if not remoteStatus then
	remoteStatus = Instance.new("RemoteEvent")
	remoteStatus.Name = namaRemoteStatus
	remoteStatus.Parent = folderRemotes
end

local remoteSenter = folderRemotes:FindFirstChild(namaRemoteSenter)
if not remoteSenter then
	remoteSenter = Instance.new("RemoteEvent")
	remoteSenter.Name = namaRemoteSenter
	remoteSenter.Parent = folderRemotes
end

local folderDepartures = workspace:FindFirstChild("Departures")
if not folderDepartures then
	folderDepartures = Instance.new("Folder")
	folderDepartures.Name = "Departures"
	folderDepartures.Parent = workspace
end

local keberangkatanAktif = {}
local pemainKeRombongan = {}
local penghitungVarian = 0

local function geserHierarki(root, offset)
	if offset.Magnitude == 0 then
		return
	end
	if root:IsA("BasePart") then
		root.CFrame = root.CFrame + offset
	end
	for _, turunan in ipairs(root:GetDescendants()) do
		if turunan:IsA("BasePart") then
			turunan.CFrame = turunan.CFrame + offset
		elseif turunan:IsA("Model") and not turunan.PrimaryPart then
			turunan.WorldPivot = turunan.WorldPivot + offset
		end
	end
end

local function ambilTemplate()
	local folderStorage = ServerStorage:FindFirstChild(namaFolderStorage)
	if not folderStorage then
		return nil
	end
	return folderStorage:FindFirstChild(namaTemplate)
end

local function ambilTemplateSenter()
	local folderStorage = ServerStorage:FindFirstChild(namaFolderStorage)
	if not folderStorage then
		return nil
	end
	return folderStorage:FindFirstChild(namaToolSenter)
end

local function aturStatusLampuSenter(tool, menyala)
	if not tool then return end
	local status = (menyala == true)
	tool:SetAttribute("Menyala", status)
	local lensa = tool:FindFirstChild("Lensa")
	if lensa and lensa:IsA("BasePart") then
		lensa.Material = status and Enum.Material.Neon or Enum.Material.Glass
		lensa.Color = status and Color3.fromRGB(255, 244, 214) or Color3.fromRGB(95, 102, 112)
		for _, ch in ipairs(lensa:GetChildren()) do
			if ch:IsA("Light") then
				ch.Enabled = status
			end
		end
	end
	local handle = tool:FindFirstChild("Handle")
	local klik = handle and handle:FindFirstChild("Klik")
	if klik and klik:IsA("Sound") then
		klik:Play()
	end
end

local function berikanSenterKePemain(pemain, langsungPakai)
	if not pemain or pemain.Parent ~= Players then
		return nil
	end
	local backpack = pemain:FindFirstChildOfClass("Backpack")
	local karakter = pemain.Character
	local sudahAda = (karakter and karakter:FindFirstChild(namaToolSenter)) or (backpack and backpack:FindFirstChild(namaToolSenter))
	if sudahAda and sudahAda:IsA("Tool") then
		if langsungPakai and karakter then
			local hum = karakter:FindFirstChildOfClass("Humanoid")
			if hum and sudahAda.Parent ~= karakter then
				hum:EquipTool(sudahAda)
			end
		end
		return sudahAda
	end

	local tplSenter = ambilTemplateSenter()
	if not tplSenter then
		warn("Tool Senter belum ditemukan di ServerStorage.StasiunTerakhir.Senter")
		return nil
	end

	local senterBaru = tplSenter:Clone()
	aturStatusLampuSenter(senterBaru, true)

	senterBaru.Activated:Connect(function()
		local menyalaSekarang = senterBaru:GetAttribute("Menyala") ~= false
		aturStatusLampuSenter(senterBaru, not menyalaSekarang)
	end)

	if langsungPakai and karakter then
		senterBaru.Parent = backpack or karakter
		local hum = karakter:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:EquipTool(senterBaru)
		end
	elseif backpack then
		senterBaru.Parent = backpack
	elseif karakter then
		senterBaru.Parent = karakter
	end

	return senterBaru
end

local lastSenterAt = {}

remoteSenter.OnServerEvent:Connect(function(pemain, aksi, nilai)
	if not pemain or pemain.Parent ~= Players or type(aksi) ~= "string" then
		return
	end
	local now = os.clock()
	if lastSenterAt[pemain.UserId] and (now - lastSenterAt[pemain.UserId]) < 0.12 then
		return
	end
	lastSenterAt[pemain.UserId] = now
	local karakter = pemain.Character
	local backpack = pemain:FindFirstChildOfClass("Backpack")
	local tool = (karakter and karakter:FindFirstChild(namaToolSenter)) or (backpack and backpack:FindFirstChild(namaToolSenter))
	if not tool or not tool:IsA("Tool") then
		return
	end
	if aksi == "toggle" then
		local menyalaTarget = nilai
		if type(menyalaTarget) ~= "boolean" then
			menyalaTarget = not (tool:GetAttribute("Menyala") ~= false)
		end
		aturStatusLampuSenter(tool, menyalaTarget)
	end
end)

local function cariGerbong(paket)
	local gerbong = paket:FindFirstChild("Gerbong")
	if gerbong then
		return gerbong
	end
	return paket:FindFirstChild("Kereta") or paket
end

local function kumpulkanPengumuman(paket)
	local folder = paket:FindFirstChild("Pengumuman")
	local daftar = {}
	if folder then
		for _, item in ipairs(folder:GetChildren()) do
			if item:IsA("StringValue") then
				table.insert(daftar, {
					waktu = tonumber(item:GetAttribute("PadaDetik")) or 0,
					teks = item.Value,
					gaya = tostring(item:GetAttribute("Gaya") or "normal"),
					sudah = false,
				})
			end
		end
	end
	table.sort(daftar, function(a, b)
		return a.waktu < b.waktu
	end)
	return daftar
end

local function kumpulkanTabungLampuUtama(gerbong)
	local tabung = {}
	for _, objek in ipairs(gerbong:GetChildren()) do
		if objek:IsA("BasePart") and string.find(objek.Name, "^LampuGerbong%d+Tabung$") then
			table.insert(tabung, objek)
		end
	end
	table.sort(tabung, function(a, b)
		return a.Name < b.Name
	end)
	return tabung
end

local function kumpulkanLampuUtama(gerbong)
	local lampu = {}
	for _, tabung in ipairs(kumpulkanTabungLampuUtama(gerbong)) do
		local l = tabung:FindFirstChildOfClass("PointLight") or tabung:FindFirstChildOfClass("SpotLight") or tabung:FindFirstChildOfClass("SurfaceLight")
		if l then
			table.insert(lampu, l)
		end
	end
	return lampu
end

local function kumpulkanTabungDarurat(gerbong)
	local tabung = {}
	for _, objek in ipairs(gerbong:GetChildren()) do
		if objek:IsA("BasePart") and string.find(objek.Name, "^LampuDarurat%d+Tabung$") then
			table.insert(tabung, objek)
		end
	end
	table.sort(tabung, function(a, b)
		return a.Name < b.Name
	end)
	return tabung
end

local function kumpulkanLampuDarurat(gerbong)
	local lampu = {}
	for _, tabung in ipairs(kumpulkanTabungDarurat(gerbong)) do
		local l = tabung:FindFirstChildOfClass("PointLight") or tabung:FindFirstChildOfClass("SpotLight") or tabung:FindFirstChildOfClass("SurfaceLight")
		if l then
			table.insert(lampu, l)
		end
	end
	local ds = gerbong:FindFirstChild("DaruratSambunganDepan")
	local lds = ds and ds:FindFirstChildOfClass("PointLight")
	if lds then
		table.insert(lampu, lds)
	end
	return lampu
end

local function kumpulkanIndikatorPintu(gerbong)
	local parts = {}
	local lights = {}
	for _, nama in ipairs({"LampuIndikatorPintuKiri", "LampuIndikatorPintuKanan"}) do
		local p = gerbong:FindFirstChild(nama)
		if p and p:IsA("BasePart") then
			table.insert(parts, p)
			local l = p:FindFirstChild("CahayaIndikator")
			if l and l:IsA("Light") then
				table.insert(lights, l)
			end
		end
	end
	return parts, lights
end

local function kumpulkanLampuPantulan(gerbong)
	local lights = {}
	for _, objek in ipairs(gerbong:GetDescendants()) do
		if objek:IsA("PointLight") and objek.Name == "CahayaPantulan" then
			table.insert(lights, objek)
		end
	end
	return lights
end

local function aturIndikatorPintu(parts, lights, warna, terang)
	for _, p in ipairs(parts) do
		p.Color = warna
	end
	for _, l in ipairs(lights) do
		l.Color = warna
		l.Brightness = terang
	end
end

local function aturSatuLampuTabung(tabung, menyala, terangTarget, warnaTarget)
	if not tabung or not tabung.Parent then return end
	local light = tabung:FindFirstChildOfClass("PointLight") or tabung:FindFirstChildOfClass("SpotLight") or tabung:FindFirstChildOfClass("SurfaceLight")
	local ti = TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	if menyala then
		tabung.Material = Enum.Material.Neon
		TweenService:Create(tabung, ti, { Color = warnaTarget or Color3.fromRGB(245, 224, 184) }):Play()
		if light then
			light.Enabled = true
			TweenService:Create(light, ti, { Brightness = terangTarget or 0.50 }):Play()
		end
	else
		TweenService:Create(tabung, ti, { Color = Color3.fromRGB(36, 38, 42) }):Play()
		task.delay(0.14, function()
			if tabung and tabung.Parent and light and light.Brightness < 0.05 then
				tabung.Material = Enum.Material.SmoothPlastic
			end
		end)
		if light then
			TweenService:Create(light, ti, { Brightness = 0 }):Play()
		end
	end
end

local function pastikanPercikanListrik(part)
	if not part or not part:IsA("BasePart") then return nil, nil end
	local pe = part:FindFirstChild("PercikanListrik")
	if not pe then
		pe = Instance.new("ParticleEmitter")
		pe.Name = "PercikanListrik"
		pe.Enabled = false
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 250, 224)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 206, 98)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 126, 36)),
		})
		pe.LightEmission = 1
		pe.LightInfluence = 0
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.14),
			NumberSequenceKeypoint.new(0.6, 0.08),
			NumberSequenceKeypoint.new(1, 0.01),
		})
		pe.Lifetime = NumberRange.new(0.22, 0.55)
		pe.Speed = NumberRange.new(4, 11)
		pe.SpreadAngle = Vector2.new(75, 75)
		pe.Acceleration = Vector3.new(0, -28, 0)
		pe.Drag = 1.5
		pe.EmissionDirection = Enum.NormalId.Bottom
		pe.Parent = part
	end
	local snd = part:FindFirstChild("SuaraPercikan")
	if not snd then
		snd = Instance.new("Sound")
		snd.Name = "SuaraPercikan"
		snd.SoundId = "rbxasset://sounds/switch.wav"
		snd.Volume = 0.32
		snd.PlaybackSpeed = 2.4
		snd.RollOffMaxDistance = 40
		snd.Parent = part
	end
	return pe, snd
end

local function aturLampuDaruratRedup(lampuDarurat, tabungDarurat, menyala)
	for _, darurat in ipairs(lampuDarurat) do
		darurat.Enabled = menyala
		darurat.Brightness = menyala and 0.44 or 0
		darurat.Range = 18
		darurat.Color = Color3.fromRGB(255, 214, 148)
	end
	for _, tabung in ipairs(tabungDarurat) do
		tabung.Material = menyala and Enum.Material.Neon or Enum.Material.SmoothPlastic
		tabung.Color = menyala and Color3.fromRGB(255, 224, 162) or Color3.fromRGB(74, 72, 66)
	end
end

local function mulaiKedipDuaLampuPlafon(tabung2, tabung3, flagKontrol)
	local warnaTerang = Color3.fromRGB(214, 192, 154)
	local warnaRedup = Color3.fromRGB(125, 112, 92)

	-- Lampu plafon A (LampuGerbong2Tabung): siklus independen dengan jeda gelap singkat
	if tabung2 then
		task.spawn(function()
			local rng = Random.new(1031)
			while flagKontrol.jalan and tabung2.Parent do
				aturSatuLampuTabung(tabung2, true, rng:NextNumber(0.18, 0.26), warnaTerang)
				task.wait(rng:NextNumber(0.85, 1.45))
				if not (flagKontrol.jalan and tabung2.Parent) then break end

				local pe2, snd2 = pastikanPercikanListrik(tabung2)
				local kedip = rng:NextInteger(1, 2)
				for _ = 1, kedip do
					aturSatuLampuTabung(tabung2, false)
					if pe2 then pe2:Emit(rng:NextInteger(8, 15)) end
					if snd2 then snd2.PlaybackSpeed = rng:NextNumber(2.1, 2.7); snd2:Play() end
					task.wait(rng:NextNumber(0.09, 0.16))
					aturSatuLampuTabung(tabung2, true, rng:NextNumber(0.10, 0.18), warnaRedup)
					task.wait(rng:NextNumber(0.10, 0.18))
				end

				-- Jeda gelap singkat
				aturSatuLampuTabung(tabung2, false)
				task.wait(rng:NextNumber(0.45, 0.85))
			end
		end)
	end

	-- Lampu plafon B (LampuGerbong3Tabung): offset fase berbeda agar tidak serempak
	if tabung3 then
		task.spawn(function()
			local rng = Random.new(2089)
			aturSatuLampuTabung(tabung3, false)
			task.wait(0.55)
			while flagKontrol.jalan and tabung3.Parent do
				aturSatuLampuTabung(tabung3, true, rng:NextNumber(0.16, 0.24), warnaTerang)
				task.wait(rng:NextNumber(1.10, 1.75))
				if not (flagKontrol.jalan and tabung3.Parent) then break end

				local pe3, snd3 = pastikanPercikanListrik(tabung3)
				aturSatuLampuTabung(tabung3, true, 0.10, warnaRedup)
				if pe3 then pe3:Emit(rng:NextInteger(7, 14)) end
				if snd3 then snd3.PlaybackSpeed = rng:NextNumber(2.0, 2.6); snd3:Play() end
				task.wait(rng:NextNumber(0.11, 0.19))
				aturSatuLampuTabung(tabung3, true, 0.22, warnaTerang)
				task.wait(rng:NextNumber(0.10, 0.16))

				-- Jeda gelap singkat
				aturSatuLampuTabung(tabung3, false)
				task.wait(rng:NextNumber(0.52, 0.95))
			end
		end)
	end
end

local function aturPohonRapat(pemandangan, alpha)
	if not pemandangan then return end
	for _, turunan in ipairs(pemandangan:GetDescendants()) do
		if turunan:IsA("BasePart") and turunan:GetAttribute("PohonRapat") then
			turunan.Transparency = math.clamp(1 - alpha, 0, 1)
		end
	end
end

local function ambilSuara(gerbong)
	local titik = gerbong:FindFirstChild("TitikSuara")
	local kacaDepan = gerbong:FindFirstChild("DindingDepan_KacaPintu")
	local ketukanUjung = kacaDepan and kacaDepan:FindFirstChild("KetukanLogamUjung")
	if not titik then
		return { ketukanUjung = ketukanUjung }
	end
	return {
		rel = titik:FindFirstChild("Rel"),
		relKetuk = titik:FindFirstChild("RelKetuk"),
		rem = titik:FindFirstChild("Rem"),
		remMetal = titik:FindFirstChild("RemMetal"),
		jolt = titik:FindFirstChild("Jolt"),
		pintu = titik:FindFirstChild("Pintu"),
		chime = titik:FindFirstChild("Chime"),
		angin = titik:FindFirstChild("Angin"),
		kresek = titik:FindFirstChild("KresekBiskuit"),
		gigit = titik:FindFirstChild("GigitBiskuit"),
		peluit = titik:FindFirstChild("PeluitBerangkat"),
		ketukanUjung = ketukanUjung,
	}
end

local function putarJikaAda(suara)
	if suara and suara:IsA("Sound") then
		suara:Play()
	end
end

local function hentikanJikaAda(suara)
	if suara and suara:IsA("Sound") then
		suara:Stop()
	end
end

local function kirimKeDaftar(daftarPemain, payload)
	for _, pemain in ipairs(daftarPemain) do
		if pemain and pemain.Parent == Players then
			remoteStatus:FireClient(pemain, payload)
		end
	end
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

local function resetSendiTidur(karakter)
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

local function simpanBaseSendiTidur(karakter)
	local neck, waist, neckAtt, waistAtt = ambilMotorKepalaDanPinggang(karakter)
	if neck and typeof(neck:GetAttribute("BaseC0")) ~= "CFrame" then
		neck:SetAttribute("BaseC0", neck.C0)
	end
	if waist and typeof(waist:GetAttribute("BaseC0")) ~= "CFrame" then
		waist:SetAttribute("BaseC0", waist.C0)
	end
	if neckAtt and typeof(neckAtt:GetAttribute("BaseCF")) ~= "CFrame" then
		neckAtt:SetAttribute("BaseCF", neckAtt.CFrame)
	end
	if waistAtt and typeof(waistAtt:GetAttribute("BaseCF")) ~= "CFrame" then
		waistAtt:SetAttribute("BaseCF", waistAtt.CFrame)
	end
end

local function aturPoseTidurKarakter(pemain, pusatX, pitchDeg, yawDeg, rollDeg, waistPitchDeg, waistRollDeg, durasi)
	local karakter = pemain and pemain.Character
	if not karakter then return end
	local root = karakter:FindFirstChild("HumanoidRootPart")
	local neck, waist, neckAtt, waistAtt = ambilMotorKepalaDanPinggang(karakter)
	local tandaSisi = 1
	if root and pusatX then
		tandaSisi = (root.Position.X < pusatX) and 1 or -1
	end

	local info = TweenInfo.new(math.max(0.05, durasi or 1.0), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	if neck then
		local targetNeck = hitungTargetCF(neck, "C0", "BaseC0", pitchDeg, yawDeg * tandaSisi, rollDeg * tandaSisi)
		TweenService:Create(neck, info, { C0 = targetNeck }):Play()
	end
	if waist then
		local targetWaist = hitungTargetCF(waist, "C0", "BaseC0", waistPitchDeg or 0, 0, (waistRollDeg or 0) * tandaSisi)
		TweenService:Create(waist, info, { C0 = targetWaist }):Play()
	end
	if neckAtt then
		local targetNeckAtt = hitungTargetCF(neckAtt, "CFrame", "BaseCF", pitchDeg, yawDeg * tandaSisi, rollDeg * tandaSisi)
		TweenService:Create(neckAtt, info, { CFrame = targetNeckAtt }):Play()
	end
	if waistAtt then
		local targetWaistAtt = hitungTargetCF(waistAtt, "CFrame", "BaseCF", waistPitchDeg or 0, 0, (waistRollDeg or 0) * tandaSisi)
		TweenService:Create(waistAtt, info, { CFrame = targetWaistAtt }):Play()
	end
end

local function kunciKarakter(pemain, terkunci)
	local karakter = pemain.Character
	if not karakter then
		return
	end
	local humanoid = karakter:FindFirstChildOfClass("Humanoid")
	local root = karakter:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end

	if terkunci then
		humanoid.AutoRotate = false
		humanoid.WalkSpeed = 0
		if humanoid.UseJumpPower then
			humanoid.JumpPower = 0
		else
			humanoid.JumpHeight = 0
		end
	else
		resetSendiTidur(karakter)
		local seat = humanoid.SeatPart
		if seat and seat:IsA("Seat") then
			seat.Disabled = true
			seat.CanTouch = false
			local sw = seat:FindFirstChild("SeatWeld")
			if sw then sw:Destroy() end
		end
		humanoid.Sit = false
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		root.Anchored = false
		humanoid.AutoRotate = true
		humanoid.WalkSpeed = 14
		if humanoid.UseJumpPower then
			humanoid.JumpPower = 50
		else
			humanoid.JumpHeight = 7.2
		end
	end
end

local function dudukkanDiKursi(pemain, gerbong, nomorKursi)
	local karakter = pemain.Character
	if not karakter then
		return
	end
	local humanoid = karakter:FindFirstChildOfClass("Humanoid")
	local root = karakter:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end

	simpanBaseSendiTidur(karakter)

	local indeks = math.clamp(nomorKursi or 1, 1, 4)
	local kursi = gerbong:FindFirstChild("Kursi" .. tostring(indeks)) or gerbong:FindFirstChild("Kursi1")
	local titikSpawn = gerbong:FindFirstChild("TitikSpawn")

	humanoid.Sit = false
	root.Anchored = false
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	if kursi and kursi:IsA("Seat") then
		kursi.Disabled = false
		kursi.CanTouch = false
		root.CFrame = kursi.CFrame * CFrame.new(0, 1.65, 0)
		kursi:Sit(humanoid)
		task.spawn(function()
			for _ = 1, 6 do
				task.wait(0.06)
				if not humanoid.Parent or not kursi.Parent or not root.Parent then
					return
				end
				if humanoid.Sit and humanoid.SeatPart == kursi then
					return
				end
				kursi.Disabled = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.CFrame = kursi.CFrame * CFrame.new(0, 1.65, 0)
				kursi:Sit(humanoid)
			end
		end)
	elseif titikSpawn and titikSpawn:IsA("BasePart") then
		local geserX = ((indeks - 1) % 2 == 0) and -3.33 or 3.33
		local geserZ = (indeks <= 2) and -8.98 or -3.58
		root.CFrame = titikSpawn.CFrame * CFrame.new(geserX, 2.35, geserZ)
	end

	kunciKarakter(pemain, true)
end

local function siapkanInteraksiRakSenter(gerbong, daftarPemain)
	local rak = gerbong:FindFirstChild("RakSenter")
	if not rak then return nil end
	local titik = rak:FindFirstChild("TitikAmbilSenter")
	local prompt = titik and titik:FindFirstChild("PromptAmbilSenter")
	if not prompt or not prompt:IsA("ProximityPrompt") then
		return nil
	end

	prompt.Enabled = false
	local sudahAmbil = {}
	local jumlahDiambil = 0

	local anggotaSet = {}
	for _, p in ipairs(daftarPemain or {}) do
		if p and p.UserId then
			anggotaSet[p.UserId] = true
		end
	end

	prompt.Triggered:Connect(function(pemain)
		if not pemain or pemain.Parent ~= Players then
			return
		end
		if not anggotaSet[pemain.UserId] then
			return
		end
		local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
		if not hrp or (hrp.Position - titik.Position).Magnitude > 18 then
			return
		end
		if pemain:GetAttribute("PunyaKertasKode") ~= true and pemain:GetAttribute("PunyaKertasKodeRombongan") ~= true then
			remoteStatus:FireClient(pemain, {
				jenis = "pengumuman",
				teks = "Ambil kertas kode di rak darurat terlebih dahulu sebelum mengambil senter.",
				gaya = "normal",
			})
			return
		end
		if sudahAmbil[pemain.UserId] then
			local bp = pemain:FindFirstChildOfClass("Backpack")
			local kar = pemain.Character
			if (kar and kar:FindFirstChild(namaToolSenter)) or (bp and bp:FindFirstChild(namaToolSenter)) then
				return
			end
		end
		local tool = berikanSenterKePemain(pemain, true)
		if not tool then
			return
		end

		if not sudahAmbil[pemain.UserId] then
			sudahAmbil[pemain.UserId] = true
			jumlahDiambil += 1
			local visual = rak:FindFirstChild("SenterVisual" .. tostring(jumlahDiambil))
			if visual then
				for _, p in ipairs(visual:GetDescendants()) do
					if p:IsA("BasePart") then
						p.Transparency = 1
					end
				end
			end
		end

		remoteStatus:FireClient(pemain, {
			jenis = "fase",
			nama = "ambil_senter",
			gerbong = gerbong,
			tujuan = (pemain:GetAttribute("PunyaKertasKode") == true or pemain:GetAttribute("PunyaKertasKodeRombongan") == true)
				and "Turun dari gerbong dan ikuti cahaya."
				or "Ambil kertas kode di rak darurat.",
		})
		if PosKM20StoryService and PosKM20StoryService.tandaiAmbilSenterUntukPemain then
			PosKM20StoryService.tandaiAmbilSenterUntukPemain(pemain)
		end
	end)

	return prompt
end

local function normalisasiDaftarPemain(pemainAtauDaftar, idRombongan)
	local daftar = {}
	if typeof(pemainAtauDaftar) == "Instance" and pemainAtauDaftar:IsA("Player") then
		daftar = { pemainAtauDaftar }
	elseif type(pemainAtauDaftar) == "table" then
		for _, p in ipairs(pemainAtauDaftar) do
			if typeof(p) == "Instance" and p:IsA("Player") and p.Parent == Players then
				table.insert(daftar, p)
			end
		end
	end

	local hasil = {}
	local sudah = {}
	for _, p in ipairs(daftar) do
		if not sudah[p] and not pemainKeRombongan[p] then
			sudah[p] = true
			table.insert(hasil, p)
		end
	end

	local kunci = tostring(idRombongan or (hasil[1] and ("Solo_" .. hasil[1].UserId)) or "")
	return hasil, kunci
end

local function lepasIkatanRombongan(kunciRombongan, daftarPemain, hapusInstance)
	for _, p in ipairs(daftarPemain) do
		if pemainKeRombongan[p] == kunciRombongan then
			pemainKeRombongan[p] = nil
		end
		if hapusInstance and p and p.Parent == Players then
			p:SetAttribute("DalamRombongan", nil)
			ChatSesiService.kembalikanKeLobi(p)
		end
	end
	local data = keberangkatanAktif[kunciRombongan]
	if data and hapusInstance then
		if data.pusatX and workspace.Terrain then
			if HutanTerrainService and HutanTerrainService.bersihkanTerrainHutan then
				HutanTerrainService.bersihkanTerrainHutan(workspace.Terrain, data.pusatX)
			else
				pcall(function()
					workspace.Terrain:FillBlock(CFrame.new(data.pusatX, -7.0, -130.0), Vector3.new(470.0, 14.0, 620.0), Enum.Material.Air)
				end)
			end
		end
		if data.instance and data.instance.Parent then
			data.instance:Destroy()
		end
	end
	keberangkatanAktif[kunciRombongan] = nil
end

local function mulaiRombongan(pemainAtauDaftar, idRombongan, onSelesaiMasukCh1)
	local sudahKonfirmasi = false
	local function konfirmasiSelesai(berhasil, alasan)
		if sudahKonfirmasi then
			return
		end
		sudahKonfirmasi = true
		if type(onSelesaiMasukCh1) == "function" then
			task.spawn(onSelesaiMasukCh1, berhasil == true, alasan)
		end
	end

	local daftarPemain, kunciRombongan = normalisasiDaftarPemain(pemainAtauDaftar, idRombongan)
	if #daftarPemain == 0 or kunciRombongan == "" or keberangkatanAktif[kunciRombongan] then
		konfirmasiSelesai(false, "daftar_kosong_atau_duplikat")
		return false
	end

	local template = ambilTemplate()
	if not template then
		warn("KeretaTemplate belum ditemukan di ServerStorage.StasiunTerakhir")
		konfirmasiSelesai(false, "template_tidak_ada")
		return false
	end

	penghitungVarian = math.max(penghitungVarian + 1, #folderDepartures:GetChildren() + 1)
	local varian = penghitungVarian
	ChatSesiService.masukSesiChapter1(daftarPemain, "CH1_" .. kunciRombongan .. "_" .. tostring(varian))

	for _, p in ipairs(daftarPemain) do
		pemainKeRombongan[p] = kunciRombongan
		p:SetAttribute("DalamRombongan", true)
		if p.Parent == Players and (not p.Character or not p.Character:FindFirstChild("HumanoidRootPart")) then
			pcall(function()
				p:LoadCharacter()
			end)
		end
	end

	local daftarValid = {}
	for _, p in ipairs(daftarPemain) do
		if p.Parent == Players and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(daftarValid, p)
		else
			if pemainKeRombongan[p] == kunciRombongan then
				pemainKeRombongan[p] = nil
			end
			if p.Parent == Players then
				p:SetAttribute("DalamRombongan", nil)
				ChatSesiService.kembalikanKeLobi(p)
			end
		end
	end
	daftarPemain = daftarValid
	if #daftarPemain == 0 then
		konfirmasiSelesai(false, "semua_pemain_gagal_atau_keluar")
		return false
	end

	local okClone, klon = pcall(function()
		return template:Clone()
	end)
	if not okClone or not klon then
		warn("[HorrorDeparture] Gagal klon template: " .. tostring(klon))
		lepasIkatanRombongan(kunciRombongan, daftarPemain, true)
		konfirmasiSelesai(false, "gagal_klon")
		return false
	end
	klon.Name = "Rombongan_" .. string.gsub(kunciRombongan, "[^%w_]", "_")

	local offset = Vector3.new(varian * jarakAntarVarian, 0, 0)
	geserHierarki(klon, offset)
	klon.Parent = folderDepartures

	local gerbong = cariGerbong(klon)
	local pemandangan = klon:FindFirstChild("Pemandangan")
	local hutanAwal = klon:FindFirstChild("HutanAwal")
	local bagianHutanKedatangan = {}
	if hutanAwal then
		for _, d in ipairs(hutanAwal:GetDescendants()) do
			if d:IsA("BasePart") then
				local isTanahAtauRel = (d.Name == "TanahKiri" or d.Name == "TanahKanan" or d.Name == "TanahTengah"
					or d.Name == "Ballast" or d.Name == "BahuBallastKiri" or d.Name == "BahuBallastKanan"
					or d.Name == "TanahLembapKiri" or d.Name == "TanahLembapKanan"
					or d.Name == "LerengTanahKiri" or d.Name == "LerengTanahKanan"
					or d.Name == "RelKiri" or d.Name == "RelKanan"
					or d.Name == "SorotRelDekat" or string.find(d.Name, "^Bantalan") ~= nil)
				if not isTanahAtauRel then
					table.insert(bagianHutanKedatangan, { part = d, awal = d.CFrame })
					d.CFrame = d.CFrame + Vector3.new(0, -260, 0)
				end
			end
		end
	end
	local rangkaianDepan = klon:FindFirstChild("RangkaianDepanJauh")
	local gerbongDepan2 = klon:FindFirstChild("GerbongPenumpang2")
	local lokomotif = klon:FindFirstChild("Lokomotif")
	local koplerModel = klon:FindFirstChild("Kopler")
	local bagianRangkaianDepan = {}
	for _, mdl in ipairs({ gerbongDepan2, lokomotif }) do
		if mdl then
			for _, d in ipairs(mdl:GetDescendants()) do
				if d:IsA("BasePart") then
					table.insert(bagianRangkaianDepan, { part = d, awal = d.CFrame })
				end
			end
		end
	end
	if koplerModel then
		for _, d in ipairs(koplerModel:GetDescendants()) do
			if d:IsA("BasePart") and string.find(d.Name, "KoplerLoko") then
				table.insert(bagianRangkaianDepan, { part = d, awal = d.CFrame })
			end
		end
	end
	local pintu = gerbong:FindFirstChild("PintuGerbong")
	local kacaDepan = gerbong:FindFirstChild("DindingDepan_KacaPintu")
	local sorotRel = gerbong:FindFirstChild("SorotRelSambungan")
	local cahayaRelKosong = sorotRel and sorotRel:FindFirstChild("CahayaRelKosong")
	local pengumuman = kumpulkanPengumuman(klon)
	local tabungUtama = kumpulkanTabungLampuUtama(gerbong)
	local lampuDarurat = kumpulkanLampuDarurat(gerbong)
	local tabungDarurat = kumpulkanTabungDarurat(gerbong)
	local indikatorParts, indikatorLights = kumpulkanIndikatorPintu(gerbong)
	local lampuPantulan = kumpulkanLampuPantulan(gerbong)
	local suara = ambilSuara(gerbong)
	local promptSenter = siapkanInteraksiRakSenter(gerbong, daftarPemain)

	local lantaiGerbong = gerbong:FindFirstChild("GerbongLantai") or gerbong:FindFirstChild("Lantai")
	local pusatX = lantaiGerbong and lantaiGerbong.Position.X or offset.X

	-- Saat berangkat: pohon rapat langsung tampil agar pepohonan senja terlihat jelas melintas di jendela
	aturPohonRapat(pemandangan, 1)
	aturIndikatorPintu(indikatorParts, indikatorLights, Color3.fromRGB(255, 165, 45), 0.30)
	for _, tb in ipairs(tabungUtama) do
		aturSatuLampuTabung(tb, true, 0.42, Color3.fromRGB(224, 202, 164))
	end
	aturLampuDaruratRedup(lampuDarurat, tabungDarurat, false)
	local sorotRelDekat = hutanAwal and hutanAwal:FindFirstChild("SorotRelDekat", true)
	local cahayaRelDekat = sorotRelDekat and sorotRelDekat:FindFirstChildOfClass("PointLight")
	if cahayaRelDekat then
		cahayaRelDekat.Enabled = false
	end


	local waktuTeleport = 0.75
	local waktuFadeMasuk = 1.35
	local waktuLepasKartu = 2.10
	local waktuLihatTiket = 7.40
	local waktuMonologTiket = 8.40
	local waktuMulaiTidur = 14.40
	local waktuBersandarTidur = 15.60
	local waktuFadeTidur = 17.00
	local waktuMalamMasukKedungrejo = 19.10
	local waktuBangunKedungrejo = 19.70
	local waktuBerhentiKedungrejo = 23.90
	local waktuMonologKedungrejo = 26.50
	local waktuBerangkatKedungrejo = 30.00
	local waktuBukaTasCamilan = 34.00
	local waktuAmbilBiskuit = 35.80
	local waktuKresekBiskuit = 36.90
	local waktuMakanBiskuit = 38.20
	local waktuGigitBiskuit = 39.50
	local waktuGigitBiskuit2 = 40.80
	local waktuSimpanBiskuit = 42.10
	local waktuSantaiJendela = 44.30
	local waktuMonologHutan1 = 45.50
	local waktuCutsceneHutanNgeri = 55.80
	local waktuMonologHutan2 = 56.50
	local waktuMonologHutan3 = 65.00
	local waktuFade15Menit = 76.00
	local waktuBukaSetelah15Menit = 79.10
	local waktuGerbongLepas = 80.90
	local waktuLihatSambungan = 82.20
	local waktuBerhentiHutan = 87.10
	local waktuBukaPintu = 90.70

	local flagLampuPlafon = { jalan = false }
	local data = {
		instance = klon,
		aktif = true,
		skipDiminta = false,
		pemain = daftarPemain,
		flagLampu = flagLampuPlafon,
		pusatX = pusatX,
	}
	keberangkatanAktif[kunciRombongan] = data
	local function hapusSodaPemain(plr)
		if not plr or plr.Parent ~= Players then return end
		local kar = plr.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if hum then hum:UnequipTools() end
		for _, wadah in ipairs({ kar, plr:FindFirstChild("Backpack"), plr:FindFirstChild("StarterGear") }) do
			if wadah then
				for _, ch in ipairs(wadah:GetChildren()) do
					if ch:IsA("Tool") and (ch.Name == "MinumanSoda" or string.find(string.lower(ch.Name), "soda")) then
						ch:Destroy()
					end
				end
			end
		end
	end

	local petaKursiPayload = {}
	for indeks, p in ipairs(daftarPemain) do
		pemainKeRombongan[p] = kunciRombongan
		p:SetAttribute("DalamRombongan", true)
		p:SetAttribute("IndeksKursiCutscene", indeks)
		petaKursiPayload[tostring(p.UserId)] = indeks
		hapusSodaPemain(p)
	end

	putarJikaAda(suara.pintu)
	kirimKeDaftar(daftarPemain, {
		jenis = "fase",
		nama = "naik",
		durasi = 0.55,
		gerbong = gerbong,
		pusatX = pusatX,
		kursiMap = petaKursiPayload,
	})

	local sudahTeleport = false
	local sudahFadeMasuk = false
	local sudahLepasKartu = false
	local sudahLihatTiket = false
	local sudahMonologTiket = false
	local sudahMulaiTidur = false
	local sudahBersandarTidur = false
	local sudahFadeTidur = false
	local sudahMalamMasukKedungrejo = false
	local sudahBangunKedungrejo = false
	local sudahBerhentiKedungrejo = false
	local sudahMonologKedungrejo = false
	local sudahBerangkatKedungrejo = false
	local sudahBukaTasCamilan = false
	local sudahAmbilBiskuit = false
	local sudahKresekBiskuit = false
	local sudahMakanBiskuit = false
	local sudahGigitBiskuit = false
	local sudahGigitBiskuit2 = false
	local sudahSimpanBiskuit = false
	local sudahSantaiJendela = false
	local sudahFade15Menit = false
	local sudahBukaSetelah15Menit = false
	local sudahMonologHutan1 = false
	local sudahCutsceneHutanNgeri = false
	local sudahMonologHutan2 = false
	local sudahMonologHutan3 = false
	local sudahGerbongLepas = false
	local sudahLihatSambungan = false
	local sudahBerhentiHutan = false
	local sudahBukaPintu = false
	local awal = os.clock()

	task.spawn(function()
		local okLoop, errLoop = xpcall(function()
		while data.aktif and klon.Parent do
			local masihAda = false
			for _, p in ipairs(daftarPemain) do
				if p.Parent == Players then
					masihAda = true
					break
				end
			end
			if not masihAda then
				flagLampuPlafon.jalan = false
				lepasIkatanRombongan(kunciRombongan, daftarPemain, true)
				konfirmasiSelesai(false, "semua_pemain_keluar")
				return
			end

			local t = os.clock() - awal

			-- 0.75s: Dudukkan rombongan 1-4 pemain di Kursi1..4
			if not sudahTeleport and t >= waktuTeleport then
				sudahTeleport = true
				local posTargetStream = gerbong:GetPivot().Position
				for indeks, p in ipairs(daftarPemain) do
					if p.Parent == Players then
						hapusSodaPemain(p)
						dudukkanDiKursi(p, gerbong, indeks)
						task.spawn(function()
							pcall(function()
								p:RequestStreamAroundAsync(posTargetStream, 3)
							end)
						end)
					end
				end
				aturIndikatorPintu(indikatorParts, indikatorLights, Color3.fromRGB(220, 58, 42), 0.25)
				for _, lp in ipairs(lampuPantulan) do
					lp.Color = Color3.fromRGB(255, 174, 98)
					lp.Brightness = 0.28
				end

				if suara.rel then
					suara.rel.Volume = 0.22
					suara.rel.PlaybackSpeed = 0.88
					putarJikaAda(suara.rel)
				end
				if suara.relKetuk then
					suara.relKetuk.Volume = 0.08
					suara.relKetuk.PlaybackSpeed = 0.54
					putarJikaAda(suara.relKetuk)
				end
			end

			-- 1.35s: Buka tirai, tampilkan karakter duduk dengan tas kerja di pangkuan, peron perlahan menjauh saat senja
			if not sudahFadeMasuk and t >= waktuFadeMasuk then
				local semuaDuduk = true
				for _, p in ipairs(daftarPemain) do
					local kar = p.Character
					local hum = kar and kar:FindFirstChildOfClass("Humanoid")
					if p.Parent == Players and hum and not hum.Sit then
						semuaDuduk = false
						break
					end
				end
				if semuaDuduk or t >= waktuFadeMasuk + 0.35 then
					sudahFadeMasuk = true
					local kursiMapSekarang = {}
					for idx, p in ipairs(daftarPemain) do
						if p.Parent == Players then
							kursiMapSekarang[tostring(p.UserId)] = tonumber(p:GetAttribute("IndeksKursiCutscene")) or idx
						end
					end
					kirimKeDaftar(daftarPemain, {
						jenis = "fase",
						nama = "berangkat",
						durasi = 0.65,
						pemandangan = pemandangan,
						gerbong = gerbong,
						paket = klon,
						pusatX = pusatX,
						kursiMap = kursiMapSekarang,
					})
					konfirmasiSelesai(true, "masuk_chapter1")
				end
			end

			-- Akselerasi suara roda selama kereta melaju di cahaya senja (1.35s - 11.40s)
			if sudahTeleport and not sudahMulaiTidur then
				local alphaAksel = math.clamp((t - waktuFadeMasuk) / 4.5, 0, 1)
				local kurva = alphaAksel * alphaAksel * (3 - 2 * alphaAksel)
				if suara.rel then
					suara.rel.Volume = 0.22 + 0.46 * kurva
					suara.rel.PlaybackSpeed = 0.88 + 0.14 * kurva
				end
				if suara.relKetuk then
					suara.relKetuk.Volume = 0.08 + 0.17 * kurva
					suara.relKetuk.PlaybackSpeed = 0.54 + 0.44 * kurva
				end
			end

			-- 2.00s: Karakter melepas kartu pegawai, menyimpannya ke tas, + monolog 1
			if not sudahLepasKartu and t >= waktuLepasKartu then
				sudahLepasKartu = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "lepas_kartu",
					subtitel = "Akhirnya kelar juga. Untung masih keburu naik kereta terakhir.",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 5.80s: Karakter mengambil & melihat tiket bertuliskan "PEMATANG SIANTAR" (animasi pribadi ditangani di klien masing-masing)
			if not sudahLihatTiket and t >= waktuLihatTiket then
				sudahLihatTiket = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "lihat_tiket",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 7.00s: Monolog 2 saat melihat tiket "PEMATANG SIANTAR"
			if not sudahMonologTiket and t >= waktuMonologTiket then
				sudahMonologTiket = true
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Masih lama sampai Pematang Siantar. Hari ini entah kenapa firasatku buruk banget…",
					gaya = "normal",
				})
			end

			-- 11.40s: 2. TERTIDUR SELAMA PERJALANAN — karakter bersandar & kepala perlahan menunduk tanpa menembus sandaran/jendela
			if not sudahMulaiTidur and t >= waktuMulaiTidur then
				sudahMulaiTidur = true
				if suara.rel then
					TweenService:Create(suara.rel, TweenInfo.new(3.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Volume = 0.24,
						PlaybackSpeed = 0.86,
					}):Play()
				end
				if suara.relKetuk then
					TweenService:Create(suara.relKetuk, TweenInfo.new(3.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Volume = 0.14,
						PlaybackSpeed = 0.84,
					}):Play()
				end

				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "mulai_tidur",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 12.65s: Kepala bersandar lembut di klien watching player (teman tetap duduk diam)
			if not sudahBersandarTidur and t >= waktuBersandarTidur then
				sudahBersandarTidur = true
			end

			-- 14.20s: Layar perlahan gelap untuk menandai waktu berlalu, suara roda tetap terdengar
			if not sudahFadeTidur and t >= waktuFadeTidur then
				sudahFadeTidur = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "fade_tidur",
					durasi = 1.85,
				})
			end

			-- 15.90s: Saat layar gelap — ubah pencahayaan luar ke malam, sembunyikan PeronAwal, siapkan Stasiun Pondok Simalungun di depan
			if not sudahMalamMasukKedungrejo and t >= waktuMalamMasukKedungrejo then
				sudahMalamMasukKedungrejo = true
				local peronAwal = pemandangan and pemandangan:FindFirstChild("PeronAwal")
				if peronAwal then
					for _, d in ipairs(peronAwal:GetDescendants()) do
						if d:IsA("BasePart") then
							d.CFrame = d.CFrame + Vector3.new(0, -260, 0)
						end
					end
				end
				for _, lp in ipairs(lampuPantulan) do
					lp.Brightness = 0.22
					lp.Color = Color3.fromRGB(255, 206, 128)
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "malam_masuk_kedungrejo",
					durasi = 0.55,
				})
			end

			-- 16.50s: 2. BERHENTI DI STASIUN PONDOK SIMALUNGUN — bunyi pengumuman membangunkan karakter; di luar sudah malam, lampu peron melintas makin pelan
			if not sudahBangunKedungrejo and t >= waktuBangunKedungrejo then
				sudahBangunKedungrejo = true
				putarJikaAda(suara.chime)
				-- Suara roda mereda halus hingga senyap tepat saat berhenti di depan papan PONDOK SIMALUNGUN (4.10 detik)
				if suara.rel then
					TweenService:Create(suara.rel, TweenInfo.new(4.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Volume = 0,
						PlaybackSpeed = 0.32,
					}):Play()
				end
				if suara.relKetuk then
					TweenService:Create(suara.relKetuk, TweenInfo.new(4.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Volume = 0,
						PlaybackSpeed = 0.30,
					}):Play()
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "bangun_kedungrejo",
					durasi = 0.65,
					durasiRem = 4.20,
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 20.70s: Kereta berhenti penuh di depan papan "PONDOK SIMALUNGUN"; suara roda senyap; pengumuman stasiun berbunyi
			if not sudahBerhentiKedungrejo and t >= waktuBerhentiKedungrejo then
				sudahBerhentiKedungrejo = true
				hentikanJikaAda(suara.rel)
				hentikanJikaAda(suara.relKetuk)
				putarJikaAda(suara.chime)
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "berhenti_kedungrejo",
					gerbong = gerbong,
					pusatX = pusatX,
				})
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Pondok Simalungun. Tujuan berikutnya, Pematang Siantar.",
					gaya = "pengumuman",
				})
			end

			-- 23.30s: Monolog karakter selama pemberhentian di Stasiun Pondok Simalungun
			if not sudahMonologKedungrejo and t >= waktuMonologKedungrejo then
				sudahMonologKedungrejo = true
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Oh… masih di Pondok Simalungun. Sebentar lagi sampai.",
					gaya = "normal",
				})
			end

			-- 26.80s: 3. BERANGKAT LAGI DARI PONDOK SIMALUNGUN — penanda keberangkatan berbunyi, peron menjauh, suara rel kembali, pepohonan menggantikan lampu stasiun
			if not sudahBerangkatKedungrejo and t >= waktuBerangkatKedungrejo then
				sudahBerangkatKedungrejo = true
				if suara.peluit then
					task.spawn(function()
						for _, spd in ipairs({ 1.22, 1.38 }) do
							if suara.peluit and suara.peluit.Parent then
								suara.peluit.PlaybackSpeed = spd
								suara.peluit.TimePosition = 0
								suara.peluit:Play()
							end
							task.wait(0.28)
						end
					end)
				end
				if suara.rel then
					suara.rel.Volume = 0.16
					suara.rel.PlaybackSpeed = 0.86
					putarJikaAda(suara.rel)
					TweenService:Create(suara.rel, TweenInfo.new(3.80, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						Volume = 0.64,
						PlaybackSpeed = 1.00,
					}):Play()
				end
				if suara.relKetuk then
					suara.relKetuk.Volume = 0.04
					suara.relKetuk.PlaybackSpeed = 0.42
					putarJikaAda(suara.relKetuk)
					TweenService:Create(suara.relKetuk, TweenInfo.new(3.80, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						Volume = 0.22,
						PlaybackSpeed = 0.92,
					}):Play()
				end
				for _, lp in ipairs(lampuPantulan) do
					TweenService:Create(lp, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Brightness = 0.14,
						Color = Color3.fromRGB(48, 72, 118),
					}):Play()
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "berangkat_kedungrejo",
					durasi = 5.40,
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 30.80s: Setelah kereta jelas melaju kembali & pepohonan menggantikan stasiun, karakter membuka tas kerja mencari camilan
			if not sudahBukaTasCamilan and t >= waktuBukaTasCamilan then
				sudahBukaTasCamilan = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "buka_tas_camilan",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 20.00s: Karakter mengambil sebungkus biskuit dari dalam tas kerja
			if not sudahAmbilBiskuit and t >= waktuAmbilBiskuit then
				sudahAmbilBiskuit = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "ambil_biskuit",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 21.10s: Suara kresek saat bungkus biskuit dibuka
			if not sudahKresekBiskuit and t >= waktuKresekBiskuit then
				sudahKresekBiskuit = true
				if suara.kresek then
					task.spawn(function()
						for _, spd in ipairs({ 1.55, 1.82, 1.68 }) do
							if suara.kresek and suara.kresek.Parent then
								suara.kresek.PlaybackSpeed = spd
								suara.kresek.TimePosition = 0
								suara.kresek:Play()
							end
							task.wait(0.18)
						end
					end)
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "buka_bungkus_biskuit",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 22.50s: Karakter mengangkat biskuit ke mulut
			if not sudahMakanBiskuit and t >= waktuMakanBiskuit then
				sudahMakanBiskuit = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "makan_biskuit",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 36.30s: Gigitan pertama biskuit dengan tenang
			if not sudahGigitBiskuit and t >= waktuGigitBiskuit then
				sudahGigitBiskuit = true
				putarJikaAda(suara.gigit)
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "gigit_biskuit",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 37.60s: Gigitan kedua biskuit hingga habis
			if not sudahGigitBiskuit2 and t >= waktuGigitBiskuit2 then
				sudahGigitBiskuit2 = true
				putarJikaAda(suara.gigit)
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "gigit_biskuit_2",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 38.90s: Melipat bungkus biskuit & memasukkannya kembali ke tas kerja
			if not sudahSimpanBiskuit and t >= waktuSimpanBiskuit then
				sudahSimpanBiskuit = true
				if suara.kresek then
					suara.kresek.PlaybackSpeed = 1.48
					suara.kresek.TimePosition = 0
					suara.kresek:Play()
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "simpan_biskuit",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 44.30s: Setelah selesai makan camilan, karakter melihat ke luar jendela & menyadari kereta masuk hutan tinggi yang gelap
			if not sudahSantaiJendela and t >= waktuSantaiJendela then
				sudahSantaiJendela = true
				for _, lp in ipairs(lampuPantulan) do
					TweenService:Create(lp, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Brightness = 0.09,
						Color = Color3.fromRGB(26, 44, 72),
					}):Play()
				end
				if suara.angin then
					suara.angin.Volume = 0.09
					putarJikaAda(suara.angin)
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "santai_lihat_jendela",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 45.50s: Monolog 1 saat menyadari kereta melintasi hutan raksasa yang asing & gelap (sebelum 15 menit kemudian)
			if not sudahMonologHutan1 and t >= waktuMonologHutan1 then
				sudahMonologHutan1 = true
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Aku pernah dengar cerita orang-orang… setiap melewati KM 20, pernah ada kereta kecelakaan gara-gara melihat seseorang berdiri di tengah rel.",
					gaya = "normal",
				})
			end

			-- 49.30s: Cutscene reaksi ngeri — kamera menyorot karakter gelisah di depan jendela hutan gelap & tinggi
			if not sudahCutsceneHutanNgeri and t >= waktuCutsceneHutanNgeri then
				sudahCutsceneHutanNgeri = true
				if suara.angin then
					TweenService:Create(suara.angin, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Volume = 0.14,
					}):Play()
				end
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "cutscene_hutan_ngeri",
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 50.80s: Monolog 2 lanjutan cerita rumor kecelakaan KM 20
			if not sudahMonologHutan2 and t >= waktuMonologHutan2 then
				sudahMonologHutan2 = true
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Katanya masinis sempat ngerem mendadak, tapi begitu dicek, nggak ada siapa-siapa di sana…",
					gaya = "normal",
				})
			end

			-- 55.60s: Monolog 3 penutup pikiran sebelum fade 15 menit kemudian
			if not sudahMonologHutan3 and t >= waktuMonologHutan3 then
				sudahMonologHutan3 = true
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Gelap banget di luar… pohon-pohonnya tinggi dan rapat semua. Duh, kok malah kepikiran yang aneh-aneh sih… semoga cuma cerita kosong aja.",
					gaya = "normal",
				})
			end

			-- 56.40s: Fade ke hitam + teks "15 menit kemudian…" selama ~2 detik sambil suara roda tetap stabil
			if not sudahFade15Menit and t >= waktuFade15Menit then
				sudahFade15Menit = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "fade_15_menit",
					durasi = 0.80,
					teks = "15 menit kemudian…",
				})
			end

			-- 59.50s: Layar terbuka lagi di tengah hutan malam; kereta masih melaju stabil; jeda singkat sebelum bunyi logam keras
			if not sudahBukaSetelah15Menit and t >= waktuBukaSetelah15Menit then
				sudahBukaSetelah15Menit = true
				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "buka_setelah_15_menit",
					durasi = 0.70,
					gerbong = gerbong,
					pusatX = pusatX,
				})
			end

			-- 48.20s: 4. GERBONG TERLEPAS — Setelah jeda singkat di hutan malam, terdengar bunyi logam keras dari sambungan depan; karakter tersentak & menoleh; gerbong mulai melambat
			if not sudahGerbongLepas and t >= waktuGerbongLepas then
				sudahGerbongLepas = true
				putarJikaAda(suara.ketukanUjung)
				putarJikaAda(suara.remMetal)
				putarJikaAda(suara.jolt)

				if cahayaRelKosong and cahayaRelKosong:IsA("Light") then
					cahayaRelKosong.Enabled = true
				end
				if rangkaianDepan then
					for _, ch in ipairs(rangkaianDepan:GetChildren()) do
						if ch:IsA("BasePart") then
							ch:SetAttribute("CFAwal", ch.CFrame)
							ch:SetAttribute("SizeAwal", ch.Size)
							ch.Transparency = 0
							local pl = ch:FindFirstChildOfClass("PointLight")
							if pl then pl.Brightness = 0.65 end
							for _, sg in ipairs(ch:GetChildren()) do
								if sg:IsA("SurfaceGui") then
									sg.Enabled = true
									local fr = sg:FindFirstChild("Cahaya")
									if fr then fr.BackgroundTransparency = 0 end
								end
							end
						end
					end
				end

				-- Perlambat suara roda & ketukan rel secara bertahap seolah gerbong masih meluncur lalu makin pelan hingga berhenti di hutan
				local durasiMelambat = math.max(4.5, (waktuBerhentiHutan - waktuGerbongLepas) - 0.15)
				if suara.rel then
					TweenService:Create(suara.rel, TweenInfo.new(durasiMelambat, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Volume = 0,
						PlaybackSpeed = 0.16,
					}):Play()
				end
				if suara.relKetuk then
					TweenService:Create(suara.relKetuk, TweenInfo.new(durasiMelambat, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Volume = 0,
						PlaybackSpeed = 0.15,
					}):Play()
				end

				-- Padamkan lampu utama depan-belakang, nyalakan lampu darurat merah, & picu kedipan + percikan sambungan seketika saat gerbong terlepas
				local tb1 = gerbong:FindFirstChild("LampuGerbong1Tabung")
				local tb2 = gerbong:FindFirstChild("LampuGerbong2Tabung")
				local tb3 = gerbong:FindFirstChild("LampuGerbong3Tabung")
				local tb4 = gerbong:FindFirstChild("LampuGerbong4Tabung")
				aturSatuLampuTabung(tb1, false)
				aturSatuLampuTabung(tb4, false)
				aturLampuDaruratRedup(lampuDarurat, tabungDarurat, true)
				if not flagLampuPlafon.jalan then
					flagLampuPlafon.jalan = true
					mulaiKedipDuaLampuPlafon(tb2, tb3, flagLampuPlafon)
					local dsDepan = gerbong:FindFirstChild("DaruratSambunganDepan")
					if dsDepan and dsDepan:IsA("BasePart") then
						local peDs, sndDs = pastikanPercikanListrik(dsDepan)
						if peDs then peDs:Emit(28) end
						if sndDs then sndDs.PlaybackSpeed = 1.95; sndDs:Play() end
						task.spawn(function()
							local rngDs = Random.new(4099)
							while flagLampuPlafon.jalan and dsDepan.Parent do
								task.wait(rngDs:NextNumber(1.4, 2.8))
								if not (flagLampuPlafon.jalan and dsDepan.Parent) then break end
								if peDs then peDs:Emit(rngDs:NextInteger(14, 24)) end
								if sndDs then sndDs.PlaybackSpeed = rngDs:NextNumber(1.9, 2.5); sndDs:Play() end
							end
						end)
					end
				end

				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "gerbong_lepas",
					gerbong = gerbong,
					paket = klon,
					pusatX = pusatX,
					durasiMelambat = durasiMelambat,
				})
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Astaga—! Suara apa itu?! Kenapa gerbongnya goyang keras banget?!",
					gaya = "kaget",
				})
			end

			-- 26.70s: Arahkan kamera ke jendela di ujung gerbong; dua lampu merah rangkaian depan terus menjauh sementara gerbong pemain meluncur melambat
			if not sudahLihatSambungan and t >= waktuLihatSambungan then
				sudahLihatSambungan = true
				local durasiSambungan = 4.90

				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "lihat_sambungan",
					kacaDepan = kacaDepan,
					paket = klon,
					durasi = durasiSambungan,
				})
				kirimKeDaftar(daftarPemain, {
					jenis = "pengumuman",
					teks = "Gawat… sambungannya PUTUS! Rangkaian depannya melaju ninggalin kita!",
					gaya = "kaget",
				})
			end

			-- 31.60s: Gerbong berhenti di hutan — hentikan suara roda, sisakan suara angin, lampu plafon berkedip tidak serempak, lampu darurat redup, & monolog 3
			if not sudahBerhentiHutan and t >= waktuBerhentiHutan then
				sudahBerhentiHutan = true
				hentikanJikaAda(suara.rel)
				hentikanJikaAda(suara.relKetuk)
				hentikanJikaAda(suara.rem)
				hentikanJikaAda(suara.remMetal)

				if suara.angin then
					suara.angin.Volume = 0.20
					putarJikaAda(suara.angin)
				end

				if pemandangan and pemandangan.Parent then
					pemandangan:Destroy()
					pemandangan = nil
				end
				for _, info in ipairs(bagianHutanKedatangan) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal
					end
				end

				if hutanAwal then
					-- Pertahankan semua lapisan Tanah* tetap solid & terlihat sebagai dasar kedap lubang di bawah Terrain & rel
					for _, namaTanah in ipairs({
						"TanahKiri", "TanahKanan",
						"LerengTanahKiri", "LerengTanahKanan",
						"TanahLembapKiri", "TanahLembapKanan",
						"TanahTengah",
					}) do
						local pTanah = hutanAwal:FindFirstChild(namaTanah)
						if pTanah and pTanah:IsA("BasePart") then
							pTanah.Transparency = 0
							pTanah.CanCollide = true
						end
					end
				end

				workspace.GlobalWind = Vector3.new(12, 0, 6)
				local terrain = workspace.Terrain
				if terrain then
					pcall(function()
						HutanTerrainService.bangunTerrainHutan(terrain, pusatX, hutanAwal)

						-- Ratakan seluruh pohon, semak, & batu ke permukaan Terrain nyata agar 0% ada yang melayang (tunggu 1 frame agar voxel Terrain siap di-raycast!)
						task.spawn(function()
							task.wait(0.2)
							if not (hutanAwal and hutanAwal.Parent) then return end
							local rpGround = RaycastParams.new()
							rpGround.FilterType = Enum.RaycastFilterType.Include
							local daftarTargetGround = { terrain }
							local ballastPart = hutanAwal:FindFirstChild("Ballast")
							if ballastPart then table.insert(daftarTargetGround, ballastPart) end
							for _, ch in ipairs(hutanAwal:GetChildren()) do
								if ch:IsA("BasePart") and string.find(ch.Name, "Ballast") then
									table.insert(daftarTargetGround, ch)
								end
							end
							rpGround.FilterDescendantsInstances = daftarTargetGround

							for _, namaF in ipairs({ "HutanSawitTinggi", "PohonTropis", "VegetasiTepi" }) do
								local fld = hutanAwal:FindFirstChild(namaF)
								if fld then
									for _, item in ipairs(fld:GetChildren()) do
										local cf, sz
										if item:IsA("Model") then
											cf, sz = item:GetBoundingBox()
										elseif item:IsA("BasePart") then
											cf, sz = item.CFrame, item.Size
										end
										if cf and sz then
											local botY = cf.Position.Y - sz.Y * 0.5
											local hit = workspace:Raycast(Vector3.new(cf.Position.X, 85, cf.Position.Z), Vector3.new(0, -150, 0), rpGround)
											if hit and hit.Position.Y >= -3.5 and botY > hit.Position.Y - 0.15 then
												local targetBot = math.max(-3.6, hit.Position.Y - 0.45)
												local dy = targetBot - botY
												if item:IsA("Model") then
													item:PivotTo(item:GetPivot() + Vector3.new(0, dy, 0))
												elseif item:IsA("BasePart") then
													item.CFrame = item.CFrame + Vector3.new(0, dy, 0)
												end
											end
										end
									end
								end
							end

							-- Ratakan batu berlumut + lumut + pakis + akar di VegetasiLembahMenara secara sinkron tanpa ada lumut yang tertinggal melayang
							local vegLembah = hutanAwal:FindFirstChild("VegetasiLembahMenara")
							if vegLembah then
								for _, item in ipairs(vegLembah:GetChildren()) do
									if item:IsA("BasePart") and not string.find(item.Name, "^LumutBatu_") then
										local hit = workspace:Raycast(Vector3.new(item.Position.X, 85, item.Position.Z), Vector3.new(0, -150, 0), rpGround)
										if hit then
											local rot = item.CFrame - item.CFrame.Position
											local newY = hit.Position.Y + item.Size.Y * 0.18
											item.CFrame = CFrame.new(item.Position.X, newY, item.Position.Z) * rot
											local suffix = string.match(item.Name, "^BatuBerlumut_(.+)$")
											if suffix then
												local lumut = vegLembah:FindFirstChild("LumutBatu_" .. suffix)
												if lumut and lumut:IsA("BasePart") then
													local rotL = lumut.CFrame - lumut.CFrame.Position
													lumut.CFrame = CFrame.new(item.Position.X, newY + item.Size.Y * 0.42, item.Position.Z) * rotL
												end
											end
										end
									elseif item:IsA("Model") then
										local cf, sz = item:GetBoundingBox()
										local botY = cf.Position.Y - sz.Y * 0.5
										local hit = workspace:Raycast(Vector3.new(cf.Position.X, 85, cf.Position.Z), Vector3.new(0, -150, 0), rpGround)
										if hit then
											local dy = math.max(-3.6, hit.Position.Y - 0.35) - botY
											item:PivotTo(item:GetPivot() + Vector3.new(0, dy, 0))
										end
									end
								end
							end

							-- Tempelkan seluruh kerikil & batu di KerikilJalurMenara, JalanSetapakPosKM20, BatuBallast, dan DetailBatuRel ke permukaan tanah/ballast
							local daftarWadahBatu = {
								hutanAwal:FindFirstChild("JalurServis") and hutanAwal.JalurServis:FindFirstChild("KerikilJalurMenara"),
								hutanAwal:FindFirstChild("JalurKM20") and hutanAwal.JalurKM20:FindFirstChild("JalanSetapakPosKM20"),
								hutanAwal:FindFirstChild("BatuBallast"),
								hutanAwal:FindFirstChild("DetailBatuRel"),
							}
							for _, wadahBatu in ipairs(daftarWadahBatu) do
								if wadahBatu then
									for _, k in ipairs(wadahBatu:GetChildren()) do
										if k:IsA("BasePart") then
											local hitK = workspace:Raycast(Vector3.new(k.Position.X, 85, k.Position.Z), Vector3.new(0, -150, 0), rpGround)
											if hitK then
												k.CFrame = CFrame.new(k.Position.X, hitK.Position.Y + k.Size.Y * 0.16, k.Position.Z) * (k.CFrame - k.CFrame.Position)
											end
										end
									end
								end
							end
						end)
					end)
				end

				if cahayaRelDekat then
					cahayaRelDekat.Enabled = true
					cahayaRelDekat.Brightness = 0.65
				end

				if not flagLampuPlafon.jalan then
					local tb1 = gerbong:FindFirstChild("LampuGerbong1Tabung")
					local tb2 = gerbong:FindFirstChild("LampuGerbong2Tabung")
					local tb3 = gerbong:FindFirstChild("LampuGerbong3Tabung")
					local tb4 = gerbong:FindFirstChild("LampuGerbong4Tabung")
					aturSatuLampuTabung(tb1, false)
					aturSatuLampuTabung(tb4, false)

					aturLampuDaruratRedup(lampuDarurat, tabungDarurat, true)

					flagLampuPlafon.jalan = true
					mulaiKedipDuaLampuPlafon(tb2, tb3, flagLampuPlafon)
					local dsDepan = gerbong:FindFirstChild("DaruratSambunganDepan")
					if dsDepan and dsDepan:IsA("BasePart") then
						local peDs, sndDs = pastikanPercikanListrik(dsDepan)
						task.spawn(function()
							local rngDs = Random.new(4099)
							while flagLampuPlafon.jalan and dsDepan.Parent do
								task.wait(rngDs:NextNumber(2.2, 4.4))
								if not (flagLampuPlafon.jalan and dsDepan.Parent) then break end
								if peDs then peDs:Emit(rngDs:NextInteger(12, 22)) end
								if sndDs then sndDs.PlaybackSpeed = rngDs:NextNumber(1.9, 2.5); sndDs:Play() end
							end
						end)
					end
				end

				local lampuTiang = hutanAwal and hutanAwal:FindFirstChild("LampuTiangBelokan", true)
				if lampuTiang and lampuTiang:IsA("BasePart") then
					local plTiang = lampuTiang:FindFirstChildOfClass("PointLight")
					local bbTiang = lampuTiang:FindFirstChild("TitikCahayaJauh")
					local beamTiang = lampuTiang:FindFirstChild("SorotVolumetrikLampu")
					local function setLampuTiang(state)
						if not lampuTiang.Parent then return end
						local spT = lampuTiang:FindFirstChildOfClass("SpotLight")
						local tiLampu = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
						if state == "terang" then
							lampuTiang.Material = Enum.Material.Neon
							TweenService:Create(lampuTiang, tiLampu, { Color = Color3.fromRGB(255, 214, 118) }):Play()
							if plTiang then TweenService:Create(plTiang, tiLampu, { Brightness = 1.15 }):Play() end
							if spT then TweenService:Create(spT, tiLampu, { Brightness = 1.65 }):Play() end
							if bbTiang then bbTiang.Enabled = true; bbTiang.Brightness = 1.05 end
							if beamTiang and beamTiang:IsA("Beam") then beamTiang.Enabled = false end
						elseif state == "redup" then
							lampuTiang.Material = Enum.Material.Neon
							TweenService:Create(lampuTiang, tiLampu, { Color = Color3.fromRGB(184, 146, 68) }):Play()
							if plTiang then TweenService:Create(plTiang, tiLampu, { Brightness = 0.45 }):Play() end
							if spT then TweenService:Create(spT, tiLampu, { Brightness = 0.65 }):Play() end
							if bbTiang then bbTiang.Enabled = true; bbTiang.Brightness = 0.45 end
							if beamTiang and beamTiang:IsA("Beam") then beamTiang.Enabled = false end
						else
							TweenService:Create(lampuTiang, tiLampu, { Color = Color3.fromRGB(64, 56, 42) }):Play()
							if plTiang then TweenService:Create(plTiang, tiLampu, { Brightness = 0.12 }):Play() end
							if spT then TweenService:Create(spT, tiLampu, { Brightness = 0.18 }):Play() end
							if bbTiang then bbTiang.Enabled = true; bbTiang.Brightness = 0.20 end
							if beamTiang and beamTiang:IsA("Beam") then beamTiang.Enabled = false end
						end
					end
					task.spawn(function()
						local rngTiang = Random.new(3020)
						while flagLampuPlafon.jalan and lampuTiang.Parent do
							setLampuTiang("terang")
							task.wait(rngTiang:NextNumber(1.85, 2.75))
							if not (flagLampuPlafon.jalan and lampuTiang.Parent) then break end
							setLampuTiang("redup")
							task.wait(rngTiang:NextNumber(0.28, 0.42))
							if not (flagLampuPlafon.jalan and lampuTiang.Parent) then break end
							setLampuTiang("padam")
							task.wait(rngTiang:NextNumber(0.18, 0.28))
							if not (flagLampuPlafon.jalan and lampuTiang.Parent) then break end
							setLampuTiang("redup")
							task.wait(rngTiang:NextNumber(0.10, 0.16))
						end
					end)
				end

				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "berhenti_hutan",
					subtitel = "Sial… kita tertinggal sendirian di tengah hutan! Aku harus cepat cari jalan keluar!",
					gaya = "kaget",
					paket = klon,
					gerbong = gerbong,
				})
			end

			-- 35.20s: 5. KEMBALI KE GAMEPLAY — kembalikan kamera & kontrol ke pemain, tampilkan objektif "Cari senter di dalam gerbong.", buka pintu sambungan ujung gerbong
			if not sudahBukaPintu and t >= waktuBukaPintu then
				sudahBukaPintu = true
				for _, info in ipairs(bagianRangkaianDepan) do
					if info.part and info.part.Parent then
						info.part.CFrame = info.awal + Vector3.new(0, -260, 0)
					end
				end
				if rangkaianDepan then
					for _, pLampu in ipairs(rangkaianDepan:GetChildren()) do
						if pLampu:IsA("BasePart") then
							pLampu.Transparency = 1
							local pl = pLampu:FindFirstChildOfClass("PointLight")
							if pl then pl.Brightness = 0 end
							for _, sg in ipairs(pLampu:GetChildren()) do
								if sg:IsA("SurfaceGui") then sg.Enabled = false end
							end
						end
					end
				end
				aturIndikatorPintu(indikatorParts, indikatorLights, Color3.fromRGB(220, 58, 42), 0.25)
				for _, obj in ipairs(gerbong:GetChildren()) do
					if obj:IsA("Seat") then
						obj.Disabled = true
						obj.CanTouch = false
						local sw = obj:FindFirstChild("SeatWeld")
						if sw then sw:Destroy() end
					end
				end
				if promptSenter then
					-- Wajib ambil kertas kode dulu sebelum PromptAmbilSenter diaktifkan
					promptSenter.Enabled = false
				end

				putarJikaAda(suara.pintu)
				if kacaDepan and kacaDepan:IsA("BasePart") then
					kacaDepan.CanCollide = false
					TweenService:Create(
						kacaDepan,
						TweenInfo.new(1.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
						{ CFrame = kacaDepan.CFrame * CFrame.new(-3.6, 0, 0) }
					):Play()
				end
				-- Momen singkat tanpa penanda quest: bungkus biskuit bersobekan miring terseret angin keluar dari pintu gerbong ke rumput dekat rel
				local bungkusRumput = hutanAwal and hutanAwal:FindFirstChild("BungkusBiskuitRumput")
				if bungkusRumput and bungkusRumput:IsA("BasePart") then
					local cfAkhirBungkus = bungkusRumput.CFrame
					local cfAmbangPintu = (kacaDepan and kacaDepan:IsA("BasePart"))
						and (kacaDepan.CFrame * CFrame.new(0.5, -2.4, 2.5))
						or (cfAkhirBungkus + Vector3.new(-4, 2.2, 8))
					bungkusRumput.CFrame = cfAmbangPintu
					task.delay(0.35, function()
						if not (bungkusRumput and bungkusRumput.Parent) then return end
						local cfTengah = cfAmbangPintu:Lerp(cfAkhirBungkus, 0.55) + Vector3.new(0, 1.3, 0)
						local tw1 = TweenService:Create(bungkusRumput, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
							CFrame = cfTengah * CFrame.Angles(math.rad(18), math.rad(45), math.rad(-20)),
						})
						tw1:Play()
						tw1.Completed:Connect(function()
							if bungkusRumput and bungkusRumput.Parent then
								TweenService:Create(bungkusRumput, TweenInfo.new(0.70, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
									CFrame = cfAkhirBungkus,
								}):Play()
							end
						end)
					end)
				end

				for _, p in ipairs(daftarPemain) do
					if p.Parent == Players then
						local kar = p.Character
						if kar then
							resetSendiTidur(kar)
						end
						local hum = kar and kar:FindFirstChildOfClass("Humanoid")
						local root = kar and kar:FindFirstChild("HumanoidRootPart")
						if hum then
							local seat = hum.SeatPart
							if seat and seat:IsA("Seat") then
								seat.Disabled = true
								seat.CanTouch = false
								local sw = seat:FindFirstChild("SeatWeld")
								if sw then sw:Destroy() end
							end
							hum.Sit = false
							hum:ChangeState(Enum.HumanoidStateType.GettingUp)
							hum.AutoRotate = false
							hum.WalkSpeed = 0
							if hum.UseJumpPower then
								hum.JumpPower = 0
							else
								hum.JumpHeight = 0
							end
						end
						if root then
							root.Anchored = false
							local relX = root.Position.X - pusatX
							if math.abs(relX) > 2.0 then
								local arahTengah = (relX > 0) and -1 or 1
								local rot = root.CFrame - root.CFrame.Position
								root.CFrame = CFrame.new(root.Position.X + arahTengah * 2.0, root.Position.Y + 0.55, root.Position.Z) * rot
							end
						end
					end
				end

				-- Setup PosKM20 session SETELAH loop player selesai, bukan di dalam loop
				PosKM20StoryService.siapkanBabPos(klon, gerbong, hutanAwal, daftarPemain, kirimKeDaftar, true)

				kirimKeDaftar(daftarPemain, {
					jenis = "fase",
					nama = "buka_pintu",
					gerbong = gerbong,
					tujuan = "Ambil kertas kode di rak darurat.",
				})

				task.delay(0.12, function()
					for _, p in ipairs(daftarPemain) do
						if p.Parent == Players then
							kunciKarakter(p, false)
						end
					end
				end)

				data.aktif = false
				lepasIkatanRombongan(kunciRombongan, daftarPemain, false)
				return
			end

			task.wait(0.05)
		end
		end, debug.traceback)
		if not okLoop then
			warn("[HorrorDeparture] Loop keberangkatan error: " .. tostring(errLoop))
			flagLampuPlafon.jalan = false
			data.aktif = false
			lepasIkatanRombongan(kunciRombongan, daftarPemain, true)
			konfirmasiSelesai(false, "error_loop")
		elseif not sudahKonfirmasi then
			konfirmasiSelesai(false, "berhenti_sebelum_masuk")
		end
	end)

	return true
end

_G.MulaiKeberangkatanRombongan = function(daftarPemain, idRombongan)
	return mulaiRombongan(daftarPemain, idRombongan)
end

_G.BebaskanPemainDariKeberangkatan = function(pemain)
	if not pemain then return end
	local kunci = pemainKeRombongan[pemain]
	pemainKeRombongan[pemain] = nil
	if kunci and keberangkatanAktif[kunci] then
		local data = keberangkatanAktif[kunci]
		if type(data.pemain) == "table" then
			local idx = table.find(data.pemain, pemain)
			if idx then
				table.remove(data.pemain, idx)
			end
		end
	end
	pemain:SetAttribute("DalamRombongan", nil)
	pemain:SetAttribute("PunyaSenter", nil)
	pemain:SetAttribute("PunyaKertasKode", nil)
	pemain:SetAttribute("PunyaKertasKodeRombongan", nil)
	pemain:SetAttribute("SprintTakTerbatas", false)
	pemain:SetAttribute("SedangMenonton", false)
	pemain:SetAttribute("ModePantauAdmin", false)
	ChatSesiService.kembalikanKeLobi(pemain)
end

function _G.TeleportKembaliKeLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return false end
	local RunService = game:GetService("RunService")
	if (not RunService:IsStudio()) and (game.PrivateServerId ~= "") and (game.PrivateServerOwnerId == 0) then
		local TeleportService = game:GetService("TeleportService")
		local opts = Instance.new("TeleportOptions")
		opts:SetTeleportData({ kembaliDariChapter1 = true })
		for attempt = 1, 3 do
			if pemain.Parent ~= Players then return true end
			local ok, err = pcall(function()
				TeleportService:TeleportAsync(game.PlaceId, { pemain }, opts)
			end)
			if ok then
				return true
			end
			warn("[HorrorDeparture] TeleportAsync kembali ke lobi gagal (percobaan " .. attempt .. "): " .. tostring(err))
			task.wait(0.5 * attempt)
		end
	end
	return false
end

local lastRespawnAt = {}
remoteStatus.OnServerEvent:Connect(function(pemain, aksi)
	if not pemain or pemain.Parent ~= Players or aksi ~= "respawn_kembali_lobi" then
		return
	end
	local now = os.clock()
	if lastRespawnAt[pemain.UserId] and (now - lastRespawnAt[pemain.UserId]) < 0.8 then
		return
	end
	lastRespawnAt[pemain.UserId] = now

	if PosKM20StoryService and PosKM20StoryService.kunciDanBersihkanInventarisKembaliLobi then
		if not PosKM20StoryService.kunciDanBersihkanInventarisKembaliLobi(pemain) then
			return
		end
	end

	_G.BebaskanPemainDariKeberangkatan(pemain)
	if PosKM20StoryService and PosKM20StoryService.keluarkanPemainDariSesi then
		pcall(PosKM20StoryService.keluarkanPemainDariSesi, pemain)
	end

	if _G.TeleportKembaliKeLobi(pemain) then
		return
	end

	remoteStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" })
	local remCerita = folderRemotes:FindFirstChild("AksiCeritaPos")
	if remCerita and remCerita:IsA("RemoteEvent") then
		remCerita:FireClient(pemain, "bab9_kembali_lobi")
	end

	pcall(function()
		pemain:LoadCharacter()
	end)
	if PosKM20StoryService and PosKM20StoryService.pulihkanInventarisKembaliLobi then
		pcall(PosKM20StoryService.pulihkanInventarisKembaliLobi, pemain)
	end

	task.delay(0.45, function()
		if pemain.Parent == Players then
			local sp = workspace:FindFirstChild("SpawnLocation", true)
			local cfLobi = (sp and sp:IsA("BasePart")) and (sp.CFrame + Vector3.new(0, 4, 0)) or CFrame.new(83.3, 5.5, 6.5)
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.Anchored = false
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hrp.CFrame = cfLobi
			end
			remoteStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" })
			if remCerita and remCerita:IsA("RemoteEvent") then
				remCerita:FireClient(pemain, "bab9_kembali_lobi")
			end
			local okW, WinSvc = pcall(function()
				return require(game:GetService("ServerScriptService"):WaitForChild("KemenanganGelarService"))
			end)
			if okW and WinSvc and WinSvc.selesaiKembaliLobi then
				WinSvc.selesaiKembaliLobi(pemain)
			end
		end
	end)
end)

remoteMulai.OnServerEvent:Connect(function(pemain)
	-- Dinonaktifkan untuk klien langsung: keberangkatan wajib melewati HorrorPartyService di server
	warn("[HorrorDeparture] Menolak panggilan langsung MulaiKeberangkatan dari " .. tostring(pemain and pemain.Name or "?"))
end)

Players.PlayerRemoving:Connect(function(pemain)
	lastSenterAt[pemain.UserId] = nil
	local kunci = pemainKeRombongan[pemain]
	if kunci then
		pemainKeRombongan[pemain] = nil
	end
end)

local HorrorDepartureService = {}

function HorrorDepartureService:mulaiKeberangkatan(party, snap, onSelesaiMasukCh1)
	local daftarPemain = {}
	local idRombongan = nil
	if type(party) == "table" and type(party.order) == "table" then
		idRombongan = tostring(party.id or "Rombongan")
		for _, uid in ipairs(party.order) do
			local plr = Players:GetPlayerByUserId(uid)
			if plr then
				table.insert(daftarPemain, plr)
			end
		end
	elseif type(snap) == "table" and type(snap.members) == "table" then
		idRombongan = tostring(snap.id or "Rombongan")
		for _, m in ipairs(snap.members) do
			local plr = Players:GetPlayerByUserId(m.userId)
			if plr then
				table.insert(daftarPemain, plr)
			end
		end
	elseif typeof(party) == "Instance" or type(party) == "table" then
		return mulaiRombongan(party, snap, onSelesaiMasukCh1)
	end
	return mulaiRombongan(daftarPemain, idRombongan, onSelesaiMasukCh1)
end

HorrorDepartureService.mulaiRombongan = mulaiRombongan
HorrorDepartureService.berikanSenterKePemain = berikanSenterKePemain
HorrorDepartureService.siapkanInteraksiRakSenter = siapkanInteraksiRakSenter

return HorrorDepartureService

