-- ChatSesiService: Pemisahan pengiriman chat server-side per sesi aktif (LOBBY vs masing-masing sesi Chapter 1).
-- Mengatur RBXGeneral, seluruh channel RBXWhisper:*, bubble chat (via ShouldDeliverCallback), dan koneksi ulang saat kembali ke Lobi.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local ChatSesiService = {}

local SESI_LOBI = "LOBBY"

local folderRemotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = "HorrorRemotes"
	folderRemotes.Parent = ReplicatedStorage
end

local remoteResetChat = folderRemotes:FindFirstChild("ResetChatSesi")
if not remoteResetChat then
	remoteResetChat = Instance.new("RemoteEvent")
	remoteResetChat.Name = "ResetChatSesi"
	remoteResetChat.Parent = folderRemotes
end

local sesiPerPemain = {} -- [Player] = string
local channelTerpasang = {} -- [TextChannel] = true
local whisperTerhubung = {} -- [TextChannel] = true
local sudahMulai = false
local debugTraceCb = nil

function ChatSesiService.setDebugTraceCallback(fn)
	debugTraceCb = fn
end

local function normalisasiSesiId(sesiId)
	if type(sesiId) ~= "string" or sesiId == "" then
		return SESI_LOBI
	end
	return sesiId
end

function ChatSesiService.ambilSesiChat(pemain)
	if typeof(pemain) ~= "Instance" or not pemain:IsA("Player") or pemain.Parent ~= Players then
		return nil
	end
	local sesi = sesiPerPemain[pemain]
	if type(sesi) == "string" and sesi ~= "" then
		return sesi
	end
	local attr = pemain:GetAttribute("SesiChatId")
	if type(attr) == "string" and attr ~= "" then
		sesiPerPemain[pemain] = attr
		return attr
	end
	if pemain:GetAttribute("DalamRombongan") == true or pemain:GetAttribute("ModePantauAdmin") == true then
		local fallback = "ADMIN_" .. tostring(pemain.UserId)
		sesiPerPemain[pemain] = fallback
		return fallback
	end
	return SESI_LOBI
end

function ChatSesiService.bolehBerkomunikasi(pengirim, penerima)
	if not pengirim or not penerima then
		return false
	end
	if pengirim.Parent ~= Players or penerima.Parent ~= Players then
		return false
	end
	if pengirim == penerima then
		return true
	end
	local sesiPengirim = ChatSesiService.ambilSesiChat(pengirim)
	local sesiPenerima = ChatSesiService.ambilSesiChat(penerima)
	return type(sesiPengirim) == "string" and sesiPengirim ~= "" and sesiPengirim == sesiPenerima
end

local function apakahChannelWhisper(channel)
	return channel and channel:IsA("TextChannel") and string.sub(channel.Name, 1, 10) == "RBXWhisper"
end

local function sinkronWhisperChannel(channel)
	if not apakahChannelWhisper(channel) then
		return
	end
	local sources = {}
	local playersDalamWhisper = {}
	local uidDitemukan = {}

	for _, child in ipairs(channel:GetChildren()) do
		if child:IsA("TextSource") then
			table.insert(sources, child)
			if not uidDitemukan[child.UserId] then
				uidDitemukan[child.UserId] = true
				local plr = Players:GetPlayerByUserId(child.UserId)
				if plr then
					table.insert(playersDalamWhisper, plr)
				end
			end
		end
	end

	local u1, u2 = string.match(channel.Name, "^RBXWhisper:(-?%d+)_(-?%d+)$")
	for _, uidStr in ipairs({ u1, u2 }) do
		local uid = tonumber(uidStr)
		if uid and not uidDitemukan[uid] then
			uidDitemukan[uid] = true
			local plr = Players:GetPlayerByUserId(uid)
			if plr then
				table.insert(playersDalamWhisper, plr)
			end
		end
	end

	local bolehWhisper = (#playersDalamWhisper >= 2)
	if bolehWhisper then
		local basis = playersDalamWhisper[1]
		for i = 2, #playersDalamWhisper do
			if not ChatSesiService.bolehBerkomunikasi(basis, playersDalamWhisper[i]) then
				bolehWhisper = false
				break
			end
		end
	end

	for _, ts in ipairs(sources) do
		if ts and ts.Parent == channel then
			ts.CanSend = bolehWhisper
		end
	end
end

local function sinkronSemuaWhisperPemain(pemain)
	if not pemain then
		return
	end
	local uid = pemain.UserId
	for _, d in ipairs(TextChatService:GetDescendants()) do
		if apakahChannelWhisper(d) then
			local terkait = false
			for _, child in ipairs(d:GetChildren()) do
				if child:IsA("TextSource") and child.UserId == uid then
					terkait = true
					break
				end
			end
			if not terkait then
				local u1, u2 = string.match(d.Name, "^RBXWhisper:(-?%d+)_(-?%d+)$")
				if tonumber(u1) == uid or tonumber(u2) == uid then
					terkait = true
				end
			end
			if terkait then
				sinkronWhisperChannel(d)
			end
		end
	end
end

local function cariChannelUmum()
	local folder = TextChatService:FindFirstChild("TextChannels")
	local rbxGen = (folder and folder:FindFirstChild("RBXGeneral")) or TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGen and rbxGen:IsA("TextChannel") then
		return rbxGen
	end
	return nil
end

local function pastikanTextSourceDiChannelUmum(pemain)
	if not pemain or pemain.Parent ~= Players then
		return
	end
	task.spawn(function()
		local rbxGen = cariChannelUmum()
		local deadline = os.clock() + 5
		while not rbxGen and os.clock() < deadline do
			task.wait(0.1)
			rbxGen = cariChannelUmum()
		end
		if not rbxGen or pemain.Parent ~= Players then
			return
		end
		local existingSource = nil
		for _, ch in ipairs(rbxGen:GetChildren()) do
			if ch:IsA("TextSource") and ch.UserId == pemain.UserId then
				existingSource = ch
				break
			end
		end
		if existingSource then
			existingSource.CanSend = true
		else
			local ok, src = pcall(function()
				return rbxGen:AddUserAsync(pemain.UserId)
			end)
			if ok and src and src:IsA("TextSource") then
				src.CanSend = true
			end
		end
	end)
end

local function pasangPenjagaChannel(channel)
	if not channel or not channel:IsA("TextChannel") then
		return
	end
	if channel.Name == "RBXSystem" then
		return
	end

	if not channelTerpasang[channel] then
		channelTerpasang[channel] = true
		channel.ShouldDeliverCallback = function(message, targetTextSource)
			local senderSource = message and message.TextSource
			if not senderSource or not targetTextSource then
				if debugTraceCb then
					pcall(debugTraceCb, channel.Name, senderSource and senderSource.UserId or nil, targetTextSource and targetTextSource.UserId or nil, nil, nil, false, "missing_source")
				end
				return false
			end
			local senderPlr = Players:GetPlayerByUserId(senderSource.UserId)
			local receiverPlr = Players:GetPlayerByUserId(targetTextSource.UserId)
			local hasil = ChatSesiService.bolehBerkomunikasi(senderPlr, receiverPlr)
			if debugTraceCb then
				pcall(
					debugTraceCb,
					channel.Name,
					senderSource.UserId,
					targetTextSource.UserId,
					senderPlr and ChatSesiService.ambilSesiChat(senderPlr) or "nil_plr",
					receiverPlr and ChatSesiService.ambilSesiChat(receiverPlr) or "nil_plr",
					hasil,
					tostring(message.Text or "")
				)
			end
			return hasil
		end
	end

	if apakahChannelWhisper(channel) then
		if not whisperTerhubung[channel] then
			whisperTerhubung[channel] = true
			channel.ChildAdded:Connect(function(child)
				if child:IsA("TextSource") then
					sinkronWhisperChannel(channel)
				end
			end)
			channel.ChildRemoved:Connect(function(child)
				if child:IsA("TextSource") then
					sinkronWhisperChannel(channel)
				end
			end)
		end
		sinkronWhisperChannel(channel)
	end
end

function ChatSesiService.setSementaraTanpaPenjaga(channel, nonaktif)
	if not channel or not channel:IsA("TextChannel") then
		return
	end
	if nonaktif then
		channelTerpasang[channel] = nil
		channel.ShouldDeliverCallback = nil
	else
		pasangPenjagaChannel(channel)
	end
end

function ChatSesiService.tetapkanSesiPemain(pemain, sesiId)
	if not sudahMulai then
		ChatSesiService.mulai()
	end
	if typeof(pemain) ~= "Instance" or not pemain:IsA("Player") or pemain.Parent ~= Players then
		return
	end
	local idBaru = normalisasiSesiId(sesiId)
	local idLama = sesiPerPemain[pemain]
	sesiPerPemain[pemain] = idBaru
	pemain:SetAttribute("SesiChatId", idBaru)

	sinkronSemuaWhisperPemain(pemain)
	pastikanTextSourceDiChannelUmum(pemain)

	if idLama ~= nil and idLama ~= idBaru then
		pcall(function()
			remoteResetChat:FireClient(pemain, idBaru)
		end)
		print(string.format("[ChatSesi] %s -> %s (reset riwayat klien)", pemain.Name, idBaru))
	elseif idLama ~= idBaru then
		print(string.format("[ChatSesi] %s -> %s", pemain.Name, idBaru))
	end
end

function ChatSesiService.masukSesiChapter1(daftarPemain, idSesi)
	if not sudahMulai then
		ChatSesiService.mulai()
	end
	local sesiTarget = normalisasiSesiId(idSesi)
	if sesiTarget == SESI_LOBI then
		sesiTarget = "CH1_" .. tostring(math.floor(os.clock() * 1000))
	end
	if type(daftarPemain) ~= "table" then
		return
	end
	for _, p in ipairs(daftarPemain) do
		if typeof(p) == "Instance" and p:IsA("Player") and p.Parent == Players then
			ChatSesiService.tetapkanSesiPemain(p, sesiTarget)
		end
	end
end

function ChatSesiService.kembalikanKeLobi(pemain)
	ChatSesiService.tetapkanSesiPemain(pemain, SESI_LOBI)
end

function ChatSesiService.mulai()
	if sudahMulai then
		return
	end
	sudahMulai = true

	for _, d in ipairs(TextChatService:GetDescendants()) do
		if d:IsA("TextChannel") then
			pasangPenjagaChannel(d)
		end
	end

	TextChatService.DescendantAdded:Connect(function(d)
		if d:IsA("TextChannel") then
			pasangPenjagaChannel(d)
		elseif d:IsA("TextSource") and d.Parent and d.Parent:IsA("TextChannel") then
			pasangPenjagaChannel(d.Parent)
		end
	end)

	Players.PlayerAdded:Connect(function(plr)
		if not sesiPerPemain[plr] then
			ChatSesiService.kembalikanKeLobi(plr)
		end
	end)

	Players.PlayerRemoving:Connect(function(plr)
		sesiPerPemain[plr] = nil
		sinkronSemuaWhisperPemain(plr)
	end)

	for _, plr in ipairs(Players:GetPlayers()) do
		if not sesiPerPemain[plr] then
			if plr:GetAttribute("DalamRombongan") == true then
				ChatSesiService.tetapkanSesiPemain(plr, "ADMIN_" .. tostring(plr.UserId))
			else
				ChatSesiService.kembalikanKeLobi(plr)
			end
		end
	end
end

return ChatSesiService
