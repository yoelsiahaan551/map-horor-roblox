-- Musik santai stasiun di Lobi (hangat, non-horor, hanya diputar di lobi & otomatis fade-out saat naik kereta)
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local pemain = Players.LocalPlayer

local musikLobi = Instance.new("Sound")
musikLobi.Name = "MusikLobiStasiun"
local MUSIK_SOUND_ID = "rbxassetid://99458154721720" -- DistrokidOfficial: Sunny Cafe Vibes (Hangat, santai, ketukan tidak terburu-buru)
local MUSIK_FALLBACK_ID = "rbxassetid://115892215253336" -- DistrokidOfficial: Sunset Bossa Sway (cadangan santai, terverifikasi bisa dimuat)
musikLobi.SoundId = MUSIK_SOUND_ID
musikLobi.Looped = true
musikLobi.Volume = 0
musikLobi.PlaybackSpeed = 1.0
musikLobi.Parent = SoundService

local sedangDiLobi = false

-- Fallback otomatis: bila aset musik utama gagal dimuat (TimeLength 0), pakai cadangan yang terverifikasi bisa dimuat
musikLobi.Loaded:Connect(function()
	if musikLobi.TimeLength <= 0 then
		warn("[MusikLobi] Aset musik gagal dimuat, memakai cadangan=" .. MUSIK_FALLBACK_ID)
		musikLobi.SoundId = MUSIK_FALLBACK_ID
	end
end)

local function aturMusikLobi(nyala)
	if nyala == sedangDiLobi then return end
	sedangDiLobi = nyala
	if nyala then
		if not musikLobi.IsPlaying then
			musikLobi:Play()
		end
		TweenService:Create(musikLobi, TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Volume = 0.28,
		}):Play()
	else
		TweenService:Create(musikLobi, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Volume = 0,
		}):Play()
		task.delay(1.45, function()
			if not sedangDiLobi then
				musikLobi:Stop()
			end
		end)
	end
end

-- Mulai langsung di lobi
aturMusikLobi(true)

task.spawn(function()
	while true do
		task.wait(0.6)
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local diKeretaLobi = false
		if hum and hum.SeatPart then
			local hl = workspace:FindFirstChild("HorrorLobby")
			local kl = hl and hl:FindFirstChild("KeretaLobi")
			if kl and hum.SeatPart:IsDescendantOf(kl) then
				diKeretaLobi = true
			end
		end
		local diLobi = (not hrp) or (math.abs(hrp.Position.X) <= 500 and not diKeretaLobi)
		aturMusikLobi(diLobi)
	end
end)
