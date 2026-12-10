-- Backsound ambien jangkrik & serangga hutan malam realistis (ProSoundEffects resmi Roblox)
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local pemain = Players.LocalPlayer

-- 1) Lapisan utama: Suara jangkrik hutan malam yang jelas & hidup (Crickets Night Heavy Activity - ProSoundEffects)
local sJangkrik = Instance.new("Sound")
sJangkrik.Name = "AmbienJangkrikMalam"
sJangkrik.SoundId = "rbxassetid://9112764891"
sJangkrik.Looped = true
sJangkrik.Volume = 0
sJangkrik.PlaybackSpeed = 1.0
sJangkrik.Parent = SoundService

-- 2) Lapisan kedua: Jangkrik canyon malam agar derik jangkrik makin tebal & terdengar jelas di hutan
local sJangkrik2 = Instance.new("Sound")
sJangkrik2.Name = "AmbienJangkrikLapis2"
sJangkrik2.SoundId = "rbxassetid://9112764040"
sJangkrik2.Looped = true
sJangkrik2.Volume = 0
sJangkrik2.PlaybackSpeed = 0.98
sJangkrik2.Parent = SoundService

-- 3) Lapisan pendukung: Serangga hutan tropis & semilir angin malam (Jungle Insects 2 - ProSoundEffects)
local sHutan = Instance.new("Sound")
sHutan.Name = "AmbienSeranggaHutan"
sHutan.SoundId = "rbxassetid://9114894515"
sHutan.Looped = true
sHutan.Volume = 0
sHutan.PlaybackSpeed = 0.96
sHutan.Parent = SoundService

-- Hening di lobi, saat duduk di kereta, serta saat sudah masuk ruang bawah tanah / labirin servis; hanya menyala di area hutan luar
local function apakahDiLobi(pos)
	return pos.X >= 45 and pos.X <= 148 and pos.Z >= -118 and pos.Z <= 42
end

local function apakahDiBawahTanahAtauLabirin(pos)
	return pos.Y < -5.5 or pos.Z < -775
end

local aktifDiHutan = false
task.spawn(function()
	while true do
		task.wait(0.5)
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local sedangDuduk = hum and hum.Sit == true
		local diHutan = hrp and (not apakahDiLobi(hrp.Position)) and (not apakahDiBawahTanahAtauLabirin(hrp.Position)) or false
		local harusNyala = (diHutan == true) and (not sedangDuduk)

		if harusNyala ~= aktifDiHutan then
			aktifDiHutan = harusNyala
			if harusNyala then
				if not sJangkrik.IsPlaying then sJangkrik:Play() end
				if not sJangkrik2.IsPlaying then sJangkrik2:Play() end
				if not sHutan.IsPlaying then sHutan:Play() end
				TweenService:Create(sJangkrik, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 1.25,
				}):Play()
				TweenService:Create(sJangkrik2, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 0.95,
				}):Play()
				TweenService:Create(sHutan, TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 0.80,
				}):Play()
			else
				TweenService:Create(sJangkrik, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 0,
				}):Play()
				TweenService:Create(sJangkrik2, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 0,
				}):Play()
				TweenService:Create(sHutan, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = 0,
				}):Play()
				task.delay(0.85, function()
					if not aktifDiHutan then
						sJangkrik:Stop()
						sJangkrik2:Stop()
						sHutan:Stop()
					end
				end)
			end
		end
	end
end)
