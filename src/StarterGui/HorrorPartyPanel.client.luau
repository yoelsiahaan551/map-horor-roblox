-- HUD Zona Tunggu & Hitung Mundur "PERON 03 - KEBERANGKATAN 03:17" (1-4 Pemain)
-- Menampilkan status sinkron server (mis. "2/3 pemain • 12 detik" atau "Menunggu pemain — 2/3")
-- dan tombol Batal yang mudah ditekan di PC maupun HP.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LABEL_MODE = {
	SOLO = "1 PEMAIN",
	DUO = "2 PEMAIN",
	TRIO = "3 PEMAIN",
	SQUAD = "4 PEMAIN",
}
local function labelMode(m)
	local key = string.upper(tostring(m or "SOLO"))
	return LABEL_MODE[key] or tostring(m or "")
end

local player = Players.LocalPlayer
local actionEvent = ReplicatedStorage:WaitForChild("HorrorPartyAction", 30)
local pushEvent = ReplicatedStorage:WaitForChild("HorrorPartyPush", 30)
if not actionEvent or not pushEvent then
	warn("[HorrorParty][client] RemoteEvent rombongan tidak ditemukan")
	return
end

local COL = {
	panel = Color3.fromRGB(10, 11, 14),
	row = Color3.fromRGB(17, 18, 22),
	btn = Color3.fromRGB(21, 22, 27),
	cancelBg = Color3.fromRGB(48, 18, 18),
	cancelStroke = Color3.fromRGB(196, 84, 72),
	gold = Color3.fromRGB(150, 132, 92),
	goldDim = Color3.fromRGB(92, 83, 60),
	title = Color3.fromRGB(232, 226, 206),
	body = Color3.fromRGB(198, 190, 170),
	muted = Color3.fromRGB(150, 144, 126),
	error = Color3.fromRGB(206, 108, 86),
	good = Color3.fromRGB(186, 188, 150),
}

local gui = Instance.new("ScreenGui")
gui.Name = "HorrorPartyPanelGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 60
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function mkCorner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
	return c
end

local function mkStroke(obj, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0.2
	s.Parent = obj
	return s
end

-- HUD Utama saat pemain menunggu di dalam zona tunggu kereta (PC & HP)
local hud = Instance.new("Frame")
hud.Name = "HudTunggu"
hud.AnchorPoint = Vector2.new(0.5, 0)
hud.Position = UDim2.new(0.5, 0, 0, 16)
hud.Size = UDim2.fromOffset(470, 82)
hud.BackgroundColor3 = COL.panel
hud.BackgroundTransparency = 0.08
hud.BorderSizePixel = 0
hud.Visible = false
hud.Parent = gui
mkCorner(hud, 8)
mkStroke(hud, COL.gold, 1.5, 0.15)

local hudScale = Instance.new("UIScale")
hudScale.Parent = hud

local lblPintu = Instance.new("TextLabel")
lblPintu.Name = "JudulPintu"
lblPintu.BackgroundTransparency = 1
lblPintu.Position = UDim2.fromOffset(18, 10)
lblPintu.Size = UDim2.new(1, -160, 0, 20)
lblPintu.Font = Enum.Font.Code
lblPintu.TextSize = 14
lblPintu.TextXAlignment = Enum.TextXAlignment.Left
lblPintu.TextColor3 = COL.muted
lblPintu.Text = "PINTU 1 PEMAIN — ZONA TUNGGU"
lblPintu.Parent = hud

local lblStatus = Instance.new("TextLabel")
lblStatus.Name = "Status"
lblStatus.BackgroundTransparency = 1
lblStatus.Position = UDim2.fromOffset(18, 32)
lblStatus.Size = UDim2.new(1, -160, 0, 38)
lblStatus.Font = Enum.Font.Antique
lblStatus.TextSize = 26
lblStatus.TextXAlignment = Enum.TextXAlignment.Left
lblStatus.TextYAlignment = Enum.TextYAlignment.Center
lblStatus.TextColor3 = COL.title
lblStatus.Text = "1/1 pemain • 5 detik"
lblStatus.Parent = hud

local btnBatal = Instance.new("TextButton")
btnBatal.Name = "Batal"
btnBatal.AnchorPoint = Vector2.new(1, 0.5)
btnBatal.Position = UDim2.new(1, -14, 0.5, 0)
btnBatal.Size = UDim2.fromOffset(124, 50)
btnBatal.BackgroundColor3 = COL.cancelBg
btnBatal.BackgroundTransparency = 0.05
btnBatal.BorderSizePixel = 0
btnBatal.AutoButtonColor = true
btnBatal.Active = true
btnBatal.Font = Enum.Font.Code
btnBatal.TextSize = 20
btnBatal.TextColor3 = COL.title
btnBatal.Text = "BATAL"
btnBatal.Parent = hud
mkCorner(btnBatal, 6)
mkStroke(btnBatal, COL.cancelStroke, 1.5, 0.1)

-- Kompatibilitas struktur Panel.Kaki.Status
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(470, 82)
panel.BackgroundTransparency = 1
panel.Visible = false
panel.Parent = gui
local kaki = Instance.new("Frame")
kaki.Name = "Kaki"
kaki.Size = UDim2.fromScale(1, 1)
kaki.BackgroundTransparency = 1
kaki.Parent = panel
local statusKaki = Instance.new("TextLabel")
statusKaki.Name = "Status"
statusKaki.Size = UDim2.fromScale(1, 1)
statusKaki.BackgroundTransparency = 1
statusKaki.Text = ""
statusKaki.Parent = kaki

local lastCancelClick = 0
local function kirimBatal()
	local now = os.clock()
	if now - lastCancelClick < 0.25 then return end
	lastCancelClick = now
	pcall(function() actionEvent:FireServer("leave") end)
end

btnBatal.Activated:Connect(kirimBatal)
btnBatal.MouseButton1Click:Connect(kirimBatal)

local function applyScale()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local available = gui.AbsoluteSize
	if available.X < 80 or available.Y < 80 then
		available = viewport
	end
	local s = math.clamp(math.min(available.X / 510, available.Y / 420), 0.65, 1.10)
	hudScale.Scale = s
end
applyScale()
local camera = workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale)

local activeState = nil
local errorText = nil
local errorUntil = 0
local errorModeLabel = nil

local function render()
	local myParty = activeState and activeState.party or nil
	local now = os.clock()
	if not myParty then
		if errorText and now < errorUntil then
			hud.Visible = true
			btnBatal.Visible = false
			lblPintu.Text = errorModeLabel and ("PINTU " .. labelMode(errorModeLabel)) or "PERON 03"
			lblStatus.Text = errorText
			lblStatus.TextColor3 = COL.error
			statusKaki.Text = errorText
			return
		end
		hud.Visible = false
		btnBatal.Visible = true
		statusKaki.Text = ""
		return
	end

	hud.Visible = true
	btnBatal.Visible = true
	lblPintu.Text = string.format("PINTU %s — ZONA TUNGGU", labelMode(myParty.mode))

	local st = tostring(myParty.statusText or string.format("%d/%d pemain • %d detik",
		myParty.count or 1, myParty.capacity or 1, myParty.remainingSeconds or 5))
	if errorText and now < errorUntil then
		lblStatus.Text = errorText
		lblStatus.TextColor3 = COL.error
	else
		lblStatus.Text = st
		lblStatus.TextColor3 = string.find(st, "^Menunggu pemain") and COL.gold or COL.title
	end
	statusKaki.Text = lblStatus.Text
end

pushEvent.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then return end
	if payload.error then
		errorText = tostring(payload.error)
		errorUntil = os.clock() + 3.0
		errorModeLabel = payload.modeFokus
		print("[HorrorParty][client] pesan: " .. errorText)
		task.delay(3.05, function()
			if os.clock() >= errorUntil then
				render()
			end
		end)
	end
	if payload.state then
		activeState = payload.state
		render()
	elseif payload.error then
		render()
	end
end)

render()
print("[HorrorParty][client] panel keberangkatan siap")
