-- TokoGamePassService: Toko (Penanda Cahaya, Senter Dewa, Stamina Tanpa Batas) + Misi Poin
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local Konfig = require(ReplicatedStorage:WaitForChild("KonfigurasiToko"))
local ReviveMonetisasi = require(ServerScriptService:WaitForChild("ReviveMonetisasiService"))

local folderRemotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = "HorrorRemotes"
	folderRemotes.Parent = ReplicatedStorage
end

local function pastikanRemote(kelas, nama)
	local r = folderRemotes:FindFirstChild(nama)
	if not r then
		r = Instance.new(kelas)
		r.Name = nama
		r.Parent = folderRemotes
	end
	return r
end

local remoteInfo = pastikanRemote("RemoteFunction", "TokoInfo")
local remoteBeli = pastikanRemote("RemoteEvent", "TokoBeli")
local remoteStatus = pastikanRemote("RemoteEvent", "TokoStatus")
local remoteEventInfo = pastikanRemote("RemoteFunction", "EventInfo")
local remoteEventKlaim = pastikanRemote("RemoteEvent", "EventKlaim")
local remoteEventTukar = pastikanRemote("RemoteEvent", "EventTukar")
local remoteEventUpdate = pastikanRemote("RemoteEvent", "EventUpdate")

local evProgresBindable = ServerStorage:FindFirstChild("_EventQuestProgres") or Instance.new("BindableEvent")
evProgresBindable.Name = "_EventQuestProgres"
evProgresBindable.Parent = ServerStorage

local folderPenanda = workspace:FindFirstChild("PenandaCahayaTim")
if not folderPenanda then
	folderPenanda = Instance.new("Folder")
	folderPenanda.Name = "PenandaCahayaTim"
	folderPenanda.Parent = workspace
end

local questStore = nil
pcall(function()
	questStore = DataStoreService:GetDataStore("KeretaKM20_EventPoin_v1")
end)

local simulasiStudio = {}
local cacheHarga = {}
local lastBeli = {}
local lastPakaiPenanda = {}
local dataQuestPemain = {} -- [userId] = { poin=0, progres={}, diklaim={}, warnaDimiliki={}, warnaAktif="", winTercatat=nil, waktuMasuk=0, lastSave=0, berubah=false }

-- ===================== UTILITAS LOBI =====================
local function sedangDiLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return false end
	if pemain:GetAttribute("DalamRombongan") == true then return false end
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp then return true end
	local lobi = workspace:FindFirstChild("HorrorLobby")
	local spawnLobi = lobi and lobi:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawnLobi then
		return (hrp.Position - spawnLobi.Position).Magnitude < 185
	end
	return true
end

-- ===================== SENTER DEWA (WARNA SENTER TIDAK DIUBAH) =====================
local function terapkanProp(lampu, prop)
	if not lampu or not prop then return end
	for k, v in pairs(prop) do
		pcall(function() lampu[k] = v end)
	end
end

local function tingkatkanSenter(tool)
	if not (tool and tool:IsA("Tool") and tool.Name == "Senter") then return end
	if tool:GetAttribute("SenterDewa") == true then return end
	local lensa = tool:FindFirstChild("Lensa")
	if not lensa then return end
	terapkanProp(lensa:FindFirstChild("SorotUtama"), Konfig.SENTER_DEWA.sorotUtama)
	terapkanProp(lensa:FindFirstChild("SorotLebar"), Konfig.SENTER_DEWA.sorotLebar)
	terapkanProp(lensa:FindFirstChild("CahayaDekat"), Konfig.SENTER_DEWA.cahayaDekat)
	tool:SetAttribute("SenterDewa", true)
	tool.ToolTip = "Senter Dewa"
end

local function tingkatkanSenterPemain(pemain)
	if pemain:GetAttribute(Konfig.ITEM.SenterDewa.atribut) ~= true then return end
	for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
		if wadah then
			for _, ch in ipairs(wadah:GetChildren()) do
				if ch:IsA("Tool") and ch.Name == "Senter" then
					tingkatkanSenter(ch)
				end
			end
		end
	end
end

local function pantauWadah(pemain, wadah)
	if not wadah then return end
	wadah.ChildAdded:Connect(function(ch)
		if ch:IsA("Tool") and ch.Name == "Senter" and pemain:GetAttribute(Konfig.ITEM.SenterDewa.atribut) == true then
			task.defer(tingkatkanSenter, ch)
		end
	end)
end

-- ===================== LENTERA (TUKAR TOKEN) =====================
local function cariLentera(id)
	if type(id) ~= "string" or id == "" then return nil end
	for _, it in ipairs(Konfig.TUKAR_LENTERA or {}) do
		if it.id == id then return it end
	end
	return nil
end

local function hapusToolLentera(pemain)
	for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
		if wadah then
			for _, ch in ipairs(wadah:GetChildren()) do
				if ch:IsA("Tool") and ch.Name == "Lentera" then
					ch:Destroy()
				end
			end
		end
	end
end

local function buatPartLentera(parent, nama, bentuk, ukuran, warna, mat, transp)
	local p = Instance.new("Part")
	p.Name = nama
	p.Shape = bentuk or Enum.PartType.Block
	p.Size = ukuran
	p.Color = warna
	p.Material = mat
	p.Transparency = transp or 0
	p.CastShadow = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = parent
	return p
end

local function lasLentera(p0, p1, c0)
	local w = Instance.new("Weld")
	w.Part0 = p0
	w.Part1 = p1
	w.C0 = c0
	w.Parent = p0
	return w
end

local function buatSatuToolLentera(cfg)
	local tool = Instance.new("Tool")
	tool.Name = cfg.namaTool or "Lentera"
	tool.ToolTip = cfg.nama .. " - Klik untuk menyalakan / mematikan"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.GripPos = Vector3.new(0, 0.24, 0)
	tool:SetAttribute("LenteraId", cfg.id)

	local logamGelap = cfg.warnaLogam
	local logamAksen = Color3.new(
		math.min(1, logamGelap.R * 1.32 + 0.08),
		math.min(1, logamGelap.G * 1.28 + 0.06),
		math.min(1, logamGelap.B * 1.22 + 0.04)
	)

	-- Pegangan / gagang gantung atas (semua CastShadow=false agar tidak ada bayangan laba-laba)
	local handle = buatPartLentera(tool, "Handle", Enum.PartType.Block, Vector3.new(0.28, 0.14, 0.14), logamAksen, Enum.Material.Metal, 0)
	local tiangKiri = buatPartLentera(tool, "TiangGagangKiri", Enum.PartType.Block, Vector3.new(0.06, 0.34, 0.06), logamAksen, Enum.Material.Metal, 0)
	lasLentera(handle, tiangKiri, CFrame.new(-0.14, -0.15, 0) * CFrame.Angles(0, 0, math.rad(-14)))
	local tiangKanan = buatPartLentera(tool, "TiangGagangKanan", Enum.PartType.Block, Vector3.new(0.06, 0.34, 0.06), logamAksen, Enum.Material.Metal, 0)
	lasLentera(handle, tiangKanan, CFrame.new(0.14, -0.15, 0) * CFrame.Angles(0, 0, math.rad(14)))

	-- Cerobong & kubah tutup atas bertingkat
	local cerobong = buatPartLentera(tool, "CerobongAtas", Enum.PartType.Cylinder, Vector3.new(0.20, 0.32, 0.32), logamGelap, Enum.Material.Metal, 0)
	lasLentera(handle, cerobong, CFrame.new(0, -0.26, 0) * CFrame.Angles(0, 0, math.rad(90)))
	local kubah = buatPartLentera(tool, "KubahAtas", Enum.PartType.Cylinder, Vector3.new(0.16, 0.62, 0.62), logamAksen, Enum.Material.Metal, 0)
	lasLentera(handle, kubah, CFrame.new(0, -0.40, 0) * CFrame.Angles(0, 0, math.rad(90)))
	local bibirAtas = buatPartLentera(tool, "TutupAtas", Enum.PartType.Cylinder, Vector3.new(0.10, 0.88, 0.88), logamGelap, Enum.Material.Metal, 0)
	lasLentera(handle, bibirAtas, CFrame.new(0, -0.50, 0) * CFrame.Angles(0, 0, math.rad(90)))

	-- Tabung kaca bening + 4 jeruji pelindung tipis agar isi di dalamnya terlihat jelas
	local kaca = buatPartLentera(tool, "KacaLentera", Enum.PartType.Cylinder, Vector3.new(0.88, 0.66, 0.66), cfg.warnaCahaya, Enum.Material.Glass, 0.74)
	lasLentera(handle, kaca, CFrame.new(0, -0.98, 0) * CFrame.Angles(0, 0, math.rad(90)))

	for idxJ = 0, 3 do
		local sudut = math.rad(idxJ * 90 + 45)
		local rJ = 0.36
		local jeruji = buatPartLentera(tool, "Jeruji_" .. tostring(idxJ + 1), Enum.PartType.Cylinder, Vector3.new(0.88, 0.045, 0.045), logamGelap, Enum.Material.Metal, 0)
		lasLentera(handle, jeruji, CFrame.new(math.cos(sudut) * rJ, -0.98, math.sin(sudut) * rJ) * CFrame.Angles(0, 0, math.rad(90)))
	end

	-- Tangki & alas bawah bertingkat
	local tangki = buatPartLentera(tool, "TangkiBawah", Enum.PartType.Cylinder, Vector3.new(0.22, 0.86, 0.86), logamAksen, Enum.Material.Metal, 0)
	lasLentera(handle, tangki, CFrame.new(0, -1.50, 0) * CFrame.Angles(0, 0, math.rad(90)))
	local alas = buatPartLentera(tool, "AlasBawah", Enum.PartType.Cylinder, Vector3.new(0.12, 0.96, 0.96), logamGelap, Enum.Material.Metal, 0)
	lasLentera(handle, alas, CFrame.new(0, -1.66, 0) * CFrame.Angles(0, 0, math.rad(90)))

	-- Sumber cahaya bersih (tanpa bayangan tajam / pola laba-laba)
	local sumberCahaya = buatPartLentera(tool, "SumberCahaya", Enum.PartType.Ball, Vector3.new(0.14, 0.14, 0.14), cfg.warnaCahaya, Enum.Material.Neon, 1)
	lasLentera(handle, sumberCahaya, CFrame.new(0, -0.98, 0))

	local pl = Instance.new("PointLight", sumberCahaya)
	pl.Name = "CahayaLentera"
	pl.Color = cfg.warnaCahaya
	pl.Brightness = cfg.brightness or 1.6
	pl.Range = cfg.range or 24
	pl.Shadows = false
	pl.Enabled = true

	-- Isi miniatur lucu di dalam kaca sesuai tingkatan lentera
	local partMenyala = {}
	local kunangList = {}
	local pe = nil

	if cfg.isi == "bebek" then
		-- Bebek kuning lucu di dalam lentera
		local kuning = Color3.fromRGB(255, 222, 54)
		local oranye = Color3.fromRGB(255, 134, 34)
		local hitam = Color3.fromRGB(24, 24, 28)
		local badan = buatPartLentera(tool, "BebekBadan", Enum.PartType.Ball, Vector3.new(0.32, 0.24, 0.38), kuning, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, badan, CFrame.new(0, -1.24, 0.02))
		local kepala = buatPartLentera(tool, "BebekKepala", Enum.PartType.Ball, Vector3.new(0.24, 0.24, 0.24), kuning, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, kepala, CFrame.new(0, -1.04, -0.10))
		local paruh = buatPartLentera(tool, "BebekParuh", Enum.PartType.Block, Vector3.new(0.12, 0.06, 0.12), oranye, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, paruh, CFrame.new(0, -1.06, -0.23))
		local m1 = buatPartLentera(tool, "BebekMataKiri", Enum.PartType.Ball, Vector3.new(0.045, 0.045, 0.045), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, m1, CFrame.new(-0.07, -1.01, -0.20))
		local m2 = buatPartLentera(tool, "BebekMataKanan", Enum.PartType.Ball, Vector3.new(0.045, 0.045, 0.045), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, m2, CFrame.new(0.07, -1.01, -0.20))
		local s1 = buatPartLentera(tool, "BebekSayapKiri", Enum.PartType.Ball, Vector3.new(0.08, 0.14, 0.22), Color3.fromRGB(245, 204, 38), Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, s1, CFrame.new(-0.16, -1.22, 0.03))
		local s2 = buatPartLentera(tool, "BebekSayapKanan", Enum.PartType.Ball, Vector3.new(0.08, 0.14, 0.22), Color3.fromRGB(245, 204, 38), Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, s2, CFrame.new(0.16, -1.22, 0.03))
		-- Pendaran lembut di atas bebek
		local bolaHangat = buatPartLentera(tool, "PendaranBebek", Enum.PartType.Ball, Vector3.new(0.12, 0.12, 0.12), cfg.warnaCahaya, Enum.Material.Neon, 0.35)
		lasLentera(handle, bolaHangat, CFrame.new(0, -0.74, 0))
		table.insert(partMenyala, bolaHangat)
	elseif cfg.isi == "sapi" then
		-- Sapi lucu putih-hitam di dalam lentera cahaya putih
		local putih = Color3.fromRGB(248, 248, 250)
		local hitam = Color3.fromRGB(28, 28, 32)
		local pink = Color3.fromRGB(248, 174, 186)
		local krem = Color3.fromRGB(224, 204, 166)
		local badan = buatPartLentera(tool, "SapiBadan", Enum.PartType.Block, Vector3.new(0.28, 0.24, 0.38), putih, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, badan, CFrame.new(0, -1.22, 0.04))
		local b1 = buatPartLentera(tool, "SapiBercak1", Enum.PartType.Block, Vector3.new(0.30, 0.11, 0.13), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, b1, CFrame.new(0, -1.19, 0.08))
		local b2 = buatPartLentera(tool, "SapiBercak2", Enum.PartType.Block, Vector3.new(0.14, 0.10, 0.12), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, b2, CFrame.new(-0.08, -1.26, -0.05))
		local kepala = buatPartLentera(tool, "SapiKepala", Enum.PartType.Block, Vector3.new(0.24, 0.22, 0.22), putih, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, kepala, CFrame.new(0, -1.06, -0.14))
		local moncong = buatPartLentera(tool, "SapiMoncong", Enum.PartType.Block, Vector3.new(0.20, 0.10, 0.08), pink, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, moncong, CFrame.new(0, -1.11, -0.26))
		local m1 = buatPartLentera(tool, "SapiMataKiri", Enum.PartType.Ball, Vector3.new(0.045, 0.045, 0.045), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, m1, CFrame.new(-0.06, -1.03, -0.25))
		local m2 = buatPartLentera(tool, "SapiMataKanan", Enum.PartType.Ball, Vector3.new(0.045, 0.045, 0.045), hitam, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, m2, CFrame.new(0.06, -1.03, -0.25))
		local t1 = buatPartLentera(tool, "SapiTandukKiri", Enum.PartType.Block, Vector3.new(0.045, 0.09, 0.045), krem, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, t1, CFrame.new(-0.09, -0.93, -0.14))
		local t2 = buatPartLentera(tool, "SapiTandukKanan", Enum.PartType.Block, Vector3.new(0.045, 0.09, 0.045), krem, Enum.Material.SmoothPlastic, 0)
		lasLentera(handle, t2, CFrame.new(0.09, -0.93, -0.14))
		local bolaPutih = buatPartLentera(tool, "PendaranSapi", Enum.PartType.Ball, Vector3.new(0.12, 0.12, 0.12), Color3.fromRGB(255, 255, 255), Enum.Material.Neon, 0.3)
		lasLentera(handle, bolaPutih, CFrame.new(0, -0.74, 0))
		table.insert(partMenyala, bolaPutih)
	else
		-- Kunang-kunang hijau bercahaya yang bergerak-gerak di dalam lentera
		local hijauNeon = Color3.fromRGB(116, 255, 142)
		for i = 1, 5 do
			local k = buatPartLentera(tool, "Kunang_" .. tostring(i), Enum.PartType.Ball, Vector3.new(0.085, 0.085, 0.085), hijauNeon, Enum.Material.Neon, 0)
			local w = lasLentera(handle, k, CFrame.new(0, -0.98, 0))
			table.insert(partMenyala, k)
			table.insert(kunangList, {
				weld = w,
				fasa = i * 1.25,
				kec = 2.0 + (i % 3) * 0.65,
				r = 0.12 + (i % 2) * 0.06,
				y0 = -0.98 + ((i - 3) * 0.09),
			})
		end
		pe = Instance.new("ParticleEmitter", sumberCahaya)
		pe.Name = "EfekKunangKunang"
		pe.Color = ColorSequence.new(Color3.fromRGB(130, 255, 148), Color3.fromRGB(220, 255, 175))
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.04),
			NumberSequenceKeypoint.new(0.35, 0.11),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.7, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Lifetime = NumberRange.new(0.9, 1.8)
		pe.Speed = NumberRange.new(0.5, 1.5)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Rate = 12
		pe.LightEmission = 1
		pe.Enabled = true
	end

	local klikSfx = Instance.new("Sound", handle)
	klikSfx.SoundId = "rbxasset://sounds/switch.wav"
	klikSfx.Volume = 0.4

	local nyala = true
	tool.Activated:Connect(function()
		nyala = not nyala
		pl.Enabled = nyala
		for _, pm in ipairs(partMenyala) do
			if pm and pm.Parent then
				pm.Material = nyala and Enum.Material.Neon or Enum.Material.SmoothPlastic
				pm.Transparency = nyala and (cfg.isi == "kunang" and 0 or 0.35) or 0.8
			end
		end
		if pe then pe.Enabled = nyala end
		klikSfx:Play()
	end)

	-- Animasi gerak kunang-kunang di dalam tabung kaca (tunggu hingga tool masuk Backpack/Character)
	if #kunangList > 0 then
		task.defer(function()
			local tunggu = 0
			while tool.Parent == nil and tunggu < 2 do
				task.wait(0.05)
				tunggu += 0.05
			end
			local t = 0
			while tool.Parent ~= nil do
				task.wait(0.05)
				t += 0.05
				if nyala then
					for _, kf in ipairs(kunangList) do
						if kf.weld and kf.weld.Parent then
							local a = t * kf.kec + kf.fasa
							local x = math.cos(a) * kf.r
							local z = math.sin(a * 1.3) * kf.r
							local y = kf.y0 + math.sin(a * 1.7) * 0.11
							kf.weld.C0 = CFrame.new(x, y, z)
						end
					end
				end
			end
		end)
	end

	return tool
end

local function sinkronToolLentera(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	local d = dataQuestPemain[pemain.UserId]
	if not d or type(d.lenteraDimiliki) ~= "table" then return end
	local bp = pemain:FindFirstChildOfClass("Backpack")
	if not bp then return end

	-- Bersihkan tool "Lentera" lama dari versi sebelumnya agar tidak dobel
	for _, wadah in ipairs({ bp, pemain.Character }) do
		if wadah then
			for _, ch in ipairs(wadah:GetChildren()) do
				if ch:IsA("Tool") and ch.Name == "Lentera" then
					ch:Destroy()
				end
			end
		end
	end

	-- Berikan SEMUA lentera yang sudah dimiliki pemain sekaligus (yang lama tetap ada di inventory!)
	for _, cfg in ipairs(Konfig.TUKAR_LENTERA or {}) do
		if d.lenteraDimiliki[cfg.id] == true then
			local namaTool = cfg.namaTool or "Lentera"
			local sudahAda = (bp:FindFirstChild(namaTool) ~= nil) or (pemain.Character and pemain.Character:FindFirstChild(namaTool) ~= nil)
			if not sudahAda then
				local toolBaru = buatSatuToolLentera(cfg)
				toolBaru.Parent = bp
			end
		end
	end
end

-- ===================== PENANDA CAHAYA (1x PAKAI) =====================
local function pasangPenandaDiLantai(pemain)
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { kar, folderPenanda }
	local res = workspace:Raycast(hrp.Position + Vector3.new(0, 1, 0), Vector3.new(0, -14, 0), rayParams)
	local posLantai = res and res.Position or (hrp.Position - Vector3.new(0, 2.8, 0))
	local arah = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if arah.Magnitude < 0.05 then arah = Vector3.new(0, 0, -1) else arah = arah.Unit end
	local posPasang = posLantai + arah * 1.4 + Vector3.new(0, 0.16, 0)

	local m = Instance.new("Model")
	m.Name = "PenandaCahaya_" .. pemain.Name
	m:SetAttribute("PemilikUserId", pemain.UserId)

	local tabung = Instance.new("Part")
	tabung.Name = "TabungCahaya"
	tabung.Shape = Enum.PartType.Cylinder
	tabung.Size = Vector3.new(1.5, 0.24, 0.24)
	tabung.Material = Enum.Material.Neon
	tabung.Color = Color3.fromRGB(255, 206, 54)
	tabung.Anchored = true
	tabung.CanCollide = false
	tabung.CastShadow = false
	tabung.CFrame = CFrame.lookAt(posPasang, posPasang + arah) * CFrame.Angles(0, math.rad(math.random(15, 75)), 0)
	tabung.Parent = m
	m.PrimaryPart = tabung

	for _, side in ipairs({ -0.82, 0.82 }) do
		local tutup = Instance.new("Part")
		tutup.Name = "TutupOranye"
		tutup.Shape = Enum.PartType.Cylinder
		tutup.Size = Vector3.new(0.22, 0.28, 0.28)
		tutup.Material = Enum.Material.SmoothPlastic
		tutup.Color = Color3.fromRGB(232, 102, 22)
		tutup.Anchored = true
		tutup.CanCollide = false
		tutup.CFrame = tabung.CFrame * CFrame.new(side, 0, 0)
		tutup.Parent = m
	end

	local lampu = Instance.new("PointLight", tabung)
	lampu.Color = Color3.fromRGB(255, 204, 72)
	lampu.Brightness = 2.6
	lampu.Range = 26
	lampu.Shadows = false

	local bb = Instance.new("BillboardGui", tabung)
	bb.Name = "IkonJalurTim"
	bb.Size = UDim2.fromOffset(22, 22)
	bb.StudsOffset = Vector3.new(0, 0.9, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 95
	local titik = Instance.new("Frame", bb)
	titik.AnchorPoint = Vector2.new(0.5, 0.5)
	titik.Position = UDim2.fromScale(0.5, 0.5)
	titik.Size = UDim2.fromOffset(10, 10)
	titik.BackgroundColor3 = Color3.fromRGB(255, 214, 72)
	titik.BorderSizePixel = 0
	Instance.new("UICorner", titik).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke", titik)
	st.Color = Color3.fromRGB(255, 138, 28)
	st.Thickness = 2

	local sfx = Instance.new("Sound", tabung)
	sfx.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
	sfx.PlaybackSpeed = 1.85
	sfx.Volume = 0.65
	sfx:Play()

	m.Parent = folderPenanda
	Debris:AddItem(m, 1800)
	return true
end

local function cariToolPenanda(pemain)
	for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
		if wadah then
			local t = wadah:FindFirstChild("PenandaCahaya")
			if t and t:IsA("Tool") then return t end
		end
	end
	return nil
end

local function sinkronToolPenanda(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	local stok = tonumber(pemain:GetAttribute("StokPenandaCahaya")) or 0
	local tool = cariToolPenanda(pemain)
	if stok <= 0 then
		if tool then tool:Destroy() end
		return
	end
	if not tool then
		tool = Instance.new("Tool")
		tool.Name = "PenandaCahaya"
		tool.CanBeDropped = false
		tool.RequiresHandle = true

		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Shape = Enum.PartType.Cylinder
		handle.Size = Vector3.new(1.15, 0.2, 0.2)
		handle.Material = Enum.Material.Neon
		handle.Color = Color3.fromRGB(255, 206, 54)
		handle.CanCollide = false
		handle.Parent = tool

		local pl = Instance.new("PointLight", handle)
		pl.Color = Color3.fromRGB(255, 204, 72)
		pl.Brightness = 1.4
		pl.Range = 12

		tool.Activated:Connect(function()
			local now = os.clock()
			if lastPakaiPenanda[pemain.UserId] and now - lastPakaiPenanda[pemain.UserId] < 0.7 then return end
			lastPakaiPenanda[pemain.UserId] = now
			local s = tonumber(pemain:GetAttribute("StokPenandaCahaya")) or 0
			if s <= 0 then
				tool:Destroy()
				return
			end
			if sedangDiLobi(pemain) then
				remoteStatus:FireClient(pemain, { jenis = "info", key = "PenandaCahaya", teks = "Gunakan Penanda Cahaya saat bermain (bukan di lobi)." })
				return
			end
			if pasangPenandaDiLantai(pemain) then
				pemain:SetAttribute("StokPenandaCahaya", math.max(0, s - 1))
				sinkronToolPenanda(pemain)
			end
		end)

		local bp = pemain:FindFirstChildOfClass("Backpack")
		if bp then tool.Parent = bp end
	end
	tool.ToolTip = string.format("Penanda Cahaya (x%d) - Klik untuk pasang di lantai", stok)
end

local function berikanPenandaCahaya(pemain, jumlah)
	if not pemain or pemain.Parent ~= Players then return false end
	local tambah = math.max(1, tonumber(jumlah) or 1)
	local stok = (tonumber(pemain:GetAttribute("StokPenandaCahaya")) or 0) + tambah
	pemain:SetAttribute("StokPenandaCahaya", stok)
	sinkronToolPenanda(pemain)
	remoteStatus:FireClient(pemain, { jenis = "info", key = "PenandaCahaya", teks = "Penanda Cahaya +" .. tostring(tambah) .. " masuk tas! (Stok: x" .. tostring(stok) .. ")" })
	return true
end

ReviveMonetisasi.daftarHandlerProduk(function(productId)
	local id = tonumber(Konfig.ITEM.PenandaCahaya.id) or 0
	return id > 0 and productId == id
end, function(pemain)
	return berikanPenandaCahaya(pemain, 1)
end)

-- ===================== MISI & POIN =====================
local function cariQuest(id)
	local daftar = Konfig.QUEST_MISI or Konfig.EVENT_QUEST or {}
	for _, q in ipairs(daftar) do
		if q.id == id then return q end
	end
	return nil
end

local function pastikanDataQuest(pemain)
	local d = dataQuestPemain[pemain.UserId]
	if not d then
		d = { poin = 0, progres = {}, diklaim = {}, lenteraDimiliki = {}, lenteraAktif = "", winTercatat = nil, waktuMasuk = os.clock(), lastSave = 0, berubah = false }
		dataQuestPemain[pemain.UserId] = d
	end
	d.lenteraDimiliki = d.lenteraDimiliki or {}
	d.lenteraAktif = d.lenteraAktif or ""
	return d
end

local function bentukPayloadEvent(pemain)
	local d = pastikanDataQuest(pemain)
	local daftar = {}
	local siapKlaim = 0
	for _, q in ipairs(Konfig.EVENT_QUEST) do
		local prog = math.clamp(tonumber(d.progres[q.id]) or 0, 0, q.target)
		local diklaim = (not q.berulang) and (d.diklaim[q.id] == true)
		local selesai = prog >= q.target
		if selesai and not diklaim then siapKlaim += 1 end
		table.insert(daftar, {
			id = q.id,
			progres = prog,
			target = q.target,
			selesai = selesai,
			diklaim = diklaim,
		})
	end
	local lenteraMap = {}
	for _, it in ipairs(Konfig.TUKAR_LENTERA or {}) do
		lenteraMap[it.id] = d.lenteraDimiliki[it.id] == true
	end
	return {
		poin = tonumber(d.poin) or 0,
		quest = daftar,
		siapKlaim = siapKlaim,
		lenteraDimiliki = lenteraMap,
		lenteraAktif = d.lenteraAktif or "",
	}
end

local function kirimUpdateEvent(pemain, pesan)
	if not pemain or pemain.Parent ~= Players then return end
	local d = pastikanDataQuest(pemain)
	pemain:SetAttribute("PoinEvent", tonumber(d.poin) or 0)
	pemain:SetAttribute("LenteraAktif", d.lenteraAktif or "")
	local payload = bentukPayloadEvent(pemain)
	if pesan then payload.teks = pesan end
	remoteEventUpdate:FireClient(pemain, payload)
end

local simpanDataQuest

local function setProgresQuest(pemain, questId, nilaiBaru, tambahMode, autoHadiah)
	local q = cariQuest(questId)
	if not q or not pemain or pemain.Parent ~= Players then return end
	local d = pastikanDataQuest(pemain)
	if (not q.berulang) and d.diklaim[questId] then
		d.progres[questId] = q.target
		return
	end
	local lama = tonumber(d.progres[questId]) or 0
	local target = tambahMode and (lama + (tonumber(nilaiBaru) or 1)) or math.max(lama, tonumber(nilaiBaru) or 0)
	local akhir = math.clamp(target, 0, q.target)
	if akhir ~= lama then
		d.progres[questId] = akhir
		d.berubah = true
		-- Otomatis tambah poin setiap kali misi selesai saat bermain
		if autoHadiah and akhir >= q.target then
			local hadiah = tonumber(q.hadiahPoin) or 0
			if q.berulang then
				d.progres[questId] = 0
			else
				d.diklaim[questId] = true
			end
			d.poin = (tonumber(d.poin) or 0) + hadiah
			kirimUpdateEvent(pemain, "+" .. tostring(hadiah) .. " Token! Misi \"" .. q.judul .. "\" selesai.")
			task.spawn(simpanDataQuest, pemain, false)
		else
			kirimUpdateEvent(pemain)
		end
	end
end

simpanDataQuest = function(pemain, paksa)
	local d = dataQuestPemain[pemain.UserId]
	if not d or not d.berubah or not questStore or pemain.UserId <= 0 then return end
	local now = os.clock()
	local selisih = now - (d.lastSave or 0)
	if (not paksa) and selisih < 6 then
		-- Jadwalkan flush otomatis agar progres/pencapaian tidak pernah tertinggal
		if not d.flushTerjadwal then
			d.flushTerjadwal = true
			task.delay(math.max(0.5, 6.2 - selisih), function()
				local cur = dataQuestPemain[pemain.UserId]
				if cur then
					cur.flushTerjadwal = false
					if cur.berubah then
						simpanDataQuest(pemain, false)
					end
				end
			end)
		end
		return
	end
	d.lastSave = now
	d.berubah = false
	local payloadSimpan = {
		poin = tonumber(d.poin) or 0,
		progres = d.progres,
		diklaim = d.diklaim,
		lenteraDimiliki = d.lenteraDimiliki,
		lenteraAktif = d.lenteraAktif or "",
		winTercatat = d.winTercatat,
	}
	local maksCoba = paksa and 3 or 1
	for percobaan = 1, maksCoba do
		local ok = pcall(function()
			questStore:SetAsync("ep_" .. tostring(pemain.UserId), payloadSimpan)
		end)
		if ok then return end
		if percobaan < maksCoba then task.wait(0.8) end
	end
	d.berubah = true
end

local function muatDataQuest(pemain)
	local d = pastikanDataQuest(pemain)
	if questStore and pemain.UserId > 0 then
		for percobaan = 1, 3 do
			local ok, saved = pcall(function()
				return questStore:GetAsync("ep_" .. tostring(pemain.UserId))
			end)
			if ok then
				if type(saved) == "table" then
					d.poin = tonumber(saved.poin) or 0
					if type(saved.progres) == "table" then d.progres = saved.progres end
					if type(saved.diklaim) == "table" then d.diklaim = saved.diklaim end
					if type(saved.lenteraDimiliki) == "table" then d.lenteraDimiliki = saved.lenteraDimiliki end
					if type(saved.lenteraAktif) == "string" then d.lenteraAktif = saved.lenteraAktif end
					if saved.winTercatat ~= nil then d.winTercatat = tonumber(saved.winTercatat) end
				end
				break
			end
			if percobaan < 3 then task.wait(0.8) end
		end
	end
	if d.lenteraAktif ~= "" and not d.lenteraDimiliki[d.lenteraAktif] then
		d.lenteraAktif = ""
	end
	-- Jika sudah pernah klaim lentera tetapi lenteraAktif kosong, otomatis aktifkan lentera terbaik yang dimiliki
	if d.lenteraAktif == "" then
		local daftarL = Konfig.TUKAR_LENTERA or {}
		for i = #daftarL, 1, -1 do
			if d.lenteraDimiliki[daftarL[i].id] then
				d.lenteraAktif = daftarL[i].id
				break
			end
		end
	end
	pemain:SetAttribute("PoinEvent", tonumber(d.poin) or 0)
	pemain:SetAttribute("LenteraAktif", d.lenteraAktif)
	task.defer(sinkronToolLentera, pemain)

	local function sinkronWin(awal)
		local w = tonumber(pemain:GetAttribute("JumlahMenang")) or 0
		local sudahLamaMasuk = (os.clock() - (d.waktuMasuk or 0)) > 5
		if (not awal) and sudahLamaMasuk and d.winTercatat ~= nil and w > d.winTercatat then
			local delta = w - d.winTercatat
			d.poin = (tonumber(d.poin) or 0) + delta * (Konfig.POIN_PER_MENANG or 40)
			d.berubah = true
		end
		if w > (d.winTercatat or -1) then
			d.winTercatat = w
		end
		if w > 0 then
			setProgresQuest(pemain, "tamat_pertama", w, false, (not awal) and sudahLamaMasuk)
		end
		kirimUpdateEvent(pemain)
		if d.berubah then task.spawn(simpanDataQuest, pemain, false) end
	end
	pemain:GetAttributeChangedSignal("JumlahMenang"):Connect(function() sinkronWin(false) end)
	task.delay(0.8, function() sinkronWin(true) end)
	sinkronWin(true)
end

local function klaimQuest(pemain, questId)
	local q = cariQuest(questId)
	if not q or not pemain or pemain.Parent ~= Players then return false end
	local d = pastikanDataQuest(pemain)
	local prog = tonumber(d.progres[questId]) or 0
	if prog < q.target then
		kirimUpdateEvent(pemain, "Misi \"" .. q.judul .. "\" belum selesai.")
		return false
	end
	if (not q.berulang) and d.diklaim[questId] then
		kirimUpdateEvent(pemain, "Token misi \"" .. q.judul .. "\" sudah diklaim.")
		return false
	end
	if q.berulang then
		d.progres[questId] = 0
	else
		d.diklaim[questId] = true
	end
	local hadiah = tonumber(q.hadiahPoin) or 0
	d.poin = (tonumber(d.poin) or 0) + hadiah
	d.berubah = true
	kirimUpdateEvent(pemain, "+" .. tostring(hadiah) .. " Token ditambahkan.")
	task.spawn(simpanDataQuest, pemain, false)
	return true
end

local function tukarAtauPakaiLentera(pemain, lenteraId)
	if not pemain or pemain.Parent ~= Players then return false end
	local d = pastikanDataQuest(pemain)
	if lenteraId == "" then
		d.lenteraAktif = ""
		d.berubah = true
		kirimUpdateEvent(pemain, "Lentera disimpan.")
		sinkronToolLentera(pemain)
		task.spawn(simpanDataQuest, pemain, false)
		return true
	end
	local cfg = cariLentera(lenteraId)
	if not cfg then return false end

	if d.lenteraDimiliki[lenteraId] then
		kirimUpdateEvent(pemain, cfg.nama .. " sudah diklaim di inventory.")
		sinkronToolLentera(pemain)
		return true
	end

	local harga = tonumber(cfg.hargaToken) or 0
	if (tonumber(d.poin) or 0) < harga then
		kirimUpdateEvent(pemain, "Token belum cukup (butuh " .. tostring(harga) .. " Token).")
		return false
	end
	d.poin = (tonumber(d.poin) or 0) - harga
	d.lenteraDimiliki[lenteraId] = true
	d.lenteraAktif = lenteraId
	d.berubah = true
	kirimUpdateEvent(pemain, cfg.nama .. " berhasil diklaim & masuk inventory.")
	sinkronToolLentera(pemain)
	task.spawn(simpanDataQuest, pemain, true)
	return true
end

remoteEventInfo.OnServerInvoke = function(pemain)
	return bentukPayloadEvent(pemain)
end

remoteEventKlaim.OnServerEvent:Connect(function(pemain, questId)
	if type(questId) ~= "string" then return end
	klaimQuest(pemain, questId)
end)

remoteEventTukar.OnServerEvent:Connect(function(pemain, lenteraId)
	if type(lenteraId) ~= "string" then return end
	tukarAtauPakaiLentera(pemain, lenteraId)
end)


evProgresBindable.Event:Connect(function(pemain, jenis, jumlah)
	if not pemain or pemain.Parent ~= Players then return end
	if jenis == "generator" then
		setProgresQuest(pemain, "perbaiki_generator", jumlah or 1, true, true)
	elseif jenis == "pemancar" then
		setProgresQuest(pemain, "pemancar_pulih", jumlah or 1, true, true)
	elseif jenis == "tamat" then
		setProgresQuest(pemain, "tamat_pertama", jumlah or 1, true, true)
	elseif jenis == "tamat_mabar" then
		setProgresQuest(pemain, "tamat_mabar", jumlah or 1, true, true)
	end
end)

-- ===================== KEPEMILIKAN GAME PASS =====================
local function cekPunya(pemain, key)
	local item = Konfig.ITEM[key]
	if not item or item.jenis ~= "GamePass" then return false end
	if RunService:IsStudio() and simulasiStudio[pemain.UserId] and simulasiStudio[pemain.UserId][key] then
		return true
	end
	local id = tonumber(item.id) or 0
	if id <= 0 then return false end
	for _ = 1, 3 do
		local ok, punya = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, pemain.UserId, id)
		if ok then return punya == true end
		task.wait(1)
	end
	return false
end

local function setKepemilikan(pemain, key, punya)
	local item = Konfig.ITEM[key]
	if not item or item.jenis ~= "GamePass" or pemain.Parent ~= Players then return end
	local sebelumnya = pemain:GetAttribute(item.atribut) == true
	pemain:SetAttribute(item.atribut, punya == true)
	if key == "SenterDewa" and punya then
		tingkatkanSenterPemain(pemain)
	end
	if sebelumnya ~= (punya == true) then
		remoteStatus:FireClient(pemain, { jenis = "kepemilikan", key = key, dimiliki = punya == true })
	end
end

local function verifikasiSemua(pemain)
	for _, key in ipairs(Konfig.URUTAN) do
		local item = Konfig.ITEM[key]
		if item and item.jenis == "GamePass" then
			local punya = cekPunya(pemain, key)
			if pemain.Parent ~= Players then return end
			setKepemilikan(pemain, key, punya)
		end
	end
end

local function ambilHarga(item)
	local id = tonumber(item.id) or 0
	if id <= 0 then return nil, false end
	local cacheKey = item.jenis .. "_" .. tostring(id)
	local c = cacheHarga[cacheKey]
	if c and (os.clock() - c.waktu) < 300 then return c.harga, c.dijual end
	local infoType = (item.jenis == "Product") and Enum.InfoType.Product or Enum.InfoType.GamePass
	local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, id, infoType)
	if ok and type(info) == "table" then
		local harga = tonumber(info.PriceInRobux)
		local dijual = (item.jenis == "Product") and (harga ~= nil) or (info.IsForSale == true and harga ~= nil)
		cacheHarga[cacheKey] = { harga = harga, dijual = dijual, waktu = os.clock() }
		return harga, dijual
	end
	return nil, false
end

remoteInfo.OnServerInvoke = function(pemain)
	local hasil = {}
	for _, key in ipairs(Konfig.URUTAN) do
		local item = Konfig.ITEM[key]
		local id = tonumber(item.id) or 0
		local harga, dijual = ambilHarga(item)
		hasil[key] = {
			jenis = item.jenis,
			idTersedia = id > 0,
			hargaRoblox = harga,
			dijual = dijual,
			dimiliki = (item.jenis == "GamePass") and (pemain:GetAttribute(item.atribut) == true) or false,
			stok = (item.jenis == "Product") and (tonumber(pemain:GetAttribute(item.atribut)) or 0) or nil,
		}
	end
	return hasil
end

remoteBeli.OnServerEvent:Connect(function(pemain, key)
	if type(key) ~= "string" then return end
	local item = Konfig.ITEM[key]
	if not item then return end
	local now = os.clock()
	if lastBeli[pemain.UserId] and now - lastBeli[pemain.UserId] < 1.0 then return end
	lastBeli[pemain.UserId] = now
	if item.jenis == "GamePass" and pemain:GetAttribute(item.atribut) == true then
		remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = "Kamu sudah memiliki " .. item.nama .. "." })
		return
	end
	local id = tonumber(item.id) or 0
	if id <= 0 then
		remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = item.nama .. " belum tersedia." })
		return
	end
	local ok, err
	if item.jenis == "Product" then
		ok, err = pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, pemain, id)
	else
		ok, err = pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, pemain, id)
	end
	if not ok then
		warn("[TokoGamePass] Prompt pembelian gagal:", err)
		remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = "Gagal membuka pembelian. Coba lagi." })
	end
end)

local function tanganiHasilPembelian(pemain, key, dibeli)
	local item = Konfig.ITEM[key]
	if not item or not pemain or pemain.Parent ~= Players then return end
	if item.jenis == "Product" then
		if dibeli then
			berikanPenandaCahaya(pemain, 1)
		else
			remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = "Pembelian dibatalkan." })
		end
		return
	end
	if dibeli then
		local punya = cekPunya(pemain, key)
		setKepemilikan(pemain, key, punya or dibeli == true)
		remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = item.nama .. " aktif! Terima kasih." })
	else
		remoteStatus:FireClient(pemain, { jenis = "info", key = key, teks = "Pembelian dibatalkan." })
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(pemain, passId, dibeli)
	if not pemain or pemain.Parent ~= Players then return end
	for _, key in ipairs(Konfig.URUTAN) do
		local item = Konfig.ITEM[key]
		if item.jenis == "GamePass" and (tonumber(item.id) or 0) == passId and passId > 0 then
			tanganiHasilPembelian(pemain, key, dibeli == true)
		end
	end
end)

MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, dibeli)
	if dibeli then return end
	local pemain = Players:GetPlayerByUserId(userId)
	if not pemain then return end
	local id = tonumber(Konfig.ITEM.PenandaCahaya.id) or 0
	if id > 0 and productId == id then
		remoteStatus:FireClient(pemain, { jenis = "info", key = "PenandaCahaya", teks = "Pembelian dibatalkan." })
	end
end)

-- ===================== PEMAIN =====================
local function hubungkan(pemain)
	pemain:SetAttribute(Konfig.ITEM.PenandaCahaya.atribut, 0)
	pemain:SetAttribute(Konfig.ITEM.SenterDewa.atribut, false)
	pemain:SetAttribute(Konfig.ITEM.StaminaTanpaBatas.atribut, false)
	pemain:SetAttribute("PoinEvent", 0)
	pemain:SetAttribute("LenteraAktif", "")

	local bp = pemain:FindFirstChildOfClass("Backpack")
	if bp then pantauWadah(pemain, bp) end
	pemain.ChildAdded:Connect(function(ch)
		if ch:IsA("Backpack") then
			pantauWadah(pemain, ch)
			task.defer(sinkronToolPenanda, pemain)
			task.defer(sinkronToolLentera, pemain)
		end
	end)
	if pemain.Character then pantauWadah(pemain, pemain.Character) end
	pemain.CharacterAdded:Connect(function(kar)
		pantauWadah(pemain, kar)
		task.defer(tingkatkanSenterPemain, pemain)
		task.defer(sinkronToolPenanda, pemain)
		task.defer(sinkronToolLentera, pemain)
	end)
	pemain:GetAttributeChangedSignal("DalamRombongan"):Connect(function()
		task.delay(0.35, sinkronToolLentera, pemain)
	end)

	task.spawn(verifikasiSemua, pemain)
	task.spawn(muatDataQuest, pemain)
end

for _, p in ipairs(Players:GetPlayers()) do hubungkan(p) end
Players.PlayerAdded:Connect(hubungkan)
Players.PlayerRemoving:Connect(function(p)
	simpanDataQuest(p, true)
	dataQuestPemain[p.UserId] = nil
	simulasiStudio[p.UserId] = nil
	lastBeli[p.UserId] = nil
	lastPakaiPenanda[p.UserId] = nil
end)
game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		simpanDataQuest(p, true)
	end
end)

-- ===================== PROMPT LOKET LOBI =====================
task.spawn(function()
	local lobi = workspace:WaitForChild("HorrorLobby", 30)
	local hall = lobi and lobi:WaitForChild("HallTiket", 30)
	local meja = hall and hall:FindFirstChild("LoketMeja")
	if meja and meja:IsA("BasePart") and not meja:FindFirstChild("PromptBukaToko") then
		local pr = Instance.new("ProximityPrompt")
		pr.Name = "PromptBukaToko"
		pr.ActionText = "Buka Toko"
		pr.ObjectText = "Loket Stasiun"
		pr.KeyboardKeyCode = Enum.KeyCode.E
		pr.HoldDuration = 0
		pr.MaxActivationDistance = 9
		pr.RequiresLineOfSight = false
		pr.Parent = meja
	end
end)

-- ===================== SIMULASI STUDIO (tanpa Robux) =====================
if RunService:IsStudio() then
	local bf = ServerStorage:FindFirstChild("_TokoStudioSim") or Instance.new("BindableFunction")
	bf.Name = "_TokoStudioSim"
	bf.Parent = ServerStorage
	bf.OnInvoke = function(aksi, pemain, key, nilai)
		if aksi == "set" then
			local item = Konfig.ITEM[key]
			if not pemain or not item then return false end
			if item.jenis == "Product" then
				pemain:SetAttribute(item.atribut, math.max(0, tonumber(nilai) or 0))
				sinkronToolPenanda(pemain)
				return pemain:GetAttribute(item.atribut)
			end
			simulasiStudio[pemain.UserId] = simulasiStudio[pemain.UserId] or {}
			simulasiStudio[pemain.UserId][key] = nilai == true or nil
			setKepemilikan(pemain, key, cekPunya(pemain, key))
			return pemain:GetAttribute(item.atribut)
		elseif aksi == "beli" then
			local item = Konfig.ITEM[key]
			if not pemain or not item then return false end
			if item.jenis == "GamePass" and nilai then
				simulasiStudio[pemain.UserId] = simulasiStudio[pemain.UserId] or {}
				simulasiStudio[pemain.UserId][key] = true
			end
			tanganiHasilPembelian(pemain, key, nilai == true)
			return pemain:GetAttribute(item.atribut)
		elseif aksi == "set_poin" then
			local d = pastikanDataQuest(pemain)
			d.poin = math.max(0, tonumber(key) or 0)
			kirimUpdateEvent(pemain)
			return d.poin
		elseif aksi == "quest_progres" then
			setProgresQuest(pemain, key, nilai, false)
			return bentukPayloadEvent(pemain)
		elseif aksi == "quest_klaim" then
			return klaimQuest(pemain, key)
		elseif aksi == "tukar" then
			return tukarAtauPakaiLentera(pemain, key)
		elseif aksi == "verifikasi" then
			if pemain then verifikasiSemua(pemain) end
			return true
		end
		return nil
	end
end

print(string.format("[TokoGamePass] Toko & Misi siap (PenandaCahaya=%d, SenterDewa=%d, StaminaTanpaBatas=%d)",
	Konfig.ITEM.PenandaCahaya.id, Konfig.ITEM.SenterDewa.id, Konfig.ITEM.StaminaTanpaBatas.id))

