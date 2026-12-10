local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local pemain = Players.LocalPlayer
local DEVELOPER_USER_ID = 4757974363
local isAdmin = (pemain.UserId == DEVELOPER_USER_ID) or (game.CreatorId > 0 and pemain.UserId == game.CreatorId)
if not isAdmin then
	return
end

local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remoteAdmin = remotes:WaitForChild("AdminTeleport")

local gui = Instance.new("ScreenGui")
gui.Name = "AdminTeleportGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 45
gui.Parent = pemain:WaitForChild("PlayerGui")

-- Tombol buka/tutup di sisi kanan atas layar khusus Admin
local btnToggle = Instance.new("TextButton", gui)
btnToggle.Name = "TombolBukaAdminTP"
btnToggle.AnchorPoint = Vector2.new(1, 0)
btnToggle.Position = UDim2.new(1, -12, 0.21, 0)
btnToggle.Size = UDim2.fromOffset(118, 34)
btnToggle.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
btnToggle.BackgroundTransparency = 0.10
btnToggle.Font = Enum.Font.GothamBold
btnToggle.TextSize = 13
btnToggle.TextColor3 = Color3.fromRGB(255, 224, 146)
btnToggle.Text = "ADMIN TB +"
btnToggle.ZIndex = 60
Instance.new("UICorner", btnToggle).CornerRadius = UDim.new(0, 8)
local stT = Instance.new("UIStroke", btnToggle)
stT.Color = Color3.fromRGB(168, 138, 82); stT.Thickness = 1.4

-- Wadah daftar tombol teleport bisa di-scroll agar tidak pernah terpotong di layar kecil
local menu = Instance.new("ScrollingFrame", gui)
menu.Name = "MenuAdminTP"
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -12, 0.21, 40)
menu.Size = UDim2.new(0, 236, 0.72, 0)
menu.CanvasSize = UDim2.new(0, 0, 0, 0)
menu.AutomaticCanvasSize = Enum.AutomaticSize.None
menu.ScrollBarThickness = 6
menu.ScrollBarImageColor3 = Color3.fromRGB(196, 174, 120)
menu.ScrollingDirection = Enum.ScrollingDirection.Y
menu.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
menu.BackgroundTransparency = 0.10
menu.BorderSizePixel = 0
menu.Visible = false
menu.ZIndex = 60
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 10)
local scMenu = Instance.new("UISizeConstraint", menu)
scMenu.MaxSize = Vector2.new(236, 460)
local stM = Instance.new("UIStroke", menu)
stM.Color = Color3.fromRGB(122, 108, 78); stM.Thickness = 1.5

local layout = Instance.new("UIListLayout", menu)
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local pad = Instance.new("UIPadding", menu)
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 10)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 12)

local daftarTujuan = {
	{ label = "Terbang [V]: OFF", aksi = "terbang", warna = Color3.fromRGB(92, 52, 128) },
	{ label = "Tembus [N]: OFF", aksi = "tembus", warna = Color3.fromRGB(48, 86, 118) },
	{ label = "Hilang Ava [H]: OFF", aksi = "hilang_ava", warna = Color3.fromRGB(72, 54, 108) },
	{ label = "Cuaca [M]: Normal", aksi = "waktu", warna = Color3.fromRGB(58, 74, 96) },
}

-- Sistem Terbang Admin (WASD + Space naik + Shift/Ctrl turun)
local sedangTerbang = false
local koneksiTerbang = nil
local bvTerbang = nil
local bgTerbang = nil
local btnTerbangRef = nil

local function aturTerbang(aktif)
	sedangTerbang = aktif
	if btnTerbangRef then
		btnTerbangRef.Text = sedangTerbang and "Terbang [V]: ON" or "Terbang [V]: OFF"
		btnTerbangRef.BackgroundColor3 = sedangTerbang and Color3.fromRGB(46, 138, 86) or Color3.fromRGB(92, 52, 128)
	end
	if koneksiTerbang then koneksiTerbang:Disconnect(); koneksiTerbang = nil end
	if bvTerbang and bvTerbang.Parent then bvTerbang:Destroy() end
	if bgTerbang and bgTerbang.Parent then bgTerbang:Destroy() end
	bvTerbang, bgTerbang = nil, nil

	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if not aktif then
		if hum then hum.PlatformStand = false end
		return
	end
	if not hrp or not hum then return end

	hum.PlatformStand = true
	bvTerbang = Instance.new("BodyVelocity")
	bvTerbang.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	bvTerbang.Velocity = Vector3.zero
	bvTerbang.Parent = hrp

	bgTerbang = Instance.new("BodyGyro")
	bgTerbang.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	bgTerbang.P = 18000
	bgTerbang.CFrame = hrp.CFrame
	bgTerbang.Parent = hrp

	koneksiTerbang = RunService.RenderStepped:Connect(function()
		if not sedangTerbang or not hrp.Parent then
			aturTerbang(false)
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local arah = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then arah += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then arah -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then arah += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then arah -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then arah += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then arah -= Vector3.new(0, 1, 0) end
		local kecepatan = UserInputService:IsKeyDown(Enum.KeyCode.Q) and 110 or 58
		bvTerbang.Velocity = (arah.Magnitude > 0.01) and (arah.Unit * kecepatan) or Vector3.zero
		bgTerbang.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z))
	end)
end

-- Sistem Tembus Objek / Noclip Admin (tekan tombol atau [N])
local sedangTembus = false
local koneksiTembus = nil
local btnTembusRef = nil

local function aturTembus(aktif)
	sedangTembus = (aktif == true)
	if btnTembusRef then
		btnTembusRef.Text = sedangTembus and "Tembus [N]: ON" or "Tembus [N]: OFF"
		btnTembusRef.BackgroundColor3 = sedangTembus and Color3.fromRGB(46, 138, 86) or Color3.fromRGB(48, 86, 118)
	end
	if koneksiTembus then
		koneksiTembus:Disconnect()
		koneksiTembus = nil
	end
	if not sedangTembus then
		local kar = pemain.Character
		if kar then
			for _, nama in ipairs({ "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso", "Head" }) do
				local pt = kar:FindFirstChild(nama)
				if pt and pt:IsA("BasePart") then
					pt.CanCollide = true
				end
			end
		end
		return
	end
	koneksiTembus = RunService.Stepped:Connect(function()
		if not sedangTembus then return end
		local kar = pemain.Character
		if not kar then return end
		for _, d in ipairs(kar:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then
				d.CanCollide = false
			end
		end
	end)
end

-- Sistem Ubah Siang / Malam Admin (Normal -> Siang Terang -> Malam -> Normal, atau tekan [M])
local modeWaktuAdmin = 0 -- 0 = Normal (ikut cerita), 1 = Siang Terang, 2 = Malam
local koneksiWaktuAdmin = nil
local btnWaktuRef = nil
local cadanganLighting = nil

local function simpanCadanganLighting()
	if cadanganLighting then return end
	local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
	cadanganLighting = {
		ClockTime = Lighting.ClockTime,
		Brightness = Lighting.Brightness,
		ExposureCompensation = Lighting.ExposureCompensation,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top,
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		AtmosDensity = atmos and atmos.Density or nil,
		AtmosHaze = atmos and atmos.Haze or nil,
		AtmosColor = atmos and atmos.Color or nil,
		AtmosDecay = atmos and atmos.Decay or nil,
	}
end

local function terapkanLightingAdmin()
	local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
	if modeWaktuAdmin == 1 then
		-- Mode SIANG TERANG (mudah mengecek seluruh map, hutan, jembatan, menara, dan desa tanpa kabut gelap)
		Lighting.ClockTime = 13.5
		Lighting.Brightness = 2.4
		Lighting.ExposureCompensation = 0.25
		Lighting.Ambient = Color3.fromRGB(148, 156, 168)
		Lighting.OutdoorAmbient = Color3.fromRGB(172, 182, 196)
		Lighting.ColorShift_Top = Color3.fromRGB(255, 252, 240)
		Lighting.FogStart = 4000
		Lighting.FogEnd = 25000
		Lighting.FogColor = Color3.fromRGB(185, 212, 238)
		if atmos then
			atmos.Density = 0.04
			atmos.Haze = 0
			atmos.Color = Color3.fromRGB(190, 216, 242)
			atmos.Decay = Color3.fromRGB(160, 188, 215)
		end
	elseif modeWaktuAdmin == 2 then
		-- Mode MALAM (gelap atmosferik horor dengan jarak pandang jelas)
		Lighting.ClockTime = 3.28
		Lighting.Brightness = 0.28
		Lighting.ExposureCompensation = -0.05
		Lighting.Ambient = Color3.fromRGB(12, 16, 26)
		Lighting.OutdoorAmbient = Color3.fromRGB(18, 24, 38)
		Lighting.ColorShift_Top = Color3.fromRGB(36, 52, 84)
		Lighting.FogStart = 450
		Lighting.FogEnd = 2800
		Lighting.FogColor = Color3.fromRGB(8, 11, 18)
		if atmos then
			atmos.Density = 0.14
			atmos.Haze = 0.45
			atmos.Color = Color3.fromRGB(14, 20, 34)
			atmos.Decay = Color3.fromRGB(6, 9, 16)
		end
	end
end

local function putarModeWaktuAdmin()
	if modeWaktuAdmin == 0 then
		simpanCadanganLighting()
		modeWaktuAdmin = 1
	elseif modeWaktuAdmin == 1 then
		modeWaktuAdmin = 2
	else
		modeWaktuAdmin = 0
	end

	if koneksiWaktuAdmin then
		koneksiWaktuAdmin:Disconnect()
		koneksiWaktuAdmin = nil
	end

	if modeWaktuAdmin == 1 then
		if btnWaktuRef then
			btnWaktuRef.Text = "Cuaca [M]: SIANG"
			btnWaktuRef.BackgroundColor3 = Color3.fromRGB(196, 134, 32)
		end
		terapkanLightingAdmin()
		koneksiWaktuAdmin = RunService.RenderStepped:Connect(terapkanLightingAdmin)
	elseif modeWaktuAdmin == 2 then
		if btnWaktuRef then
			btnWaktuRef.Text = "Cuaca [M]: MALAM"
			btnWaktuRef.BackgroundColor3 = Color3.fromRGB(36, 54, 112)
		end
		terapkanLightingAdmin()
		koneksiWaktuAdmin = RunService.RenderStepped:Connect(terapkanLightingAdmin)
	else
		if btnWaktuRef then
			btnWaktuRef.Text = "Cuaca [M]: Normal"
			btnWaktuRef.BackgroundColor3 = Color3.fromRGB(58, 74, 96)
		end
		if cadanganLighting then
			Lighting.ClockTime = cadanganLighting.ClockTime
			Lighting.Brightness = cadanganLighting.Brightness
			Lighting.ExposureCompensation = cadanganLighting.ExposureCompensation
			Lighting.Ambient = cadanganLighting.Ambient
			Lighting.OutdoorAmbient = cadanganLighting.OutdoorAmbient
			Lighting.ColorShift_Top = cadanganLighting.ColorShift_Top
			Lighting.FogStart = cadanganLighting.FogStart
			Lighting.FogEnd = cadanganLighting.FogEnd
			Lighting.FogColor = cadanganLighting.FogColor
			local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmos and cadanganLighting.AtmosDensity then
				atmos.Density = cadanganLighting.AtmosDensity
				atmos.Haze = cadanganLighting.AtmosHaze
				atmos.Color = cadanganLighting.AtmosColor
				atmos.Decay = cadanganLighting.AtmosDecay
			end
			cadanganLighting = nil
		end
	end
end

-- Sistem Hilang Avatar Admin (tak terlihat oleh setan/musuh untuk testing, tekan tombol atau [H])
local sedangHilangAva = false
local btnHilangAvaRef = nil

local function perbaruiTombolHilangAva()
	if btnHilangAvaRef then
		btnHilangAvaRef.Text = sedangHilangAva and "Hilang Ava [H]: ON" or "Hilang Ava [H]: OFF"
		btnHilangAvaRef.BackgroundColor3 = sedangHilangAva and Color3.fromRGB(46, 138, 86) or Color3.fromRGB(72, 54, 108)
	end
end

local function aturHilangAva(aktif)
	sedangHilangAva = (aktif == true)
	perbaruiTombolHilangAva()
	remoteAdmin:FireServer("hilang_ava", sedangHilangAva)
end

pemain:GetAttributeChangedSignal("AdminTakTerlihat"):Connect(function()
	sedangHilangAva = (pemain:GetAttribute("AdminTakTerlihat") == true)
	perbaruiTombolHilangAva()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.V then
		aturTerbang(not sedangTerbang)
	elseif input.KeyCode == Enum.KeyCode.N then
		aturTembus(not sedangTembus)
	elseif input.KeyCode == Enum.KeyCode.H then
		aturHilangAva(not sedangHilangAva)
	elseif input.KeyCode == Enum.KeyCode.M then
		putarModeWaktuAdmin()
	end
end)

pemain.CharacterAdded:Connect(function()
	aturTerbang(false)
	aturTembus(false)
end)

local daftarBab = {
	{ label = "Bab 1 · Lobi Stasiun", aksi = "bab_1" },
	{ label = "Bab 2 · Kereta Berangkat", aksi = "bab_2" },
	{ label = "Bab 3 · Gerbong Terlepas", aksi = "bab_3" },
	{ label = "Bab 4 · Pos KM 20 & 0417", aksi = "bab_4" },
	{ label = "Bab 5 · Penampakan & Petugas", aksi = "bab_5" },
	{ label = "Bab 6 · Selimut & Ketindihan", aksi = "bab_6" },
	{ label = "Bab 7 · Bangun 17.30 & Surat", aksi = "bab_7" },
	{ label = "Bab 8 · Menara & Kunci", aksi = "bab_8" },
	{ label = "Bab 9 · Ruang Bawah & PIN", aksi = "bab_9" },
	{ label = "Bab 10 · Kotak & Surat Lantai 2", aksi = "bab_10" },
	{ label = "Bab 11 · Gorong-Gorong & Selokan", aksi = "bab_11" },
	{ label = "Bab 12 · Aula 4 Ruang & Genangan", aksi = "bab_12" },
	{ label = "Bab 13 · Ruang Pengawas & Denah", aksi = "bab_13" },
	{ label = "Bab 14 · Labirin 6 Generator", aksi = "bab_14" },
	{ label = "Bab 15 · Generator Terakhir (5/6)", aksi = "bab_15" },
	{ label = "Bab 16 · Bengkel B-03 (Relai)", aksi = "bab_16" },
	{ label = "Bab 17 · Puncak Menara & Pemancar", aksi = "bab_17" },
	{ label = "Bab 18 · Telepon 0417 & Tamat", aksi = "bab_18" },
}

-- Tombol Dropdown "Bab" yang langsung memunculkan seluruh Bab 1..18 lengkap
local babTerbuka = false
local btnBab = Instance.new("TextButton", menu)
btnBab.Name = "TombolDropdownBab"
btnBab.LayoutOrder = 0
btnBab.Size = UDim2.new(1, 0, 0, 31)
btnBab.BackgroundColor3 = Color3.fromRGB(142, 96, 36)
btnBab.Font = Enum.Font.GothamBold
btnBab.TextSize = 13
btnBab.TextColor3 = Color3.fromRGB(255, 242, 206)
btnBab.Text = "Bab > (1-18)"
btnBab.ZIndex = 61
Instance.new("UICorner", btnBab).CornerRadius = UDim.new(0, 6)

local wadahBab = Instance.new("Frame", menu)
wadahBab.Name = "DaftarSeluruhBab"
wadahBab.LayoutOrder = 1
wadahBab.Size = UDim2.new(1, 0, 0, 0)
wadahBab.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
wadahBab.BackgroundTransparency = 0.15
wadahBab.BorderSizePixel = 0
wadahBab.ClipsDescendants = true
wadahBab.Visible = false
wadahBab.ZIndex = 60
Instance.new("UICorner", wadahBab).CornerRadius = UDim.new(0, 6)
local layBab = Instance.new("UIListLayout", wadahBab)
layBab.Padding = UDim.new(0, 4)
layBab.SortOrder = Enum.SortOrder.LayoutOrder
local padBab = Instance.new("UIPadding", wadahBab)
padBab.PaddingTop = UDim.new(0, 5)
padBab.PaddingBottom = UDim.new(0, 5)
padBab.PaddingLeft = UDim.new(0, 5)
padBab.PaddingRight = UDim.new(0, 5)

for iBab, itemBab in ipairs(daftarBab) do
	local bb = Instance.new("TextButton", wadahBab)
	bb.Name = "BTN_" .. itemBab.aksi
	bb.LayoutOrder = iBab
	bb.Size = UDim2.new(1, 0, 0, 26)
	bb.ClipsDescendants = true
	bb.BackgroundColor3 = (iBab >= 17) and Color3.fromRGB(38, 92, 66)
		or ((iBab >= 13) and Color3.fromRGB(88, 44, 48)
		or ((iBab >= 9) and Color3.fromRGB(56, 46, 74) or Color3.fromRGB(40, 52, 68)))
	bb.Font = Enum.Font.GothamMedium
	bb.TextSize = 11
	bb.TextTruncate = Enum.TextTruncate.AtEnd
	bb.TextXAlignment = Enum.TextXAlignment.Left
	bb.TextColor3 = Color3.fromRGB(242, 236, 222)
	bb.Text = "  " .. itemBab.label
	bb.ZIndex = 62
	Instance.new("UICorner", bb).CornerRadius = UDim.new(0, 5)
	bb.Activated:Connect(function()
		remoteAdmin:FireServer(itemBab.aksi)
	end)
end

local function perbaruiCanvasMenuAdmin()
	local tinggiBab = babTerbuka and (#daftarBab * 30 + 12) or 0
	wadahBab.Size = UDim2.new(1, 0, 0, tinggiBab)
	task.defer(function()
		menu.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 26)
	end)
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	menu.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 26)
end)

btnBab.Activated:Connect(function()
	babTerbuka = not babTerbuka
	wadahBab.Visible = babTerbuka
	btnBab.Text = babTerbuka and "Bab v (1-18)" or "Bab > (1-18)"
	perbaruiCanvasMenuAdmin()
end)
perbaruiCanvasMenuAdmin()

for idx, item in ipairs(daftarTujuan) do
	local b = Instance.new("TextButton", menu)
	b.Name = "TP_" .. item.aksi
	b.LayoutOrder = idx + 10
	b.Size = UDim2.new(1, 0, 0, 29)
	b.BackgroundColor3 = item.warna
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(244, 240, 232)
	b.Text = item.label
	b.ZIndex = 61
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	if item.aksi == "terbang" then btnTerbangRef = b end
	if item.aksi == "tembus" then btnTembusRef = b end
	if item.aksi == "hilang_ava" then btnHilangAvaRef = b end
	if item.aksi == "waktu" then btnWaktuRef = b end

	b.Activated:Connect(function()
		if item.aksi == "terbang" then
			aturTerbang(not sedangTerbang)
		elseif item.aksi == "tembus" then
			aturTembus(not sedangTembus)
		elseif item.aksi == "hilang_ava" then
			aturHilangAva(not sedangHilangAva)
		elseif item.aksi == "waktu" then
			putarModeWaktuAdmin()
		else
			remoteAdmin:FireServer(item.aksi)
		end
	end)
end

-- Baris Atur Kemenangan Developer (ketik angka berapa saja lalu klik Set / Enter)
local barisMenang = Instance.new("Frame", menu)
barisMenang.Name = "BarisAturMenang"
barisMenang.LayoutOrder = 50
barisMenang.Size = UDim2.new(1, 0, 0, 30)
barisMenang.BackgroundTransparency = 1
barisMenang.ZIndex = 61

local inputMenang = Instance.new("TextBox", barisMenang)
inputMenang.Name = "InputMenang"
inputMenang.Size = UDim2.new(1, -54, 1, 0)
inputMenang.Position = UDim2.fromOffset(0, 0)
inputMenang.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
inputMenang.BorderSizePixel = 0
inputMenang.Font = Enum.Font.GothamMedium
inputMenang.TextSize = 12
inputMenang.TextColor3 = Color3.fromRGB(244, 240, 232)
inputMenang.PlaceholderText = "Set Menang..."
inputMenang.PlaceholderColor3 = Color3.fromRGB(150, 156, 168)
inputMenang.Text = ""
inputMenang.ClearTextOnFocus = false
inputMenang.ZIndex = 62
Instance.new("UICorner", inputMenang).CornerRadius = UDim.new(0, 6)

local btnSetMenang = Instance.new("TextButton", barisMenang)
btnSetMenang.Name = "TombolSetMenang"
btnSetMenang.Size = UDim2.fromOffset(48, 30)
btnSetMenang.Position = UDim2.new(1, -48, 0, 0)
btnSetMenang.BackgroundColor3 = Color3.fromRGB(142, 108, 42)
btnSetMenang.BorderSizePixel = 0
btnSetMenang.Font = Enum.Font.GothamBold
btnSetMenang.TextSize = 12
btnSetMenang.TextColor3 = Color3.fromRGB(255, 248, 232)
btnSetMenang.Text = "Set"
btnSetMenang.ZIndex = 62
Instance.new("UICorner", btnSetMenang).CornerRadius = UDim.new(0, 6)

local function kirimAturMenang()
	local angka = tonumber(inputMenang.Text)
	if angka == nil then return end
	remoteAdmin:FireServer("atur_menang", math.max(0, math.floor(angka)))
end

btnSetMenang.Activated:Connect(kirimAturMenang)
inputMenang.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		kirimAturMenang()
	end
end)

-- Baris Ganti Nama Tag Developer (ketik nama bebas lalu klik Ubah / Enter; kosong = reset ke DEVELOPER)
local barisTagDev = Instance.new("Frame", menu)
barisTagDev.Name = "BarisGantiTagDev"
barisTagDev.LayoutOrder = 51
barisTagDev.Size = UDim2.new(1, 0, 0, 30)
barisTagDev.BackgroundTransparency = 1
barisTagDev.ZIndex = 61

local inputTagDev = Instance.new("TextBox", barisTagDev)
inputTagDev.Name = "InputTagDev"
inputTagDev.Size = UDim2.new(1, -54, 1, 0)
inputTagDev.Position = UDim2.fromOffset(0, 0)
inputTagDev.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
inputTagDev.BorderSizePixel = 0
inputTagDev.Font = Enum.Font.GothamMedium
inputTagDev.TextSize = 12
inputTagDev.TextColor3 = Color3.fromRGB(244, 240, 232)
inputTagDev.PlaceholderText = "Tag Dev..."
inputTagDev.PlaceholderColor3 = Color3.fromRGB(150, 156, 168)
inputTagDev.Text = ""
inputTagDev.ClearTextOnFocus = false
inputTagDev.ZIndex = 62
Instance.new("UICorner", inputTagDev).CornerRadius = UDim.new(0, 6)

local btnUbahTag = Instance.new("TextButton", barisTagDev)
btnUbahTag.Name = "TombolUbahTag"
btnUbahTag.Size = UDim2.fromOffset(48, 30)
btnUbahTag.Position = UDim2.new(1, -48, 0, 0)
btnUbahTag.BackgroundColor3 = Color3.fromRGB(58, 108, 138)
btnUbahTag.BorderSizePixel = 0
btnUbahTag.Font = Enum.Font.GothamBold
btnUbahTag.TextSize = 12
btnUbahTag.TextColor3 = Color3.fromRGB(255, 248, 232)
btnUbahTag.Text = "Ubah"
btnUbahTag.ZIndex = 62
Instance.new("UICorner", btnUbahTag).CornerRadius = UDim.new(0, 6)

local function kirimGantiTag()
	remoteAdmin:FireServer("ganti_tag_admin", inputTagDev.Text)
end

btnUbahTag.Activated:Connect(kirimGantiTag)
inputTagDev.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		kirimGantiTag()
	end
end)

btnToggle.Activated:Connect(function()
	menu.Visible = not menu.Visible
	btnToggle.Text = menu.Visible and "ADMIN TB -" or "ADMIN TB +"
end)
