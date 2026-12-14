local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")

local KECEPATAN_JALAN = 12      -- Kecepatan jalan normal / saat kelelahan
local KECEPATAN_LARI = 16       -- Kecepatan sprint (PC: tahan Shift | Mobile: tombol LARI / STOP)
local STAMINA_MAKS = 100
local LAJU_KURANG = 22          -- Habis dalam ~4.5 detik lari terus
local LAJU_ISI = 11             -- Terisi pelan-pelan dalam ~9 detik
local JEDA_ISI = 0.85           -- Jeda singkat sebelum mulai terisi lagi
local AMBANG_PULIH = 30         -- Harus terisi minimal 30% jika sempat habis total

local stamina = STAMINA_MAKS
local kelelahan = false
local tahanLariKeyboard = false
local modeLariMobile = false    -- Status ON (STOP) / OFF (LARI) tombol sprint mobile
local waktuTerakhirLari = 0
local sedangLari = false
local pernahCutscene = false

-- ===== UI BAR STAMINA KHUSUS PC (di mobile disembunyikan; stamina langsung di bulatan tombol!) =====
local gui = Instance.new("ScreenGui")
gui.Name = "SprintStaminaGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 18
gui.Parent = playerGui

local wadah = Instance.new("Frame", gui)
wadah.Name = "WadahStamina"
wadah.AnchorPoint = Vector2.new(0, 1)
wadah.Position = UDim2.new(0, 22, 1, -22)
wadah.Size = UDim2.fromOffset(186, 10)
wadah.BackgroundTransparency = 1

local latarBar = Instance.new("Frame", wadah)
latarBar.Name = "LatarBarStamina"
latarBar.Position = UDim2.fromOffset(0, 0)
latarBar.Size = UDim2.fromScale(1, 1)
latarBar.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
latarBar.BackgroundTransparency = 0.18
latarBar.BorderSizePixel = 0
Instance.new("UICorner", latarBar).CornerRadius = UDim.new(1, 0)
local stBar = Instance.new("UIStroke", latarBar)
stBar.Color = Color3.fromRGB(98, 92, 68)
stBar.Thickness = 1.2

local isiBar = Instance.new("Frame", latarBar)
isiBar.Name = "IsiBarStamina"
isiBar.Size = UDim2.fromScale(1, 1)
isiBar.BackgroundColor3 = Color3.fromRGB(255, 224, 24)
isiBar.BorderSizePixel = 0
Instance.new("UICorner", isiBar).CornerRadius = UDim.new(1, 0)

-- Logo petir kuning di sebelah kanan bar energi (PC / Laptop)
local logoPetir = Instance.new("TextLabel", wadah)
logoPetir.Name = "LogoPetirEnergi"
logoPetir.AnchorPoint = Vector2.new(0, 0.5)
logoPetir.Position = UDim2.new(1, 6, 0.5, 0)
logoPetir.Size = UDim2.fromOffset(18, 20)
logoPetir.BackgroundTransparency = 1
logoPetir.Font = Enum.Font.GothamBlack
logoPetir.TextSize = 16
logoPetir.Text = "⚡"
logoPetir.TextColor3 = Color3.fromRGB(255, 224, 24)
logoPetir.ZIndex = 4
local stPetir = Instance.new("UIStroke", logoPetir)
stPetir.Color = Color3.fromRGB(14, 14, 16)
stPetir.Thickness = 1.2
stPetir.Transparency = 0.25

-- ===== TOMBOL SPRINT MOBILE (LARI / STOP + CINCIN STAMINA PRESISI LANGSUNG DI BULATAN) =====
local btnSprintHP = nil
local skalaSprintHP = nil
local badanSprintHP = nil
local wadahCincinHP = nil
local jalurCincinHP = nil
local bagKananHP = nil
local bagKiriHP = nil
local busurKananHP = nil
local busurKiriHP = nil
local strokeCincinKanan = nil
local strokeCincinKiri = nil
local gradKananHP = nil
local gradKiriHP = nil
local lblTeksHP = nil
local titikOnHP = nil
local statusVisualSebelumnya = ""
local connJumpPos, connJumpSz = nil, nil

local function setelPosisiTombolMobile()
	if not btnSprintHP then return end
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
	local ukuran = (math.min(vp.X, vp.Y) <= 460) and 60 or 66
	ukuran = ukuran - (ukuran % 2) -- Genap agar pembagian kiri/kanan cincin 100% presisi
	btnSprintHP.Size = UDim2.fromOffset(ukuran, ukuran)

	-- Padding 6px di wadah cincin agar UIStroke tidak pernah terpotong di atas/bawah
	local pad = 6
	local totalCincin = ukuran + pad * 2
	local halfCincin = totalCincin / 2
	if wadahCincinHP then
		wadahCincinHP.Size = UDim2.fromOffset(totalCincin, totalCincin)
	end
	if jalurCincinHP then
		jalurCincinHP.Size = UDim2.fromOffset(ukuran, ukuran)
	end
	if bagKananHP and busurKananHP then
		bagKananHP.Size = UDim2.fromOffset(halfCincin, totalCincin)
		bagKananHP.Position = UDim2.fromOffset(halfCincin, 0)
		busurKananHP.Size = UDim2.fromOffset(ukuran, ukuran)
		busurKananHP.Position = UDim2.fromOffset(-ukuran / 2, pad)
	end
	if bagKiriHP and busurKiriHP then
		bagKiriHP.Size = UDim2.fromOffset(halfCincin, totalCincin)
		bagKiriHP.Position = UDim2.fromOffset(0, 0)
		busurKiriHP.Size = UDim2.fromOffset(ukuran, ukuran)
		busurKiriHP.Position = UDim2.fromOffset(pad, pad)
	end

	local touchGui = playerGui:FindFirstChild("TouchGui")
	local ctrlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
	local jumpBtn = ctrlFrame and ctrlFrame:FindFirstChild("JumpButton")
	if jumpBtn and jumpBtn:IsA("GuiObject") and jumpBtn.Visible and jumpBtn.AbsoluteSize.X > 10 then
		if not connJumpPos then
			connJumpPos = jumpBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(setelPosisiTombolMobile)
			connJumpSz = jumpBtn:GetPropertyChangedSignal("AbsoluteSize"):Connect(setelPosisiTombolMobile)
		end
		local jPos = jumpBtn.AbsolutePosition
		local jSz = jumpBtn.AbsoluteSize
		local gPos = gui.AbsolutePosition
		local tgOffset = touchGui.AbsolutePosition
		local jScreenX = jPos.X + (tgOffset.X - gPos.X)
		local jScreenY = jPos.Y + (tgOffset.Y - gPos.Y)
		local insetTopLeft = GuiService:GetGuiInset()
		if (not touchGui.IgnoreGuiInset) and tgOffset.Y == 0 and jPos.Y < vp.Y * 0.72 then
			jScreenY = jPos.Y + insetTopLeft.Y
		end
		local xCenter = math.clamp(jScreenX + jSz.X * 0.24, ukuran * 0.7, vp.X - ukuran * 0.7)
		local yCenter = math.clamp(jScreenY - ukuran * 0.64, ukuran * 0.7, vp.Y - ukuran * 0.75)
		btnSprintHP.AnchorPoint = Vector2.new(0.5, 0.5)
		btnSprintHP.Position = UDim2.fromOffset(math.round(xCenter), math.round(yCenter))
	else
		btnSprintHP.AnchorPoint = Vector2.new(1, 1)
		btnSprintHP.Position = UDim2.new(1, -28, 1, -126)
	end
end

local function bangunTombolSprintMobile()
	if btnSprintHP then return end

	btnSprintHP = Instance.new("TextButton", gui)
	btnSprintHP.Name = "TombolSprintMobile"
	btnSprintHP.BackgroundTransparency = 1
	btnSprintHP.Text = ""
	btnSprintHP.AutoButtonColor = false
	btnSprintHP.ZIndex = 2

	skalaSprintHP = Instance.new("UIScale", btnSprintHP)
	skalaSprintHP.Scale = 1

	-- Badan lingkaran kaca gelap elegan
	badanSprintHP = Instance.new("Frame", btnSprintHP)
	badanSprintHP.Name = "BadanTombol"
	badanSprintHP.AnchorPoint = Vector2.new(0.5, 0.5)
	badanSprintHP.Position = UDim2.fromScale(0.5, 0.5)
	badanSprintHP.Size = UDim2.fromScale(1, 1)
	badanSprintHP.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	badanSprintHP.BackgroundTransparency = 0.28
	badanSprintHP.BorderSizePixel = 0
	badanSprintHP.ZIndex = 2
	Instance.new("UICorner", badanSprintHP).CornerRadius = UDim.new(1, 0)

	local gradBadan = Instance.new("UIGradient", badanSprintHP)
	gradBadan.Rotation = 90
	gradBadan.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 38, 48)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 18)),
	})

	-- Cincin stamina presisi langsung di sekeliling bulatan (dengan jalur dasar gelap kontras)
	wadahCincinHP = Instance.new("Frame", btnSprintHP)
	wadahCincinHP.Name = "CincinStaminaLuar"
	wadahCincinHP.AnchorPoint = Vector2.new(0.5, 0.5)
	wadahCincinHP.Position = UDim2.fromScale(0.5, 0.5)
	wadahCincinHP.Size = UDim2.fromOffset(72, 72)
	wadahCincinHP.BackgroundTransparency = 1
	wadahCincinHP.ZIndex = 4

	jalurCincinHP = Instance.new("Frame", wadahCincinHP)
	jalurCincinHP.Name = "JalurCincinStamina"
	jalurCincinHP.AnchorPoint = Vector2.new(0.5, 0.5)
	jalurCincinHP.Position = UDim2.fromScale(0.5, 0.5)
	jalurCincinHP.Size = UDim2.fromOffset(60, 60)
	jalurCincinHP.BackgroundTransparency = 1
	jalurCincinHP.ZIndex = 4
	Instance.new("UICorner", jalurCincinHP).CornerRadius = UDim.new(1, 0)
	local stJalur = Instance.new("UIStroke", jalurCincinHP)
	stJalur.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stJalur.Color = Color3.fromRGB(10, 12, 16)
	stJalur.Thickness = 3.8
	stJalur.Transparency = 0.20

	local function buatSetengahBusur(nama, isKanan)
		local clip = Instance.new("Frame", wadahCincinHP)
		clip.Name = nama
		clip.ClipsDescendants = true
		clip.BackgroundTransparency = 1
		clip.Size = UDim2.fromOffset(36, 72)
		clip.Position = isKanan and UDim2.fromOffset(36, 0) or UDim2.fromOffset(0, 0)
		clip.ZIndex = 5

		local lingkaran = Instance.new("Frame", clip)
		lingkaran.Name = "Busur"
		lingkaran.BackgroundTransparency = 1
		lingkaran.Size = UDim2.fromOffset(60, 60)
		lingkaran.Position = isKanan and UDim2.fromOffset(-30, 6) or UDim2.fromOffset(6, 6)
		lingkaran.ZIndex = 5
		Instance.new("UICorner", lingkaran).CornerRadius = UDim.new(1, 0)

		local st = Instance.new("UIStroke", lingkaran)
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Color = Color3.fromRGB(255, 224, 24)
		st.Thickness = 3.6
		st.Transparency = 0

		local gr = Instance.new("UIGradient", st)
		gr.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		gr.Rotation = isKanan and 180 or 360
		return clip, lingkaran, st, gr
	end

	bagKananHP, busurKananHP, strokeCincinKanan, gradKananHP = buatSetengahBusur("BagianKanan", true)
	bagKiriHP, busurKiriHP, strokeCincinKiri, gradKiriHP = buatSetengahBusur("BagianKiri", false)

	-- Teks bersih & tegas di tengah lingkaran: "LARI" (OFF) / "STOP" (ON) / "LELAH"
	lblTeksHP = Instance.new("TextLabel", badanSprintHP)
	lblTeksHP.Name = "TeksStatusSprint"
	lblTeksHP.AnchorPoint = Vector2.new(0.5, 0.5)
	lblTeksHP.Position = UDim2.new(0.5, 0, 0.5, -2)
	lblTeksHP.Size = UDim2.new(1, -10, 0, 20)
	lblTeksHP.BackgroundTransparency = 1
	lblTeksHP.Font = Enum.Font.GothamBold
	lblTeksHP.TextSize = 12
	lblTeksHP.TextColor3 = Color3.fromRGB(236, 228, 210)
	lblTeksHP.Text = "LARI"
	lblTeksHP.ZIndex = 6

	-- Garis indikator mungil di bawah teks (menyala emas saat STOP/ON, redup saat LARI/OFF)
	titikOnHP = Instance.new("Frame", badanSprintHP)
	titikOnHP.Name = "IndikatorOnOff"
	titikOnHP.AnchorPoint = Vector2.new(0.5, 0.5)
	titikOnHP.Position = UDim2.new(0.5, 0, 0.5, 13)
	titikOnHP.Size = UDim2.fromOffset(12, 2.5)
	titikOnHP.BackgroundColor3 = Color3.fromRGB(134, 130, 122)
	titikOnHP.BackgroundTransparency = 0.65
	titikOnHP.BorderSizePixel = 0
	titikOnHP.ZIndex = 6
	Instance.new("UICorner", titikOnHP).CornerRadius = UDim.new(1, 0)

	setelPosisiTombolMobile()

	-- Toggle murni ON (STOP) / OFF (LARI)
	btnSprintHP.Activated:Connect(function()
		modeLariMobile = not modeLariMobile
		if skalaSprintHP then
			skalaSprintHP.Scale = 0.90
			TweenService:Create(skalaSprintHP, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = modeLariMobile and 1.04 or 1.0,
			}):Play()
		end
	end)
end

if UserInputService.TouchEnabled then
	bangunTombolSprintMobile()
end
UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(function()
	if UserInputService.TouchEnabled then
		bangunTombolSprintMobile()
	elseif btnSprintHP then
		btnSprintHP.Visible = false
		modeLariMobile = false
	end
end)
playerGui.ChildAdded:Connect(function(child)
	if child.Name == "TouchGui" and UserInputService.TouchEnabled then
		task.defer(function()
			task.wait(0.25)
			setelPosisiTombolMobile()
		end)
	end
end)
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(setelPosisiTombolMobile)
end

UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		tahanLariKeyboard = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		tahanLariKeyboard = false
	end
end)

pemain.CharacterAdded:Connect(function(kar)
	stamina = STAMINA_MAKS
	kelelahan = false
	sedangLari = false
	tahanLariKeyboard = false
	modeLariMobile = false
	pernahCutscene = false
	local hum = kar:WaitForChild("Humanoid", 5)
	if hum and hum.WalkSpeed > 0.1 then
		hum.WalkSpeed = KECEPATAN_JALAN
	end
end)

RunService.RenderStepped:Connect(function(dt)
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	local sedangCutscene = (cam and cam.CameraType == Enum.CameraType.Scriptable)

	local bolehGerak = (hum ~= nil)
		and (not sedangCutscene)
		and (not hum.Sit)
		and (not hum.PlatformStand)
		and (hum.WalkSpeed > 0.1)

	if sedangCutscene or (hum and hum.WalkSpeed <= 0.1) then
		pernahCutscene = true
		sedangLari = false
	elseif pernahCutscene and bolehGerak then
		pernahCutscene = false
		sedangLari = false
		if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)) then
			tahanLariKeyboard = false
		end
	end

	local sprintUnlimited = (pemain:GetAttribute("SprintTakTerbatas") == true)
	local sedangMenonton = (pemain:GetAttribute("SedangMenonton") == true)

	-- Bar stamina kiri hanya tampil di PC saat stamina normal; disembunyikan di bagian akhir (SprintTakTerbatas), saat menonton, & di Mobile!
	wadah.Visible = (not sedangCutscene) and (not sedangMenonton) and (not UserInputService.TouchEnabled) and (not sprintUnlimited)
	if btnSprintHP then
		btnSprintHP.Visible = (not sedangCutscene) and (not sedangMenonton) and UserInputService.TouchEnabled
	end

	local bergerak = bolehGerak and (hum.MoveDirection.Magnitude > 0.1)
	local shiftAktif = (not UserInputService:GetFocusedTextBox())
		and (tahanLariKeyboard or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift))
	local inginLari = shiftAktif or (UserInputService.TouchEnabled and modeLariMobile)

	-- Game Pass "Stamina Tanpa Batas" (diverifikasi server lewat atribut pemain): stamina tidak berkurang, kecepatan sprint tetap sama
	local staminaPass = (pemain:GetAttribute("PunyaStaminaTanpaBatas") == true)
	if sprintUnlimited or staminaPass then
		stamina = STAMINA_MAKS
		kelelahan = false
		sedangLari = (bolehGerak and inginLari and bergerak)
	elseif bolehGerak and inginLari and bergerak and (not kelelahan) and stamina > 0 then
		sedangLari = true
		waktuTerakhirLari = os.clock()
		stamina = math.max(0, stamina - LAJU_KURANG * dt)
		if stamina <= 0 then
			kelelahan = true
			sedangLari = false
		end
	else
		sedangLari = false
		if (os.clock() - waktuTerakhirLari) >= JEDA_ISI and stamina < STAMINA_MAKS then
			stamina = math.min(STAMINA_MAKS, stamina + LAJU_ISI * dt)
			if kelelahan and stamina >= AMBANG_PULIH then
				kelelahan = false
			end
		end
	end

	local rasio = math.clamp(stamina / STAMINA_MAKS, 0, 1)

	-- Perbarui cincin stamina & teks LARI / STOP pada tombol mobile
	if btnSprintHP and badanSprintHP then
		if gradKananHP and bagKananHP then
			local pKanan = math.clamp(rasio * 2, 0, 1)
			bagKananHP.Visible = pKanan > 0.005
			gradKananHP.Rotation = pKanan * 180
		end
		if gradKiriHP and bagKiriHP then
			local pKiri = math.clamp((rasio - 0.5) * 2, 0, 1)
			bagKiriHP.Visible = pKiri > 0.005
			gradKiriHP.Rotation = 180 + pKiri * 180
		end

		local warnaCincin
		if kelelahan then
			warnaCincin = Color3.fromRGB(228, 58, 52)
		elseif rasio < 0.30 then
			warnaCincin = Color3.fromRGB(255, 148, 28)
		elseif modeLariMobile then
			warnaCincin = Color3.fromRGB(255, 238, 56)
		else
			warnaCincin = Color3.fromRGB(255, 224, 24)
		end
		if strokeCincinKanan then strokeCincinKanan.Color = warnaCincin end
		if strokeCincinKiri then strokeCincinKiri.Color = warnaCincin end

		local statusVisual
		if kelelahan then
			statusVisual = "lelah"
		elseif modeLariMobile then
			statusVisual = "stop"
		else
			statusVisual = "lari"
		end

		if statusVisual ~= statusVisualSebelumnya then
			statusVisualSebelumnya = statusVisual
			if statusVisual == "lelah" then
				TweenService:Create(badanSprintHP, TweenInfo.new(0.20), {
					BackgroundColor3 = Color3.fromRGB(36, 16, 18),
					BackgroundTransparency = 0.22,
				}):Play()
				if lblTeksHP then
					lblTeksHP.Text = "LELAH"
					lblTeksHP.TextColor3 = Color3.fromRGB(232, 114, 108)
				end
				if titikOnHP then
					TweenService:Create(titikOnHP, TweenInfo.new(0.20), {
						BackgroundColor3 = Color3.fromRGB(220, 68, 62),
						BackgroundTransparency = 0.15,
						Size = UDim2.fromOffset(14, 2.5),
					}):Play()
				end
			elseif statusVisual == "stop" then
				TweenService:Create(badanSprintHP, TweenInfo.new(0.18), {
					BackgroundColor3 = Color3.fromRGB(34, 30, 18),
					BackgroundTransparency = 0.16,
				}):Play()
				if lblTeksHP then
					lblTeksHP.Text = "STOP"
					lblTeksHP.TextColor3 = Color3.fromRGB(255, 230, 48)
				end
				if titikOnHP then
					TweenService:Create(titikOnHP, TweenInfo.new(0.18), {
						BackgroundColor3 = Color3.fromRGB(255, 228, 36),
						BackgroundTransparency = 0.0,
						Size = UDim2.fromOffset(18, 2.5),
					}):Play()
				end
			else
				TweenService:Create(badanSprintHP, TweenInfo.new(0.20), {
					BackgroundColor3 = Color3.fromRGB(16, 18, 24),
					BackgroundTransparency = 0.28,
				}):Play()
				if lblTeksHP then
					lblTeksHP.Text = "LARI"
					lblTeksHP.TextColor3 = Color3.fromRGB(236, 228, 210)
				end
				if titikOnHP then
					TweenService:Create(titikOnHP, TweenInfo.new(0.20), {
						BackgroundColor3 = Color3.fromRGB(134, 130, 122),
						BackgroundTransparency = 0.65,
						Size = UDim2.fromOffset(12, 2.5),
					}):Play()
				end
			end
		end
	end

	if bolehGerak then
		local sedangMemanjat = (hum:GetState() == Enum.HumanoidStateType.Climbing)
		local targetWS = sedangMemanjat and 36 or (sedangLari and KECEPATAN_LARI or KECEPATAN_JALAN)
		if math.abs(hum.WalkSpeed - targetWS) > 0.05 then
			hum.WalkSpeed = targetWS
		end
	end

	isiBar.Size = UDim2.fromScale(rasio, 1)
	local warnaBar
	if kelelahan then
		warnaBar = Color3.fromRGB(228, 58, 52)
	elseif rasio < 0.30 then
		warnaBar = Color3.fromRGB(255, 148, 28)
	elseif sedangLari then
		warnaBar = Color3.fromRGB(255, 238, 56)
	else
		warnaBar = Color3.fromRGB(255, 224, 24)
	end
	isiBar.BackgroundColor3 = warnaBar
	logoPetir.TextColor3 = warnaBar

	if cam and not sedangCutscene then
		local targetFov = sedangLari and 73 or 70
		cam.FieldOfView = cam.FieldOfView + (targetFov - cam.FieldOfView) * math.min(1, dt * 8)
	end
end)

