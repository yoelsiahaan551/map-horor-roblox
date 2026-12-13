local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local folderRemotes = ReplicatedStorage:FindFirstChild("HorrorRemotes")
if not folderRemotes then
	folderRemotes = Instance.new("Folder")
	folderRemotes.Name = "HorrorRemotes"
	folderRemotes.Parent = ReplicatedStorage
end
local remoteStatus = folderRemotes:FindFirstChild("StatusKeberangkatan")
if not remoteStatus then
	remoteStatus = Instance.new("RemoteEvent")
	remoteStatus.Name = "StatusKeberangkatan"
	remoteStatus.Parent = folderRemotes
end
local remoteCerita = folderRemotes:FindFirstChild("AksiCeritaPos")
if not remoteCerita then
	remoteCerita = Instance.new("RemoteEvent")
	remoteCerita.Name = "AksiCeritaPos"
	remoteCerita.Parent = folderRemotes
end

local sesiPerPemain = {} -- [Player] = session table

local function buatToolKertasKode()
	local tool = Instance.new("Tool")
	tool.Name = "KertasKode"
	tool.ToolTip = "Kertas Kode Darurat — Klik untuk membaca"
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(0, -0.04, -0.10) * CFrame.Angles(math.rad(-15), math.rad(12), 0)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.75, 0.52, 0.04)
	handle.Color = Color3.fromRGB(246, 238, 212)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui", handle)
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 100
		local bg = Instance.new("Frame", sg)
		bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(246, 238, 212); bg.BorderSizePixel = 0
		local t = Instance.new("TextLabel", bg)
		t.Size = UDim2.fromScale(0.92, 0.88); t.Position = UDim2.fromScale(0.04, 0.06)
		t.BackgroundTransparency = 1; t.Font = Enum.Font.Code; t.TextWrapped = true
		t.Text = "SAMBUNGAN DARURAT\nPEMATANG SIANTAR\n0417"
		t.TextColor3 = Color3.fromRGB(30, 26, 22); t.TextScaled = true
	end

	return tool
end

local PosKM20StoryService = {}
PosKM20StoryService.buatToolKertasKode = buatToolKertasKode
local sesiPerPaket = setmetatable({}, { __mode = "k" })

-- Daftar putih resmi seluruh Tool misi Chapter 1 yang dibersihkan saat kembali ke lobi
local TOOL_MISI_CHAPTER1 = {
	Senter = true,
	KertasKode = true,
	KunciMenara = true,
	Jimat = true,
	KunciRuangBawah = true,
	KunciGudang = true,
	PengaitPerawatan = true,
	KunciPompa = true,
	RodaKatup = true,
	KunciArsip = true,
	DenahLabirin = true,
	ModulRelai = true,
}
PosKM20StoryService.TOOL_MISI_CHAPTER1 = TOOL_MISI_CHAPTER1

local sedangKembaliLobi = {} -- [userId] = true
local stashKembaliLobi = {}  -- [userId] = Folder

local function pastikanFolderStashLobi()
	local root = ServerStorage:FindFirstChild("_StashToolKembaliLobi")
	if not root then
		root = Instance.new("Folder")
		root.Name = "_StashToolKembaliLobi"
		root.Parent = ServerStorage
	end
	return root
end

local function bersihkanStashUser(uid)
	local f = stashKembaliLobi[uid]
	stashKembaliLobi[uid] = nil
	if f and f.Parent then
		f:Destroy()
	end
end

-- Aturan terpadu untuk respawn_kembali_lobi, mati_kembali_lobi, dan ending_kembali_lobi:
-- 1) Hapus HANYA Tool misi Chapter 1.
-- 2) Amankan seluruh Tool di luar misi (termasuk yang sedang dipegang + seluruh atributnya) sebelum LoadCharacter().
-- 3) Cegah eksekusi ganda saat pemain klik kembali ke lobi dua kali berdekatan.
function PosKM20StoryService.kunciDanBersihkanInventarisKembaliLobi(pemain)
	if not pemain or pemain.Parent ~= Players then return false end
	local uid = pemain.UserId
	if sedangKembaliLobi[uid] then
		return false
	end
	sedangKembaliLobi[uid] = true

	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function() hum:UnequipTools() end)
	end

	local rootStash = pastikanFolderStashLobi()
	local stashPlr = stashKembaliLobi[uid]
	if not (stashPlr and stashPlr.Parent) then
		stashPlr = Instance.new("Folder")
		stashPlr.Name = "U_" .. tostring(uid)
		stashPlr.Parent = rootStash
		stashKembaliLobi[uid] = stashPlr
	end

	local sudahStashPisau = (stashPlr:FindFirstChild("PisauPanjang") ~= nil)
	for _, wadah in ipairs({ pemain:FindFirstChildOfClass("Backpack"), pemain.Character }) do
		if wadah then
			for _, t in ipairs(wadah:GetChildren()) do
				if t:IsA("Tool") then
					if TOOL_MISI_CHAPTER1[t.Name] then
						t:Destroy()
					elseif t.Name == "PisauPanjang" then
						if sudahStashPisau then
							t:Destroy()
						else
							sudahStashPisau = true
							t.Parent = stashPlr
						end
					else
						t.Parent = stashPlr
					end
				end
			end
		end
	end
	return true
end

-- Kembalikan Tool non-misi ke Backpack baru segera setelah LoadCharacter() selesai, tanpa menduplikasi PisauPanjang
function PosKM20StoryService.pulihkanInventarisKembaliLobi(pemain)
	if not pemain then return end
	local uid = pemain.UserId
	if pemain.Parent ~= Players then
		bersihkanStashUser(uid)
		sedangKembaliLobi[uid] = nil
		return
	end

	local bp = pemain:FindFirstChildOfClass("Backpack") or pemain:WaitForChild("Backpack", 4)
	local kar = pemain.Character
	local stashPlr = stashKembaliLobi[uid]
	stashKembaliLobi[uid] = nil

	if bp and stashPlr and stashPlr.Parent then
		for _, t in ipairs(stashPlr:GetChildren()) do
			if t:IsA("Tool") then
				if t.Name == "PisauPanjang" then
					local existing = bp:FindFirstChild("PisauPanjang") or (kar and kar:FindFirstChild("PisauPanjang"))
					if existing and existing ~= t then
						for attrK, attrV in pairs(t:GetAttributes()) do
							existing:SetAttribute(attrK, attrV)
						end
						t:Destroy()
					else
						t.Parent = bp
					end
				else
					t.Parent = bp
				end
			end
		end
		stashPlr:Destroy()
	elseif stashPlr and stashPlr.Parent then
		stashPlr:Destroy()
	end

	-- Pengaman dedup PisauPanjang setelah delay CharacterAdded AdminTeleportService (0.2s)
	task.delay(0.35, function()
		if pemain.Parent ~= Players then return end
		local bpNow = pemain:FindFirstChildOfClass("Backpack")
		local karNow = pemain.Character
		local pisauList = {}
		for _, wadah in ipairs({ karNow, bpNow }) do
			if wadah then
				for _, ch in ipairs(wadah:GetChildren()) do
					if ch:IsA("Tool") and ch.Name == "PisauPanjang" then
						table.insert(pisauList, ch)
					end
				end
			end
		end
		for i = 2, #pisauList do
			pisauList[i]:Destroy()
		end
	end)

	task.delay(0.65, function()
		sedangKembaliLobi[uid] = nil
	end)
end

function PosKM20StoryService.ambilSesiDariPaket(klon)
	if not klon then return nil end
	return sesiPerPaket[klon]
end

function PosKM20StoryService.dalamSesiSama(p1, p2)
	if not p1 or not p2 then return false end
	local s1 = sesiPerPemain[p1]
	return s1 ~= nil and s1 == sesiPerPemain[p2]
end

function PosKM20StoryService.tandaiAmbilSenterUntukPemain(pemain)
	if not pemain then return end
	local sesi = sesiPerPemain[pemain]
	if sesi and sesi.tandaiAmbilSenter then
		sesi.tandaiAmbilSenter(pemain)
	end
end

function PosKM20StoryService.keluarkanPemainDariSesi(pemain)
	if not pemain then return end
	local sesi = sesiPerPemain[pemain]
	sesiPerPemain[pemain] = nil
	if not sesi then return end
	if type(sesi.daftarPemain) == "table" then
		for i = #sesi.daftarPemain, 1, -1 do
			if sesi.daftarPemain[i] == pemain then
				table.remove(sesi.daftarPemain, i)
			end
		end
	end
	if sesi.siapTidur then
		sesi.siapTidur[pemain.UserId] = nil
	end
	if sesi.siapTidurAwal then
		sesi.siapTidurAwal[pemain.UserId] = nil
	end
	if sesi.siapTidurKedua then
		sesi.siapTidurKedua[pemain.UserId] = nil
	end
	if sesi.sedangCekLemariPemain then
		sesi.sedangCekLemariPemain[pemain.UserId] = nil
	end
	if sesi.selimutDiambilPemain then
		sesi.selimutDiambilPemain[pemain.UserId] = nil
	end
	if sesi.teleponDipakaiSet then
		sesi.teleponDipakaiSet[pemain.UserId] = nil
	end
	if sesi.sedangPanggilPemain then
		sesi.sedangPanggilPemain[pemain.UserId] = nil
	end
	if sesi.lepasTeleponJika then
		pcall(sesi.lepasTeleponJika, pemain)
	end
	if sesi.saatPemainKeluarBab9 then
		pcall(sesi.saatPemainKeluarBab9, pemain)
	end
	if sesi.saatPemainKeluarTahap1 then
		pcall(sesi.saatPemainKeluarTahap1, pemain)
	end
	if not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai and sesi.cekSemuaSiapTidurAwal then
		task.defer(sesi.cekSemuaSiapTidurAwal)
	end
	if sesi.jumpscareJendelaSelesai and not sesi.tidurMulai and sesi.cekSemuaSiapTidurKedua then
		task.defer(sesi.cekSemuaSiapTidurKedua)
	end
	if sesi.cekHapusSesiKosong then
		task.defer(sesi.cekHapusSesiKosong)
	end
end

function PosKM20StoryService.gabungkanPemainKeSesi(klon, pemainAtauDaftar)
	local sesi = klon and sesiPerPaket[klon]
	if not sesi then return nil end
	local daftar = (typeof(pemainAtauDaftar) == "Instance") and { pemainAtauDaftar } or (type(pemainAtauDaftar) == "table" and pemainAtauDaftar or {})
	for _, p in ipairs(daftar) do
		if typeof(p) == "Instance" and p:IsA("Player") and p.Parent == Players then
			if not table.find(sesi.daftarPemain, p) then
				table.insert(sesi.daftarPemain, p)
			end
			sesiPerPemain[p] = sesi
		end
	end
	if sesi.sinkronkanPromptKunciMenara then
		sesi.sinkronkanPromptKunciMenara()
	end
	return sesi
end

function PosKM20StoryService.siapkanBabPos(klon, gerbong, hutanAwal, daftarPemain, kirimKeDaftar, adalahSesiResmi)
	print("[PosKM20] siapkanBabPos() CALLED - klon=", klon, "gerbong=", gerbong, "hutanAwal=", hutanAwal, "#daftarPemain=", #daftarPemain)
	if klon and sesiPerPaket[klon] then
		print("[PosKM20] Session sudah ada, return early dengan gabungkanPemainKeSesi()")
		return PosKM20StoryService.gabungkanPemainKeSesi(klon, daftarPemain)
	end
	print("[PosKM20] Waiting for RakSenter & PosPenjaga...")
	local rak = gerbong and gerbong:WaitForChild("RakSenter", 5)
	local pos = hutanAwal and hutanAwal:WaitForChild("PosPenjaga", 5)
	if not rak or not pos then 
		warn("[PosKM20] Setup gagal - RakSenter=", rak, "PosPenjaga=", pos)
		return 
	end
	print("[PosKM20] RakSenter & PosPenjaga OK, creating session...")

	local sesi = {
		adalahSesiResmi = (adalahSesiResmi == true),
		klon = klon,
		gerbong = gerbong,
		hutanAwal = hutanAwal,
		pos = pos,
		daftarPemain = daftarPemain,
		teleponSelesai = false,
		teleponDipakaiOleh = nil,
		sedangPanggil = false,
		basaBasiSelesai = false,
		sudahLewatLampuAwal = false,
		selimutDiambil = false,
		sedangCekLemari = false,
		pintuTerkunci = false,
		tidurMulai = false,
		bangunSelesai = false,
		gerbongHilangDisadari = false,
		biskuitDiperiksa = false,
		penampakanSelesai = false,
		putaranSelesai = false,
		jalurServisDitemukan = false,
		rumahSinyalTercapai = false,
		siapTidur = {}, -- [UserId] = true (penanda baring saat ketindihan mulai)
		siapTidurAwal = {}, -- [UserId] = true (tidur ke-1 di dipan setelah catatan & telepon 0417 pribadi)
		siapTidurKedua = {}, -- [UserId] = true (tidur ke-2 di dipan setelah ambil selimut pribadi, hitungan baru 0/N)
		selimutDiambilPemain = {}, -- [UserId] = true
		sedangCekLemariPemain = {}, -- [UserId] = true
		pintuLemariTerbuka = false,
		sudahTurunGerbong = {}, -- [UserId] = true
		sudahLewatLampuPemain = {}, -- [UserId] = true
		masukPosPemain = {}, -- [UserId] = true
		catatanDibacaPemain = {}, -- [UserId] = true
		teleponDipakaiSet = {}, -- [UserId] = true
		sedangPanggilPemain = {}, -- [UserId] = true
		teleponSelesaiPemain = {}, -- [UserId] = true
		siapBasaBasiPemain = {}, -- [UserId] = true
		diLuarSaatTidur = {}, -- [UserId] = true
		punyaSenter = {}, -- [UserId] = true
		punyaKertas = {}, -- [UserId] = true
		punyaKertasRombongan = false,
		sedangCutsceneLampuTurun = false,
		sedangCutsceneMasukPos = false,
	}

	for _, p in ipairs(daftarPemain) do
		if p and p.Parent == Players then
			p:SetAttribute("PunyaKertasKode", false)
			p:SetAttribute("PunyaKertasKodeRombongan", false)
			p:SetAttribute("PunyaSenter", false)
			sesiPerPemain[p] = sesi
		end
	end
	if klon then
		sesiPerPaket[klon] = sesi
		klon.Destroying:Connect(function()
			if sesiPerPaket[klon] == sesi then
				sesiPerPaket[klon] = nil
			end
		end)
	end

	local function daftarAktif()
		local res = {}
		for _, p in ipairs(daftarPemain) do
			if p and p.Parent == Players and sesiPerPemain[p] == sesi and p:GetAttribute("ModePantauAdmin") ~= true then
				table.insert(res, p)
			end
		end
		return res
	end

	sesi.cekHapusSesiKosong = function()
		if sesi.adalahSesiResmi ~= true or sesi._jadwalHapusKosong then return end
		if #daftarAktif() > 0 then return end
		sesi._jadwalHapusKosong = true
		task.delay(6.0, function()
			sesi._jadwalHapusKosong = false
			if not (klon and klon.Parent) then return end
			if #daftarAktif() > 0 then return end
			for _, p in ipairs(sesi.daftarPemain or {}) do
				if p and p.Parent == Players and sesiPerPemain[p] == sesi then
					return
				end
			end
			if sesi.matikanBeguAula then pcall(sesi.matikanBeguAula) end
			if sesi.matikanBeguLabirin then pcall(sesi.matikanBeguLabirin, false) end
			if sesi.hentikanKejarPelarian then pcall(sesi.hentikanKejarPelarian, false) end
			local pusatCleanup = (gerbong and gerbong:GetPivot().Position.X) or (klon:GetPivot().Position.X)
			if type(pusatCleanup) == "number" and pusatCleanup >= 2000 and workspace.Terrain then
				local okHT, HTSvc = pcall(function()
					return require(ServerScriptService:WaitForChild("HutanTerrainService"))
				end)
				if okHT and HTSvc and HTSvc.bersihkanTerrainHutan then
					HTSvc.bersihkanTerrainHutan(workspace.Terrain, math.floor(pusatCleanup / 3000 + 0.5) * 3000)
				end
			end
			if klon and klon.Parent then
				klon:Destroy()
			end
		end)
	end

	local function kirimObjektifSemua(teks)
		if type(teks) == "string" and teks ~= "" then
			sesi.objektifTimTerakhir = teks
		end
		for _, p in ipairs(daftarAktif()) do
			remoteStatus:FireClient(p, { jenis = "fase", nama = "perbarui_objektif", tujuan = teks, objektifUtama = true })
		end
	end

	local function kirimMonologSemua(teks)
		kirimKeDaftar(daftarAktif(), { jenis = "pengumuman", teks = teks, gaya = "normal" })
	end

	local function kirimObjektifPemain(pemain, teks, objektifUtama)
		if not pemain or pemain.Parent ~= Players then return end
		remoteStatus:FireClient(pemain, {
			jenis = "fase",
			nama = "perbarui_objektif",
			tujuan = teks,
			objektifUtama = (objektifUtama ~= false),
		})
	end

	local function kirimMonologPemain(pemain, teks)
		if not pemain or pemain.Parent ~= Players then return end
		remoteStatus:FireClient(pemain, {
			jenis = "pengumuman",
			teks = teks,
			gaya = "normal",
		})
	end

	local lantaiPosRef = pos:FindFirstChild("Lantai")
	local function apakahDiDalamPos(pemain)
		if not pemain or pemain.Parent ~= Players then return false end
		local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		if lantaiPosRef and lantaiPosRef:IsA("BasePart") then
			local rel = lantaiPosRef.CFrame:PointToObjectSpace(hrp.Position)
			return rel.X >= -7.95 and rel.X <= 8.15 and math.abs(rel.Z) <= 11.15 and rel.Y >= -1.0 and rel.Y <= 11.0
		end
		local posRef = pos:GetPivot().Position
		return (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(posRef.X, 0, posRef.Z)).Magnitude <= 10.5
	end

	local function ambilTitikDalamPos(lantaiRef)
		local ref = (lantaiRef and lantaiRef:IsA("BasePart")) and lantaiRef or lantaiPosRef
		local base = (ref and ref:IsA("BasePart")) and ref.Position or pos:GetPivot().Position
		local slots = {
			base + Vector3.new(-3.8, 3.2, -3.8),
			base + Vector3.new(-3.8, 3.2,  0.0),
			base + Vector3.new(-3.8, 3.2,  3.8),
			base + Vector3.new(-1.0, 3.2, -5.6),
			base + Vector3.new(-1.0, 3.2,  2.8),
			base + Vector3.new(-1.0, 3.2, -2.6),
		}
		return base, slots
	end

	local function kunciKontrolRombongan(kunci, kecepatanWalk, anchorRoot)
		for _, p in ipairs(daftarAktif()) do
			local kar = p.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if hum then
				if kunci then
					hum:UnequipTools()
					hum.Sit = false
					hum.WalkSpeed = 0
					hum.JumpPower = 0
					hum.JumpHeight = 0
				else
					hum.PlatformStand = false
					hum.WalkSpeed = kecepatanWalk or 16
					hum.JumpPower = 50
					hum.JumpHeight = 7.2
				end
			end
			if hrp then
				if anchorRoot ~= nil then
					hrp.Anchored = anchorRoot
				elseif not kunci then
					hrp.Anchored = false
				end
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end

	local function transisiGelapRombongan(aksi, tutupModal)
		local arg = {
			durasiMasuk = 0.16,
			durasiTahan = 0.24,
			durasiKeluar = 0.26,
			tungguSelesai = (aksi == "tahan"),
			tutupModal = (tutupModal ~= false),
		}
		if aksi == "buka" then
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "transisi_gelap_buka", { durasiKeluar = 0.26 })
			end
		else
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "transisi_gelap_singkat", arg)
			end
		end
	end

	local function cariPosisiBerdiriAman(posKandidat, raycastTanah, tinggiBawaan)
		local refY = tinggiBawaan or posKandidat.Y
		if not raycastTanah then
			return Vector3.new(posKandidat.X, refY, posKandidat.Z)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local abaikan = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr.Character then
				table.insert(abaikan, plr.Character)
			end
		end
		local veg = hutanAwal and hutanAwal:FindFirstChild("VegetasiTepi")
		if veg then table.insert(abaikan, veg) end
		local bMenara = hutanAwal and hutanAwal:FindFirstChild("BatasAksesMenara")
		if bMenara then table.insert(abaikan, bMenara) end
		local bPos = hutanAwal and hutanAwal:FindFirstChild("BatasPosSebelumLampu")
		if bPos then table.insert(abaikan, bPos) end
		params.FilterDescendantsInstances = abaikan
		local asal = Vector3.new(posKandidat.X, refY + 6.5, posKandidat.Z)
		local hasil = workspace:Raycast(asal, Vector3.new(0, -28, 0), params)
		if hasil and hasil.Instance then
			local yHasil = hasil.Position.Y + 3.15
			if math.abs(yHasil - refY) <= 5.5 then
				return Vector3.new(posKandidat.X, yHasil, posKandidat.Z)
			end
		end
		return Vector3.new(posKandidat.X, refY, posKandidat.Z)
	end

	local function kumpulkanRombonganDekat(titikAcuan, opsi)
		opsi = opsi or {}
		local aktif = daftarAktif()
		if #aktif == 0 then return {} end

		local radiusAman = opsi.radiusAman or 18.0
		local jarakMinimal = opsi.jarakMinimal or 2.8
		local sudahAmanFn = opsi.sudahAmanFn
		local pandangTarget = opsi.pandangTarget
		local raycastTanah = (opsi.raycastTanah ~= false)
		local tetapTerkunci = (opsi.tetapTerkunci == true)

		local daftarKandidat = {}
		if type(opsi.daftarKandidat) == "table" and #opsi.daftarKandidat > 0 then
			for _, pt in ipairs(opsi.daftarKandidat) do
				table.insert(daftarKandidat, pt)
			end
		else
			local ringOffsets = opsi.offsets or {
				Vector3.new(-3.2, 0,  0.0),
				Vector3.new( 3.2, 0,  0.0),
				Vector3.new( 0.0, 0,  3.2),
				Vector3.new( 0.0, 0, -3.2),
				Vector3.new(-3.2, 0,  3.2),
				Vector3.new( 3.2, 0,  3.2),
				Vector3.new(-3.2, 0, -3.2),
				Vector3.new( 3.2, 0, -3.2),
			}
			for _, off in ipairs(ringOffsets) do
				table.insert(daftarKandidat, titikAcuan + off)
			end
		end

		local posisiTerpakai = {}
		local perluDipindah = {}
		for _, p in ipairs(aktif) do
			local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				local sudahDekat
				if sudahAmanFn then
					sudahDekat = sudahAmanFn(p, hrp)
				else
					sudahDekat = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(titikAcuan.X, 0, titikAcuan.Z)).Magnitude <= radiusAman
						and math.abs(hrp.Position.Y - titikAcuan.Y) <= 18
				end
				if sudahDekat then
					table.insert(posisiTerpakai, hrp.Position)
				else
					table.insert(perluDipindah, p)
				end
			end
		end

		local hasilDipindah = {}
		for _, p in ipairs(perluDipindah) do
			local kar = p.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if hrp then
				local pilihan = daftarKandidat[1] or titikAcuan
				local minTerbaik = -1
				for _, candRaw in ipairs(daftarKandidat) do
					local cand = cariPosisiBerdiriAman(candRaw, raycastTanah, candRaw.Y)
					local minD = 1e9
					for _, tPos in ipairs(posisiTerpakai) do
						local d = (Vector3.new(cand.X, 0, cand.Z) - Vector3.new(tPos.X, 0, tPos.Z)).Magnitude
						if d < minD then minD = d end
					end
					if minD >= jarakMinimal then
						pilihan = cand
						minTerbaik = minD
						break
					end
					if minD > minTerbaik then
						minTerbaik = minD
						pilihan = cand
					end
				end
				table.insert(posisiTerpakai, pilihan)
				pcall(function() p:RequestStreamAroundAsync(pilihan, 2) end)
				if hum then
					hum.Sit = false
					hum.PlatformStand = false
					if tetapTerkunci then
						hum:UnequipTools()
						hum.WalkSpeed = 0
						hum.JumpPower = 0
						hum.JumpHeight = 0
					end
				end
				hrp.Anchored = false
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				local lihatKe = pandangTarget or Vector3.new(titikAcuan.X, pilihan.Y, titikAcuan.Z)
				local arahLook = Vector3.new(lihatKe.X, pilihan.Y, lihatKe.Z)
				if (arahLook - pilihan).Magnitude > 0.05 then
					hrp.CFrame = CFrame.lookAt(pilihan, arahLook)
				else
					hrp.CFrame = CFrame.new(pilihan)
				end
				table.insert(hasilDipindah, p)
			end
		end
		return hasilDipindah
	end

	sesi.kunciKontrolRombongan = kunciKontrolRombongan
	sesi.transisiGelapRombongan = transisiGelapRombongan
	sesi.kumpulkanRombonganDekat = kumpulkanRombonganDekat

	local function cekKeduaItem(pemain)
		if not pemain or pemain.Parent ~= Players then
			return
		end
		local uid = pemain.UserId
		-- Jika fase bersama (jumpscare / setelahnya) sudah berjalan, sinkronkan ke objektif tim terkini
		if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
			if sesi.punyaSenter[uid] and sesi.punyaKertasRombongan and type(sesi.objektifTimTerakhir) == "string" and sesi.objektifTimTerakhir ~= "" then
				kirimObjektifPemain(pemain, sesi.objektifTimTerakhir, true)
			end
			return
		end
		-- Jangan menimpa pemain yang sudah masuk tahap lebih lanjut secara pribadi
		if sesi.siapTidurAwal[uid] or sesi.siapBasaBasiPemain[uid] or sesi.sedangPanggilPemain[uid] or sesi.teleponSelesaiPemain[uid] then
			return
		end
		if sesi.catatanDibacaPemain[uid] then
			kirimObjektifPemain(pemain, "Hubungi Stasiun Pematang Siantar lewat telepon.", true)
			return
		end
		if sesi.masukPosPemain[uid] then
			kirimObjektifPemain(pemain, "Baca catatan di meja.", true)
			return
		end
		if sesi.sudahLewatLampuPemain[uid] then
			kirimObjektifPemain(pemain, "Cek Pos KM 20.", true)
			return
		end
		if sesi.punyaSenter[uid] and sesi.punyaKertasRombongan then
			local tujuanLanjut = sesi.sudahTurunGerbong[uid]
				and "Ikuti cahaya lampu di kejauhan."
				or "Turun dari gerbong dan ikuti cahaya."
			kirimObjektifPemain(pemain, tujuanLanjut, true)
		elseif sesi.punyaKertasRombongan and not sesi.punyaSenter[uid] then
			remoteStatus:FireClient(pemain, {
				jenis = "fase",
				nama = "perbarui_objektif",
				tujuan = "Ambil senter di rak darurat.",
				arahkanSenter = true,
				gerbong = gerbong,
			})
		elseif sesi.punyaSenter[uid] and not sesi.punyaKertasRombongan then
			kirimMonologPemain(pemain, "Masih ada secarik kertas di rak darurat.")
			remoteStatus:FireClient(pemain, {
				jenis = "fase",
				nama = "perbarui_objektif",
				tujuan = "Ambil kertas kode di rak darurat.",
				arahkanKertasKode = true,
				gerbong = gerbong,
			})
		end
	end

	-- GERBANG ANTI-LOMPAT MISI: penghalang fisik pintu gerbong sampai kertas kode & senter diambil sesuai objektif!
	local pintuDepanG = gerbong:FindFirstChild("DindingDepan_Kiri")
	local pintuZG = pintuDepanG and pintuDepanG.Position.Z or -16.85
	local cfBBoxG = gerbong:GetBoundingBox()
	local penghalangGerbong = Instance.new("Part")
	penghalangGerbong.Name = "PenghalangKeluarGerbong"
	penghalangGerbong.Anchored = true
	penghalangGerbong.CanCollide = true
	penghalangGerbong.CanQuery = false
	penghalangGerbong.CastShadow = false
	penghalangGerbong.Transparency = 1
	penghalangGerbong.Size = Vector3.new(12.5, 13.0, 1.2)
	penghalangGerbong.Position = Vector3.new(cfBBoxG.Position.X, cfBBoxG.Position.Y, pintuZG - 0.55)
	penghalangGerbong.Parent = gerbong

	-- BUG-04: pintu kaca depan gerbong sebelumnya CanCollide=true menutup SELURUH celah (X -1.795..1.795)
	-- sehingga pemain tertahan di dinding depan tanpa petunjuk. Jadikan pintu kaca geser yang benar-benar
	-- terbuka (bergeser ke samping di balik dinding depan kiri) begitu kertas kode + senter sudah didapat.
	local kacaDepanG = gerbong:FindFirstChild("DindingDepan_KacaPintu")
	local kacaDepanGCFTutup = (kacaDepanG and kacaDepanG:IsA("BasePart")) and kacaDepanG.CFrame or nil
	local kacaDepanGTerbuka = false
	local function aturPintuKacaDepanGerbong(terbuka)
		if not (kacaDepanG and kacaDepanG:IsA("BasePart") and kacaDepanGCFTutup) then return end
		if terbuka == kacaDepanGTerbuka then return end
		kacaDepanGTerbuka = terbuka
		kacaDepanG.CanCollide = not terbuka
		local cfTarget = terbuka and (kacaDepanGCFTutup - Vector3.new(3.62, 0, 0)) or kacaDepanGCFTutup
		TweenService:Create(kacaDepanG, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = cfTarget }):Play()
	end

	local cooldownGerbang = {}
	penghalangGerbong.Touched:Connect(function(hit)
		if not penghalangGerbong.CanCollide then return end
		local kar = hit and hit.Parent
		local p = kar and Players:GetPlayerFromCharacter(kar)
		if not p or sesiPerPemain[p] ~= sesi then return end
		local now = os.clock()
		if not cooldownGerbang[p.UserId] or (now - cooldownGerbang[p.UserId]) > 3.0 then
			cooldownGerbang[p.UserId] = now
			remoteStatus:FireClient(p, {
				jenis = "pengumuman",
				teks = (not sesi.punyaKertasRombongan)
					and "Di luar gelap sekali… ambil kertas kode di rak darurat dulu."
					or "Di luar gelap sekali… ambil senter di rak darurat dulu.",
				gaya = "normal",
			})
		end
	end)

	task.spawn(function()
		while klon and klon.Parent and penghalangGerbong.Parent and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai do
			local aktif = daftarAktif()
			if #aktif > 0 then
				local adaSiapTurun = false
				if sesi.punyaKertasRombongan == true then
					for _, p in ipairs(aktif) do
						if sesi.punyaSenter[p.UserId] == true then
							adaSiapTurun = true
							break
						end
					end
				end
				penghalangGerbong.CanCollide = not adaSiapTurun
				aturPintuKacaDepanGerbong(adaSiapTurun)
			end
			task.wait(0.2)
		end
		if penghalangGerbong and penghalangGerbong.Parent then
			penghalangGerbong.CanCollide = false
		end
		aturPintuKacaDepanGerbong(true)
	end)

	-- Pantau tiap anggota saat turun melewati pintu gerbong (TANPA zoom cutscene lampu) -> ubah objektif pribadinya ke "Ikuti cahaya lampu di kejauhan."
	task.spawn(function()
		local pintuDepan = gerbong:FindFirstChild("DindingDepan_Kiri")
		local pintuZ = pintuDepan and pintuDepan.Position.Z or -16.85
		while klon and klon.Parent and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai do
			local aktif = daftarAktif()
			if #aktif == 0 then return end
			for _, p in ipairs(aktif) do
				local uid = p.UserId
				if not sesi.sudahTurunGerbong[uid] and sesi.punyaKertasRombongan and sesi.punyaSenter[uid] then
					local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if hrp and hrp.Position.Z < (pintuZ - 3.6) and hrp.Position.Y < 1.2 then
						sesi.sudahTurunGerbong[uid] = true
						if not sesi.sudahLewatLampuPemain[uid] and not sesi.masukPosPemain[uid] and not sesi.catatanDibacaPemain[uid] and not sesi.teleponSelesaiPemain[uid] and not sesi.siapTidurAwal[uid] then
							kirimObjektifPemain(p, "Ikuti cahaya lampu di kejauhan.", true)
						end
					end
				end
			end
			task.wait(0.15)
		end
	end)

	local function jarakValid(pemain, objek, maksJarak)
		if not pemain or pemain.Parent ~= Players then return false end
		local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		if not objek then return true end
		local posObj = nil
		if objek:IsA("BasePart") then
			posObj = objek.Position
		elseif objek:IsA("Model") then
			posObj = objek:GetPivot().Position
		elseif objek.Parent and objek.Parent:IsA("BasePart") then
			posObj = objek.Parent.Position
		end
		if not posObj then return true end
		return (hrp.Position - posObj).Magnitude <= (maksJarak or 18)
	end

	-- 1. Aktifkan PromptAmbilKertas di RakSenter terlebih dahulu; PromptAmbilSenter baru dibuka setelah kertas kode diambil!
	local kertasPart = rak:FindFirstChild("KertasKode")
	local prKertas = kertasPart and kertasPart:FindFirstChild("PromptAmbilKertas")
	local prSenterRak = rak:FindFirstChild("PromptAmbilSenter", true)
	if prSenterRak and prSenterRak:IsA("ProximityPrompt") and not sesi.punyaKertasRombongan then
		prSenterRak.Enabled = false
	end
	if prKertas and prKertas:IsA("ProximityPrompt") then
		print("[PosKM20] Enabling PromptAmbilKertas")
		prKertas.Enabled = true
		prKertas.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not jarakValid(pemain, kertasPart, 18) then return end
			sesi.punyaKertas[pemain.UserId] = true
			sesi.punyaKertasRombongan = true
			pemain:SetAttribute("PunyaKertasKode", true)
			for _, anggota in ipairs(daftarAktif()) do
				anggota:SetAttribute("PunyaKertasKodeRombongan", true)
				local karA = anggota.Character
				local bpA = anggota:FindFirstChildOfClass("Backpack")
				local sudahAdaA = (karA and karA:FindFirstChild("KertasKode")) or (bpA and bpA:FindFirstChild("KertasKode"))
				if bpA and not sudahAdaA then
					buatToolKertasKode().Parent = bpA
				end
			end
			prKertas.Enabled = false
			if prSenterRak and prSenterRak:IsA("ProximityPrompt") then
				prSenterRak.Enabled = true
			end

			remoteCerita:FireClient(pemain, "buka_kertas")
			cekKeduaItem(pemain)
			for _, anggota in ipairs(daftarAktif()) do
				local uidA = anggota.UserId
				if anggota ~= pemain and not sesi.sudahTurunGerbong[uidA] and not sesi.sudahLewatLampuPemain[uidA] and not sesi.masukPosPemain[uidA] and not sesi.catatanDibacaPemain[uidA] and not sesi.teleponSelesaiPemain[uidA] and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai then
					if sesi.punyaSenter[anggota.UserId] then
						remoteStatus:FireClient(anggota, {
							jenis = "fase",
							nama = "buka_kertas_rombongan",
							gerbong = gerbong,
							tujuan = "Turun dari gerbong dan ikuti cahaya.",
						})
					else
						remoteStatus:FireClient(anggota, {
							jenis = "fase",
							nama = "buka_kertas_rombongan",
							gerbong = gerbong,
							tujuan = "Ambil senter di rak darurat.",
							arahkanSenter = true,
						})
					end
				end
			end
		end)
	end

	-- Handler pickup Senter - registrasi terpisah dari handler Kertas untuk mencegah memory leak
	if prSenterRak and prSenterRak:IsA("ProximityPrompt") then
		prSenterRak.Triggered:Connect(function(pemainSenter)
			if sesiPerPemain[pemainSenter] ~= sesi then return end
			if not sesi.punyaKertasRombongan then return end
			local titikSenter = rak:FindFirstChild("TitikAmbilSenter", true)
			if not jarakValid(pemainSenter, titikSenter, 18) then return end
			if sesi.punyaSenter[pemainSenter.UserId] then return end
			
			-- Tandai pemain punya senter
			sesi.tandaiAmbilSenter(pemainSenter)
			
			-- Berikan tool Senter ke backpack jika belum dimiliki/dipegang
			local HorrorDepartureService = require(ServerScriptService:WaitForChild("HorrorDepartureService"))
			if HorrorDepartureService and HorrorDepartureService.berikanSenterKePemain then
				HorrorDepartureService.berikanSenterKePemain(pemainSenter, true)
			end
			remoteStatus:FireClient(pemainSenter, {
				jenis = "fase",
				nama = "ambil_senter",
				gerbong = gerbong,
			})

			-- Mabar: JANGAN matikan prompt senter sampai SEMUA anggota aktif di rombongan sudah punya senter!
			local semuaSudahSenter = true
			for _, anggota in ipairs(daftarAktif()) do
				if not sesi.punyaSenter[anggota.UserId] then
					semuaSudahSenter = false
					break
				end
			end
			if semuaSudahSenter then
				prSenterRak.Enabled = false
			end
		end)
	end

	-- Hook untuk mencatat pengambilan senter per pemain
	sesi.tandaiAmbilSenter = function(pemain)
		if not pemain then return end
		sesi.punyaSenter[pemain.UserId] = true
		pemain:SetAttribute("PunyaSenter", true)
		task.delay(0.15, function()
			if pemain.Parent == Players then
				cekKeduaItem(pemain)
			end
		end)
	end

	-- 2. Lembaran Catatan di meja Pos KM 20 (misi pribadi tiap pemain: aktif saat masuk pos tanpa cutscene & tanpa memindahkan teman)
	local catatanPart = pos:FindFirstChild("CatatanPos")
	local prCatatan = catatanPart and catatanPart:FindFirstChild("PromptBacaCatatan")
	if prCatatan and prCatatan:IsA("ProximityPrompt") and not sesi.tibaDiPosKM20 then
		prCatatan.Enabled = false
	end
	task.spawn(function()
		while klon and klon.Parent and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai do
			local aktif = daftarAktif()
			if #aktif == 0 then return end
			for _, p in ipairs(aktif) do
				local uid = p.UserId
				if not sesi.masukPosPemain[uid] and (sesi.sudahLewatLampuPemain[uid] or sesi.sudahLewatLampuAwal or sesi.sudahTurunGerbong[uid]) and apakahDiDalamPos(p) then
					sesi.masukPosPemain[uid] = true
					sesi.tibaDiPosKM20 = true
					sesi.sedangCutsceneMasukPos = false
					if prCatatan and prCatatan:IsA("ProximityPrompt") then
						prCatatan.Enabled = true
					end
					if not sesi.catatanDibacaPemain[uid] and not sesi.teleponSelesaiPemain[uid] and not sesi.siapTidurAwal[uid] then
						kirimMonologPemain(p, "Kok nggak ada siapa-siapa… ke mana petugas jaganya?")
						kirimObjektifPemain(p, "Baca catatan di meja.", true)
					end
				end
			end
			task.wait(0.2)
		end
	end)
	if prCatatan and prCatatan:IsA("ProximityPrompt") then
		prCatatan.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
			if not jarakValid(pemain, catatanPart, 18) then return end
			local uid = pemain.UserId
			local baruPertamaBacaPemain = not sesi.catatanDibacaPemain[uid]
			sesi.masukPosPemain[uid] = true
			sesi.catatanDibacaPemain[uid] = true
			sesi.catatanDibaca = true
			sesi.tibaDiPosKM20 = true
			local prTelAktif = pos:FindFirstChild("PromptGunakanTelepon", true)
			if prTelAktif and prTelAktif:IsA("ProximityPrompt") and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai then
				prTelAktif.Enabled = true
			end
			local punyaK = sesi.punyaKertasRombongan == true
			remoteCerita:FireClient(pemain, "buka_catatan", punyaK)
			if not sesi.teleponSelesaiPemain[uid] and not sesi.sedangPanggilPemain[uid] and not sesi.siapBasaBasiPemain[uid] and not sesi.siapTidurAwal[uid] then
				kirimObjektifPemain(pemain, "Hubungi Stasiun Pematang Siantar lewat telepon.", true)
				if baruPertamaBacaPemain then
					task.delay(1.1, function()
						if klon and klon.Parent and pemain.Parent == Players and not sesi.teleponSelesaiPemain[uid] and not sesi.sedangPanggilPemain[uid] and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai then
							kirimMonologPemain(pemain, "Jam 05.30…? Berarti bakal ada petugas yang datang buat pengecekan kereta pagi nanti.")
						end
					end)
				end
				if not punyaK then
					task.delay(baruPertamaBacaPemain and 5.4 or 0.35, function()
						if pemain.Parent == Players then
							kirimMonologPemain(pemain, "Nomor sambungannya ada di rak darurat gerbong. Kembali ke kereta untuk mengambil kertas kode.")
						end
					end)
				end
			end
		end)
	end

	-- 3. (Periksa jendela dihapus sesuai permintaan)

	-- 4. Telepon Putar Jadul di MejaJaga
	local telMdl = pos:FindFirstChild("TeleponJadul")
	local bodiTel = telMdl and telMdl:FindFirstChild("BodiTelepon")
	local gagang = telMdl and telMdl:FindFirstChild("GagangTelepon")
	local prTel = bodiTel and bodiTel:FindFirstChild("PromptGunakanTelepon")
	local sGagang = bodiTel and bodiTel:FindFirstChild("SuaraGagang")
	local sGagal = bodiTel and bodiTel:FindFirstChild("SuaraNadaGagal")
	local sSambung = bodiTel and bodiTel:FindFirstChild("SuaraNadaSambung")
	local sDesis = bodiTel and bodiTel:FindFirstChild("SuaraDesisPutus")

	local cfGagangTurun = gagang and gagang:GetAttribute("CFTurun")
	local cfGagangAngkat = gagang and gagang:GetAttribute("CFAngkat")
	if gagang and typeof(cfGagangTurun) == "CFrame" then
		local geserGagang = gagang.Position - cfGagangTurun.Position
		cfGagangTurun = cfGagangTurun + geserGagang
		if typeof(cfGagangAngkat) == "CFrame" then
			cfGagangAngkat = cfGagangAngkat + geserGagang
		end
	end

	local function aturGagang(diangkat)
		if not gagang then return end
		gagang.Transparency = diangkat and 1 or 0
		local cfTarget = diangkat and cfGagangAngkat or cfGagangTurun
		if typeof(cfTarget) == "CFrame" then
			TweenService:Create(gagang, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = cfTarget }):Play()
		end
		if sGagang then sGagang:Play() end
	end

	-- Pre-build SosokPetugasJendela (Begu Ganjang) dalam mode Persistent & terparkir rapi di bawah tanah sejak awal Pos KM 20
	-- agar seluruh MeshPart & tekstur PBR sudah 100% tereplikasi & ter-render di GPU klien SEBELUM jumpscare mau tidur!
	local function siapkanSosokJendelaPreload()
		if sesi.sosokJendelaPreload and sesi.sosokJendelaPreload.Parent then
			return sesi.sosokJendelaPreload
		end
		local templateBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
		if not templateBegu then return nil end
		templateBegu.PrimaryPart = nil
		local m = templateBegu:Clone()
		m.Name = "SosokPetugasJendela"
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		local rootPartB5 = m:FindFirstChild("RootPart")
		if rootPartB5 and rootPartB5:IsA("BasePart") then
			m.PrimaryPart = rootPartB5
		else
			m.PrimaryPart = nil
		end

		local _, sz0 = m:GetBoundingBox()
		if sz0.Y > 0.1 then
			m:ScaleTo(m:GetScale() * (13.0 / sz0.Y))
		end

		local isRealistisB5 = (m:GetAttribute("IsR15Realistis") == true)
		local b5Motors = {}
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				local isRootB5 = (d.Name == "RootPart" or d.Name == "RootPivot" or d.Name == "HumanoidRootPart")
				local isHiddenHeadB5 = (d.Name == "Head" and d:FindFirstChild("KepalaRealistisBegu") ~= nil)
				local isHiddenHandB5 = ((d.Name == "LeftHand" or d.Name == "RightHand") and d:FindFirstChild("TanganRealistisBegu") ~= nil)
				d.Transparency = (isRootB5 or isHiddenHeadB5 or isHiddenHandB5) and 1 or 0
				d.Anchored = isRealistisB5 and isRootB5 or true
				d.Massless = isRealistisB5 and (not isRootB5)
				d.CanCollide = false; d.CanTouch = false; d.CanQuery = false
				d.CastShadow = isRealistisB5 and (not isRootB5) and (not isHiddenHeadB5) and (not isHiddenHandB5)
			elseif d:IsA("Motor6D") then
				b5Motors[d.Name] = d
			elseif d:IsA("Light") then
				d.Enabled = false
			end
		end

		if isRealistisB5 then
			local function poseM(nm, delta)
				local mot = b5Motors[nm]
				if mot then mot.C0 = mot.C0 * delta end
			end
			poseM("Waist", CFrame.Angles(-math.rad(14.0), 0, math.rad(-3.0)))
			poseM("Neck", CFrame.Angles(math.rad(13.0), math.rad(-4.0), math.rad(10.0)))
			poseM("LeftShoulder", CFrame.Angles(math.rad(22.0), 0, math.rad(8.0)))
			poseM("RightShoulder", CFrame.Angles(math.rad(18.0), 0, math.rad(-8.0)))
			poseM("LeftElbow", CFrame.Angles(math.rad(24.0), 0, 0))
			poseM("RightElbow", CFrame.Angles(math.rad(20.0), 0, 0))

			local kepalaReal = m:FindFirstChild("KepalaRealistisBegu", true)
			if kepalaReal and kepalaReal:IsA("BasePart") then
				local hSz = kepalaReal.Size
				for _, side in ipairs({ -1, 1 }) do
					local eye = Instance.new("Part")
					eye.Name = side < 0 and "MataHororB5_L" or "MataHororB5_R"
					eye.Shape = Enum.PartType.Ball
					eye.Material = Enum.Material.Neon
					eye.Color = Color3.fromRGB(215, 52, 42)
					eye.Size = Vector3.new(0.052, 0.052, 0.052)
					eye.CanCollide = false; eye.CanQuery = false; eye.CanTouch = false; eye.CastShadow = false; eye.Massless = true
					eye.CFrame = kepalaReal.CFrame * CFrame.new(side * hSz.X * 0.105, hSz.Y * 0.125, -hSz.Z * 0.40)
					eye.Parent = kepalaReal
					local w = Instance.new("WeldConstraint", eye)
					w.Part0 = kepalaReal; w.Part1 = eye
				end
			end

			local hlGelapB5 = Instance.new("Highlight")
			hlGelapB5.Name = "BayanganSamarBab5"
			hlGelapB5.Adornee = m
			hlGelapB5.DepthMode = Enum.HighlightDepthMode.Occluded
			hlGelapB5.FillColor = Color3.fromRGB(3, 4, 6)
			hlGelapB5.FillTransparency = 0.36
			hlGelapB5.OutlineTransparency = 1
			hlGelapB5.Enabled = false
			hlGelapB5.Parent = m
		end

		local sorotDepan = Instance.new("Part")
		sorotDepan.Name = "SorotDepanBeguGanjang"
		sorotDepan.Size = Vector3.new(0.2, 0.2, 0.2)
		sorotDepan.Transparency = 1; sorotDepan.Anchored = true
		sorotDepan.CanCollide = false; sorotDepan.CanQuery = false; sorotDepan.CanTouch = false
		sorotDepan.Parent = m

		local spDepan = Instance.new("SpotLight")
		spDepan.Name = "SorotTepiBahu"; spDepan.Face = Enum.NormalId.Front
		spDepan.Color = Color3.fromRGB(205, 182, 146); spDepan.Brightness = 0.55; spDepan.Range = 16.0; spDepan.Angle = 44
		spDepan.Shadows = false; spDepan.Enabled = false; spDepan.Parent = sorotDepan

		local plWajah = Instance.new("PointLight")
		plWajah.Name = "SorotWajahBeguB5"; plWajah.Color = Color3.fromRGB(165, 152, 134)
		plWajah.Brightness = 0.22; plWajah.Range = 10.0; plWajah.Shadows = false; plWajah.Enabled = false; plWajah.Parent = sorotDepan

		local auraHolder = Instance.new("Part")
		auraHolder.Name = "AuraBayanganHolder"; auraHolder.Size = Vector3.new(1, 1, 1)
		auraHolder.Transparency = 1; auraHolder.Anchored = true
		auraHolder.CanCollide = false; auraHolder.CanQuery = false; auraHolder.CanTouch = false; auraHolder.CastShadow = false
		auraHolder.Parent = m

		local attKaki = Instance.new("Attachment", auraHolder)
		attKaki.Name = "AttEmitKaki"
		local peKaki = Instance.new("ParticleEmitter", attKaki)
		peKaki.Name = "AsapHelaiRingan"; peKaki.Texture = "rbxasset://textures/particles/smoke_main.dds"
		peKaki.Color = ColorSequence.new(Color3.fromRGB(16, 18, 22))
		peKaki.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.72),
			NumberSequenceKeypoint.new(0.80, 0.86), NumberSequenceKeypoint.new(1, 1),
		})
		peKaki.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 3.6) })
		peKaki.Lifetime = NumberRange.new(1.4, 2.2); peKaki.Rate = 4; peKaki.Speed = NumberRange.new(0.3, 0.7)
		peKaki.EmissionDirection = Enum.NormalId.Top; peKaki.SpreadAngle = Vector2.new(45, 45); peKaki.ZOffset = -0.5
		peKaki.Enabled = false

		-- Parkir jauh di bawah tanah di dekat Pos agar 100% sudah ter-render/ter-stream sebelum jumpscare!
		local posParkir = (pos:GetPivot().Position) + Vector3.new(-14, -68, 0)
		m:PivotTo(CFrame.new(posParkir))
		sorotDepan.CFrame = CFrame.new(posParkir)
		auraHolder.CFrame = CFrame.new(posParkir)
		m.Parent = pos
		sesi.sosokJendelaPreload = m
		return m
	end
	sesi.bersihkanSosokJendelaPreload = function()
		if sesi.sosokJendelaPreload and sesi.sosokJendelaPreload.Parent then
			sesi.sosokJendelaPreload:Destroy()
		end
		sesi.sosokJendelaPreload = nil
	end
	task.delay(1.0, function()
		if klon and klon.Parent and not sesi.jumpscareJendelaSelesai then
			siapkanSosokJendelaPreload()
		end
	end)

	if prTel and prTel:IsA("ProximityPrompt") then
		prTel.Enabled = false
		prTel.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
			if not jarakValid(pemain, bodiTel, 18) then return end
			local uid = pemain.UserId
			if not sesi.catatanDibacaPemain[uid] then
				kirimMonologPemain(pemain, "Baca catatan di meja dulu sebelum menggunakan telepon.")
				return
			end
			if sesi.teleponSelesaiPemain[uid] or sesi.sedangPanggilPemain[uid] then
				kirimMonologPemain(pemain, "Sambungan telepon sudah terputus.")
				return
			end
			if not sesi.punyaKertasRombongan then
				kirimMonologPemain(pemain, "Belum ada yang mengambil kertas kode… kembali ke rak darurat di gerbong untuk mengambil nomor sambungannya.")
				return
			end

			sesi.teleponDipakaiSet[uid] = true
			aturGagang(true)
			remoteCerita:FireClient(pemain, "buka_telepon", true)
		end)
	end

	-- 5. Pintu Pos (Buka & Tutup interaktif dengan seluruh panel pintu bergerak bersama) & Dipan Lipat
	local pintu = pos:FindFirstChild("PintuPos")
	local prKunci = pintu and pintu:FindFirstChild("PromptKunciPintu")
	local sKunci = pintu and pintu:FindFirstChild("SuaraKunciPintu")

	local cfPintuBuka = pintu and pintu:GetAttribute("CFTerbuka")
	local cfPintuTutup = pintu and pintu:GetAttribute("CFTertutup")
	if pintu and pintu:IsA("BasePart") and typeof(cfPintuBuka) == "CFrame" and typeof(cfPintuTutup) == "CFrame" then
		local geserPintu = pintu.Position - cfPintuBuka.Position
		cfPintuBuka = cfPintuBuka + geserPintu
		cfPintuTutup = cfPintuTutup + geserPintu
	end

	local function gerakkanPintu(tutup)
		if not pintu or not pintu:IsA("BasePart") then return end
		local cfTarget = tutup and cfPintuTutup or cfPintuBuka
		if typeof(cfTarget) ~= "CFrame" then return end
		local info = TweenInfo.new(0.48, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		TweenService:Create(pintu, info, { CFrame = cfTarget }):Play()
		for _, ch in ipairs(pintu:GetChildren()) do
			if ch:IsA("BasePart") then
				local off = ch:GetAttribute("OffsetLokal")
				if typeof(off) == "CFrame" then
					TweenService:Create(ch, info, { CFrame = cfTarget * off }):Play()
				end
			end
		end
		if sKunci then sKunci:Play() end
	end

	-- BUG-05: pastikan pintu Pos KM 20 dalam keadaan TERBUKA saat bab dimulai (tanpa suara/tween),
	-- agar jalan masuk lewat kusen pintu jelas dan tidak menampilkan daun pintu tertutup tanpa prompt.
	if pintu and pintu:IsA("BasePart") and typeof(cfPintuBuka) == "CFrame" then
		pintu.CFrame = cfPintuBuka
		for _, ch in ipairs(pintu:GetChildren()) do
			if ch:IsA("BasePart") then
				local off = ch:GetAttribute("OffsetLokal")
				if typeof(off) == "CFrame" then
					ch.CFrame = cfPintuBuka * off
				end
			end
		end
	end

	local dipanMdl = pos:FindFirstChild("DipanLipat")
	local kasur = dipanMdl and dipanMdl:FindFirstChild("KasurDipan")
	local prDipan = kasur and kasur:FindFirstChild("PromptDipan")
	if prDipan and prDipan:IsA("ProximityPrompt") then
		prDipan.Enabled = false
		prDipan.ActionText = "Istirahat"
	end
	if prKunci and prKunci:IsA("ProximityPrompt") then
		prKunci.Enabled = false
		prKunci.ActionText = "Tutup Pintu"
		prKunci.ObjectText = "Pintu Pos"
	end
	local mejaKecil = pos:FindFirstChild("MejaKecilDipan")
	local senterMeja = mejaKecil and mejaKecil:FindFirstChild("SenterDiMeja")
	local plSenterMeja = senterMeja and senterMeja:FindFirstChild("CahayaSenterMeja")

	local lantaiG = gerbong:FindFirstChild("GerbongLantai")
	local pusatXSlot = lantaiG and lantaiG.Position.X or 0
	local bungkusRumput = hutanAwal:FindFirstChild("BungkusBiskuitRumput")
	local prBiskuit = bungkusRumput and bungkusRumput:FindFirstChild("PromptPeriksaBiskuit")
	if prBiskuit and prBiskuit:IsA("ProximityPrompt") then
		prBiskuit.MaxActivationDistance = 14
		prBiskuit.ActionText = "Periksa"
		prBiskuit.ObjectText = "Bekas Lokasi Gerbong"
	end
	local penandaLokasiGerbong = nil
	local function tampilkanPenandaLokasiGerbong(tampil)
		if penandaLokasiGerbong and penandaLokasiGerbong.Parent then
			penandaLokasiGerbong:Destroy()
			penandaLokasiGerbong = nil
		end
		if not tampil or not bungkusRumput or not bungkusRumput:IsA("BasePart") then
			return
		end
		local bb = Instance.new("BillboardGui")
		bb.Name = "PenandaLokasiGerbong"
		bb.Size = UDim2.fromOffset(185, 44)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 450
		bb.LightInfluence = 0
		bb.Parent = bungkusRumput

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
		bg.BackgroundTransparency = 0.22
		bg.BorderSizePixel = 0
		bg.Parent = bb

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = bg

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(245, 194, 98)
		stroke.Thickness = 1.6
		stroke.Transparency = 0.15
		stroke.Parent = bg

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -12, 1, 0)
		lbl.Position = UDim2.fromOffset(6, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextColor3 = Color3.fromRGB(255, 224, 152)
		lbl.TextStrokeTransparency = 0.4
		lbl.Text = "◆  Cek Lokasi Gerbong"
		lbl.Parent = bg

		penandaLokasiGerbong = bb
	end
	local lampuRelTengah = hutanAwal:FindFirstChild("LampuRelTengah")
	local bohlamRel = lampuRelTengah and lampuRelTengah:FindFirstChild("BohlamRelTengah")
	local sosokMdl = hutanAwal:FindFirstChild("SosokPenjaga")
	local rootSosok = sosokMdl and sosokMdl:FindFirstChild("RootSosok")
	local pagarMdl = hutanAwal:FindFirstChild("PagarKawatServis")
	local daunPagar = pagarMdl and pagarMdl:FindFirstChild("DaunPagarKawat")
	local palangDaun = pagarMdl and pagarMdl:FindFirstChild("PalangDaunPagar")
	local penHutan = hutanAwal:FindFirstChild("PenghalangHutan")
	local batasCelahPagar = penHutan and penHutan:FindFirstChild("BatasCelahPagarServis")
	local lampuTiangBelok = hutanAwal:FindFirstChild("LampuTiangBelokan", true)
	local menaraMdl = hutanAwal:FindFirstChild("MenaraSinyal")
	local pintuMenara = menaraMdl and menaraMdl:FindFirstChild("PintuMenaraSinyal")
	local lampuMerahMenara = menaraMdl and menaraMdl:FindFirstChild("LampuMerahMenara")

	-- Lampu merah tunggal di puncak menara sinyal berkedip pelan (terlihat jauh dari depan Pos KM 20)
	if lampuMerahMenara and lampuMerahMenara:IsA("BasePart") then
		local plM = lampuMerahMenara:FindFirstChild("CahayaMerahLokal")
		local bbM = lampuMerahMenara:FindFirstChild("SuarMerahJauh")
		task.spawn(function()
			while klon and klon.Parent and lampuMerahMenara.Parent do
				lampuMerahMenara.Material = Enum.Material.Neon
				lampuMerahMenara.Color = Color3.fromRGB(255, 42, 34)
				if plM and plM:IsA("PointLight") then plM.Brightness = 1.4 end
				if bbM and bbM:IsA("BillboardGui") then bbM.Enabled = true end
				task.wait(1.65)
				if not (klon and klon.Parent and lampuMerahMenara.Parent) then break end
				lampuMerahMenara.Material = Enum.Material.SmoothPlastic
				lampuMerahMenara.Color = Color3.fromRGB(72, 22, 20)
				if plM and plM:IsA("PointLight") then plM.Brightness = 0 end
				if bbM and bbM:IsA("BillboardGui") then bbM.Enabled = false end
				task.wait(1.35)
			end
		end)
	end

	local cfPagarBuka = daunPagar and daunPagar:GetAttribute("CFTerbuka")
	local cfPagarTutup = daunPagar and daunPagar:GetAttribute("CFTertutup")
	if daunPagar and typeof(cfPagarTutup) == "CFrame" and typeof(cfPagarBuka) == "CFrame" then
		local geserPagar = daunPagar.Position - cfPagarTutup.Position
		cfPagarTutup = cfPagarTutup + geserPagar
		cfPagarBuka = cfPagarBuka + geserPagar
	end

	local function aturSosokPenjaga(terlihat, posZ)
		if not sosokMdl or not rootSosok then return end
		if posZ then
			local cfBaru = CFrame.new(pusatXSlot + 11.5, -0.3, posZ)
			rootSosok.CFrame = cfBaru
			for _, ch in ipairs(sosokMdl:GetChildren()) do
				if ch:IsA("BasePart") and ch ~= rootSosok then
					local off = ch:GetAttribute("OffsetSosok")
					if typeof(off) == "CFrame" then
						ch.CFrame = cfBaru * off
					end
				end
			end
		end
		for _, ch in ipairs(sosokMdl:GetChildren()) do
			if ch:IsA("BasePart") and ch ~= rootSosok then
				ch.Transparency = terlihat and 0 or 1
			end
		end
	end

	local function aturLampuPenampakan(menyala)
		if bohlamRel and bohlamRel:IsA("BasePart") then
			bohlamRel.Material = menyala and Enum.Material.Neon or Enum.Material.SmoothPlastic
			bohlamRel.Color = menyala and Color3.fromRGB(255, 214, 118) or Color3.fromRGB(52, 48, 42)
			local sp = bohlamRel:FindFirstChild("SorotPenampakan")
			local pl = bohlamRel:FindFirstChild("PendarPenampakan")
			local snd = bohlamRel:FindFirstChild("SuaraKedipLampu")
			if sp and sp:IsA("SpotLight") then sp.Enabled = menyala; sp.Brightness = menyala and 4.2 or 0 end
			if pl and pl:IsA("PointLight") then pl.Enabled = menyala; pl.Brightness = menyala and 1.8 or 0 end
			if snd and snd:IsA("Sound") then snd:Play() end
		end
	end

	-- Batas anti-iseng 1: Tidak bisa langsung menerobos hutan ke Pos KM 20 sebelum melewati lampu tiang berkedip di ujung rel!
	local batasPosFolder = Instance.new("Folder")
	batasPosFolder.Name = "BatasPosSebelumLampu"
	batasPosFolder.Parent = hutanAwal

	local cooldownPesanBatas = {}
	local function buatDindingBatas(parent, nama, cf, sz, pesan)
		local p = Instance.new("Part")
		p.Name = nama
		p.Size = sz
		p.CFrame = cf
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide = true
		p.CastShadow = false
		p.Parent = parent
		p.Touched:Connect(function(hit)
			local kar = hit and hit.Parent
			local plr = kar and Players:GetPlayerFromCharacter(kar)
			if not plr or sesiPerPemain[plr] ~= sesi then return end
			local now = os.clock()
			if cooldownPesanBatas[plr.UserId] and (now - cooldownPesanBatas[plr.UserId]) < 4.0 then return end
			cooldownPesanBatas[plr.UserId] = now
			remoteStatus:FireClient(plr, {
				jenis = "pengumuman",
				teks = pesan,
				gaya = "normal",
			})
		end)
		return p
	end

	-- Pagar pintu masuk jalur Pos KM 20 (X=+23.5) ditutup sampai pemain benar-benar mencapai lampu tiang berkedip di simpang rel
	buatDindingBatas(batasPosFolder, "BatasPosBarat", CFrame.new(pusatXSlot + 23.5, 16.0, -240.0), Vector3.new(2.2, 46.0, 39.0), "Sebaiknya ikuti arah cahaya lampu yang berkedip di ujung rel dulu.")

	-- Pasang peringatan anti-shortcut permanen pada dinding zona hutan di sepanjang sisi rel & jalur setapak Pos KM 20
	if penHutan then
		for _, nmDinding in ipairs({ "BatasHutanRelTimur", "BatasHutanRelBarat", "BatasJalurPosSelatan", "BatasJalurPosUtara" }) do
			local dPart = penHutan:FindFirstChild(nmDinding)
			if dPart and dPart:IsA("BasePart") then
				dPart.Touched:Connect(function(hit)
					local kar = hit and hit.Parent
					local plr = kar and Players:GetPlayerFromCharacter(kar)
					if not plr or sesiPerPemain[plr] ~= sesi then return end
					local now = os.clock()
					if cooldownPesanBatas[plr.UserId] and (now - cooldownPesanBatas[plr.UserId]) < 4.5 then return end
					cooldownPesanBatas[plr.UserId] = now
					local teksPeringatan = (not sesi.sudahLewatLampuAwal)
						and "Hutan di samping rel terlalu rapat. Ikuti jalur rel sampai ke lampu tiang dulu."
						or "Tetap ikuti jalur setapak agar tidak tersesat di dalam hutan."
					remoteStatus:FireClient(plr, {
						jenis = "pengumuman",
						teks = teksPeringatan,
						gaya = "normal",
					})
				end)
			end
		end
	end

	-- Pantau tiap pemain saat mendekati/melewati lampu tiang berkedip di jalur rel (per-pemain, tanpa menimpa objektif teman!)
	task.spawn(function()
		local posLampuAwal = (lampuTiangBelok and lampuTiangBelok:IsA("BasePart"))
			and lampuTiangBelok.Position
			or Vector3.new(pusatXSlot + 11.5, 4.0, -243.4)
		while klon and klon.Parent and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai do
			for _, p in ipairs(daftarAktif()) do
				local uid = p.UserId
				if not sesi.sudahLewatLampuPemain[uid] then
					local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if hrp and hrp.Position.X <= (pusatXSlot + 23.5) and hrp.Position.X >= (pusatXSlot - 16.0) then
						local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(posLampuAwal.X, 0, posLampuAwal.Z)).Magnitude
						if d <= 19.5 then
							sesi.sudahLewatLampuPemain[uid] = true
							sesi.sudahLewatLampuAwal = true
							if batasPosFolder and batasPosFolder.Parent then
								batasPosFolder:Destroy()
							end
							if prCatatan and prCatatan:IsA("ProximityPrompt") and not sesi.sedangJumpscareJendela and not sesi.jumpscareJendelaSelesai then
								prCatatan.Enabled = true
							end
							if not sesi.masukPosPemain[uid] and not sesi.catatanDibacaPemain[uid] and not sesi.teleponSelesaiPemain[uid] and not sesi.siapTidurAwal[uid] then
								kirimMonologPemain(p, "Sepertinya itu pos penjaga… di sini harusnya ada petugas di dalam.")
								kirimObjektifPemain(p, "Cek Pos KM 20.", true)
							end
						end
					end
				end
			end
			task.wait(0.2)
		end
	end)

	-- Batas anti-iseng 2: Tidak bisa langsung jalan ke arah Menara Sinyal / jembatan lembah sebelum bab Pos KM 20 selesai & surat dibuka!
	local batasMenaraFolder = Instance.new("Folder")
	batasMenaraFolder.Name = "BatasAksesMenara"
	batasMenaraFolder.Parent = hutanAwal
	buatDindingBatas(batasMenaraFolder, "BatasMenaraUtara", CFrame.new(pusatXSlot + 10.0, 14.0, -256.5), Vector3.new(240.0, 46.0, 2.5), "Gelap banget ke arah sana… selesaikan dulu urusan di Pos KM 20.")
	buatDindingBatas(batasMenaraFolder, "BatasMenaraBarat", CFrame.new(pusatXSlot - 18.0, 14.0, -80.0), Vector3.new(2.5, 46.0, 360.0), "Gelap banget ke arah sana… selesaikan dulu urusan di Pos KM 20.")

	local batasKeluarPosFolder = nil
	local tokenTahanPos = 0
	local function aturBatasKeluarPosSebelumTidur(aktif)
		tokenTahanPos += 1
		local myToken = tokenTahanPos
		sesi.sedangTahanDalamPos = (aktif == true)
		if batasKeluarPosFolder and batasKeluarPosFolder.Parent then
			batasKeluarPosFolder:Destroy()
			batasKeluarPosFolder = nil
		end
		if not aktif or not (klon and klon.Parent) then
			return
		end
		local folder = Instance.new("Folder")
		folder.Name = "BatasKeluarPosSebelumTidur"
		folder.Parent = hutanAwal
		batasKeluarPosFolder = folder

		local cfPintuBlok = (typeof(cfPintuTutup) == "CFrame") and cfPintuTutup or (pintu and pintu:IsA("BasePart") and pintu.CFrame)
		local szPintu = (pintu and pintu:IsA("BasePart")) and pintu.Size or Vector3.new(1.0, 8.0, 5.5)
		if typeof(cfPintuBlok) == "CFrame" then
			local b = buatDindingBatas(
				folder,
				"DindingPintuPosSementara",
				cfPintuBlok * CFrame.new(0, 1.5, 0),
				Vector3.new(math.max(szPintu.X + 1.8, 2.2), math.max(szPintu.Y + 4.5, 13.5), math.max(szPintu.Z + 2.4, 7.5)),
				"Tutup pintu dan istirahat di dipan dulu sebelum keluar dari pos."
			)
			b.CanQuery = false
		end

		task.spawn(function()
			while klon and klon.Parent and tokenTahanPos == myToken and sesi.sedangTahanDalamPos and not sesi.siapPicuLampuSetelahJumpscare and not sesi.jumpscareJendelaSelesai do
				if not sesi.sedangJumpscareJendela then
					local basePos, slotsPos = ambilTitikDalamPos()
					local adaDiLuar = false
					for _, p in ipairs(daftarAktif()) do
						local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if hrp and not apakahDiDalamPos(p) then
							adaDiLuar = true
							break
						end
					end
					if adaDiLuar then
						kumpulkanRombonganDekat(basePos, {
							daftarKandidat = slotsPos,
							sudahAmanFn = function(pArg)
								return apakahDiDalamPos(pArg)
							end,
							pandangTarget = kasur and kasur.Position or basePos,
							raycastTanah = false,
							jarakMinimal = 2.6,
						})
					end
				end
				task.wait(0.18)
			end
		end)
	end

	local function bukaCelahPagarServis()
		if batasMenaraFolder and batasMenaraFolder.Parent then
			batasMenaraFolder:Destroy()
		end
		if batasCelahPagar and batasCelahPagar:IsA("BasePart") then
			batasCelahPagar.CanCollide = false
		end
		if daunPagar and typeof(cfPagarBuka) == "CFrame" then
			daunPagar.CanCollide = false
			local info = TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			TweenService:Create(daunPagar, info, { CFrame = cfPagarBuka }):Play()
			if palangDaun and palangDaun:IsA("BasePart") then
				palangDaun.CanCollide = false
				local off = palangDaun:GetAttribute("OffsetPagar")
				if typeof(off) == "CFrame" then
					TweenService:Create(palangDaun, info, { CFrame = cfPagarBuka * off }):Play()
				end
			end
		end
	end

	local function mulaiPantauJalurBabLanjutan()
		task.spawn(function()
			while klon and klon.Parent and not sesi.rumahSinyalTercapai do
				local aktif = daftarAktif()
				if #aktif == 0 then return end

				-- 3. JALAN KEMBALI BERPUTAR (hanya 1 putaran saat belok kanan di papan POS 20 M ->)
				if sesi.penampakanSelesai and not sesi.putaranSelesai then
					local picuPutaran = false
					for _, p in ipairs(aktif) do
						local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if hrp and hrp.Position.X >= (pusatXSlot + 35.0) and hrp.Position.Z <= -222 and hrp.Position.Z >= -258 then
							picuPutaran = true
							break
						end
					end
					if picuPutaran then
						sesi.putaranSelesai = true
						for _, p in ipairs(aktif) do
							remoteCerita:FireClient(p, "kedip_putaran")
						end
						task.wait(0.18)
						local idxSlot = 0
						for _, p in ipairs(daftarAktif()) do
							local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
							if hrp and hrp.Position.X >= (pusatXSlot + 18.0) and hrp.Position.Z <= -220 and hrp.Position.Z >= -260 then
								idxSlot += 1
								local xOff = (idxSlot - 1) * 1.4 - 0.5
								local posBalik = Vector3.new(pusatXSlot + 11.5 + xOff, 0.2, -220.0)
								hrp.CFrame = CFrame.lookAt(posBalik, Vector3.new(pusatXSlot + 11.5, 0.2, -243.4))
							end
						end
						-- Buka celah pagar kawat di dekat tiang secara permanen untuk semua anggota rombongan
						bukaCelahPagarServis()
						kirimMonologSemua("Tunggu… kok balik lagi ke tiang yang sama?")
					end
				end

				-- 3b. Menemukan penanda jalur servis di balik celah pagar kawat
				if sesi.putaranSelesai and not sesi.jalurServisDitemukan then
					for _, p in ipairs(aktif) do
						local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if hrp and hrp.Position.Z <= -248.5 and hrp.Position.X >= (pusatXSlot + 3.0) and hrp.Position.X <= (pusatXSlot + 21.0) then
							sesi.jalurServisDitemukan = true
							kirimMonologSemua("Ini jalur servis di balik pagar kawat… lampu merah menaranya kelihatan di atas sana.")
							kirimObjektifSemua("Cari kunci di belakang dinding menara sinyal.")
							local posTargetM = pintuMenara and pintuMenara.Position or Vector3.new(pusatXSlot - 215, 22, -545)
							for _, anggota in ipairs(daftarAktif()) do
								remoteCerita:FireClient(anggota, "mulai_jalur_servis", {
									lampuTiang = lampuTiangBelok,
									posTujuan = posTargetM,
									posMulai = Vector3.new(pusatXSlot + 11.5, -3.2, -248.0),
								})
							end
							break
						end
					end
				end

				-- 3c. Ketika melewati jembatan lembah dan mulai masuk ke area hutan pohon sawit ("pohon tiwas") menuju menara
				if not sesi.monologPohonTiwas and not sesi.rumahSinyalTercapai then
					for _, p in ipairs(aktif) do
						local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if hrp and hrp.Position.Z <= -375.0 and hrp.Position.X <= (pusatXSlot - 100.0) then
							sesi.monologPohonTiwas = true
							kirimMonologSemua("Kenapa banyak pohon tiwas disini ya?")
							break
						end
					end
				end

				-- 4. Tiba di kaki Menara Sinyal -> kumpulkan yang tertinggal saat layar gelap -> Cutscene matahari terbenam & malam -> baru aktifkan kunci & pintu menara
				if not sesi.rumahSinyalTercapai then
					local targetKaki = pintuMenara and pintuMenara.Position or Vector3.new(pusatXSlot - 215, 22, -545)
					for _, p in ipairs(aktif) do
						local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if hrp and (hrp.Position - targetKaki).Magnitude <= 23.0 then
							sesi.rumahSinyalTercapai = true
							task.spawn(function()
								kunciKontrolRombongan(true)
								transisiGelapRombongan("tahan")
								task.wait(0.22)
								if not (klon and klon.Parent) then return end

								kumpulkanRombonganDekat(targetKaki, {
									daftarKandidat = {
										targetKaki + Vector3.new(-3.2, 0, 10.5),
										targetKaki + Vector3.new( 3.2, 0, 10.5),
										targetKaki + Vector3.new(-3.2, 0, 14.5),
										targetKaki + Vector3.new( 3.2, 0, 14.5),
										targetKaki + Vector3.new( 0.0, 0, 17.5),
									},
									sudahAmanFn = function(_, hrpP)
										return (hrpP.Position - targetKaki).Magnitude <= 28.0
									end,
									pandangTarget = targetKaki,
									raycastTanah = true,
									tetapTerkunci = true,
									jarakMinimal = 2.8,
								})
								task.wait(0.06)
								transisiGelapRombongan("buka")

								for _, anggota in ipairs(daftarAktif()) do
									remoteCerita:FireClient(anggota, "cutscene_senja_malam_menara", {
										posPintu = targetKaki,
									})
								end

								task.wait(0.55)
								if not (klon and klon.Parent) then return end
								kirimMonologSemua("Akhirnya sampai di menara sinyal…")
								task.wait(3.8)
								if not (klon and klon.Parent) then return end
								kirimMonologSemua("Pintunya terkunci… sesuai surat tadi, coba aku ambil kuncinya di belakang dinding menara ini.")
								task.wait(5.2)
								if not (klon and klon.Parent) then return end

								kunciKontrolRombongan(false, 12, false)

								local kunciMdlM = menaraMdl and menaraMdl:FindFirstChild("KunciMenaraSinyal")
								local prAmbilKM = kunciMdlM and kunciMdlM:FindFirstChild("PromptAmbilKunciMenara", true)
								if prAmbilKM and prAmbilKM:IsA("ProximityPrompt") then
									prAmbilKM.Enabled = true
								end
								local prPintuM = pintuMenara and pintuMenara:FindFirstChild("PromptPintuMenara")
								if prPintuM and prPintuM:IsA("ProximityPrompt") then
									prPintuM.Enabled = true
								end

								kirimObjektifSemua("Ambil kunci di belakang dinding menara sinyal.")
							end)
							break
						end
					end
				end

				task.wait(0.22)
			end
		end)
	end

	-- Helper: munculkan surat terlipat di lantai serambi tepat di luar pintu Pos KM 20 (bisa dibaca ulang oleh semua anggota 1–4 pemain)
	local suratLuarPintu = nil
	local function munculkanSuratLuarPintu()
		if suratLuarPintu and suratLuarPintu.Parent then return end
		local mdl = Instance.new("Model")
		mdl.Name = "SuratLuarPintu"

		local kertas = Instance.new("Part")
		kertas.Name = "KertasSurat"
		kertas.Anchored = true
		kertas.CanCollide = false
		kertas.Material = Enum.Material.SmoothPlastic
		kertas.Color = Color3.fromRGB(238, 232, 214)
		kertas.Size = Vector3.new(0.92, 0.06, 0.68)
		kertas.CFrame = CFrame.new(pusatXSlot + 69.85, -2.26, -240.0) * CFrame.Angles(0, math.rad(14), 0)
		kertas.Parent = mdl

		local lipatan = Instance.new("Part")
		lipatan.Name = "GarisLipatan"
		lipatan.Anchored = true
		lipatan.CanCollide = false
		lipatan.Material = Enum.Material.SmoothPlastic
		lipatan.Color = Color3.fromRGB(186, 176, 152)
		lipatan.Size = Vector3.new(0.93, 0.065, 0.05)
		lipatan.CFrame = kertas.CFrame
		lipatan.Parent = mdl

		local cahayaSurat = Instance.new("PointLight")
		cahayaSurat.Color = Color3.fromRGB(255, 236, 196)
		cahayaSurat.Brightness = 0.55
		cahayaSurat.Range = 6.5
		cahayaSurat.Shadows = false
		cahayaSurat.Parent = kertas

		local prSurat = Instance.new("ProximityPrompt")
		prSurat.Name = "PromptBacaSurat"
		prSurat.ActionText = "Baca Surat"
		prSurat.ObjectText = "Surat Terlipat"
		prSurat.KeyboardKeyCode = Enum.KeyCode.E
		prSurat.MaxActivationDistance = 10
		prSurat.RequiresLineOfSight = false
		prSurat.HoldDuration = 0
		prSurat.Parent = kertas

		prSurat.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not sesi.biskuitDiperiksa then return end
			if not jarakValid(pemain, kertas, 18) then return end
			local bacaPertama = not sesi.suratPertamaDibaca
			if bacaPertama then
				sesi.suratPertamaDibaca = true
				remoteCerita:FireClient(pemain, "buka_surat_pos", { kunciTutupDetik = 9.2 })
				task.spawn(function()
					task.wait(0.45)
					if not (klon and klon.Parent) then return end
					kirimMonologSemua("“Ada menara sinyal di seberang pos… cari lampu merah lalu ikuti jalur servis ke bangunan bawah menara…”")
					task.wait(5.8)
					if not (klon and klon.Parent) then return end
					kirimMonologSemua("“Pintu menara terkunci, dan kuncinya disembunyikan di belakang dinding menara sinyal…”")
				end)
			else
				remoteCerita:FireClient(pemain, "buka_surat_pos", { kunciTutupDetik = 0 })
			end
		end)

		mdl.Parent = pos
		suratLuarPintu = mdl
	end

	-- Helper: jalankan adegan siluet seseorang berjalan pelan ke arah pintu pos lalu hilang di sudut serambi (hanya sekali per rombongan, pemain bebas bergerak & kamera bebas)
	local function jalankanSiluetKePos()
		if sesi.siluetPosTerpicu then return end
		sesi.siluetPosTerpicu = true

		-- 1) Lampu tiang berkedip sekali + cutscene kamera zoom mengikuti siluet yang berjalan ke Pos KM 20
		-- Kamera tetap di lokasi pemain (dekat bungkus biskuit) menatap jauh ke lampu tiang di ujung rel, lalu zoom in saat sosok melintas di bawah lampu!
		local posKamSiluet = Vector3.new(pusatXSlot + 2.2, 2.2, -30.0)
		local titikMulai = Vector3.new(pusatXSlot - 6.0, -2.15, -241.0)
		local titikLewat = Vector3.new(pusatXSlot + 20.0, -2.15, -241.5)
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "kedip_lampu_tiang_sekali", {
				lampuTiang = lampuTiangBelok,
			})
		end

		-- 2) Bangun siluet seseorang berjalan pelan ke arah pos (tidak menoleh sama sekali)
		local siluet = Instance.new("Model")
		siluet.Name = "SosokJalanKePos"

		local function buatPartSiluet(nama, ukuran, warna, bentuk)
			local p = Instance.new("Part")
			p.Name = nama
			p.Anchored = true
			p.CanCollide = false
			p.CastShadow = false
			p.Material = Enum.Material.SmoothPlastic
			p.Color = warna
			p.Size = ukuran
			if bentuk then p.Shape = bentuk end
			p.Parent = siluet
			return p
		end

		local kakiKiri = buatPartSiluet("KakiKiri", Vector3.new(0.62, 2.75, 0.62), Color3.fromRGB(16, 18, 26))
		local kakiKanan = buatPartSiluet("KakiKanan", Vector3.new(0.62, 2.75, 0.62), Color3.fromRGB(16, 18, 26))
		local badan = buatPartSiluet("Badan", Vector3.new(1.00, 2.45, 1.65), Color3.fromRGB(20, 24, 34))
		local lenganKiri = buatPartSiluet("LenganKiri", Vector3.new(0.50, 2.35, 0.50), Color3.fromRGB(18, 22, 32))
		local lenganKanan = buatPartSiluet("LenganKanan", Vector3.new(0.50, 2.35, 0.50), Color3.fromRGB(18, 22, 32))
		local kepala = buatPartSiluet("Kepala", Vector3.new(1.06, 1.12, 1.02), Color3.fromRGB(26, 28, 36), Enum.PartType.Ball)
		local topi = buatPartSiluet("TopiSiluet", Vector3.new(1.18, 0.34, 1.18), Color3.fromRGB(14, 16, 24))

		-- Rim light lembut agar siluet jelas terlihat berjalan di kejauhan dari arah rel
		local rim = Instance.new("PointLight")
		rim.Color = Color3.fromRGB(220, 200, 165)
		rim.Brightness = 0.95
		rim.Range = 14
		rim.Shadows = false
		rim.Parent = badan

		local function posisikanSiluet(posKaki, arahHadap, faseLangkah)
			local cfBase = CFrame.lookAt(posKaki, posKaki + arahHadap)
			local ayun = math.sin(faseLangkah) * math.rad(18)
			local bob = math.abs(math.sin(faseLangkah)) * 0.10

			badan.CFrame = cfBase * CFrame.new(0, 4.05 + bob, 0)
			kepala.CFrame = cfBase * CFrame.new(0, 5.85 + bob, 0)
			topi.CFrame = cfBase * CFrame.new(0, 6.42 + bob, 0)

			kakiKiri.CFrame = cfBase * CFrame.new(-0.38, 2.75 + bob, 0) * CFrame.Angles(ayun, 0, 0) * CFrame.new(0, -1.35, 0)
			kakiKanan.CFrame = cfBase * CFrame.new(0.38, 2.75 + bob, 0) * CFrame.Angles(-ayun, 0, 0) * CFrame.new(0, -1.35, 0)
			lenganKiri.CFrame = cfBase * CFrame.new(-1.08, 4.95 + bob, 0) * CFrame.Angles(-ayun * 0.7, 0, 0) * CFrame.new(0, -1.10, 0)
			lenganKanan.CFrame = cfBase * CFrame.new(1.08, 4.95 + bob, 0) * CFrame.Angles(ayun * 0.7, 0, 0) * CFrame.new(0, -1.10, 0)
		end

		-- Posisikan dulu di titikMulai sebelum masuk workspace & sebelum FireClient agar replikasi ke klien langsung tepat!
		local arahAwal = (titikLewat - titikMulai).Unit
		posisikanSiluet(titikMulai, Vector3.new(arahAwal.X, 0, arahAwal.Z).Unit, 0)
		siluet.Parent = hutanAwal

		-- Kirim cutscene zoom kamera dari kejauhan (posisi pemain) menatap sosok lewat di bawah lampu tiang
		-- Kumpulkan anggota yang tertinggal di pos ke area rel/biskuit saat layar gelap singkat sebelum cutscene diputar
		local durasiZoom = 4.8
		kunciKontrolRombongan(true)
		transisiGelapRombongan("tahan")
		task.wait(0.22)
		if not (klon and klon.Parent) then return end

		local titikBiskuit = (bungkusRumput and bungkusRumput:IsA("BasePart"))
			and Vector3.new(bungkusRumput.Position.X, math.max(bungkusRumput.Position.Y + 3.25, 0.2), bungkusRumput.Position.Z)
			or Vector3.new(pusatXSlot + 2.2, 0.2, -24.2)
		kumpulkanRombonganDekat(titikBiskuit, {
			daftarKandidat = {
				titikBiskuit + Vector3.new(-3.2, 0,  3.5),
				titikBiskuit + Vector3.new( 3.2, 0,  3.5),
				titikBiskuit + Vector3.new(-3.2, 0,  7.0),
				titikBiskuit + Vector3.new( 3.2, 0,  7.0),
				titikBiskuit + Vector3.new( 0.0, 0, -3.5),
			},
			sudahAmanFn = function(_, hrpP)
				return (Vector3.new(hrpP.Position.X, 0, hrpP.Position.Z) - Vector3.new(titikBiskuit.X, 0, titikBiskuit.Z)).Magnitude <= 26.0
			end,
			pandangTarget = titikMulai,
			raycastTanah = true,
			tetapTerkunci = true,
			jarakMinimal = 2.8,
		})
		task.wait(0.06)
		transisiGelapRombongan("buka")

		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "cutscene_zoom_siluet_ke_pos", {
				posKam = posKamSiluet,
				targetPart = badan,
				posAwal = titikMulai + Vector3.new(0, 4.3, 0),
				posAkhir = titikLewat + Vector3.new(0, 4.3, 0),
				durasi = durasiZoom,
			})
		end
		task.delay(durasiZoom + 0.5, function()
			kunciKontrolRombongan(false, 12, false)
			if klon and klon.Parent then
				munculkanSuratLuarPintu()
				kirimObjektifSemua("Periksa bagian luar pintu Pos KM 20.")
			end
		end)

		task.spawn(function()
			-- 1.0s setelah kamera mulai zoom dari jauh, karakter menyadari ada orang melintas di kejauhan
			task.delay(1.0, function()
				if klon and klon.Parent then
					kirimMonologSemua("Tunggu… itu siapa yang barusan lewat di dekat lampu sana?!")
				end
			end)
			task.delay(3.8, function()
				if klon and klon.Parent then
					kirimMonologSemua("Petugas Pos KM 20 semalam… atau orang lain?")
				end
			end)

			-- Sosok melintas pelan dari kiri ke kanan di bawah lampu tiang jauh lalu menghilang ke balik pepohonan arah pos
			local durasiLewat = 4.6
			local tA = 0
			local arahA = (titikLewat - titikMulai).Unit
			while tA < durasiLewat and klon and klon.Parent and siluet.Parent do
				local dt = task.wait(0.03)
				tA += dt
				local u = math.clamp(tA / durasiLewat, 0, 1)
				local posNow = titikMulai:Lerp(titikLewat, u)
				posisikanSiluet(posNow, Vector3.new(arahA.X, 0, arahA.Z).Unit, tA * 5.6)
			end

			-- Hapus permanen (sosok hanya melintas sekilas)
			if siluet and siluet.Parent then
				siluet:Destroy()
			end
		end)
	end

	-- 1. PERIKSA TEMPAT GERBONG BERHENTI (bungkus biskuit di rumput) -> 2. LIHAT SESEORANG BERJALAN KE POS
	if prBiskuit and prBiskuit:IsA("ProximityPrompt") then
		prBiskuit.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not sesi.bangunSelesai or sesi.biskuitDiperiksa then return end
			if not jarakValid(pemain, prBiskuit.Parent, 18) then return end
			sesi.biskuitDiperiksa = true
			prBiskuit.Enabled = false
			tampilkanPenandaLokasiGerbong(false)

			if sosokMdl and sosokMdl.Parent then
				sosokMdl:Destroy()
				sosokMdl = nil
				rootSosok = nil
			end

			kirimMonologSemua("Ini bungkus biskuitku. Di sini tadi aku turun. Terus gerbongnya ke mana?")
			task.delay(2.6, function()
				if klon and klon.Parent then
					kirimObjektifSemua("Kembali ke Pos KM 20.")
				end
			end)

			-- Langsung picu animasi zoom dari jauh yang memperlihatkan sosok penampakan berjalan menuju Pos KM 20
			task.delay(3.0, function()
				if klon and klon.Parent and not sesi.siluetPosTerpicu then
					jalankanSiluetKePos()
				end
			end)
		end)
	end

	local function mulaiAdeganBangun()
		local aktif = daftarAktif()
		if #aktif == 0 then return end

		-- Hilangkan gerbong BESERTA seluruh sisa bagian kereta (Kopler, TanggaGangDepan1..5, BatasAtasGerbong, rangkaian lain) saat layar masih gelap agar rel 100% bersih kosong!
		if gerbong and gerbong.Parent then
			for _, d in ipairs(gerbong:GetDescendants()) do
				if d:IsA("BasePart") then
					d.CFrame = d.CFrame + Vector3.new(0, -320, 0)
				elseif d:IsA("Light") or d:IsA("ProximityPrompt") or d:IsA("ParticleEmitter") then
					d.Enabled = false
				end
			end
		end
		if klon and klon.Parent then
			for _, namaSisa in ipairs({ "Kopler", "GerbongPenumpang2", "Lokomotif", "RangkaianDepanJauh" }) do
				local sisa = klon:FindFirstChild(namaSisa)
				if sisa then sisa:Destroy() end
			end
		end
		if hutanAwal and hutanAwal.Parent then
			for iT = 1, 5 do
				local tg = hutanAwal:FindFirstChild("TanggaGangDepan" .. iT)
				if tg then tg:Destroy() end
			end
			local batasAtas = hutanAwal:FindFirstChild("BatasAtasGerbong", true)
			if batasAtas then batasAtas:Destroy() end
		end
		aturSosokPenjaga(false)
		aturLampuPenampakan(false)
		local jamMdl = pos:FindFirstChild("JamAnalogPos")
		local mukaJam = jamMdl and jamMdl:FindFirstChild("MukaJam")
		local posDipan = kasur and kasur.Position or (pos:GetPivot().Position + Vector3.new(4, -1.5, 6.8))
		local posJam = mukaJam and mukaJam.Position or (posDipan + Vector3.new(-10.4, 7.0, 0))
		local posJendela = Vector3.new(posJam.X - 0.4, posJam.Y - 3.35, posJam.Z)
		local jarakJenTerdekat = 1e9
		for _, ch in ipairs(pos:GetChildren()) do
			if ch.Name == "JendelaDepan" and ch:IsA("BasePart") then
				local d = (ch.Position - posDipan).Magnitude
				if d < jarakJenTerdekat then
					jarakJenTerdekat = d
					posJendela = ch.Position
				end
			end
		end
		local lampuTiang = hutanAwal and hutanAwal:FindFirstChild("LampuTiangBelokan", true)

		-- Mulai cutscene bangun 05.30 dengan cahaya jingga senja (diterapkan per-rombongan di client)
		for _, p in ipairs(aktif) do
			remoteCerita:FireClient(p, "bangun_0530_mulai", {
				posJam = posJam,
				posJendela = posJendela,
				posDipan = posDipan,
				posPos = pos,
				lampuTiang = lampuTiang,
			})
		end

		local function selesaikanAdeganBangun()
			if sesi.bangunSelesai then return end
			sesi.bangunSelesai = true
			local aktifKini = daftarAktif()
			if senterMeja then
				senterMeja.Transparency = 1
				if plSenterMeja then plSenterMeja.Brightness = 0 end
			end
			local slotLuarIdx = 0
			local posLantaiAman = (lantaiPosRef and lantaiPosRef:IsA("BasePart"))
				and lantaiPosRef.Position
				or pos:GetPivot().Position
			for _, p in ipairs(aktifKini) do
				local kar = p.Character
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				if hrp then
					if not apakahDiDalamPos(p) then
						slotLuarIdx += 1
						local zSpasi = -4.2 + ((slotLuarIdx - 1) * 2.8)
						local titikAman = Vector3.new(posLantaiAman.X - 1.5, posLantaiAman.Y + 3.2, posLantaiAman.Z + zSpasi)
						hrp.CFrame = CFrame.lookAt(titikAman, Vector3.new(posLantaiAman.X - 8.0, titikAman.Y, titikAman.Z))
					end
					hrp.Anchored = false
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
				end
				if hum then
					hum.PlatformStand = false
					hum.WalkSpeed = 16
					hum.JumpPower = 50
					hum.JumpHeight = 7.2
				end
				remoteCerita:FireClient(p, "bangun_0530_selesai", {
					lampuTiang = lampuTiang,
					posPos = pos,
				})
			end

			if prKunci then
				prKunci.ActionText = sesi.pintuTerkunci and "Buka Pintu" or "Tutup Pintu"
				prKunci.ObjectText = "Pintu Pos"
				prKunci.Enabled = true
			end
			kirimObjektifSemua("Periksa keadaan di luar pos.")
		end
		sesi.selesaikanBangunCepat = selesaikanAdeganBangun

		task.delay(1.6, function()
			if sesi.bangunSelesai then return end
			kirimMonologSemua("Setengah enam… sore? Kok nggak ada yang bangunin aku?")
		end)

		-- Karakter di dalam pos bangun dari dipan dan mendekati jendela dengan jarak aman >= 2.7 studs
		task.delay(7.6, function()
			if sesi.bangunSelesai then return end
			local aktifKini = daftarAktif()
			if senterMeja then
				senterMeja.Transparency = 1
				if plSenterMeja then plSenterMeja.Brightness = 0 end
			end
			local idxDalam = 0
			local zOffsetsJendela = { -3.9, -1.2, 1.5, 4.2 }
			for _, p in ipairs(aktifKini) do
				local kar = p.Character
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				if hum then
					hum.PlatformStand = false
				end
				if hrp then
					idxDalam += 1
					hrp.Anchored = true
					local zOff = zOffsetsJendela[((idxDalam - 1) % #zOffsetsJendela) + 1]
					local berdiriPos = Vector3.new(posJendela.X + 2.8, posJendela.Y - 1.8, posJendela.Z + zOff)
					hrp.CFrame = CFrame.lookAt(berdiriPos, Vector3.new(posJendela.X - 6.0, berdiriPos.Y, posJendela.Z + zOff))
				end
				remoteCerita:FireClient(p, "bangun_0530_jendela", {
					posJendela = posJendela,
					posPos = pos,
				})
			end
			task.delay(0.6, function()
				if sesi.bangunSelesai then return end
				kirimMonologSemua("Tunggu… cahaya sama suara kereta yang lewat semalam itu beneran atau cuma mimpi? Kok di luar malah makin gelap, bukan subuh…")
			end)
		end)

		task.delay(14.8, function()
			if sesi.bangunSelesai then return end
			kirimMonologSemua("Jangan-jangan gerbongku… coba aku keluar cek keadaan dulu.")
		end)

		-- Lampu tiang menyala lagi, buka kontrol pemain & aktifkan "E — Buka Pintu"
		task.delay(19.2, selesaikanAdeganBangun)
	end

	local function baringkanPemainDiDipan(pemain, slotIdx)
		if not pemain or pemain.Parent ~= Players then return end
		if sesi.siapTidur[pemain.UserId] then return end
		sesi.siapTidur[pemain.UserId] = true

		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hum then
			hum:UnequipTools()
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			hum.PlatformStand = true
			local anim = hum:FindFirstChildOfClass("Animator")
			if anim then
				for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
					tr:Stop(0.1)
				end
			end
		end
		if hrp and kasur then
			hrp.Anchored = true
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			local zOff = (((slotIdx or 1) - 1) % 2 == 0) and -0.45 or 0.45
			-- Berbaring telentang rapi di atas kasur: kepala di BantalDipan (+X), wajah menghadap atas (+Y)
			local posTidur = kasur.Position + Vector3.new(0.45, 0.92, zOff)
			hrp.CFrame = CFrame.fromMatrix(posTidur, Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, -1, 0))
		end
		remoteCerita:FireClient(pemain, "berbaring_dipan", kasur and kasur.Position or Vector3.zero)
	end

	local function perbaruiTahapTidurSetelahSelimut()
		if sesi.tidurMulai or not sesi.selimutDiambil then return end
		if #daftarAktif() == 0 then return end
		if prKunci and prKunci:IsA("ProximityPrompt") then
			prKunci.ActionText = sesi.pintuTerkunci and "Buka Pintu" or "Tutup Pintu"
			prKunci.Enabled = true
		end
		if prDipan and prDipan:IsA("ProximityPrompt") then
			prDipan.ActionText = "Istirahat"
			prDipan.Enabled = true
		end
		kirimObjektifSemua(sesi.pintuTerkunci and "Istirahat di dipan." or "Tutup pintu pos dan istirahat di dipan.")
	end

	local function mulaiCutsceneTidurBersama()
		if sesi.tidurMulai then return end
		local aktif = daftarAktif()
		if #aktif == 0 then return end

		if true then
			sesi.tidurMulai = true
			if prDipan then prDipan.Enabled = false end
			if prKunci then prKunci.Enabled = false end
			local lemMdlT = pos:FindFirstChild("LemariSelimutPos")
			local pintuLT = lemMdlT and lemMdlT:FindFirstChild("PintuLemari")
			local prLemT = pintuLT and pintuLT:FindFirstChild("PromptCekLemari")
			if prLemT and prLemT:IsA("ProximityPrompt") then prLemT.Enabled = false end
			local selLT = lemMdlT and lemMdlT:FindFirstChild("SelimutLemari")
			if selLT and selLT.Parent then selLT:Destroy() end
			if not sesi.pintuTerkunci then
				sesi.pintuTerkunci = true
				gerakkanPintu(true)
				if prKunci then prKunci.ActionText = "Buka Pintu" end
			end
			for _, p in ipairs(aktif) do
				remoteCerita:FireClient(p, "status_menunggu_dipan", { aktif = false })
			end

			-- Letakkan senter di meja kecil
			if senterMeja then
				senterMeja.Transparency = 0
				if plSenterMeja then plSenterMeja.Brightness = 0.55 end
			end
			-- Baringkan pemain yang sudah di dalam pos; pemain yang masih di luar tetap di posisinya sampai adegan selesai
			local slotDalam = 0
			for _, p in ipairs(aktif) do
				if apakahDiDalamPos(p) then
					sesi.diLuarSaatTidur[p.UserId] = false
					slotDalam += 1
					baringkanPemainDiDipan(p, slotDalam)
				else
					sesi.diLuarSaatTidur[p.UserId] = true
					local kar = p.Character
					local hum = kar and kar:FindFirstChildOfClass("Humanoid")
					local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
					if hum then
						hum:UnequipTools()
						hum.WalkSpeed = 0
						hum.JumpPower = 0
						hum.JumpHeight = 0
					end
					if hrp then
						hrp.Anchored = true
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.AssemblyAngularVelocity = Vector3.zero
					end
				end
			end

			-- Tampilkan selimut berdarah menutupi kasur saat tidur
			local selDipan = pos:FindFirstChild("SelimutDipanBerdarah")
			if selDipan then
				for _, bp in ipairs(selDipan:GetDescendants()) do
					if bp:IsA("BasePart") then bp.Transparency = 0 end
				end
			end

			-- Cutscene ketindihan (penglihatan samar-samar tidak bisa bergerak) + cahaya lampu kereta melintas di jendela pos!
			local posDipan = kasur and kasur.Position or (pos:GetPivot().Position + Vector3.new(4, -1.5, 6.8))
			local jendDepan = pos:FindFirstChild("JendelaDepan")
			local posJen = jendDepan and jendDepan.Position or (posDipan + Vector3.new(-10.8, 3.6, 0))
			for _, p in ipairs(aktif) do
				remoteCerita:FireClient(p, "cutscene_ketindihan_kereta", {
					posDipan = posDipan,
					posJendela = posJen,
				})
			end

			-- Sorot cahaya lampu kereta yang JELAS & TERANG menyapu luar jendela menembus dinding & plafon pos (t = 9.7s -> 14.6s, setelah teks layar gelap selesai dibaca)
			task.delay(9.7, function()
				if not (klon and klon.Parent) then return end
				local sorotKereta = Instance.new("Part")
				sorotKereta.Name = "CahayaKeretaKetindihan"
				sorotKereta.Shape = Enum.PartType.Ball
				sorotKereta.Size = Vector3.new(1.0, 1.0, 1.0)
				sorotKereta.Transparency = 1
				sorotKereta.Anchored = true
				sorotKereta.CanCollide = false
				sorotKereta.CFrame = CFrame.new(posJen.X - 6.5, posJen.Y + 0.4, posJen.Z - 26.0) * CFrame.Angles(0, math.rad(-90), 0)
				sorotKereta.Parent = hutanAwal

				local sp = Instance.new("SpotLight")
				sp.Face = Enum.NormalId.Front
				sp.Angle = 72
				sp.Range = 60
				sp.Brightness = 14.0
				sp.Color = Color3.fromRGB(255, 242, 206)
				sp.Shadows = false
				sp.Parent = sorotKereta

				local pl = Instance.new("PointLight")
				pl.Range = 36
				pl.Brightness = 4.5
				pl.Color = Color3.fromRGB(255, 236, 192)
				pl.Shadows = false
				pl.Parent = sorotKereta

				TweenService:Create(sorotKereta, TweenInfo.new(4.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					CFrame = CFrame.new(posJen.X - 6.5, posJen.Y + 0.4, posJen.Z + 26.0) * CFrame.Angles(0, math.rad(-90), 0),
				}):Play()

				task.delay(5.1, function()
					if sorotKereta and sorotKereta.Parent then
						sorotKereta:Destroy()
					end
				end)
			end)

			-- Setelah mata menutup rapat ke layar gelap (1.1s), pindahkan anggota yang sempat berada di luar ke dalam Pos KM 20 dengan jarak aman
			task.delay(1.1, function()
				if not (klon and klon.Parent) then return end
				local basePos, slotsPos = ambilTitikDalamPos()
				kumpulkanRombonganDekat(basePos, {
					daftarKandidat = slotsPos,
					sudahAmanFn = function(pArg)
						return apakahDiDalamPos(pArg)
					end,
					pandangTarget = kasur and kasur.Position or basePos,
					raycastTanah = false,
					tetapTerkunci = true,
					jarakMinimal = 2.6,
				})
				for _, pAng in ipairs(daftarAktif()) do
					local hrpA = pAng.Character and pAng.Character:FindFirstChild("HumanoidRootPart")
					if hrpA then hrpA.Anchored = true end
				end
			end)

			-- Setelah teks layar gelap tidur & ketindihan selesai (7.8s), mulai masuk fase ketindihan visual
			task.delay(8.0, function()
				if klon and klon.Parent then
					kirimMonologSemua("Ughh… badanku berat banget… nggak bisa gerak sama sekali…")
				end
			end)
			task.delay(12.2, function()
				if klon and klon.Parent then
					kirimMonologSemua("Cahaya apa itu yang lewat di luar jendela…? Suara kereta…?!")
				end
			end)
			task.delay(16.4, function()
				if klon and klon.Parent then
					kirimMonologSemua("Hhh… mataku berat banget… aku ketiduran lagi…")
				end
			end)

			-- Setelah cahaya pergi, mata kembali gelap + teks "Aku pun bangun setelah mengalami hal buruk semalam…" selesai dibaca (22.6s) -> bangun pukul 17.30
			task.delay(22.6, function()
				if selDipan and selDipan.Parent then
					for _, bp in ipairs(selDipan:GetDescendants()) do
						if bp:IsA("BasePart") then bp.Transparency = 1 end
					end
				end
				mulaiAdeganBangun()
			end)
		end
	end

	sesi.cekSemuaSiapTidur = perbaruiTahapTidurSetelahSelimut
	sesi.lepasTeleponJika = function(pemainKeluar)
		if not pemainKeluar then return end
		local uidK = pemainKeluar.UserId
		if sesi.teleponDipakaiSet then
			sesi.teleponDipakaiSet[uidK] = nil
		end
		if sesi.sedangPanggilPemain then
			sesi.sedangPanggilPemain[uidK] = nil
		end
		if sesi.teleponDipakaiSet and next(sesi.teleponDipakaiSet) == nil then
			aturGagang(false)
		end
	end

	local lastPintuPosAt = 0
	if prKunci and prKunci:IsA("ProximityPrompt") then
		prKunci.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not sesi.basaBasiSelesai and not sesi.bangunSelesai then return end
			if not jarakValid(pemain, prKunci.Parent, 18) then return end
			if sesi.tidurMulai and not sesi.bangunSelesai then return end
			local nowP = os.clock()
			if (nowP - lastPintuPosAt) < 0.45 then return end
			lastPintuPosAt = nowP

			if not sesi.pintuTerkunci then
				-- Tutup pintu pos
				sesi.pintuTerkunci = true
				gerakkanPintu(true)
				prKunci.ActionText = "Buka Pintu"
				if sesi.basaBasiSelesai and not sesi.tidurMulai then
					if sesi.jumpscareJendelaSelesai then
						local uidK = pemain.UserId
						if sesi.selimutDiambilPemain[uidK] and not sesi.siapTidurKedua[uidK] then
							kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
						elseif not sesi.selimutDiambilPemain[uidK] and not sesi.sedangCekLemariPemain[uidK] then
							kirimObjektifPemain(pemain, "Cek lemari bawah di dalam pos untuk mengambil selimut.", true)
						end
					elseif sesi.siapBasaBasiPemain[pemain.UserId] and not sesi.siapTidurAwal[pemain.UserId] then
						kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
					end
				end
			else
				-- Buka pintu pos
				sesi.pintuTerkunci = false
				gerakkanPintu(false)
				prKunci.ActionText = "Tutup Pintu"
				if sesi.jumpscareJendelaSelesai and not sesi.tidurMulai then
					local uidK = pemain.UserId
					if sesi.selimutDiambilPemain[uidK] and not sesi.siapTidurKedua[uidK] then
						kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
					elseif not sesi.selimutDiambilPemain[uidK] and not sesi.sedangCekLemariPemain[uidK] then
						kirimObjektifPemain(pemain, "Cek lemari bawah di dalam pos untuk mengambil selimut.", true)
					end
				end
				if sesi.bangunSelesai and not sesi.gerbongHilangDisadari then
					sesi.gerbongHilangDisadari = true
					if prBiskuit then prBiskuit.Enabled = false end
					local sndD = lampuTiangBelok and lampuTiangBelok:FindFirstChild("SuaraDengungLampu")
					if sndD and sndD:IsA("Sound") then sndD:Play() end
					kirimObjektifSemua("Cek rel dari dekat lampu tiang.")

					-- Tunggu pemain berjalan keluar dan berdiri di dekat lampu tiang dekat pos, baru menyadari kereta hilang & curiga semalam mimpi
					local posLampuCek = (lampuTiangBelok and lampuTiangBelok:IsA("BasePart"))
						and lampuTiangBelok.Position
						or Vector3.new(pusatXSlot + 11.5, 4.0, -243.4)
					task.spawn(function()
						while klon and klon.Parent and not sesi.sadarDiLampu and not sesi.biskuitDiperiksa do
							local aktif = daftarAktif()
							if #aktif == 0 then return end
							for _, p in ipairs(aktif) do
								local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
								if hrp then
									local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(posLampuCek.X, 0, posLampuCek.Z)).Magnitude
									if d <= 16.0 then
										sesi.sadarDiLampu = true
										break
									end
								end
							end
							if sesi.sadarDiLampu then break end
							task.wait(0.2)
						end

						if not (klon and klon.Parent) or sesi.biskuitDiperiksa then return end

						-- Kumpulkan anggota yang masih tertinggal di dalam Pos KM 20 ke dekat lampu tiang saat transisi layar gelap sebelum zoom rel kosong
						local posKamRel = Vector3.new(pusatXSlot + 9.5, 3.0, -236.0)
						local posBekasGerbong = bungkusRumput and (bungkusRumput.Position + Vector3.new(-4.0, 2.2, 0)) or Vector3.new(pusatXSlot + 2.0, 0.2, -24.2)
						kunciKontrolRombongan(true)
						transisiGelapRombongan("tahan")
						task.wait(0.22)
						if not (klon and klon.Parent) then return end

						kumpulkanRombonganDekat(posLampuCek, {
							daftarKandidat = {
								Vector3.new(pusatXSlot + 14.5, 0.2, posLampuCek.Z + 1.5),
								Vector3.new(pusatXSlot + 17.8, 0.2, posLampuCek.Z + 1.5),
								Vector3.new(pusatXSlot + 14.5, 0.2, posLampuCek.Z + 5.0),
								Vector3.new(pusatXSlot + 17.8, 0.2, posLampuCek.Z + 5.0),
								Vector3.new(pusatXSlot + 11.2, 0.2, posLampuCek.Z + 5.0),
							},
							sudahAmanFn = function(_, hrpP)
								return (Vector3.new(hrpP.Position.X, 0, hrpP.Position.Z) - Vector3.new(posLampuCek.X, 0, posLampuCek.Z)).Magnitude <= 18.0
							end,
							pandangTarget = posBekasGerbong,
							raycastTanah = true,
							tetapTerkunci = true,
							jarakMinimal = 2.8,
						})
						task.wait(0.06)
						transisiGelapRombongan("buka")

						for _, p in ipairs(daftarAktif()) do
							remoteCerita:FireClient(p, "cutscene_zoom_rel_kosong", {
								posKam = posKamRel,
								posTarget = posBekasGerbong,
							})
						end

						kirimMonologSemua("Lho… keretanya hilang?! Relnya kosong semua…")
						task.delay(4.4, function()
							if klon and klon.Parent and not sesi.biskuitDiperiksa then
								if prBiskuit then prBiskuit.Enabled = true end
								tampilkanPenandaLokasiGerbong(true)
								kirimObjektifSemua("Periksa tempat gerbong berhenti.")
							end
							kunciKontrolRombongan(false, 12, false)
						end)
						task.delay(4.6, function()
							if klon and klon.Parent and not sesi.biskuitDiperiksa then
								kirimMonologSemua("Jangan-jangan suara kereta tadi malam beneran dan bukan mimpi…")
							end
						end)
						task.delay(9.6, function()
							if klon and klon.Parent and not sesi.biskuitDiperiksa then
								kirimMonologSemua("Kenapa petugas Pos KM 20 yang aku temuin semalam tidak membanguniku pada jam 5.30?!")
							end
						end)
						task.delay(15.2, function()
							if klon and klon.Parent and not sesi.biskuitDiperiksa then
								kirimMonologSemua("Untuk sekarang lebih baik aku mengecek dulu.")
							end
						end)
					end)
				elseif sesi.basaBasiSelesai and not sesi.tidurMulai then
					if sesi.sedangJumpscareJendela then
						-- Pastikan dinding anti-iseng BatasPosSebelumLampu sudah dihapus (penting saat admin melompat langsung ke Bab 5 lewat ADMIN TB!)
						sesi.sudahLewatLampuAwal = true
						if batasPosFolder and batasPosFolder.Parent then
							batasPosFolder:Destroy()
						end
						if sesi.siapPicuLampuSetelahJumpscare then
							kirimObjektifSemua("Periksa sekitar lampu.")
						end
					elseif sesi.siapBasaBasiPemain[pemain.UserId] and not sesi.siapTidurAwal[pemain.UserId] then
						kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
					end
				end
			end
		end)
	end

	local function baringkanPemainDiDipanMenunggu(pemain, slotIdx)
		if not pemain or pemain.Parent ~= Players then return end
		local kar = pemain.Character
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if hum then
			hum:UnequipTools()
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			hum.PlatformStand = true
			local anim = hum:FindFirstChildOfClass("Animator")
			if anim then
				for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
					tr:Stop(0.1)
				end
			end
		end
		if hrp and kasur then
			hrp.Anchored = true
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			local slotOffsets = {
				Vector3.new(0.45, 0.92, -0.55),
				Vector3.new(0.45, 0.92,  0.55),
				Vector3.new(-0.35, 0.92, -0.55),
				Vector3.new(-0.35, 0.92,  0.55),
			}
			local off = slotOffsets[((slotIdx or 1) - 1) % #slotOffsets + 1]
			local posTidur = kasur.Position + off
			hrp.CFrame = CFrame.fromMatrix(posTidur, Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, -1, 0))
		end
		remoteCerita:FireClient(pemain, "berbaring_dipan", kasur and kasur.Position or Vector3.zero)
	end

	local function hitungSiapTidurAwal()
		local aktif = daftarAktif()
		local total = #aktif
		local siap = 0
		for _, p in ipairs(aktif) do
			if sesi.siapTidurAwal[p.UserId] then
				siap += 1
			end
		end
		return siap, total, aktif
	end

	local function mulaiAdeganTidurPertamaBersama()
		if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
		sesi.sedangJumpscareJendela = true
		sesi.siapPicuLampuSetelahJumpscare = false
		if prCatatan then prCatatan.Enabled = false end
		if prTel then prTel.Enabled = false end
		if prDipan then prDipan.Enabled = false end
		if prKunci then prKunci.Enabled = false end
		if not sesi.pintuTerkunci then
			sesi.pintuTerkunci = true
			gerakkanPintu(true)
			if prKunci then prKunci.ActionText = "Buka Pintu" end
		end
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "status_menunggu_dipan", { aktif = false })
		end

		task.spawn(function()
			if not (klon and klon.Parent) then return end

			-- Pilih JendelaDepan yang paling sejajar dengan LampuTiangBelokan agar pandangan menembus kaca langsung lurus ke bawah lampu
			local posLampu = (lampuTiangBelok and lampuTiangBelok:IsA("BasePart"))
				and lampuTiangBelok.Position
				or Vector3.new(pusatXSlot + 11.5, 4.0, -243.4)
			local posJen = Vector3.new(pusatXSlot + 71.6, 2.25, -246.7)
			local jarakMinZ = 1e9
			for _, ch in ipairs(pos:GetChildren()) do
				if ch.Name == "JendelaDepan" and ch:IsA("BasePart") then
					local dz = math.abs(ch.Position.Z - posLampu.Z)
					if dz < jarakMinZ then
						jarakMinZ = dz
						posJen = ch.Position
					end
				end
			end

			-- Tahap 1: Redupkan layar sebentar & tahan gerak seluruh anggota sebelum memindahkan yang di luar / berbaring ke titik berdiri aman di dalam pos
			transisiGelapRombongan("tahan")
			task.wait(0.20)
			if not (klon and klon.Parent) then return end
			for _, p in ipairs(daftarAktif()) do
				local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum:UnequipTools()
					hum.PlatformStand = false
					hum.WalkSpeed = 0
					hum.JumpPower = 0
					hum.JumpHeight = 0
				end
			end

			-- Tahap 2: Saat layar gelap (sebelum penampakan muncul), posisikan anggota yang di luar ATAU yang sedang berbaring menunggu di dipan ke titik berdiri aman di dalam pos
			local posLantaiAman = (lantaiPosRef and lantaiPosRef:IsA("BasePart"))
				and lantaiPosRef.Position
				or Vector3.new(pusatXSlot + 79.6, -2.5, -240.0)
			local offsetAmanPos = {
				Vector3.new(-3.8, 3.2, -3.8),
				Vector3.new(-3.8, 3.2,  0.0),
				Vector3.new(-3.8, 3.2,  3.8),
				Vector3.new(-1.2, 3.2, -6.4),
				Vector3.new(-1.2, 3.2,  0.0),
				Vector3.new(-1.2, 3.2, -3.2),
			}
			local aktifKini = daftarAktif()
			local posisiTerpakai = {}
			for _, p in ipairs(aktifKini) do
				local hrpP = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrpP and apakahDiDalamPos(p) and not hrpP.Anchored then
					table.insert(posisiTerpakai, hrpP.Position)
				end
			end

			local function pilihTitikAmanDalamPos()
				local kandidatTerbaik = posLantaiAman + offsetAmanPos[1]
				local jarakMinTerbaik = -1
				for _, off in ipairs(offsetAmanPos) do
					local cand = posLantaiAman + off
					local minD = 1e9
					for _, terpakai in ipairs(posisiTerpakai) do
						local d = (Vector3.new(cand.X, 0, cand.Z) - Vector3.new(terpakai.X, 0, terpakai.Z)).Magnitude
						if d < minD then minD = d end
					end
					if minD >= 2.6 then
						return cand
					end
					if minD > jarakMinTerbaik then
						jarakMinTerbaik = minD
						kandidatTerbaik = cand
					end
				end
				return kandidatTerbaik
			end

			for _, p in ipairs(aktifKini) do
				local kar = p.Character
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				if hrp and (not apakahDiDalamPos(p) or hrp.Anchored or sesi.siapTidurAwal[p.UserId]) then
					local titikAman = pilihTitikAmanDalamPos()
					table.insert(posisiTerpakai, titikAman)
					pcall(function() p:RequestStreamAroundAsync(titikAman, 2) end)
					if hum then
						hum.Sit = false
						hum.PlatformStand = false
						hum.WalkSpeed = 0
						hum.JumpPower = 0
						hum.JumpHeight = 0
					end
					hrp.Anchored = false
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.lookAt(titikAman, Vector3.new(posJen.X, titikAman.Y, posJen.Z))
				end
			end

					-- Gunakan model Begu Ganjang dari Blender (ReplicatedStorage.BeguGanjang_Penampakan) untuk jumpscare pertama di bawah lampu tiang luar Pos KM 20!
					local xS = posLampu.X - 0.5
					local zS = posLampu.Z + 1.2
					local yKaki = -3.06
					local rayP = RaycastParams.new()
					rayP.FilterType = Enum.RaycastFilterType.Exclude
					rayP.FilterDescendantsInstances = { pos }
					local hitTanah = workspace:Raycast(Vector3.new(xS, 5, zS), Vector3.new(0, -25, 0), rayP)
					if hitTanah then
						yKaki = hitTanah.Position.Y
					end

					-- Sudut pandang pemain dari dalam Pos KM 20 menghadap ke luar jendela depan ke arah Begu Ganjang (desain Ruang Bawah Tanah) di bawah lampu tiang
					local posKam = Vector3.new(posJen.X + 2.5, 2.85, posJen.Z + 1.15)
					local posLihat = Vector3.new(xS, yKaki + 9.2, zS)

					local sosokPetugas = siapkanSosokJendelaPreload()
					if sosokPetugas and sosokPetugas.Parent then
						local cf1, sz1 = sosokPetugas:GetBoundingBox()
						local minFootY = cf1.Position.Y - sz1.Y * 0.5
						local bottomOffset = minFootY - sosokPetugas:GetPivot().Position.Y
						local floatY = yKaki - bottomOffset - 0.06
						local targetPos = Vector3.new(xS, floatY, zS)
						local lookTarget = Vector3.new(posKam.X, floatY, posKam.Z)
						sosokPetugas:PivotTo(CFrame.lookAt(targetPos, lookTarget))

						local arahKeKam = Vector3.new(posKam.X - xS, 0, posKam.Z - zS)
						local fwdUnit = (arahKeKam.Magnitude > 0.1) and arahKeKam.Unit or Vector3.new(1, 0, 0)
						local rightUnit = fwdUnit:Cross(Vector3.new(0, 1, 0)).Unit
						local sorotDepan = sosokPetugas:FindFirstChild("SorotDepanBeguGanjang")
						if sorotDepan and sorotDepan:IsA("BasePart") then
							local posSorot = Vector3.new(xS, yKaki + 14.5, zS) + fwdUnit * 1.6 + rightUnit * 2.8
							sorotDepan.CFrame = CFrame.lookAt(posSorot, Vector3.new(xS, yKaki + 9.8, zS))
						end
						local auraHolder = sosokPetugas:FindFirstChild("AuraBayanganHolder")
						if auraHolder and auraHolder:IsA("BasePart") then
							auraHolder.CFrame = CFrame.new(xS, yKaki + 1.2, zS)
						end
						for _, d in ipairs(sosokPetugas:GetDescendants()) do
							if d:IsA("Light") or d:IsA("Highlight") or d:IsA("ParticleEmitter") then
								d.Enabled = true
							end
						end
						sesi.sosokJendelaPreload = nil
						-- Beri 0.10 detik agar posisi baru tereplikasi mulus ke semua klien sebelum kamera melesat ke jendela!
						task.wait(0.10)
					end

					-- Helper: Redupkan lampu sekitar pos & pendekkan sorot lampu tiang agar pohon/rumput samar dan sorot lampu hanya menyentuh tepi asap kepala/bahu
					local function aturModeLampuJumpscare(aktif)
						local lentera = pos:FindFirstChild("LenteraSerambi")
						local plLentera = lentera and lentera:FindFirstChildOfClass("PointLight")
						if plLentera then
							plLentera.Brightness = aktif and 0.72 or 1.25
							plLentera.Range = 24
						end
						local lampuDalam = pos:FindFirstChild("LampuDalamPos")
						local plDalam = lampuDalam and lampuDalam:FindFirstChildOfClass("PointLight")
						if plDalam then
							plDalam.Brightness = aktif and 0.48 or 0.72
							plDalam.Range = 22
						end
						if lampuTiangBelok and lampuTiangBelok:IsA("BasePart") then
							local attBawah = lampuTiangBelok:FindFirstChild("AttVolBawah")
							local beamVol = lampuTiangBelok:FindFirstChild("SorotVolumetrikLampu")
							local spTiang = lampuTiangBelok:FindFirstChildOfClass("SpotLight")
							local plTiang = lampuTiangBelok:FindFirstChildOfClass("PointLight")
							local bbTiang = lampuTiangBelok:FindFirstChild("TitikCahayaJauh")
							if aktif then
								if attBawah and attBawah:IsA("Attachment") then
									attBawah.Position = Vector3.new(-0.35, -7.80, 0.85)
								end
								if beamVol and beamVol:IsA("Beam") then
									beamVol.Width0 = 0.85
									beamVol.Width1 = 4.80
									beamVol.Transparency = NumberSequence.new({
										NumberSequenceKeypoint.new(0, 0.44),
										NumberSequenceKeypoint.new(0.68, 0.74),
										NumberSequenceKeypoint.new(1, 1.0),
									})
								end
								if spTiang then
									spTiang.Brightness = 1.25
									spTiang.Range = 16.5
									spTiang.Angle = 48
								end
								if plTiang then
									plTiang.Brightness = 0.82
									plTiang.Range = 14.5
								end
								if bbTiang and bbTiang:IsA("BillboardGui") then
									bbTiang.Brightness = 0.90
								end
							else
								lampuTiangBelok.Material = Enum.Material.Neon
								lampuTiangBelok.Color = Color3.fromRGB(255, 214, 118)
								if attBawah and attBawah:IsA("Attachment") then
									attBawah.Position = Vector3.new(0, -16.50, 0)
								end
								if beamVol and beamVol:IsA("Beam") then
									beamVol.Enabled = true
									beamVol.Width0 = 0.90
									beamVol.Width1 = 11.50
									beamVol.Transparency = NumberSequence.new({
										NumberSequenceKeypoint.new(0, 0.38),
										NumberSequenceKeypoint.new(0.7, 0.72),
										NumberSequenceKeypoint.new(1, 1.0),
									})
								end
								if spTiang then
									spTiang.Enabled = true
									spTiang.Brightness = 1.65
									spTiang.Range = 48.0
									spTiang.Angle = 72.0
								end
								if plTiang then
									plTiang.Enabled = true
									plTiang.Brightness = 1.15
									plTiang.Range = 30.0
								end
								if bbTiang and bbTiang:IsA("BillboardGui") then
									bbTiang.Enabled = true
									bbTiang.Brightness = 1.15
								end
							end
						end
					end

					local function setKedipLampuTiangPendek(nyala, terangSekilas)
						if not (lampuTiangBelok and lampuTiangBelok:IsA("BasePart")) then return end
						local beamVol = lampuTiangBelok:FindFirstChild("SorotVolumetrikLampu")
						local spTiang = lampuTiangBelok:FindFirstChildOfClass("SpotLight")
						local plTiang = lampuTiangBelok:FindFirstChildOfClass("PointLight")
						local bbTiang = lampuTiangBelok:FindFirstChild("TitikCahayaJauh")
						if nyala then
							lampuTiangBelok.Material = Enum.Material.Neon
							lampuTiangBelok.Color = Color3.fromRGB(255, 214, 118)
							if beamVol and beamVol:IsA("Beam") then beamVol.Enabled = true end
							if spTiang then
								spTiang.Enabled = true
								spTiang.Brightness = terangSekilas and 1.45 or 1.05
							end
							if plTiang then
								plTiang.Enabled = true
								plTiang.Brightness = terangSekilas and 0.95 or 0.68
							end
							if bbTiang and bbTiang:IsA("BillboardGui") then
								bbTiang.Enabled = true
								bbTiang.Brightness = terangSekilas and 1.05 or 0.78
							end
						else
							lampuTiangBelok.Material = Enum.Material.SmoothPlastic
							lampuTiangBelok.Color = Color3.fromRGB(58, 52, 46)
							if beamVol and beamVol:IsA("Beam") then beamVol.Enabled = false end
							if spTiang then spTiang.Brightness = 0.04 end
							if plTiang then plTiang.Brightness = 0.03 end
							if bbTiang and bbTiang:IsA("BillboardGui") then bbTiang.Enabled = false end
						end
					end

					aturModeLampuJumpscare(true)
					aturLampuPenampakan(false)
					setKedipLampuTiangPendek(true, false)

					-- Langsung hadapkan kamera ke jendela & ledakkan suara jumpscare kencang + sosok Begu Ganjang sudah spawn 0ms tanpa delay!
					for _, p in ipairs(daftarAktif()) do
						local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum.WalkSpeed = 0
							hum.JumpPower = 0
							hum.JumpHeight = 0
						end
						remoteCerita:FireClient(p, "cutscene_sosok_jendela_mulai", {
							posKam = posKam,
							posLihat = posLihat,
							jumpscare = true,
							fovTarget = 32,
							modelSosok = sosokPetugas,
							lampuTiang = lampuTiangBelok,
						})
					end

					-- Reaksi karakter muncul setelah lampu menyala kembali dan sosok menghilang

					-- Saat lampu berkedip singkat, beri kilas rim samar sejenak (0.22s) lalu tenggelam lagi dalam bayangan gelap (tidak spoiler wujud ruang bawah!)
					task.wait(0.45)
					if not (klon and klon.Parent) then return end
					setKedipLampuTiangPendek(false, false)
					if sosokPetugas and sosokPetugas.Parent then
						local spBahu = sosokPetugas:FindFirstChild("SorotTepiBahu", true)
						local plW = sosokPetugas:FindFirstChild("SorotWajahBeguB5", true)
						if spBahu and spBahu:IsA("SpotLight") then spBahu.Brightness = 0.06 end
						if plW and plW:IsA("PointLight") then plW.Brightness = 0.02 end
					end
					task.wait(0.09)
					if not (klon and klon.Parent) then return end
					setKedipLampuTiangPendek(true, true)
					if sosokPetugas and sosokPetugas.Parent then
						local spBahu = sosokPetugas:FindFirstChild("SorotTepiBahu", true)
						local plW = sosokPetugas:FindFirstChild("SorotWajahBeguB5", true)
						if spBahu and spBahu:IsA("SpotLight") then spBahu.Brightness = 1.35 end
						if plW and plW:IsA("PointLight") then plW.Brightness = 0.55 end
					end
					task.wait(0.22)
					if not (klon and klon.Parent) then return end
					setKedipLampuTiangPendek(false, false)
					if sosokPetugas and sosokPetugas.Parent then
						local spBahu = sosokPetugas:FindFirstChild("SorotTepiBahu", true)
						local plW = sosokPetugas:FindFirstChild("SorotWajahBeguB5", true)
						if spBahu and spBahu:IsA("SpotLight") then spBahu.Brightness = 0.06 end
						if plW and plW:IsA("PointLight") then plW.Brightness = 0.02 end
					end
					task.wait(0.09)
					if not (klon and klon.Parent) then return end
					setKedipLampuTiangPendek(true, false)
					if sosokPetugas and sosokPetugas.Parent then
						local spBahu = sosokPetugas:FindFirstChild("SorotTepiBahu", true)
						local plW = sosokPetugas:FindFirstChild("SorotWajahBeguB5", true)
						if spBahu and spBahu:IsA("SpotLight") then spBahu.Brightness = 0.62 end
						if plW and plW:IsA("PointLight") then plW.Brightness = 0.25 end
					end
					task.wait(2.35)

					-- Fase 4: Kedipan singkat lalu sosok menghilang + sisakan denging pendek sebelum suara hutan kembali
					setKedipLampuTiangPendek(false, false)
					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "cutscene_sosok_jendela_hilang", {
							posKam = posKam,
							posLihat = posLihat,
							fovTarget = 32,
						})
					end
					task.wait(0.16)
					setKedipLampuTiangPendek(true, false)
					if sosokPetugas and sosokPetugas.Parent then
						local sisaAsap = sosokPetugas:FindFirstChild("AuraBayanganHolder")
						if sisaAsap then
							sisaAsap.Parent = pos
							for _, dAsap in ipairs(sisaAsap:GetDescendants()) do
								if dAsap:IsA("ParticleEmitter") then
									dAsap.Enabled = false
								elseif dAsap:IsA("Attachment") then
									TweenService:Create(dAsap, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
										Position = dAsap.Position + Vector3.new(0, 0.8, 2.6),
									}):Play()
								elseif dAsap:IsA("ImageLabel") and dAsap.Name == "Awan" then
									TweenService:Create(dAsap, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
										ImageTransparency = 1,
									}):Play()
								end
							end
							game:GetService("Debris"):AddItem(sisaAsap, 1.6)
						end
						sosokPetugas:Destroy()
					end
					task.wait(0.85)
					kirimMonologSemua("Astaga… tadi ada yang berdiri di bawah lampu.")
					task.wait(3.2)

					-- Kembalikan pencahayaan normal, kamera & kontrol pemain, buka batas keluar pos, lalu arahkan pemain mengecek ke lampu tiang
					aturModeLampuJumpscare(false)
					aturLampuPenampakan(false)
					sesi.sudahLewatLampuAwal = true
					sesi.siapPicuLampuSetelahJumpscare = true
					aturBatasKeluarPosSebelumTidur(false)
					if batasPosFolder and batasPosFolder.Parent then
						batasPosFolder:Destroy()
					end
					if prKunci and prKunci:IsA("ProximityPrompt") then
						prKunci.ActionText = sesi.pintuTerkunci and "Buka Pintu" or "Tutup Pintu"
						prKunci.Enabled = true
					end
					for _, p in ipairs(daftarAktif()) do
						local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum.WalkSpeed = 16
							hum.JumpPower = 50
							hum.JumpHeight = 7.2
						end
						remoteCerita:FireClient(p, "cutscene_sosok_jendela_selesai", {
							lampuTiang = lampuTiangBelok,
						})
					end

					kirimObjektifSemua("Periksa sekitar lampu tiang.")

					-- Tampilkan penanda 3D di dekat lampu tiang belokan agar pemain langsung tahu arahnya
					local penandaLampu = nil
					if lampuTiangBelok and lampuTiangBelok:IsA("BasePart") then
						local bb = Instance.new("BillboardGui")
						bb.Name = "PenandaCekLampu"
						bb.Size = UDim2.fromOffset(175, 42)
						bb.StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = 260
						bb.LightInfluence = 0
						bb.Parent = lampuTiangBelok

						local bg = Instance.new("Frame")
						bg.Size = UDim2.fromScale(1, 1)
						bg.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
						bg.BackgroundTransparency = 0.22
						bg.BorderSizePixel = 0
						bg.Parent = bb

						local corner = Instance.new("UICorner")
						corner.CornerRadius = UDim.new(0, 8)
						corner.Parent = bg

						local stroke = Instance.new("UIStroke")
						stroke.Color = Color3.fromRGB(245, 194, 98)
						stroke.Thickness = 1.6
						stroke.Transparency = 0.15
						stroke.Parent = bg

						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.new(1, -12, 1, 0)
						lbl.Position = UDim2.fromOffset(6, 0)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 13
						lbl.TextColor3 = Color3.fromRGB(255, 224, 152)
						lbl.TextStrokeTransparency = 0.4
						lbl.Text = "◆  Cek Dekat Lampu"
						lbl.Parent = bg

						penandaLampu = bb
					end

					-- Tunggu setelah jumpscare selesai hingga ada pemain keluar pos dan berjalan mendekati lampu tiang
					local sampaiLampu = false
					while klon and klon.Parent and not sampaiLampu do
						if sesi.siapPicuLampuSetelahJumpscare then
							local aktif = daftarAktif()
							if #aktif == 0 then return end
							for _, p in ipairs(aktif) do
								local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
								if hrp then
									local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(posLampu.X, 0, posLampu.Z)).Magnitude
									if d <= 14.0 then
										sampaiLampu = true
										break
									end
								end
							end
						end
						if sampaiLampu then break end
						task.wait(0.18)
					end

					if penandaLampu and penandaLampu.Parent then
						penandaLampu:Destroy()
					end
					if not (klon and klon.Parent) then return end

					-- Animasi kamera melihat ke KANAN -> KIRI -> kembali ke KANAN saat Petugas datang; kumpulkan teman yang tertinggal di dekat lampu saat layar gelap singkat
					local posKamDialog = Vector3.new(pusatXSlot + 23.2, 3.6, posLampu.Z + 3.2)
					local lihatKananMenara = Vector3.new(pusatXSlot - 16.0, 2.2, posLampu.Z - 26.0) -- Kanan kamera = arah jalur Menara Sinyal di seberang rel
					local lihatKiriRel = Vector3.new(pusatXSlot + 0.0, 1.8, posLampu.Z + 36.0) -- Kiri kamera (+Z)
					local lihatDatangMenara = Vector3.new(pusatXSlot - 8.0, 2.6, posLampu.Z - 14.0) -- Seberang rel tepat di mulut jalur Menara Sinyal tempat Petugas terlihat berjalan datang!

					kunciKontrolRombongan(true)
					transisiGelapRombongan("tahan")
					task.wait(0.22)
					if not (klon and klon.Parent) then return end

					kumpulkanRombonganDekat(posLampu, {
						daftarKandidat = {
							Vector3.new(pusatXSlot + 25.5, 0.2, posLampu.Z + 1.2),
							Vector3.new(pusatXSlot + 25.5, 0.2, posLampu.Z + 5.2),
							Vector3.new(pusatXSlot + 29.0, 0.2, posLampu.Z + 1.2),
							Vector3.new(pusatXSlot + 29.0, 0.2, posLampu.Z + 5.2),
							Vector3.new(pusatXSlot + 22.0, 0.2, posLampu.Z + 7.2),
						},
						sudahAmanFn = function(_, hrpP)
							return (Vector3.new(hrpP.Position.X, 0, hrpP.Position.Z) - Vector3.new(posLampu.X, 0, posLampu.Z)).Magnitude <= 18.0
						end,
						pandangTarget = lihatDatangMenara,
						raycastTanah = true,
						tetapTerkunci = true,
						jarakMinimal = 2.8,
					})
					task.wait(0.06)
					transisiGelapRombongan("buka")

					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "cutscene_cek_lampu_kiri_kanan", {
							posKam = posKamDialog,
							lihatKanan = lihatKananMenara,
							lihatKiri = lihatKiriRel,
							lihatTengah = lihatDatangMenara,
						})
					end

					-- Siapkan model Petugas sembunyi jauh di balik pepohonan arah Menara Sinyal (kanan kamera, -Z jauh di -295) supaya 100% tidak pernah terlihat "tiba-tiba spawn"!
					local petugasMdl = Instance.new("Model")
					petugasMdl.Name = "PetugasAsliPos"

					local function buatPartPetugas(nama, ukuran, warna, bentuk, material)
						local p = Instance.new("Part")
						p.Name = nama
						p.Anchored = true
						p.CanCollide = false
						p.CastShadow = false
						p.Material = material or Enum.Material.SmoothPlastic
						p.Color = warna
						p.Size = ukuran
						if bentuk then p.Shape = bentuk end
						p.Parent = petugasMdl
						return p
					end

					local biruBaju = Color3.fromRGB(38, 86, 156)
					local biruTopi = Color3.fromRGB(28, 68, 132)
					local celanaGelap = Color3.fromRGB(24, 32, 48)
					local kulit = Color3.fromRGB(216, 180, 152)
					local rambutGelap = Color3.fromRGB(28, 24, 22)

					local pKakiKiri = buatPartPetugas("KakiKiri", Vector3.new(0.76, 3.05, 0.76), celanaGelap)
					local pKakiKanan = buatPartPetugas("KakiKanan", Vector3.new(0.76, 3.05, 0.76), celanaGelap)
					local pBadan = buatPartPetugas("BajuBiru", Vector3.new(1.98, 2.75, 1.12), biruBaju)
					local pKerah = buatPartPetugas("KerahDepan", Vector3.new(0.68, 0.34, 0.14), Color3.fromRGB(235, 240, 248))
					local pKancing = buatPartPetugas("StripKancing", Vector3.new(0.14, 2.25, 0.08), Color3.fromRGB(24, 58, 114))
					local pSabuk = buatPartPetugas("Sabuk", Vector3.new(2.04, 0.26, 1.18), Color3.fromRGB(18, 18, 22))
					local pLencana = buatPartPetugas("Lencana", Vector3.new(0.28, 0.28, 0.08), Color3.fromRGB(240, 202, 76))
					local pLenganKiri = buatPartPetugas("LenganKiri", Vector3.new(0.62, 2.55, 0.62), biruBaju)
					local pLenganKanan = buatPartPetugas("LenganKanan", Vector3.new(0.62, 2.55, 0.62), biruBaju)
					local pTanganKiri = buatPartPetugas("TanganKiri", Vector3.new(0.54, 0.52, 0.54), kulit)
					local pTanganKanan = buatPartPetugas("TanganKanan", Vector3.new(0.54, 0.52, 0.54), kulit)

					-- Kepala dengan SpecialMesh Head (silinder membulat rata di depan, bukan bola!) supaya cahaya senter/lampu tidak membentuk lengkungan senyum di dagu
					local pKepala = buatPartPetugas("Kepala", Vector3.new(1.18, 1.24, 1.18), kulit, Enum.PartType.Block, Enum.Material.SmoothPlastic)
					pKepala.Reflectance = 0
					local meshKepala = Instance.new("SpecialMesh")
					meshKepala.MeshType = Enum.MeshType.Head
					meshKepala.Scale = Vector3.new(1.0, 1.0, 1.0)
					meshKepala.Parent = pKepala
					local pRambutBelakang = buatPartPetugas("RambutBelakang", Vector3.new(1.20, 1.05, 0.72), rambutGelap, nil, Enum.Material.SmoothPlastic)
					local pMataKiri = buatPartPetugas("MataKiri", Vector3.new(0.14, 0.14, 0.06), Color3.fromRGB(20, 22, 28), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
					local pMataKanan = buatPartPetugas("MataKanan", Vector3.new(0.14, 0.14, 0.06), Color3.fromRGB(20, 22, 28), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
					local pAlisKiri = buatPartPetugas("AlisKiri", Vector3.new(0.22, 0.055, 0.06), rambutGelap, nil, Enum.Material.SmoothPlastic)
					local pAlisKanan = buatPartPetugas("AlisKanan", Vector3.new(0.22, 0.055, 0.06), rambutGelap, nil, Enum.Material.SmoothPlastic)
					local pMulut = buatPartPetugas("Mulut", Vector3.new(0.18, 0.045, 0.06), Color3.fromRGB(74, 48, 42), nil, Enum.Material.SmoothPlastic)

					local pTopiMahkota = buatPartPetugas("TopiBiru", Vector3.new(1.42, 0.46, 1.42), biruTopi)
					local pTopiLidah = buatPartPetugas("LidahTopi", Vector3.new(1.18, 0.12, 0.72), Color3.fromRGB(16, 36, 74))
					local pEmblemTopi = buatPartPetugas("EmblemTopi", Vector3.new(0.26, 0.26, 0.09), Color3.fromRGB(238, 198, 72), nil, Enum.Material.Metal)
					local plDepanWajah = Instance.new("PointLight")
					plDepanWajah.Color = Color3.fromRGB(255, 226, 176)
					plDepanWajah.Brightness = 0.32
					plDepanWajah.Range = 5
					plDepanWajah.Shadows = false
					plDepanWajah.Parent = pTopiLidah
					local pSenter = buatPartPetugas("SenterPetugas", Vector3.new(0.26, 0.26, 0.80), Color3.fromRGB(36, 38, 44))
					local plSenter = Instance.new("SpotLight")
					plSenter.Face = Enum.NormalId.Front
					plSenter.Angle = 55
					plSenter.Color = Color3.fromRGB(255, 236, 192)
					plSenter.Brightness = 1.45
					plSenter.Range = 24
					plSenter.Shadows = false
					plSenter.Parent = pSenter

					-- Sembunyikan Petugas + senternya saat kamera awal menoleh ke kanan agar tidak terlihat duluan
					local transparansiAsliPetugas = {}
					for _, dp in ipairs(petugasMdl:GetDescendants()) do
						if dp:IsA("BasePart") then
							transparansiAsliPetugas[dp] = dp.Transparency
							dp.Transparency = 1
						elseif dp:IsA("Light") then
							dp.Enabled = false
						end
					end
					petugasMdl.Parent = hutanAwal

					local function posisikanPetugas(posKaki, arahHadap, fase)
						local cfBase = CFrame.lookAt(posKaki, posKaki + arahHadap)
						local ayun = math.sin(fase) * math.rad(16)
						local bob = math.abs(math.sin(fase)) * 0.09

						-- Badan & atribut depan (-Z lokal adalah depan wajah/dada)
						pBadan.CFrame = cfBase * CFrame.new(0, 4.42 + bob, 0)
						pKerah.CFrame = cfBase * CFrame.new(0, 5.58 + bob, -0.56)
						pKancing.CFrame = cfBase * CFrame.new(0, 4.38 + bob, -0.57)
						pSabuk.CFrame = cfBase * CFrame.new(0, 3.16 + bob, 0)
						pLencana.CFrame = cfBase * CFrame.new(0.52, 4.92 + bob, -0.58)

						-- Kepala, wajah depan (-Z), rambut belakang (+Z), & topi
						pKepala.CFrame = cfBase * CFrame.new(0, 6.42 + bob, 0)
						pRambutBelakang.CFrame = cfBase * CFrame.new(0, 6.36 + bob, 0.26)
						pMataKiri.CFrame = cfBase * CFrame.new(-0.20, 6.50 + bob, -0.58)
						pMataKanan.CFrame = cfBase * CFrame.new(0.20, 6.50 + bob, -0.58)
						pAlisKiri.CFrame = cfBase * CFrame.new(-0.20, 6.65 + bob, -0.58)
						pAlisKanan.CFrame = cfBase * CFrame.new(0.20, 6.65 + bob, -0.58)
						pMulut.CFrame = cfBase * CFrame.new(0, 6.20 + bob, -0.58)
						pTopiMahkota.CFrame = cfBase * CFrame.new(0, 7.06 + bob, 0)
						pTopiLidah.CFrame = cfBase * CFrame.new(0, 6.86 + bob, -0.66)
						pEmblemTopi.CFrame = cfBase * CFrame.new(0, 7.08 + bob, -0.72) * CFrame.Angles(0, 0, math.rad(20))

						-- Kaki & lengan
						pKakiKiri.CFrame = cfBase * CFrame.new(-0.46, 3.05 + bob, 0) * CFrame.Angles(ayun, 0, 0) * CFrame.new(0, -1.52, 0)
						pKakiKanan.CFrame = cfBase * CFrame.new(0.46, 3.05 + bob, 0) * CFrame.Angles(-ayun, 0, 0) * CFrame.new(0, -1.52, 0)
						pLenganKiri.CFrame = cfBase * CFrame.new(-1.32, 5.45 + bob, 0) * CFrame.Angles(-ayun * 0.7, 0, 0) * CFrame.new(0, -1.24, 0)
						pTanganKiri.CFrame = pLenganKiri.CFrame * CFrame.new(0, -1.42, 0)
						pLenganKanan.CFrame = cfBase * CFrame.new(1.32, 5.45 + bob, 0) * CFrame.Angles(math.rad(34), 0, 0) * CFrame.new(0, -1.24, 0)
						pTanganKanan.CFrame = pLenganKanan.CFrame * CFrame.new(0, -1.42, 0)
						pSenter.CFrame = pTanganKanan.CFrame * CFrame.new(0, -0.05, -0.36)
					end

					-- Petugas berjalan mengikuti JALUR SERVIS MENARA SINYAL ASLI dari seberang rel:
					-- Titik 0 (tersembunyi di jalur menara seberang rel): (-34, -273) -> Titik 1 (mulut jalur seberang rel): (-10, -256) -> Titik 2 (menyeberangi rel dekat lampu): (+8, -242) -> Titik 3 (berhenti di depan pemain): (+16.5, -240.2)
					local posPetugasAwal = Vector3.new(pusatXSlot - 34.0, -2.15, -273.0)
					local posSeberangRel = Vector3.new(pusatXSlot - 10.0, -2.15, -256.0)
					local posSeberangLampu = Vector3.new(pusatXSlot + 8.0, -2.15, posLampu.Z + 1.4)
					local posPetugasHenti = Vector3.new(pusatXSlot + 16.5, -2.15, posLampu.Z + 3.2)

					local arah1 = (posSeberangRel - posPetugasAwal).Unit
					posisikanPetugas(posPetugasAwal, Vector3.new(arah1.X, 0, arah1.Z).Unit, 0)

					-- Tunggu sampai kamera selesai melihat ke kanan dan sudah berpaling ke kiri rel (t = 2.4s), barulah Petugas muncul & berjalan keluar!
					task.wait(2.4)
					if not (klon and klon.Parent) then return end
					for dp, trAsli in pairs(transparansiAsliPetugas) do
						if dp and dp.Parent then dp.Transparency = trAsli end
					end
					for _, dp in ipairs(petugasMdl:GetDescendants()) do
						if dp:IsA("Light") then dp.Enabled = true end
					end

					-- Tahap 1 (1.9s): Berjalan di jalur Menara Sinyal seberang rel (-34,-273) -> tepi seberang rel (-10,-256)
					local dur1 = 1.9
					local tD = 0
					while tD < dur1 and klon and klon.Parent and petugasMdl.Parent do
						local dt = task.wait(0.03)
						tD += dt
						local u = math.clamp(tD / dur1, 0, 1)
						posisikanPetugas(posPetugasAwal:Lerp(posSeberangRel, u), Vector3.new(arah1.X, 0, arah1.Z).Unit, tD * 6.0)
					end

					-- Kamera kini sudah menoleh kembali ke kanan (seberang rel) -> langsung refleks LOCK mengikuti Petugas secara live dari seberang rel sampai berhenti di depan pemain!
					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "cutscene_dialog_petugas", {
							posKam = posKamDialog,
							posLihat = posPetugasHenti + Vector3.new(0, 5.2, 0),
							targetPart = pBadan,
						})
					end

					-- Tahap 2 (2.2s): Menyeberangi rel dari tepi seberang (-10,-256) menuju dekat lampu tiang (+8, -242)
					local arah2 = (posSeberangLampu - posSeberangRel).Unit
					local dur2 = 2.2
					local tD2 = 0
					while tD2 < dur2 and klon and klon.Parent and petugasMdl.Parent do
						local dt = task.wait(0.03)
						tD2 += dt
						local u = math.clamp(tD2 / dur2, 0, 1)
						posisikanPetugas(posSeberangRel:Lerp(posSeberangLampu, u), Vector3.new(arah2.X, 0, arah2.Z).Unit, (dur1 + tD2) * 6.0)
					end

					-- Tahap 3 (1.3s): Melangkah masuk ke jalur setapak tepat ke hadapan pemain (+16.5, -240.2)
					local arah3 = (posPetugasHenti - posSeberangLampu).Unit
					local dur3 = 1.3
					local tD3 = 0
					while tD3 < dur3 and klon and klon.Parent and petugasMdl.Parent do
						local dt = task.wait(0.03)
						tD3 += dt
						local u = math.clamp(tD3 / dur3, 0, 1)
						posisikanPetugas(posSeberangLampu:Lerp(posPetugasHenti, u), Vector3.new(arah3.X, 0, arah3.Z).Unit, (dur1 + dur2 + tD3) * 6.0)
					end
					-- Berhenti berdiri menghadap langsung ke kamera/pemain (+Z)
					local arahKeKam = Vector3.new(posKamDialog.X - posPetugasHenti.X, 0, posKamDialog.Z - posPetugasHenti.Z).Unit
					posisikanPetugas(posPetugasHenti, arahKeKam, 0)

					-- Dialog lengkap Petugas & Aku (jeda baca nyaman)
					local dialogBagian1 = {
						{ jeda = 0.4, teks = "Petugas : Kamu ini siapa? Kok bisa ada orang di sini malam-malam?" },
						{ jeda = 4.4, teks = "Bapak sendiri siapa?" },
						{ jeda = 3.8, teks = "Petugas : Saya petugas jaga Pos KM 20. Saya tadi habis dari menara sinyal." },
						{ jeda = 5.4, teks = "Petugas : Tadi dari atas saya lihat ada cahaya senter di dekat rel, jadi saya turun buat cek." },
						{ jeda = 5.8, teks = "Bapak yang tadi jalan ke pos?" },
						{ jeda = 4.0, teks = "Petugas : Saya baru sampai. Memangnya ada orang lain?" },
						{ jeda = 4.8, teks = "Tadi saya lihat seseorang di bawah lampu ini, Pak. Pas saya keluar, orangnya udah nggak ada." },
						{ jeda = 5.8, teks = "Petugas : Kamu datang dari mana?" },
						{ jeda = 4.0, teks = "Dari gerbong yang berhenti di sana, Pak. Saya udah coba telepon Pematang Siantar dari pos, tapi sambungannya putus." },
					}
					for _, baris in ipairs(dialogBagian1) do
						task.wait(baris.jeda)
						if not (klon and klon.Parent) then return end
						kirimMonologSemua(baris.teks)
					end

					-- Karakter melirik ke arah gerbong, lalu mengusap matanya
					task.wait(6.0)
					if not (klon and klon.Parent) then return end
					local posArahGerbong = Vector3.new(pusatXSlot + 2.0, 1.5, -24.0)
					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "cutscene_lirik_gerbong_usap_mata", {
							posKam = posKamDialog,
							posGerbong = posArahGerbong,
							posPetugas = posPetugasHenti + Vector3.new(0, 5.2, 0),
						})
					end
					task.wait(2.7)
					if not (klon and klon.Parent) then return end

					-- Dialog penutup: izin numpang tidur di pos
					kirimMonologSemua("Pak, saya boleh numpang tidur di pos? Saya capek banget. Kalau udah terang, baru saya pikirin gimana caranya pulang.")
					task.wait(6.6)
					if not (klon and klon.Parent) then return end
					kirimMonologSemua("Petugas : Boleh. Ada selimut di lemari bawah. Saya masih ada urusan di menara. Tutup pintunya kalau sudah masuk.")
					task.wait(5.8)
					if not (klon and klon.Parent) then return end
					kirimMonologSemua("Petugas : Kalau nanti dengar kereta lewat, tunggu sampai suaranya hilang. Dari dipan itu kadang kedengarannya persis di depan pintu.")
					task.wait(6.4)
					if not (klon and klon.Parent) then return end

					-- Petugas berbalik berjalan menjauh ke arah menara lalu menghilang
					local arahPergi = (posPetugasAwal - posPetugasHenti).Unit
					local durasiPergi = 2.4
					local tP = 0
					while tP < durasiPergi and klon and klon.Parent and petugasMdl.Parent do
						local dt = task.wait(0.03)
						tP += dt
						local u = math.clamp(tP / durasiPergi, 0, 1)
						posisikanPetugas(posPetugasHenti:Lerp(posPetugasAwal, u), Vector3.new(arahPergi.X, 0, arahPergi.Z).Unit, tP * 6.0)
					end
					if petugasMdl and petugasMdl.Parent then
						petugasMdl:Destroy()
					end

					-- Kembalikan kamera & kontrol pemain, lalu izinkan tidur di dipan
					for _, p in ipairs(daftarAktif()) do
						local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum.WalkSpeed = 16
							hum.JumpPower = 50
							hum.JumpHeight = 7.2
						end
						remoteCerita:FireClient(p, "cutscene_sosok_jendela_selesai")
					end

					sesi.sedangJumpscareJendela = false
					sesi.jumpscareJendelaSelesai = true

					-- Basa-basi kedinginan setelah petugas pergi -> arahkan pemain mengecek lemari bawah untuk mengambil selimut
					local lemariMdl = pos:FindFirstChild("LemariSelimutPos")
					local pintuLem = lemariMdl and lemariMdl:FindFirstChild("PintuLemari")
					local prLem = pintuLem and pintuLem:FindFirstChild("PromptCekLemari")
					if prLem and prLem:IsA("ProximityPrompt") then
						prLem.Enabled = true
					end
					if prDipan then
						prDipan.ActionText = "Istirahat"
						prDipan.Enabled = false
					end

					kirimObjektifSemua("Cek lemari bawah di dalam pos untuk mengambil selimut.")
					kirimMonologSemua("Hhh… dingin banget di sini. Angin malamnya beneran menusuk sampai ke tulang…")
					task.delay(5.2, function()
						if klon and klon.Parent and not sesi.tidurMulai then
							for _, pIngat in ipairs(daftarAktif()) do
								local uidI = pIngat.UserId
								if not sesi.selimutDiambilPemain[uidI] and not sesi.sedangCekLemariPemain[uidI] then
									kirimMonologPemain(pIngat, "Tadi petugas jaga posnya bilang ada selimut di lemari bawah… coba aku cek dulu deh.")
								end
							end
						end
					end)
				end)
	end

	local function perbaruiStatusMenungguDipan()
		if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
		local siap, total, aktif = hitungSiapTidurAwal()
		if total == 0 then return end
		if siap <= 0 then
			for _, p in ipairs(aktif) do
				remoteCerita:FireClient(p, "status_menunggu_dipan", { aktif = false })
			end
			return
		end
		if siap >= total then
			mulaiAdeganTidurPertamaBersama()
			return
		end
		local teksStatus = string.format("Menunggu teman di dipan (%d/%d)", siap, total)
		for _, p in ipairs(aktif) do
			remoteCerita:FireClient(p, "status_menunggu_dipan", {
				aktif = true,
				siap = siap,
				total = total,
				teks = teksStatus,
			})
			if sesi.siapTidurAwal[p.UserId] then
				kirimObjektifPemain(p, teksStatus .. ".", true)
			end
		end
	end

	sesi.cekSemuaSiapTidurAwal = perbaruiStatusMenungguDipan

	local function hitungSiapTidurKedua()
		local aktif = daftarAktif()
		local total = #aktif
		local siap = 0
		for _, p in ipairs(aktif) do
			if sesi.siapTidurKedua[p.UserId] then
				siap += 1
			end
		end
		return siap, total, aktif
	end

	local function perbaruiStatusMenungguDipanKedua()
		if sesi.tidurMulai or not sesi.jumpscareJendelaSelesai then return end
		local siap, total, aktif = hitungSiapTidurKedua()
		if total == 0 then return end
		if siap <= 0 then
			for _, p in ipairs(aktif) do
				remoteCerita:FireClient(p, "status_menunggu_dipan", { aktif = false })
			end
			return
		end
		if siap >= total then
			mulaiCutsceneTidurBersama()
			return
		end
		local teksStatus = string.format("Menunggu teman di dipan (%d/%d)", siap, total)
		for _, p in ipairs(aktif) do
			remoteCerita:FireClient(p, "status_menunggu_dipan", {
				aktif = true,
				siap = siap,
				total = total,
				teks = teksStatus,
			})
			if sesi.siapTidurKedua[p.UserId] then
				kirimObjektifPemain(p, teksStatus .. ".", true)
			end
		end
	end

	sesi.cekSemuaSiapTidurKedua = perbaruiStatusMenungguDipanKedua

	if prDipan and prDipan:IsA("ProximityPrompt") then
		prDipan.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not jarakValid(pemain, prDipan.Parent, 18) then return end
			if not apakahDiDalamPos(pemain) then return end

			-- Klik tidur PERTAMA: wajib baca catatan & selesaikan panggilan 0417 secara pribadi terlebih dahulu!
			if not sesi.jumpscareJendelaSelesai then
				if sesi.sedangJumpscareJendela then return end
				local uid = pemain.UserId
				if not sesi.catatanDibacaPemain[uid] then
					kirimMonologPemain(pemain, "Baca catatan di meja dulu sebelum istirahat.")
					return
				end
				if not sesi.teleponSelesaiPemain[uid] or sesi.sedangPanggilPemain[uid] or not sesi.siapBasaBasiPemain[uid] then
					kirimMonologPemain(pemain, "Selesaikan panggilan 0417 di telepon darurat dulu sebelum istirahat.")
					return
				end
				-- Klik ganda tidak boleh menambah hitungan!
				if sesi.siapTidurAwal[uid] then
					return
				end
				sesi.siapTidurAwal[uid] = true
				local siap, total = hitungSiapTidurAwal()
				if total <= 1 or siap >= total then
					mulaiAdeganTidurPertamaBersama()
				else
					baringkanPemainDiDipanMenunggu(pemain, siap)
					perbaruiStatusMenungguDipan()
				end
				return
			end

			-- Klik tidur KEDUA (ketindihan): hitungan baru mulai 0/N; wajib ambil selimut pribadi dulu, lalu klik dipan baru dihitung siap!
			if sesi.tidurMulai then return end
			local uid2 = pemain.UserId
			if sesi.sedangCekLemariPemain[uid2] then return end
			if not sesi.selimutDiambilPemain[uid2] then
				kirimMonologPemain(pemain, "Dingin banget… cek lemari bawah dan ambil selimut dulu sebelum tidur.")
				return
			end
			-- Klik ganda tidak boleh menambah hitungan!
			if sesi.siapTidurKedua[uid2] then
				return
			end
			sesi.siapTidurKedua[uid2] = true
			local siap2, total2 = hitungSiapTidurKedua()
			if total2 <= 1 or siap2 >= total2 then
				mulaiCutsceneTidurBersama()
			else
				baringkanPemainDiDipanMenunggu(pemain, siap2)
				perbaruiStatusMenungguDipanKedua()
			end
		end)
	end

	-- Handler Kunci di belakang dinding Menara Sinyal & Pintu Ruangan Menara Sinyal
	local kunciMenaraMdl = menaraMdl and menaraMdl:FindFirstChild("KunciMenaraSinyal")
	local prAmbilKunciM = kunciMenaraMdl and kunciMenaraMdl:FindFirstChild("PromptAmbilKunciMenara", true)
	local prPintuMenara = pintuMenara and pintuMenara:FindFirstChild("PromptPintuMenara")

	local function pemainSudahPunyaKunciMenara(p)
		if not p or p.Parent ~= Players then return false end
		local bp = p:FindFirstChildOfClass("Backpack")
		local karP = p.Character
		return ((bp and bp:FindFirstChild("KunciMenara") ~= nil) or (karP and karP:FindFirstChild("KunciMenara") ~= nil)) == true
	end

	local function buatToolKunciMenara()
		local tool = Instance.new("Tool")
		tool.Name = "KunciMenara"
		tool.ToolTip = "Kunci Pintu Menara Sinyal"
		tool.CanBeDropped = false
		tool.RequiresHandle = true
		tool.GripPos = Vector3.new(0, 0, 0.25)

		local warnaKuningan = Color3.fromRGB(202, 162, 74)
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.14, 0.14, 0.92)
		handle.Color = warnaKuningan
		handle.Material = Enum.Material.Metal
		handle.CanCollide = false
		handle.Massless = true
		handle.Parent = tool

		local function partKunci(nama, sz, cf)
			local pt = Instance.new("Part")
			pt.Name = nama
			pt.Size = sz
			pt.Color = warnaKuningan
			pt.Material = Enum.Material.Metal
			pt.CanCollide = false
			pt.Massless = true
			pt.Parent = tool
			local w = Instance.new("Weld")
			w.Part0 = handle
			w.Part1 = pt
			w.C0 = cf
			w.Parent = pt
			return pt
		end

		-- Kepala cincin kunci di pangkal (+Z) & dua gigi kunci di ujung (-Z)
		partKunci("CincinAtas", Vector3.new(0.36, 0.08, 0.36), CFrame.new(0, 0, 0.56))
		partKunci("Gigi1", Vector3.new(0.08, 0.22, 0.12), CFrame.new(0, -0.14, -0.32))
		partKunci("Gigi2", Vector3.new(0.08, 0.18, 0.10), CFrame.new(0, -0.12, -0.14))
		return tool
	end

	local function berikanKunciMenaraKePemain(p)
		if not p or p.Parent ~= Players then return false end
		if pemainSudahPunyaKunciMenara(p) then
			return true
		end
		local bp = p:FindFirstChildOfClass("Backpack") or p:WaitForChild("Backpack", 3)
		if not bp or bp.Parent ~= p then
			return false
		end
		if pemainSudahPunyaKunciMenara(p) then
			return true
		end
		local ok, toolKunci = pcall(function()
			local t = buatToolKunciMenara()
			t.Parent = bp
			return t
		end)
		if not ok or not toolKunci or toolKunci.Parent ~= bp then
			if ok and toolKunci and toolKunci.Parent then
				pcall(function() toolKunci:Destroy() end)
			end
			return false
		end
		return pemainSudahPunyaKunciMenara(p)
	end

	local function adaAnggotaAktifBelumPunyaKunci(ekstraPemain)
		local kandidat = daftarAktif()
		if ekstraPemain and ekstraPemain.Parent == Players and not table.find(kandidat, ekstraPemain) then
			table.insert(kandidat, ekstraPemain)
		end
		for _, p in ipairs(kandidat) do
			if not pemainSudahPunyaKunciMenara(p) then
				return true
			end
		end
		return false
	end

	local function putarSuaraKunciDiambil()
		if not (prAmbilKunciM and prAmbilKunciM.Parent) then return end
		local sndK = Instance.new("Sound")
		sndK.SoundId = "rbxasset://sounds/switch.wav"
		sndK.Volume = 0.85
		sndK.PlaybackSpeed = 1.65
		sndK.Parent = prAmbilKunciM.Parent
		sndK:Play()
		game:GetService("Debris"):AddItem(sndK, 1.2)
	end

	local function sembunyikanVisualKunciMenara()
		if not kunciMenaraMdl then return end
		for _, bp in ipairs(kunciMenaraMdl:GetDescendants()) do
			if bp:IsA("BasePart") and bp.Name ~= "KotakKecilBelakangMenara" then
				bp.Transparency = 1
			elseif bp:IsA("PointLight") then
				bp.Enabled = false
			end
		end
	end

	sesi.pemainSudahPunyaKunciMenara = pemainSudahPunyaKunciMenara
	sesi.berikanKunciMenaraKePemain = berikanKunciMenaraKePemain
	sesi.sembunyikanVisualKunciMenara = sembunyikanVisualKunciMenara
	sesi.gerakkanPintuPos = gerakkanPintu
	sesi.aturBatasKeluarPos = aturBatasKeluarPosSebelumTidur
	sesi.bukaCelahPagarServis = bukaCelahPagarServis
	sesi.tampilkanPenandaLokasiGerbong = tampilkanPenandaLokasiGerbong
	sesi.munculkanSuratLuarPintu = munculkanSuratLuarPintu
	sesi.mulaiPantauJalurBabLanjutan = mulaiPantauJalurBabLanjutan
	sesi.sinkronkanPromptKunciMenara = function(pemainOpsional)
		if not (prAmbilKunciM and prAmbilKunciM:IsA("ProximityPrompt")) then return end
		if sesi.pintuMenaraTerbuka then
			prAmbilKunciM.Enabled = false
			return
		end
		if sesi.kunciMenaraDiambil then
			prAmbilKunciM.Enabled = adaAnggotaAktifBelumPunyaKunci(pemainOpsional)
		end
	end

	if prAmbilKunciM and prAmbilKunciM:IsA("ProximityPrompt") then
		prAmbilKunciM.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not sesi.rumahSinyalTercapai then return end
			if not jarakValid(pemain, prAmbilKunciM.Parent, 18) then return end
			if sesi._sedangProsesKunciMenara then return end
			sesi._sedangProsesKunciMenara = true

			local okHandler, errHandler = pcall(function()
				-- Jika rombongan sudah mengambil kunci, pemain yang belum menerima tetap bisa mengambil tanpa menggandakan untuk anggota lain
				if sesi.kunciMenaraDiambil then
					if pemainSudahPunyaKunciMenara(pemain) then
						remoteStatus:FireClient(pemain, {
							jenis = "pengumuman",
							teks = "KunciMenara sudah ada di inventarismu. Pegang kuncinya untuk membuka pintu menara.",
							gaya = "normal",
						})
						sesi.sinkronkanPromptKunciMenara(pemain)
						return
					end

					local berhasilSusulan = berikanKunciMenaraKePemain(pemain)
					if not berhasilSusulan then
						prAmbilKunciM.Enabled = true
						remoteStatus:FireClient(pemain, {
							jenis = "pengumuman",
							teks = "Gagal memasukkan KunciMenara ke inventaris. Coba tekan Ambil Kunci lagi.",
							gaya = "peringatan",
						})
						return
					end

					putarSuaraKunciDiambil()
					remoteStatus:FireClient(pemain, {
						jenis = "pengumuman",
						teks = "KunciMenara masuk ke inventaris. Pegang kuncinya lalu buka pintu depan menara.",
						gaya = "normal",
					})
					remoteStatus:FireClient(pemain, {
						jenis = "fase",
						nama = "perbarui_objektif",
						tujuan = "Pegang KunciMenara lalu buka pintu menara sinyal.",
					})
					sesi.sinkronkanPromptKunciMenara()
					return
				end

				prAmbilKunciM.Enabled = false

				local daftarPenerima = daftarAktif()
				if not table.find(daftarPenerima, pemain) then
					table.insert(daftarPenerima, pemain)
				end

				local jumlahBerhasil = 0
				for _, p in ipairs(daftarPenerima) do
					if berikanKunciMenaraKePemain(p) then
						jumlahBerhasil += 1
					end
				end

				local penekanBerhasil = pemainSudahPunyaKunciMenara(pemain)
				if jumlahBerhasil == 0 then
					-- Semua pemberian gagal -> izinkan pemain mencoba lagi dari awal
					sesi.kunciMenaraDiambil = false
					prAmbilKunciM.Enabled = true
					remoteStatus:FireClient(pemain, {
						jenis = "pengumuman",
						teks = "Gagal mengambil KunciMenara. Coba tekan Ambil Kunci lagi.",
						gaya = "peringatan",
					})
					return
				end

				sesi.suratPertamaDitutup = true
				sesi.kunciMenaraDiambil = true
				putarSuaraKunciDiambil()
				sembunyikanVisualKunciMenara()

				if not penekanBerhasil then
					prAmbilKunciM.Enabled = true
					remoteStatus:FireClient(pemain, {
						jenis = "pengumuman",
						teks = "Gagal memasukkan KunciMenara ke inventarismu. Coba tekan Ambil Kunci lagi.",
						gaya = "peringatan",
					})
				else
					sesi.sinkronkanPromptKunciMenara(pemain)
				end

				if not sesi._monologKunciMenaraSudah then
					sesi._monologKunciMenaraSudah = true
					sesi._sedangMonologKunci = true
					if prPintuMenara and prPintuMenara:IsA("ProximityPrompt") then
						prPintuMenara.Enabled = false
					end
					-- Kunci gerak hanya bagi penerima yang sudah berhasil menerima agar pemain yang gagal tetap bisa mencoba lagi
					for _, p in ipairs(daftarPenerima) do
						if pemainSudahPunyaKunciMenara(p) then
							local karP = p.Character
							local humP = karP and karP:FindFirstChildOfClass("Humanoid")
							if humP then
								humP.WalkSpeed = 0
								humP.JumpPower = 0
								humP.JumpHeight = 0
							end
						end
					end

					kirimMonologSemua("Ketemu! Ini kunci pintu menara sinyalnya… pegang kuncinya lalu buka pintu depan menara.")
					task.delay(5.0, function()
						if klon and klon.Parent then
							kirimMonologSemua("Rasanya seperti ada yang mengawasi aku…")
						end
					end)
					task.delay(9.4, function()
						if klon and klon.Parent then
							kirimMonologSemua("Untuk sekarang paling terpenting aku masuk dan cek dulu di dalam menara.")
						end
					end)
					task.delay(14.0, function()
						sesi._sedangMonologKunci = false
						if not (klon and klon.Parent) then return end
						for _, p in ipairs(daftarAktif()) do
							local karP = p.Character
							local humP = karP and karP:FindFirstChildOfClass("Humanoid")
							if humP then
								humP.WalkSpeed = 12
								humP.JumpPower = 50
								humP.JumpHeight = 7.2
							end
						end
						if prPintuMenara and prPintuMenara:IsA("ProximityPrompt") and not sesi.pintuMenaraTerbuka then
							prPintuMenara.Enabled = true
						end
						kirimObjektifSemua("Pegang KunciMenara lalu buka pintu menara sinyal.")
					end)
				end
			end)

			sesi._sedangProsesKunciMenara = false
			if not okHandler then
				warn("[PosKM20Story] Error saat mengambil KunciMenara: " .. tostring(errHandler))
				prAmbilKunciM.Enabled = true
			end
		end)
	end

	local gagangMenara = menaraMdl and menaraMdl:FindFirstChild("GagangPintuMenara")
	if prPintuMenara and prPintuMenara:IsA("ProximityPrompt") then
		prPintuMenara.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if sesi.pintuMenaraTerbuka or sesi._sedangMonologKunci then return end
			if not jarakValid(pemain, pintuMenara, 18) then return end

			local karP = pemain.Character
			local sedangPegangKunci = karP and (karP:FindFirstChild("KunciMenara") ~= nil)
			if not sesi.kunciMenaraDiambil and not sedangPegangKunci then
				local sndT = Instance.new("Sound")
				sndT.SoundId = "rbxasset://sounds/switch.wav"
				sndT.Volume = 0.75
				sndT.PlaybackSpeed = 0.65
				sndT.Parent = pintuMenara
				sndT:Play()
				game:GetService("Debris"):AddItem(sndT, 1.0)
				remoteStatus:FireClient(pemain, {
					jenis = "pengumuman",
					teks = "Pintunya terkunci rapat… ambil kuncinya dulu di belakang dinding menara.",
					gaya = "normal",
				})
				return
			end

			-- Wajib sedang MEMEGANG (equip) item KunciMenara di tangan untuk membuka pintu menara!
			if not sedangPegangKunci then
				local sndT = Instance.new("Sound")
				sndT.SoundId = "rbxasset://sounds/switch.wav"
				sndT.Volume = 0.75
				sndT.PlaybackSpeed = 0.72
				sndT.Parent = pintuMenara
				sndT:Play()
				game:GetService("Debris"):AddItem(sndT, 1.0)
				remoteStatus:FireClient(pemain, {
					jenis = "pengumuman",
					teks = "Pegang KunciMenara di tanganmu dulu untuk membuka pintu menara!",
					gaya = "peringatan",
				})
				return
			end

			-- Buka pintu ruangan menara sinyal berputar pada engsel kiri (-X)
			sesi.pintuMenaraTerbuka = true
			prPintuMenara.Enabled = false
			-- Hapus KunciMenara dari seluruh rombongan karena sudah terpakai membuka pintu menara
			for _, anggota in ipairs(daftarAktif()) do
				for _, wadah in ipairs({ anggota:FindFirstChildOfClass("Backpack"), anggota.Character }) do
					if wadah then
						local t = wadah:FindFirstChild("KunciMenara")
						if t and t:IsA("Tool") then t:Destroy() end
					end
				end
			end

			local sndB = Instance.new("Sound")
			sndB.SoundId = "rbxasset://sounds/switch.wav"
			sndB.Volume = 0.9
			sndB.PlaybackSpeed = 1.15
			sndB.Parent = pintuMenara
			sndB:Play()
			game:GetService("Debris"):AddItem(sndB, 1.2)

			local cfAwalP = pintuMenara.CFrame
			local engselP = cfAwalP * CFrame.new(-pintuMenara.Size.X / 2, 0, 0)
			local cfBukaP = engselP * CFrame.Angles(0, math.rad(-102), 0) * CFrame.new(pintuMenara.Size.X / 2, 0, 0)
			pintuMenara.CanCollide = false
			TweenService:Create(pintuMenara, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = cfBukaP,
			}):Play()
			if gagangMenara and gagangMenara:IsA("BasePart") then
				local offG = cfAwalP:ToObjectSpace(gagangMenara.CFrame)
				TweenService:Create(gagangMenara, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					CFrame = cfBukaP * offG,
				}):Play()
			end

			local targetPintuM = pintuMenara.Position
			kumpulkanRombonganDekat(targetPintuM, {
				daftarKandidat = {
					targetPintuM + Vector3.new(-3.2, 0, 8.5),
					targetPintuM + Vector3.new( 3.2, 0, 8.5),
					targetPintuM + Vector3.new(-3.2, 0, 12.2),
					targetPintuM + Vector3.new( 3.2, 0, 12.2),
				},
				sudahAmanFn = function(_, hrpP)
					return (hrpP.Position - targetPintuM).Magnitude <= 28.0
				end,
				pandangTarget = targetPintuM,
				raycastTanah = true,
				jarakMinimal = 2.8,
			})

			kirimMonologSemua("Pintunya kebuka… ayo masuk dan periksa bagian dalam ruangan menara ini.")
			kirimObjektifSemua("Periksa ruang bawah menara.")
			task.delay(0.9, function()
				if klon and klon.Parent and sesi.mulaiBab9 then
					sesi.mulaiBab9()
				end
			end)
		end)
	end

	-- Hubungkan kelanjutan cerita Bab 9 sampai Bab 16 (Tamat)
	local okBab9, Bab9Service = pcall(function()
		return require(game:GetService("ServerScriptService"):WaitForChild("Bab9SampaiTamatService"))
	end)
	if okBab9 and Bab9Service then
		Bab9Service.PasangBab9Sampai16({
			sesi = sesi,
			klon = klon,
			hutanAwal = hutanAwal,
			menaraMdl = menaraMdl,
			pos = pos,
			lampuTiangBelok = lampuTiangBelok,
			pusatXSlot = pusatXSlot,
			daftarAktif = daftarAktif,
			kirimMonologSemua = kirimMonologSemua,
			kirimObjektifSemua = kirimObjektifSemua,
			kirimMonologPemain = kirimMonologPemain,
			kirimObjektifPemain = kirimObjektifPemain,
			kunciKontrolRombongan = kunciKontrolRombongan,
			transisiGelapRombongan = transisiGelapRombongan,
			kumpulkanRombonganDekat = kumpulkanRombonganDekat,
			remoteCerita = remoteCerita,
			remoteStatus = remoteStatus,
		})
	end

	-- Handler interaksi Lemari Selimut (selimut ada bercak darah -> kaget -> terpaksa dipakai karena dingin banget)
	local lemariMdlInit = pos:FindFirstChild("LemariSelimutPos")
	local pintuLemInit = lemariMdlInit and lemariMdlInit:FindFirstChild("PintuLemari")
	local gagangLemInit = lemariMdlInit and lemariMdlInit:FindFirstChild("GagangLemari")
	local prLemInit = pintuLemInit and pintuLemInit:FindFirstChild("PromptCekLemari")
	local selLemInit = lemariMdlInit and lemariMdlInit:FindFirstChild("SelimutLemari")
	local rakLemInit = lemariMdlInit and lemariMdlInit:FindFirstChild("RakTengahLemari")
	local cahLemInit = rakLemInit and rakLemInit:FindFirstChild("CahayaDalamLemari")
	if prLemInit and prLemInit:IsA("ProximityPrompt") then
		prLemInit.Triggered:Connect(function(pemain)
			if sesiPerPemain[pemain] ~= sesi then return end
			if not sesi.jumpscareJendelaSelesai or sesi.tidurMulai then return end
			if not jarakValid(pemain, pintuLemInit, 18) then return end
			local uid = pemain.UserId
			if sesi.sedangCekLemariPemain[uid] or sesi.siapTidurKedua[uid] then return end
			if sesi.selimutDiambilPemain[uid] then
				kirimMonologPemain(pemain, "Kamu sudah mengambil selimut. Sekarang istirahat di dipan.")
				return
			end
			sesi.sedangCekLemariPemain[uid] = true

			task.spawn(function()
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.tidurMulai then
					sesi.sedangCekLemariPemain[uid] = nil
					return
				end

				-- Kunci gerak HANYA untuk pemain yang sedang memeriksa lemari (rekan lain tetap bebas bergerak!)
				local karL = pemain.Character
				local humL = karL and karL:FindFirstChildOfClass("Humanoid")
				local hrpL = karL and karL:FindFirstChild("HumanoidRootPart")
				if humL then
					humL:UnequipTools()
					humL.WalkSpeed = 0
					humL.JumpPower = 0
					humL.JumpHeight = 0
				end
				if hrpL then
					hrpL.AssemblyLinearVelocity = Vector3.zero
					hrpL.AssemblyAngularVelocity = Vector3.zero
				end

				-- Buka pintu lemari fisik satu kali saat anggota pertama membukanya (tetap terbuka & prompt aktif agar teman lain bisa menyusul)
				if not sesi.pintuLemariTerbuka and pintuLemInit then
					sesi.pintuLemariTerbuka = true
					local engsel = pintuLemInit.CFrame * CFrame.new(0, 0, pintuLemInit.Size.Z / 2)
					local pintuTerbuka = engsel * CFrame.Angles(0, math.rad(-102), 0) * CFrame.new(0, 0, -pintuLemInit.Size.Z / 2)
					TweenService:Create(pintuLemInit, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						CFrame = pintuTerbuka,
					}):Play()
					if gagangLemInit then
						local offG = pintuLemInit.CFrame:ToObjectSpace(gagangLemInit.CFrame)
						TweenService:Create(gagangLemInit, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
							CFrame = pintuTerbuka * offG,
						}):Play()
					end
				end
				if cahLemInit and cahLemInit:IsA("PointLight") then
					cahLemInit.Brightness = 1.6
				end

				local posSel = (selLemInit and selLemInit.Parent and selLemInit.PrimaryPart) and selLemInit.PrimaryPart.Position or (pintuLemInit.Position + Vector3.new(1.0, 0.2, 0))
				local posKamLem = posSel + Vector3.new(-3.8, 1.0, -0.35)
				-- Pemeriksaan selimut & monolog HANYA untuk pemain yang berinteraksi
				remoteCerita:FireClient(pemain, "cutscene_cek_lemari_darah", {
					posKam = posKamLem,
					posTarget = posSel + Vector3.new(0, 0.25, 0),
					durasi = 15.2,
				})

				task.delay(0.55, function()
					if klon and klon.Parent and pemain.Parent == Players and not sesi.tidurMulai then
						kirimMonologPemain(pemain, "Hah?! Ini… bercak darah?! Kenapa selimutnya penuh bekas darah kayak gini?!")
					end
				end)
				task.delay(5.2, function()
					if klon and klon.Parent and pemain.Parent == Players and not sesi.tidurMulai then
						kirimMonologPemain(pemain, "...")
					end
				end)
				task.delay(7.4, function()
					if klon and klon.Parent and pemain.Parent == Players and not sesi.tidurMulai then
						kirimMonologPemain(pemain, "... (dingin)")
					end
				end)
				task.delay(10.0, function()
					if klon and klon.Parent and pemain.Parent == Players and not sesi.tidurMulai then
						kirimMonologPemain(pemain, "T-tapi suasana di sini dingin banget… mau nggak mau aku terpaksa pakai selimut ini daripada kedinginan sampai pagi…")
					end
				end)

				task.delay(15.3, function()
					sesi.sedangCekLemariPemain[uid] = nil
					if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.tidurMulai then return end
					if next(sesi.sedangCekLemariPemain) == nil and cahLemInit and cahLemInit:IsA("PointLight") then
						cahLemInit.Brightness = 0
					end
					-- Ambil selimut HANYA membuka akses dipan bagi pemain ini (TIDAK menambah hitungan siap tidur!)
					sesi.selimutDiambilPemain[uid] = true
					sesi.selimutDiambil = true
					local karS = pemain.Character
					local humS = karS and karS:FindFirstChildOfClass("Humanoid")
					if humS then
						humS.WalkSpeed = 12
						humS.JumpPower = 50
						humS.JumpHeight = 7.2
					end
					if prKunci and prKunci:IsA("ProximityPrompt") and not sesi.tidurMulai then
						prKunci.ActionText = sesi.pintuTerkunci and "Buka Pintu" or "Tutup Pintu"
						prKunci.Enabled = true
					end
					if prDipan and prDipan:IsA("ProximityPrompt") and not sesi.tidurMulai then
						prDipan.ActionText = "Istirahat"
						prDipan.Enabled = true
					end
					if not sesi.siapTidurKedua[uid] then
						kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
					end
				end)
			end)
		end)
	end

	-- Handler aksi dari panel telepon & surat Pos KM 20
	sesi.tanganiAksi = function(pemain, aksi, arg)
		if aksi == "tutup_surat_pos" then
			if not sesi.suratPertamaDibaca or sesi.suratPertamaDitutup then return end
			sesi.suratPertamaDitutup = true
			sesi.penampakanSelesai = true
			sesi.putaranSelesai = true

			local posMenaraMerah = (lampuMerahMenara and lampuMerahMenara:IsA("BasePart"))
				and lampuMerahMenara.Position
				or Vector3.new(pusatXSlot - 215, 318.5, -545)
			local posKamSerambi = Vector3.new(pusatXSlot + 64.0, 4.5, -240.0)
			local posTengahTerbang = Vector3.new(pusatXSlot - 45.0, 128.0, -345.0)
			local posDekatMenara = Vector3.new(pusatXSlot - 115.0, 205.0, -455.0)
			local titikSerambiPos = Vector3.new(pusatXSlot + 67.5, -2.15, -240.0)

			task.spawn(function()
				for _, p in ipairs(daftarAktif()) do
					remoteCerita:FireClient(p, "tutup_modal_surat_paksa")
				end
				kunciKontrolRombongan(true)
				transisiGelapRombongan("tahan")
				task.wait(0.22)
				if not (klon and klon.Parent) then return end

				kumpulkanRombonganDekat(titikSerambiPos, {
					daftarKandidat = {
						Vector3.new(pusatXSlot + 67.5, 0.2, -238.2),
						Vector3.new(pusatXSlot + 67.5, 0.2, -241.8),
						Vector3.new(pusatXSlot + 64.2, 0.2, -238.2),
						Vector3.new(pusatXSlot + 64.2, 0.2, -241.8),
						Vector3.new(pusatXSlot + 67.5, 0.2, -234.8),
					},
					sudahAmanFn = function(pArg, hrpP)
						return apakahDiDalamPos(pArg)
							or (Vector3.new(hrpP.Position.X, 0, hrpP.Position.Z) - Vector3.new(titikSerambiPos.X, 0, titikSerambiPos.Z)).Magnitude <= 22.0
					end,
					pandangTarget = posMenaraMerah,
					raycastTanah = true,
					tetapTerkunci = true,
					jarakMinimal = 2.8,
				})
				task.wait(0.06)

				-- Nyalakan suar merah Menara Sinyal tepat saat transisi kamera ke menara dimulai
				local menaraModel = (lampuMerahMenara and lampuMerahMenara.Parent) or (sesi.hutanAwal and sesi.hutanAwal:FindFirstChild("MenaraSinyal"))
				if menaraModel then
					for _, d in ipairs(menaraModel:GetDescendants()) do
						if d:IsA("BillboardGui") and string.find(d.Name, "SuarMerah") then
							d.Enabled = true
						elseif d:IsA("Light") and d.Name == "CahayaMerahLokal" then
							d.Enabled = true
						elseif d:IsA("BasePart") and string.find(d.Name, "LampuMerah") then
							d.Transparency = 0
						end
					end
				end

				transisiGelapRombongan("buka")

				for _, p in ipairs(daftarAktif()) do
					remoteCerita:FireClient(p, "lihat_menara_dari_serambi", {
						posKam = posKamSerambi,
						posTengah = posTengahTerbang,
						posDekat = posDekatMenara,
						posMenara = posMenaraMerah,
					})
				end

				kirimMonologSemua("Orang tadi yang ninggalin ini? Kok dia tahu soal gerbongku?")
				task.delay(7.2, function()
					if not (klon and klon.Parent) then return end
					kunciKontrolRombongan(false, 16, false)
					bukaCelahPagarServis()
					kirimObjektifSemua("Cari kunci di belakang dinding menara sinyal.")
					mulaiPantauJalurBabLanjutan()
				end)
			end)
			return
		end
		if aksi == "tutup_telepon" then
			local uidT = pemain.UserId
			if sesi.teleponDipakaiSet[uidT] and not sesi.sedangPanggilPemain[uidT] then
				sesi.teleponDipakaiSet[uidT] = nil
				if next(sesi.teleponDipakaiSet) == nil then
					aturGagang(false)
				end
			end
		elseif aksi == "panggil_nomor" then
			local uidP = pemain.UserId
			if sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai or not sesi.catatanDibacaPemain[uidP] or sesi.teleponSelesaiPemain[uidP] or sesi.sedangPanggilPemain[uidP] then
				remoteCerita:FireClient(pemain, "telepon_selesai")
				return
			end
			if not sesi.teleponDipakaiSet[uidP] then
				remoteCerita:FireClient(pemain, "telepon_selesai")
				return
			end
			if not jarakValid(pemain, bodiTel, 24) or not sesi.punyaKertasRombongan then
				remoteCerita:FireClient(pemain, "telepon_gagal")
				return
			end
			local nomor = tostring(arg or "")
			if nomor ~= "0417" then
				-- Nomor salah -> nada gagal, bisa coba lagi
				task.spawn(function()
					for _ = 1, 2 do
						if sGagal and sGagal.Parent then
							sGagal.TimePosition = 0
							sGagal:Play()
						end
						task.wait(0.26)
					end
				end)
				remoteCerita:FireClient(pemain, "telepon_gagal")
				return
			end

			-- Nomor benar ("0417") -> alur panggilan PRIBADI hanya untuk pemain yang berinteraksi (tidak memengaruhi/memindahkan teman lain!)
			sesi.sedangPanggilPemain[uidP] = true
			sesi.teleponSelesaiPemain[uidP] = true
			sesi.teleponSelesai = true
			remoteCerita:FireClient(pemain, "telepon_menyambung")

			task.spawn(function()
				-- 1) Suara telepon 3 kali ("duddd... dudd... dudd...")
				for i = 1, 3 do
					if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
					if sSambung and sSambung.Parent then
						sSambung.TimePosition = 0
						sSambung:Play()
					end
					task.wait(0.95)
					if sSambung and sSambung.Parent then sSambung:Stop() end
					if i < 3 then
						task.wait(0.50)
					end
				end

				-- 2) Aku: "Halo.. tolong aku" -> lalu suara telepon terputus (HANYA untuk pemain ini)
				task.wait(0.25)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
				kirimMonologPemain(pemain, "Halo.. tolong aku.")
				task.wait(2.8)

				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
				if sDesis and sDesis.Parent then
					sDesis.TimePosition = 0
					sDesis:Play()
				end
				task.wait(0.45)
				if sDesis and sDesis.Parent then sDesis:Stop() end

				if sGagal and sGagal.Parent then
					sGagal.TimePosition = 0
					sGagal:Play()
				end
				task.wait(1.65)
				if sGagal and sGagal.Parent then sGagal:Stop() end

				-- 3) Aku: "Aduh, teleponnya tidak tersambung..."
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then return end
				kirimMonologPemain(pemain, "Aduh, teleponnya tidak tersambung…")
				task.wait(3.4)

				-- 4) Meletakkan gagang telepon kembali (HANYA untuk pemain ini)
				if pemain and pemain.Parent == Players then
					remoteCerita:FireClient(pemain, "telepon_letak_gemetar")
				end
				sesi.teleponDipakaiSet[uidP] = nil
				if next(sesi.teleponDipakaiSet) == nil then
					if gagang then
						gagang.Transparency = 0
						local cfAwal = gagang.CFrame
						local cfTurun = cfGagangTurun
						for i = 1, 7 do
							local u = i / 7
							local jitter = Vector3.new((i % 2 == 0 and 0.045 or -0.045), 0.02 * (1 - u), (i % 2 == 0 and -0.035 or 0.035))
							if typeof(cfTurun) == "CFrame" then
								gagang.CFrame = cfAwal:Lerp(cfTurun, u) + jitter
							end
							task.wait(0.085)
						end
						if typeof(cfTurun) == "CFrame" then
							gagang.CFrame = cfTurun
						end
						if sGagang and sGagang.Parent then sGagang:Play() end
					else
						aturGagang(false)
						task.wait(0.55)
					end
				else
					task.wait(0.55)
				end

				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end
				remoteCerita:FireClient(pemain, "telepon_tutup_tahan_gerak")
				local humP = pemain.Character and pemain.Character:FindFirstChildOfClass("Humanoid")
				if humP then humP.WalkSpeed = 12; humP.JumpPower = 50; humP.JumpHeight = 7.2 end

				-- 5) Monolog & layar hitam "5 menit kemudian..." PRIBADI (tanpa memindahkan teman lain!)
				task.wait(0.85)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end
				kirimMonologPemain(pemain, "Petugas jaga pos di sini kemana ya?")
				task.wait(3.8)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end

				remoteCerita:FireClient(pemain, "layar_gelap_teks", {
					teks = "5 menit kemudian…",
					durasiTahan = 2.6,
				})
				task.wait(5.15)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end

				-- 6) Setelah beberapa menit: monolog lelah & berniat menunggu di dipan (PRIBADI)
				kirimMonologPemain(pemain, "Hhh.. lelah banget, petugas posnya juga nggak datang-datang.")
				task.wait(3.6)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end
				kirimMonologPemain(pemain, "Masih ada waktu sampai setengah enam. Aku tunggu di sini aja.")
				task.wait(4.1)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or sesi.sedangJumpscareJendela or sesi.jumpscareJendelaSelesai then
					sesi.sedangPanggilPemain[uidP] = false
					return
				end

				-- 7) Pemain ini siap tidur di dipan!
				sesi.sedangPanggilPemain[uidP] = false
				sesi.siapBasaBasiPemain[uidP] = true
				sesi.basaBasiSelesai = true
				remoteCerita:FireClient(pemain, "telepon_selesai")
				local humP2 = pemain.Character and pemain.Character:FindFirstChildOfClass("Humanoid")
				if humP2 then humP2.WalkSpeed = 12; humP2.JumpPower = 50; humP2.JumpHeight = 7.2 end
				if prKunci and prKunci:IsA("ProximityPrompt") and not sesi.sedangJumpscareJendela then
					prKunci.ActionText = sesi.pintuTerkunci and "Buka Pintu" or "Tutup Pintu"
					prKunci.Enabled = true
				end
				if prDipan and not sesi.sedangJumpscareJendela then
					prDipan.ActionText = "Istirahat"
					prDipan.Enabled = true
				end
				if not sesi.siapTidurAwal[uidP] then
					kirimObjektifPemain(pemain, "Istirahat di dipan.", true)
				end
			end)
		end
	end

	return sesi
end

local lastCeritaAt = {}

remoteCerita.OnServerEvent:Connect(function(pemain, aksi, arg)
	if not pemain or pemain.Parent ~= Players or type(aksi) ~= "string" then return end
	local now = os.clock()
	if lastCeritaAt[pemain.UserId] and (now - lastCeritaAt[pemain.UserId]) < 0.2 then return end
	lastCeritaAt[pemain.UserId] = now
	local sesi = sesiPerPemain[pemain]
	if sesi and sesi.tanganiAksi then
		sesi.tanganiAksi(pemain, aksi, arg)
	end
end)

Players.PlayerRemoving:Connect(function(pemain)
	lastCeritaAt[pemain.UserId] = nil
	sedangKembaliLobi[pemain.UserId] = nil
	bersihkanStashUser(pemain.UserId)
	PosKM20StoryService.keluarkanPemainDariSesi(pemain)
end)

return PosKM20StoryService
