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
	{ id = 1, min = 0,  max = 0,          nama = "", warna = Color3.fromHex("#D5DCE6"), hex = "#D5DCE6", stroke = Color3.fromHex("#161B24"), brightness = 1.00, efek = "bersih" },
	{ id = 2, min = 1,  max = 5,          nama = "", warna = Color3.fromHex("#42F59B"), hex = "#42F59B", stroke = Color3.fromHex("#0A2618"), brightness = 1.55, efek = "kilau_hijau" },
	{ id = 3, min = 6,  max = 15,         nama = "", warna = Color3.fromHex("#3CE4FF"), hex = "#3CE4FF", stroke = Color3.fromHex("#081C36"), brightness = 1.85, efek = "kilau_biru" },
	{ id = 4, min = 16, max = 30,         nama = "", warna = Color3.fromHex("#D170FF"), hex = "#D170FF", stroke = Color3.fromHex("#1D0A33"), brightness = 2.10, efek = "kilau_plasma" },
	{ id = 5, min = 31, max = 50,         nama = "", warna = Color3.fromHex("#FF8C3B"), hex = "#FF8C3B", stroke = Color3.fromHex("#2E0E04"), brightness = 2.30, efek = "kilau_api" },
	{ id = 6, min = 51, max = math.huge,  nama = "", warna = Color3.fromHex("#FFE066"), hex = "#FFE066", stroke = Color3.fromHex("#261C04"), brightness = 2.55, efek = "mahkota_emas" },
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
	pemain:SetAttribute("GelarKemenangan", "")
	pemain:SetAttribute("WarnaKemenangan", tier.hex)

	local tampilLobi = apakahDiLobi(pemain)
	local adaBadgeDev = head:FindFirstChild("TagKepalaAdmin") ~= nil

	-- Tampilkan hanya jumlah kemenangan yang menyala (glowing via Brightness + gradasi kilau per tier) & tajam di mata
	local baseBright = tier.brightness or 1.0
	local bb = Instance.new("BillboardGui")
	bb.Name = "TagGelarKemenangan"
	bb.Adornee = head
	bb.Size = UDim2.fromScale(3.1, (tier.efek == "mahkota_emas") and 0.70 or 0.50)
	bb.StudsOffsetWorldSpace = Vector3.new(0, (tier.efek == "mahkota_emas") and 1.92 or 1.85, 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Brightness = baseBright
	bb.MaxDistance = 60
	bb.Enabled = tampilLobi
	bb:SetAttribute("BaseBrightness", baseBright)
	bb:SetAttribute("ModeKilau", tier.efek)
	bb.Parent = head

	-- Wadah transparan penuh (tanpa card/kotak) agar teks melayang bersih di atas kepala
	local kartu = Instance.new("Frame", bb)
	kartu.Name = "KartuGelar"
	kartu.Size = UDim2.fromScale(1, 1)
	kartu.Position = UDim2.fromScale(0, 0)
	kartu.BackgroundTransparency = 1
	kartu.BorderSizePixel = 0

	local yMenang = 0.08
	local hMenang = 0.84

	-- Mahkota kecil menyala di atas teks kemenangan khusus tingkat tertinggi (51+ Menang)
	if tier.efek == "mahkota_emas" then
		yMenang = 0.36
		hMenang = 0.60
		local mahkota = Instance.new("TextLabel", kartu)
		mahkota.Name = "IkonMahkota"
		mahkota.AnchorPoint = Vector2.new(0.5, 0)
		mahkota.Position = UDim2.fromScale(0.5, 0.0)
		mahkota.Size = UDim2.fromScale(0.22, 0.34)
		mahkota.BackgroundTransparency = 1
		mahkota.Font = Enum.Font.GothamMedium
		mahkota.Text = "👑"
		mahkota.TextScaled = true
		mahkota.TextColor3 = tier.warna
		mahkota.ZIndex = 5
	end

	local pakaiGradasi = (tier.efek ~= "bersih")

	-- Hanya Jumlah Kemenangan (mis. "12 Menang") dengan warna & cahaya menyala sesuai tingkat
	local lblMenang = Instance.new("TextLabel", kartu)
	lblMenang.Name = "JumlahMenang"
	lblMenang.Size = UDim2.fromScale(0.94, hMenang)
	lblMenang.Position = UDim2.fromScale(0.03, yMenang)
	lblMenang.BackgroundTransparency = 1
	lblMenang.Font = Enum.Font.GothamMedium
	lblMenang.TextScaled = true
	lblMenang.Text = tostring(menang) .. " Menang"
	lblMenang.TextColor3 = pakaiGradasi and Color3.fromRGB(255, 255, 255) or tier.warna
	lblMenang.TextStrokeTransparency = 1
	lblMenang.ZIndex = 3

	-- Garis tepi gelap tipis senada dengan warna tier agar tetap tajam & nyaman di mata saat menyala
	local stMenang = Instance.new("UIStroke", lblMenang)
	stMenang.Color = tier.stroke or Color3.fromRGB(16, 20, 26)
	stMenang.Thickness = 1.3
	stMenang.Transparency = 0.16

	-- Gradasi & kilau cahaya menyala yang semakin spektakuler tiap tingkat kemenangan
	if tier.efek == "kilau_hijau" then
		local grad = Instance.new("UIGradient", lblMenang)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "kilau_hijau")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#2EE88A")),
			ColorSequenceKeypoint.new(0.42, Color3.fromHex("#5CFFAE")),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(232, 255, 244)),
			ColorSequenceKeypoint.new(0.58, Color3.fromHex("#42F59B")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#25D67B")),
		})
	elseif tier.efek == "kilau_biru" then
		local grad = Instance.new("UIGradient", lblMenang)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "kilau_biru")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#2CC8FF")),
			ColorSequenceKeypoint.new(0.40, Color3.fromHex("#5CEBFF")),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(236, 252, 255)),
			ColorSequenceKeypoint.new(0.60, Color3.fromHex("#4D94FF")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#2CC8FF")),
		})
	elseif tier.efek == "kilau_plasma" then
		local grad = Instance.new("UIGradient", lblMenang)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "kilau_plasma")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#C862FF")),
			ColorSequenceKeypoint.new(0.38, Color3.fromHex("#F08CFF")),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 244, 255)),
			ColorSequenceKeypoint.new(0.62, Color3.fromHex("#64C0FF")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#C862FF")),
		})
	elseif tier.efek == "kilau_api" then
		local grad = Instance.new("UIGradient", lblMenang)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "kilau_api")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#FF5B36")),
			ColorSequenceKeypoint.new(0.38, Color3.fromHex("#FFA63D")),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 249, 205)),
			ColorSequenceKeypoint.new(0.62, Color3.fromHex("#FF8A2B")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#FF5B36")),
		})
	elseif tier.efek == "mahkota_emas" then
		local grad = Instance.new("UIGradient", lblMenang)
		grad.Name = "KilauTeksGelar"
		grad:SetAttribute("ModeKilau", "mahkota_emas")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromHex("#FFD859")),
			ColorSequenceKeypoint.new(0.25, Color3.fromHex("#FFF4B8")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#7CE8FF")),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.75, Color3.fromHex("#F28BFF")),
			ColorSequenceKeypoint.new(1.00, Color3.fromHex("#FFD859")),
		})
	end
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
-- Deduplikasi dilakukan PER-PEMAIN lewat sesi.pemenangSesi[uid], sehingga di mode mabar (DUO/TRIO/SQUAD)
-- setiap anggota yang menyelesaikan ending pribadinya mendapat tepat +1 kemenangan tanpa memblokir temannya!
function KemenanganGelarService.beriKemenanganSesi(sesi, daftarPemain, opts)
	opts = opts or {}
	if not sesi or sesi.adalahSesiResmi ~= true then
		print("[KemenanganGelar] Lewati tambah menang (sesi non-resmi / lompat bab admin)")
		return {} -- Tolak jalur admin teleport / sesi non-resmi
	end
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
			p:SetAttribute("GelarKemenangan", "")
			p:SetAttribute("WarnaKemenangan", tierBaru.hex)
			pasangAtauPerbaruiBadge(p)
			print(string.format("[KemenanganGelar] +1 Menang resmi untuk %s (%d -> %d, warna=%s)", p.Name, lama, baru, tierBaru.hex))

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
				hexBaru = tierBaru.hex,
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

-- Helper per-pemain: berikan tepat +1 kemenangan hanya kepada pemain yang baru menyelesaikan panggilan 0417 & ending
function KemenanganGelarService.beriKemenanganPemain(sesi, pemain, opts)
	if not sesi or not pemain then return nil end
	local hasil = KemenanganGelarService.beriKemenanganSesi(sesi, { pemain }, opts)
	return hasil[pemain.UserId]
end

-- Dipanggil tepat saat pemain kembali ke lobi setelah CHAPTER 1 END
function KemenanganGelarService.selesaiKembaliLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return end
	pasangAtauPerbaruiBadge(pemain)
	-- Refresh cadangan setelah LoadCharacter benar-benar selesai agar badge angka terbaru pasti muncul di lobi
	task.delay(0.45, function()
		if pemain and pemain.Parent == Players then
			pasangAtauPerbaruiBadge(pemain)
		end
	end)
	KemenanganGelarService.perbaruiTop10(true)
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
