-- Menyambungkan empat pintu kereta lobi (1 PEMAIN, 2 PEMAIN, 3 PEMAIN, 4 PEMAIN)
-- langsung ke alur Main otomatis di HorrorPartyService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PartyService = require(ServerScriptService:WaitForChild("HorrorPartyService"))
local pushEvent = ReplicatedStorage:WaitForChild("HorrorPartyPush")
local kereta = workspace:WaitForChild("HorrorLobby"):WaitForChild("KeretaLobi")

local jumlah = 0
local LABEL_MODE = {
	SOLO = "1 PEMAIN",
	DUO = "2 PEMAIN",
	TRIO = "3 PEMAIN",
	SQUAD = "4 PEMAIN",
}
local PESAN_TERKUNCI = "Kereta sedang berangkat. Tunggu sebentar…"
local promptsByMode = {}

local function segarkanPromptMode(mode, locked)
	local daftar = promptsByMode[mode]
	if not daftar then return end
	local teksObj = locked and PESAN_TERKUNCI or (LABEL_MODE[mode] or mode)
	for _, pr in ipairs(daftar) do
		if pr and pr.Parent then
			pr.ObjectText = teksObj
		end
	end
end

PartyService.setDoorLockListener(segarkanPromptMode)

local touchCooldown = {}

local function prosesMasukPintu(player, mode, sumberPart)
	if not player or player.Parent ~= Players then return end
	if player:GetAttribute("DalamRombongan") or player:GetAttribute("DiZonaTungguLobi") then return end
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp and sumberPart and sumberPart:IsA("BasePart") then
		if (hrp.Position - sumberPart.Position).Magnitude > 22 then return end
	end
	local ok, err = PartyService.enterDoor(player, mode)
	pushEvent:FireClient(player, {
		open = false,
		state = PartyService.getStateFor(player),
		error = (not ok) and err or nil,
		modeFokus = mode,
	})
	print(string.format("[Naik] %s masuk pintu %s -> ok=%s %s",
		player.Name, mode, tostring(ok), tostring(err or "")))
end

for _, pr in ipairs(kereta:GetDescendants()) do
	if pr:IsA("ProximityPrompt") and pr.Name == "PromptMulai" then
		jumlah += 1
		local mode = string.upper(tostring(pr:GetAttribute("Mode") or "SOLO"))
		promptsByMode[mode] = promptsByMode[mode] or {}
		table.insert(promptsByMode[mode], pr)
		pr.ActionText = "Main"
		pr.HoldDuration = 0
		pr.RequiresLineOfSight = false
		pr.MaxActivationDistance = 14
		segarkanPromptMode(mode, PartyService.isDoorLocked(mode))

		pr.Triggered:Connect(function(player)
			prosesMasukPintu(player, mode, pr.Parent)
		end)
	elseif pr:IsA("BasePart") and pr.Name:find("^PenghalangPintu") then
		local mode = string.upper(pr.Name:gsub("^PenghalangPintu", ""))
		if LABEL_MODE[mode] then
			pr.Touched:Connect(function(hit)
				if not hit or not hit.Parent then return end
				local player = Players:GetPlayerFromCharacter(hit.Parent)
				if not player or player:GetAttribute("DalamRombongan") or player:GetAttribute("DiZonaTungguLobi") then return end
				local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not hrp or hrp.Position.X >= pr.Position.X + 0.25 then return end
				local now = os.clock()
				if (touchCooldown[player.UserId] or 0) > now then return end
				touchCooldown[player.UserId] = now + 1.5
				prosesMasukPintu(player, mode, pr)
			end)
		end
	end
end

Players.PlayerRemoving:Connect(function(plr)
	touchCooldown[plr.UserId] = nil
end)

print("[Naik] siap: " .. jumlah .. " pintu boarding (SOLO/DUO/TRIO/SQUAD)")
