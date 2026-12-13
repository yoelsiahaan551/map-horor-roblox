local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local ChatSesiService = require(ServerScriptService:WaitForChild("ChatSesiService"))
local HutanTerrainService = require(ServerScriptService:WaitForChild("HutanTerrainService"))

local folderRemotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = "HorrorRemotes"
	folderRemotes.Parent = ReplicatedStorage
end

local remoteAdmin = folderRemotes:FindFirstChild("AdminTeleport")
if not remoteAdmin then
	remoteAdmin = Instance.new("RemoteEvent")
	remoteAdmin.Name = "AdminTeleport"
	remoteAdmin.Parent = folderRemotes
end

local remotePukulPisau = folderRemotes:FindFirstChild("PukulPisauPanjang")
if not remotePukulPisau then
	remotePukulPisau = Instance.new("RemoteEvent")
	remotePukulPisau.Name = "PukulPisauPanjang"
	remotePukulPisau.Parent = folderRemotes
end

local DEVELOPER_USER_ID = 4757974363

local function adalahAdmin(pemain)
	if not pemain then return false end
	if pemain.UserId == DEVELOPER_USER_ID then return true end
	if game.CreatorId > 0 and pemain.UserId == game.CreatorId then return true end
	return false
end

local function adalahDeveloperPedang(pemain)
	return pemain ~= nil and pemain.Parent == Players and pemain.UserId == DEVELOPER_USER_ID
end

local function pasangEfekKepalaAdmin(pemain, karakter)
	if not adalahAdmin(pemain) or not karakter then return end
	local head = karakter:WaitForChild("Head", 5)
	if not head then return end

	local oldTag = head:FindFirstChild("TagKepalaAdmin")
	if oldTag then oldTag:Destroy() end
	local oldFx = head:FindFirstChild("EfekAdminPelangi")
	if oldFx then oldFx:Destroy() end

	-- Badge "DEVELOPER" premium: kapsul kaca gelap + bingkai kilau emas-sian + bayangan 3D + animasi mengambang halus
	local bb = Instance.new("BillboardGui")
	bb.Name = "TagKepalaAdmin"
	bb.Adornee = head
	bb.Size = UDim2.fromScale(4.6, 0.88)
	bb.StudsOffset = Vector3.zero
	bb.StudsOffsetWorldSpace = Vector3.new(0, 2.72, 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 120
	bb.Parent = head

	local warnaKilau = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 72, 92)),   -- Merah terang
		ColorSequenceKeypoint.new(0.18, Color3.fromRGB(255, 174, 52)),  -- Oranye emas
		ColorSequenceKeypoint.new(0.36, Color3.fromRGB(255, 240, 74)),  -- Kuning cerah
		ColorSequenceKeypoint.new(0.54, Color3.fromRGB(82, 242, 138)),  -- Hijau neon lembut
		ColorSequenceKeypoint.new(0.72, Color3.fromRGB(76, 206, 255)),  -- Biru sian
		ColorSequenceKeypoint.new(0.88, Color3.fromRGB(192, 114, 255)), -- Ungu neon
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 72, 92)),   -- Kembali merah (loop mulus)
	})

	local warnaBingkai = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 72, 92)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 232, 74)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(82, 242, 138)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(76, 206, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(192, 114, 255)),
	})

	-- Wadah transparan (tanpa card/kotak) agar teks + ornamen melayang bersih
	local wadah = Instance.new("Frame", bb)
	wadah.Name = "WadahBadgeDev"
	wadah.AnchorPoint = Vector2.new(0.5, 0.5)
	wadah.Position = UDim2.fromScale(0.5, 0.5)
	wadah.Size = UDim2.fromScale(0.92, 0.88)
	wadah.BackgroundTransparency = 1
	wadah.BorderSizePixel = 0

	-- Ornamen berlian emas-sian (UI Frame 45 derajat) di kiri & kanan teks
	local function buatBerlian(nama, posX)
		local dm = Instance.new("Frame", wadah)
		dm.Name = nama
		dm.AnchorPoint = Vector2.new(0.5, 0.5)
		dm.Position = UDim2.fromScale(posX, 0.44)
		dm.Size = UDim2.fromScale(0.048, 0.24)
		dm.Rotation = 45
		dm.BackgroundColor3 = Color3.fromRGB(255, 220, 110)
		dm.BorderSizePixel = 0
		dm.ZIndex = 3
		local st = Instance.new("UIStroke", dm)
		st.Color = Color3.fromRGB(16, 20, 32)
		st.Thickness = 1.4
		st.Transparency = 0.1
		return dm
	end
	local berlianKiri = buatBerlian("BerlianKiri", 0.045)
	local berlianKanan = buatBerlian("BerlianKanan", 0.955)

	-- Garis aksen cahaya tipis di bawah teks
	local garisAksen = Instance.new("Frame", wadah)
	garisAksen.Name = "GarisAksen"
	garisAksen.AnchorPoint = Vector2.new(0.5, 1)
	garisAksen.Position = UDim2.fromScale(0.5, 0.96)
	garisAksen.Size = UDim2.fromScale(0.66, 0.075)
	garisAksen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	garisAksen.BackgroundTransparency = 0.12
	garisAksen.BorderSizePixel = 0
	Instance.new("UICorner", garisAksen).CornerRadius = UDim.new(1, 0)
	local gradGaris = Instance.new("UIGradient", garisAksen)
	gradGaris.Color = warnaBingkai
	gradGaris.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0),
		NumberSequenceKeypoint.new(0.8, 0),
		NumberSequenceKeypoint.new(1, 1),
	})

	local teksTagSekarang = tostring(pemain:GetAttribute("TeksTagAdmin") or "DEVELOPER")
	if teksTagSekarang == "" then teksTagSekarang = "DEVELOPER" end

	-- Bayangan teks 3D di belakang
	local lblBayang = Instance.new("TextLabel", wadah)
	lblBayang.Name = "BayanganTeks"
	lblBayang.Size = UDim2.fromScale(0.78, 0.78)
	lblBayang.Position = UDim2.fromScale(0.11, 0.08)
	lblBayang.BackgroundTransparency = 1
	lblBayang.Font = Enum.Font.GothamBlack
	lblBayang.TextScaled = true
	lblBayang.Text = teksTagSekarang
	lblBayang.TextColor3 = Color3.fromRGB(4, 6, 12)
	lblBayang.TextTransparency = 0.18
	lblBayang.ZIndex = 1

	-- Teks utama berkilau emas-putih-sian
	local lbl = Instance.new("TextLabel", wadah)
	lbl.Name = "TeksAdmin"
	lbl.Size = UDim2.fromScale(0.78, 0.78)
	lbl.Position = UDim2.fromScale(0.11, 0.04)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = teksTagSekarang
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextStrokeTransparency = 1
	lbl.ZIndex = 2

	local strokeTeks = Instance.new("UIStroke", lbl)
	strokeTeks.Color = Color3.fromRGB(8, 10, 18)
	strokeTeks.Thickness = 2.0
	strokeTeks.Transparency = 0.08

	local gradTeks = Instance.new("UIGradient", lbl)
	gradTeks.Color = warnaKilau
	gradTeks.Rotation = 10

	-- Partikel kilau emas-sian halus di sekitar kepala developer
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "EfekAdminPelangi"
	pe.Color = warnaKilau
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.18),
		NumberSequenceKeypoint.new(0.5, 0.11),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.Lifetime = NumberRange.new(0.7, 1.3)
	pe.Rate = 14
	pe.Speed = NumberRange.new(0.9, 2.0)
	pe.SpreadAngle = Vector2.new(60, 60)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.LightEmission = 1
	pe.Parent = head

	-- Animasi kilau mengalir + bingkai berputar + efek mengambang halus
	task.spawn(function()
		local t = 0
		local phase = -1
		while bb.Parent and lbl.Parent do
			t += 0.04
			phase += 0.04
			if phase > 1 then phase = -1 end
			gradTeks.Offset = Vector2.new(phase, 0)
			gradGaris.Offset = Vector2.new(phase * 0.6, 0)
			local warnaBerlian = Color3.fromHSV((t * 0.22) % 1, 0.78, 1)
			berlianKiri.BackgroundColor3 = warnaBerlian
			berlianKanan.BackgroundColor3 = Color3.fromHSV((t * 0.22 + 0.5) % 1, 0.78, 1)
			bb.StudsOffsetWorldSpace = Vector3.new(0, 2.72 + math.sin(t * 2.4) * 0.05, 0)
			task.wait(0.04)
		end
	end)
end

local function berikanPisauPanjangAdmin(pemain)
	if not adalahAdmin(pemain) or not pemain or pemain.Parent ~= Players then return end
	local bp = pemain:FindFirstChildOfClass("Backpack") or pemain:WaitForChild("Backpack", 5)
	local kar = pemain.Character
	if (bp and bp:FindFirstChild("PisauPanjang")) or (kar and kar:FindFirstChild("PisauPanjang")) then
		return
	end
	if not bp then return end

	local tool = Instance.new("Tool")
	tool.Name = "PisauPanjang"
	tool.ToolTip = "Pisau Panjang Khusus Developer — Klik untuk mengayun"
	tool.CanBeDropped = false
	tool.RequiresHandle = true

	local gripNormal = CFrame.new(0, -0.35, 0) * CFrame.Angles(0, 0, 0)
	local gripAyun = CFrame.new(0, -0.35, -0.25) * CFrame.Angles(math.rad(-78), math.rad(18), math.rad(-22))
	tool.Grip = gripNormal
	tool:SetAttribute("GripNormal", gripNormal)
	tool:SetAttribute("GripAyun", gripAyun)

	-- Gagang kulit gelap
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.22, 1.05, 0.28)
	handle.Color = Color3.fromRGB(32, 22, 18)
	handle.Material = Enum.Material.Fabric
	handle.CanCollide = false
	handle.Massless = true
	handle.CastShadow = false
	handle.Parent = tool

	local function tambahBagian(nama, sz, cfOff, warna, mat, shape)
		local pt = Instance.new("Part")
		pt.Name = nama
		pt.Size = sz
		pt.Color = warna
		pt.Material = mat or Enum.Material.Metal
		pt.CanCollide = false
		pt.Massless = true
		pt.CastShadow = false
		if shape then pt.Shape = shape end
		pt.Parent = tool
		local w = Instance.new("Weld")
		w.Part0 = handle
		w.Part1 = pt
		w.C0 = cfOff
		w.Parent = pt
		return pt
	end

	-- Pangkal besi (pommel) & pelindung tangan (crossguard)
	tambahBagian("PangkalBesi", Vector3.new(0.28, 0.16, 0.34), CFrame.new(0, -0.58, 0), Color3.fromRGB(64, 68, 76), Enum.Material.Metal)
	tambahBagian("PelindungTangan", Vector3.new(0.32, 0.14, 0.88), CFrame.new(0, 0.56, 0), Color3.fromRGB(54, 58, 66), Enum.Material.Metal)

	-- Bilah baja gelap panjang (~2.5 stud) + sisi tajam perak mengilap + ujung runcing
	tambahBagian("PunggungBilah", Vector3.new(0.08, 2.35, 0.24), CFrame.new(0, 1.78, 0.06), Color3.fromRGB(48, 52, 60), Enum.Material.Metal)
	local bilahTajam = tambahBagian("SisiTajam", Vector3.new(0.04, 2.40, 0.16), CFrame.new(0, 1.80, -0.10), Color3.fromRGB(218, 224, 234), Enum.Material.Metal)
	bilahTajam.Reflectance = 0.35

	-- Ujung runcing (WedgePart)
	local ujung = Instance.new("WedgePart")
	ujung.Name = "UjungBilah"
	ujung.Size = Vector3.new(0.06, 0.62, 0.36)
	ujung.Color = Color3.fromRGB(205, 212, 224)
	ujung.Material = Enum.Material.Metal
	ujung.Reflectance = 0.32
	ujung.CanCollide = false
	ujung.Massless = true
	ujung.CastShadow = false
	ujung.Parent = tool
	local wUjung = Instance.new("Weld")
	wUjung.Part0 = handle
	wUjung.Part1 = ujung
	wUjung.C0 = CFrame.new(0, 3.26, 0.0) * CFrame.Angles(0, math.rad(180), 0)
	wUjung.Parent = ujung

	-- Jejak tebasan (Trail) perak-merah tua saat diayunkan
	local attPangkal = Instance.new("Attachment", bilahTajam)
	attPangkal.Position = Vector3.new(0, -1.0, -0.08)
	local attUjung = Instance.new("Attachment", ujung)
	attUjung.Position = Vector3.new(0, 0.30, -0.12)
	local trail = Instance.new("Trail")
	trail.Name = "JejakTebasan"
	trail.Attachment0 = attPangkal
	trail.Attachment1 = attUjung
	trail.Lifetime = 0.22
	trail.MinLength = 0.05
	trail.LightEmission = 0.45
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 240, 250)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(190, 34, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 10, 12)),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Enabled = false
	trail.Parent = handle

	local sndAyun = Instance.new("Sound")
	sndAyun.Name = "SuaraAyunPisau"
	sndAyun.SoundId = "rbxasset://sounds/swordslash.wav"
	sndAyun.Volume = 0.72
	sndAyun.PlaybackSpeed = 0.92
	sndAyun.Parent = handle

	local Debris = game:GetService("Debris")

	local function mainkanAyunanPisau(toolRef)
		if not toolRef or not toolRef.Parent then return end
		local now = os.clock()
		local lastAyun = tonumber(toolRef:GetAttribute("_LastAyunAt")) or 0
		if (now - lastAyun) < 0.30 then return end
		toolRef:SetAttribute("_LastAyunAt", now)
		local tr = toolRef:FindFirstChild("Handle") and toolRef.Handle:FindFirstChild("JejakTebasan")
		local sn = toolRef:FindFirstChild("Handle") and toolRef.Handle:FindFirstChild("SuaraAyunPisau")
		if tr then tr.Enabled = true end
		if sn then
			sn.TimePosition = 0
			sn.PlaybackSpeed = 0.88 + math.random() * 0.16
			sn:Play()
		end
		local slashVal = Instance.new("StringValue")
		slashVal.Name = "toolanim"
		slashVal.Value = "Slash"
		slashVal.Parent = toolRef
		Debris:AddItem(slashVal, 0.25)

		toolRef.Grip = gripAyun
		task.delay(0.18, function()
			if toolRef and toolRef.Parent then
				toolRef.Grip = gripNormal
			end
		end)
		task.delay(0.28, function()
			if tr and tr.Parent then
				tr.Enabled = false
			end
		end)
	end

	tool.Activated:Connect(function()
		mainkanAyunanPisau(tool)
	end)

	tool.Parent = bp
end

-- ===== EFEK PUKULAN & DORONGAN (~5 METER = ~17 STUD) KHUSUS DEVELOPER yoelaseli (4757974363) =====
local JANGKAUAN_PUKULAN_STUD = 11.0
local MIN_DOT_ARAH_PUKUL = 0.45
local KECEPATAN_DORONG_STUD = 47.0
local DURASI_DORONG_DETIK = 0.22
local COOLDOWN_PUKUL_DETIK = 0.40
local lastPukulServerAt = {}

local function terapkanDoronganServer(targetHrp, arahDatar)
	if not targetHrp or not targetHrp.Parent then return end
	local att = targetHrp:FindFirstChild("_AttDorongPisau")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "_AttDorongPisau"
		att.Parent = targetHrp
	end
	local oldLv = targetHrp:FindFirstChild("_DorongPisauLV")
	if oldLv then oldLv:Destroy() end

	local lv = Instance.new("LinearVelocity")
	lv.Name = "_DorongPisauLV"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = 35000
	lv.VectorVelocity = arahDatar * KECEPATAN_DORONG_STUD + Vector3.new(0, 12, 0)
	lv.Parent = targetHrp

	task.delay(DURASI_DORONG_DETIK, function()
		if lv and lv.Parent then lv:Destroy() end
		if att and att.Parent then att:Destroy() end
	end)
end

local function targetDalamSesiYangSama(penyerang, target)
	if not penyerang or not target or penyerang == target then return false end
	if penyerang.Parent ~= Players or target.Parent ~= Players then return false end

	local sesiA = ChatSesiService.ambilSesiChat(penyerang)
	local sesiB = ChatSesiService.ambilSesiChat(target)
	if sesiA == "LOBBY" or sesiB == "LOBBY" then
		return sesiA == "LOBBY"
			and sesiB == "LOBBY"
			and penyerang:GetAttribute("DalamRombongan") ~= true
			and target:GetAttribute("DalamRombongan") ~= true
			and penyerang:GetAttribute("ModePantauAdmin") ~= true
			and target:GetAttribute("ModePantauAdmin") ~= true
	end

	if type(sesiA) == "string" and sesiA ~= "" and sesiA == sesiB then
		return true
	end
	local PosKM20StoryService = require(ServerScriptService:WaitForChild("PosKM20StoryService"))
	if PosKM20StoryService.dalamSesiSama and PosKM20StoryService.dalamSesiSama(penyerang, target) then
		return true
	end
	return false
end

local function jalurPukulanBersih(karPenyerang, hrpPenyerang, karTarget, hrpTarget)
	local asal = hrpPenyerang.Position + Vector3.new(0, 1.0, 0)
	local tujuan = hrpTarget.Position + Vector3.new(0, 0.8, 0)
	local delta = tujuan - asal
	if delta.Magnitude < 0.05 then return true end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.IgnoreWater = true
	rp.RespectCanCollide = true
	rp.FilterDescendantsInstances = { karPenyerang, karTarget }
	local hit = workspace:Raycast(asal, delta, rp)
	return hit == nil
end

local function prosesPukulanPisau(pemain, arahAim)
	if not adalahDeveloperPedang(pemain) then return false, "bukan_developer" end
	local now = os.clock()
	if lastPukulServerAt[pemain.UserId] and (now - lastPukulServerAt[pemain.UserId]) < COOLDOWN_PUKUL_DETIK then
		return false, "cooldown"
	end

	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local pisau = kar and kar:FindFirstChild("PisauPanjang")
	if not (kar and hum and hum.Health > 0 and hrp and pisau and pisau:IsA("Tool")) then
		return false, "pedang_tidak_dipegang"
	end

	lastPukulServerAt[pemain.UserId] = now

	-- Tetap putar animasi ayunan pedang meski klik meleset (dengan debounce tunggal per klik)
	local nowAyun = os.clock()
	local lastAyun = tonumber(pisau:GetAttribute("_LastAyunAt")) or 0
	if (nowAyun - lastAyun) >= 0.30 then
		pisau:SetAttribute("_LastAyunAt", nowAyun)
		local tr = pisau:FindFirstChild("Handle") and pisau.Handle:FindFirstChild("JejakTebasan")
		local sn = pisau:FindFirstChild("Handle") and pisau.Handle:FindFirstChild("SuaraAyunPisau")
		local gripNormal = pisau:GetAttribute("GripNormal") or CFrame.new(0, -0.35, 0)
		local gripAyun = pisau:GetAttribute("GripAyun") or (CFrame.new(0, -0.35, -0.25) * CFrame.Angles(math.rad(-78), math.rad(18), math.rad(-22)))
		if tr then tr.Enabled = true end
		if sn then
			sn.TimePosition = 0
			sn.PlaybackSpeed = 0.88 + math.random() * 0.16
			sn:Play()
		end
		local slashVal = Instance.new("StringValue")
		slashVal.Name = "toolanim"
		slashVal.Value = "Slash"
		slashVal.Parent = pisau
		game:GetService("Debris"):AddItem(slashVal, 0.25)
		pisau.Grip = gripAyun
		task.delay(0.18, function()
			if pisau and pisau.Parent then pisau.Grip = gripNormal end
		end)
		task.delay(0.28, function()
			if tr and tr.Parent then tr.Enabled = false end
		end)
	end

	local arahValid = hrp.CFrame.LookVector
	if typeof(arahAim) == "Vector3" and arahAim.Magnitude > 0.05 and arahAim.X == arahAim.X then
		local unitAim = arahAim.Unit
		-- Pastikan arah input tidak jauh berlawanan dari hadap karakter kecuali kamera orang ketiga memutar wajar
		arahValid = unitAim
	end
	local arahDatarAim = Vector3.new(arahValid.X, 0, arahValid.Z)
	if arahDatarAim.Magnitude < 0.05 then
		arahDatarAim = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	end
	arahDatarAim = (arahDatarAim.Magnitude > 0.05) and arahDatarAim.Unit or Vector3.new(0, 0, -1)

	-- Pilih tepat SATU target terbaik dalam jangkauan, arah bidikan, sesi yang sama, & jalur pukulan bersih
	local targetTerbaik = nil
	local skorTerbaik = -1
	for _, kandidat in ipairs(Players:GetPlayers()) do
		if targetDalamSesiYangSama(pemain, kandidat) then
			local karT = kandidat.Character
			local humT = karT and karT:FindFirstChildOfClass("Humanoid")
			local hrpT = karT and karT:FindFirstChild("HumanoidRootPart")
			if karT and humT and humT.Health > 0 and hrpT and not humT.SeatPart then
				local delta = hrpT.Position - hrp.Position
				local jarak = delta.Magnitude
				if jarak <= JANGKAUAN_PUKULAN_STUD and math.abs(delta.Y) <= 7.0 then
					local deltaDatar = Vector3.new(delta.X, 0, delta.Z)
					local arahKeTarget = (deltaDatar.Magnitude > 0.05) and deltaDatar.Unit or arahDatarAim
					local dot = arahKeTarget:Dot(arahDatarAim)
					if dot >= MIN_DOT_ARAH_PUKUL and jalurPukulanBersih(kar, hrp, karT, hrpT) then
						local skor = dot * 10 - jarak * 0.15
						if skor > skorTerbaik then
							skorTerbaik = skor
							targetTerbaik = {
								pemain = kandidat,
								hrp = hrpT,
								arah = arahKeTarget,
							}
						end
					end
				end
			end
		end
	end

	if not targetTerbaik then
		return false, "meleset"
	end

	local arahDorong = targetTerbaik.arah
	local okOwner, owner = pcall(function()
		return targetTerbaik.hrp:GetNetworkOwner()
	end)
	if okOwner and owner == targetTerbaik.pemain then
		remotePukulPisau:FireClient(targetTerbaik.pemain, "terpental", {
			arah = arahDorong,
			kecepatan = KECEPATAN_DORONG_STUD,
			durasi = DURASI_DORONG_DETIK,
		})
	else
		terapkanDoronganServer(targetTerbaik.hrp, arahDorong)
	end

	local sndHit = Instance.new("Sound")
	sndHit.SoundId = "rbxasset://sounds/hit.wav"
	sndHit.Volume = 0.75
	sndHit.PlaybackSpeed = 0.95
	sndHit.Parent = targetTerbaik.hrp
	sndHit:Play()
	game:GetService("Debris"):AddItem(sndHit, 1.0)

	return true, targetTerbaik.pemain.Name
end

remotePukulPisau.OnServerEvent:Connect(function(pemain, arahAim)
	prosesPukulanPisau(pemain, arahAim)
end)

local connHilangAvaKar = {}

local function terapkanSembunyiObjekAva(inst, aktif)
	if not inst then return end
	if inst:IsA("BasePart") then
		if aktif then
			if inst:GetAttribute("_OrigTranspAdmin") == nil then
				inst:SetAttribute("_OrigTranspAdmin", inst.Transparency)
				inst:SetAttribute("_OrigShadowAdmin", inst.CastShadow)
			end
			inst.Transparency = 1
			inst.CastShadow = false
		else
			local origT = inst:GetAttribute("_OrigTranspAdmin")
			local origS = inst:GetAttribute("_OrigShadowAdmin")
			if origT ~= nil then
				inst.Transparency = origT
				inst:SetAttribute("_OrigTranspAdmin", nil)
			end
			if origS ~= nil then
				inst.CastShadow = origS
				inst:SetAttribute("_OrigShadowAdmin", nil)
			end
		end
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		if aktif then
			if inst:GetAttribute("_OrigTranspAdmin") == nil then
				inst:SetAttribute("_OrigTranspAdmin", inst.Transparency)
			end
			inst.Transparency = 1
		else
			local origT = inst:GetAttribute("_OrigTranspAdmin")
			if origT ~= nil then
				inst.Transparency = origT
				inst:SetAttribute("_OrigTranspAdmin", nil)
			end
		end
	elseif (inst:IsA("BillboardGui") and inst.Name == "TagKepalaAdmin")
		or (inst:IsA("ParticleEmitter") and inst.Name == "EfekAdminPelangi")
		or inst:IsA("Highlight") then
		if aktif then
			if inst:GetAttribute("_OrigEnabledAdmin") == nil then
				inst:SetAttribute("_OrigEnabledAdmin", inst.Enabled)
			end
			inst.Enabled = false
		else
			local origE = inst:GetAttribute("_OrigEnabledAdmin")
			if origE ~= nil then
				inst.Enabled = origE
				inst:SetAttribute("_OrigEnabledAdmin", nil)
			end
		end
	end
end

local function terapkanHilangAvaAdmin(pemain, aktif)
	if not adalahAdmin(pemain) then return end
	local on = (aktif == true)
	pemain:SetAttribute("AdminTakTerlihat", on)

	if connHilangAvaKar[pemain.UserId] then
		connHilangAvaKar[pemain.UserId]:Disconnect()
		connHilangAvaKar[pemain.UserId] = nil
	end

	local kar = pemain.Character
	if not kar then return end

	local hum = kar:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = on and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
	end

	for _, desc in ipairs(kar:GetDescendants()) do
		terapkanSembunyiObjekAva(desc, on)
	end
	if not on then
		local bp = pemain:FindFirstChildOfClass("Backpack")
		if bp then
			for _, desc in ipairs(bp:GetDescendants()) do
				terapkanSembunyiObjekAva(desc, false)
			end
		end
	end

	if on then
		connHilangAvaKar[pemain.UserId] = kar.DescendantAdded:Connect(function(desc)
			if pemain:GetAttribute("AdminTakTerlihat") == true then
				terapkanSembunyiObjekAva(desc, true)
			end
		end)
	end
end

Players.PlayerRemoving:Connect(function(pemain)
	if connHilangAvaKar[pemain.UserId] then
		connHilangAvaKar[pemain.UserId]:Disconnect()
		connHilangAvaKar[pemain.UserId] = nil
	end
end)

local function hubungkanAdmin(pemain)
	if not adalahAdmin(pemain) then return end
	if pemain.Character then
		task.spawn(function()
			pasangEfekKepalaAdmin(pemain, pemain.Character)
			if pemain:GetAttribute("AdminTakTerlihat") == true then
				terapkanHilangAvaAdmin(pemain, true)
			end
		end)
	end
	task.spawn(berikanPisauPanjangAdmin, pemain)
	pemain.CharacterAdded:Connect(function(kar)
		pasangEfekKepalaAdmin(pemain, kar)
		if pemain:GetAttribute("AdminTakTerlihat") == true then
			task.delay(0.15, function()
				if pemain.Character == kar and pemain:GetAttribute("AdminTakTerlihat") == true then
					terapkanHilangAvaAdmin(pemain, true)
				end
			end)
		end
		task.delay(0.2, function()
			berikanPisauPanjangAdmin(pemain)
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	hubungkanAdmin(p)
end
Players.PlayerAdded:Connect(hubungkanAdmin)

local function cariAtauBuatHutanAdmin(pemain, paksaResetBersih)
	local namaPreview = "AdminPreview_" .. tostring(pemain.UserId)
	local previewLama = workspace:FindFirstChild(namaPreview)
	if paksaResetBersih and previewLama then
		if _G._AdminSesiCerita then
			_G._AdminSesiCerita[previewLama] = nil
		end
		previewLama:Destroy()
		previewLama = nil
	end

	-- Cari klon HutanAwal terdekat / milik sesi aktif terlebih dahulu
	if not paksaResetBersih then
		local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
		local terbaik = nil
		local jarakTerbaik = 1e9
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == "HutanAwal" and d:IsA("Model") and d:FindFirstChild("PosPenjaga") then
				local posP = d.PosPenjaga:FindFirstChild("Lantai")
				if posP then
					local j = hrp and (posP.Position - hrp.Position).Magnitude or 0
					if j < jarakTerbaik then
						jarakTerbaik = j
						terbaik = d
					end
				end
			end
		end
		if terbaik then
			return terbaik, terbaik.Parent
		end
	else
		-- Jika admin sedang berada di sesi rombongan resmi (bukan AdminPreview), gunakan sesi tersebut
		for _, d in ipairs(workspace:GetChildren()) do
			if d:IsA("Model") and d.Name ~= namaPreview and d:FindFirstChild("HutanAwal") then
				local PosKM20StoryService = require(ServerScriptService:WaitForChild("PosKM20StoryService"))
				if PosKM20StoryService.ambilSesiDariPaket and PosKM20StoryService.ambilSesiDariPaket(d) then
					local s = PosKM20StoryService.ambilSesiDariPaket(d)
					if s and s.daftarPemain and table.find(s.daftarPemain, pemain) then
						return d.HutanAwal, d
					end
				end
			end
		end
	end

	-- Buat klon uji bersih di slot X = 4200
	local tpl = ServerStorage:FindFirstChild("StasiunTerakhir") and ServerStorage.StasiunTerakhir:FindFirstChild("KeretaTemplate")
	if not tpl then return nil, nil end

	local klon = tpl:Clone()
	klon.Name = namaPreview
	local pusatX = 4200
	for _, d in ipairs(klon:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CFrame = d.CFrame + Vector3.new(pusatX, 0, 0)
		end
	end
	local pemAdmin = klon:FindFirstChild("Pemandangan")
	if pemAdmin then pemAdmin:Destroy() end
	klon.Parent = workspace

	-- Bentuk Terrain hutan + sungai utuh sekali saja di X = 4200 agar lompat antar-Bab berikutnya instan (<0.05s)
	local terrain = workspace.Terrain
	pcall(function()
		if not _G._TerrainAdmin4200Siap then
			_G._TerrainAdmin4200Siap = true
			HutanTerrainService.bangunTerrainHutan(terrain, pusatX, klon:FindFirstChild("HutanAwal"))
		end

		-- Ratakan seluruh pohon, semak, & batu ke permukaan Terrain nyata agar 0% ada yang melayang (tunggu 1 frame agar voxel Terrain siap di-raycast!)
		task.spawn(function()
			task.wait(0.2)
			if not (klon and klon.Parent) then return end
			local hutanAwal = klon.HutanAwal
			local rpGround = RaycastParams.new()
			rpGround.FilterType = Enum.RaycastFilterType.Include
			local daftarTargetGround = { terrain }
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
								local dy = math.max(-3.6, hit.Position.Y - 0.45) - botY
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

	-- Mode pantau bug: JANGAN jalankan PosKM20StoryService agar alur cerita, dialog, & putaran tidak berjalan!
	-- Hanya nyalakan lampu merah berkedip di puncak Menara Sinyal untuk pengecekan visual
	local menara = klon.HutanAwal:FindFirstChild("MenaraSinyal")
	local lm = menara and menara:FindFirstChild("LampuMerahMenara")
	if lm and lm:IsA("BasePart") then
		local plM = lm:FindFirstChild("CahayaMerahLokal")
		local bbM = lm:FindFirstChild("SuarMerahJauh")
		task.spawn(function()
			while klon.Parent and lm.Parent do
				lm.Material = Enum.Material.Neon
				lm.Color = Color3.fromRGB(255, 42, 34)
				if plM then plM.Brightness = 1.4 end
				if bbM then bbM.Enabled = true end
				task.wait(1.65)
				if not (klon.Parent and lm.Parent) then break end
				lm.Material = Enum.Material.SmoothPlastic
				lm.Color = Color3.fromRGB(72, 22, 20)
				if plM then plM.Brightness = 0 end
				if bbM then bbM.Enabled = false end
				task.wait(1.35)
			end
		end)
	end

	-- Berikan senter agar admin mudah melihat di gelap
	local okHds, hds = pcall(function() return require(ServerScriptService.HorrorDepartureService) end)
	if okHds and hds and hds.berikanSenterKePemain then
		hds.berikanSenterKePemain(pemain)
	end

	return klon.HutanAwal, klon
end

local lastAdminAt = {}

remoteAdmin.OnServerEvent:Connect(function(pemain, tujuan, nilai)
	if not adalahAdmin(pemain) then return end
	if type(tujuan) ~= "string" then return end
	local now = os.clock()
	if lastAdminAt[pemain.UserId] and (now - lastAdminAt[pemain.UserId]) < 0.35 then return end
	lastAdminAt[pemain.UserId] = now

	if tujuan == "hilang_ava" then
		terapkanHilangAvaAdmin(pemain, nilai == true)
		return
	elseif tujuan == "atur_menang" then
		local okW, WinSvc = pcall(function()
			return require(ServerScriptService:WaitForChild("KemenanganGelarService"))
		end)
		if okW and WinSvc and WinSvc.aturMenangAdmin then
			WinSvc.aturMenangAdmin(pemain, tonumber(nilai))
		end
		return
	elseif tujuan == "ganti_tag_admin" then
		local teks = tostring(nilai or "")
		teks = string.gsub(teks, "^%s+", "")
		teks = string.gsub(teks, "%s+$", "")
		if #teks > 24 then
			teks = string.sub(teks, 1, 24)
		end
		if teks == "" then
			teks = "DEVELOPER"
		end
		pemain:SetAttribute("TeksTagAdmin", teks)
		local karA = pemain.Character
		local headA = karA and karA:FindFirstChild("Head")
		local bbA = headA and headA:FindFirstChild("TagKepalaAdmin")
		local wadahA = bbA and bbA:FindFirstChild("WadahBadgeDev")
		if wadahA then
			local l1 = wadahA:FindFirstChild("TeksAdmin")
			local l2 = wadahA:FindFirstChild("BayanganTeks")
			if l1 and l1:IsA("TextLabel") then l1.Text = teks end
			if l2 and l2:IsA("TextLabel") then l2.Text = teks end
		elseif karA then
			pasangEfekKepalaAdmin(pemain, karA)
		end
		return
	end
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	if tujuan == "lobi" then
		pemain:SetAttribute("ModePantauAdmin", false)
		pemain:SetAttribute("PunyaSenter", nil)
		pemain:SetAttribute("PunyaKertasKode", nil)
		pemain:SetAttribute("SprintTakTerbatas", false)
		pemain:SetAttribute("SedangMenonton", false)
		for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
			if wadah then
				for _, t in ipairs(wadah:GetChildren()) do
					if t:IsA("Tool") and (t.Name == "Senter" or t.Name == "KertasKode" or t.Name == "KunciMenara") then
						t:Destroy()
					end
				end
			end
		end
		ChatSesiService.kembalikanKeLobi(pemain)
		local sp = workspace:FindFirstChild("SpawnLocation", true)
		local targetCF = sp and (sp.CFrame + Vector3.new(0, 4, 0)) or CFrame.new(105, 5, -35)
		hrp.Anchored = false
		if hum then hum.PlatformStand = false; hum.WalkSpeed = 16 end
		hrp.CFrame = targetCF
		return
	end

	-- Tandai sebagai mode pantau bug jika hanya teleport lokasi; untuk lompat Bab ("bab_3".."bab_12") bangun klon bersih agar 0% sisa state lama
	local adalahLompatBab = (type(tujuan) == "string" and string.sub(tujuan, 1, 4) == "bab_")
	local babNumAwal = adalahLompatBab and tonumber(string.sub(tujuan, 5)) or nil
	if adalahLompatBab and (babNumAwal == 1 or babNumAwal == 2) then
		local remCeritaLobi = ReplicatedStorage:FindFirstChild("HorrorRemotes") and ReplicatedStorage.HorrorRemotes:FindFirstChild("AksiCeritaPos")
		if remCeritaLobi then
			remCeritaLobi:FireClient(pemain, "reset_state_bab_admin", { sore = true })
		end
		pemain:SetAttribute("ModePantauAdmin", false)
		pemain:SetAttribute("DalamRombongan", nil)
		ChatSesiService.kembalikanKeLobi(pemain)
		local sp = workspace:FindFirstChild("SpawnLocation", true)
		local targetCF
		if babNumAwal == 1 then
			targetCF = (sp and sp:IsA("BasePart")) and (sp.CFrame + Vector3.new(0, 4, 0)) or CFrame.new(83.3, 5.5, 6.5)
		else
			targetCF = CFrame.lookAt(Vector3.new(118, 5.5, -32.5), Vector3.new(124, 5.5, -32.5))
		end
		pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 5) end)
		hrp.Anchored = false
		if hum then hum.PlatformStand = false; hum.WalkSpeed = 16; hum.JumpPower = 50; hum.JumpHeight = 7.2 end
		hrp.CFrame = targetCF
		return
	end

	pemain:SetAttribute("ModePantauAdmin", not adalahLompatBab)
	ChatSesiService.tetapkanSesiPemain(pemain, "ADMIN_" .. tostring(pemain.UserId))
	local hutan, paket = cariAtauBuatHutanAdmin(pemain, adalahLompatBab)
	if not hutan then return end

	hrp.Anchored = false
	if hum then hum.PlatformStand = false; hum.WalkSpeed = 16; hum.JumpPower = 50; hum.JumpHeight = 7.2 end

	local pos = hutan:FindFirstChild("PosPenjaga")
	local lantaiPos = pos and pos:FindFirstChild("Lantai")
	local pusatX = lantaiPos and (lantaiPos.Position.X - 79.6) or 0

	-- Helper: pastikan sesi cerita aktif (PosKM20StoryService + Bab9SampaiTamatService) saat admin memilih lompat Bab
	local function pastikanSesiCeritaAdmin()
		pemain:SetAttribute("ModePantauAdmin", false)
		local remoteStatus = ReplicatedStorage:FindFirstChild("HorrorRemotes") and ReplicatedStorage.HorrorRemotes:FindFirstChild("StatusKeberangkatan")
		local function kirimKeDaftar(daftar, payload)
			if not remoteStatus then return end
			for _, p in ipairs(daftar) do
				if p and p.Parent == Players then
					remoteStatus:FireClient(p, payload)
				end
			end
		end
		local PosKM20StoryService = require(ServerScriptService:WaitForChild("PosKM20StoryService"))
		local sesi = (_G._AdminSesiCerita and _G._AdminSesiCerita[paket])
			or (PosKM20StoryService.ambilSesiDariPaket and PosKM20StoryService.ambilSesiDariPaket(paket))
		if sesi then
			if PosKM20StoryService.gabungkanPemainKeSesi then
				PosKM20StoryService.gabungkanPemainKeSesi(paket, pemain)
			end
			_G._AdminSesiCerita = _G._AdminSesiCerita or {}
			_G._AdminSesiCerita[paket] = sesi
		elseif paket then
			local gerbong = paket:FindFirstChild("Gerbong") or paket:FindFirstChild("Kereta") or paket
			sesi = PosKM20StoryService.siapkanBabPos(paket, gerbong, hutan, { pemain }, kirimKeDaftar)
			_G._AdminSesiCerita = _G._AdminSesiCerita or {}
			_G._AdminSesiCerita[paket] = sesi
		end
		berikanPisauPanjangAdmin(pemain)
		local okHds, hds = pcall(function() return require(ServerScriptService.HorrorDepartureService) end)
		if okHds and hds and hds.berikanSenterKePemain then
			hds.berikanSenterKePemain(pemain, false)
		end
		pemain:SetAttribute("DalamRombongan", true)
		return sesi, kirimKeDaftar
	end

	-- Handler loncat langsung ke Bab 3 .. Bab 11 dengan penyelesaian kumulatif (Bab 1 .. N-1 otomatis tuntas 100% bebas bug!)
	if type(tujuan) == "string" and string.sub(tujuan, 1, 4) == "bab_" then
		local babNum = tonumber(string.sub(tujuan, 5))
		if not babNum then return end

		local sesi, kirimKeDaftar = pastikanSesiCeritaAdmin()
		local PosKM20StoryService = require(ServerScriptService:WaitForChild("PosKM20StoryService"))
		local okHds, hds = pcall(function() return require(ServerScriptService.HorrorDepartureService) end)
		local remCerita = ReplicatedStorage:FindFirstChild("HorrorRemotes") and ReplicatedStorage.HorrorRemotes:FindFirstChild("AksiCeritaPos")
		local menara = hutan:FindFirstChild("MenaraSinyal")
		local pintuM = menara and menara:FindFirstChild("PintuMenaraSinyal")
		local lampuTiang = hutan:FindFirstChild("LampuTiangBelokan", true)
		local gerbong = paket and paket:FindFirstChild("Gerbong")

		-- 1) Reset bersih kamera, modal UI, efek suara, stamina, & pencahayaan klien sesuai fase Bab
		pemain:SetAttribute("SprintTakTerbatas", (babNum >= 17))
		pemain:SetAttribute("SedangMenonton", false)
		if remCerita then
			remCerita:FireClient(pemain, "reset_state_bab_admin", {
				malam = (babNum >= 3 and babNum <= 6),
				sore = (babNum >= 7),
				sudahPunyaPin = (babNum >= 10),
				lampuTiang = lampuTiang,
			})
		end

		-- 2) Bersihkan item cerita lama dari inventaris sebelum mengisi item kumulatif Bab 1 .. (babNum - 1)
		if hum then hum:UnequipTools() end
		for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
			if wadah then
				for _, t in ipairs(wadah:GetChildren()) do
					if t:IsA("Tool") and (t.Name == "Senter" or t.Name == "KertasKode" or t.Name == "KunciMenara" or t.Name == "Jimat" or t.Name == "ModulRelai") then
						t:Destroy()
					end
				end
			end
		end

		local function berikanKertasKodeAsli()
			local bp = pemain:FindFirstChildOfClass("Backpack")
			local karP = pemain.Character
			if (bp and bp:FindFirstChild("KertasKode")) or (karP and karP:FindFirstChild("KertasKode")) then
				return
			end
			if PosKM20StoryService.buatToolKertasKode then
				local tool = PosKM20StoryService.buatToolKertasKode()
				tool.Parent = bp or pemain
			end
		end

		local function bukaPintuMenaraLangsung()
			if pintuM and pintuM:IsA("BasePart") then
				local cfAwalP = pintuM.CFrame
				local engselP = cfAwalP * CFrame.new(-pintuM.Size.X / 2, 0, 0)
				local cfBukaP = engselP * CFrame.Angles(0, math.rad(-102), 0) * CFrame.new(pintuM.Size.X / 2, 0, 0)
				pintuM.CanCollide = false
				pintuM.CFrame = cfBukaP
				local gagangM = menara and menara:FindFirstChild("GagangPintuMenara")
				if gagangM and gagangM:IsA("BasePart") then
					local offG = cfAwalP:ToObjectSpace(gagangM.CFrame)
					gagangM.CFrame = cfBukaP * offG
				end
			end
			local b1 = hutan:FindFirstChild("BatasPosSebelumLampu")
			if b1 then b1:Destroy() end
			local b2 = hutan:FindFirstChild("BatasAksesMenara")
			if b2 then b2:Destroy() end
		end

		local function kirimObj(teks)
			kirimKeDaftar({ pemain }, { jenis = "fase", nama = "perbarui_objektif", tujuan = teks, objektifUtama = true })
			if babNum >= 7 and remCerita then
				remCerita:FireClient(pemain, "bangun_0530_selesai", {
					lampuTiang = lampuTiang,
					posPos = pos,
				})
			elseif babNum >= 3 and babNum <= 6 then
				kirimKeDaftar({ pemain }, { jenis = "fase", nama = "masuk_hutan", durasi = 0.2 })
			end
		end

		local prKertasRak = gerbong and gerbong:FindFirstChild("PromptAmbilKertas", true)
		local prSenterRak = gerbong and gerbong:FindFirstChild("PromptAmbilSenter", true)
		local prCat = pos and pos:FindFirstChild("PromptBacaCatatan", true)
		local prTel = pos and pos:FindFirstChild("PromptGunakanTelepon", true)
		local prKunciPos = pos and pos:FindFirstChild("PromptKunciPintu", true)
		local prDipan = pos and pos:FindFirstChild("PromptDipan", true)
		local prLemPos = pos and pos:FindFirstChild("PromptCekLemari", true)
		local prBiskuit = hutan:FindFirstChild("PromptPeriksaBiskuit", true)
		local prKunciM = menara and menara:FindFirstChild("PromptAmbilKunciMenara", true)
		local prPintuM = pintuM and pintuM:FindFirstChild("PromptPintuMenara")

		-- =====================================================================
		-- PENYELESAIAN KUMULATIF BAB 1 .. (babNum - 1)
		-- =====================================================================
		if sesi and sesi.resetStatusDiPuncak then sesi.resetStatusDiPuncak(pemain) end
		if babNum >= 4 then
			-- Bab 1–3 sudah kelar: KertasKode & Senter sudah diambil, sudah turun dari gerbong, cutscene lampu turun & batas awal sudah lewat
			if okHds and hds and hds.berikanSenterKePemain then
				hds.berikanSenterKePemain(pemain, false)
			end
			-- KertasKode (kode darurat kereta) selalu tersimpan permanen di tas mulai Bab 4 ke atas
			berikanKertasKodeAsli()
			pemain:SetAttribute("PunyaKertasKode", true)
			pemain:SetAttribute("PunyaKertasKodeRombongan", true)
			pemain:SetAttribute("PunyaSenter", true)
			if prKertasRak and prKertasRak:IsA("ProximityPrompt") then prKertasRak.Enabled = false end
			if prSenterRak and prSenterRak:IsA("ProximityPrompt") then prSenterRak.Enabled = false end
			local b1 = hutan:FindFirstChild("BatasPosSebelumLampu")
			if b1 then b1:Destroy() end
			if sesi then
				sesi.punyaKertas[pemain.UserId] = true
				sesi.punyaKertasRombongan = true
				sesi.punyaSenter[pemain.UserId] = true
				sesi.cutsceneLampuTurunTerpicu = true
				sesi.sedangCutsceneLampuTurun = false
				sesi.sudahLewatLampuAwal = true
				sesi.tibaDiPosKM20 = true
			end
		end

		if babNum >= 5 then
			-- Bab 4 sudah kelar: Catatan meja sudah dibaca & telepon darurat 0417 ke Pematang Siantar sudah selesai
			if prCat and prCat:IsA("ProximityPrompt") then prCat.Enabled = true end
			if prTel and prTel:IsA("ProximityPrompt") then prTel.Enabled = false end
			if sesi then
				sesi.catatanDibaca = true
				sesi.teleponSelesai = true
				sesi.sedangPanggil = false
				sesi.teleponDipakaiOleh = nil
				sesi.basaBasiSelesai = true
			end
		end

		if babNum >= 6 then
			-- Bab 5 sudah kelar: Jumpscare Begu Ganjang di jendela & dialog Petugas di dekat lampu tiang sudah selesai
			if sesi then
				sesi.jumpscareJendelaSelesai = true; if sesi.bersihkanSosokJendelaPreload then sesi.bersihkanSosokJendelaPreload() end
				sesi.sedangJumpscareJendela = false
				sesi.siapPicuLampuSetelahJumpscare = false
				sesi.penampakanSelesai = true
				sesi.pintuTerkunci = true
				if sesi.aturBatasKeluarPos then sesi.aturBatasKeluarPos(false) end
				if sesi.gerakkanPintuPos then sesi.gerakkanPintuPos(true) end
			end
		end

		if babNum >= 7 then
			-- Bab 6 sudah kelar: Selimut berdarah di lemari bawah sudah diambil & tidur ketindihan sudah lewat -> bangun sore 17.30 dengan rel kosong
			local selLem = pos and pos:FindFirstChild("SelimutLemari", true)
			if selLem then selLem:Destroy() end
			if prLemPos and prLemPos:IsA("ProximityPrompt") then prLemPos.Enabled = false end
			if prDipan and prDipan:IsA("ProximityPrompt") then prDipan.Enabled = false end
			if paket then
				for _, namaSisa in ipairs({ "Gerbong", "Kopler", "GerbongPenumpang2", "Lokomotif", "RangkaianDepanJauh" }) do
					local sisa = paket:FindFirstChild(namaSisa)
					if sisa then sisa:Destroy() end
				end
			end
			for iT = 1, 5 do
				local tg = hutan:FindFirstChild("TanggaGangDepan" .. iT)
				if tg then tg:Destroy() end
			end
			local batasAtas = hutan:FindFirstChild("BatasAtasGerbong", true)
			if batasAtas then batasAtas:Destroy() end
			if sesi then
				sesi.selimutDiambil = true
				sesi.sedangCekLemari = false
				sesi.tidurMulai = true
				sesi.bangunSelesai = true
				sesi.pintuTerkunci = false
				if sesi.gerakkanPintuPos then sesi.gerakkanPintuPos(false) end
				sesi.gerbongHilangDisadari = true
				sesi.sadarDiLampu = true
			end
			if prKunciPos and prKunciPos:IsA("ProximityPrompt") then
				prKunciPos.ActionText = "Tutup Pintu"
				prKunciPos.Enabled = true
			end
		end

		if babNum >= 8 then
			-- Bab 7 sudah kelar: Bungkus biskuit sudah diperiksa, siluet ke pos & surat terlipat di serambi sudah dibaca, celah pagar servis terbuka
			if prBiskuit and prBiskuit:IsA("ProximityPrompt") then prBiskuit.Enabled = false end
			local b2 = hutan:FindFirstChild("BatasAksesMenara")
			if b2 then b2:Destroy() end
			if sesi then
				sesi.biskuitDiperiksa = true
				sesi.siluetPosTerpicu = true
				sesi.suratPertamaDibaca = true
				sesi.suratPertamaDitutup = true
				sesi.putaranSelesai = true
				sesi.jalurServisDitemukan = true
				sesi.monologPohonTiwas = true
				sesi.rumahSinyalTercapai = true
				if sesi.tampilkanPenandaLokasiGerbong then sesi.tampilkanPenandaLokasiGerbong(false) end
				if sesi.munculkanSuratLuarPintu then sesi.munculkanSuratLuarPintu() end
				if sesi.bukaCelahPagarServis then sesi.bukaCelahPagarServis() end
			end
		end

		if babNum >= 9 then
			-- Bab 8 sudah kelar: Kunci menara di belakang dinding sudah diambil & pintu depan Menara Sinyal sudah dibuka
			bukaPintuMenaraLangsung()
			if prKunciM and prKunciM:IsA("ProximityPrompt") then prKunciM.Enabled = false end
			if prPintuM and prPintuM:IsA("ProximityPrompt") then prPintuM.Enabled = false end
			if sesi then
				sesi.kunciMenaraDiambil = true
				sesi.pintuMenaraTerbuka = true
				sesi._monologKunciMenaraSudah = true
				sesi._sedangMonologKunci = false
				sesi._sedangProsesKunciMenara = false
				if sesi.sembunyikanVisualKunciMenara then sesi.sembunyikanVisualKunciMenara() end
				if sesi.mulaiBab9 then sesi.mulaiBab9() end
			end
		end

		if babNum >= 10 then
			-- Bab 9 sudah kelar: Lemari tinggi ruang bawah sudah dibuka, saku seragam (PIN 6204) sudah diperiksa, & pintu keypad lantai 2 sudah dibuka
			if sesi and sesi.aturBab10Admin then
				sesi.aturBab10Admin()
			end
		end

		if babNum >= 12 then
			if sesi and sesi.aturBab12Admin then
				sesi.aturBab12Admin()
			end
		elseif babNum >= 11 then
			-- Bab 10 sudah kelar: Kotak kayu lantai 2 sudah dibuka & surat penjaga (kode 6204) sudah dibaca
			if sesi and sesi.aturBab11Admin then
				sesi.aturBab11Admin()
			end
		end

		-- =====================================================================
		-- SETUP SPESIFIK BAB TARGET (babNum)
		-- =====================================================================
		if babNum == 3 then
			-- Bab 3: Gerbong berhenti di hutan (ambil kertas kode & senter di rak darurat)
			local kaca = gerbong and gerbong:FindFirstChild("DindingDepan_KacaPintu")
			if kaca and kaca:IsA("BasePart") then kaca.CanCollide = false end
			pemain:SetAttribute("PunyaKertasKode", false)
			pemain:SetAttribute("PunyaKertasKodeRombongan", false)
			pemain:SetAttribute("PunyaSenter", false)
			if sesi then
				sesi.punyaKertas[pemain.UserId] = nil
				sesi.punyaKertasRombongan = false
				sesi.punyaSenter[pemain.UserId] = nil
				sesi.cutsceneLampuTurunTerpicu = false
				sesi.tibaDiPosKM20 = false
			end
			if gerbong and not gerbong:GetAttribute("_SenterWiredAdmin") and okHds and hds and hds.siapkanInteraksiRakSenter then
				gerbong:SetAttribute("_SenterWiredAdmin", true)
				hds.siapkanInteraksiRakSenter(gerbong, { pemain })
			end
			if prSenterRak and prSenterRak:IsA("ProximityPrompt") then prSenterRak.Enabled = false end
			if prKertasRak and prKertasRak:IsA("ProximityPrompt") then prKertasRak.Enabled = true end
			local targetCF = CFrame.new(pusatX, 3.2, -10.0)
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimKeDaftar({ pemain }, {
				jenis = "fase",
				nama = "buka_pintu",
				gerbong = gerbong,
				tujuan = "Ambil kertas kode di rak darurat.",
			})
		elseif babNum == 4 then
			-- Bab 4: Tiba di Pos KM 20 (baca catatan di meja lalu gunakan telepon darurat 0417)
			if sesi then
				sesi.sudahLewatLampuAwal = true
				sesi.tibaDiPosKM20 = true
				sesi.catatanDibaca = false
				sesi.teleponSelesai = false
				sesi.sedangPanggil = false
				sesi.basaBasiSelesai = false
			end
			if prCat and prCat:IsA("ProximityPrompt") then prCat.Enabled = true end
			if prTel and prTel:IsA("ProximityPrompt") then prTel.Enabled = false end
			if prKunciPos and prKunciPos:IsA("ProximityPrompt") then prKunciPos.Enabled = false end
			if prDipan and prDipan:IsA("ProximityPrompt") then prDipan.Enabled = false end
			local targetCF = CFrame.lookAt(Vector3.new(pusatX + 75.0, 0.5, -242.0), Vector3.new(pusatX + 84.5, 0.5, -245.3))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Baca catatan di meja lalu gunakan telepon darurat.")
		elseif babNum == 5 then
			-- Bab 5: Bab 1–4 sudah kelar -> Tutup pintu pos & istirahat di dipan (jumpscare Begu Ganjang di jendela & Petugas datang)
			if sesi then
				sesi.pintuTerkunci = false
				sesi.jumpscareJendelaSelesai = false
				sesi.sedangJumpscareJendela = false
				sesi.siapPicuLampuSetelahJumpscare = false
				sesi.penampakanSelesai = false
				if sesi.gerakkanPintuPos then sesi.gerakkanPintuPos(false) end
				if sesi.aturBatasKeluarPos then sesi.aturBatasKeluarPos(true) end
			end
			if prKunciPos and prKunciPos:IsA("ProximityPrompt") then
				prKunciPos.ActionText = "Tutup Pintu"
				prKunciPos.Enabled = true
			end
			if prDipan and prDipan:IsA("ProximityPrompt") then
				prDipan.ActionText = "Istirahat"
				prDipan.Enabled = true
			end
			if prLemPos and prLemPos:IsA("ProximityPrompt") then
				prLemPos.Enabled = false
			end
			local targetCF = CFrame.lookAt(Vector3.new(pusatX + 76.0, 0.5, -236.0), Vector3.new(pusatX + 70.0, 0.5, -240.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Tutup pintu dan istirahat di dipan.")
		elseif babNum == 6 then
			-- Bab 6: Bab 1–5 sudah kelar -> Cek lemari bawah ambil selimut berdarah & tidur ketindihan
			if sesi then
				sesi.selimutDiambil = false
				sesi.sedangCekLemari = false
				sesi.tidurMulai = false
				sesi.bangunSelesai = false
			end
			if prKunciPos and prKunciPos:IsA("ProximityPrompt") then
				prKunciPos.ActionText = "Buka Pintu"
				prKunciPos.Enabled = true
			end
			if prLemPos and prLemPos:IsA("ProximityPrompt") then prLemPos.Enabled = true end
			if prDipan and prDipan:IsA("ProximityPrompt") then
				prDipan.ActionText = "Istirahat"
				prDipan.Enabled = false
			end
			local targetCF = CFrame.lookAt(Vector3.new(pusatX + 79.5, 0.5, -248.5), Vector3.new(pusatX + 85.8, 0.5, -249.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Cek lemari bawah di dalam pos untuk mengambil selimut.")
		elseif babNum == 7 then
			-- Bab 7: Bab 1–6 sudah kelar -> Sore 17.30, rel kosong, periksa bungkus biskuit -> siluet ke pos & baca surat di serambi
			if sesi then
				sesi.biskuitDiperiksa = false
				sesi.siluetPosTerpicu = false
				sesi.suratPertamaDibaca = false
				sesi.suratPertamaDitutup = false
				sesi.putaranSelesai = false
				if sesi.tampilkanPenandaLokasiGerbong then sesi.tampilkanPenandaLokasiGerbong(true) end
			end
			if prBiskuit and prBiskuit:IsA("ProximityPrompt") then prBiskuit.Enabled = true end
			local targetCF = CFrame.lookAt(Vector3.new(pusatX + 2.5, 0.5, -34.0), Vector3.new(pusatX + 2.5, 0.5, -24.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Periksa tempat gerbong berhenti.")
		elseif babNum == 8 then
			-- Bab 8: Bab 1–7 sudah kelar -> Di depan Menara Sinyal, ambil kunci di belakang dinding & buka pintu menara
			if sesi then
				sesi.kunciMenaraDiambil = false
				sesi.pintuMenaraTerbuka = false
				sesi.bab9Dimulai = false
				sesi._sedangMonologKunci = false
				sesi._sedangProsesKunciMenara = false
			end
			if prKunciM and prKunciM:IsA("ProximityPrompt") then prKunciM.Enabled = true end
			if prPintuM and prPintuM:IsA("ProximityPrompt") then prPintuM.Enabled = true end
			local targetCF = pintuM and CFrame.lookAt(pintuM.Position + Vector3.new(0, 1.5, 11.0), pintuM.Position) or CFrame.new(pusatX - 215.0, 26.2, -534.0)
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Ambil kunci di belakang dinding menara sinyal.")
		elseif babNum == 9 then
			-- Bab 9: Bab 1–8 sudah kelar -> Ruang bawah menara, buka lemari tinggi & periksa saku seragam (PIN 6204)
			local targetCF = CFrame.lookAt(Vector3.new(pusatX - 216.0, 26.2, -544.0), Vector3.new(pusatX - 219.0, 26.2, -553.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Periksa ruang bawah menara.")
		elseif babNum == 10 then
			-- Bab 10: Bab 1–9 sudah kelar -> Ruang kendali lantai 2, buka kotak kayu & baca surat penjaga (kode 6204)
			local targetCF = CFrame.lookAt(Vector3.new(pusatX - 214.5, 42.5, -544.0), Vector3.new(pusatX - 215.0, 42.5, -551.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Periksa ruang kendali lantai 2.")
		elseif babNum == 11 then
			-- Bab 11: Bab 1–10 sudah kelar -> Keluar menara, buka gembok tutup gorong-gorong dengan Kunci Ruang Bawah
			local targetCF = CFrame.lookAt(Vector3.new(pusatX - 236.0, 25.2, -538.0), Vector3.new(pusatX - 236.0, 23.0, -544.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Buka gembok tutup saluran besi di halaman samping menara dengan Kunci Ruang Bawah.")
		elseif babNum == 12 then
			-- Bab 12: Bab 1–11 sudah kelar -> Tiba di pintu masuk aula tergenang, pertemuan pertama Begu Ganjang & cari Kunci Gudang Alat
			if sesi and sesi.bersihkanTerrainRuangAula then sesi.bersihkanTerrainRuangAula() end
			if sesi and sesi.bersihkanTerrainBawahTanah then sesi.bersihkanTerrainBawahTanah() end
			if sesi and sesi.resetBeguAulaAdmin then sesi.resetBeguAulaAdmin() end
			local remCerita = folderRemotes:FindFirstChild("AksiCeritaPos")
			if remCerita then remCerita:FireClient(pemain, "kunci_sumur_tidak_bisa_naik") end
			local targetCF = CFrame.lookAt(Vector3.new(pusatX - 235.5, -16.8, -660.0), Vector3.new(pusatX - 228.5, -16.8, -710.0))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			if sesi and sesi.aktifkanAulaAwal then sesi.aktifkanAulaAwal() end
			kirimObj("Periksa setiap laci di aula untuk mencari Kunci Gudang Alat.")
		elseif babNum == 13 then
			-- Bab 13: Ruang Pengawas terbuka -> Siap ambil denah & buka pintu besi labirin
			local infoLab = sesi and sesi.siapkanBabLabirinAdmin and sesi.siapkanBabLabirinAdmin(13)
			local rp = infoLab and infoLab.rPengawas
			local meja = rp and rp:FindFirstChild("MejaPengawas")
			local targetCF = meja and CFrame.lookAt(meja.Position + Vector3.new(0, 2.5, 5.2), meja.Position)
				or CFrame.lookAt(Vector3.new(pusatX - 228.5, -16.8, -764.5), Vector3.new(pusatX - 228.5, -16.8, -770.3))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Ambil denah ruang servis di meja Ruang Pengawas atau buka pintu besi labirin.")
		elseif babNum == 14 then
			-- Bab 14: Pintu Labirin terbuka & Denah di tas -> Langsung di pintu masuk Labirin 6 Generator!
			local infoLab = sesi and sesi.siapkanBabLabirinAdmin and sesi.siapkanBabLabirinAdmin(14)
			local lab = infoLab and infoLab.labirin
			local l0 = lab and lab:FindFirstChild("Lantai_0_0", true)
			local targetCF = l0 and CFrame.lookAt(l0.Position + Vector3.new(-2.0, 3.8, 0), l0.Position + Vector3.new(12.0, 3.8, 0))
				or CFrame.lookAt(Vector3.new(pusatX - 210.0, -16.8, -763.5), Vector3.new(pusatX - 196.0, -16.8, -763.5))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Masuk ke labirin servis dan nyalakan 6 generator (0/6).")
		elseif babNum == 15 then
			-- Bab 15: 5/6 Generator sudah nyala -> Langsung depan Generator 6 terakhir untuk tes penyelesaian!
			local infoLab = sesi and sesi.siapkanBabLabirinAdmin and sesi.siapkanBabLabirinAdmin(15)
			local lab = infoLab and infoLab.labirin
			local g6 = lab and lab:FindFirstChild("Generator6")
			local b6 = g6 and (g6:FindFirstChild("BadanGenerator") or g6:FindFirstChildWhichIsA("BasePart"))
			local targetCF = b6 and CFrame.lookAt(b6.Position + Vector3.new(0, 2.0, -6.0), b6.Position)
				or CFrame.lookAt(Vector3.new(pusatX - 88.0, -16.8, -718.5), Vector3.new(pusatX - 88.0, -16.8, -712.2))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("5 dari 6 generator aktif — Perbaiki Generator 6 terakhir!")
		elseif babNum == 16 then
			-- Bab 16: Semua 6/6 Generator aktif -> Langsung di depan Bengkel B-03 untuk ambil Modul Relai!
			local infoLab = sesi and sesi.siapkanBabLabirinAdmin and sesi.siapkanBabLabirinAdmin(16)
			local lab = infoLab and infoLab.labirin
			local b03 = lab and lab:FindFirstChild("BengkelB03")
			local l11 = lab and lab:FindFirstChild("Lantai_11_3", true)
			local mejaB = b03 and b03:FindFirstChild("MejaBengkelB03")
			local targetCF = (l11 and mejaB) and CFrame.lookAt(l11.Position + Vector3.new(0, 3.8, 0), Vector3.new(mejaB.Position.X, l11.Position.Y + 3.8, mejaB.Position.Z))
				or CFrame.lookAt(Vector3.new(pusatX - 76.0, -16.8, -727.5), Vector3.new(pusatX - 64.0, -16.8, -727.5))
			pcall(function() pemain:RequestStreamAroundAsync(targetCF.Position, 3) end)
			hrp.CFrame = targetCF
			kirimObj("6/6 generator aktif! Ambil Modul Relai di Bengkel B-03.")
		elseif babNum == 17 then
			-- Bab 17: Modul Relai sudah diambil -> Langsung di Puncak Menara depan Panel Pemancar!
			if sesi and sesi.siapkanBabLabirinAdmin then sesi.siapkanBabLabirinAdmin(16) end
			if sesi then
				sesi.modulRelaiDiambil = true
				sesi.kejarPelarianSelesai = true
				sesi.tibaKembaliMenaraEvakuasi = true
				if sesi.aktifkanAksesModulRelai then sesi.aktifkanAksesModulRelai() end
				if sesi.mulaiProgresPribadiMenara then
					sesi.mulaiProgresPribadiMenara()
				elseif sesi.bukaAksesPuncakMenara then
					sesi.bukaAksesPuncakMenara()
				end
				if sesi.sinkronkanToolRombongan then sesi.sinkronkanToolRombongan() end
			end
			local refP = sesi and sesi.ambilRefPuncakDanTeleponAdmin and sesi.ambilRefPuncakDanTeleponAdmin()
			local lp = refP and refP.lantaiPuncak
			local kp = refP and refP.kabinetPemancar
			local destPos = lp and (lp.Position + Vector3.new(0, 3.2, -3.0)) or Vector3.new(pusatX - 215.0, 62.0, -549.0)
			local lookPos = kp and Vector3.new(kp.Position.X, destPos.Y, kp.Position.Z) or (destPos + Vector3.new(0, 0, 6))
			local targetCF = CFrame.lookAt(destPos, lookPos)
			pcall(function() pemain:RequestStreamAroundAsync(destPos, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Bawa modul relai ke pemancar di puncak menara.")
		elseif babNum == 18 then
			-- Bab 18 (Tamat): Pemancar puncak sudah aktif hijau -> Langsung depan Telepon Darurat Lantai 2 (0417)!
			if sesi and sesi.resetStatusDiPuncak then sesi.resetStatusDiPuncak(pemain) end
			if sesi and sesi.siapkanBabLabirinAdmin then sesi.siapkanBabLabirinAdmin(16) end
			if sesi then
				sesi.modulRelaiDiambil = true
				if sesi.aktifkanAksesModulRelai then sesi.aktifkanAksesModulRelai() end
				if sesi.siapkanPemancarAktifAdmin then sesi.siapkanPemancarAktifAdmin(pemain) end
				if sesi.sinkronkanToolRombongan then sesi.sinkronkanToolRombongan() end
			end
			local refP = sesi and sesi.ambilRefPuncakDanTeleponAdmin and sesi.ambilRefPuncakDanTeleponAdmin()
			local tel = refP and refP.bodiTelMenara
			local destPos = Vector3.new(pusatX - 211.0, 42.2, -540.5)
			local lookPos = tel and Vector3.new(tel.Position.X, destPos.Y, tel.Position.Z) or Vector3.new(pusatX - 209.4, 42.2, -536.1)
			local targetCF = CFrame.lookAt(destPos, lookPos)
			pcall(function() pemain:RequestStreamAroundAsync(destPos, 3) end)
			hrp.CFrame = targetCF
			kirimObj("Telepon kembali menggunakan telepon darurat melalui kode darurat kereta sebelumnya.")
		end
		return
	end

	if tujuan == "gerbong" then
		hrp.CFrame = CFrame.new(pusatX + 6.8, 0.5, -24.0)
	elseif tujuan == "lampu" then
		hrp.CFrame = CFrame.lookAt(Vector3.new(pusatX + 11.5, 0.5, -234.0), Vector3.new(pusatX + 11.5, 0.5, -245.0))
	elseif tujuan == "pos" then
		hrp.CFrame = CFrame.lookAt(Vector3.new(pusatX + 64.0, 0.5, -240.0), Vector3.new(pusatX + 78.0, 0.5, -240.0))
	elseif tujuan == "jembatan" then
		local jemb = hutan:FindFirstChild("JembatanKayuLembah", true)
		if jemb then
			local cf = jemb:GetBoundingBox()
			hrp.CFrame = CFrame.new(cf.Position.X, cf.Position.Y + 4.0, cf.Position.Z)
		else
			hrp.CFrame = CFrame.new(pusatX - 20.0, -9.0, -300.0)
		end
	elseif tujuan == "menara" then
		local sesi = pastikanSesiCeritaAdmin()
		if sesi then
			sesi.catatanDibaca = true
			sesi.teleponSelesai = true
			sesi.basaBasiSelesai = true
			sesi.jumpscareJendelaSelesai = true; if sesi.bersihkanSosokJendelaPreload then sesi.bersihkanSosokJendelaPreload() end
			sesi.selimutDiambil = true
			sesi.tidurMulai = true
			sesi.bangunSelesai = true
			sesi.biskuitDiperiksa = true
			sesi.suratPertamaDibaca = true
			sesi.suratPertamaDitutup = true
			sesi.penampakanSelesai = true
			sesi.putaranSelesai = true
		end
		local b1 = hutan:FindFirstChild("BatasPosSebelumLampu")
		if b1 then b1:Destroy() end
		local b2 = hutan:FindFirstChild("BatasAksesMenara")
		if b2 then b2:Destroy() end
		local menara = hutan:FindFirstChild("MenaraSinyal")
		local pintuM = menara and menara:FindFirstChild("PintuMenaraSinyal")
		local prKunciM = menara and menara:FindFirstChild("PromptAmbilKunciMenara", true)
		local prPintuM = pintuM and pintuM:FindFirstChild("PromptPintuMenara")
		if prKunciM and prKunciM:IsA("ProximityPrompt") then
			if sesi and sesi.kunciMenaraDiambil and sesi.sinkronkanPromptKunciMenara then
				sesi.sinkronkanPromptKunciMenara(pemain)
			else
				prKunciM.Enabled = true
			end
		end
		if prPintuM and prPintuM:IsA("ProximityPrompt") then
			prPintuM.Enabled = not (sesi and sesi.pintuMenaraTerbuka)
		end
		if pintuM then
			hrp.CFrame = CFrame.lookAt(pintuM.Position + Vector3.new(0, 0, 12.0), pintuM.Position)
		else
			hrp.CFrame = CFrame.new(pusatX - 76.0, 14.0, -342.0)
		end
	end
end)
