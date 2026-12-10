-- Sistem Penyesuaian Grafik Otomatis Murni dari Pengaturan Pojok Kiri Roblox (Esc -> Settings -> Graphics Quality)
-- Level 1-4: Rendah (anti-lag, tanpa bayangan karakter/lampu, efek berat mati)
-- Level 5-7: Sedang (bayangan karakter & bangunan aktif, vegetasi berat ringan)
-- Level 8-10 / Automatic: Tinggi (bayangan karakter, lampu, pohon, & kualitas efek penuh)
local Lighting = game:GetService("Lighting")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local FOLDER_VEGETASI_BERAT = {
	HutanSawitTinggi = true,
	PohonTropis = true,
	VegetasiTepi = true,
	VegetasiLembahMenara = true,
	DetailBatuRel = true,
	BatuBallast = true,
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
		-- QualityLevel8..10 atau Automatic -> default Tinggi (dengan bayangan & efek penuh)
		return "Tinggi"
	end
end

local function adalahVegetasiBerat(inst)
	local p = inst.Parent
	while p and p ~= workspace do
		if FOLDER_VEGETASI_BERAT[p.Name] then
			return true
		end
		p = p.Parent
	end
	return false
end

local function terapkanKeSatuObjek(obj, tingkat)
	if obj:IsA("Light") then
		local asliShadow = simpanAttr(obj, "_GrafikAsliShadows", obj.Shadows)
		local asliBright = simpanAttr(obj, "_GrafikAsliBrightness", obj.Brightness)
		local asliRange = (obj:IsA("PointLight") or obj:IsA("SpotLight")) and simpanAttr(obj, "_GrafikAsliRange", obj.Range) or nil
		if tingkat == "Rendah" then
			obj.Shadows = false
			if asliBright > 0 then
				obj.Brightness = asliBright
			end
			if asliRange then
				obj.Range = asliRange
			end
		elseif tingkat == "Sedang" then
			obj.Shadows = asliShadow
			if asliBright > 0 then
				obj.Brightness = asliBright
			end
			if asliRange then
				obj.Range = asliRange
			end
		else
			-- Grafik Tinggi (Level 8-10, LightingStyle.Realistic): aktifkan bayangan dinamis & kompensasi falloff agar ruangan tidak gelap
			-- Kecualikan lampu sorot senter kamera (SorotSenterPandang) agar tidak memunculkan bayangan tubuh/tangan saat berlari
			if obj.Parent and obj.Parent.Name == "SorotSenterPandang" then
				obj.Shadows = false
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
		-- Part sumber lampu / Neon tidak boleh menahan cahayanya sendiri pada LightingStyle.Realistic
		local adalahWadahLampu = (obj.Material == Enum.Material.Neon) or (obj:FindFirstChildWhichIsA("Light") ~= nil)
		if adalahWadahLampu then
			obj.CastShadow = false
		elseif tingkat == "Rendah" then
			obj.CastShadow = false
		elseif tingkat == "Sedang" then
			if adalahVegetasiBerat(obj) then
				obj.CastShadow = false
			else
				obj.CastShadow = asliCast
			end
		else
			obj.CastShadow = asliCast
		end
	elseif obj:IsA("Beam") and obj.Name == "SorotVolumetrikLampu" then
		local asliEn = simpanAttr(obj, "_GrafikAsliBeamEn", obj.Enabled)
		if tingkat == "Rendah" then
			obj.Enabled = false
		else
			obj.Enabled = asliEn
		end
	elseif obj:IsA("ParticleEmitter") then
		local asliRate = simpanAttr(obj, "_GrafikAsliRate", obj.Rate)
		if tingkat == "Rendah" then
			obj.Rate = math.max(1, math.floor(asliRate * 0.25))
		elseif tingkat == "Sedang" then
			obj.Rate = math.max(1, math.floor(asliRate * 0.65))
		else
			obj.Rate = asliRate
		end
	end
end

local function terapkanLightingDanTerrain(tingkat)
	-- Perbedaan jelas 3 tingkat:
	-- Rendah (1-4): tanpa bayangan sama sekali + enteng/anti-lag
	-- Sedang (5-7): bayangan lembut seperti bentuk sekarang (ShadowSoftness = 0.48)
	-- Tinggi (8-10): bayangan tajam mengikuti siluet avatar kita (ShadowSoftness = 0.02 + seluruh lampu utama Shadows = true)
	local asliExp = simpanAttr(Lighting, "_GrafikAsliExposure", Lighting.ExposureCompensation)
	if tingkat == "Rendah" then
		Lighting.GlobalShadows = false
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Soft
		end)
		Lighting.ShadowSoftness = 0
		Lighting.ExposureCompensation = asliExp + 0.06
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
	elseif tingkat == "Sedang" then
		Lighting.GlobalShadows = true
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Soft
		end)
		Lighting.ShadowSoftness = 0.48
		Lighting.ExposureCompensation = asliExp + 0.08
		Lighting.EnvironmentDiffuseScale = 0.35
		Lighting.EnvironmentSpecularScale = 0.35
	else
		Lighting.GlobalShadows = true
		pcall(function()
			Lighting.LightingStyle = Enum.LightingStyle.Realistic
			Lighting.PrioritizeLightingQuality = true
		end)
		Lighting.ShadowSoftness = 0.02
		-- Kompensasi eksposur khusus LightingStyle.Realistic agar area sekitar tetap nyaman dilihat & tidak terlalu gelap
		Lighting.ExposureCompensation = asliExp + 0.34
		Lighting.EnvironmentDiffuseScale = 0.85
		Lighting.EnvironmentSpecularScale = 0.90
	end

	-- Efek pasca-proses di Lighting (tidak menyentuh BlurKetindihan / ColorCorrection cerita)
	for _, ef in ipairs(Lighting:GetChildren()) do
		if ef:IsA("SunRaysEffect") or ef:IsA("DepthOfFieldEffect") then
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

	-- Air Terrain (pantulan & ombak)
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

	-- Sapu seluruh objek workspace (termasuk karakter, lampu, pohon) secara bertahap agar tidak freeze
	task.spawn(function()
		local daftar = workspace:GetDescendants()
		for i, obj in ipairs(daftar) do
			if myVer ~= versiTerapan then return end
			if obj and obj.Parent then
				terapkanKeSatuObjek(obj, tingkatBaru)
			end
			if i % 350 == 0 then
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

-- Pantau perubahan slider Graphics Quality di menu pojok kiri Roblox secara real-time (signal + polling 0.4s agar 100% responsif di Studio maupun Roblox Player!)
pcall(function()
	UserGameSettings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(function()
		evaluasiDanTerapkan()
	end)
end)
task.spawn(function()
	while true do
		task.wait(0.4)
		evaluasiDanTerapkan()
	end
end)

-- Otomatis terapkan pengaturan grafik ke map/hutan yang baru di-spawn (misalnya saat berangkat ke Departures)
local antreanBaru = {}
local sedangProsesBaru = false
workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("Light") or obj:IsA("BasePart") or obj:IsA("ParticleEmitter") or obj:IsA("Beam") then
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
					if i % 350 == 0 then task.wait() end
				end
			end)
		end
	end
end)

-- Terapkan pertama kali saat pemain masuk game
evaluasiDanTerapkan()
