--[[
    HorrorPartyService
    Alur Main lobi "Kereta Terakhir: KM 20" untuk 4 pintu:
    - 1 PEMAIN (SOLO): Tekan E — Main -> langsung masuk zona tunggu kereta -> hitung mundur 5 detik -> mulai sinematik.
    - 2/3/4 PEMAIN (DUO/TRIO/SQUAD):
      * Pemain pertama menekan Main -> buka rombongan publik sesuai kapasitas pintu, masuk zona tunggu, mulai timer 20 detik.
      * Pemain lain menekan Main di pintu yang sama -> otomatis gabung ke rombongan yang masih punya slot, pindah ke zona tunggu yang sama, melihat sisa waktu yang sama (timer tidak diulang).
      * Status: "2/3 pemain • 12 detik".
      * Saat rombongan lengkap -> persingkat sisa waktu menjadi maksimal 5 detik, lalu berangkat bersama.
      * Saat waktu habis & belum lengkap -> tampilkan "Menunggu pemain — X/Y" dan mulai ronde tunggu baru (20 detik).
      * Tombol Batal / disconnect -> keluarkan pemain, pindahkan ke titik aman di peron, batalkan hitung mundur keberangkatan & buka slot kembali jika sebelumnya penuh, hapus rombongan saat kosong.
]]

local Players = game:GetService("Players")

local HorrorPartyService = {}

local MIN_CAPACITY = 1
local MAX_CAPACITY = 4
local COUNTDOWN_SECONDS = 5
local WAIT_ROUND_SECONDS = 20
local EXPIRED_NOTICE_SECONDS = 2.2
local MAX_DEPART_LOCK_SECONDS = 18

local MODE_KAPASITAS = { SOLO = 1, DUO = 2, TRIO = 3, SQUAD = 4 }

local LABEL_MODE = {
	SOLO = "1 PEMAIN",
	DUO = "2 PEMAIN",
	TRIO = "3 PEMAIN",
	SQUAD = "4 PEMAIN",
}

local PESAN_PINTU_TERKUNCI = "Kereta sedang berangkat. Tunggu sebentar…"

local PINTU_Z = {
	SOLO = -32.50,
	DUO = -55.50,
	TRIO = -72.50,
	SQUAD = -95.50,
}

local function labelMode(m)
	local key = string.upper(tostring(m or "SOLO"))
	return LABEL_MODE[key] or tostring(m or "")
end

local timerToken = {}
local boardingCheck = nil

local parties = {}        -- [partyId] = party
local partyIdByUser = {}  -- [userId] = partyId
local lastPartyId = 0
local doorLocks = {}      -- [mode] = { partyId, token, lockedAt, memberIds }
local doorLockSeq = 0
local enterDoorGuard = {} -- [mode] = true selama eksekusi sinkron enterDoor

local notifier = nil
local messenger = nil
local departureHandler = nil
local doorLockListener = nil

function HorrorPartyService.setNotifier(fn) notifier = fn end
function HorrorPartyService.setMessenger(fn) messenger = fn end
function HorrorPartyService.setBoardingCheck(fn) boardingCheck = fn end
function HorrorPartyService.setDepartureHandler(fn) departureHandler = fn end
function HorrorPartyService.setDoorLockListener(fn) doorLockListener = fn end
function HorrorPartyService.getLimits() return MIN_CAPACITY, MAX_CAPACITY, COUNTDOWN_SECONDS end

function HorrorPartyService.isDoorLocked(mode)
	local key = string.upper(tostring(mode or "SOLO"))
	local lock = doorLocks[key]
	return lock ~= nil, lock
end

function HorrorPartyService.getDoorLocks()
	return {
		SOLO = doorLocks.SOLO ~= nil,
		DUO = doorLocks.DUO ~= nil,
		TRIO = doorLocks.TRIO ~= nil,
		SQUAD = doorLocks.SQUAD ~= nil,
	}
end

local function beritahuStatusPintu(mode, locked)
	if doorLockListener then
		pcall(doorLockListener, mode, locked == true)
	end
end

local function partyOf(userId)
	local id = partyIdByUser[userId]
	if not id then return nil end
	local party = parties[id]
	if not party then
		partyIdByUser[userId] = nil
		return nil
	end
	return party
end
HorrorPartyService.partyOf = partyOf

function HorrorPartyService.pindahKeZonaTunggu(player, mode, slotIndex)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return end
	player:SetAttribute("DiZonaTungguLobi", true)
	player:SetAttribute("ModePintuLobi", tostring(mode or "SOLO"))
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end
	if hum and hum.Sit then
		hum.Sit = false
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	local key = string.upper(tostring(mode or "SOLO"))
	local zDoor = PINTU_Z[key] or -32.50
	local idx = math.clamp(tonumber(slotIndex) or 1, 1, 4)
	local col = (idx - 1) % 2
	local row = math.floor((idx - 1) / 2)
	local xPos = 125.40 + col * 1.40
	local zPos = (key == "SOLO") and zDoor or (zDoor + ((row == 0) and -1.15 or 1.15))
	local yPos = 5.65
	hrp.CFrame = CFrame.lookAt(Vector3.new(xPos, yPos, zPos), Vector3.new(xPos, yPos, zPos - 6.0))
end

function HorrorPartyService.pindahKePeronAman(player, mode)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return end
	player:SetAttribute("DiZonaTungguLobi", false)
	player:SetAttribute("ModePintuLobi", nil)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end
	if hum and hum.Sit then
		hum.Sit = false
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	local key = string.upper(tostring(mode or "SOLO"))
	local zDoor = PINTU_Z[key] or -32.50
	hrp.CFrame = CFrame.lookAt(Vector3.new(114.20, 5.20, zDoor), Vector3.new(108.00, 5.20, zDoor))
end

local function hitungStatusRombongan(party, now)
	now = now or os.clock()
	local count = #party.order
	local cap = party.capacity
	local rem = math.max(1, math.ceil((party.timerEndTime or (now + COUNTDOWN_SECONDS)) - now))
	return string.format("%d/%d • Berangkat dalam %d detik", count, cap, rem), rem
end

local function snapshot(party)
	if not party then return nil end
	local now = os.clock()
	local statusText, rem = hitungStatusRombongan(party, now)
	party.statusText = statusText
	party.remainingSeconds = rem

	local members = {}
	for index, userId in ipairs(party.order) do
		table.insert(members, {
			userId = userId,
			name = party.memberNames[userId] or ("Pemain " .. tostring(userId)),
			isHost = userId == party.hostUserId,
			joinIndex = index,
		})
	end
	return {
		id = party.id,
		hostUserId = party.hostUserId,
		hostName = party.memberNames[party.hostUserId] or "?",
		capacity = party.capacity,
		count = #party.order,
		locked = party.locked,
		mode = party.mode,
		labelMode = labelMode(party.mode),
		phase = party.phase or (party.locked and "departing" or "waiting"),
		remainingSeconds = rem,
		statusText = statusText,
		harusLengkap = party.harusLengkap,
		round = party.round or 1,
		members = members,
	}
end
HorrorPartyService.snapshot = snapshot

local function partyList()
	local ids = {}
	for id in pairs(parties) do table.insert(ids, id) end
	table.sort(ids)
	local list = {}
	for _, id in ipairs(ids) do
		local p = parties[id]
		local statusText, rem = hitungStatusRombongan(p, os.clock())
		table.insert(list, {
			id = p.id,
			hostName = p.memberNames[p.hostUserId] or "?",
			count = #p.order,
			capacity = p.capacity,
			locked = p.locked,
			mode = p.mode,
			labelMode = labelMode(p.mode),
			phase = p.phase,
			remainingSeconds = rem,
			statusText = statusText,
			harusLengkap = p.harusLengkap,
		})
	end
	return list
end

local function assertInvariants()
	for id, party in pairs(parties) do
		assert(#party.order >= 1, "INVARIANT: rombongan kosong tidak dihapus")
		assert(#party.order <= party.capacity, "INVARIANT: anggota melebihi kapasitas")
		assert(party.capacity >= MIN_CAPACITY and party.capacity <= MAX_CAPACITY, "INVARIANT: kapasitas di luar 1-4")
		local seen = {}
		for _, userId in ipairs(party.order) do
			assert(not seen[userId], "INVARIANT: anggota duplikat dalam rombongan")
			seen[userId] = true
			assert(partyIdByUser[userId] == id, "INVARIANT: indeks pemain->rombongan tidak sinkron")
		end
		assert(seen[party.hostUserId], "INVARIANT: host bukan anggota rombongan")
	end
	for userId, id in pairs(partyIdByUser) do
		assert(parties[id], "INVARIANT: indeks menunjuk rombongan yang sudah dihapus (user " .. tostring(userId) .. ")")
	end
end
HorrorPartyService.assertInvariants = assertInvariants

local function commit()
	assertInvariants()
	if notifier then notifier() end
end

local function bukaKunciPintu(mode, expectedToken)
	local key = string.upper(tostring(mode or ""))
	local lock = doorLocks[key]
	if not lock then
		return false
	end
	if expectedToken ~= nil and lock.token ~= expectedToken then
		return false
	end
	doorLocks[key] = nil
	beritahuStatusPintu(key, false)
	commit()
	return true
end
HorrorPartyService.unlockDoor = bukaKunciPintu

local function jalankanLoopTimer(partyId)
	timerToken[partyId] = (timerToken[partyId] or 0) + 1
	local myToken = timerToken[partyId]

	task.spawn(function()
		local lastStatus = nil
		local lastRem = nil
		while true do
			local party = parties[partyId]
			if not party or timerToken[partyId] ~= myToken then
				return
			end

			local now = os.clock()
			if now >= (party.timerEndTime or 0) then
				-- Waktu habis! Kumpulkan seluruh anggota aktif (antrean yang belum penuh tetap boleh berangkat)
				local aktifOrder = {}
				local aktifNames = {}
				for _, uid in ipairs(party.order) do
					local plr = Players:GetPlayerByUserId(uid)
					if plr and plr.Parent == Players then
						table.insert(aktifOrder, uid)
						aktifNames[uid] = party.memberNames[uid] or plr.Name
					elseif party.isMock then
						table.insert(aktifOrder, uid)
						aktifNames[uid] = party.memberNames[uid]
					end
				end

				local mode = party.mode
				-- Tutup antrean rombongan dan KUNCI pintu ini seketika sebelum pelepasan
				timerToken[partyId] = myToken + 1
				for _, uid in ipairs(party.order) do
					partyIdByUser[uid] = nil
					local plr = Players:GetPlayerByUserId(uid)
					if plr then
						plr:SetAttribute("DiZonaTungguLobi", false)
						plr:SetAttribute("ModePintuLobi", nil)
					end
				end
				parties[partyId] = nil

				if #aktifOrder == 0 then
					commit()
					return
				end

				doorLockSeq += 1
				local myLockToken = doorLockSeq
				doorLocks[mode] = {
					partyId = party.id,
					token = myLockToken,
					lockedAt = now,
					memberIds = aktifOrder,
				}
				beritahuStatusPintu(mode, true)

				local partyCopy = {
					id = party.id,
					hostUserId = aktifOrder[1],
					capacity = party.capacity,
					order = aktifOrder,
					memberNames = aktifNames,
					mode = mode,
				}
				local snapCopy = snapshot({
					id = partyCopy.id,
					hostUserId = partyCopy.hostUserId,
					capacity = partyCopy.capacity,
					order = partyCopy.order,
					memberNames = partyCopy.memberNames,
					locked = true,
					mode = partyCopy.mode,
					phase = "departing",
					harusLengkap = false,
					round = party.round or 1,
					timerEndTime = now,
				})
				commit()

				local sudahSelesai = false
				local function selesaiKeberangkatan(berhasil, alasan)
					if sudahSelesai then
						return
					end
					sudahSelesai = true
					if not berhasil then
						for _, uid in ipairs(partyCopy.order) do
							local plr = Players:GetPlayerByUserId(uid)
							if plr and plr.Parent == Players then
								if _G.BebaskanPemainDariKeberangkatan and plr:GetAttribute("DalamRombongan") then
									pcall(_G.BebaskanPemainDariKeberangkatan, plr)
								end
								if not plr:GetAttribute("DalamRombongan") then
									HorrorPartyService.pindahKePeronAman(plr, mode)
								end
							end
							if messenger then
								messenger(uid, "Perpindahan ke Chapter 1 gagal. Pintu dibuka kembali.", "PINTU " .. labelMode(mode))
							end
						end
					end
					bukaKunciPintu(mode, myLockToken)
				end

				-- Pengaman anti-macet: jika konfirmasi tidak datang dalam batas waktu, bereskan dan buka kunci pintu
				task.delay(MAX_DEPART_LOCK_SECONDS, function()
					if not sudahSelesai and doorLocks[mode] and doorLocks[mode].token == myLockToken then
						warn(string.format("[HorrorParty] Timeout konfirmasi keberangkatan pintu %s (%s); membuka pintu kembali.", mode, tostring(partyCopy.id)))
						selesaiKeberangkatan(false, "timeout")
					end
				end)

				local handled = false
				local handlesAsync = nil
				if departureHandler then
					local ok, result, modeHasil = pcall(departureHandler, partyCopy, snapCopy, selesaiKeberangkatan)
					handled = ok and result == true
					handlesAsync = modeHasil
					if not ok then
						warn("[HorrorParty] departureHandler error: " .. tostring(result))
					end
				end

				if not handled then
					selesaiKeberangkatan(false, "handler_gagal")
				elseif handlesAsync ~= "async" then
					-- Handler sinkron (mis. pengujian unit): buka kembali setelah ditangani
					selesaiKeberangkatan(true, "sync")
				end
				return
			else
				local st, rm = hitungStatusRombongan(party, now)
				if st ~= lastStatus or rm ~= lastRem then
					party.statusText = st
					party.remainingSeconds = rm
					lastStatus = st
					lastRem = rm
					commit()
				end
			end

			task.wait(0.2)
		end
	end)
end

-- Fungsi utama ketika pemain menekan "E — Main" di salah satu dari 4 pintu (SOLO, DUO, TRIO, SQUAD)
function HorrorPartyService.enterDoor(player, modeAtauKapasitas)
	local isRealPlayer = (typeof(player) == "Instance" and player:IsA("Player"))
	local isMockPlayer = (type(player) == "table" and type(player.UserId) == "number")
	if not isRealPlayer and not isMockPlayer then
		return false, "Pemain tidak valid."
	end
	if isRealPlayer and player:GetAttribute("DalamRombongan") then
		return false, "Perjalanan sedang berlangsung."
	end
	if isRealPlayer then
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp and math.abs(hrp.Position.X) > 450 then
			return false, "Anda tidak berada di area lobi."
		end
	end

	local userId = player.UserId
	local mode = string.upper(tostring(modeAtauKapasitas or "SOLO"))
	local capacity = MODE_KAPASITAS[mode]
	if not capacity then
		return false, "Pintu tidak dikenal."
	end

	local existing = partyOf(userId)
	if existing then
		if existing.mode == mode then
			local mySlot = table.find(existing.order, userId) or 1
			HorrorPartyService.pindahKeZonaTunggu(player, mode, mySlot)
			commit()
			return true, nil, snapshot(existing)
		else
			return false, "Anda sudah menunggu di pintu " .. labelMode(existing.mode) .. ". Tekan Batal terlebih dahulu."
		end
	end

	if enterDoorGuard[mode] then
		if isRealPlayer and messenger then
			messenger(userId, PESAN_PINTU_TERKUNCI, "PINTU " .. labelMode(mode))
		end
		return false, PESAN_PINTU_TERKUNCI
	end
	enterDoorGuard[mode] = true

	local okEnter, retOk, retErr, retSnap = pcall(function()
		-- Pintu sedang terkunci sampai semua anggota berangkat dikonfirmasi masuk Chapter 1 atau ditangani jika gagal
		if doorLocks[mode] then
			if isRealPlayer and messenger then
				messenger(userId, PESAN_PINTU_TERKUNCI, "PINTU " .. labelMode(mode))
			end
			return false, PESAN_PINTU_TERKUNCI, nil
		end

		-- Cari antrean aktif di pintu mode ini (termasuk SOLO: maksimal 1 antrean aktif per pintu)
		local ids = {}
		for id in pairs(parties) do table.insert(ids, id) end
		table.sort(ids)

		local activeDoorParty = nil
		for _, id in ipairs(ids) do
			local p = parties[id]
			if p and p.mode == mode then
				activeDoorParty = p
				break
			end
		end

		if activeDoorParty then
			if (not activeDoorParty.locked) and (#activeDoorParty.order < activeDoorParty.capacity) then
				-- Selama countdown, pemain masih boleh bergabung sesuai kapasitas tanpa mengulang countdown
				table.insert(activeDoorParty.order, userId)
				activeDoorParty.memberNames[userId] = player.Name
				partyIdByUser[userId] = activeDoorParty.id
				local slotIdx = #activeDoorParty.order
				HorrorPartyService.pindahKeZonaTunggu(player, mode, slotIdx)

				if #activeDoorParty.order >= activeDoorParty.capacity then
					local now = os.clock()
					activeDoorParty.locked = true
					activeDoorParty.phase = "departing"
					activeDoorParty.expiredNoticeUntil = 0
					local sisaSekarang = math.max(1, math.ceil((activeDoorParty.timerEndTime or (now + COUNTDOWN_SECONDS)) - now))
					if sisaSekarang > COUNTDOWN_SECONDS then
						activeDoorParty.timerEndTime = now + COUNTDOWN_SECONDS
						activeDoorParty.remainingSeconds = COUNTDOWN_SECONDS
					end
				end

				commit()
				return true, nil, snapshot(activeDoorParty)
			else
				-- Antrean pintu ini sudah penuh / sedang dalam proses berangkat; cegah keberangkatan ganda
				local msg = (mode == "SOLO") and PESAN_PINTU_TERKUNCI
					or string.format("Antrean pintu %s penuh (%d/%d). Tunggu sebentar…", labelMode(mode), #activeDoorParty.order, activeDoorParty.capacity)
				if isRealPlayer and messenger then
					messenger(userId, msg, "PINTU " .. labelMode(mode))
				end
				return false, msg, nil
			end
		end

		-- Belum ada antrean maupun kunci di pintu ini: buka antrean baru sesuai kapasitas pintu
		lastPartyId += 1
		local now = os.clock()
		local isSolo = (mode == "SOLO")
		local durasiAwal = isSolo and COUNTDOWN_SECONDS or WAIT_ROUND_SECONDS
		local party = {
			id = "P" .. tostring(lastPartyId),
			hostUserId = userId,
			capacity = capacity,
			order = { userId },
			memberNames = { [userId] = player.Name },
			locked = isSolo,
			mode = mode,
			phase = isSolo and "departing" or "waiting",
			harusLengkap = isSolo,
			isMock = isMockPlayer,
			round = 1,
			expiredNoticeUntil = 0,
			timerEndTime = now + durasiAwal,
			remainingSeconds = durasiAwal,
		}
		parties[party.id] = party
		partyIdByUser[userId] = party.id
		HorrorPartyService.pindahKeZonaTunggu(player, mode, 1)
		commit()
		jalankanLoopTimer(party.id)
		return true, nil, snapshot(party)
	end)

	enterDoorGuard[mode] = nil
	if not okEnter then
		warn("[HorrorParty] enterDoor error: " .. tostring(retOk))
		return false, "Gagal memproses pintu."
	end
	return retOk, retErr, retSnap
end

function HorrorPartyService.createParty(player, modeAtauKapasitas)
	local mode = "SOLO"
	if type(modeAtauKapasitas) == "string" then
		mode = string.upper(modeAtauKapasitas)
	elseif type(modeAtauKapasitas) == "number" then
		for k, v in pairs(MODE_KAPASITAS) do
			if v == math.floor(modeAtauKapasitas) then mode = k end
		end
	end
	return HorrorPartyService.enterDoor(player, mode)
end

function HorrorPartyService.joinParty(player, partyId)
	if type(partyId) == "string" and parties[partyId] then
		return HorrorPartyService.enterDoor(player, parties[partyId].mode)
	end
	return false, "Rombongan tidak ditemukan."
end

function HorrorPartyService.leaveParty(player, reason)
	local isRealPlayer = (typeof(player) == "Instance" and player:IsA("Player"))
	if isRealPlayer and reason ~= "disconnect" and player:GetAttribute("DalamRombongan") then
		return false, "Perjalanan sedang berlangsung."
	end
	local userId = player.UserId
	local party = partyOf(userId)
	if not party then
		if isRealPlayer and reason ~= "disconnect" and player.Parent == Players and player:GetAttribute("DiZonaTungguLobi") == true then
			HorrorPartyService.pindahKePeronAman(player, player:GetAttribute("ModePintuLobi") or "SOLO")
		end
		return false, "Anda tidak berada di rombongan."
	end

	local oldMode = party.mode
	local wasHost = party.hostUserId == userId
	local wasLockedOrFull = party.locked or (party.phase == "departing") or (#party.order >= party.capacity)

	for index, value in ipairs(party.order) do
		if value == userId then
			table.remove(party.order, index)
			break
		end
	end
	party.memberNames[userId] = nil
	partyIdByUser[userId] = nil

	-- Pindahkan pemain yang menekan Batal kembali ke titik aman di peron
	if isRealPlayer and reason ~= "disconnect" and player.Parent == Players then
		HorrorPartyService.pindahKePeronAman(player, oldMode)
	end

	local closed = false
	local newHost = nil
	if #party.order == 0 then
		timerToken[party.id] = (timerToken[party.id] or 0) + 1
		parties[party.id] = nil
		closed = true
	else
		if wasHost then
			party.hostUserId = party.order[1]
			newHost = party.hostUserId
		end
		-- Lanjutkan countdown yang sudah berjalan selama masih ada anggota (buka kunci slot bila sebelumnya penuh)
		if party.locked and #party.order < party.capacity then
			party.locked = false
			party.phase = "waiting"
		end
		-- Rapikan posisi slot anggota yang masih menunggu
		for idx, uid in ipairs(party.order) do
			local pSisa = Players:GetPlayerByUserId(uid)
			if pSisa then
				HorrorPartyService.pindahKeZonaTunggu(pSisa, oldMode, idx)
			end
		end
	end

	commit()

	return true, nil, {
		partyId = party.id,
		leftUserId = userId,
		closed = closed,
		hostMovedTo = newHost,
		hostMovedToName = newHost and party.memberNames[newHost] or nil,
		reason = reason,
	}
end

function HorrorPartyService.startDeparture(player)
	local party = partyOf(player.UserId)
	if not party then return false, "Anda tidak berada di rombongan." end
	if #party.order < party.capacity then
		return false, string.format("Menunggu pemain — %d/%d", #party.order, party.capacity)
	end
	return true, nil, snapshot(party)
end

function HorrorPartyService.getStateFor(player)
	local userId = player.UserId
	local mine = partyOf(userId)
	local snap = snapshot(mine)
	return {
		userId = userId,
		party = snap,
		parties = partyList(),
		doorLocks = HorrorPartyService.getDoorLocks(),
		maxCapacity = MAX_CAPACITY,
		countdownSeconds = snap and snap.remainingSeconds or COUNTDOWN_SECONDS,
	}
end

function HorrorPartyService.getParty(partyId) return parties[partyId] end
function HorrorPartyService.countParties()
	local n = 0
	for _ in pairs(parties) do n += 1 end
	return n
end

return HorrorPartyService
