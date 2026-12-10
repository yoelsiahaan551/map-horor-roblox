-- Menyambungkan logika rombongan (HorrorPartyService) ke RemoteEvent,
-- menyinkronkan HUD tunggu & tombol Batal semua pemain setiap kali state berubah,
-- dan membersihkan keanggotaan saat pemain keluar/disconnect.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PartyService = require(ServerScriptService:WaitForChild("HorrorPartyService"))
local DepartureService = require(ServerScriptService:WaitForChild("HorrorDepartureService"))
local actionEvent = ReplicatedStorage:WaitForChild("HorrorPartyAction")
local pushEvent = ReplicatedStorage:WaitForChild("HorrorPartyPush")
local messageEvent = ReplicatedStorage:WaitForChild("HorrorLobbyGateEvent")

local function pushTo(plr, payload)
	pcall(function() pushEvent:FireClient(plr, payload) end)
end

local function broadcast()
	for _, plr in ipairs(Players:GetPlayers()) do
		pushTo(plr, { state = PartyService.getStateFor(plr) })
	end
end

PartyService.setNotifier(broadcast)

PartyService.setMessenger(function(userId, text, sub)
	local plr = Players:GetPlayerByUserId(userId)
	if plr then
		pcall(function() messageEvent:FireClient(plr, text, sub) end)
	end
end)

PartyService.setDepartureHandler(function(party, snap, selesaiCallback)
	local ok, hasil = pcall(function()
		return DepartureService:mulaiKeberangkatan(party, snap, selesaiCallback)
	end)
	if not ok then
		warn("[HorrorParty] penanganan keberangkatan gagal: " .. tostring(hasil))
		return false
	end
	if hasil == true then
		return true, "async"
	end
	return false
end)

local lastActionAt = {}

actionEvent.OnServerEvent:Connect(function(plr, action, payload)
	if not plr or plr.Parent ~= Players or type(action) ~= "string" then
		return
	end
	local now = os.clock()
	if lastActionAt[plr.UserId] and (now - lastActionAt[plr.UserId]) < 0.25 then
		return
	end
	lastActionAt[plr.UserId] = now

	if action == "open" or action == "request" then
		pushTo(plr, { state = PartyService.getStateFor(plr), open = false })
		return
	end
	local ok, err
	if action == "enter" or action == "create" then
		local arg = nil
		if type(payload) == "table" then
			arg = payload.mode or payload.capacity
		elseif type(payload) == "string" then
			arg = payload
		end
		ok, err = PartyService.enterDoor(plr, arg)
	elseif action == "join" then
		ok, err = PartyService.joinParty(plr, type(payload) == "table" and payload.partyId or nil)
	elseif action == "leave" or action == "cancel" or action == "batal" then
		ok, err = PartyService.leaveParty(plr, "batal")
	elseif action == "depart" then
		ok, err = PartyService.startDeparture(plr)
	else
		ok, err = false, "Aksi tidak dikenal."
	end
	if not ok then
		pushTo(plr, { state = PartyService.getStateFor(plr), error = err })
	else
		pushTo(plr, { state = PartyService.getStateFor(plr) })
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	lastActionAt[plr.UserId] = nil
	if not PartyService.partyOf(plr.UserId) then return end
	local ok, err, info = PartyService.leaveParty(plr, "disconnect")
	if ok then
		print(string.format("[HorrorParty] %s terputus dari server; %s", plr.Name,
			info.closed and "rombongan kosong dihapus" or ("host pindah ke " .. tostring(info.hostMovedToName or "anggota terlama"))))
	else
		warn("[HorrorParty] gagal membersihkan keanggotaan: " .. tostring(err))
	end
end)

local function hubungkanKarakter(plr)
	plr.CharacterAdded:Connect(function(kar)
		local p = PartyService.partyOf(plr.UserId)
		local sp = workspace:FindFirstChild("SpawnLocation", true)
		if not p and sp and sp:IsA("BasePart") then
			pcall(function() plr:RequestStreamAroundAsync(sp.Position, 3) end)
			local hrp = kar:WaitForChild("HumanoidRootPart", 5)
			if hrp and (hrp.Position.Y < 1.2 or (hrp.Position - sp.Position).Magnitude > 140) then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.CFrame = sp.CFrame + Vector3.new(0, 3.2, 0)
			end
		end
		task.wait(0.2)
		p = PartyService.partyOf(plr.UserId)
		if p then
			local slotIdx = table.find(p.order, plr.UserId) or 1
			PartyService.pindahKeZonaTunggu(plr, p.mode, slotIdx)
		end
		pushTo(plr, { state = PartyService.getStateFor(plr) })
	end)
end

Players.PlayerAdded:Connect(hubungkanKarakter)
for _, plr in ipairs(Players:GetPlayers()) do
	hubungkanKarakter(plr)
	task.spawn(function() pushTo(plr, { state = PartyService.getStateFor(plr) }) end)
end

print("[HorrorParty] server rombongan siap (kapasitas 1-4, countdown otomatis)")
