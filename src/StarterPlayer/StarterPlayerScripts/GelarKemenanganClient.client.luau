-- GelarKemenanganClient: Animasi kilau lembut pada badge gelar lobi (Penjelajah Rel & Raja KM 20) + notifikasi singkat saat naik gelar
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local pemain = Players.LocalPlayer
local playerGui = pemain:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("HorrorRemotes", 30)
local remoteGelar = remotes and remotes:WaitForChild("NotifGelarKemenangan", 30)

-- UI Notifikasi singkat "Gelar baru: ..." saat pemain kembali ke lobi & naik tingkat
local guiNotif = Instance.new("ScreenGui")
guiNotif.Name = "NotifGelarKemenanganGui"
guiNotif.IgnoreGuiInset = true
guiNotif.ResetOnSpawn = false
guiNotif.DisplayOrder = 52
guiNotif.Parent = playerGui

local kartuNotif = Instance.new("Frame", guiNotif)
kartuNotif.Name = "KartuNotifGelar"
kartuNotif.AnchorPoint = Vector2.new(0.5, 0)
kartuNotif.Position = UDim2.new(0.5, 0, 0, -70)
kartuNotif.Size = UDim2.fromOffset(310, 48)
kartuNotif.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
kartuNotif.BackgroundTransparency = 0.14
kartuNotif.BorderSizePixel = 0
kartuNotif.Visible = false
Instance.new("UICorner", kartuNotif).CornerRadius = UDim.new(0, 10)
local strokeNotif = Instance.new("UIStroke", kartuNotif)
strokeNotif.Color = Color3.fromHex("#FFD76A")
strokeNotif.Thickness = 1.6

local lblNotif = Instance.new("TextLabel", kartuNotif)
lblNotif.Size = UDim2.new(1, -24, 1, 0)
lblNotif.Position = UDim2.fromOffset(12, 0)
lblNotif.BackgroundTransparency = 1
lblNotif.Font = Enum.Font.GothamBold
lblNotif.TextSize = 15
lblNotif.TextColor3 = Color3.fromRGB(244, 240, 232)
lblNotif.Text = ""

local tokenNotif = 0
local function tampilkanNotifGelar(jumlahMenang, hexWarna)
	tokenNotif += 1
	local myToken = tokenNotif
	local okCol, col = pcall(Color3.fromHex, tostring(hexWarna or "#FFD76A"))
	local warna = okCol and col or Color3.fromHex("#FFD76A")

	strokeNotif.Color = warna
	lblNotif.Text = "Warna kemenangan baru • " .. tostring(jumlahMenang or 0) .. " Menang"
	lblNotif.TextColor3 = warna
	kartuNotif.Position = UDim2.new(0.5, 0, 0, -64)
	kartuNotif.Visible = true

	TweenService:Create(kartuNotif, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 24),
	}):Play()

	task.delay(4.2, function()
		if tokenNotif ~= myToken then return end
		local twOut = TweenService:Create(kartuNotif, TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0, -64),
		})
		twOut:Play()
		twOut.Completed:Connect(function()
			if tokenNotif == myToken then
				kartuNotif.Visible = false
			end
		end)
	end)
end

-- Papan Kemenangan Top 10 interaktif (bisa di-scroll ke bawah) pada dinding HallTiket
local scrollTop10 = nil
local function pastikanPapanTop10Gui()
	if scrollTop10 and scrollTop10.Parent then return scrollTop10 end
	local lobby = workspace:FindFirstChild("HorrorLobby")
	local papan = lobby and lobby:FindFirstChild("PapanKemenanganTop10")
	local layar = papan and papan:FindFirstChild("LayarPapan")
	if not (layar and layar:IsA("BasePart")) then return nil end

	local lama = playerGui:FindFirstChild("PapanKemenanganTop10Gui")
	if lama then lama:Destroy() end

	local sg = Instance.new("SurfaceGui")
	sg.Name = "PapanKemenanganTop10Gui"
	sg.Adornee = layar
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	sg.AlwaysOnTop = false
	sg.LightInfluence = 0.08
	sg.MaxDistance = 75
	sg.ResetOnSpawn = false
	sg.Parent = playerGui

	local bg = Instance.new("Frame", sg)
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(11, 13, 19)
	bg.BorderSizePixel = 0

	-- Header gaya papan stasiun
	local header = Instance.new("Frame", bg)
	header.Size = UDim2.new(1, 0, 0, 74)
	header.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	header.BorderSizePixel = 0

	local garisH = Instance.new("Frame", header)
	garisH.Size = UDim2.new(1, 0, 0, 3)
	garisH.Position = UDim2.new(0, 0, 1, -3)
	garisH.BackgroundColor3 = Color3.fromHex("#FFD76A")
	garisH.BorderSizePixel = 0

	local judul = Instance.new("TextLabel", header)
	judul.Size = UDim2.new(1, -28, 0, 42)
	judul.Position = UDim2.fromOffset(14, 6)
	judul.BackgroundTransparency = 1
	judul.Font = Enum.Font.Oswald
	judul.TextSize = 36
	judul.TextXAlignment = Enum.TextXAlignment.Left
	judul.TextColor3 = Color3.fromHex("#FFD76A")
	judul.Text = "PAPAN KEMENANGAN  •  TOP 10"

	local sub = Instance.new("TextLabel", header)
	sub.Size = UDim2.new(1, -28, 0, 22)
	sub.Position = UDim2.fromOffset(14, 46)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamMedium
	sub.TextSize = 14
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(172, 180, 196)
	sub.Text = "Scroll ke bawah untuk melihat 10 pemain teratas"

	local sc = Instance.new("ScrollingFrame", bg)
	sc.Name = "DaftarTop10"
	sc.Size = UDim2.new(1, -20, 1, -88)
	sc.Position = UDim2.fromOffset(10, 80)
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 10
	sc.ScrollBarImageColor3 = Color3.fromHex("#FFD76A")
	sc.CanvasSize = UDim2.fromOffset(0, 0)
	sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sc.Active = true

	local lay = Instance.new("UIListLayout", sc)
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder

	local pad = Instance.new("UIPadding", sc)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 14)

	scrollTop10 = sc
	return sc
end

local WARNA_RANK = {
	[1] = Color3.fromHex("#FFD76A"),
	[2] = Color3.fromRGB(210, 218, 230),
	[3] = Color3.fromHex("#F7AC59"),
}

local cacheAvatar = {}

local function ambilFotoAvatar(uid, imgLabel)
	if type(uid) ~= "number" or uid <= 0 then return end
	if cacheAvatar[uid] then
		imgLabel.Image = cacheAvatar[uid]
		return
	end
	task.spawn(function()
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and type(url) == "string" and url ~= "" then
			cacheAvatar[uid] = url
			if imgLabel and imgLabel.Parent then
				imgLabel.Image = url
			end
		end
	end)
end

local function renderTop10(daftar)
	local sc = pastikanPapanTop10Gui()
	if not sc then return end
	for _, ch in ipairs(sc:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	if type(daftar) ~= "table" or #daftar == 0 then
		local kosong = Instance.new("Frame", sc)
		kosong.Size = UDim2.new(1, 0, 0, 56)
		kosong.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
		kosong.BorderSizePixel = 0
		Instance.new("UICorner", kosong).CornerRadius = UDim.new(0, 8)
		local lbl = Instance.new("TextLabel", kosong)
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 18
		lbl.TextColor3 = Color3.fromRGB(170, 178, 192)
		lbl.Text = "Belum ada data kemenangan."
		return
	end

	for idx, item in ipairs(daftar) do
		local baris = Instance.new("Frame", sc)
		baris.Name = "Rank_" .. idx
		baris.LayoutOrder = idx
		baris.Size = UDim2.new(1, 0, 0, 58)
		baris.BackgroundColor3 = (idx <= 3) and Color3.fromRGB(22, 26, 38) or Color3.fromRGB(16, 19, 28)
		baris.BorderSizePixel = 0
		Instance.new("UICorner", baris).CornerRadius = UDim.new(0, 8)
		if idx <= 3 then
			local st = Instance.new("UIStroke", baris)
			st.Color = WARNA_RANK[idx]
			st.Thickness = 1.4
			st.Transparency = 0.35
		end

		local lRank = Instance.new("TextLabel", baris)
		lRank.Size = UDim2.fromOffset(52, 58)
		lRank.Position = UDim2.fromOffset(6, 0)
		lRank.BackgroundTransparency = 1
		lRank.Font = Enum.Font.Oswald
		lRank.TextSize = 30
		lRank.TextColor3 = WARNA_RANK[idx] or Color3.fromRGB(154, 162, 178)
		lRank.Text = "#" .. tostring(item.rank or idx)

		-- Foto profil avatar bulat di samping peringkat
		local imgAvatar = Instance.new("ImageLabel", baris)
		imgAvatar.Name = "AvatarProfil"
		imgAvatar.Size = UDim2.fromOffset(44, 44)
		imgAvatar.Position = UDim2.fromOffset(62, 7)
		imgAvatar.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
		imgAvatar.BorderSizePixel = 0
		imgAvatar.ScaleType = Enum.ScaleType.Crop
		imgAvatar.Image = ""
		Instance.new("UICorner", imgAvatar).CornerRadius = UDim.new(1, 0)
		local stAv = Instance.new("UIStroke", imgAvatar)
		stAv.Color = WARNA_RANK[idx] or Color3.fromRGB(96, 106, 126)
		stAv.Thickness = (idx <= 3) and 1.8 or 1.2
		ambilFotoAvatar(item.userId, imgAvatar)

		local lNama = Instance.new("TextLabel", baris)
		lNama.Size = UDim2.new(1, -264, 1, 0)
		lNama.Position = UDim2.fromOffset(118, 0)
		lNama.BackgroundTransparency = 1
		lNama.Font = Enum.Font.GothamBold
		lNama.TextSize = 20
		lNama.TextXAlignment = Enum.TextXAlignment.Left
		lNama.TextTruncate = Enum.TextTruncate.AtEnd
		lNama.TextColor3 = Color3.fromRGB(240, 242, 248)
		lNama.Text = tostring(item.nama or "?")

		local okHex, colMenang = pcall(Color3.fromHex, tostring(item.hex or "#B6BDC7"))

		local lMenang = Instance.new("TextLabel", baris)
		lMenang.Size = UDim2.fromOffset(132, 58)
		lMenang.Position = UDim2.new(1, -142, 0, 0)
		lMenang.BackgroundTransparency = 1
		lMenang.Font = Enum.Font.Oswald
		lMenang.TextSize = 26
		lMenang.TextXAlignment = Enum.TextXAlignment.Right
		lMenang.TextColor3 = okHex and colMenang or Color3.fromHex("#B6BDC7")
		lMenang.Text = tostring(item.menang or 0) .. " Menang"
	end
end

task.spawn(function()
	for _ = 1, 20 do
		if pastikanPapanTop10Gui() then
			if remoteGelar then
				remoteGelar:FireServer("minta_top10")
			end
			break
		end
		task.wait(0.5)
	end
end)

if remoteGelar then
	remoteGelar.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then
			if payload.jenis == "gelar_baru" then
				tampilkanNotifGelar(payload.menang, payload.hex)
			elseif payload.jenis == "top10_kemenangan" then
				renderTop10(payload.daftar)
			end
		end
	end)
end

local function apakahPemainDiLobi(p)
	if not p or p.Parent ~= Players then return false end
	if p:GetAttribute("DalamRombongan") == true then return false end
	if p:GetAttribute("ModePantauAdmin") == true then return false end
	local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	local pos = hrp.Position
	if pos.X < 45 or pos.X > 148 or pos.Z < -118 or pos.Z > 42 then
		return false
	end
	return true
end

-- Animasi kilau lembut yang menyapu teks gelar (Penjelajah Rel: sesekali, Raja KM 20: perlahan berulang)
-- Sekaligus menyembunyikan TagGelarKemenangan serta menyembunyikan TagKepalaAdmin (DEVELOPER) dan EfekAdminPelangi dari pandangan diri sendiri begitu masuk ke dalam game, sementara pemain lain tetap bisa melihat badge DEVELOPER.
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local lokalSedangMain = (pemain.CameraMode == Enum.CameraMode.LockFirstPerson)
		or (_G._ModeFirstPersonChapter1 == true)
		or (_G._SedangDalamPerjalananChapter1 == true)
		or (not apakahPemainDiLobi(pemain))
	for _, p in ipairs(Players:GetPlayers()) do
		local kar = p.Character
		local head = kar and kar:FindFirstChild("Head")
		local bb = head and head:FindFirstChild("TagGelarKemenangan")
		if bb and bb:IsA("BillboardGui") then
			local bolehTampil = (not lokalSedangMain) and apakahPemainDiLobi(p)
			if bb.Enabled ~= bolehTampil then
				bb.Enabled = bolehTampil
			end
		end

		local tagAdmin = head and head:FindFirstChild("TagKepalaAdmin")
		local fxAdmin = head and head:FindFirstChild("EfekAdminPelangi")
		local tampilAdminDiLayarIni = (p ~= pemain) or (not lokalSedangMain)
		if tagAdmin and tagAdmin:IsA("BillboardGui") then
			if tagAdmin.Enabled ~= tampilAdminDiLayarIni then
				tagAdmin.Enabled = tampilAdminDiLayarIni
			end
		end
		if fxAdmin and fxAdmin:IsA("ParticleEmitter") then
			if fxAdmin.Enabled ~= tampilAdminDiLayarIni then
				fxAdmin.Enabled = tampilAdminDiLayarIni
				if not tampilAdminDiLayarIni then
					fxAdmin:Clear()
				end
			end
		end
		if bb and bb.Enabled then
			local kartu = bb:FindFirstChild("KartuGelar")
			local lbl = kartu and (kartu:FindFirstChild("JumlahMenang") or kartu:FindFirstChild("NamaGelar"))
			local grad = lbl and lbl:FindFirstChild("KilauTeksGelar")
			local baseB = tonumber(bb:GetAttribute("BaseBrightness")) or 1.0
			if grad and grad:IsA("UIGradient") then
				local mode = grad:GetAttribute("ModeKilau")
				if mode == "kilau_hijau" then
					-- Nyala emerald lembut + sapuan kilau setiap 4.4 detik
					bb.Brightness = baseB + math.sin(t * 2.1) * 0.16
					local fase = t % 4.4
					if fase < 1.5 then
						grad.Offset = Vector2.new(-1.1 + (fase / 1.5) * 2.2, 0)
					else
						grad.Offset = Vector2.new(-1.1, 0)
					end
				elseif mode == "kilau_biru" then
					-- Nyala cyan elektrik + sapuan cahaya setiap 3.6 detik
					bb.Brightness = baseB + math.sin(t * 2.6) * 0.22
					local fase = t % 3.6
					if fase < 1.4 then
						grad.Offset = Vector2.new(-1.1 + (fase / 1.4) * 2.2, 0)
					else
						grad.Offset = Vector2.new(-1.1, 0)
					end
				elseif mode == "kilau_plasma" or mode == "ungu_biru" then
					-- Nyala plasma ungu-biru menyapu hidup setiap 2.8 detik
					bb.Brightness = baseB + math.sin(t * 3.1) * 0.28
					local fase = t % 2.8
					if fase < 1.5 then
						grad.Offset = Vector2.new(-1.1 + (fase / 1.5) * 2.2, 0)
					else
						grad.Offset = Vector2.new(-1.1, 0)
					end
				elseif mode == "kilau_api" then
					-- Nyala api emas membara mengalir konstan (siklus 2.5 detik)
					bb.Brightness = baseB + math.sin(t * 3.8) * 0.32
					local fase = (t % 2.5) / 2.5
					grad.Offset = Vector2.new(-1.1 + fase * 2.2, 0)
				elseif mode == "mahkota_emas" or mode == "emas" then
					-- Nyala emas prisma mythic mengalir terus & berkilau mewah (siklus 2.4 detik)
					bb.Brightness = baseB + math.sin(t * 4.2) * 0.38
					local fase = (t % 2.4) / 2.4
					grad.Offset = Vector2.new(-1.1 + fase * 2.2, 0)
				end
			end
			local stGrad = kartu and kartu:FindFirstChild("KilauBingkaiEmas", true)
			if stGrad and stGrad:IsA("UIGradient") then
				stGrad.Rotation = (t * 28) % 360
			end
		end
	end
end)
