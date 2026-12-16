-- Sistem Penyesuaian Grafik Otomatis Murni dari Pengaturan Pojok Kiri Roblox (Esc -> Settings -> Graphics Quality)
-- Level 1-4: Rendah (mode HP kentang anti-lag: tanpa bayangan, tanpa PBR MaterialVariant, tanpa Atmosphere/Bloom/SunRays, beam & partikel dekorasi mati, prop mikro & vegetasi ringan disembunyikan)
-- Level 5-7: Sedang (bayangan lembut Soft, Atmosphere & PBR aktif, 50% prop mikro/vegetasi, beam & partikel seimbang)
-- Level 8-10 / Automatic: Tinggi (LightingStyle.Realistic, bayangan tajam & semua lampu aktif, seluruh prop/vegetasi, beam, partikel, Bloom, SunRays, & DoF penuh)
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

-- Folder prop dekoratif berat (hanya menyembunyikan part non-kolisi agar fisika/tabrakan 100% aman!)
local FOLDER_DEKOR_MIKRO = {
	BatuBallast = true,
	DetailBatuRel = true,
	VegetasiTepi = true,
	VegetasiLembahMenara = true,
	HutanPerluasanLuar = true,
	HutanBelakangKereta = true,
	DekorasiUsangLabirin = true,
}

local FOLDER_VEGETASI_DEKAL = {
	PohonTropis = true,
	HutanSawitTinggi = true,
	VegetasiTepi = true,
	VegetasiLembahMenara = true,
	HutanBelakangKereta = true,
	HutanPerluasanLuar = true,
}

local PART_DEKOR_KECIL = {
	KlemPipa = true,
	PercikanDarah = true,
	PuingBeton = true,
	LumutLembap = true,
	GenanganLembap = true,
	KabelUsang = true,
	RusukDinding = true,
	RusukKubah1 = true,
	RusukKubah2 = true,
}

local tingkatAktif = "Tinggi"
local versiTerapan = 0

local function simpanAttr(inst, attr, val)
	if inst:GetAttribute(attr) == nil then
		inst:SetAttribute(attr, val)
	end
	return inst:GetAttribute(attr)
end

local function deteksiTingkatDariRoblox()
	local lp = Players.LocalPlayer
	local dbg = lp and lp:GetAttribute("_DebugTingkatGrafik")
	if dbg == "Rendah" or dbg == "Sedang" or dbg == "Tinggi" then return dbg end
	local ok, q = pcall(function()
		return UserGameSettings.SavedQualityLevel
	end)
	if not ok or not q then
		return "Tinggi"
	end
	if q == Enum.SavedQualitySetting.QualityLevel1
		or q == Enum.SavedQualitySetting.QualityLevel2
		or q == Enum.SavedQualitySetting.QualityLevel3
		or q == Enum.SavedQualitySetting.QualityLevel4 then
		return "Rendah"
	elseif q == Enum.SavedQualitySetting.QualityLevel5
		or q == Enum.SavedQualitySetting.QualityLevel6
		or q == Enum.SavedQualitySetting.QualityLevel7 then
		return "Sedang"
	else
		return "Tinggi"
	end
end

local function getFolderKategori(inst)
	local p = inst.Parent
	local adalahDekorMikro = false
	local adalahVegetasi = false
	local adalahSorotBulan = false
	local adalahEntitasPenting = false

	while p and p ~= workspace do
		local n = p.Name
		if n == "BeguGanjangAula" or n == "BeguGanjangLabirin" or n == "BeguGanjang" or Players:GetPlayerFromCharacter(p) then
			adalahEntitasPenting = true
			break
		end
		if FOLDER_DEKOR_MIKRO[n] then
			adalahDekorMikro = true
		end
		if FOLDER_VEGETASI_DEKAL[n] then
			adalahVegetasi = true
		end
		if n == "SorotBulanHutan" then
			adalahSorotBulan = true
		end
		p = p.Parent
	end

	return adalahDekorMikro, adalahVegetasi, adalahSorotBulan, adalahEntitasPenting
end

local function hashTipis(inst)
	-- Pemilihan deterministik stabil berdasarkan nama/posisi agar selalu konsisten di tingkat Sedang
	local s = inst.Name
	local acc = #s
	for i = 1, math.min(#s, 8) do
		acc += string.byte(s, i)
	end
	if inst:IsA("BasePart") then
		acc += math.floor(math.abs(inst.Position.X) + math.abs(inst.Position.Z))
	end
	return (acc % 2) == 0
end

local function terapkanKeSatuObjek(obj, tingkat)
	if not (obj:IsA("BasePart") or obj:IsA("Light") or obj:IsA("Beam") or obj:IsA("ParticleEmitter") or obj:IsA("Decal") or obj:IsA("Texture")) then return end
	local adalahDekorMikro, adalahVegetasi, adalahSorotBulan, adalahEntitas = getFolderKategori(obj)

	if obj:IsA("Light") then
		local asliShadow = simpanAttr(obj, "_GrafikAsliShadows", obj.Shadows)
		local asliBright = simpanAttr(obj, "_GrafikAsliBrightness", obj.Brightness)
		local asliRange = (obj:IsA("PointLight") or obj:IsA("SpotLight")) and simpanAttr(obj, "_GrafikAsliRange", obj.Range) or nil
		local asliEnabled = simpanAttr(obj, "_GrafikAsliLightEn", obj.Enabled)

		local adalahSorotSenter = (obj.Parent and obj.Parent.Name == "SorotSenterPandang")
			or (obj.Parent and obj.Parent.Name == "Lensa" and obj.Parent.Parent and obj.Parent.Parent.Name == "Senter")
			or (obj.Parent and obj.Parent.Parent and obj.Parent.Parent.Name == "_SenterDewaSorotLokal")

		if tingkat == "Rendah" then
			obj.Shadows = false
			if asliBright > 0 then obj.Brightness = asliBright end
			if asliRange then obj.Range = asliRange end
			-- Matikan lampu sorot bulan hutan dekoratif pada grafik rendah agar pixel fill-rate HP kentang jauh lebih enteng
			if adalahSorotBulan and not adalahSorotSenter then
				obj.Enabled = false
			else
				obj.Enabled = asliEnabled
			end
		elseif tingkat == "Sedang" then
			obj.Enabled = asliEnabled
			if asliBright > 0 then obj.Brightness = asliBright end
			if asliRange then obj.Range = asliRange end
			if adalahSorotSenter then
				obj.Shadows = false
			elseif asliRange and asliRange >= 18 then
				obj.Shadows = asliShadow
			else
				obj.Shadows = false
			end
		else
			obj.Enabled = asliEnabled
			if adalahSorotSenter then
				obj.Shadows = false
				if asliBright > 0 then obj.Brightness = asliBright end
				if asliRange then obj.Range = asliRange end
			elseif obj:IsA("PointLight") or obj:IsA("SpotLight") then
				local aktif = (asliRange >= 10) or asliShadow
				obj.Shadows = aktif
				if aktif and obj.Parent and obj.Parent:IsA("BasePart") then
					obj.Parent.CastShadow = false
				end
				if asliBright > 0 then
					obj.Brightness = math.min(asliBright * 1.32, 6)
				end
				obj.Range = math.min(asliRange * 1.25, 60)
			else
				obj.Shadows = asliShadow
			end
		end

	elseif obj:IsA("BasePart") then
		local asliCast = simpanAttr(obj, "_GrafikAsliCastShadow", obj.CastShadow)
		local asliTransp = simpanAttr(obj, "_GrafikAsliTransp", obj.Transparency)
		local asliMatVar = simpanAttr(obj, "_GrafikAsliMatVar", obj.MaterialVariant)

		local adalahWadahLampu = (obj.Material == Enum.Material.Neon) or (obj:FindFirstChildWhichIsA("Light") ~= nil)
		if adalahWadahLampu or tingkat == "Rendah" then
			obj.CastShadow = false
		elseif tingkat == "Sedang" then
			obj.CastShadow = (adalahVegetasi or adalahDekorMikro) and false or asliCast
		else
			obj.CastShadow = asliCast
		end

		if not adalahEntitas then
			-- 1) Matikan PBR MaterialVariant pada grafik Rendah agar GPU HP kentang tidak berat memuat tekstur normal/roughness
			if tingkat == "Rendah" then
				if obj.MaterialVariant ~= "" then
					obj.MaterialVariant = ""
				end
			else
				if obj.MaterialVariant ~= asliMatVar then
					obj.MaterialVariant = asliMatVar
				end
			end

			-- 2) Sembunyikan prop mikro / vegetasi non-kolisi pada grafik Rendah & separuhnya pada grafik Sedang
			local adalahDaunTipis = (not obj.CanCollide) and adalahVegetasi and (not adalahDekorMikro)
			local bolehSembunyi = (not obj.CanCollide) and (asliTransp < 0.99) and (adalahDekorMikro or PART_DEKOR_KECIL[obj.Name] or adalahDaunTipis)
			if bolehSembunyi then
				if tingkat == "Rendah" then
					if adalahDaunTipis and not hashTipis(obj) then
						obj.Transparency = asliTransp
					else
						obj.Transparency = 1
					end
				elseif tingkat == "Sedang" then
					if adalahDekorMikro and hashTipis(obj) then
						obj.Transparency = 1
					else
						obj.Transparency = asliTransp
					end
				else
					obj.Transparency = asliTransp
				end
			end
		end

	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if not adalahEntitas and (adalahVegetasi or adalahDekorMikro) then
			local asliTransp = simpanAttr(obj, "_GrafikAsliTexTransp", obj.Transparency)
			if tingkat == "Rendah" then
				obj.Transparency = 1
			else
				obj.Transparency = asliTransp
			end
		end

	elseif obj:IsA("Beam") then
		local asliEn = simpanAttr(obj, "_GrafikAsliBeamEn", obj.Enabled)
		if tingkat == "Rendah" then
			obj.Enabled = false
		elseif tingkat == "Sedang" then
			obj.Enabled = (obj.Name ~= "SorotVolumetrikLampu") and asliEn or false
		else
			obj.Enabled = asliEn
		end

	elseif obj:IsA("ParticleEmitter") then
		local asliRate = simpanAttr(obj, "_GrafikAsliRate", obj.Rate)
		local asliEn = simpanAttr(obj, "_GrafikAsliEmitEn", obj.Enabled)
		-- PercikanGagal pada generator tetap aktif agar feedback gameplay tetap jelas di semua level grafik
		if obj.Name == "PercikanGagal" then
			obj.Enabled = asliEn
			obj.Rate = asliRate
		elseif tingkat == "Rendah" then
			obj.Enabled = false
		elseif tingkat == "Sedang" then
			obj.Enabled = asliEn
			obj.Rate = math.max(1, math.floor(asliRate * 0.5))
		else
			obj.Enabled = asliEn
			obj.Rate = asliRate
		end
	end
end

local function terapkanLightingDanTerrain(tingkat)
	local asliExp = simpanAttr(Lighting, "_GrafikAsliExposure", Lighting.ExposureCompensation)
	local asliFogEnd = simpanAttr(Lighting, "_GrafikAsliFogEnd", Lighting.FogEnd)
	local asliFogStart = simpanAttr(Lighting, "_GrafikAsliFogStart", Lighting.FogStart)

	if tingkat == "Rendah" then
		Lighting.GlobalShadows = false
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Soft
			Lighting.PrioritizeLightingQuality = false
		end)
		Lighting.ShadowSoftness = 0
		Lighting.ExposureCompensation = asliExp + 0.08
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		Lighting.FogStart = math.min(asliFogStart, 35)
		Lighting.FogEnd = math.min(asliFogEnd, 260)
	elseif tingkat == "Sedang" then
		Lighting.GlobalShadows = true
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Soft
			Lighting.PrioritizeLightingQuality = false
		end)
		Lighting.ShadowSoftness = 0.48
		Lighting.ExposureCompensation = asliExp + 0.08
		Lighting.EnvironmentDiffuseScale = 0.40
		Lighting.EnvironmentSpecularScale = 0.40
		Lighting.FogStart = asliFogStart
		Lighting.FogEnd = asliFogEnd
	else
		Lighting.GlobalShadows = true
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Realistic
			Lighting.PrioritizeLightingQuality = true
		end)
		Lighting.ShadowSoftness = 0.02
		Lighting.ExposureCompensation = asliExp + 0.34
		Lighting.EnvironmentDiffuseScale = 0.85
		Lighting.EnvironmentSpecularScale = 0.90
		Lighting.FogStart = asliFogStart
		Lighting.FogEnd = asliFogEnd
	end

	-- Efek pasca-proses & Atmosphere di Lighting (Atmosphere dimatikan di Rendah untuk hemat GPU HP kentang)
	for _, ef in ipairs(Lighting:GetChildren()) do
		if ef:IsA("Atmosphere") then
			local asliDens = simpanAttr(ef, "_GrafikAsliAtmDens", ef.Density)
			local asliHaze = simpanAttr(ef, "_GrafikAsliAtmHaze", ef.Haze)
			local asliGlare = simpanAttr(ef, "_GrafikAsliAtmGlare", ef.Glare)
			if tingkat == "Rendah" then
				ef.Density = 0
				ef.Haze = 0
				ef.Glare = 0
			else
				ef.Density = asliDens
				ef.Haze = asliHaze
				ef.Glare = asliGlare
			end
		elseif ef:IsA("SunRaysEffect") or ef:IsA("DepthOfFieldEffect") then
			local asliEn = simpanAttr(ef, "_GrafikAsliEnabled", ef.Enabled)
			ef.Enabled = (tingkat == "Tinggi") and asliEn or false
		elseif ef:IsA("BloomEffect") then
			local asliEn = simpanAttr(ef, "_GrafikAsliEnabled", ef.Enabled)
			local asliInt = simpanAttr(ef, "_GrafikAsliIntensity", ef.Intensity)
			if tingkat == "Rendah" then
				ef.Enabled = false
			elseif tingkat == "Sedang" then
				ef.Enabled = asliEn
				ef.Intensity = asliInt * 0.65
			else
				ef.Enabled = asliEn
				ef.Intensity = math.max(asliInt, 0.45)
			end
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		if tingkat == "Rendah" then
			terrain.WaterReflectance = 0
			terrain.WaterWaveSize = 0.02
		elseif tingkat == "Sedang" then
			terrain.WaterReflectance = 0.30
			terrain.WaterWaveSize = 0.16
		else
			terrain.WaterReflectance = 0.55
			terrain.WaterWaveSize = 0.28
		end
	end
end

local function terapkanGrafik(tingkatBaru)
	tingkatAktif = tingkatBaru
	versiTerapan += 1
	local myVer = versiTerapan

	terapkanLightingDanTerrain(tingkatBaru)

	task.spawn(function()
		local daftar = workspace:GetDescendants()
		for i, obj in ipairs(daftar) do
			if myVer ~= versiTerapan then return end
			if obj and obj.Parent then
				terapkanKeSatuObjek(obj, tingkatBaru)
			end
			if i % 1200 == 0 then
				task.wait()
			end
		end
	end)
end

local function evaluasiDanTerapkan()
	local target = deteksiTingkatDariRoblox()
	if target ~= tingkatAktif or versiTerapan == 0 then
		terapkanGrafik(target)
	end
end

pcall(function()
	UserGameSettings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(function()
		evaluasiDanTerapkan()
	end)
end)
if Players.LocalPlayer then
	Players.LocalPlayer:GetAttributeChangedSignal("_DebugTingkatGrafik"):Connect(evaluasiDanTerapkan)
end
task.spawn(function()
	while true do
		task.wait(0.4)
		evaluasiDanTerapkan()
	end
end)

local antreanBaru = {}
local sedangProsesBaru = false
workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("Light") or obj:IsA("BasePart") or obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Decal") or obj:IsA("Texture") then
		table.insert(antreanBaru, obj)
		if not sedangProsesBaru then
			sedangProsesBaru = true
			task.delay(0.25, function()
				local batch = antreanBaru
				antreanBaru = {}
				sedangProsesBaru = false
				local t = tingkatAktif
				for i, item in ipairs(batch) do
					if item and item.Parent then
						terapkanKeSatuObjek(item, t)
					end
					if i % 1200 == 0 then task.wait() end
				end
			end)
		end
	end
end)

-- Terapkan pertama kali saat pemain masuk game
evaluasiDanTerapkan()

-- Modal rekomendasi bermain saat awal pemain join map (hanya muncul sekali saat join, tidak muncul saat tamat/kembali ke lobi)
local BANNER_JOIN_ASSET_ID = "" -- Opsional: isi "rbxassetid://<ID>" jika ingin mengganti diorama 3D dengan gambar ilustrasi statis

local function buatIkonMonitor(parent)
	local wrap = Instance.new("Frame", parent)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.Position = UDim2.fromScale(0.5, 0.5)
	wrap.Size = UDim2.fromOffset(18, 16)
	wrap.BackgroundTransparency = 1

	local screen = Instance.new("Frame", wrap)
	screen.Size = UDim2.fromOffset(18, 12)
	screen.Position = UDim2.fromOffset(0, 0)
	screen.BackgroundTransparency = 1
	Instance.new("UICorner", screen).CornerRadius = UDim.new(0, 2)
	local scStroke = Instance.new("UIStroke", screen)
	scStroke.Color = Color3.fromRGB(205, 212, 226)
	scStroke.Thickness = 1.5

	local neck = Instance.new("Frame", wrap)
	neck.AnchorPoint = Vector2.new(0.5, 0)
	neck.Position = UDim2.new(0.5, 0, 0, 12)
	neck.Size = UDim2.fromOffset(2, 3)
	neck.BackgroundColor3 = Color3.fromRGB(205, 212, 226)
	neck.BorderSizePixel = 0

	local foot = Instance.new("Frame", wrap)
	foot.AnchorPoint = Vector2.new(0.5, 0)
	foot.Position = UDim2.new(0.5, 0, 0, 15)
	foot.Size = UDim2.fromOffset(10, 2)
	foot.BackgroundColor3 = Color3.fromRGB(205, 212, 226)
	foot.BorderSizePixel = 0
	Instance.new("UICorner", foot).CornerRadius = UDim.new(1, 0)
end

local function buatIkonHeadphone(parent)
	local wrap = Instance.new("Frame", parent)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.Position = UDim2.fromScale(0.5, 0.5)
	wrap.Size = UDim2.fromOffset(18, 16)
	wrap.BackgroundTransparency = 1

	local bandClip = Instance.new("Frame", wrap)
	bandClip.Size = UDim2.fromOffset(16, 10)
	bandClip.Position = UDim2.fromOffset(1, 0)
	bandClip.BackgroundTransparency = 1
	bandClip.ClipsDescendants = true

	local ring = Instance.new("Frame", bandClip)
	ring.Size = UDim2.fromOffset(14, 14)
	ring.Position = UDim2.fromOffset(1, 1)
	ring.BackgroundTransparency = 1
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local rStroke = Instance.new("UIStroke", ring)
	rStroke.Color = Color3.fromRGB(205, 212, 226)
	rStroke.Thickness = 1.6

	for _, xPos in ipairs({ 0, 13 }) do
		local cup = Instance.new("Frame", wrap)
		cup.Size = UDim2.fromOffset(5, 8)
		cup.Position = UDim2.fromOffset(xPos, 7)
		cup.BackgroundColor3 = Color3.fromRGB(205, 212, 226)
		cup.BorderSizePixel = 0
		Instance.new("UICorner", cup).CornerRadius = UDim.new(0, 2)
	end
end

local function buatDioramaBanner(container)
	local bgGrad = Instance.new("UIGradient", container)
	bgGrad.Rotation = 90
	bgGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(7, 20, 44)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(22, 74, 128)),
		ColorSequenceKeypoint.new(0.78, Color3.fromRGB(18, 54, 96)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(9, 18, 34)),
	})

	-- Taburan bintang malam di bagian atas langit biru tua
	local starRng = Random.new(202612)
	for i = 1, 34 do
		local st = Instance.new("Frame", container)
		st.Size = UDim2.fromOffset(starRng:NextInteger(1, 2), starRng:NextInteger(1, 2))
		st.Position = UDim2.fromScale(starRng:NextNumber(0.04, 0.96), starRng:NextNumber(0.04, 0.52))
		st.BackgroundColor3 = Color3.fromRGB(210, 232, 255)
		st.BackgroundTransparency = starRng:NextNumber(0.30, 0.78)
		st.BorderSizePixel = 0
		Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
	end

	-- Pendar merah berlapis sangat lembut di belakang lampu sinyal (tanpa garis lingkaran keras)
	for _, ringSpec in ipairs({
		{ sz = 160, tr = 0.94, col = Color3.fromRGB(180, 28, 36) },
		{ sz = 116, tr = 0.92, col = Color3.fromRGB(205, 34, 40) },
		{ sz = 78, tr = 0.89, col = Color3.fromRGB(230, 46, 48) },
		{ sz = 48, tr = 0.84, col = Color3.fromRGB(255, 68, 62) },
		{ sz = 24, tr = 0.72, col = Color3.fromRGB(255, 110, 96) },
	}) do
		local glow = Instance.new("Frame", container)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.478, 0.438)
		glow.Size = UDim2.fromOffset(ringSpec.sz, ringSpec.sz)
		glow.BackgroundColor3 = ringSpec.col
		glow.BackgroundTransparency = ringSpec.tr
		glow.BorderSizePixel = 0
		glow.ZIndex = 2
		Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)
	end

	-- ViewportFrame 3D hutan pinus, rel kereta basah, dan palang sinyal merah
	local vp = Instance.new("ViewportFrame", container)
	vp.Size = UDim2.fromScale(1, 1)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(72, 118, 168)
	vp.LightColor = Color3.fromRGB(175, 210, 248)
	vp.LightDirection = Vector3.new(-0.25, -0.75, 0.6)
	vp.ZIndex = 3

	local wm = Instance.new("WorldModel", vp)

	local function addPart(name, size, cf, color, mat, transp)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = mat or Enum.Material.Slate
		p.Transparency = transp or 0
		p.Parent = wm
		return p
	end

	-- Tanah rel & genangan reflektif gelap
	addPart("Ground", Vector3.new(80, 1, 100), CFrame.new(0, -0.5, -30), Color3.fromRGB(14, 26, 42), Enum.Material.Slate)
	addPart("Ballast", Vector3.new(6.4, 0.25, 100), CFrame.new(0, 0.05, -30), Color3.fromRGB(20, 30, 44), Enum.Material.Pebble)
	for _, pz in ipairs({ -8, -14, -20 }) do
		addPart("Puddle", Vector3.new(1.8, 0.04, 4.4), CFrame.new(0.15, 0.17, pz), Color3.fromRGB(115, 32, 36), Enum.Material.SmoothPlastic, 0.34)
	end

	-- Bantalan & dua rel baja mengarah ke kabut
	for z = 4, -64, -2.0 do
		addPart("Tie", Vector3.new(4.2, 0.16, 0.40), CFrame.new(0, 0.14, z), Color3.fromRGB(26, 24, 26), Enum.Material.Wood)
	end
	addPart("RailL", Vector3.new(0.18, 0.22, 84), CFrame.new(-1.35, 0.28, -32), Color3.fromRGB(76, 86, 102), Enum.Material.Metal)
	addPart("RailR", Vector3.new(0.18, 0.22, 84), CFrame.new(1.35, 0.28, -32), Color3.fromRGB(76, 86, 102), Enum.Material.Metal)

	-- Tiang sinyal perlintasan X & lampu merah menyala di tengah kiri rel
	local poleX, poleZ = -1.5, -22
	addPart("PoleBase", Vector3.new(0.75, 1.1, 0.75), CFrame.new(poleX, 0.55, poleZ), Color3.fromRGB(36, 42, 52), Enum.Material.Concrete)
	addPart("Pole", Vector3.new(0.28, 9.6, 0.28), CFrame.new(poleX, 4.9, poleZ), Color3.fromRGB(40, 46, 56), Enum.Material.Metal)
	addPart("Cross1", Vector3.new(2.7, 0.34, 0.14), CFrame.new(poleX, 8.75, poleZ + 0.15) * CFrame.Angles(0, 0, math.rad(42)), Color3.fromRGB(132, 142, 156), Enum.Material.Metal)
	addPart("Cross2", Vector3.new(2.7, 0.34, 0.14), CFrame.new(poleX, 8.75, poleZ + 0.15) * CFrame.Angles(0, 0, math.rad(-42)), Color3.fromRGB(132, 142, 156), Enum.Material.Metal)
	addPart("LampBox", Vector3.new(0.92, 1.15, 0.6), CFrame.new(poleX + 0.45, 6.75, poleZ + 0.2), Color3.fromRGB(22, 24, 28), Enum.Material.Metal)
	local lamp = addPart("RedLamp", Vector3.new(0.58, 0.58, 0.28), CFrame.new(poleX + 0.45, 6.75, poleZ + 0.42), Color3.fromRGB(255, 62, 62), Enum.Material.Neon)
	lamp.Shape = Enum.PartType.Ball

	-- Siluet pohon pinus runcing (menggunakan WedgePart bersilangan agar siluet alami, bukan kotak)
	local treeRng = Random.new(90215)
	for i = 1, 34 do
		local side = (i % 2 == 0) and 1 or -1
		local tx = side * treeRng:NextNumber(4.8, 22)
		local tz = -treeRng:NextNumber(4, 62)
		local h = treeRng:NextNumber(14, 26)
		local shade = math.floor(8 + math.abs(tz) * 0.24)
		local trunkCol = Color3.fromRGB(shade, shade + 8, shade + 18)
		addPart("Trunk", Vector3.new(treeRng:NextNumber(0.45, 0.85), h, treeRng:NextNumber(0.45, 0.85)), CFrame.new(tx, h * 0.5 - 0.5, tz), trunkCol, Enum.Material.Wood)
		for tier = 1, 4 do
			local cw = 4.2 - tier * 0.72
			local ch = 3.4 - tier * 0.25
			local yPos = h * 0.36 + tier * 2.1
			for rotIdx = 0, 1 do
				local w = Instance.new("WedgePart")
				w.Name = "Pine"
				w.Anchored = true
				w.Size = Vector3.new(cw * 0.35, ch, cw)
				w.Color = trunkCol
				w.Material = Enum.Material.Slate
				w.CFrame = CFrame.new(tx, yPos, tz) * CFrame.Angles(0, treeRng:NextNumber(0, math.pi) + rotIdx * math.rad(90), 0)
				w.Parent = wm
			end
		end
	end

	local vpCam = Instance.new("Camera", vp)
	vpCam.FieldOfView = 52
	vpCam.CFrame = CFrame.lookAt(Vector3.new(0.25, 2.35, 3.2), Vector3.new(-0.35, 4.9, -22))
	vp.CurrentCamera = vpCam

	-- Kabut horizon halus menyatu tanpa garis batas persegi + vignette gelap tepi kartu
	local mistOverlay = Instance.new("Frame", container)
	mistOverlay.Size = UDim2.fromScale(1, 1)
	mistOverlay.BackgroundColor3 = Color3.fromRGB(28, 72, 114)
	mistOverlay.BackgroundTransparency = 0.55
	mistOverlay.BorderSizePixel = 0
	mistOverlay.ZIndex = 4
	local mGrad = Instance.new("UIGradient", mistOverlay)
	mGrad.Rotation = 90
	mGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.42, 0.65),
		NumberSequenceKeypoint.new(0.68, 0.82),
		NumberSequenceKeypoint.new(1.0, 1.0),
	})

	local vignette = Instance.new("Frame", container)
	vignette.Size = UDim2.fromScale(1, 1)
	vignette.BackgroundColor3 = Color3.fromRGB(7, 9, 14)
	vignette.BackgroundTransparency = 0.25
	vignette.BorderSizePixel = 0
	vignette.ZIndex = 5
	local vGrad = Instance.new("UIGradient", vignette)
	vGrad.Rotation = 90
	vGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.45),
		NumberSequenceKeypoint.new(0.22, 1.0),
		NumberSequenceKeypoint.new(0.78, 1.0),
		NumberSequenceKeypoint.new(1.0, 0.12),
	})
end

task.spawn(function()
	local Players = game:GetService("Players")
	local StarterGui = game:GetService("StarterGui")
	local TeleportService = game:GetService("TeleportService")
	local TweenService = game:GetService("TweenService")
	local pemain = Players.LocalPlayer or Players.PlayerAdded:Wait()
	if not pemain or pemain:GetAttribute("_SudahTampilPopupGrafikJoin") == true then return end
	local okTd, td = pcall(function() return TeleportService:GetLocalPlayerTeleportData() end)
	if okTd and type(td) == "table" and (td.kembaliDariChapter1 == true or td.isReservedChapter1 == true) then
		pemain:SetAttribute("_SudahTampilPopupGrafikJoin", true)
		return
	end
	pemain:SetAttribute("_SudahTampilPopupGrafikJoin", true)

	local pGui = pemain:WaitForChild("PlayerGui", 10)
	if not pGui then return end
	if not game:IsLoaded() then
		pcall(function() game.Loaded:Wait() end)
	end
	task.wait(0.08)
	if not pemain.Parent or pemain:GetAttribute("DalamRombongan") == true then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PopupSaranGrafikJoinGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 100
	gui.Parent = pGui

	-- Bersihkan layar sepenuhnya selama informasi awal tampil: sembunyikan CoreGui (hotbar item, chat, daftar pemain, emote) & semua ScreenGui lain (Toko, Misi, Event, Stamina, dll)
	local modalAktif = true
	local coreTypes = {
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.EmotesMenu,
		Enum.CoreGuiType.Health,
		Enum.CoreGuiType.Chat,
	}
	local savedCore = {}
	for _, ct in ipairs(coreTypes) do
		local ok, val = pcall(function() return StarterGui:GetCoreGuiEnabled(ct) end)
		savedCore[ct] = ok and val or true
		pcall(function() StarterGui:SetCoreGuiEnabled(ct, false) end)
	end

	local savedGuiEnabled = {}
	local suppressConns = {}
	local function sembunyikanScreenGui(g)
		if not modalAktif or g == gui or not g:IsA("ScreenGui") then return end
		if savedGuiEnabled[g] == nil then
			savedGuiEnabled[g] = g.Enabled
		end
		if g.Enabled then
			g.Enabled = false
		end
		if not suppressConns[g] then
			suppressConns[g] = g:GetPropertyChangedSignal("Enabled"):Connect(function()
				if modalAktif and g.Enabled then
					savedGuiEnabled[g] = true
					g.Enabled = false
				end
			end)
		end
	end

	task.spawn(function()
		while modalAktif do
			for _, ct in ipairs(coreTypes) do
				pcall(function() StarterGui:SetCoreGuiEnabled(ct, false) end)
			end
			task.wait(0.1)
		end
	end)

	for _, child in ipairs(pGui:GetChildren()) do
		sembunyikanScreenGui(child)
	end
	local childAddedConn = pGui.ChildAdded:Connect(sembunyikanScreenGui)

	local function pulihkanSemuaUi()
		modalAktif = false
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for g, conn in pairs(suppressConns) do
			conn:Disconnect()
			suppressConns[g] = nil
		end
		for g, wasEnabled in pairs(savedGuiEnabled) do
			if g and g.Parent and g:IsA("ScreenGui") then
				g.Enabled = (wasEnabled ~= false)
			end
		end
		for _, ct in ipairs(coreTypes) do
			pcall(function() StarterGui:SetCoreGuiEnabled(ct, savedCore[ct] ~= false) end)
		end
	end

	local backdrop = Instance.new("Frame", gui)
	backdrop.Name = "LatarGelap"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(4, 5, 9)
	backdrop.BackgroundTransparency = 1
	backdrop.Active = true
	backdrop.BorderSizePixel = 0

	local card = Instance.new("Frame", backdrop)
	card.Name = "KartuMasukiKegelapan"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(480, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = Color3.fromRGB(11, 13, 18)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local cardStroke = Instance.new("UIStroke", card)
	cardStroke.Color = Color3.fromRGB(36, 40, 52)
	cardStroke.Thickness = 1.2
	cardStroke.Transparency = 1

	local pad = Instance.new("UIPadding", card)
	local lay = Instance.new("UIListLayout", card)
	lay.FillDirection = Enum.FillDirection.Vertical
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.SortOrder = Enum.SortOrder.LayoutOrder

	-- 1) Header Bar
	local header = Instance.new("Frame", card)
	header.LayoutOrder = 1
	header.Size = UDim2.new(1, 0, 0, 20)
	header.BackgroundTransparency = 1

	local hdrTitle = Instance.new("TextLabel", header)
	hdrTitle.Size = UDim2.new(1, -28, 1, 0)
	hdrTitle.BackgroundTransparency = 1
	hdrTitle.Font = Enum.Font.GothamMedium
	hdrTitle.TextScaled = true
	hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
	hdrTitle.TextColor3 = Color3.fromRGB(168, 174, 188)
	hdrTitle.Text = "SETAN PANJANG / CHAPTER 01"
	Instance.new("UITextSizeConstraint", hdrTitle).MaxTextSize = 11

	local btnTutup = Instance.new("TextButton", header)
	btnTutup.AnchorPoint = Vector2.new(1, 0.5)
	btnTutup.Position = UDim2.new(1, 0, 0.5, 0)
	btnTutup.Size = UDim2.fromOffset(22, 22)
	btnTutup.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
	btnTutup.BackgroundTransparency = 0.75
	btnTutup.Text = ""
	btnTutup.AutoButtonColor = false
	btnTutup.Active = false
	Instance.new("UICorner", btnTutup).CornerRadius = UDim.new(0, 6)

	local xBars = {}
	for _, ang in ipairs({ 45, -45 }) do
		local bar = Instance.new("Frame", btnTutup)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = UDim2.fromOffset(10, 1.5)
		bar.Rotation = ang
		bar.BackgroundColor3 = Color3.fromRGB(178, 184, 198)
		bar.BackgroundTransparency = 0.65
		bar.BorderSizePixel = 0
		table.insert(xBars, bar)
	end

	-- 2) Banner Visual Horor Tanpa Watermark
	local banner = Instance.new("Frame", card)
	banner.Name = "BannerHoror"
	banner.LayoutOrder = 2
	banner.Size = UDim2.new(1, 0, 0, 140)
	banner.BackgroundColor3 = Color3.fromRGB(8, 16, 34)
	banner.BorderSizePixel = 0
	banner.ClipsDescendants = true
	Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 8)
	local bStroke = Instance.new("UIStroke", banner)
	bStroke.Color = Color3.fromRGB(32, 38, 52)
	bStroke.Thickness = 1

	if BANNER_JOIN_ASSET_ID ~= "" then
		local img = Instance.new("ImageLabel", banner)
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = BANNER_JOIN_ASSET_ID
		img.ScaleType = Enum.ScaleType.Crop
	else
		buatDioramaBanner(banner)
	end

	-- 3) Judul Tengah (semua label memakai TextScaled + UITextSizeConstraint agar 100% aman di iOS tanpa menembus kartu!)
	local titleBox = Instance.new("Frame", card)
	titleBox.LayoutOrder = 3
	titleBox.Size = UDim2.new(1, 0, 0, 0)
	titleBox.AutomaticSize = Enum.AutomaticSize.Y
	titleBox.BackgroundTransparency = 1

	local titleLay = Instance.new("UIListLayout", titleBox)
	titleLay.FillDirection = Enum.FillDirection.Vertical
	titleLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	titleLay.Padding = UDim.new(0, 2)
	titleLay.SortOrder = Enum.SortOrder.LayoutOrder

	local lblEyebrow = Instance.new("TextLabel", titleBox)
	lblEyebrow.LayoutOrder = 1
	lblEyebrow.Size = UDim2.new(1, 0, 0, 12)
	lblEyebrow.BackgroundTransparency = 1
	lblEyebrow.Font = Enum.Font.GothamBold
	lblEyebrow.TextScaled = true
	lblEyebrow.TextColor3 = Color3.fromRGB(218, 62, 72)
	lblEyebrow.Text = "REKOMENDASI BERMAIN"
	Instance.new("UITextSizeConstraint", lblEyebrow).MaxTextSize = 10

	local lblHero = Instance.new("TextLabel", titleBox)
	lblHero.LayoutOrder = 2
	lblHero.Size = UDim2.new(1, 0, 0, 24)
	lblHero.BackgroundTransparency = 1
	lblHero.Font = Enum.Font.GothamBlack
	lblHero.TextScaled = true
	lblHero.TextColor3 = Color3.fromRGB(248, 250, 254)
	lblHero.Text = "Masuki Kegelapan."
	local heroCon = Instance.new("UITextSizeConstraint", lblHero)
	heroCon.MaxTextSize = 23

	local lblSub = Instance.new("TextLabel", titleBox)
	lblSub.LayoutOrder = 3
	lblSub.Size = UDim2.new(1, 0, 0, 15)
	lblSub.BackgroundTransparency = 1
	lblSub.Font = Enum.Font.Gotham
	lblSub.TextScaled = true
	lblSub.TextColor3 = Color3.fromRGB(152, 160, 175)
	lblSub.Text = "Pengalaman horor terbaik dimulai dari pengaturan yang tepat."
	local subCon = Instance.new("UITextSizeConstraint", lblSub)
	subCon.MaxTextSize = 11

	-- 4) Kartu Saran Kualitas Grafik Tinggi + Bar 10 Segmen (UIListLayout vertikal otomatis agar teks tidak pernah menabrak bar di iOS!)
	local rowGrafik = Instance.new("Frame", card)
	rowGrafik.LayoutOrder = 4
	rowGrafik.Size = UDim2.new(1, 0, 0, 0)
	rowGrafik.AutomaticSize = Enum.AutomaticSize.Y
	rowGrafik.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	rowGrafik.BorderSizePixel = 0
	Instance.new("UICorner", rowGrafik).CornerRadius = UDim.new(0, 8)
	local rgStroke = Instance.new("UIStroke", rowGrafik)
	rgStroke.Color = Color3.fromRGB(36, 42, 56)
	rgStroke.Thickness = 1

	local rgPad = Instance.new("UIPadding", rowGrafik)
	rgPad.PaddingLeft = UDim.new(0, 10)
	rgPad.PaddingRight = UDim.new(0, 10)
	rgPad.PaddingTop = UDim.new(0, 8)
	rgPad.PaddingBottom = UDim.new(0, 9)

	local icoBox1 = Instance.new("Frame", rowGrafik)
	icoBox1.AnchorPoint = Vector2.new(0, 0.5)
	icoBox1.Position = UDim2.new(0, 0, 0.5, 0)
	icoBox1.Size = UDim2.fromOffset(32, 32)
	icoBox1.BackgroundColor3 = Color3.fromRGB(25, 30, 42)
	icoBox1.BorderSizePixel = 0
	Instance.new("UICorner", icoBox1).CornerRadius = UDim.new(0, 6)
	local i1Stroke = Instance.new("UIStroke", icoBox1)
	i1Stroke.Color = Color3.fromRGB(48, 56, 72)
	i1Stroke.Thickness = 1
	buatIkonMonitor(icoBox1)

	local gCol = Instance.new("Frame", rowGrafik)
	gCol.Position = UDim2.fromOffset(42, 0)
	gCol.Size = UDim2.new(1, -44, 0, 0)
	gCol.AutomaticSize = Enum.AutomaticSize.Y
	gCol.BackgroundTransparency = 1

	local gLay = Instance.new("UIListLayout", gCol)
	gLay.FillDirection = Enum.FillDirection.Vertical
	gLay.Padding = UDim.new(0, 3)
	gLay.SortOrder = Enum.SortOrder.LayoutOrder

	local gTitle = Instance.new("TextLabel", gCol)
	gTitle.LayoutOrder = 1
	gTitle.Size = UDim2.new(1, 0, 0, 15)
	gTitle.BackgroundTransparency = 1
	gTitle.Font = Enum.Font.GothamBold
	gTitle.TextScaled = true
	gTitle.TextXAlignment = Enum.TextXAlignment.Left
	gTitle.TextColor3 = Color3.fromRGB(240, 244, 250)
	gTitle.Text = "Kualitas Grafik Tinggi"
	Instance.new("UITextSizeConstraint", gTitle).MaxTextSize = 13

	local gDesc = Instance.new("TextLabel", gCol)
	gDesc.LayoutOrder = 2
	gDesc.Size = UDim2.new(1, 0, 0, 14)
	gDesc.BackgroundTransparency = 1
	gDesc.Font = Enum.Font.Gotham
	gDesc.TextScaled = true
	gDesc.TextXAlignment = Enum.TextXAlignment.Left
	gDesc.TextColor3 = Color3.fromRGB(154, 162, 178)
	gDesc.Text = "Maksimalkan pencahayaan, bayangan, dan atmosfer permainan."
	local gDescCon = Instance.new("UITextSizeConstraint", gDesc)
	gDescCon.MaxTextSize = 11

	local barSpacer = Instance.new("Frame", gCol)
	barSpacer.LayoutOrder = 3
	barSpacer.Size = UDim2.new(1, 0, 0, 2)
	barSpacer.BackgroundTransparency = 1

	local barRow = Instance.new("Frame", gCol)
	barRow.LayoutOrder = 4
	barRow.Size = UDim2.new(1, 0, 0, 4)
	barRow.BackgroundTransparency = 1
	local barLay = Instance.new("UIListLayout", barRow)
	barLay.FillDirection = Enum.FillDirection.Horizontal
	barLay.Padding = UDim.new(0, 4)
	barLay.SortOrder = Enum.SortOrder.LayoutOrder
	for i = 1, 10 do
		local seg = Instance.new("Frame", barRow)
		seg.LayoutOrder = i
		seg.Size = UDim2.new(0.1, -3.6, 1, 0)
		seg.BackgroundColor3 = (i <= 8) and Color3.fromRGB(228, 232, 240) or Color3.fromRGB(50, 56, 70)
		seg.BorderSizePixel = 0
		Instance.new("UICorner", seg).CornerRadius = UDim.new(1, 0)
	end

	-- 5) Petunjuk menu Roblox + Tombol LANJUTKAN (animasi sweep 3.2 detik sebelum bisa diklik)
	local pathHint = Instance.new("TextLabel", card)
	pathHint.LayoutOrder = 5
	pathHint.Size = UDim2.new(1, 0, 0, 14)
	pathHint.BackgroundTransparency = 1
	pathHint.Font = Enum.Font.Gotham
	pathHint.TextScaled = true
	pathHint.TextColor3 = Color3.fromRGB(168, 176, 192)
	pathHint.Text = "Roblox Settings  →  Graphics Mode: Manual  →  Graphics Quality"
	local pathCon = Instance.new("UITextSizeConstraint", pathHint)
	pathCon.MaxTextSize = 11

	local btnLanjut = Instance.new("TextButton", card)
	btnLanjut.Name = "TombolLanjutkan"
	btnLanjut.LayoutOrder = 6
	btnLanjut.Size = UDim2.new(1, 0, 0, 36)
	btnLanjut.BackgroundColor3 = Color3.fromRGB(40, 15, 19)
	btnLanjut.BorderSizePixel = 0
	btnLanjut.Text = ""
	btnLanjut.AutoButtonColor = false
	btnLanjut.Active = false
	btnLanjut.ClipsDescendants = true
	Instance.new("UICorner", btnLanjut).CornerRadius = UDim.new(0, 7)

	local btnStroke = Instance.new("UIStroke", btnLanjut)
	btnStroke.Color = Color3.fromRGB(140, 40, 50)
	btnStroke.Thickness = 1
	btnStroke.Transparency = 0.55

	local progressFill = Instance.new("Frame", btnLanjut)
	progressFill.Name = "IsiProgressTombol"
	progressFill.Size = UDim2.fromScale(0, 1)
	progressFill.Position = UDim2.fromScale(0, 0)
	progressFill.BackgroundColor3 = Color3.fromRGB(178, 36, 48)
	progressFill.BorderSizePixel = 0
	progressFill.ZIndex = 1

	local leadGlow = Instance.new("Frame", progressFill)
	leadGlow.Name = "GarisGerak"
	leadGlow.AnchorPoint = Vector2.new(1, 0)
	leadGlow.Position = UDim2.fromScale(1, 0)
	leadGlow.Size = UDim2.new(0, 10, 1, 0)
	leadGlow.BackgroundColor3 = Color3.fromRGB(255, 118, 126)
	leadGlow.BackgroundTransparency = 0.25
	leadGlow.BorderSizePixel = 0
	leadGlow.ZIndex = 2
	local leadGrad = Instance.new("UIGradient", leadGlow)
	leadGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(1.0, 0.15),
	})

	local lblLanjut = Instance.new("TextLabel", btnLanjut)
	lblLanjut.Size = UDim2.fromScale(1, 1)
	lblLanjut.BackgroundTransparency = 1
	lblLanjut.Font = Enum.Font.GothamBlack
	lblLanjut.TextScaled = true
	lblLanjut.TextColor3 = Color3.fromRGB(198, 178, 182)
	lblLanjut.Text = "LANJUTKAN  →"
	lblLanjut.ZIndex = 3
	Instance.new("UITextSizeConstraint", lblLanjut).MaxTextSize = 13

	local footerSub = Instance.new("TextLabel", card)
	footerSub.LayoutOrder = 7
	footerSub.Size = UDim2.new(1, 0, 0, 13)
	footerSub.BackgroundTransparency = 1
	footerSub.Font = Enum.Font.Gotham
	footerSub.TextScaled = true
	footerSub.TextColor3 = Color3.fromRGB(130, 138, 152)
	footerSub.Text = "Perjalananmu baru saja dimulai."
	Instance.new("UITextSizeConstraint", footerSub).MaxTextSize = 10

	-- Penyesuaian tata letak langsung tanpa UIScale agar iOS Retina / Android / PC 100% pas tanpa teks meluber
	local function updateModalLayout()
		local cam = workspace.CurrentCamera
		local vpSize = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local isCompact = vpSize.Y < 480
		local cardW = math.clamp(vpSize.X - 36, 280, 486)
		card.Size = UDim2.fromOffset(cardW, 0)

		local pLR = isCompact and 12 or 16
		local pTB = isCompact and 8 or 12
		pad.PaddingLeft = UDim.new(0, pLR)
		pad.PaddingRight = UDim.new(0, pLR)
		pad.PaddingTop = UDim.new(0, pTB)
		pad.PaddingBottom = UDim.new(0, pTB)
		lay.Padding = UDim.new(0, isCompact and 5 or 8)

		local bannerH = math.clamp(math.floor((vpSize.Y - 24) * 0.30), 84, 184)
		banner.Size = UDim2.new(1, 0, 0, bannerH)
		lblHero.Size = UDim2.new(1, 0, 0, isCompact and 20 or 25)
		heroCon.MaxTextSize = isCompact and 18 or 23
		lblSub.Size = UDim2.new(1, 0, 0, isCompact and 13 or 15)
		subCon.MaxTextSize = isCompact and 10 or 11
		gDesc.Size = UDim2.new(1, 0, 0, isCompact and 13 or 15)
		gDescCon.MaxTextSize = isCompact and 10 or 11
		pathHint.Size = UDim2.new(1, 0, 0, isCompact and 12 or 14)
		pathCon.MaxTextSize = isCompact and 10 or 11
		btnLanjut.Size = UDim2.new(1, 0, 0, isCompact and 32 or 38)
	end
	updateModalLayout()
	local camConn
	if workspace.CurrentCamera then
		camConn = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateModalLayout)
	end

	local bolehKlik = false
	btnLanjut.MouseEnter:Connect(function()
		if not bolehKlik then return end
		TweenService:Create(progressFill, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(205, 46, 58) }):Play()
	end)
	btnLanjut.MouseLeave:Connect(function()
		if not bolehKlik then return end
		TweenService:Create(progressFill, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(178, 36, 48) }):Play()
	end)

	local ditutup = false
	local function tutupPopup(paksa)
		if ditutup then return end
		if not paksa and not bolehKlik then return end
		ditutup = true
		if camConn then camConn:Disconnect() end
		pulihkanSemuaUi()
		TweenService:Create(backdrop, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
		local twCard = TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		})
		TweenService:Create(cardStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
		twCard.Completed:Connect(function()
			if gui and gui.Parent then gui:Destroy() end
		end)
		twCard:Play()
	end

	btnTutup.Activated:Connect(function() tutupPopup(false) end)
	btnLanjut.Activated:Connect(function() tutupPopup(false) end)
	pemain:GetAttributeChangedSignal("DalamRombongan"):Connect(function()
		if pemain:GetAttribute("DalamRombongan") == true then
			tutupPopup(true)
		end
	end)

	TweenService:Create(backdrop, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.14,
	}):Play()
	TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0,
	}):Play()
	TweenService:Create(cardStroke, TweenInfo.new(0.28), {
		Transparency = 0,
	}):Play()

	local twSweep = TweenService:Create(progressFill, TweenInfo.new(3.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(1, 1),
	})
	twSweep.Completed:Connect(function()
		if ditutup then return end
		bolehKlik = true
		btnLanjut.Active = true
		btnTutup.Active = true
		leadGlow.Visible = false
		TweenService:Create(lblLanjut, TweenInfo.new(0.18), { TextColor3 = Color3.fromRGB(255, 250, 250) }):Play()
		TweenService:Create(btnStroke, TweenInfo.new(0.18), { Color = Color3.fromRGB(244, 118, 128), Transparency = 0.1 }):Play()
		TweenService:Create(btnTutup, TweenInfo.new(0.18), { BackgroundTransparency = 0.5 }):Play()
		for _, bar in ipairs(xBars) do
			TweenService:Create(bar, TweenInfo.new(0.18), { BackgroundTransparency = 0 }):Play()
		end
	end)
	twSweep:Play()
end)

