-- Mengatur kamera bebas di Lobi, kunci First-Person penuh sepanjang Chapter 1,
-- serta memberikan 1x peringatan saat pemain menekan Respawn/Reset di tengah permainan (karena akan kembali ke Lobi)
-- dan membuka kunci kamera ke Third-Person (bisa melihat karakter lagi) begitu kembali ke Lobi.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")
local modeFirstPerson = false
local sudahDiLuarLobiSejakKunci = false
local waktuMulaiFirstPerson = 0

local MIN_ZOOM_LOBI = 0.5
local MAX_ZOOM_LOBI = 128
local ZOOM_AWAL_LOBI = 6.2

local function apakahPosisiDiLobi()
	local kar = pemain.Character
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not hrp then return true end
	local pos = hrp.Position
	return pos.X >= 45 and pos.X <= 148 and pos.Z >= -118 and pos.Z <= 42
end

local function sedangDalamPermainan()
	if modeFirstPerson then return true end
	if _G._SedangDalamPerjalananChapter1 == true then return true end
	if pemain:GetAttribute("DalamRombongan") == true then return true end
	if not apakahPosisiDiLobi() then return true end
	return false
end

local tokenZoomLobi = 0
local sedangTerapkanFirstPerson = false
local snapArahPaksa = nil
local snapSisaFrame = 0

local function terapkanFirstPerson(paksaSnap, paksaCustom, arahPandangTarget)
	if sedangTerapkanFirstPerson then return end
	sedangTerapkanFirstPerson = true
	tokenZoomLobi += 1
	pemain.CameraMinZoomDistance = 0.5
	pemain.CameraMaxZoomDistance = 0.5
	pemain.CameraMode = Enum.CameraMode.LockFirstPerson

	local cam = workspace.CurrentCamera
	local kar = pemain.Character
	local head = kar and kar:FindFirstChild("Head")
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")

	local arahTargetUnit = nil
	if typeof(arahPandangTarget) == "Vector3" and arahPandangTarget.Magnitude > 0.001 then
		local horiz = Vector3.new(arahPandangTarget.X, 0, arahPandangTarget.Z)
		arahTargetUnit = (horiz.Magnitude > 0.001) and horiz.Unit or arahPandangTarget.Unit
		snapArahPaksa = arahTargetUnit
		snapSisaFrame = 4
		if hrp and hrp:IsA("BasePart") then
			hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + arahTargetUnit)
		end
	end

	if paksaCustom and cam then
		if kar then
			for _, bp in ipairs(kar:GetDescendants()) do
				if bp:IsA("BasePart") then
					bp.LocalTransparencyModifier = 1
				end
			end
		end
		if hum then
			cam.CameraSubject = hum
		end
		local titikMata = (head and head:IsA("BasePart") and head.Position)
			or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0)))
		if titikMata then
			local look = arahTargetUnit
			if not look then
				look = (hrp and hrp.CFrame.LookVector) or cam.CFrame.LookVector
			end
			look = (look.Magnitude > 0.001) and look.Unit or Vector3.new(0, 0, -1)
			local cfMata = CFrame.lookAt(titikMata, titikMata + look)
			cam.CFrame = cfMata
			cam.Focus = cfMata
		end
		cam.CameraType = Enum.CameraType.Custom
	end

	if paksaSnap and cam and (paksaCustom or cam.CameraType == Enum.CameraType.Custom) then
		if hum and cam.CameraSubject ~= hum then
			cam.CameraSubject = hum
		end
		local titikMata = (head and head:IsA("BasePart") and head.Position)
			or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0)))
		if titikMata then
			local look = arahTargetUnit
			if not look then
				look = (hrp and hrp.CFrame.LookVector) or cam.CFrame.LookVector
			end
			if look.Magnitude > 0.001 then
				look = look.Unit
			else
				look = Vector3.new(0, 0, -1)
			end
			local cfMata = CFrame.lookAt(titikMata, titikMata + look)
			cam.CFrame = cfMata
			cam.Focus = cfMata
		end
	end
	sedangTerapkanFirstPerson = false
end

local function terapkanKameraBebasLobi(paksaZoomKeluar)
	tokenZoomLobi += 1
	local myToken = tokenZoomLobi

	pemain.CameraMode = Enum.CameraMode.Classic
	pemain.CameraMaxZoomDistance = MAX_ZOOM_LOBI

	local cam = workspace.CurrentCamera
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then
			cam.CameraSubject = hum
		end
	end

	if paksaZoomKeluar ~= false then
		-- Tempatkan kamera di jarak Third-Person yang aman di dalam bangunan lobi (tidak pernah menembus dinding belakang HallDindingSelatan!)
		local jarakKam = ZOOM_AWAL_LOBI
		local tinggiKam = 2.4
		if hrp and kar then
			local look = hrp.CFrame.LookVector
			local titikKepala = hrp.Position + Vector3.new(0, 1.6, 0)
			local arahMundur = (-look * ZOOM_AWAL_LOBI) + Vector3.new(0, tinggiKam - 1.6, 0)
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { kar }
			local hasil = workspace:Raycast(titikKepala, arahMundur, rp)
			if hasil and hasil.Distance then
				jarakKam = math.clamp(hasil.Distance * 0.78, 2.0, ZOOM_AWAL_LOBI)
			end
			local arahUnit = (arahMundur.Magnitude > 0.001) and arahMundur.Unit or -look
			local posKam = titikKepala + arahUnit * jarakKam
			if cam then
				cam.CFrame = CFrame.lookAt(posKam, hrp.Position + Vector3.new(0, 1.5, 0))
			end
		end
		local minSementara = math.clamp(jarakKam - 0.8, MIN_ZOOM_LOBI, 3.8)
		pemain.CameraMinZoomDistance = minSementara
		task.delay(0.18, function()
			if tokenZoomLobi == myToken and not modeFirstPerson then
				pemain.CameraMinZoomDistance = MIN_ZOOM_LOBI
			end
		end)
	else
		pemain.CameraMinZoomDistance = MIN_ZOOM_LOBI
	end
end

local temanTersembunyiCutscene = false

local function sinkronSembunyiTemanCutscene(cam)
	local sedangCutsceneChapter1 = modeFirstPerson and (_G._KameraDudukKeretaAktif == true) and cam and (cam.CameraType == Enum.CameraType.Scriptable)
	if sedangCutsceneChapter1 then
		temanTersembunyiCutscene = true
		if _G._SembunyikanAvatarTemanLokal then
			_G._SembunyikanAvatarTemanLokal(true)
		end
	elseif temanTersembunyiCutscene then
		temanTersembunyiCutscene = false
		if _G._SembunyikanAvatarTemanLokal then
			_G._SembunyikanAvatarTemanLokal(false)
		end
	end
end

local function aturKameraFirstPerson(aktif, opsi)
	modeFirstPerson = (aktif == true)
	_G._ModeFirstPersonChapter1 = modeFirstPerson
	if modeFirstPerson then
		waktuMulaiFirstPerson = os.clock()
		if not apakahPosisiDiLobi() then
			sudahDiLuarLobiSejakKunci = true
		end
		local paksaCustom = type(opsi) == "table" and opsi.paksaCustom == true
		local arahPandang = type(opsi) == "table" and opsi.arahPandang or nil
		terapkanFirstPerson(true, paksaCustom, arahPandang)
	else
		sudahDiLuarLobiSejakKunci = false
		_G._SedangDalamPerjalananChapter1 = false
		_G._KameraDudukKeretaAktif = false
		if _G._AturKursorBebasCtrl then
			_G._AturKursorBebasCtrl(false)
		end
		terapkanKameraBebasLobi(true)
	end
	sinkronSembunyiTemanCutscene(workspace.CurrentCamera)
end

_G._AturKameraFirstPerson = aturKameraFirstPerson

-- Mulai di lobi dengan kamera bebas normal (Third-Person)
terapkanKameraBebasLobi(false)

-- ============================================================================
-- KURSOR BEBAS DENGAN TOMBOL CTRL (Tekan LeftCtrl / RightCtrl untuk toggle bebas klik di First-Person)
-- ============================================================================
local kursorBebasCtrl = false

local guiKursorCtrl = Instance.new("ScreenGui")
guiKursorCtrl.Name = "KursorBebasCtrlGui"
guiKursorCtrl.IgnoreGuiInset = true
guiKursorCtrl.ResetOnSpawn = false
guiKursorCtrl.DisplayOrder = 115
guiKursorCtrl.Parent = playerGui

-- Tombol Modal ukuran 0x0: membuka kunci kursor First-Person Roblox tanpa menghalangi klik pada tombol/objek apa pun
local tombolModalCtrl = Instance.new("TextButton", guiKursorCtrl)
tombolModalCtrl.Name = "PenahanModalCtrl"
tombolModalCtrl.Size = UDim2.fromOffset(0, 0)
tombolModalCtrl.Position = UDim2.fromOffset(0, 0)
tombolModalCtrl.BackgroundTransparency = 1
tombolModalCtrl.BorderSizePixel = 0
tombolModalCtrl.Text = ""
tombolModalCtrl.AutoButtonColor = false
tombolModalCtrl.Active = false
tombolModalCtrl.Modal = true
tombolModalCtrl.Visible = false

local function aturKursorBebasCtrl(aktif)
	kursorBebasCtrl = (aktif == true)
	tombolModalCtrl.Visible = kursorBebasCtrl
	if kursorBebasCtrl then
		UserInputService.MouseIconEnabled = true
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end
_G._AturKursorBebasCtrl = aturKursorBebasCtrl

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		if UserInputService:GetFocusedTextBox() then return end
		aturKursorBebasCtrl(not kursorBebasCtrl)
	end
end)

-- ============================================================================
-- MODAL PERINGATAN 1X SAAT PEMAIN MENEKAN RESPAWN / RESET DI TENGAH PERMAINAN
-- ============================================================================
local guiRespawn = Instance.new("ScreenGui")
guiRespawn.Name = "PeringatanRespawnGui"
guiRespawn.IgnoreGuiInset = true
guiRespawn.ResetOnSpawn = false
guiRespawn.DisplayOrder = 120
guiRespawn.Parent = playerGui

local penahanKursor = Instance.new("TextButton", guiRespawn)
penahanKursor.Name = "PenahanKursorRespawn"
penahanKursor.Size = UDim2.fromScale(1, 1)
penahanKursor.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
penahanKursor.BackgroundTransparency = 0.45
penahanKursor.BorderSizePixel = 0
penahanKursor.Text = ""
penahanKursor.AutoButtonColor = false
penahanKursor.Modal = true
penahanKursor.Visible = false
penahanKursor.ZIndex = 120

local kartuPeringatan = Instance.new("Frame", penahanKursor)
kartuPeringatan.Name = "KartuPeringatanRespawn"
kartuPeringatan.AnchorPoint = Vector2.new(0.5, 0.5)
kartuPeringatan.Position = UDim2.fromScale(0.5, 0.5)
kartuPeringatan.Size = UDim2.fromOffset(480, 235)
kartuPeringatan.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
kartuPeringatan.BorderSizePixel = 0
kartuPeringatan.ZIndex = 121
Instance.new("UICorner", kartuPeringatan).CornerRadius = UDim.new(0, 12)
local stKartu = Instance.new("UIStroke", kartuPeringatan)
stKartu.Color = Color3.fromRGB(225, 58, 48)
stKartu.Thickness = 2.2

local lblJudulP = Instance.new("TextLabel", kartuPeringatan)
lblJudulP.Size = UDim2.new(1, -32, 0, 36)
lblJudulP.Position = UDim2.fromOffset(16, 16)
lblJudulP.BackgroundTransparency = 1
lblJudulP.Font = Enum.Font.GothamBlack
lblJudulP.TextSize = 22
lblJudulP.TextColor3 = Color3.fromRGB(255, 92, 82)
lblJudulP.Text = "PERINGATAN RESPAWN"
lblJudulP.ZIndex = 122

local lblIsiP = Instance.new("TextLabel", kartuPeringatan)
lblIsiP.Size = UDim2.new(1, -40, 0, 96)
lblIsiP.Position = UDim2.fromOffset(20, 58)
lblIsiP.BackgroundTransparency = 1
lblIsiP.Font = Enum.Font.GothamSemibold
lblIsiP.TextSize = 18
lblIsiP.TextWrapped = true
lblIsiP.TextColor3 = Color3.fromRGB(238, 240, 246)
lblIsiP.Text = "Jika kamu respawn sekarang, perjalananmu akan dihentikan dan kamu akan langsung kembali ke Lobi Stasiun.\n\nYakin ingin respawn dan kembali ke Lobi?"
lblIsiP.ZIndex = 122

local btnBatalP = Instance.new("TextButton", kartuPeringatan)
btnBatalP.Size = UDim2.fromOffset(195, 44)
btnBatalP.Position = UDim2.new(0, 24, 1, -60)
btnBatalP.BackgroundColor3 = Color3.fromRGB(46, 52, 66)
btnBatalP.Font = Enum.Font.GothamBold
btnBatalP.TextSize = 17
btnBatalP.TextColor3 = Color3.fromRGB(236, 240, 248)
btnBatalP.Text = "Batal (Lanjut Main)"
btnBatalP.Modal = true
btnBatalP.ZIndex = 123
Instance.new("UICorner", btnBatalP).CornerRadius = UDim.new(0, 8)

local btnYaP = Instance.new("TextButton", kartuPeringatan)
btnYaP.Size = UDim2.fromOffset(215, 44)
btnYaP.Position = UDim2.new(1, -239, 1, -60)
btnYaP.BackgroundColor3 = Color3.fromRGB(196, 38, 34)
btnYaP.Font = Enum.Font.GothamBold
btnYaP.TextSize = 17
btnYaP.TextColor3 = Color3.fromRGB(255, 248, 246)
btnYaP.Text = "Ya, Kembali ke Lobi"
btnYaP.Modal = true
btnYaP.ZIndex = 123
Instance.new("UICorner", btnYaP).CornerRadius = UDim.new(0, 8)

local sudahDiperingatkanRespawn = false

local function eksekusiRespawnKeLobi()
	penahanKursor.Visible = false
	sudahDiperingatkanRespawn = false
	aturKameraFirstPerson(false)
	local remotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
	local remStatus = remotes and remotes:FindFirstChild("StatusKeberangkatan")
	if remStatus then
		remStatus:FireServer("respawn_kembali_lobi")
	end
end

btnBatalP.Activated:Connect(function()
	penahanKursor.Visible = false
	sudahDiperingatkanRespawn = false
end)

btnYaP.Activated:Connect(function()
	eksekusiRespawnKeLobi()
end)

-- Fitur respawn/reset dinonaktifkan sepenuhnya agar klik Respawn tidak melakukan apa-apa
local resetBindable = Instance.new("BindableEvent")
resetBindable.Event:Connect(function()
	-- No-op: tetap lanjut game
end)

task.spawn(function()
	for _ = 1, 30 do
		local ok = pcall(function()
			StarterGui:SetCore("ResetButtonCallback", false)
		end)
		if ok then break end
		task.wait(0.5)
	end
end)

local lastCam = nil
local camTypeConn = nil

local function hubungkanKamera(cam)
	if cam == lastCam then return end
	lastCam = cam
	if camTypeConn then
		camTypeConn:Disconnect()
		camTypeConn = nil
	end
	if not cam then return end
	camTypeConn = cam:GetPropertyChangedSignal("CameraType"):Connect(function()
		if modeFirstPerson and cam.CameraType == Enum.CameraType.Custom and not sedangTerapkanFirstPerson then
			-- Pastikan sudah terkunci First-Person segera saat keluar dari cutscene Scriptable
			terapkanFirstPerson(true, false, snapArahPaksa)
		end
		sinkronSembunyiTemanCutscene(cam)
	end)
end

hubungkanKamera(workspace.CurrentCamera)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	hubungkanKamera(workspace.CurrentCamera)
end)

local function tanganiKarakterMasuk(karBaru)
	if not karBaru then return end
	penahanKursor.Visible = false
	sudahDiperingatkanRespawn = false
	task.spawn(function()
		local hrp = karBaru:WaitForChild("HumanoidRootPart", 5)
		karBaru:WaitForChild("Humanoid", 5)
		local diLobi = true
		if hrp then
			local pos = hrp.Position
			diLobi = (pos.X >= 45 and pos.X <= 148 and pos.Z >= -118 and pos.Z <= 42)
		end
		if diLobi then
			modeFirstPerson = false
			sudahDiLuarLobiSejakKunci = false
			_G._ModeFirstPersonChapter1 = false
			_G._SedangDalamPerjalananChapter1 = false
			_G._KameraDudukKeretaAktif = false
			terapkanKameraBebasLobi(true)
		else
			aturKameraFirstPerson(true, { paksaCustom = true })
		end
	end)
end

pemain.CharacterAdded:Connect(tanganiKarakterMasuk)
if pemain.Character then
	tanganiKarakterMasuk(pemain.Character)
end

pemain:GetAttributeChangedSignal("DalamRombongan"):Connect(function()
	if pemain:GetAttribute("DalamRombongan") ~= true and _G._SedangDalamPerjalananChapter1 ~= true and apakahPosisiDiLobi() then
		modeFirstPerson = false
		sudahDiLuarLobiSejakKunci = false
		_G._ModeFirstPersonChapter1 = false
		_G._KameraDudukKeretaAktif = false
		terapkanKameraBebasLobi(true)
	end
end)

-- Jaga agar zoom/CameraMode tidak pernah lepas sepanjang Chapter 1 (sebelum & sesudah CameraModule:Update),
-- tetapi otomatis buka kunci kamera jika pemain sudah benar-benar kembali berada di Lobi!
RunService:BindToRenderStep("JagaFirstPersonPreCameraChapter1", Enum.RenderPriority.Camera.Value - 1, function()
	if not modeFirstPerson then
		if not apakahPosisiDiLobi() then
			aturKameraFirstPerson(true, { paksaCustom = true })
		else
			return
		end
	end
	if not apakahPosisiDiLobi() then
		sudahDiLuarLobiSejakKunci = true
	elseif sudahDiLuarLobiSejakKunci
		and pemain:GetAttribute("DalamRombongan") ~= true
		and _G._SedangDalamPerjalananChapter1 ~= true
		and (os.clock() - waktuMulaiFirstPerson) > 2.0
	then
		aturKameraFirstPerson(false)
		return
	end
	if pemain.CameraMode ~= Enum.CameraMode.LockFirstPerson then
		pemain.CameraMode = Enum.CameraMode.LockFirstPerson
	end
	if pemain.CameraMinZoomDistance ~= 0.5 then
		pemain.CameraMinZoomDistance = 0.5
	end
	if pemain.CameraMaxZoomDistance ~= 0.5 then
		pemain.CameraMaxZoomDistance = 0.5
	end
	if snapSisaFrame > 0 and snapArahPaksa then
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local head = kar and kar:FindFirstChild("Head")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if cam and cam.CameraType == Enum.CameraType.Custom and hrp then
			local titikMata = (head and head:IsA("BasePart") and head.Position) or (hrp.Position + Vector3.new(0, 1.5, 0))
			local cfMata = CFrame.lookAt(titikMata, titikMata + snapArahPaksa)
			cam.CFrame = cfMata
			cam.Focus = cfMata
			hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + snapArahPaksa)
			snapSisaFrame -= 1
			if snapSisaFrame <= 0 then
				snapArahPaksa = nil
			end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if modeFirstPerson then
		if not apakahPosisiDiLobi() then
			sudahDiLuarLobiSejakKunci = true
		elseif sudahDiLuarLobiSejakKunci
			and pemain:GetAttribute("DalamRombongan") ~= true
			and _G._SedangDalamPerjalananChapter1 ~= true
			and (os.clock() - waktuMulaiFirstPerson) > 2.0
		then
			aturKameraFirstPerson(false)
			return
		end
		if pemain.CameraMode ~= Enum.CameraMode.LockFirstPerson then
			pemain.CameraMode = Enum.CameraMode.LockFirstPerson
		end
		if pemain.CameraMinZoomDistance ~= 0.5 then
			pemain.CameraMinZoomDistance = 0.5
		end
		if pemain.CameraMaxZoomDistance ~= 0.5 then
			pemain.CameraMaxZoomDistance = 0.5
		end
		local cam = workspace.CurrentCamera
		if cam and cam.CameraType == Enum.CameraType.Custom then
			if temanTersembunyiCutscene then
				sinkronSembunyiTemanCutscene(cam)
			end
		elseif cam and cam.CameraType == Enum.CameraType.Scriptable then
			sinkronSembunyiTemanCutscene(cam)
		elseif temanTersembunyiCutscene then
			sinkronSembunyiTemanCutscene(cam)
		end
	elseif temanTersembunyiCutscene then
		sinkronSembunyiTemanCutscene(nil)
	end
	if kursorBebasCtrl then
		UserInputService.MouseIconEnabled = true
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end
end)
