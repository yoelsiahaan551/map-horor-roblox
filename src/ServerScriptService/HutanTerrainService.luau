local HutanTerrainService = {}

local JALUR_SUNGAI = {
	Vector2.new(-60, -560),
	Vector2.new(-62, -475),
	Vector2.new(-65, -395),
	Vector2.new(-71, -326), -- Tepat memenuhi seluruh bentang bawah JembatanKayuLembah
	Vector2.new(-125, -286),
	Vector2.new(-195, -256),
	Vector2.new(-275, -228),
	Vector2.new(-355, -204),
	Vector2.new(-425, -182),
}

local LAPISAN_SUNGAI = {
	{ centerY = -20.5, height = 8.0, airWidth = 56.0, waterWidth = 56.0 },
	{ centerY = -13.5, height = 8.0, airWidth = 66.0, waterWidth = 66.0 },
	{ centerY = -3.25, height = 14.5, airWidth = 74.0, waterCenterY = -7.15, waterHeight = 6.7, waterWidth = 76.0 },
}

local function bangunSungaiUtuh(terrain, pusatX)
	terrain.WaterColor = Color3.fromRGB(36, 98, 118)
	terrain.WaterTransparency = 0.22
	terrain.WaterWaveSize = 0.28
	terrain.WaterWaveSpeed = 18
	terrain.WaterReflectance = 0.55

	local titikSungai = table.create(#JALUR_SUNGAI)
	for i, pt in ipairs(JALUR_SUNGAI) do
		titikSungai[i] = Vector3.new(pusatX + pt.X, 0, pt.Y)
	end

	-- Pass 1: Gali cekungan sungai bertingkat hanya sampai Y = -24.5 agar dasar lumpur di bawahnya tetap utuh
	for _, lap in ipairs(LAPISAN_SUNGAI) do
		for idx = 1, #titikSungai - 1 do
			local pA, pB = titikSungai[idx], titikSungai[idx + 1]
			local cfS = CFrame.lookAt((pA + pB) * 0.5, pB)
			local len = (pB - pA).Magnitude + 8.0
			terrain:FillBlock(cfS * CFrame.new(0, lap.centerY, 0), Vector3.new(lap.airWidth, lap.height, len), Enum.Material.Air)
		end
		for _, p in ipairs(titikSungai) do
			terrain:FillCylinder(CFrame.new(p.X, lap.centerY, p.Z), lap.height, lap.airWidth * 0.5, Enum.Material.Air)
		end
	end

	-- Pass 2: Rapatkan ulang dasar sungai (Y = -38.0..-24.5) setelah seluruh galian Air selesai
	for idx = 1, #titikSungai - 1 do
		local pA, pB = titikSungai[idx], titikSungai[idx + 1]
		local cfS = CFrame.lookAt((pA + pB) * 0.5, pB)
		local len = (pB - pA).Magnitude + 12.0
		terrain:FillBlock(cfS * CFrame.new(0, -31.25, 0), Vector3.new(96.0, 13.5, len), Enum.Material.Mud)
	end
	for _, p in ipairs(titikSungai) do
		terrain:FillCylinder(CFrame.new(p.X, -31.25, p.Z), 13.5, 48.0, Enum.Material.Mud)
	end

	-- Pass 3: Isi air sungai dari dasar -24.5 sampai permukaan -3.8 menyatu rapat ke tepian rumput
	for _, lap in ipairs(LAPISAN_SUNGAI) do
		local cy = lap.waterCenterY or lap.centerY
		local h = lap.waterHeight or lap.height
		for idx = 1, #titikSungai - 1 do
			local pA, pB = titikSungai[idx], titikSungai[idx + 1]
			local cfS = CFrame.lookAt((pA + pB) * 0.5, pB)
			local len = (pB - pA).Magnitude + 8.0
			terrain:FillBlock(cfS * CFrame.new(0, cy, 0), Vector3.new(lap.waterWidth, h, len), Enum.Material.Water)
		end
		for _, p in ipairs(titikSungai) do
			terrain:FillCylinder(CFrame.new(p.X, cy, p.Z), h, lap.waterWidth * 0.5, Enum.Material.Water)
		end
	end
end

local function bersihkanKoridorRel(terrain, pusatX)
	-- Ubah lapisan rumput di bawah bantalan rel menjadi Ground agar dekorasi rumput liar tidak menembus rel,
	-- lalu gali Air sampai Y = -5.60 agar permukaan Smooth Terrain turun ke ~-3.60 di bawah Ballast (-3.15) & Rel (-2.72).
	local regRel = Region3.new(Vector3.new(pusatX - 4.5, -12.0, -700.0), Vector3.new(pusatX + 4.5, -3.5, 170.0)):ExpandToGrid(4)
	terrain:ReplaceMaterial(regRel, 4, Enum.Material.Grass, Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(pusatX, -1.60, -265.0), Vector3.new(11.2, 8.0, 870.0), Enum.Material.Air)
end

function HutanTerrainService.bangunTerrainHutan(terrain, pusatX, hutanAwal)
	if not terrain then return end

	terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(38, 64, 26))
	pcall(function()
		terrain.Decoration = true
	end)
	-- Dasar tanah padat & rumput 3D lebih luas menyeluruh untuk area hutan & cakrawala jauh (X: -910..+550, Z: +280..-1500)
	terrain:FillBlock(CFrame.new(pusatX - 180.0, -24.25, -610.0), Vector3.new(1460.0, 27.5, 1780.0), Enum.Material.Mud)
	terrain:FillBlock(CFrame.new(pusatX - 180.0, -7.45, -610.0), Vector3.new(1460.0, 8.0, 1780.0), Enum.Material.Grass)
	-- Lapisan rumput 3D di dataran jauh belakang menara (Z = -920 .. -1380)
	terrain:FillBlock(CFrame.new(pusatX - 215.0, -3.25, -1140.0), Vector3.new(960.0, 8.0, 480.0), Enum.Material.Grass)
	-- Punggung bukit rimba jauh melingkari cakrawala agar tidak pernah terlihat garis datar ujung map dari menara/pos
	local bukitJauh = {
		-- Utara menara
		{ -620, -28, -1180, 118 }, { -420, -20, -1260, 132 }, { -215, -16, -1300, 140 },
		{ 10, -22, -1250, 128 }, { 240, -26, -1160, 120 },
		-- Barat menara & lembah
		{ -760, -24, -920, 124 }, { -790, -22, -660, 126 }, { -770, -26, -380, 118 }, { -740, -30, -120, 112 },
		-- Timur pos & hutan
		{ 440, -26, -860, 116 }, { 460, -24, -540, 120 }, { 450, -28, -220, 114 }, { 420, -30, 80, 110 },
		-- Selatan belakang kereta
		{ -340, -32, 220, 108 }, { -40, -34, 240, 106 }, { 220, -32, 210, 108 },
	}
	for _, b in ipairs(bukitJauh) do
		terrain:FillBall(Vector3.new(pusatX + b[1], b[2], b[3]), b[4], Enum.Material.Grass)
	end
	bersihkanKoridorRel(terrain, pusatX)
	terrain:FillBlock(CFrame.new(pusatX + 76.0, -8.5, -240.0), Vector3.new(36.0, 8.0, 32.0), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(pusatX + 77.0, -2.0, -240.0), Vector3.new(26.0, 12.0, 26.0), Enum.Material.Air)

	bangunSungaiUtuh(terrain, pusatX)

	local jalurServisMdl = hutanAwal and hutanAwal:FindFirstChild("JalurServis")
	if jalurServisMdl then
		terrain:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(154, 132, 100))
		for _, seg in ipairs(jalurServisMdl:GetChildren()) do
			if seg:IsA("BasePart") and string.find(seg.Name, "^PermukaanJalan_") then
				terrain:FillBlock(seg.CFrame * CFrame.new(0, -4.8, 0), Vector3.new(88.0, 8.4, seg.Size.Z + 8.0), Enum.Material.Grass)
			end
		end
		local pusatBukit = Vector3.new(pusatX - 215.0, 0, -545.0)
		terrain:FillCylinder(CFrame.new(pusatBukit.X, -8.0, pusatBukit.Z), 14.0, 102.0, Enum.Material.Grass)
		terrain:FillCylinder(CFrame.new(pusatBukit.X, 1.0, pusatBukit.Z), 14.0, 82.0, Enum.Material.Grass)
		terrain:FillCylinder(CFrame.new(pusatBukit.X, 8.5, pusatBukit.Z), 13.0, 62.0, Enum.Material.Grass)
		terrain:FillCylinder(CFrame.new(pusatBukit.X, 14.5, pusatBukit.Z), 11.0, 44.0, Enum.Material.Grass)
		terrain:FillCylinder(CFrame.new(pusatBukit.X, 18.2, pusatBukit.Z), 6.2, 30.0, Enum.Material.Grass)
		for _, seg in ipairs(jalurServisMdl:GetChildren()) do
			if seg:IsA("BasePart") and string.find(seg.Name, "^PermukaanJalan_") then
				terrain:FillBlock(seg.CFrame * CFrame.new(0, -1.6, 0), Vector3.new(2.8, 3.2, seg.Size.Z + 1.0), Enum.Material.Ground)
			end
		end
		terrain:FillBlock(CFrame.new(pusatX - 215.0, 20.4, -534.5), Vector3.new(10.0, 3.2, 10.0), Enum.Material.Ground)
	end

	bersihkanKoridorRel(terrain, pusatX)
	local regJalanPos = Region3.new(Vector3.new(pusatX + 7.5, -6.0, -243.5), Vector3.new(pusatX + 65.5, 2.0, -238.5)):ExpandToGrid(4)
	terrain:ReplaceMaterial(regJalanPos, 4, Enum.Material.Grass, Enum.Material.Ground)

	local segTerrainMenara = {
		{ Vector3.new(11.5, -1.2, -245.0), Vector3.new(11.5, -1.2, -258.0), 2.8 },
		{ Vector3.new(-10.0, -1.2, -256.0), Vector3.new(-36.5, -1.2, -275.5), 3.2 },
		{ Vector3.new(-32.0, -1.2, -269.0), Vector3.new(-111.0, -1.2, -384.0), 6.2 },
		{ Vector3.new(-106.0, -1.2, -377.0), Vector3.new(-155.8, -1.2, -450.0), 3.2 },
		{ Vector3.new(-155.8, -1.2, -450.0), Vector3.new(-215.0, 24.0, -538.0), 3.4 },
	}
	local regGedungMenara = Region3.new(Vector3.new(pusatX - 232.0, 12.0, -562.0), Vector3.new(pusatX - 198.0, 28.0, -528.0)):ExpandToGrid(4)
	terrain:ReplaceMaterial(regGedungMenara, 4, Enum.Material.Grass, Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(pusatX - 215.0, 29.0, -545.0), Vector3.new(24.0, 15.6, 24.0), Enum.Material.Air)
	terrain:FillBlock(CFrame.new(pusatX - 215.0, 29.0, -532.0), Vector3.new(12.0, 14.0, 10.0), Enum.Material.Air)

	local regGedungMenaraAkhir = Region3.new(Vector3.new(pusatX - 230.0, 16.0, -560.0), Vector3.new(pusatX - 200.0, 28.0, -530.0)):ExpandToGrid(4)
	terrain:ReplaceMaterial(regGedungMenaraAkhir, 4, Enum.Material.Grass, Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(pusatX - 215.0, 29.0, -545.0), Vector3.new(23.6, 15.6, 23.6), Enum.Material.Air)

	for _, segT in ipairs(segTerrainMenara) do
		local aT, bT, halfW = segT[1], segT[2], segT[3] or 2.8
		local steps = math.max(4, math.ceil((bT - aT).Magnitude / 3.5))
		for s = 0, steps do
			local pt = aT:Lerp(bT, s / steps)
			local wx, wy, wz = pusatX + pt.X, pt.Y, pt.Z
			local reg = Region3.new(Vector3.new(wx - halfW, wy - 6.0, wz - halfW), Vector3.new(wx + halfW, wy + 6.0, wz + halfW)):ExpandToGrid(4)
			terrain:ReplaceMaterial(reg, 4, Enum.Material.Grass, Enum.Material.Ground)
		end
	end
end

function HutanTerrainService.bersihkanTerrainHutan(terrain, pusatX)
	if not terrain or type(pusatX) ~= "number" or pusatX < 2000 then return end
	pcall(function()
		terrain:FillBlock(CFrame.new(pusatX - 180.0, 20.0, -610.0), Vector3.new(1520.0, 180.0, 1840.0), Enum.Material.Air)
	end)
end

return HutanTerrainService
