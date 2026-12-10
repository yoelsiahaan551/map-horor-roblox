local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local pemain = Players.LocalPlayer
local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
local cc = Lighting:FindFirstChild("EfekSore")
local bloom = Lighting:FindFirstChild("KemilauSore")

local statusSore = {
	ClockTime = 18.0,
	Brightness = 0.35,
	ExposureCompensation = -0.28,
	Ambient = Color3.fromRGB(12, 12, 16),
	OutdoorAmbient = Color3.fromRGB(18, 17, 22),
	ColorShift_Top = Color3.fromRGB(255, 198, 145),
	FogColor = Color3.fromRGB(198, 160, 130),
	FogStart = 120,
	FogEnd = 750,
}

-- Cahaya senja hangat yang seimbang saat kereta baru berangkat dan pepohonan melintas di jendela (tidak menyilaukan kabin)
local statusSenjaKereta = {
	ClockTime = 17.55,
	Brightness = 0.85,
	ExposureCompensation = -0.15,
	Ambient = Color3.fromRGB(38, 32, 28),
	OutdoorAmbient = Color3.fromRGB(88, 66, 52),
	ColorShift_Top = Color3.fromRGB(235, 172, 112),
	FogColor = Color3.fromRGB(192, 140, 106),
	FogStart = 90,
	FogEnd = 650,
}

-- Malam gelap di hutan: bagian di luar sorot senter tetap gelap pekat, sedangkan area yang disorot senter terlihat tajam
local statusMalam = {
	ClockTime = 3.28,
	Brightness = 0.22,
	ExposureCompensation = -0.22,
	Ambient = Color3.fromRGB(8, 11, 18),
	OutdoorAmbient = Color3.fromRGB(12, 17, 28),
	ColorShift_Top = Color3.fromRGB(32, 46, 76),
	FogColor = Color3.fromRGB(6, 9, 15),
	FogStart = 22,
	FogEnd = 310,
}

local function terapkanSore()
	for k, v in pairs(statusSore) do
		Lighting[k] = v
	end
	if atmos then
		atmos.Density = 0.24
		atmos.Offset = 0.1
		atmos.Color = Color3.fromRGB(232, 186, 146)
		atmos.Decay = Color3.fromRGB(148, 110, 88)
		atmos.Glare = 0.12
		atmos.Haze = 1.15
	end
	if cc then
		cc.Brightness = 0.01
		cc.Contrast = 0.08
		cc.Saturation = 0.06
		cc.TintColor = Color3.fromRGB(255, 240, 224)
	end
	if bloom then
		bloom.Intensity = 0.28
		bloom.Size = 22
		bloom.Threshold = 1.45
	end
end

local function terapkanSenjaKereta()
	for k, v in pairs(statusSenjaKereta) do
		Lighting[k] = v
	end
	if atmos then
		atmos.Density = 0.26
		atmos.Offset = 0.12
		atmos.Color = Color3.fromRGB(245, 178, 124)
		atmos.Decay = Color3.fromRGB(162, 108, 78)
		atmos.Glare = 0.18
		atmos.Haze = 1.35
	end
	if cc then
		cc.Brightness = -0.01
		cc.Contrast = 0.08
		cc.Saturation = 0.08
		cc.TintColor = Color3.fromRGB(248, 228, 204)
	end
	if bloom then
		bloom.Intensity = 0.18
		bloom.Size = 20
		bloom.Threshold = 1.65
	end
end

local function transisiKeMalam(durasi)
	local d = tonumber(durasi) or 0.8
	local info = TweenInfo.new(d, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(Lighting, info, statusMalam):Play()
	if atmos then
		TweenService:Create(atmos, info, {
			Density = 0.34,
			Offset = 0.14,
			Color = Color3.fromRGB(14, 20, 34),
			Decay = Color3.fromRGB(6, 9, 16),
			Glare = 0.02,
			Haze = 2.0,
		}):Play()
	end
	if cc then
		TweenService:Create(cc, info, {
			Brightness = -0.04,
			Contrast = 0.16,
			Saturation = -0.08,
			TintColor = Color3.fromRGB(190, 210, 245),
		}):Play()
	end
	if bloom then
		TweenService:Create(bloom, info, {
			Intensity = 0.32,
			Size = 24,
			Threshold = 1.20,
		}):Play()
	end
end

terapkanSore()

pemain.CharacterAdded:Connect(function(karakter)
	task.wait(0.3)
	local root = karakter:FindFirstChild("HumanoidRootPart")
	if root and root.Position.X < 1000 then
		terapkanSore()
	end
end)

task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
	local status = remotes:WaitForChild("StatusKeberangkatan")

	status.OnClientEvent:Connect(function(data)
		if type(data) ~= "table" then return end
		if data.jenis == "fase" then
			if data.nama == "naik" or data.nama == "berangkat" then
				terapkanSenjaKereta()
			elseif data.nama == "malam_masuk_kedungrejo" or data.nama == "bangun_kedungrejo" or data.nama == "malam_masih_melaju" or data.nama == "bangun_buka_tas" or data.nama == "berhenti_hutan" or data.nama == "siap_bangun_malam" or data.nama == "terbangun" or data.nama == "masuk_hutan" then
				transisiKeMalam(tonumber(data.durasi) or 0.7)
			end
		end
	end)
end)
