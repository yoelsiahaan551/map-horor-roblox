-- Kawanan lalat 3D realistis untuk tumpukan sampah Ruang Bawah Tanah (tanpa efek asap)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local pemain = Players.LocalPlayer
local JARAK_AKTIF = 46
local LALAT_PER_TUMPUKAN = 7

local wadahLalat = Instance.new("Folder")
wadahLalat.Name = "_KawananLalatLokal"
wadahLalat.Parent = workspace

-- Daftar sarang: { anchor = BasePart, origin = Vector3, flies = { ... }, aktif = bool }
local daftarSarang = {}
local sudahTerdaftar = {}
local nextScanAt = 0

local function buatSatuLalat(idx, seed)
	local body = Instance.new("Part")
	body.Name = "LalatBadan_" .. idx
	body.Size = Vector3.new(0.055, 0.048, 0.115)
	body.Color = Color3.fromRGB(16, 18, 22)
	body.Material = Enum.Material.SmoothPlastic
	body.Reflectance = 0.22
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.CastShadow = false
	local bm = Instance.new("SpecialMesh", body)
	bm.MeshType = Enum.MeshType.Sphere

	local sayapKiri = Instance.new("Part")
	sayapKiri.Name = "SayapKiri"
	sayapKiri.Size = Vector3.new(0.095, 0.008, 0.048)
	sayapKiri.Color = Color3.fromRGB(205, 215, 225)
	sayapKiri.Material = Enum.Material.SmoothPlastic
	sayapKiri.Transparency = 0.45
	sayapKiri.Anchored = true
	sayapKiri.CanCollide = false
	sayapKiri.CanQuery = false
	sayapKiri.CanTouch = false
	sayapKiri.CastShadow = false
	local smL = Instance.new("SpecialMesh", sayapKiri)
	smL.MeshType = Enum.MeshType.Sphere

	local sayapKanan = Instance.new("Part")
	sayapKanan.Name = "SayapKanan"
	sayapKanan.Size = Vector3.new(0.095, 0.008, 0.048)
	sayapKanan.Color = Color3.fromRGB(205, 215, 225)
	sayapKanan.Material = Enum.Material.SmoothPlastic
	sayapKanan.Transparency = 0.45
	sayapKanan.Anchored = true
	sayapKanan.CanCollide = false
	sayapKanan.CanQuery = false
	sayapKanan.CanTouch = false
	sayapKanan.CastShadow = false
	local smR = Instance.new("SpecialMesh", sayapKanan)
	smR.MeshType = Enum.MeshType.Sphere

	body.Parent = wadahLalat
	sayapKiri.Parent = wadahLalat
	sayapKanan.Parent = wadahLalat

	local rng = Random.new(seed)
	return {
		body = body,
		sayapL = sayapKiri,
		sayapR = sayapKanan,
		rx = rng:NextNumber(0.32, 1.08),
		rz = rng:NextNumber(0.32, 1.08),
		ry = rng:NextNumber(0.18, 0.52),
		baseY = rng:NextNumber(0.12, 0.92),
		fx = rng:NextNumber(2.8, 5.4),
		fz = rng:NextNumber(3.1, 5.9),
		fy = rng:NextNumber(3.6, 6.8),
		phX = rng:NextNumber(0, math.pi * 2),
		phZ = rng:NextNumber(0, math.pi * 2),
		phY = rng:NextNumber(0, math.pi * 2),
		dartFreq = rng:NextNumber(1.3, 2.6),
		dartAmp = rng:NextNumber(0.16, 0.36),
		cycleLen = rng:NextNumber(3.8, 6.6),
		landStart = rng:NextNumber(0.72, 0.84),
		landOff = Vector3.new(rng:NextNumber(-0.55, 0.55), rng:NextNumber(-0.32, -0.08), rng:NextNumber(-0.55, 0.55)),
		landYaw = rng:NextNumber(0, math.pi * 2),
		flapSpeed = rng:NextNumber(38, 52),
		lastPos = nil,
	}
end

local function setLalatTerlihat(sarang, tampil)
	if sarang.aktif == tampil then return end
	sarang.aktif = tampil
	local trBody = tampil and 0 or 1
	local trSayap = tampil and 0.45 or 1
	for _, f in ipairs(sarang.flies) do
		f.body.Transparency = trBody
		f.sayapL.Transparency = trSayap
		f.sayapR.Transparency = trSayap
	end
end

local function pindaiSarangLalat()
	-- Bersihkan sarang yang sudah dihapus dari workspace
	for i = #daftarSarang, 1, -1 do
		local sr = daftarSarang[i]
		if not (sr.anchor and sr.anchor.Parent and sr.anchor:IsDescendantOf(workspace)) then
			for _, f in ipairs(sr.flies) do
				if f.body then f.body:Destroy() end
				if f.sayapL then f.sayapL:Destroy() end
				if f.sayapR then f.sayapR:Destroy() end
			end
			sudahTerdaftar[sr.anchor] = nil
			table.remove(daftarSarang, i)
		end
	end

	-- Cari folder SampahLalatRuangBawah di workspace
	for _, inst in ipairs(workspace:GetDescendants()) do
		if inst.Name == "SampahLalatRuangBawah" and inst:IsA("Folder") then
			for _, pile in ipairs(inst:GetChildren()) do
				local em = pile:FindFirstChild("EmitterLalat")
				if em and em:IsA("BasePart") and not sudahTerdaftar[em] then
					sudahTerdaftar[em] = true
					local flies = {}
					local baseSeed = math.floor(math.abs(em.Position.X * 31 + em.Position.Z * 17)) + #daftarSarang * 97 + 13
					for k = 1, LALAT_PER_TUMPUKAN do
						table.insert(flies, buatSatuLalat(k, baseSeed + k * 53))
					end
					local sr = {
						anchor = em,
						flies = flies,
						aktif = true,
					}
					setLalatTerlihat(sr, false)
					table.insert(daftarSarang, sr)
				end
			end
		end
	end
end

local function hitungPosisiLalat(origin, f, t)
	local cyc = (t + f.phX) % f.cycleLen
	local frac = cyc / f.cycleLen
	-- Fase hinggap sesaat di atas tumpukan sampah lalu langsung terbang menyambar lagi
	if frac >= f.landStart then
		local lFrac = (frac - f.landStart) / (1 - f.landStart)
		local pLand = origin + f.landOff
		if lFrac < 0.18 then
			-- Menukik turun mendarat
			local a = lFrac / 0.18
			local tFly = t - (lFrac * f.cycleLen)
			local x0 = math.sin(tFly * f.fx + f.phX) * f.rx
			local z0 = math.cos(tFly * f.fz + f.phZ) * f.rz
			local y0 = f.baseY + math.sin(tFly * f.fy + f.phY) * f.ry
			return (origin + Vector3.new(x0, y0, z0)):Lerp(pLand, a), true, false
		elseif lFrac > 0.84 then
			-- Lepas landas cepat
			local a = (lFrac - 0.84) / 0.16
			local x1 = math.sin(t * f.fx + f.phX) * f.rx
			local z1 = math.cos(t * f.fz + f.phZ) * f.rz
			local y1 = f.baseY + math.sin(t * f.fy + f.phY) * f.ry
			return pLand:Lerp(origin + Vector3.new(x1, y1, z1), a), false, false
		else
			-- Hinggap sambil sesekali gerak sedikit
			local twitch = math.sin(t * 9.0 + f.phY) * 0.012
			return pLand + Vector3.new(twitch, 0, -twitch * 0.6), true, true
		end
	end

	-- Terbang organik zig-zag / melingkar rapat khas lalat (Lissajous + hentakan dart cepat + getar mikro)
	local dartX = math.sin(t * f.dartFreq * 3.7 + f.phZ) * f.dartAmp
	local dartZ = math.cos(t * f.dartFreq * 4.3 + f.phX) * f.dartAmp
	local dartY = math.sin(t * f.dartFreq * 5.1 + f.phY) * (f.dartAmp * 0.55)
	local buzzX = math.sin(t * 29.0 + f.phX) * 0.014
	local buzzY = math.cos(t * 33.0 + f.phY) * 0.012
	local buzzZ = math.sin(t * 27.0 + f.phZ) * 0.014

	local px = origin.X + math.sin(t * f.fx + f.phX) * f.rx + dartX + buzzX
	local py = origin.Y + f.baseY + math.sin(t * f.fy + f.phY) * f.ry + dartY + buzzY
	local pz = origin.Z + math.cos(t * f.fz + f.phZ) * f.rz + dartZ + buzzZ
	return Vector3.new(px, py, pz), false, false
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp or hrp.Position.Y > 2 then
		for _, sr in ipairs(daftarSarang) do
			setLalatTerlihat(sr, false)
		end
		return
	end

	if now >= nextScanAt then
		nextScanAt = now + 2.0
		pindaiSarangLalat()
	end

	local cam = workspace.CurrentCamera
	local refPos = cam and cam.CFrame.Position or hrp.Position

	for _, sr in ipairs(daftarSarang) do
		local em = sr.anchor
		if em and em.Parent then
			local origin = em.Position
			local dist = (origin - refPos).Magnitude
			if dist <= JARAK_AKTIF then
				setLalatTerlihat(sr, true)
				for _, f in ipairs(sr.flies) do
					local pos, isLanding, isResting = hitungPosisiLalat(origin, f, now)
					local bodyCF
					if isResting then
						bodyCF = CFrame.new(pos) * CFrame.Angles(0, f.landYaw + math.sin(now * 2.5 + f.phX) * 0.25, 0)
					else
						local prev = f.lastPos or (pos - Vector3.new(0, 0, 0.05))
						local delta = pos - prev
						if delta.Magnitude > 0.002 then
							bodyCF = CFrame.lookAt(pos, pos + delta)
						else
							bodyCF = CFrame.new(pos) * CFrame.Angles(0, f.landYaw, 0)
						end
					end
					f.lastPos = pos
					f.body.CFrame = bodyCF

					-- Kepakan sayap cepat saat terbang, terlipat rapat di punggung saat hinggap
					if isResting then
						f.sayapL.CFrame = bodyCF * CFrame.new(-0.022, 0.018, 0.018) * CFrame.Angles(0.08, 0.35, -0.15)
						f.sayapR.CFrame = bodyCF * CFrame.new( 0.022, 0.018, 0.018) * CFrame.Angles(0.08, -0.35, 0.15)
					else
						local flap = math.sin(now * f.flapSpeed + f.phY) * 0.72
						f.sayapL.CFrame = bodyCF * CFrame.new(-0.048, 0.016, 0.005) * CFrame.Angles(0.12, 0.22, flap)
						f.sayapR.CFrame = bodyCF * CFrame.new( 0.048, 0.016, 0.005) * CFrame.Angles(0.12, -0.22, -flap)
					end
				end
			else
				setLalatTerlihat(sr, false)
			end
		end
	end
end)
