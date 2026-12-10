-- KemenanganGelarService: Sistem kemenangan & gelar overhead khusus Lobi untuk Kereta Terakhir: KM 20
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KemenanganGelarService = {}

local NAMA_STORE_UTAMA = "KeretaTerakhirKM20_Kemenangan_v1"
local NAMA_STORE_TOP10 = "KeretaTerakhirKM20_TopMenang_v1"
local NAMA_STORE_PROGRES = "KeretaTerakhirKM20_ProgresChapter_v1"
local dataStore = nil
local orderedStore = nil
local progresStore = nil
local function ambilStore()
	if dataStore then return dataStore end
	local ok, ds = pcall(function()
		return DataStoreService:GetDataStore(NAMA_STORE_UTAMA)
	end)
	if ok and ds then
		dataStore = ds
	end
	return dataStore
end
local function ambilOrderedStore()
	if orderedStore then return orderedStore end
	local ok, ods = pcall(function()
		return DataStoreService:GetOrderedDataStore(NAMA_STORE_TOP10)
	end)
	if ok and ods then
		orderedStore = ods
	end
	return orderedStore
end
local function ambilProgresStore()
	if progresStore then return progresStore end
	local ok, ps = pcall(function()
		return DataStoreService:GetDataStore(NAMA_STORE_PROGRES)
	end)
	if ok and ps then
		progresStore = ps
	end
	return progresStore
end

local folderRemotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = "HorrorRemotes"
	folderRemotes.Parent = ReplicatedStorage
end
local remoteGelar = folderRemotes:FindFirstChild("NotifGelarKemenangan")
if not remoteGelar then
	remoteGelar = Instance.new("RemoteEvent")
	remoteGelar.Name = "NotifGelarKemenangan"
	remoteGelar.Parent = folderRemotes
end

local DAFTAR_GELAR = {
	{ id = 1, min = 0,  max = 0,          nama = "Penumpang Baru",  warna = Color3.fromHex("#B6BDC7"), hex = "#B6BDC7", efek = "bersih" },
	{ id = 2, min = 1,  max = 5,          nama = "Pemula",          warna = Color3.fromHex("#78DB9D"), hex = "#78DB9D", efek = "garis_bawah" },
	{ id = 3, min = 6,  max = 15,         nama = "Penumpang Tetap", warna = Color3.fromHex("#75BAFF"), hex = "#75BAFF", efek = "bingkai_tiket" },
	{ id = 4, min = 16, max = 30,         nama = "Penjelajah Rel",  warna = Color3.fromHex("#BC8CFF"), hex = "#BC8CFF", efek = "gradasi_kilau" },
	{ id = 5, min = 31, max = 50,         nama = "Veteran KM 20",   warna = Color3.fromHex("#F7AC59"), hex = "#F7AC59", efek = "bingkai_tembaga" },
	{ id = 6, min = 51, max = math.huge,  nama = "Raja KM 20",      warna = Color3.fromHex("#FFD76A"), hex = "#FFD76A", efek = "mahkota_emas" },
}

local cacheMenang = {}       -- [userId] = number
local cacheProgres = {}      -- [userId] = { chapter1Tamat=bool, chapter1Jumlah=num, chapter1TamatPertama=num?, chapter1TamatTerakhir=num?, chapterTerbuka=num }
local pendingNaikGelar = {}  -- [userId] = namaGelarBaru

local function buatProgresDefault()
	return {
		chapter1Tamat = false,
		chapter1Jumlah = 0,
		chapter1TamatPertama = nil,
		chapter1TamatTerakhir = nil,
		chapterTerbuka = 1,
	}
end

local function simpanProgresChapter(userId, dataProgres, progresOpsional)
	if type(userId) ~= "number" or userId <= 0 or type(dataProgres) ~= "table" then return true end
	local ps = progresOpsional or ambilProgresStore()
	if not ps then return false end
	local ok, err = pcall(function()
		ps:UpdateAsync("prog_" .. tostring(userId), function(lama)
			local res = type(lama) == "table" and table.clone(lama) or buatProgresDefault()
			if dataProgres.chapter1Tamat then
				res.chapter1Tamat = true
				res.chapterTerbuka = math.max(tonumber(res.chapterTerbuka) or 1, tonumber(dataProgres.chapterTerbuka) or 2)
				res.chapter1Jumlah = math.max(tonumber(res.chapter1Jumlah) or 0, tonumber(dataProgres.chapter1Jumlah) or 1)
				res.chapter1TamatPertama = res.chapter1TamatPertama or dataProgres.chapter1TamatPertama or os.time()
				res.chapter1TamatTerakhir = math.max(tonumber(res.chapter1TamatTerakhir) or 0, tonumber(dataProgres.chapter1TamatTerakhir) or os.time())
			end
			return res
		end)
	end)
	if not ok then
		warn("[KemenanganGelar] Gagal simpan Progres Chapter uid=" .. tostring(userId) .. ": " .. tostring(err))
	end
	return ok
end

local function muatProgresChapter(userId, menangFallback, progresOpsional)
	local res = buatProgresDefault()
	if type(userId) == "number" and userId > 0 then
		local ps = progresOpsional or ambilProgresStore()
		if ps then
			local ok, val = pcall(function()
				return ps:GetAsync("prog_" .. tostring(userId))
			end)
			if ok and type(val) == "table" then
				res.chapter1Tamat = (val.chapter1Tamat == true)
				res.chapter1Jumlah = math.max(0, math.floor(tonumber(val.chapter1Jumlah) or 0))
				res.chapter1TamatPertama = val.chapter1TamatPertama
				res.chapter1TamatTerakhir = val.chapter1TamatTerakhir
				res.chapterTerbuka = math.max(1, math.floor(tonumber(val.chapterTerbuka) or 1))
			end
		end
	end
	-- Kompatibilitas mundur: jika pemain sudah pernah menang Chapter 1 sebelumnya, otomatis buka Chapter 2
	if (tonumber(menangFallback) or 0) >= 1 and not res.chapter1Tamat then
		res.chapter1Tamat = true
		res.chapter1Jumlah = math.max(res.chapter1Jumlah, math.floor(menangFallback))
		res.chapterTerbuka = math.max(res.chapterTerbuka, 2)
	end
	return res
end

function KemenanganGelarService.sudahTamatChapter1(userId)
	local pr = cacheProgres[userId]
	return (pr ~= nil and pr.chapter1Tamat == true) or ((cacheMenang[userId] or 0) >= 1)
end

function KemenanganGelarService.ambilProgresChapter(userId)
	local pr = cacheProgres[userId] or buatProgresDefault()
	return table.clone(pr)
end
local cacheNamaUser = {}     -- [userId] = username
local cacheTop10 = {}        -- { { rank=1, userId=..., nama=..., menang=..., gelar=..., hex=... }, ... }
local sudahMulai = false

local function ambilNamaDariUid(uid)
	local p = Players:GetPlayerByUserId(uid)
	if p then
		cacheNamaUser[uid] = p.Name
		return p.Name
	end
	if cacheNamaUser[uid] then return cacheNamaUser[uid] end
	if uid > 0 then
		local ok, nama = pcall(function()
			return Players:GetNameFromUserIdAsync(uid)
		end)
		if ok and type(nama) == "string" and nama ~= "" then
			cacheNamaUser[uid] = nama
			return nama
		end
	end
	return "Pemain #" .. tostring(uid)
end

local function simpanOrderedTop10(userId, jumlah, orderedOpsional)
	if type(userId) ~= "number" or userId <= 0 then return end
	local ods = orderedOpsional or ambilOrderedStore()
	if not ods then return end
	pcall(function()
		ods:SetAsync(tostring(userId), math.max(0, math.floor(jumlah)))
	end)
end

function KemenanganGelarService.perbaruiTop10(kirimKeSemua, orderedOpsional)
	local gabungan = {} -- [uid] = menang
	local ods = orderedOpsional or ambilOrderedStore()
	if ods then
		local ok, pages = pcall(function()
			return ods:GetSortedAsync(false, 10)
		end)
		if ok and pages then
			local okPage, entries = pcall(function() return pages:GetCurrentPage() end)
			if okPage and type(entries) == "table" then
				for _, entry in ipairs(entries) do
					local uid = tonumber(entry.key)
					local val = math.max(0, math.floor(tonumber(entry.value) or 0))
					if uid and val > 0 then
						gabungan[uid] = val
					end
				end
			end
		end
	end

	-- Gabungkan pemain yang sedang online agar langsung terekap real-time (hanya yang sudah punya >= 1 kemenangan)
	if not orderedOpsional then
		for _, p in ipairs(Players:GetPlayers()) do
			local val = cacheMenang[p.UserId]
			if val ~= nil then
				if val > 0 then
					gabungan[p.UserId] = val
				else
					gabungan[p.UserId] = nil
				end
			end
		end
	end

	local list = {}
	for uid, val in pairs(gabungan) do
		local tier = KemenanganGelarService.tentukanGelar(val)
		table.insert(list, {
			userId = uid,
			nama = ambilNamaDariUid(uid),
			menang = val,
			gelar = tier.nama,
			hex = tier.hex,
		})
	end
	table.sort(list, function(a, b)
		if a.menang ~= b.menang then return a.menang > b.menang end
		return a.nama < b.nama
	end)

	local top10 = {}
	for i = 1, math.min(10, #list) do
		list[i].rank = i
		table.insert(top10, list[i])
	end
	cacheTop10 = top10

	if kirimKeSemua ~= false then
		remoteGelar:FireAllClients({
			jenis = "top10_kemenangan",
			daftar = cacheTop10,
		})
	end
	return cacheTop10
end

function KemenanganGelarService.tentukanGelar(jumlahMenang)
	local n = math.max(0, math.floor(tonumber(jumlahMenang) or 0))
	for _, g in ipairs(DAFTAR_GELAR) do
		if n >= g.min and n <= g.max then
			return g
		end
	end
	return DAFTAR_GELAR[1]
end

local function apakahDiLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return false end
	if pemain:GetAttribute("DalamRombongan") == true then return false end
	if pemain:GetAttribute("ModePantauAdmin") == true then return false end
	local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return true end
	local pos = hrp.Position
	if pos.X < 45 or pos.X > 148 or pos.Z < -118 or pos.Z > 42 then
		return false
	end
	return true
end

local function pasangAtauPerbaruiBadge(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	local kar = pemain.Character
	local head = kar and kar:FindFirstChild("Head")
	if not head then return end

	local lama = head:FindFirstChild("TagGelarKemenangan")
	if lama then lama:Destroy() end

	local menang = cacheMenang[pemain.UserId] or 0
	local tier = KemenanganGelarService.tentukanGelar(menang)
	pemain:SetAttribute("JumlahMenang", menang)
	pemain:SetAttribute("GelarKemenangan", tier.nama)

	local tampilLobi = apakahDiLobi(pemain)
	local adaBadgeDev = head:FindFirstChild("TagKepalaAdmin") ~= nil

	-- Gunakan ukuran skala dunia (stud) + tanpa kotak card agar tetap proporsional saat zoom out & tidak tenggelam ke kepala
	local bb = Instance.new("BillboardGui")
	bb.Name = "TagGelarKemenangan"
	bb.Adornee = head
	bb.Size = UDim2.fromScale(5.4, (tier.efek == "mahkota_emas") and 1.65 or 1.35)
	bb.StudsOffsetWorldSpace = Vector3.new(0, adaBadgeDev and 2.30 or 2.35, 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 72
	bb.Enabled = tampilLobi
	bb.Parent = head

	-- Wadah transparan penuh (tanpa card/kotak) agar teks & ornamen melayang bersih seperti badge DEVELOPER
	local kartu = Instance.new("Frame", bb)
	kartu.Name = "KartuGelar"
	kartu.Size = UDim2.fromScale(1, 1)
	kartu.Position = UDim2.fromScale(0, 0)
	kartu.BackgroundTransparency = 1
	kartu.BorderSizePixel = 0

	local yGelar = 0.04
	local hGelar = 0.54
	local yMenang = 0.60
	local hMenang = 0.36

	-- Mahkota kecil di atas teks khusus Raja KM 20 (51+)
	if tier.efek == "mahkota_emas" then
		yGelar = 0.24
		hGelar = 0.44
		yMenang = 0.69
		hMenang = 0.30
		local mahkota = Instance.new("TextLabel", kartu)
		mahkota.Name = "IkonMahkota"
		mahkota.AnchorPoint = Vector2.new(0.5, 0)
		mahkota.Position = UDim2.fromScale(0.5, 0.0)
		mahkota.Size = UDim2.fromScale(0.24, 0.26)
		mahkota.BackgroundTransparency = 1
		mahkota.Font = Enum.Font.GothamBold
		mahkota.Text = "👑"
		mahkota.TextScaled = true
		mahkota.TextColor3 = tier.warna
		mahkota.ZIndex = 5
	end

	-- Baris 1: Nama Gelar (melayang bersih dengan outline gelap tajam agar terbaca di segala cahaya)
	local teksGelar = (tier.efek == "bingkai_tiket") and ("🎫 " .. tier.nama) or tier.nama
	local lblGelar = Instance.new("TextLabel", kartu)
	lblGelar.Name = "NamaGelar"
	lblGelar.Size = UDim2.fromScale(0.92, hGelar)
	lblGelar.Position = UDim2.fromScale(0.04, yGelar)
	lblGelar.BackgroundTransparency = 1
	lblGelar.Font = Enum.Font.GothamBlack
	lblGelar.TextScaled = true
	lblGelar.Text = teksGelar
	lblGelar.TextColor3 = (tier.efek == "gradasi_kilau" or tier.efek == "mahkota_emas") and Color3.fromRGB(255, 255, 255) or tier.warna
	lblGelar.TextStrokeTransparency = 1
	lblGelar.ZIndex = 3

	local stGelar = Instance.new("UIStroke", lblGelar)
	stGelar.Color = Color3.fromRGB(6, 8, 14)
	stGelar.Thickness = 2.2
	stGelar.Transparency = 0.10

	-- Efek khusus per tingkat (tanpa kotak card)
	if tier.efek == "garis_bawah" then
		local garis = Instance.new("Frame", kartu)
		garis.Name = "GarisBawahPemula"
		garis.AnchorPoint = Vector2.new(0.5, 0)
		garis.Position = UDim2.fromScale(0.5, yGelar + hGelar - 0.02)
		garis.Size = UDim2.fromScale(0.42, 0.06)
		garis.BackgroundColor3 = tier.warna
		garis.BackgroundTransparency = 0.10
		garis.BorderSizePixel = 0
		Instance.new("UICorner", garis).CornerRadius = UDim.new(1, 0)
	elseif tier.efek == "bingkai_tiket" then
		local garisBiru = Instance.new("Frame", kartu)
		garisBiru.Name = "GarisBiruTetap"
		garisBiru.AnchorPoint = Vector2.new(0.5, 0)
		garisBiru.Position = UDim2.fromScale(0.5, yGelar + hGelar - 0.01)
		garisBiru.Size = UDim2.fromScale(0.56, 0.055)
		garisBiru.BackgroundColor3 = tier.warna
		garisBiru.BackgroundTransparency = 0.18
		garisBiru.BorderSizePixel = 0
		Instance.new("UICorner", garisBiru).CornerRadius = UDim.new(1, 0)
	elseif tier.efek == "gradasi_kilau" then
		local grad = Instance.new("UIGradient", lblGelar)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "ungu_biru")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#BC8CFF")),
			ColorSequenceKeypoint.new(0.42, Color3.fromHex("#8FA8FF")),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(246, 240, 255)),
			ColorSequenceKeypoint.new(0.58, Color3.fromHex("#75BAFF")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#BC8CFF")),
		})
	elseif tier.efek == "bingkai_tembaga" then
		for _, posX in ipairs({ 0.06, 0.94 }) do
			local aksen = Instance.new("Frame", kartu)
			aksen.Name = "AksenHangat_" .. tostring(posX)
			aksen.AnchorPoint = Vector2.new(0.5, 0.5)
			aksen.Position = UDim2.fromScale(posX, yGelar + hGelar * 0.5)
			aksen.Size = UDim2.fromScale(0.05, 0.16)
			aksen.Rotation = 45
			aksen.BackgroundColor3 = Color3.fromRGB(255, 220, 148)
			aksen.BorderSizePixel = 0
			aksen.ZIndex = 4
		end
	elseif tier.efek == "mahkota_emas" then
		local grad = Instance.new("UIGradient", lblGelar)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "emas")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#FFD76A")),
			ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 224, 118)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 252, 232)),
			ColorSequenceKeypoint.new(0.58, Color3.fromHex("#FFD76A")),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(238, 186, 62)),
		})
	end

	-- Baris 2: Jumlah Kemenangan (mis. "37 Menang")
	local lblMenang = Instance.new("TextLabel", kartu)
	lblMenang.Name = "JumlahMenang"
	lblMenang.Size = UDim2.fromScale(0.84, hMenang)
	lblMenang.Position = UDim2.fromScale(0.08, yMenang)
	lblMenang.BackgroundTransparency = 1
	lblMenang.Font = Enum.Font.GothamBold
	lblMenang.TextScaled = true
	lblMenang.Text = tostring(menang) .. " Menang"
	lblMenang.TextColor3 = Color3.fromRGB(224, 230, 240)
	lblMenang.TextStrokeTransparency = 1
	lblMenang.ZIndex = 3

	local stMenang = Instance.new("UIStroke", lblMenang)
	stMenang.Color = Color3.fromRGB(6, 8, 14)
	stMenang.Thickness = 1.6
	stMenang.Transparency = 0.18
end

function KemenanganGelarService.perbaruiVisibilitasBadge(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	local kar = pemain.Character
	local head = kar and kar:FindFirstChild("Head")
	local bb = head and head:FindFirstChild("TagGelarKemenangan")
	if bb and bb:IsA("BillboardGui") then
		bb.Enabled = apakahDiLobi(pemain)
	elseif head then
		pasangAtauPerbaruiBadge(pemain)
	end
end

function KemenanganGelarService.ambilMenang(userId)
	return cacheMenang[userId] or 0
end

local function simpanKeStore(userId, jumlah, storeOpsional)
	if type(userId) ~= "number" or userId <= 0 then return true end
	local ds = storeOpsional or ambilStore()
	if not ds then return false end
	local ok, err = pcall(function()
		ds:UpdateAsync("wins_" .. tostring(userId), function(lama)
			local valLama = math.max(0, math.floor(tonumber(lama) or 0))
			return math.max(valLama, jumlah)
		end)
	end)
	if not ok then
		warn("[KemenanganGelar] Gagal simpan DataStore uid=" .. tostring(userId) .. ": " .. tostring(err))
	end
	return ok
end

local function muatDariStore(userId, storeOpsional)
	if type(userId) ~= "number" or userId <= 0 then return 0 end
	local ds = storeOpsional or ambilStore()
	if not ds then return 0 end
	local ok, val = pcall(function()
		return ds:GetAsync("wins_" .. tostring(userId))
	end)
	if ok and type(val) == "number" then
		return math.max(0, math.floor(val))
	end
	return 0
end

-- Dipanggil oleh Bab9SampaiTamatService saat CHAPTER 1 END terpicu lewat alur resmi (BUKAN admin teleport / tes otomatis)
function KemenanganGelarService.beriKemenanganSesi(sesi, daftarPemain, opts)
	opts = opts or {}
	if not sesi or sesi.adalahSesiResmi ~= true then
		return {} -- Tolak jalur admin teleport / sesi non-resmi
	end
	if sesi.kemenanganSudahDiberikan then
		return {} -- Cegah penggandaan kemenangan untuk satu perjalanan
	end
	sesi.kemenanganSudahDiberikan = true
	sesi.pemenangSesi = sesi.pemenangSesi or {}

	local hasil = {}
	for _, p in ipairs(daftarPemain or {}) do
		local uid = p and p.UserId
		local aktif = p and (p.Parent == Players)
		local modeAdmin = p and (p:GetAttribute("ModePantauAdmin") == true)
		if uid and aktif and not modeAdmin and not sesi.pemenangSesi[uid] then
			sesi.pemenangSesi[uid] = true
			local lama = cacheMenang[uid] or 0
			local baru = lama + 1
			cacheMenang[uid] = baru

			local tierLama = KemenanganGelarService.tentukanGelar(lama)
			local tierBaru = KemenanganGelarService.tentukanGelar(baru)
			local naikGelar = (tierBaru.id > tierLama.id)

			p:SetAttribute("JumlahMenang", baru)
			p:SetAttribute("GelarKemenangan", tierBaru.nama)

			-- Rekam & simpan progres resmi tamat Chapter 1 (siap untuk membuka Chapter 2 di masa depan)
			local sekarang = os.time()
			local pr = cacheProgres[uid] or buatProgresDefault()
			pr.chapter1Tamat = true
			pr.chapter1Jumlah = (pr.chapter1Jumlah or 0) + 1
			pr.chapter1TamatPertama = pr.chapter1TamatPertama or sekarang
			pr.chapter1TamatTerakhir = sekarang
			pr.chapterTerbuka = math.max(pr.chapterTerbuka or 1, 2)
			cacheProgres[uid] = pr
			p:SetAttribute("TamatChapter1", true)
			p:SetAttribute("ChapterTerbuka", pr.chapterTerbuka)

			if naikGelar then
				pendingNaikGelar[uid] = {
					nama = tierBaru.nama,
					hex = tierBaru.hex,
					menang = baru,
				}
			end

			if not opts.lewatiDataStore then
				local function tulisSemua()
					simpanKeStore(uid, baru, opts.storeUji)
					simpanOrderedTop10(uid, baru, opts.orderedStoreUji)
					simpanProgresChapter(uid, pr, opts.progresStoreUji)
					KemenanganGelarService.perbaruiTop10(true, opts.orderedStoreUji)
				end
				if opts.sinkronDataStore then
					tulisSemua()
				else
					task.spawn(tulisSemua)
				end
			end

			hasil[uid] = {
				menangLama = lama,
				menangBaru = baru,
				gelarLama = tierLama.nama,
				gelarBaru = tierBaru.nama,
				naikGelar = naikGelar,
			}
		end
	end
	if next(hasil) ~= nil and not opts.sinkronDataStore then
		task.defer(function()
			KemenanganGelarService.perbaruiTop10(true, opts.orderedStoreUji)
		end)
	end
	return hasil
end

-- Dipanggil tepat saat pemain kembali ke lobi setelah CHAPTER 1 END
function KemenanganGelarService.selesaiKembaliLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	pasangAtauPerbaruiBadge(pemain)
	local notif = pendingNaikGelar[pemain.UserId]
	if notif then
		pendingNaikGelar[pemain.UserId] = nil
		if typeof(pemain) == "Instance" and pemain:IsA("Player") then
			remoteGelar:FireClient(pemain, {
				jenis = "gelar_baru",
				nama = notif.nama,
				hex = notif.hex,
				menang = notif.menang,
			})
		end
	end
end

local function hubungkanPemain(pemain)
	task.spawn(function()
		local menang = muatDariStore(pemain.UserId)
		local prog = muatProgresChapter(pemain.UserId, menang)
		if pemain.Parent ~= Players then return end
		cacheMenang[pemain.UserId] = math.max(cacheMenang[pemain.UserId] or 0, menang)
		cacheProgres[pemain.UserId] = prog
		pemain:SetAttribute("TamatChapter1", prog.chapter1Tamat)
		pemain:SetAttribute("ChapterTerbuka", prog.chapterTerbuka)
		pasangAtauPerbaruiBadge(pemain)
		KemenanganGelarService.perbaruiTop10(true)
	end)

	pemain.CharacterAdded:Connect(function()
		task.delay(0.35, function()
			if pemain.Parent == Players then
				pasangAtauPerbaruiBadge(pemain)
			end
		end)
	end)

	pemain:GetAttributeChangedSignal("DalamRombongan"):Connect(function()
		KemenanganGelarService.perbaruiVisibilitasBadge(pemain)
	end)
	pemain:GetAttributeChangedSignal("ModePantauAdmin"):Connect(function()
		KemenanganGelarService.perbaruiVisibilitasBadge(pemain)
	end)
end

function KemenanganGelarService.mulai()
	if sudahMulai then return end
	sudahMulai = true

	for _, p in ipairs(Players:GetPlayers()) do
		hubungkanPemain(p)
	end
	Players.PlayerAdded:Connect(hubungkanPemain)
	Players.PlayerRemoving:Connect(function(pemain)
		local uid = pemain.UserId
		local val = cacheMenang[uid]
		local pr = cacheProgres[uid]
		pendingNaikGelar[uid] = nil
		if val and val > 0 then
			simpanKeStore(uid, val)
			simpanOrderedTop10(uid, val)
		end
		if pr and pr.chapter1Tamat then
			simpanProgresChapter(uid, pr)
		end
		cacheMenang[uid] = nil
		cacheProgres[uid] = nil
	end)

	game:BindToClose(function()
		for _, p in ipairs(Players:GetPlayers()) do
			local val = cacheMenang[p.UserId]
			local pr = cacheProgres[p.UserId]
			if val and val > 0 then
				simpanKeStore(p.UserId, val)
				simpanOrderedTop10(p.UserId, val)
			end
			if pr and pr.chapter1Tamat then
				simpanProgresChapter(p.UserId, pr)
			end
		end
	end)

	-- Segarkan papan Top 10 dari backend OrderedDataStore setiap 45 detik
	local lastReqTop10 = {}
	remoteGelar.OnServerEvent:Connect(function(pemain, aksi)
		if not pemain or pemain.Parent ~= Players or aksi ~= "minta_top10" then return end
		local now = os.clock()
		if lastReqTop10[pemain.UserId] and (now - lastReqTop10[pemain.UserId]) < 1.0 then return end
		lastReqTop10[pemain.UserId] = now
		remoteGelar:FireClient(pemain, {
			jenis = "top10_kemenangan",
			daftar = cacheTop10,
		})
	end)

	task.spawn(function()
		while true do
			task.wait(0.4)
			for _, p in ipairs(Players:GetPlayers()) do
				KemenanganGelarService.perbaruiVisibilitasBadge(p)
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(45)
			KemenanganGelarService.perbaruiTop10(true)
		end
	end)
end

-- Khusus Developer (dipanggil dari AdminTeleportService setelah validasi adalahAdmin): ubah jumlah kemenangan sendiri bebas (naik/turun)
function KemenanganGelarService.aturMenangAdmin(pemain, jumlahBaru)
	if not pemain or pemain.Parent ~= Players then return false end
	local n = math.clamp(math.floor(tonumber(jumlahBaru) or 0), 0, 999999)
	local uid = pemain.UserId
	local lama = cacheMenang[uid] or 0
	local tierLama = KemenanganGelarService.tentukanGelar(lama)
	local tierBaru = KemenanganGelarService.tentukanGelar(n)

	cacheMenang[uid] = n
	pemain:SetAttribute("JumlahMenang", n)
	pemain:SetAttribute("GelarKemenangan", tierBaru.nama)
	pasangAtauPerbaruiBadge(pemain)

	-- Simpan langsung (SetAsync agar bisa turun juga bila developer menurunkan angka)
	task.spawn(function()
		if uid > 0 then
			local ds = ambilStore()
			if ds then
				pcall(function()
					ds:SetAsync("wins_" .. tostring(uid), n)
				end)
			end
			simpanOrderedTop10(uid, n)
		end
		KemenanganGelarService.perbaruiTop10(true)
	end)

	if tierBaru.id ~= tierLama.id and typeof(pemain) == "Instance" and pemain:IsA("Player") then
		remoteGelar:FireClient(pemain, {
			jenis = "gelar_baru",
			nama = tierBaru.nama,
			hex = tierBaru.hex,
			menang = n,
		})
	end
	return true
end

return KemenanganGelarService
