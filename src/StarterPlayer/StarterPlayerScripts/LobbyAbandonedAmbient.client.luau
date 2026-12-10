-- Efek kedipan horor kontras tinggi (PointLight + SpotLight SorotBawah + DengungListrik).
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local lobby = Workspace:WaitForChild("HorrorLobby", 20)
if not lobby then
	return
end

local FALLBACK_HUM_ID = "rbxasset://sounds/bass.wav"
local DARK_COLOR = Color3.fromRGB(20, 22, 26)
local aktif = {}
local sudahLog = {}

local function mulaiDengung(lamp, baseVol)
	local snd = lamp:FindFirstChild("DengungListrik")
	if not (snd and snd:IsA("Sound")) then
		return nil
	end
	snd.Looped = true
	snd.Volume = baseVol
	snd:Play()
	task.spawn(function()
		task.wait(2.2)
		if snd.Parent and snd.TimeLength <= 0 then
			snd:Stop()
			snd.SoundId = FALLBACK_HUM_ID
			snd.PlaybackSpeed = 0.72
			snd:SetAttribute("FallbackVol", 0.065)
			snd.Volume = 0.065
			snd:Play()
		end
	end)
	return snd
end

local function jalankanLampuRusak(lamp, index)
	local deadline = os.clock() + 5
	local light = lamp:FindFirstChildOfClass("PointLight")
	local spot = lamp:FindFirstChild("SorotBawah")
	while (not light or not spot) and lamp:IsDescendantOf(Workspace) and os.clock() < deadline do
		task.wait(0.1)
		light = light or lamp:FindFirstChildOfClass("PointLight")
		spot = spot or lamp:FindFirstChild("SorotBawah")
	end
	if not light or not lamp:IsDescendantOf(Workspace) then
		aktif[lamp] = nil
		return
	end

	local baseBrightness = tonumber(lamp:GetAttribute("BaseBrightness")) or light.Brightness
	local baseSpotBrightness = tonumber(lamp:GetAttribute("BaseSpotBrightness")) or (spot and spot.Brightness or baseBrightness)
	local attrCol = lamp:GetAttribute("BaseColor")
	local baseColor = (typeof(attrCol) == "Color3") and attrCol or lamp.Color

	local rng = Random.new(os.clock() * 1000 + index * 149 + math.floor(math.abs(lamp.Position.Z) * 19))
	local snd = mulaiDengung(lamp, 0.11)

	local steadyMin = 2.6 + ((index - 1) % 3) * 0.7
	local steadyMax = 5.2 + ((index - 1) % 3) * 1.1

	if not sudahLog[lamp.Name] then
		sudahLog[lamp.Name] = true
		print(string.format("[LobbyAmbient] aktif: %s (hum=%s)", lamp.Name, tostring(snd ~= nil)))
	end

	local function targetVol(scale)
		if not snd or not snd.Parent then
			return
		end
		local baseVol = tonumber(snd:GetAttribute("FallbackVol")) or 0.11
		snd.Volume = baseVol * scale
	end

	local function aturKondisi(menyala, rasioTerang)
		if menyala then
			local r = rasioTerang or 1.10
			light.Brightness = baseBrightness * r
			if spot and spot:IsA("SpotLight") then
				spot.Brightness = baseSpotBrightness * r
			end
			lamp.Material = Enum.Material.Neon
			lamp.Color = (r < 0.7) and baseColor:Lerp(DARK_COLOR, 0.55) or baseColor
			targetVol(math.clamp(r, 0.25, 1.15))
		else
			light.Brightness = 0
			if spot and spot:IsA("SpotLight") then
				spot.Brightness = 0
			end
			lamp.Material = Enum.Material.SmoothPlastic
			lamp.Color = DARK_COLOR
			targetVol(0.02 / 0.11)
		end
	end

	task.wait(0.6 + ((index * 0.85) % 2.4))

	while lamp:IsDescendantOf(Workspace) and light.Parent do
		aturKondisi(true, 1.05)
		task.wait(rng:NextNumber(steadyMin, steadyMax))
		if not lamp:IsDescendantOf(Workspace) then
			break
		end

		if rng:NextNumber() < 0.50 then
			-- Gentle slow flicker (1-2 unhurried dim/off beats)
			local stutters = rng:NextInteger(1, 2)
			for i = 1, stutters do
				if rng:NextNumber() < 0.60 then
					aturKondisi(false)
				else
					aturKondisi(true, rng:NextNumber(0.20, 0.40))
				end
				task.wait(rng:NextNumber(0.22, 0.45))
				aturKondisi(true, rng:NextNumber(0.85, 1.05))
				if i < stutters then
					task.wait(rng:NextNumber(0.25, 0.50))
				end
			end
		else
			-- Suspenseful slow blackout followed by unhurried relight
			aturKondisi(false)
			task.wait(rng:NextNumber(1.20, 2.60))
			local pulses = rng:NextInteger(1, 2)
			for i = 1, pulses do
				aturKondisi(true, rng:NextNumber(0.70, 1.05))
				task.wait(rng:NextNumber(0.18, 0.35))
				if i < pulses then
					aturKondisi(false)
					task.wait(rng:NextNumber(0.20, 0.38))
				end
			end
		end
	end

	aktif[lamp] = nil
end

local counter = 0
local function pasangLampu(inst)
	if inst:IsA("BasePart") and inst:GetAttribute("LampuRusak") == true and not aktif[inst] and inst:IsDescendantOf(Workspace) then
		aktif[inst] = true
		counter += 1
		local idx = counter
		task.spawn(function()
			jalankanLampuRusak(inst, idx)
		end)
	end
end

for _, desc in ipairs(lobby:GetDescendants()) do
	pasangLampu(desc)
end

lobby.DescendantAdded:Connect(pasangLampu)

task.spawn(function()
	task.wait(1.5)
	for _, desc in ipairs(lobby:GetDescendants()) do
		pasangLampu(desc)
	end
end)
