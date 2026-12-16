-- Kunci layar HP/tablet selalu Landscape (miring), tidak boleh Portrait (berdiri)
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local function kunciLandscape()
	pcall(function()
		StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
	end)
	local lp = Players.LocalPlayer
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 10)
		if pg then
			pcall(function()
				pg.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
			end)
		end
	end
end

kunciLandscape()
