-- ChatSesiClient: Sinkronisasi channel chat lokal saat pemain pindah antara Lobi dan Chapter 1,
-- memastikan TargetTextChannel kembali ke RBXGeneral saat pulang ke Lobi dan memberi pesan jelas jika whisper beda sesi ditolak.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local pemain = Players.LocalPlayer
local terakhirSesiReset = tostring(pemain:GetAttribute("SesiChatId") or "LOBBY")
local terakhirResetPada = 0

local function ambilChannelUmum()
	local folder = TextChatService:FindFirstChild("TextChannels")
	local rbxGen = (folder and folder:FindFirstChild("RBXGeneral")) or TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGen and rbxGen:IsA("TextChannel") then
		return rbxGen
	end
	return nil
end

local function tampilkanPesanSistem(teks)
	local folder = TextChatService:FindFirstChild("TextChannels")
	local rbxSys = (folder and folder:FindFirstChild("RBXSystem")) or TextChatService:FindFirstChild("RBXSystem", true)
	if rbxSys and rbxSys:IsA("TextChannel") then
		pcall(function()
			rbxSys:DisplaySystemMessage(teks)
		end)
	end
end

local function apakahWhisperTerlarang(channel)
	if not channel or not channel:IsA("TextChannel") then
		return false
	end
	if string.sub(channel.Name, 1, 10) ~= "RBXWhisper" then
		return false
	end
	local mySession = tostring(pemain:GetAttribute("SesiChatId") or "LOBBY")
	for _, ts in ipairs(channel:GetChildren()) do
		if ts:IsA("TextSource") then
			if ts.UserId == pemain.UserId and ts.CanSend == false then
				return true
			elseif ts.UserId ~= pemain.UserId then
				local target = Players:GetPlayerByUserId(ts.UserId)
				local targetSession = target and tostring(target:GetAttribute("SesiChatId") or "LOBBY") or nil
				if targetSession and targetSession ~= mySession then
					return true
				end
			end
		end
	end
	local u1, u2 = string.match(channel.Name, "^RBXWhisper:(-?%d+)_(-?%d+)$")
	for _, uidStr in ipairs({ u1, u2 }) do
		local uid = tonumber(uidStr)
		if uid and uid ~= pemain.UserId then
			local target = Players:GetPlayerByUserId(uid)
			local targetSession = target and tostring(target:GetAttribute("SesiChatId") or "LOBBY") or nil
			if targetSession and targetSession ~= mySession then
				return true
			end
		end
	end
	return false
end

local function dapatkanInputBar()
	local inputConfig = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	if not inputConfig then
		inputConfig = TextChatService:WaitForChild("ChatInputBarConfiguration", 15)
	end
	return inputConfig
end

local koneksiTargetChannel = {}

local function perbaruiTargetChat(beritahuJikaWhisperDitolak)
	local inputConfig = dapatkanInputBar()
	if not inputConfig then
		return
	end
	local target = inputConfig.TargetTextChannel
	local rbxGen = ambilChannelUmum()
	if not target or not target:IsA("TextChannel") then
		if rbxGen then
			inputConfig.TargetTextChannel = rbxGen
		end
		return
	end
	if apakahWhisperTerlarang(target) then
		if rbxGen then
			inputConfig.TargetTextChannel = rbxGen
		end
		if beritahuJikaWhisperDitolak then
			tampilkanPesanSistem("<font color='#ff9e7d'>Whisper dibatasi: pemain tersebut sedang berada di sesi yang berbeda.</font>")
		end
	end
end

local function pantauWhisperTerpilih(channel)
	for _, conn in ipairs(koneksiTargetChannel) do
		conn:Disconnect()
	end
	koneksiTargetChannel = {}
	if not channel or string.sub(channel.Name, 1, 10) ~= "RBXWhisper" then
		return
	end
	for _, ts in ipairs(channel:GetChildren()) do
		if ts:IsA("TextSource") and ts.UserId == pemain.UserId then
			table.insert(koneksiTargetChannel, ts:GetPropertyChangedSignal("CanSend"):Connect(function()
				perbaruiTargetChat(true)
			end))
		end
	end
	table.insert(koneksiTargetChannel, channel.ChildAdded:Connect(function(child)
		if child:IsA("TextSource") and child.UserId == pemain.UserId then
			table.insert(koneksiTargetChannel, child:GetPropertyChangedSignal("CanSend"):Connect(function()
				perbaruiTargetChat(true)
			end))
			task.defer(function()
				perbaruiTargetChat(true)
			end)
		end
	end))
	task.delay(0.15, function()
		perbaruiTargetChat(false)
	end)
end

local inputBar = dapatkanInputBar()
if inputBar then
	inputBar:GetPropertyChangedSignal("TargetTextChannel"):Connect(function()
		pantauWhisperTerpilih(inputBar.TargetTextChannel)
		perbaruiTargetChat(true)
	end)
	pantauWhisperTerpilih(inputBar.TargetTextChannel)
end

local function pantauSesiPemainLain(plr)
	plr:GetAttributeChangedSignal("SesiChatId"):Connect(function()
		perbaruiTargetChat(true)
	end)
end

for _, plr in ipairs(Players:GetPlayers()) do
	pantauSesiPemainLain(plr)
end
Players.PlayerAdded:Connect(pantauSesiPemainLain)

local function bersihkanRiwayatChatLokal(sesiBaru)
	local idSesi = tostring(sesiBaru or pemain:GetAttribute("SesiChatId") or "LOBBY")
	local now = os.clock()
	if idSesi == terakhirSesiReset and (now - terakhirResetPada) < 0.8 then
		return
	end
	terakhirSesiReset = idSesi
	terakhirResetPada = now

	local inputConfig = dapatkanInputBar()
	local rbxGen = ambilChannelUmum()
	if not rbxGen then
		local tc = TextChatService:FindFirstChild("TextChannels")
		rbxGen = tc and tc:WaitForChild("RBXGeneral", 5) or TextChatService:WaitForChild("RBXGeneral", 5)
	end
	if inputConfig and rbxGen and rbxGen:IsA("TextChannel") then
		inputConfig.TargetTextChannel = rbxGen
	end
	if rbxGen and rbxGen:IsA("TextChannel") then
		task.spawn(function()
			-- Tunggu sebentar jika TextSource milik pemain di RBXGeneral belum direplikasi
			local function punyaTextSourceSendiri()
				for _, ch in ipairs(rbxGen:GetChildren()) do
					if ch:IsA("TextSource") and ch.UserId == pemain.UserId then
						return true
					end
				end
				return false
			end
			local t0 = os.clock()
			while not punyaTextSourceSendiri() and os.clock() - t0 < 2.0 do
				task.wait(0.05)
			end
			pcall(function()
				rbxGen:SendAsync("/clear")
			end)
		end)
	end
end

pemain:GetAttributeChangedSignal("SesiChatId"):Connect(function()
	local sesiBaru = tostring(pemain:GetAttribute("SesiChatId") or "LOBBY")
	local rbxGen = ambilChannelUmum()
	if inputBar and rbxGen then
		local cur = inputBar.TargetTextChannel
		if not cur or apakahWhisperTerlarang(cur) or sesiBaru == "LOBBY" then
			inputBar.TargetTextChannel = rbxGen
		end
	end
	if sesiBaru ~= terakhirSesiReset then
		bersihkanRiwayatChatLokal(sesiBaru)
	end
end)

task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes", 20)
	local remReset = remotes and remotes:WaitForChild("ResetChatSesi", 20)
	if remReset and remReset:IsA("RemoteEvent") then
		remReset.OnClientEvent:Connect(function(sesiBaru)
			bersihkanRiwayatChatLokal(sesiBaru)
		end)
	end
end)

task.defer(function()
	perbaruiTargetChat(false)
end)
