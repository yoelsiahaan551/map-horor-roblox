-- Menyambungkan logika rombongan (HorrorPartyService) ke RemoteEvent,
-- menyinkronkan HUD tunggu & tombol Batal semua pemain setiap kali state berubah,
-- dan membersihkan keanggotaan saat pemain keluar/disconnect.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportService = game:GetService("TeleportService")

local isReservedChapterServer = (not RunService:IsStudio())
	and (game.PrivateServerId ~= "")
	and (game.PrivateServerOwnerId == 0)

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
	if (not RunService:IsStudio()) and (not isReservedChapterServer) then
		local daftarPemain = {}
		for _, uid in ipairs(party.order or {}) do
			local plr = Players:GetPlayerByUserId(uid)
			if plr and plr.Parent == Players then
				table.insert(daftarPemain, plr)
			end
		end
		if #daftarPemain == 0 then
			return false
		end

		task.spawn(function()
			for _, plr in ipairs(daftarPemain) do
				pcall(function()
					messageEvent:FireClient(plr, "Membuat server khusus Chapter 1…", "PINTU " .. tostring(party.mode or "SOLO"))
				end)
			end

			local accessCode = nil
			for attempt = 1, 3 do
				local okRes, codeOrErr = pcall(function()
					return TeleportService:ReserveServer(game.PlaceId)
				end)
				if okRes and type(codeOrErr) == "string" and codeOrErr ~= "" then
					accessCode = codeOrErr
					break
				end
				warn("[HorrorParty] ReserveServer gagal (percobaan " .. attempt .. "): " .. tostring(codeOrErr))
				task.wait(0.45 * attempt)
			end

			if not accessCode then
				if selesaiCallback then selesaiCallback(false, "reserve_gagal") end
				return
			end

			local tpData = {
				isReservedChapter1 = true,
				partyId = party.id,
				mode = party.mode,
				expectedCount = #daftarPemain,
			}
			local okTp, errTp = false, nil
			for tpTry = 1, 2 do
				local aktifTp = {}
				for _, p in ipairs(daftarPemain) do
					if p and p.Parent == Players then
						table.insert(aktifTp, p)
					end
				end
				if #aktifTp == 0 then
					if selesaiCallback then selesaiCallback(false, "pemain_keluar") end
					return
				end
				okTp, errTp = pcall(function()
					TeleportService:TeleportToPrivateServer(game.PlaceId, accessCode, aktifTp, nil, tpData)
				end)
				if okTp then break end
				warn("[HorrorParty] TeleportToPrivateServer gagal (percobaan " .. tpTry .. "): " .. tostring(errTp))
				task.wait(0.6)
			end
			if not okTp then
				if selesaiCallback then selesaiCallback(false, "teleport_gagal") end
				return
			end

			-- Bebaskan pintu lobi setelah pemain berpindah ke server baru
			task.delay(4.0, function()
				if selesaiCallback then selesaiCallback(true) end
			end)
		end)
		return true, "async"
	end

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

local reservedExpectedCount = 1
local reservedPartyId = game.PrivateServerId ~= "" and ("SRV_" .. game.PrivateServerId) or "SRV_CH1"
local reservedFirstJoinAt = nil
local reservedStarted = false

local function cobaMulaiReservedServer()
	if not isReservedChapterServer or reservedStarted then return end
	if not reservedFirstJoinAt then return end
	local semua = Players:GetPlayers()
	if #semua == 0 then return end

	local siapList = {}
	for _, p in ipairs(semua) do
		if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(siapList, p)
		end
	end

	local semuaSiap = (#siapList == #semua)
	local tungguHabis = (os.clock() - reservedFirstJoinAt) >= 7.5
	if (#semua >= reservedExpectedCount and semuaSiap) or (tungguHabis and #siapList > 0) then
		reservedStarted = true
		local ok, err = pcall(function()
			DepartureService:mulaiKeberangkatan(siapList, reservedPartyId)
		end)
		if not ok then
			warn("[HorrorParty] Gagal memulai Chapter 1 di reserved server: " .. tostring(err))
		end
	end
end

if (not RunService:IsStudio()) and (not isReservedChapterServer) then
	TeleportService.TeleportInitFailed:Connect(function(plr, teleportResult, errorMessage)
		if not plr or plr.Parent ~= Players then return end
		warn(string.format("[HorrorParty] TeleportInitFailed (%s): %s - %s", plr.Name, tostring(teleportResult), tostring(errorMessage)))
		if plr:GetAttribute("DiZonaTungguLobi") == true then
			PartyService.pindahKePeronAman(plr, plr:GetAttribute("ModePintuLobi") or "SOLO")
		end
		pcall(function()
			messageEvent:FireClient(plr, "Gagal masuk server, silakan coba naik lagi.", "SERVER SIBUK")
		end)
	end)
end

if isReservedChapterServer then
	task.spawn(function()
		while not reservedStarted do
			task.wait(0.3)
			cobaMulaiReservedServer()
		end
	end)
end

local function hubungkanKarakter(plr)
	local jd = nil
	pcall(function() jd = plr:GetJoinData() end)
	local td = jd and jd.TeleportData
	if type(td) == "table" and td.kembaliDariChapter1 == true then
		plr:SetAttribute("_SudahTampilPopupGrafikJoin", true)
	end

	if isReservedChapterServer then
		plr:SetAttribute("DalamRombongan", true)
		if not reservedFirstJoinAt then
			reservedFirstJoinAt = os.clock()
		end
		if type(td) == "table" then
			if tonumber(td.expectedCount) and tonumber(td.expectedCount) > reservedExpectedCount then
				reservedExpectedCount = tonumber(td.expectedCount)
			end
			if type(td.partyId) == "string" and td.partyId ~= "" then
				reservedPartyId = td.partyId
			end
		end
	end

	plr.CharacterAdded:Connect(function(kar)
		if isReservedChapterServer then
			kar:WaitForChild("HumanoidRootPart", 5)
			cobaMulaiReservedServer()
			return
		end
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

