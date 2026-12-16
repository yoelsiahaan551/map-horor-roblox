-- Bab9SampaiTamatService: Ruang Bawah Menara -> Lemari Seragam (PIN 6204) -> Ruang Kendali Lt 2 -> Kotak Jimat & Surat -> Tangga Belakang -> Puncak & Desa Kosong
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Bab9SampaiTamatService = {}
local PIN_LANTAI_2 = "6204"

local function buatToolJimat()
	local tool = Instance.new("Tool")
	tool.Name = "Jimat"
	tool.ToolTip = "Jimat kecil terbungkus kain kusam"
	tool.CanBeDropped = false
	tool.RequiresHandle = true

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.46, 0.20, 0.34)
	handle.Color = Color3.fromRGB(118, 106, 84)
	handle.Material = Enum.Material.Fabric
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	local tali = Instance.new("Part")
	tali.Name = "TaliJimat"
	tali.Size = Vector3.new(0.14, 0.22, 0.36)
	tali.Color = Color3.fromRGB(48, 38, 28)
	tali.Material = Enum.Material.Fabric
	tali.CanCollide = false
	tali.Massless = true
	tali.Parent = tool
	local w1 = Instance.new("WeldConstraint", handle)
	w1.Part0 = handle; w1.Part1 = tali
	tali.CFrame = handle.CFrame

	local kayu = Instance.new("Part")
	kayu.Name = "KayuJimat"
	kayu.Size = Vector3.new(0.18, 0.14, 0.14)
	kayu.Color = Color3.fromRGB(82, 54, 34)
	kayu.Material = Enum.Material.Wood
	kayu.CanCollide = false
	kayu.Massless = true
	kayu.Parent = tool
	local w2 = Instance.new("WeldConstraint", handle)
	w2.Part0 = handle; w2.Part1 = kayu
	kayu.CFrame = handle.CFrame * CFrame.new(0.18, 0, 0)

	return tool
end

local function buatToolKunciRuangBawah()
	local tool = Instance.new("Tool")
	tool.Name = "KunciRuangBawah"
	tool.ToolTip = "Kunci gembok tutup saluran ruang bawah menara"
	tool.CanBeDropped = false
	tool.RequiresHandle = true

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.14, 0.14, 0.72)
	handle.Color = Color3.fromRGB(218, 174, 72)
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	local kepala = Instance.new("Part")
	kepala.Name = "KepalaKunci"
	kepala.Size = Vector3.new(0.32, 0.08, 0.32)
	kepala.Color = Color3.fromRGB(218, 174, 72)
	kepala.Material = Enum.Material.Metal
	kepala.CanCollide = false
	kepala.Massless = true
	kepala.Parent = tool
	local w1 = Instance.new("WeldConstraint", handle)
	w1.Part0 = handle; w1.Part1 = kepala
	kepala.CFrame = handle.CFrame * CFrame.new(0, 0, -0.44)

	local gigi = Instance.new("Part")
	gigi.Name = "GigiKunci"
	gigi.Size = Vector3.new(0.18, 0.08, 0.18)
	gigi.Color = Color3.fromRGB(196, 152, 58)
	gigi.Material = Enum.Material.Metal
	gigi.CanCollide = false
	gigi.Massless = true
	gigi.Parent = tool
	local w2 = Instance.new("WeldConstraint", handle)
	w2.Part0 = handle; w2.Part1 = gigi
	gigi.CFrame = handle.CFrame * CFrame.new(0.12, 0, 0.24)

	return tool
end

function Bab9SampaiTamatService.PasangBab9Sampai16(ctx)
	local sesi = ctx.sesi
	local klon = ctx.klon
	local menaraMdl = ctx.menaraMdl
	local daftarAktif = ctx.daftarAktif
	local kirimObjektifSemua = ctx.kirimObjektifSemua
	local kirimMonologSemua = ctx.kirimMonologSemua
	local kirimObjektifPemainCtx = ctx.kirimObjektifPemain
	local kirimMonologPemainCtx = ctx.kirimMonologPemain
	local remoteCerita = ctx.remoteCerita

	if not menaraMdl then return end
	local gedung = menaraMdl:FindFirstChild("GedungBawahMenara")
	local fBab9 = gedung and gedung:FindFirstChild("InteriorBab9_11")
	if not fBab9 then return end

	local sumberSapuan = fBab9:FindFirstChild("SumberSapuanMerah")
	local lemariMdl = fBab9:FindFirstChild("LemariTinggiMenara")
	local pintuLem = lemariMdl and lemariMdl:FindFirstChild("PintuLemariMenara")
	local gagangLem = lemariMdl and lemariMdl:FindFirstChild("GagangLemariMenara")
	local rakTengah = lemariMdl and lemariMdl:FindFirstChild("RakTengahLemari")
	local cahDalamLem = rakTengah and rakTengah:FindFirstChild("CahayaDalamLemariMenara")
	local topiMdl = lemariMdl and lemariMdl:FindFirstChild("TopiBiruPakHadi")
	local seragamMdl = lemariMdl and lemariMdl:FindFirstChild("SeragamPetugasLemari")
	local sakuDada = seragamMdl and seragamMdl:FindFirstChild("SakuDada")
	local kertasSaku = seragamMdl and seragamMdl:FindFirstChild("KertasSaku")
	local prCekLem = pintuLem and pintuLem:FindFirstChild("PromptCekLemariMenara")
	local prSaku = sakuDada and sakuDada:FindFirstChild("PromptPeriksaSaku")
	local prBacaUlang = sakuDada and sakuDada:FindFirstChild("PromptBacaUlangPin")
	local suratIdentitasMdl = lemariMdl and lemariMdl:FindFirstChild("SuratIdentitasLemari")
	local lembarSI = suratIdentitasMdl and suratIdentitasMdl:FindFirstChild("LembarSuratIdentitas")
	local prSuratIdentitas = lembarSI and lembarSI:FindFirstChild("PromptBacaSuratIdentitas")

	local kepalaMdl = lemariMdl and lemariMdl:FindFirstChild("KepalaMisteriusLemari")
	if kepalaMdl then kepalaMdl:Destroy() end

	local ruangAtas = menaraMdl:FindFirstChild("RuangKendaliAtas")
	local pintuLantai2 = ruangAtas and ruangAtas:FindFirstChild("PintuRuangKendaliLantai2")
	local gagangLantai2 = ruangAtas and ruangAtas:FindFirstChild("GagangPintuKendali")
	local keypadLantai2 = ruangAtas and ruangAtas:FindFirstChild("KeypadPintuLantai2")
	local lampuKeypad2 = ruangAtas and ruangAtas:FindFirstChild("LampuKeypadLantai2")
	local prPintuLantai2 = pintuLantai2 and pintuLantai2:FindFirstChild("PromptPintuLantai2")
	local bukuJagaMdl = ruangAtas and ruangAtas:FindFirstChild("BukuJagaMenara")
	if bukuJagaMdl then bukuJagaMdl:Destroy() end

	sesi.pembacaAktif = sesi.pembacaAktif or {}
	local kotakMdl = ruangAtas and ruangAtas:FindFirstChild("KotakJimatMenara")
	local kotakBawah = kotakMdl and kotakMdl:FindFirstChild("KotakBawah")
	local tutupKotak = kotakMdl and kotakMdl:FindFirstChild("TutupKotak")
	local kaitKotak = kotakMdl and kotakMdl:FindFirstChild("KaitKotak")
	local cahKotak = kotakBawah and kotakBawah:FindFirstChild("CahayaDalamKotak")
	local suratDalam = kotakMdl and kotakMdl:FindFirstChild("SuratDalamKotak")
	local prKotak = kotakBawah and kotakBawah:FindFirstChild("PromptBukaKotak")
	if prKotak and prKotak:IsA("ProximityPrompt") then prKotak.Enabled = false end
	local prSuratDesa = suratDalam and suratDalam:FindFirstChild("PromptBacaSuratDesa")
	local telMenaraMdl = ruangAtas and ruangAtas:FindFirstChild("TeleponDaruratMenara")
	local bodiTelMenara = telMenaraMdl and telMenaraMdl:FindFirstChild("BodiTelepon")
	local gagangTelMenara = telMenaraMdl and telMenaraMdl:FindFirstChild("GagangTelepon")
	local cfGagangTelAsli = gagangTelMenara and gagangTelMenara:IsA("BasePart") and gagangTelMenara.CFrame or nil
	local suaraGagangTelMenara = bodiTelMenara and bodiTelMenara:FindFirstChild("SuaraGagang")
	local suaraNadaSambungTel = bodiTelMenara and bodiTelMenara:FindFirstChild("SuaraNadaSambung")
	local suaraNadaGagalTel = bodiTelMenara and bodiTelMenara:FindFirstChild("SuaraNadaGagal")
	local prTelMenara = bodiTelMenara and bodiTelMenara:FindFirstChild("PromptTeleponMenara")
	if prTelMenara and prTelMenara:IsA("ProximityPrompt") then prTelMenara.Enabled = false end

	local panelSinyalLama = ruangAtas and ruangAtas:FindFirstChild("PanelSinyalLama")
	local tanggaBelakang = menaraMdl:FindFirstChild("TanggaBelakangMenara")
	local bordes0 = tanggaBelakang and tanggaBelakang:FindFirstChild("Bordes_0")
	local prNaikPuncak = bordes0 and bordes0:FindFirstChild("PromptNaikPuncakMenara", true)
	local blokTanggaPuncakBawah = tanggaBelakang and tanggaBelakang:FindFirstChild("BlokAksesTanggaPuncakBawah")
	local puncakMdl = menaraMdl:FindFirstChild("PelataranPuncakMenara")
	local lantaiPuncak = puncakMdl and puncakMdl:FindFirstChild("LantaiPelataranUtama")
	local prTurunLantai2 = lantaiPuncak and lantaiPuncak:FindFirstChild("PromptTurunLantai2", true)
	local panelPemancar = puncakMdl and puncakMdl:FindFirstChild("PanelPemancarPuncak")
	local kabinetPemancar = panelPemancar and panelPemancar:FindFirstChild("KabinetPemancar")
	local prPemancar = kabinetPemancar and kabinetPemancar:FindFirstChild("PromptPanelPemancar")
	local kotakListrik = puncakMdl and puncakMdl:FindFirstChild("KotakListrikPuncak")
	local badanKotakListrik = kotakListrik and kotakListrik:FindFirstChild("BadanKotakListrik")
	local prKotakListrik = badanKotakListrik and badanKotakListrik:FindFirstChild("PromptKotakListrik")
	local relaiTerpasang = panelPemancar and panelPemancar:FindFirstChild("ModulRelaiTerpasang")
	local koilTerpasang = panelPemancar and panelPemancar:FindFirstChild("KoilRelaiTerpasang")
	local lampuIndPemancar = panelPemancar and panelPemancar:FindFirstChild("LampuIndikatorPemancar")
	local cahayaIndPemancar = lampuIndPemancar and lampuIndPemancar:FindFirstChild("CahayaIndikatorPemancar")
	local layarPemancar = panelPemancar and panelPemancar:FindFirstChild("LayarStatusPemancar")
	local bgLayarPemancar = layarPemancar and layarPemancar:FindFirstChild("BgLayarPemancar", true)
	local strokeLayarPemancar = layarPemancar and layarPemancar:FindFirstChild("StrokeLayar", true)
	local teksLayarPemancar = layarPemancar and layarPemancar:FindFirstChild("TeksStatusPemancar", true)
	sesi.sedangTransisiPuncak = sesi.sedangTransisiPuncak or {}
	sesi.pemainDiPuncak = sesi.pemainDiPuncak or {}
	sesi.pemainSudahTurunSetelahPemancar = sesi.pemainSudahTurunSetelahPemancar or {}
	sesi.progresPribadiMenaraAktif = false
	sesi.progresPribadiMenaraDimulaiPemain = sesi.progresPribadiMenaraDimulaiPemain or {}
	sesi.modulRelaiTerpasangPemain = sesi.modulRelaiTerpasangPemain or {}
	sesi.pemancarAktifPemain = sesi.pemancarAktifPemain or {}
	sesi.teleponMenaraSelesaiPemain = sesi.teleponMenaraSelesaiPemain or {}
	sesi.endingPemainBerjalan = sesi.endingPemainBerjalan or {}
	sesi.sedangCekTelMenaraPemain = sesi.sedangCekTelMenaraPemain or {}
	sesi.sedangPanggilTelMenaraPemain = sesi.sedangPanggilTelMenaraPemain or {}
	sesi.telMenaraDipakaiOlehPemain = sesi.telMenaraDipakaiOlehPemain or {}
	sesi.adalahMabar = sesi.adalahMabar or (#daftarAktif() > 1) or ((tonumber(sesi.kapasitas) or 1) > 1) or (sesi.mode ~= nil and sesi.mode ~= "SOLO")
	local remStatusBab9 = game:GetService("ReplicatedStorage"):FindFirstChild("HorrorRemotes")
		and game:GetService("ReplicatedStorage").HorrorRemotes:FindFirstChild("StatusKeberangkatan")

	local function kirimMonologPemainBab9(pemain, teks)
		if not pemain or pemain.Parent ~= Players then return end
		if kirimMonologPemainCtx then
			kirimMonologPemainCtx(pemain, teks)
		elseif remStatusBab9 then
			remStatusBab9:FireClient(pemain, { jenis = "pengumuman", teks = teks, gaya = "normal" })
		elseif kirimMonologSemua then
			kirimMonologSemua(teks)
		end
	end

	local function kirimObjektifPemainBab9(pemain, teks)
		if not pemain or pemain.Parent ~= Players then return end
		if kirimObjektifPemainCtx then
			kirimObjektifPemainCtx(pemain, teks, true)
		elseif remStatusBab9 then
			remStatusBab9:FireClient(pemain, {
				jenis = "fase",
				nama = "perbarui_objektif",
				tujuan = teks,
				objektifUtama = true,
			})
		elseif kirimObjektifSemua then
			kirimObjektifSemua(teks)
		end
	end

	local function tahapPemancarPemain(uid)
		if sesi.pemancarAktifPemain[uid] then
			return "aktif"
		elseif sesi.modulRelaiTerpasangPemain[uid] then
			return "terpasang"
		else
			return "mati"
		end
	end

	local function sinkronkanVisualPuncakPemain(pemain)
		if not pemain or pemain.Parent ~= Players then return end
		local uid = pemain.UserId
		remoteCerita:FireClient(pemain, "bab9_sinkron_status_puncak_pribadi", {
			tahap = tahapPemancarPemain(uid),
			telSelesai = (sesi.teleponMenaraSelesaiPemain[uid] == true),
			pintuLantai2Terbuka = (sesi.pintuLantai2Terbuka == true),
			aksesPuncakTerbuka = (sesi.pintuBelakangTerbuka == true),
			panelPemancar = panelPemancar,
			panelSinyalLama = panelSinyalLama,
			prPemancar = prPemancar,
			kotakListrik = kotakListrik,
			prKotakListrik = prKotakListrik,
			prTelMenara = prTelMenara,
		})
	end

	if prTurunLantai2 and prTurunLantai2:IsA("ProximityPrompt") then
		prTurunLantai2.Enabled = true
		prTurunLantai2.ActionText = "Turun ke Lantai 2"
		prTurunLantai2.ObjectText = "Tangga Menara · Ruang Kendali"
		prTurunLantai2.KeyboardKeyCode = Enum.KeyCode.E
		prTurunLantai2.MaxActivationDistance = 12
		prTurunLantai2.RequiresLineOfSight = false
	end

	-- Penghalang server bawah hanya mengunci sebelum pintu belakang/akses puncak dibuka.
	-- Setelah akses terbuka, kunci naik ulang berlaku PER-PEMAIN (khusus yang sudah turun lewat E setelah mengaktifkan pemancarnya sendiri),
	-- sehingga rekan tim yang belum naik tetap bisa menyusul ke puncak!
	local function aturBlokTanggaPuncakBawahServer(terkunci)
		if blokTanggaPuncakBawah and blokTanggaPuncakBawah:IsA("BasePart") then
			blokTanggaPuncakBawah.CanCollide = (terkunci == true)
		end
	end
	local function aturKunciTanggaBawahPemain(pemain, terkunci)
		if not pemain then return end
		sesi.pemainSudahTurunSetelahPemancar[pemain] = terkunci and true or nil
		if pemain.Parent == Players then
			remoteCerita:FireClient(pemain, "bab9_kunci_tangga_bawah", {
				terkunci = (terkunci == true),
				blokBawah = blokTanggaPuncakBawah,
			})
		end
	end
	aturBlokTanggaPuncakBawahServer(true)

	local function aturVisualPemancar(tahap)
		local colInd, colCah, brtCah, rngCah, colBg, colSt, colTxt, txtStatus
		local colPanelLt2 = Color3.fromRGB(140, 44, 38)
		local matPanelLt2 = Enum.Material.SmoothPlastic
		if tahap == "terpasang" then
			if relaiTerpasang and relaiTerpasang:IsA("BasePart") then relaiTerpasang.Transparency = 0 end
			if koilTerpasang and koilTerpasang:IsA("BasePart") then koilTerpasang.Transparency = 0 end
			colInd = Color3.fromRGB(246, 184, 54)
			colCah = Color3.fromRGB(255, 198, 72)
			brtCah, rngCah = 1.35, 17
			colBg = Color3.fromRGB(28, 22, 12)
			colSt = Color3.fromRGB(246, 184, 54)
			colTxt = Color3.fromRGB(255, 212, 102)
			txtStatus = "RELAI TERPASANG\nKABEL LISTRIK KONSLET!"
			colPanelLt2 = Color3.fromRGB(224, 168, 52)
			matPanelLt2 = Enum.Material.Neon
		elseif tahap == "aktif" then
			if relaiTerpasang and relaiTerpasang:IsA("BasePart") then relaiTerpasang.Transparency = 0 end
			if koilTerpasang and koilTerpasang:IsA("BasePart") then koilTerpasang.Transparency = 0 end
			colInd = Color3.fromRGB(64, 242, 120)
			colCah = Color3.fromRGB(80, 255, 138)
			brtCah, rngCah = 2.2, 24
			colBg = Color3.fromRGB(12, 32, 20)
			colSt = Color3.fromRGB(72, 240, 126)
			colTxt = Color3.fromRGB(116, 255, 158)
			txtStatus = "PEMANCAR AKTIF\nSINYAL 0417 PULIH"
			colPanelLt2 = Color3.fromRGB(68, 238, 122)
			matPanelLt2 = Enum.Material.Neon
		else
			if relaiTerpasang and relaiTerpasang:IsA("BasePart") then relaiTerpasang.Transparency = 1 end
			if koilTerpasang and koilTerpasang:IsA("BasePart") then koilTerpasang.Transparency = 1 end
			colInd = Color3.fromRGB(246, 184, 54)
			colCah = Color3.fromRGB(255, 198, 72)
			brtCah, rngCah = 1.10, 15
			colBg = Color3.fromRGB(26, 22, 12)
			colSt = Color3.fromRGB(246, 184, 54)
			colTxt = Color3.fromRGB(255, 212, 102)
			txtStatus = "MENUNGGU RELAI\nPASANG MODUL B-03"
			colPanelLt2 = Color3.fromRGB(210, 160, 48)
			matPanelLt2 = Enum.Material.Neon
		end

		if lampuIndPemancar and lampuIndPemancar:IsA("BasePart") then lampuIndPemancar.Color = colInd end
		if cahayaIndPemancar and cahayaIndPemancar:IsA("PointLight") then
			cahayaIndPemancar.Color = colCah
			cahayaIndPemancar.Brightness = brtCah
			cahayaIndPemancar.Range = rngCah
		end
		if bgLayarPemancar and bgLayarPemancar:IsA("Frame") then bgLayarPemancar.BackgroundColor3 = colBg end
		if strokeLayarPemancar and strokeLayarPemancar:IsA("UIStroke") then strokeLayarPemancar.Color = colSt end
		if teksLayarPemancar and teksLayarPemancar:IsA("TextLabel") then
			teksLayarPemancar.Text = txtStatus
			teksLayarPemancar.TextColor3 = colTxt
		end
		if panelSinyalLama then
			for i = 1, 4 do
				local lp = panelSinyalLama:FindFirstChild("LampuPanel_" .. i)
				if lp and lp:IsA("BasePart") then
					lp.Color = colPanelLt2
					lp.Material = matPanelLt2
				end
			end
		end
	end

	aturVisualPemancar("mati")
	if prNaikPuncak and prNaikPuncak:IsA("ProximityPrompt") then prNaikPuncak.Enabled = false end
	if prPemancar and prPemancar:IsA("ProximityPrompt") then prPemancar.Enabled = false end
	if prKotakListrik and prKotakListrik:IsA("ProximityPrompt") then prKotakListrik.Enabled = false end

	local pintuBesiLantai = menaraMdl:FindFirstChild("PintuBesiLantaiAkses") or (gedung and gedung:FindFirstChild("PintuBesiLantaiAkses"))
	local titikPromptLantai = pintuBesiLantai and pintuBesiLantai:FindFirstChild("TitikPromptKodeLantai")
	local badanRakAkses = titikPromptLantai
	local prGeserRak = titikPromptLantai and titikPromptLantai:FindFirstChild("PromptKodeLantai")
	local prTurunSelokan = titikPromptLantai and titikPromptLantai:FindFirstChild("PromptTurunSelokan")
	local tbt = menaraMdl:FindFirstChild("RuangBawahTanahMenara") and menaraMdl.RuangBawahTanahMenara:FindFirstChild("TanggaBawahTanah")
	local dasarSumur = tbt and tbt:FindFirstChild("LantaiDasarSumur")
	local mulutGelap = tbt and tbt:FindFirstChild("MulutHuluGelap")
	sesi.pemainTurunSelokan = sesi.pemainTurunSelokan or {}
	local daunManhole = pintuBesiLantai and pintuBesiLantai:FindFirstChild("DaunManholeModel")
	local gembokSaluran = pintuBesiLantai and pintuBesiLantai:FindFirstChild("GembokSaluranBawah")
	local gantunganKunci = ruangAtas and ruangAtas:FindFirstChild("GantunganKunciDinding")
	local papanGantungan = gantunganKunci and gantunganKunci:FindFirstChild("PapanGantungan")
	local cahGantunganKunci = papanGantungan and papanGantungan:FindFirstChild("CahayaGantunganKunci")
	local prAmbilKunciDinding = papanGantungan and papanGantungan:FindFirstChild("PromptAmbilKunciDinding")
	if prAmbilKunciDinding and prAmbilKunciDinding:IsA("ProximityPrompt") then
		prAmbilKunciDinding.Enabled = false
	end
	local kunciBawahVisual = ruangAtas and ruangAtas:FindFirstChild("KunciGembokBawahVisual", true)

	local function aturVisualKunciKotak(tampil)
		if kunciBawahVisual then
			for _, p in ipairs(kunciBawahVisual:GetDescendants()) do
				if p:IsA("BasePart") then
					p.Transparency = tampil and 0 or 1
				end
			end
		end
		if cahGantunganKunci and cahGantunganKunci:IsA("PointLight") then
			cahGantunganKunci.Enabled = (tampil == true)
			cahGantunganKunci.Brightness = (sesi.suratDesaDibaca == true) and 0.95 or 0.45
		end
		if not tampil and prAmbilKunciDinding and prAmbilKunciDinding:IsA("ProximityPrompt") then
			prAmbilKunciDinding.Enabled = false
		end
	end

	local function pastikanKunciRuangBawahPemain(anggota)
		if not anggota or anggota.Parent ~= Players then return end
		local bp = anggota:FindFirstChildOfClass("Backpack") or anggota:WaitForChild("Backpack", 4)
		local kar = anggota.Character
		if not bp or bp.Parent ~= anggota then return end
		local sudahAda = bp:FindFirstChild("KunciRuangBawah") or (kar and kar:FindFirstChild("KunciRuangBawah"))
		if not sudahAda then
			buatToolKunciRuangBawah().Parent = bp
		end
	end

	local function berikanKunciRuangBawah()
		sesi.punyaKunciRuangBawah = true
		aturVisualKunciKotak(false)
		for _, anggota in ipairs(daftarAktif()) do
			pastikanKunciRuangBawahPemain(anggota)
		end
	end

	sesi._connRespawnBab9 = sesi._connRespawnBab9 or {}
	local function pantauRespawnBab9Pemain(p)
		if not p or sesi._connRespawnBab9[p] then return end
		sesi._connRespawnBab9[p] = p.CharacterAdded:Connect(function()
			task.delay(0.5, function()
				if klon and klon.Parent and (table.find(daftarAktif(), p) ~= nil) then
					if sesi.punyaKunciRuangBawah and not sesi.rakDigeser then
						pastikanKunciRuangBawahPemain(p)
					end
				end
			end)
		end)
	end
	for _, anggota in ipairs(daftarAktif()) do
		pantauRespawnBab9Pemain(anggota)
	end

	local function hapusKunciRuangBawah()
		for _, anggota in ipairs(daftarAktif()) do
			for _, wadah in ipairs({ anggota:FindFirstChildOfClass("Backpack"), anggota.Character }) do
				if wadah then
					local tk = wadah:FindFirstChild("KunciRuangBawah")
					if tk and tk:IsA("Tool") then tk:Destroy() end
				end
			end
		end
	end
	local palangKunciLantai = daunManhole and daunManhole:FindFirstChild("PalangKunciTengah")
	local ledPalangLantai = daunManhole and daunManhole:FindFirstChild("LedKunciPalang")
	local panelKodeLantai = pintuBesiLantai and pintuBesiLantai:FindFirstChild("PanelKodeLantai")
	local ledIndikatorLantai = panelKodeLantai and panelKodeLantai:FindFirstChild("LedIndikatorLantai")
	local teksStatusKodeLantai = panelKodeLantai and panelKodeLantai:FindFirstChild("TeksStatusKodeLantai", true)

	local function bukaPenutupBesiLantai(pakaiAnimasi)
		local warnaHijau = Color3.fromRGB(78, 214, 112)
		if ledPalangLantai then ledPalangLantai.Color = warnaHijau end
		if ledIndikatorLantai then
			ledIndikatorLantai.Color = warnaHijau
			local pl = ledIndikatorLantai:FindFirstChildOfClass("PointLight")
			if pl then pl.Color = warnaHijau end
		end
		if teksStatusKodeLantai and teksStatusKodeLantai:IsA("TextLabel") then
			teksStatusKodeLantai.Text = "TERBUKA"
			teksStatusKodeLantai.TextColor3 = warnaHijau
		end
		if not daunManhole then return end
		-- Buka & hilangkan gembok 3D pada saluran bawah
		if gembokSaluran and gembokSaluran.Parent then
			if not pakaiAnimasi then
				for _, gp in ipairs(gembokSaluran:GetDescendants()) do
					if gp:IsA("BasePart") then gp.Transparency = 1 end
				end
			else
				local bel = gembokSaluran:FindFirstChild("BelengguGembok")
				if bel then
					for _, bpB in ipairs(bel:GetDescendants()) do
						if bpB:IsA("BasePart") then
							TweenService:Create(bpB, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
								CFrame = bpB.CFrame + Vector3.new(0, 0.24, 0),
							}):Play()
						end
					end
				end
				task.delay(0.22, function()
					if gembokSaluran and gembokSaluran.Parent then
						for _, gp in ipairs(gembokSaluran:GetDescendants()) do
							if gp:IsA("BasePart") then
								TweenService:Create(gp, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
									Transparency = 1,
									CFrame = gp.CFrame + Vector3.new(0.25, -0.18, 0.22),
								}):Play()
							end
						end
					end
				end)
			end
		end
		local cfAwal = daunManhole:GetPivot()
		-- Geser & putar tutup gorong-gorong bulat ke lantai samping kiri sehingga sumur terbuka penuh
		local cfAkhir = (cfAwal + Vector3.new(-4.15, 0.02, -1.15)) * CFrame.Angles(0, math.rad(52), 0)
		if not pakaiAnimasi then
			daunManhole:PivotTo(cfAkhir)
			return
		end
		if palangKunciLantai then
			TweenService:Create(palangKunciLantai, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CFrame = palangKunciLantai.CFrame + Vector3.new(-0.28, 0, 0),
			}):Play()
		end
		task.delay(0.24, function()
			local nv = Instance.new("NumberValue")
			nv.Value = 0
			local conn = nv.Changed:Connect(function(v)
				if daunManhole and daunManhole.Parent then
					local angkat = math.sin(v * math.pi) * 0.08
					daunManhole:PivotTo(cfAwal:Lerp(cfAkhir, v) + Vector3.new(0, angkat, 0))
				end
			end)
			local tw = TweenService:Create(nv, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Value = 1 })
			tw.Completed:Connect(function()
				conn:Disconnect()
				nv:Destroy()
				if daunManhole and daunManhole.Parent then daunManhole:PivotTo(cfAkhir) end
			end)
			tw:Play()
		end)
	end
	local rbtMdl = menaraMdl:FindFirstChild("RuangBawahTanahMenara")
	local aulaMdl = rbtMdl and rbtMdl:FindFirstChild("AulaPenyimpananBawahTanah")
	local lantaiAula = aulaMdl and aulaMdl:FindFirstChild("LantaiAula")
	local pintuBesiMdl = rbtMdl and rbtMdl:FindFirstChild("PintuBesiLorongServis")
	local daunPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("DaunPintuBesi")
	local prPintuBesi = daunPintuBesi and daunPintuBesi:FindFirstChild("PromptPeriksaPintuBesi", true)

	local function bersihkanTerrainBawahTanah()
		local terrain = workspace.Terrain
		if not terrain or not lantaiAula then return end
		pcall(function()
			-- Aula diperbesar 165 stud (margin +5 stud di luar dinding agar voxel terrain tidak menembus tembok selatan/utara/samping)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(0, 9.0, 11.75)), Vector3.new(178.0, 18.6, 83.5), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-17.0, 9.0, -38.25)), Vector3.new(142.0, 18.6, 24.5), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-92.0, 7.2, 5.0)), Vector3.new(28.0, 15.5, 72.0), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(92.0, 7.2, 25.5)), Vector3.new(28.0, 15.5, 28.0), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(0, 8.0, 105.0)), Vector3.new(24.0, 17.0, 118.0), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-7.5, 21.5, 159.5)), Vector3.new(8.5, 47.0, 8.5), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-9.5, 42.8, 163.0)), Vector3.new(12.0, 4.0, 25.0), Enum.Material.Air)
			-- Ganti voxel Grass/LeafyGrass tepat di atas plafon Aula, ruang samping, dan Labirin menjadi Ground agar helai rumput 3D tidak menembus plafon bawah tanah
			local regPlafon = Region3.new(
				lantaiAula.Position + Vector3.new(-112, 10, -160),
				lantaiAula.Position + Vector3.new(186, 28, 72)
			):ExpandToGrid(4)
			terrain:ReplaceMaterial(regPlafon, 4, Enum.Material.Grass, Enum.Material.Ground)
			terrain:ReplaceMaterial(regPlafon, 4, Enum.Material.LeafyGrass, Enum.Material.Ground)
		end)
	end

	local pintuBelakang = ruangAtas and ruangAtas:FindFirstChild("PintuBelakangLantai2")
	local gagangBelakang = ruangAtas and ruangAtas:FindFirstChild("GagangPintuBelakang")
	local prPintuBelakang = pintuBelakang and pintuBelakang:FindFirstChild("PromptPintuBelakang")


	-- Sembunyikan isi lemari sebelum lemari dibuka
	local isiLemariTertutup = {}
	for _, item in ipairs({ topiMdl, seragamMdl, suratIdentitasMdl }) do
		if item then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					isiLemariTertutup[d] = d.Transparency
					d.Transparency = 1
				end
			end
		end
	end

	local function adalahAnggotaSesi(pemain)
		if not pemain or pemain.Parent ~= Players then return false end
		for _, p in ipairs(daftarAktif()) do
			if p == pemain then return true end
		end
		return false
	end

	-- Blok tangga dalam aktif sampai pemain menemukan PIN 6204
	local tanggaDalam = fBab9:FindFirstChild("TanggaDalamMenara")
	local function aturBlokTangga(aktif)
		if not tanggaDalam then return end
		local b1 = tanggaDalam:FindFirstChild("BlokAksesTanggaDepan")
		local b2 = tanggaDalam:FindFirstChild("BlokAksesTanggaSamping")
		if aktif and not b1 then
			local acuan = tanggaDalam:FindFirstChild("AnakTangga_1")
			if acuan and acuan:IsA("BasePart") then
				b1 = Instance.new("Part")
				b1.Name = "BlokAksesTanggaDepan"
				b1.Anchored = true; b1.CanCollide = true; b1.Transparency = 1
				b1.Size = Vector3.new(4.60, 13.20, 1.40)
				b1.Position = acuan.Position + Vector3.new(0.20, 5.58, 0.25)
				b1.Parent = tanggaDalam

				b2 = Instance.new("Part")
				b2.Name = "BlokAksesTanggaSamping"
				b2.Anchored = true; b2.CanCollide = true; b2.Transparency = 1
				b2.Size = Vector3.new(0.65, 13.20, 13.50)
				b2.Position = acuan.Position + Vector3.new(-1.80, 5.58, -6.00)
				b2.Parent = tanggaDalam
			end
		else
			if b1 and b1:IsA("BasePart") then b1.CanCollide = aktif end
			if b2 and b2:IsA("BasePart") then b2.CanCollide = aktif end
		end
	end
	aturBlokTangga(true)
	if tanggaDalam then
		local bDepan = tanggaDalam:FindFirstChild("BlokAksesTanggaDepan")
		if bDepan and bDepan:IsA("BasePart") then
			local hintCooldown = {}
			bDepan.Touched:Connect(function(hit)
				if not bDepan.CanCollide or sesi.sakuDiperiksa then return end
				local plr = Players:GetPlayerFromCharacter(hit and hit.Parent)
				if not plr or not adalahAnggotaSesi(plr) then return end
				local now = os.clock()
				if (hintCooldown[plr.UserId] or 0) + 6.0 > now then return end
				hintCooldown[plr.UserId] = now
				if kirimMonologSemua then
					kirimMonologSemua("Periksa lemari di lantai dasar dulu sebelum naik ke lantai 2.")
				end
			end)
		end
	end

	for _, namaPromptLama in ipairs({ "PromptDengarLemari", "PromptGeserKursi", "PromptAngkatPengait" }) do
		local prLama = fBab9:FindFirstChild(namaPromptLama, true)
		if prLama and prLama:IsA("ProximityPrompt") then
			prLama.Enabled = false
		end
	end

	sesi.saatPemainKeluarBab9 = function(pemainKeluar)
		if not pemainKeluar then return end
		local uid = pemainKeluar.UserId
		if sesi.pembacaAktif then sesi.pembacaAktif[pemainKeluar] = nil end
		if sesi.sedangTransisiPuncak then sesi.sedangTransisiPuncak[pemainKeluar] = nil end
		if sesi.pemainDiPuncak then sesi.pemainDiPuncak[pemainKeluar] = nil end
		if sesi.pemainSudahTurunSetelahPemancar then sesi.pemainSudahTurunSetelahPemancar[pemainKeluar] = nil end
		if sesi.pemainTurunSelokan then sesi.pemainTurunSelokan[pemainKeluar] = nil end
		if uid then
			if sesi.progresPribadiMenaraDimulaiPemain then sesi.progresPribadiMenaraDimulaiPemain[uid] = nil end
			if sesi.sedangCekTelMenaraPemain then sesi.sedangCekTelMenaraPemain[uid] = nil end
			if sesi.sedangPanggilTelMenaraPemain then sesi.sedangPanggilTelMenaraPemain[uid] = nil end
			if sesi.telMenaraDipakaiOlehPemain then sesi.telMenaraDipakaiOlehPemain[uid] = nil end
			if sesi.endingPemainBerjalan then sesi.endingPemainBerjalan[uid] = nil end
		end
	end

	local function gerakkanPintuEngsel(partPintu, partGagang, sumbuEngselOffset, sudutYDerajat, durasi, matikanCollide)
		if not partPintu then return end
		local cfTutup = partPintu:GetAttribute("_SavedCFTutupWorld") or partPintu.CFrame
		if not partPintu:GetAttribute("_SavedCFTutupWorld") then
			partPintu:SetAttribute("_SavedCFTutupWorld", cfTutup)
		end
		if matikanCollide then partPintu.CanCollide = false end
		local engsel = cfTutup * sumbuEngselOffset
		local cfTarget = engsel * CFrame.Angles(0, math.rad(sudutYDerajat), 0) * sumbuEngselOffset:Inverse()
		TweenService:Create(partPintu, TweenInfo.new(durasi, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			CFrame = cfTarget,
		}):Play()
		if partGagang then
			local off = partGagang:GetAttribute("OffsetDariPintu") or partPintu.CFrame:ToObjectSpace(partGagang.CFrame)
			TweenService:Create(partGagang, TweenInfo.new(durasi, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = cfTarget * off,
			}):Play()
		end
	end

	local function bukaTutupKotak()
		if not tutupKotak then return end
		local cfTutup = tutupKotak.CFrame
		local engsel = cfTutup * CFrame.new(0, 0, -tutupKotak.Size.Z / 2)
		local cfTarget = engsel * CFrame.Angles(math.rad(-88), 0, 0) * CFrame.new(0, 0, tutupKotak.Size.Z / 2)
		TweenService:Create(tutupKotak, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			CFrame = cfTarget,
		}):Play()
		if kaitKotak then
			local off = kaitKotak:GetAttribute("OffsetDariTutup") or tutupKotak.CFrame:ToObjectSpace(kaitKotak.CFrame)
			TweenService:Create(kaitKotak, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = cfTarget * off,
			}):Play()
		end
	end

	-- =========================================================================
	-- BAB 9: RUANG BAWAH -> LEMARI -> LANTAI 2 -> KOTAK & SURAT -> PUNCAK
	-- =========================================================================
	function sesi.aturBab10Admin()
		sesi.bab9Dimulai = true
		sesi.lemariDibuka = true
		sesi.sakuDiperiksa = true
		sesi.suratIdentitasDibaca = true
		sesi.pintuLantai2Terbuka = true
		local selesaikanCutsceneSeragam
	if prCekLem then prCekLem.Enabled = false end
		if prSaku then prSaku.Enabled = false end
		if prSuratIdentitas then prSuratIdentitas.Enabled = false end
		if prBacaUlang then
			prBacaUlang.ActionText = "Baca Kode"
			prBacaUlang.Enabled = true
		end
		if prSuratIdentitas then
			prSuratIdentitas.ActionText = "Baca Catatan"
			prSuratIdentitas.Enabled = true
		end
		if kertasSaku then kertasSaku.Transparency = 1 end
		for partIsi, trAsli in pairs(isiLemariTertutup) do
			if partIsi and partIsi.Parent then partIsi.Transparency = trAsli end
		end
		if cahDalamLem and cahDalamLem:IsA("PointLight") then
			cahDalamLem.Color = Color3.fromRGB(220, 228, 240)
			cahDalamLem.Range = 12
			cahDalamLem.Brightness = 0.85
		end
		if pintuLem then
			gerakkanPintuEngsel(pintuLem, gagangLem, CFrame.new(-pintuLem.Size.X / 2, 0, 0), -85, 0.05, false)
		end
		aturBlokTangga(false)
		if prPintuLantai2 then prPintuLantai2.Enabled = false end
		if lampuKeypad2 and lampuKeypad2:IsA("BasePart") then
			lampuKeypad2.Color = Color3.fromRGB(48, 220, 96)
		end
		if keypadLantai2 then
			local lbl = keypadLantai2:FindFirstChild("TextLabel", true)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = "BUKA"
				lbl.TextColor3 = Color3.fromRGB(72, 235, 118)
			end
		end
		if pintuLantai2 then
			gerakkanPintuEngsel(pintuLantai2, gagangLantai2, CFrame.new(0, 0, -pintuLantai2.Size.Z / 2), -90, 0.05, true)
		end
		sesi.cutsceneSeragamSelesai = true
		if prKotak then prKotak.Enabled = true end
		if prTelMenara and prTelMenara:IsA("ProximityPrompt") then prTelMenara.Enabled = true end
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "bab9_akses_pin_lantai2")
		end
	end

	function sesi.aturBab11Admin()
		sesi.aturBab10Admin()
		sesi.kotakDibuka = true
		sesi.suratDesaDibaca = true
		sesi.sudahPunyaPinBasement = true
		berikanKunciRuangBawah()
		if prKotak then prKotak.Enabled = false end
		bukaTutupKotak()
		if suratDalam then suratDalam.Transparency = 0 end
		if cahKotak and cahKotak:IsA("PointLight") then cahKotak.Brightness = 0.75 end
		if prSuratDesa then
			prSuratDesa.KeyboardKeyCode = Enum.KeyCode.E
			prSuratDesa.ActionText = "Baca Ulang Surat"
			prSuratDesa.Enabled = true
		end
		if prPintuBelakang then
			prPintuBelakang.Enabled = false
		end
		if prGeserRak then
			prGeserRak.ObjectText = "Gembok Saluran Bawah"
			prGeserRak.ActionText = "Buka Gembok (Kunci)"
			prGeserRak.Enabled = true
		end
		bersihkanTerrainBawahTanah()
	end

	sesi.bersihkanTerrainBawahTanah = bersihkanTerrainBawahTanah
	sesi.bukaPenutupBesiLantai = bukaPenutupBesiLantai

	function sesi.aturBab12Admin()
		sesi.aturBab11Admin()
		sesi.rakDigeser = true
		hapusKunciRuangBawah()
		if prGeserRak then prGeserRak.Enabled = false end
		bersihkanTerrainBawahTanah()
		bukaPenutupBesiLantai(false)
		if prPintuBesi then prPintuBesi.Enabled = false end
	end

	function sesi.mulaiBab9()
		bersihkanTerrainBawahTanah()
		if sesi.bab9Dimulai then return end
		sesi.bab9Dimulai = true
		kirimObjektifSemua("Periksa ruang bawah menara.")
		aturBlokTangga(true)
		if prCekLem then
			prCekLem.ActionText = "Buka Lemari"
			prCekLem.Enabled = true
		end
		if prPintuLantai2 then
			prPintuLantai2.ObjectText = "Pintu Ruang Kendali (Lantai 2)"
			prPintuLantai2.ActionText = "Masukkan Kode PIN"
			prPintuLantai2.Enabled = false
		end
		if lampuKeypad2 and lampuKeypad2:IsA("BasePart") then
			lampuKeypad2.Color = Color3.fromRGB(220, 52, 46)
		end
		if keypadLantai2 then
			local lbl = keypadLantai2:FindFirstChild("TextLabel", true)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = "PIN"
				lbl.TextColor3 = Color3.fromRGB(235, 78, 72)
			end
		end
		if prSaku then prSaku.Enabled = false end

		if sumberSapuan then
			task.spawn(function()
				local cfBase = sumberSapuan.CFrame
				local t = 0
				while klon and klon.Parent and sumberSapuan.Parent and not sesi.pintuLantai2Terbuka do
					local dt = task.wait(0.05)
					t += dt
					sumberSapuan.CFrame = cfBase * CFrame.Angles(0, math.sin(t * 1.1) * math.rad(28), 0)
				end
			end)
		end
	end

	if prCekLem then
		prCekLem.Triggered:Connect(function(pemain)
			if sesi.lemariDibuka or not sesi.bab9Dimulai or not sesi.pintuMenaraTerbuka then return end
			if not adalahAnggotaSesi(pemain) then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (pintuLem and (hrp.Position - pintuLem.Position).Magnitude > 18) then return end

			sesi.lemariDibuka = true
			prCekLem.Enabled = false
			for partIsi, trAsli in pairs(isiLemariTertutup) do
				if partIsi and partIsi.Parent then partIsi.Transparency = trAsli end
			end
			if cahDalamLem and cahDalamLem:IsA("PointLight") then
				cahDalamLem.Color = Color3.fromRGB(220, 228, 240)
				cahDalamLem.Range = 12
				cahDalamLem.Brightness = 0.85
			end
			local embMiring = topiMdl and topiMdl:FindFirstChild("EmblemTopiMiring")
			local posEmb = embMiring and embMiring.Position or (topiMdl and topiMdl:GetPivot().Position)
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "bab9_lemari_dibuka", { posEmblem = posEmb })
			end
			gerakkanPintuEngsel(pintuLem, gagangLem, CFrame.new(-pintuLem.Size.X / 2, 0, 0), -85, 1.35, false)

			-- Tanpa cutscene & tanpa percakapan: langsung buka akses tangga/keypad Lantai 2 & ubah objektif ke Lantai 2!
			sesi.sakuDiperiksa = true
			sesi.suratIdentitasDibaca = true
			if prSaku then prSaku.Enabled = false end
			if kertasSaku then kertasSaku.Transparency = 1 end
			selesaikanCutsceneSeragam()
		end)
	end

	if prSuratIdentitas then
		prSuratIdentitas.Triggered:Connect(function(pemain)
			if not sesi.lemariDibuka or not adalahAnggotaSesi(pemain) then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (lembarSI and (hrp.Position - lembarSI.Position).Magnitude > 16) then return end
			sesi.pembacaAktif[pemain] = true
			remoteCerita:FireClient(pemain, "buka_surat_identitas", {
				sudahPernahDibaca = (sesi.suratIdentitasDibaca == true),
			})
		end)
	end

	selesaikanCutsceneSeragam = function()
		if not sesi.sakuDiperiksa or sesi.cutsceneSeragamSelesai or not (klon and klon.Parent) then return end
		sesi.cutsceneSeragamSelesai = true
		if kertasSaku then kertasSaku.Transparency = 1 end
		aturBlokTangga(false)
		if prPintuLantai2 then
			prPintuLantai2.ObjectText = "Pintu Ruang Kendali (Lantai 2)"
			prPintuLantai2.ActionText = "Masukkan Kode PIN"
			prPintuLantai2.Enabled = true
		end
		if prBacaUlang then
			prBacaUlang.ActionText = "Baca Kode"
			prBacaUlang.Enabled = true
		end
		if prSuratIdentitas then
			prSuratIdentitas.ActionText = "Baca Catatan"
			prSuratIdentitas.Enabled = true
		end
		for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "bab9_akses_pin_lantai2") end
		if not sesi.pintuLantai2Terbuka then
			kirimObjektifSemua("Naik ke lantai 2 dan buka pintu keypad dengan kode 6204.")
		elseif sesi.suratDesaDibaca and not sesi.rakDigeser then
			kirimObjektifSemua("Buka tutup saluran besi di halaman samping menara.")
		end
	end

	if prSaku then
		prSaku.Triggered:Connect(function(pemain)
			if sesi.sakuDiperiksa or not sesi.lemariDibuka then return end
			if not adalahAnggotaSesi(pemain) then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (sakuDada and (hrp.Position - sakuDada.Position).Magnitude > 16) then return end

			sesi.sakuDiperiksa = true
			sesi.suratIdentitasDibaca = true
			prSaku.Enabled = false
			if prSuratIdentitas then prSuratIdentitas.Enabled = false end

			local dindingBelakang = lemariMdl and lemariMdl:FindFirstChild("DindingBelakangLemari")
			local basisCF = (dindingBelakang and dindingBelakang:IsA("BasePart") and dindingBelakang.CFrame)
				or (lemariMdl and lemariMdl:GetPivot())
				or CFrame.new()
			local embMiring = topiMdl and topiMdl:FindFirstChild("EmblemTopiMiring")
			local posTopi = (embMiring and embMiring.Position) or (topiMdl and topiMdl:GetPivot().Position) or (basisCF.Position + Vector3.new(0, 1.35, 1.4))
			local posSaku = (sakuDada and sakuDada.Position) or (basisCF.Position + Vector3.new(-0.7, 0.25, 1.0))
			local posSurat = (lembarSI and lembarSI.Position) or (basisCF.Position + Vector3.new(0.95, -1.35, 1.4))

			if kertasSaku then kertasSaku.Transparency = 1 end
			selesaikanCutsceneSeragam()
		end)
	end

	if prBacaUlang then
		prBacaUlang.Triggered:Connect(function(pemain)
			if sesi.sakuDiperiksa and adalahAnggotaSesi(pemain) then
				remoteCerita:FireClient(pemain, "buka_kertas_pin")
			end
		end)
	end

	if prPintuLantai2 then
		prPintuLantai2.Triggered:Connect(function(pemain)
			if sesi.pintuLantai2Terbuka or not adalahAnggotaSesi(pemain) then return end
			if not sesi.sakuDiperiksa or not sesi.cutsceneSeragamSelesai then
				if kirimMonologSemua then
					kirimMonologSemua("Pintunya terkunci kode PIN… periksa lemari di lantai bawah dulu.")
				end
				return
			end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (pintuLantai2 and (hrp.Position - pintuLantai2.Position).Magnitude > 16) then return end
			-- Kode PIN 6204 hanya untuk membuka pintu keypad di Lantai 2!
			remoteCerita:FireClient(pemain, "buka_keypad_lantai2", { sudahPunyaPin = (sesi.sakuDiperiksa == true) })
		end)
	end

	function sesi.resetStatusDiPuncak(pemainTarget)
		if pemainTarget then
			sesi.pemainDiPuncak[pemainTarget] = nil
			sesi.pemainSudahTurunSetelahPemancar[pemainTarget] = nil
			if pemainTarget.Parent == Players then
				remoteCerita:FireClient(pemainTarget, "bab9_atur_blok_puncak", { aktif = false })
				remoteCerita:FireClient(pemainTarget, "bab9_kunci_tangga_bawah", { terkunci = false, blokBawah = blokTanggaPuncakBawah })
			end
		else
			sesi.pemainDiPuncak = {}
			sesi.pemainSudahTurunSetelahPemancar = {}
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "bab9_atur_blok_puncak", { aktif = false })
				remoteCerita:FireClient(p, "bab9_kunci_tangga_bawah", { terkunci = false, blokBawah = blokTanggaPuncakBawah })
			end
		end
	end

	function sesi.bukaAksesPuncakMenara()
		aturBlokTangga(false)
		if not sesi.pintuBelakangTerbuka then
			sesi.pintuBelakangTerbuka = true
			if prPintuBelakang then prPintuBelakang.Enabled = false end
			if gagangBelakang then gagangBelakang.CanCollide = false end
			if pintuBelakang then
				gerakkanPintuEngsel(pintuBelakang, gagangBelakang, CFrame.new(-pintuBelakang.Size.X / 2, 0, 0), -100, 0.85, true)
			end
		end
		-- Naik ke puncak sekarang manual lewat tangga panjat; prompt naik tetap dimatikan.
		-- Penghalang bawah server & prompt pemancar/telepon tetap terbuka agar tiap anggota bisa menyelesaikan progres pribadinya!
		if prNaikPuncak and prNaikPuncak:IsA("ProximityPrompt") then
			prNaikPuncak.Enabled = false
		end
		aturBlokTanggaPuncakBawahServer(false)
		if prPemancar and prPemancar:IsA("ProximityPrompt") then
			prPemancar.ActionText = "Pasang Modul Relai"
			prPemancar.Enabled = true
		end
		if prKotakListrik and prKotakListrik:IsA("ProximityPrompt") then
			prKotakListrik.ActionText = "Perbaiki Kabel Listrik"
			prKotakListrik.ObjectText = "Kotak Listrik Puncak · Konslet"
			prKotakListrik.Enabled = true
		end
		if prTelMenara and prTelMenara:IsA("ProximityPrompt") and sesi.pintuLantai2Terbuka then
			prTelMenara.Enabled = true
		end
		for _, p in ipairs(daftarAktif()) do
			if lantaiPuncak then
				remoteCerita:FireClient(p, "bab9_daftar_lantai_puncak", { lantaiPuncak = lantaiPuncak })
			end
			sinkronkanVisualPuncakPemain(p)
		end
	end

	-- Mulai misi pribadi Menara Sinyal untuk SATU pemain seketika ia keluar lorong/sumur (tanpa harus menunggu teman satu tim!)
	function sesi.mulaiProgresPribadiMenaraPemain(pemain)
		if not pemain or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
		local uid = pemain.UserId
		sesi.bukaAksesPuncakMenara()
		if sesi.sinkronkanToolPemain then
			sesi.sinkronkanToolPemain(pemain)
		end
		sinkronkanVisualPuncakPemain(pemain)
		if sesi.progresPribadiMenaraDimulaiPemain[uid] then return end
		sesi.progresPribadiMenaraDimulaiPemain[uid] = true
		if not sesi.modulRelaiTerpasangPemain[uid] and not sesi.pemancarAktifPemain[uid] and not sesi.teleponMenaraSelesaiPemain[uid] then
			kirimObjektifPemainBab9(pemain, "Bawa modul relai ke pemancar di puncak menara.")
		end
	end

	-- Dipanggil untuk memastikan seluruh pemain yang belum memulai misi pribadi Menara mendapat objektif masing-masing
	function sesi.mulaiProgresPribadiMenara()
		if not sesi.progresPribadiMenaraAktif then
			sesi.progresPribadiMenaraAktif = true
			sesi.bukaAksesPuncakMenara()
			if sesi.sinkronkanToolRombongan then
				sesi.sinkronkanToolRombongan()
			end
		end
		for _, p in ipairs(daftarAktif()) do
			sesi.mulaiProgresPribadiMenaraPemain(p)
		end
	end

	function sesi.ambilRefPuncakDanTeleponAdmin()
		return {
			lantaiPuncak = lantaiPuncak,
			kabinetPemancar = kabinetPemancar,
			bodiTelMenara = bodiTelMenara,
		}
	end

	function sesi.siapkanPemancarAktifAdmin(pemainTarget)
		sesi.modulRelaiDiambil = true
		sesi.kejarPelarianSelesai = true
		sesi.tibaKembaliMenaraEvakuasi = true
		sesi.progresPribadiMenaraAktif = true
		sesi.resetStatusDiPuncak(pemainTarget)
		sesi.bukaAksesPuncakMenara()
		local daftarTarget = pemainTarget and { pemainTarget } or daftarAktif()
		for _, p in ipairs(daftarTarget) do
			if p and p.Parent == Players then
				local uid = p.UserId
				sesi.modulRelaiTerpasangPemain[uid] = true
				sesi.pemancarAktifPemain[uid] = true
				-- Admin preview tidak memicu progres quest
				sesi.teleponMenaraSelesaiPemain[uid] = nil
				sesi.endingPemainBerjalan[uid] = nil
				aturKunciTanggaBawahPemain(p, true)
				if sesi.sinkronkanToolPemain then sesi.sinkronkanToolPemain(p) end
				sinkronkanVisualPuncakPemain(p)
				remoteCerita:FireClient(p, "bab9_pemancar_aktif")
			end
		end
		if prNaikPuncak and prNaikPuncak:IsA("ProximityPrompt") then
			prNaikPuncak.Enabled = false
		end
		if prTelMenara and prTelMenara:IsA("ProximityPrompt") then
			prTelMenara.Enabled = true
		end
	end

	function sesi.resetPuncakDanTeleponAdmin()
		sesi.modulRelaiDiambil = false
		sesi.progresPribadiMenaraAktif = false
		sesi.progresPribadiMenaraDimulaiPemain = {}
		sesi.modulRelaiTerpasangPemain = {}
		sesi.pemancarAktifPemain = {}
		sesi.teleponMenaraSelesaiPemain = {}
		sesi.endingPemainBerjalan = {}
		sesi.sedangCekTelMenaraPemain = {}
		sesi.sedangPanggilTelMenaraPemain = {}
		sesi.telMenaraDipakaiOlehPemain = {}
		sesi.resetStatusDiPuncak(nil)
		aturBlokTanggaPuncakBawahServer(not sesi.pintuBelakangTerbuka)
		if suaraNadaSambungTel and suaraNadaSambungTel:IsA("Sound") then
			suaraNadaSambungTel:Stop()
			suaraNadaSambungTel.Looped = false
		end
		if cfGagangTelAsli and gagangTelMenara and gagangTelMenara.Parent then
			gagangTelMenara.CFrame = cfGagangTelAsli
		end
		if prTelMenara and prTelMenara:IsA("ProximityPrompt") then
			prTelMenara.ObjectText = "Telepon Darurat Menara"
			prTelMenara.ActionText = "Periksa Telepon"
			prTelMenara.Enabled = (sesi.pintuLantai2Terbuka == true)
		end
		aturVisualPemancar("mati")
		if prNaikPuncak and prNaikPuncak:IsA("ProximityPrompt") then prNaikPuncak.Enabled = false end
		if prPemancar and prPemancar:IsA("ProximityPrompt") then
			prPemancar.ActionText = "Pasang Modul Relai"
			prPemancar.Enabled = false
		end
		if prKotakListrik and prKotakListrik:IsA("ProximityPrompt") then
			prKotakListrik.ActionText = "Perbaiki Kabel Listrik"
			prKotakListrik.ObjectText = "Kotak Listrik Puncak · Konslet"
			prKotakListrik.Enabled = false
		end
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "bab9_tel_suara", "nada_stop")
			sinkronkanVisualPuncakPemain(p)
		end
	end

	if prTelMenara and prTelMenara:IsA("ProximityPrompt") then
		prTelMenara.Triggered:Connect(function(pemain)
			if not sesi.pintuLantai2Terbuka or not sesi.cutsceneSeragamSelesai or not adalahAnggotaSesi(pemain) then return end
			local uid = pemain.UserId
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (bodiTelMenara and (hrp.Position - bodiTelMenara.Position).Magnitude > 16) then return end
			if sesi.sedangCekTelMenaraPemain[uid] or sesi.sedangPanggilTelMenaraPemain[uid] or sesi.teleponMenaraSelesaiPemain[uid] then return end

			if not sesi.pemancarAktifPemain[uid] then
				sesi.sedangCekTelMenaraPemain[uid] = true
				remoteCerita:FireClient(pemain, "bab9_tel_suara", "angkat")
				kirimMonologPemainBab9(pemain, "Ada telepon cadangan… tapi nggak ada nada sambung.")
				task.delay(1.8, function()
					if pemain.Parent == Players then
						remoteCerita:FireClient(pemain, "bab9_tel_suara", "tutup")
					end
					sesi.sedangCekTelMenaraPemain[uid] = nil
				end)
			else
				if sesi.telMenaraDipakaiOlehPemain[uid] then return end
				sesi.telMenaraDipakaiOlehPemain[uid] = true
				remoteCerita:FireClient(pemain, "bab9_tel_suara", "angkat")
				remoteCerita:FireClient(pemain, "bab9_tel_suara", "nada_mulai")
				remoteCerita:FireClient(pemain, "buka_telepon_menara")
			end
		end)
	end

	-- Naik ke puncak dilakukan manual lewat tangga panjat (PromptNaikPuncakMenara selalu mati).
	-- Kunci tangga bawah setelah pemancar aktif berlaku PER-PEMAIN (hanya untuk yang sudah mengaktifkan pemancarnya sendiri lalu turun lewat E),
	-- sehingga rekan tim yang belum naik tetap bisa menyusul ke puncak!
	if blokTanggaPuncakBawah and blokTanggaPuncakBawah:IsA("BasePart") then
		local cooldownBlokBawah = {}
		blokTanggaPuncakBawah.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit and hit.Parent)
			if not plr or not adalahAnggotaSesi(plr) then return end
			if not sesi.pemancarAktifPemain[plr.UserId] or not sesi.pemainSudahTurunSetelahPemancar[plr] then return end
			local now = os.clock()
			if (cooldownBlokBawah[plr.UserId] or 0) + 5.5 > now then return end
			cooldownBlokBawah[plr.UserId] = now
			kirimMonologPemainBab9(plr, "Pemancar di puncak sudah aktif. Tidak perlu naik lagi — langsung gunakan telepon darurat di lantai 2.")
		end)
	end

	-- Pengaman anti-shortcut server (PER-PEMAIN):
	-- 1) Jika pemain sudah mencapai PelataranPuncakMenara lalu mencoba melompat/jatuh ke bawah tanpa tekan [E], tarik kembali ke puncak!
	-- 2) Jika pemain sudah turun lewat [E] setelah mengaktifkan pemancarnya sendiri (pemainSudahTurunSetelahPemancar[p]) lalu tetap lolos memanjat, turunkan kembali ke Bordes_0!
	if lantaiPuncak and lantaiPuncak:IsA("BasePart") then
		task.spawn(function()
			local cooldownLompat = {}
			local cooldownNaikUlang = {}
			while klon and klon.Parent and lantaiPuncak and lantaiPuncak.Parent do
				task.wait(0.25)
				if sesi.pintuBelakangTerbuka then
					local lpPos = lantaiPuncak.Position
					local b0Pos = bordes0 and bordes0.Position
					for _, p in ipairs(daftarAktif()) do
						if not sesi.endingPemainBerjalan[p.UserId] and not sesi.sedangTransisiPuncak[p] and p:GetAttribute("SedangMenonton") ~= true then
							local kar = p.Character
							local hum = kar and kar:FindFirstChildOfClass("Humanoid")
							local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
							if hum and hum.Health > 0 and hrp then
								if sesi.pemainSudahTurunSetelahPemancar[p] == true and b0Pos then
									local relB0X = math.abs(hrp.Position.X - lpPos.X)
									if hrp.Position.Y > b0Pos.Y + 8.5 and relB0X <= 8.5 and hrp.Position.Z <= b0Pos.Z + 5.0 then
										local destB0 = b0Pos + Vector3.new(-2.8, 3.2, 0.2)
										local lookB0 = pintuBelakang and Vector3.new(pintuBelakang.Position.X, destB0.Y, pintuBelakang.Position.Z) or (destB0 + Vector3.new(0, 0, 5))
										hrp.AssemblyLinearVelocity = Vector3.zero
										hrp.CFrame = CFrame.lookAt(destB0, lookB0)
										remoteCerita:FireClient(p, "bab9_kunci_tangga_bawah", { terkunci = true, blokBawah = blokTanggaPuncakBawah })
										local now = os.clock()
										if (cooldownNaikUlang[p.UserId] or 0) + 4.5 <= now then
											cooldownNaikUlang[p.UserId] = now
											kirimMonologPemainBab9(p, "Pemancar di puncak sudah aktif. Tidak perlu naik lagi — langsung gunakan telepon darurat di lantai 2.")
										end
									end
								else
									local rel = hrp.Position - lpPos
									local diAtasPelataran = (rel.Y >= 0.4 and rel.Y <= 25.0 and math.abs(rel.X) <= 4.6 and rel.Z >= -6.4 and rel.Z <= 7.8)
									if diAtasPelataran then
										if not sesi.pemainDiPuncak[p] then
											sesi.pemainDiPuncak[p] = true
											remoteCerita:FireClient(p, "bab9_atur_blok_puncak", { aktif = true, lantaiPuncak = lantaiPuncak })
										end
									elseif sesi.pemainDiPuncak[p] == true then
										if rel.Y < -2.2 or math.abs(rel.X) > 6.5 or rel.Z < -12.0 or rel.Z > 9.5 then
											local destPos = lpPos + Vector3.new(0, 3.2, -3.0)
											local lookPos = kabinetPemancar and Vector3.new(kabinetPemancar.Position.X, destPos.Y, kabinetPemancar.Position.Z) or (destPos + Vector3.new(0, 0, 6))
											hrp.AssemblyLinearVelocity = Vector3.zero
											hrp.CFrame = CFrame.lookAt(destPos, lookPos)
											remoteCerita:FireClient(p, "bab9_atur_blok_puncak", { aktif = true, lantaiPuncak = lantaiPuncak })
											local now = os.clock()
											if (cooldownLompat[p.UserId] or 0) + 4.5 <= now then
												cooldownLompat[p.UserId] = now
												kirimMonologPemainBab9(p, "Tidak bisa langsung melompat ke bawah! Tekan [E] di dekat tangga untuk turun ke Lantai 2.")
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end)
	end

	if prTurunLantai2 and prTurunLantai2:IsA("ProximityPrompt") then
		prTurunLantai2.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) or sesi.sedangTransisiPuncak[pemain] then return end
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp or not bordes0 then return end
			if lantaiPuncak and (hrp.Position - lantaiPuncak.Position).Magnitude > 22 then return end

			sesi.pemainDiPuncak[pemain] = nil
			sesi.sedangTransisiPuncak[pemain] = true
			remoteCerita:FireClient(pemain, "bab9_atur_blok_puncak", { aktif = false })
			-- Kunci naik ulang aktif KHUSUS jika pemain INI sendiri sudah mengaktifkan pemancarnya sebelum turun lewat [E]!
			if sesi.pemancarAktifPemain[pemain.UserId] == true then
				aturKunciTanggaBawahPemain(pemain, true)
			end
			hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
			remoteCerita:FireClient(pemain, "bab9_transisi_fade", { label = "Turun ke Lantai 2..." })
			task.delay(0.42, function()
				if not (klon and klon.Parent) or pemain.Parent ~= Players then
					sesi.sedangTransisiPuncak[pemain] = nil
					return
				end
				local destPos = bordes0.Position + Vector3.new(-2.8, 3.2, 0.2)
				local lookPos = pintuBelakang and Vector3.new(pintuBelakang.Position.X, destPos.Y, pintuBelakang.Position.Z) or (destPos + Vector3.new(0, 0, 5))
				pcall(function() pemain:RequestStreamAroundAsync(destPos, 2) end)
				local kNow = pemain.Character
				local rNow = kNow and kNow:FindFirstChild("HumanoidRootPart")
				local hNow = kNow and kNow:FindFirstChildOfClass("Humanoid")
				if rNow then
					rNow.AssemblyLinearVelocity = Vector3.zero
					rNow.CFrame = CFrame.lookAt(destPos, lookPos)
				end
				if hNow then hNow.WalkSpeed = 16; hNow.JumpPower = 50; hNow.JumpHeight = 7.2 end
				task.delay(0.45, function() sesi.sedangTransisiPuncak[pemain] = nil end)
			end)
		end)
	end

	if prPemancar and prPemancar:IsA("ProximityPrompt") then
		prPemancar.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) then return end
			local uid = pemain.UserId
			if sesi.pemancarAktifPemain[uid] then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (kabinetPemancar and (hrp.Position - kabinetPemancar.Position).Magnitude > 18) then return end

			if not sesi.modulRelaiTerpasangPemain[uid] then
				if (sesi.jumlahGeneratorNyala or 0) < 6 then
					remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
					kirimMonologPemainBab9(pemain, "Panel pemancarnya belum mendapat daya penuh. Keenam generator bawah tanah harus aktif dulu.")
					return
				end
				if not sesi.modulRelaiDiambil then
					remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
					kirimMonologPemainBab9(pemain, "Slot relainya kosong. Ambil Modul Relai dulu di Bengkel B-03.")
					return
				end
				if sesi.kejarPelarianAktif == true and not sesi.kejarPelarianSelesai and not (sesi.pemainLolosKejar and sesi.pemainLolosKejar[pemain]) then
					remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
					kirimMonologPemainBab9(pemain, "Loloslah keluar dari lorong kejaran terlebih dahulu!")
					return
				end
				sesi.progresPribadiMenaraDimulaiPemain[uid] = true
				sesi.modulRelaiTerpasangPemain[uid] = true
				if sesi.sinkronkanToolPemain then
					sesi.sinkronkanToolPemain(pemain)
				elseif sesi.sinkronkanToolRombongan then
					sesi.sinkronkanToolRombongan()
				end
				sinkronkanVisualPuncakPemain(pemain)
				remoteCerita:FireClient(pemain, "tahap1_sfx", "pasang_besi")
				kirimMonologPemainBab9(pemain, "Modul relai sudah terpasang, tapi kotak listrik di sebelahnya konslet dan kabelnya berantakan! Aku harus menyambungkan 4 kabelnya sesuai warna supaya relai aktif hijau.")
				kirimObjektifPemainBab9(pemain, "Perbaiki kotak listrik di puncak menara dengan menyambungkan 4 kabel sesuai warna.")
			else
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				kirimMonologPemainBab9(pemain, "Kotak listrik di samping masih konslet! Perbaiki dan sambungkan dulu 4 kabel sesuai warnanya supaya pemancar aktif hijau.")
			end
		end)
	end

	if prKotakListrik and prKotakListrik:IsA("ProximityPrompt") then
		prKotakListrik.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) then return end
			local uid = pemain.UserId
			if sesi.pemancarAktifPemain[uid] then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (badanKotakListrik and (hrp.Position - badanKotakListrik.Position).Magnitude > 18) then return end
			if not sesi.modulRelaiTerpasangPemain[uid] then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				kirimMonologPemainBab9(pemain, "Pasang Modul Relai dulu ke panel pemancar di sebelahnya, baru perbaiki kabel kotak listrik yang konslet ini.")
				return
			end
			remoteCerita:FireClient(pemain, "buka_puzzle_kabel_puncak")
		end)
	end

	if prKotak then
		prKotak.Triggered:Connect(function(pemain)
			if sesi.kotakDibuka or not sesi.pintuLantai2Terbuka or not sesi.cutsceneSeragamSelesai or not adalahAnggotaSesi(pemain) then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (kotakBawah and (hrp.Position - kotakBawah.Position).Magnitude > 16) then return end

			sesi.kotakDibuka = true
			prKotak.Enabled = false
			if suratDalam then suratDalam.Transparency = 0 end
			aturVisualKunciKotak(true)
			if cahKotak and cahKotak:IsA("PointLight") then cahKotak.Brightness = 0.75 end

			for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "bab9_kotak_dibuka") end
			bukaTutupKotak()
			kirimObjektifSemua("Baca surat di dalam kotak kayu.")

			task.delay(0.8, function()
				if not (klon and klon.Parent) then return end
				if prSuratDesa then
					prSuratDesa.KeyboardKeyCode = Enum.KeyCode.E
					prSuratDesa.Enabled = true
				end
			end)
		end)
	end

	if prSuratDesa then
		prSuratDesa.Triggered:Connect(function(pemain)
			if not sesi.kotakDibuka or not adalahAnggotaSesi(pemain) then return end
			sesi.pembacaAktif[pemain] = true
			remoteCerita:FireClient(pemain, "buka_surat_desa", {
				sudahPernahDibaca = (sesi.suratDesaDibaca == true),
			})
		end)
	end

	if prAmbilKunciDinding and prAmbilKunciDinding:IsA("ProximityPrompt") then
		prAmbilKunciDinding.Triggered:Connect(function(pemain)
			if not sesi.suratDesaDibaca or not adalahAnggotaSesi(pemain) then return end
			if sesi.punyaKunciRuangBawah then
				if not sesi.rakDigeser then
					pastikanKunciRuangBawahPemain(pemain)
				end
				return
			end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (papanGantungan and (hrp.Position - papanGantungan.Position).Magnitude > 16) then return end

			prAmbilKunciDinding.Enabled = false
			berikanKunciRuangBawah()
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item")
			end
			if prGeserRak then
				prGeserRak.ObjectText = "Gembok Saluran Bawah"
				prGeserRak.ActionText = "Buka Gembok (Kunci)"
				prGeserRak.Enabled = true
			end
			bersihkanTerrainBawahTanah()
			if kirimMonologSemua then
				kirimMonologSemua("Dapat! Sekarang aku turun ke halaman samping menara dan buka gembok saluran besi itu.")
			end
			if not sesi.rakDigeser then
				kirimObjektifSemua("Buka gembok tutup saluran besi di halaman samping menara dengan Kunci Ruang Bawah.")
			end
		end)
	end

	if prPintuBelakang then
		prPintuBelakang.Triggered:Connect(function(pemain)
			if sesi.pintuBelakangTerbuka or not sesi.suratDesaDibaca or not adalahAnggotaSesi(pemain) then return end
			sesi.pintuBelakangTerbuka = true
			prPintuBelakang.Enabled = false
			for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "bab9_pintu_belakang_buka") end
			if gagangBelakang then gagangBelakang.CanCollide = false end
			gerakkanPintuEngsel(pintuBelakang, gagangBelakang, CFrame.new(-pintuBelakang.Size.X / 2, 0, 0), -100, 0.85, true)
		end)
	end

	if prGeserRak then
		prGeserRak.Triggered:Connect(function(pemain)
			if sesi.rakDigeser or not adalahAnggotaSesi(pemain) then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (badanRakAkses and (hrp.Position - badanRakAkses.Position).Magnitude > 18) then return end
			if not sesi.punyaKunciRuangBawah then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Tutup saluran ini digembok rapat… aku harus cari kunci gemboknya di ruang kendali lantai 2 dulu.")
				end
				return
			end
			-- Buka gembok pakai Kunci Ruang Bawah lalu geser tutup gorong-gorong agar bisa turun ke bawah!
			sesi.rakDigeser = true
			prGeserRak.Enabled = false
			hapusKunciRuangBawah()
			if prTurunSelokan and prTurunSelokan:IsA("ProximityPrompt") then prTurunSelokan.Enabled = true end
			bersihkanTerrainBawahTanah()
			bukaPenutupBesiLantai(true)
			if prPintuBesi then prPintuBesi.Enabled = false end
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "bab9_buka_gembok_bawah")
			end
			kirimMonologSemua("Gemboknya terbuka dan tutup gorong-gorongnya bergeser… gelap sekali di bawah sana.")
			kirimObjektifSemua("Turun lewat tangga besi dan ikuti terowongan menuju aula bawah tanah.")
		end)
	end

	-- PromptPeriksaPintuBesi sekarang ditangani langsung oleh Tahap1AulaServisService agar pintu besi langsung terbuka menuju Labirin!

	local connRemoteBab9 = nil
	connRemoteBab9 = remoteCerita.OnServerEvent:Connect(function(pemain, aksi, arg)
		if not (klon and klon.Parent) or not adalahAnggotaSesi(pemain) then return end
		if aksi == "baca_ulang_kertas_pin" then
			if sesi.sakuDiperiksa then
				remoteCerita:FireClient(pemain, "buka_kertas_pin")
			end
		elseif aksi == "cutscene_seragam_selesai" then
			if not sesi.sakuDiperiksa or sesi.cutsceneSeragamSelesai then return end
			selesaikanCutsceneSeragam()
		elseif aksi == "tutup_surat_identitas" then
			sesi.pembacaAktif[pemain] = nil
		elseif aksi == "tutup_buku_jaga" then
			sesi.pembacaAktif[pemain] = nil
			if not sesi.kotakDibuka and prKotak then prKotak.Enabled = true end
		elseif aksi == "tutup_surat_desa" then
			sesi.pembacaAktif[pemain] = nil
			if not sesi.suratDesaDibaca and sesi.kotakDibuka then
				sesi.suratDesaDibaca = true
				if prSuratDesa then
					prSuratDesa.ActionText = "Baca Ulang Surat"
					prSuratDesa.KeyboardKeyCode = Enum.KeyCode.E
				end
				if prPintuBelakang then
					prPintuBelakang.Enabled = false
				end
				bersihkanTerrainBawahTanah()
				if not sesi.punyaKunciRuangBawah then
					aturVisualKunciKotak(true)
					if prAmbilKunciDinding and prAmbilKunciDinding:IsA("ProximityPrompt") then
						prAmbilKunciDinding.Enabled = true
					end
					if prGeserRak then
						prGeserRak.ObjectText = "Gembok Saluran Bawah"
						prGeserRak.ActionText = "Buka Gembok (Kunci)"
						prGeserRak.Enabled = true
					end
					if kirimMonologSemua then
						kirimMonologSemua("Nggak ada jalan lain… aku harus turun lewat saluran besi di samping menara, nyalain generatornya, terus bawa modul relainya ke puncak menara.")
					end
					if not sesi.rakDigeser then
						kirimObjektifSemua("Ambil Kunci Ruang Bawah di dinding ruang kendali lantai 2.")
					end
				end
			end
		elseif aksi == "cek_pin_lantai2" then
			if sesi.pintuLantai2Terbuka or not sesi.sakuDiperiksa or not sesi.cutsceneSeragamSelesai then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (pintuLantai2 and (hrp.Position - pintuLantai2.Position).Magnitude > 18) then return end
			if tostring(arg or "") == PIN_LANTAI_2 then
				sesi.pintuLantai2Terbuka = true
				if prPintuLantai2 then prPintuLantai2.Enabled = false end
				if lampuKeypad2 and lampuKeypad2:IsA("BasePart") then
					lampuKeypad2.Color = Color3.fromRGB(48, 220, 96)
				end
				if keypadLantai2 then
					local lbl = keypadLantai2:FindFirstChild("TextLabel", true)
					if lbl and lbl:IsA("TextLabel") then
						lbl.Text = "BUKA"
						lbl.TextColor3 = Color3.fromRGB(72, 235, 118)
					end
				end
				gerakkanPintuEngsel(pintuLantai2, gagangLantai2, CFrame.new(0, 0, -pintuLantai2.Size.Z / 2), -90, 0.95, true)
				if prKotak then prKotak.Enabled = true end
				if prTelMenara and prTelMenara:IsA("ProximityPrompt") then prTelMenara.Enabled = true end
				for _, p in ipairs(daftarAktif()) do
					remoteCerita:FireClient(p, "pin_lantai2_benar")
				end
				kirimMonologSemua("Pintunya terbuka… ini ruang kendali menara sinyal.")
				kirimObjektifSemua("Buka kotak kayu di ruang kendali.")
			else
				remoteCerita:FireClient(pemain, "pin_lantai2_salah")
			end
		elseif aksi == "selesai_kabel_puncak" then
			local uid = pemain.UserId
			if not sesi.modulRelaiTerpasangPemain[uid] or sesi.pemancarAktifPemain[uid] then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			local refPos = (badanKotakListrik and badanKotakListrik.Position) or (kabinetPemancar and kabinetPemancar.Position)
			if not hrp or (refPos and (hrp.Position - refPos).Magnitude > 24) then return end

			sesi.pemancarAktifPemain[uid] = true
			if prNaikPuncak and prNaikPuncak:IsA("ProximityPrompt") then
				prNaikPuncak.Enabled = false
			end
			aturBlokTanggaPuncakBawahServer(false)
			if prTelMenara and prTelMenara:IsA("ProximityPrompt") then
				prTelMenara.Enabled = true
			end
			sinkronkanVisualPuncakPemain(pemain)
			remoteCerita:FireClient(pemain, "bab9_pemancar_aktif")
			kirimMonologPemainBab9(pemain, "Semua kabel listrik sudah tersambung rapi dan indikator relai akhirnya menyala hijau! Sambungan telepon darurat di lantai 2 pasti sudah pulih.")
			kirimObjektifPemainBab9(pemain, "Telepon kembali menggunakan telepon darurat melalui kode darurat kereta sebelumnya.")
		elseif aksi == "tutup_telepon_menara" then
			local uid = pemain.UserId
			if not sesi.telMenaraDipakaiOlehPemain[uid] or sesi.sedangPanggilTelMenaraPemain[uid] then return end
			sesi.telMenaraDipakaiOlehPemain[uid] = nil
			remoteCerita:FireClient(pemain, "bab9_tel_suara", "nada_stop")
			remoteCerita:FireClient(pemain, "bab9_tel_suara", "tutup")
		elseif aksi == "panggil_telepon_menara" then
			local uid = pemain.UserId
			if not sesi.pemancarAktifPemain[uid] or sesi.teleponMenaraSelesaiPemain[uid] or sesi.sedangPanggilTelMenaraPemain[uid] then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (bodiTelMenara and (hrp.Position - bodiTelMenara.Position).Magnitude > 18) then return end

			if tostring(arg or "") ~= "0417" then
				remoteCerita:FireClient(pemain, "bab9_tel_suara", "gagal")
				remoteCerita:FireClient(pemain, "telepon_menara_salah")
				return
			end

			sesi.sedangPanggilTelMenaraPemain[uid] = true
			sesi.teleponMenaraSelesaiPemain[uid] = true
			remoteCerita:FireClient(pemain, "bab9_tel_suara", "nada_stop")
			sinkronkanVisualPuncakPemain(pemain)
			remoteCerita:FireClient(pemain, "telepon_menara_tersambung")

			task.spawn(function()
				task.wait(1.6)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
				kirimMonologPemainBab9(pemain, "Petugas : Halo, pos pengatur Pematang Siantar. Ada laporan darurat?")
				task.wait(5.4)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
				kirimMonologPemainBab9(pemain, "Aku : Halo! Saya sekarang berada di Menara Sinyal KM 20. Kereta yang saya tumpangi hilang dan saya butuh bantuan.")
				task.wait(7.6)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
				kirimMonologPemainBab9(pemain, "Petugas : Laporan sudah kami terima. Tetap tenang dan tunggu di Menara Sinyal KM 20, petugas segera menuju lokasi.")
				task.wait(7.6)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
				kirimMonologPemainBab9(pemain, "Aku : Baik, terima kasih… saya tunggu di menara.")
				task.wait(6.8)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end
				remoteCerita:FireClient(pemain, "bab9_tel_suara", "tutup")
				if remStatusBab9 then
					remStatusBab9:FireClient(pemain, { jenis = "pengumuman", teks = "" })
				end
				sesi.telMenaraDipakaiOlehPemain[uid] = nil
				sesi.sedangPanggilTelMenaraPemain[uid] = nil
				kirimObjektifPemainBab9(pemain, "")

				-- =====================================================================
				-- ENDING CUTSCENE CHAPTER 1 (PRIBADI PER-PEMAIN):
				-- Pastikan pesan terakhir telepon sudah hilang sebelum petugas datang!
				-- =====================================================================
				sesi.endingPemainBerjalan[uid] = true
				task.wait(0.85)
				if not (klon and klon.Parent) or pemain.Parent ~= Players or not adalahAnggotaSesi(pemain) then return end

				local pintuMenaraEnd = menaraMdl:FindFirstChild("PintuMenaraSinyal")
				local gagangMenaraEnd = menaraMdl:FindFirstChild("GagangPintuMenara")
				local lampuMenaraEnd = menaraMdl:FindFirstChild("LampuPintuMenara")
				local dindingAtasEnd = gedung and gedung:FindFirstChild("DindingDepanAtas")
				local lantaiMenaraEnd = gedung and gedung:FindFirstChild("LantaiGedungMenara_Kiri")

				local floorYEnd = lantaiMenaraEnd and (lantaiMenaraEnd.Position.Y + lantaiMenaraEnd.Size.Y * 0.5) or 22.95
				local baseXEnd = dindingAtasEnd and dindingAtasEnd.Position.X or (menaraMdl:GetPivot().Position.X)
				local doorZEnd = dindingAtasEnd and (dindingAtasEnd.Position.Z + 0.2) or (menaraMdl:GetPivot().Position.Z + 11.2)

				-- Catat +1 kemenangan resmi KHUSUS untuk pemain INI saja (tepat sekali per sesi!)
				local infoWin = nil
				local okWin, KemenanganSvc = pcall(function()
					return require(game:GetService("ServerScriptService"):WaitForChild("KemenanganGelarService"))
				end)
				if okWin and KemenanganSvc and KemenanganSvc.beriKemenanganPemain then
					local okBeri, resBeri = pcall(KemenanganSvc.beriKemenanganPemain, sesi, pemain)
					if okBeri and type(resBeri) == "table" then
						infoWin = resBeri
					elseif not okBeri then
						warn("[Bab9Tamat] Gagal catat kemenangan: " .. tostring(resBeri))
					end
				end
				local evQWin = game:GetService("ServerStorage"):FindFirstChild("_EventQuestProgres")
				if evQWin and evQWin:IsA("BindableEvent") then
					evQWin:Fire(pemain, "tamat", 1)
					if sesi.adalahMabar or (#daftarAktif() > 1) then
						evQWin:Fire(pemain, "tamat_mabar", 1)
					end
				end

				-- Bekukan HANYA pemain ini & kirim payload cutscene ending lokal
				pemain:SetAttribute("SprintTakTerbatas", false)
				local kar = pemain.Character
				local humA = kar and kar:FindFirstChildOfClass("Humanoid")
				if humA then
					humA.WalkSpeed = 0
					humA.JumpPower = 0
					humA.JumpHeight = 0
				end
				remoteCerita:FireClient(pemain, "mulai_cutscene_ending_chapter1", {
					baseX = baseXEnd,
					floorY = floorYEnd,
					doorZ = doorZEnd,
					pintu = pintuMenaraEnd,
					gagang = gagangMenaraEnd,
					lampu = lampuMenaraEnd,
					menara = menaraMdl,
					kemenanganBaru = infoWin and infoWin.menangBaru or nil,
					hexWarnaMenang = infoWin and infoWin.hexBaru or nil,
					naikWarnaMenang = infoWin and infoWin.naikGelar == true or false,
				})

				-- Pindahkan HANYA pemain ini ke belakang kamera Lt 1 saat layar sudah 100% hitam (0.95 dtk)
				-- Pintu fisik menara di server TIDAK dibanting/dikunci agar rekan tim yang masih main tidak terganggu!
				task.delay(0.95, function()
					if not (klon and klon.Parent) or not sesi.endingPemainBerjalan[uid] or pemain.Parent ~= Players then return end
					local karNow = pemain.Character
					local hrpA = karNow and karNow:FindFirstChild("HumanoidRootPart")
					if hrpA then
						hrpA.Anchored = true
						hrpA.AssemblyLinearVelocity = Vector3.zero
						hrpA.CFrame = CFrame.lookAt(
							Vector3.new(baseXEnd, floorYEnd + 3.2, doorZEnd - 14.5),
							Vector3.new(baseXEnd, floorYEnd + 3.2, doorZEnd + 4.0)
						)
					end
				end)
			end)
		elseif aksi == "ending_kembali_lobi" then
			local uid = pemain.UserId
			if not sesi.endingPemainBerjalan[uid] then return end
			local okPosOut, PosSvcOut = pcall(function()
				return require(game:GetService("ServerScriptService"):WaitForChild("PosKM20StoryService"))
			end)
			if okPosOut and PosSvcOut and PosSvcOut.kunciDanBersihkanInventarisKembaliLobi then
				if not PosSvcOut.kunciDanBersihkanInventarisKembaliLobi(pemain) then
					return
				end
			end
			-- Pengaman ganda KHUSUS untuk pemain ini saja (tidak pernah memberi menang ke rekan tim yang belum selesai!)
			if sesi.adalahSesiResmi == true and not (sesi.pemenangSesi and sesi.pemenangSesi[uid]) then
				local okW0, Kgs0 = pcall(function()
					return require(game:GetService("ServerScriptService"):WaitForChild("KemenanganGelarService"))
				end)
				if okW0 and Kgs0 and Kgs0.beriKemenanganPemain then
					pcall(Kgs0.beriKemenanganPemain, sesi, pemain)
				end
			end
			sesi.endingPemainBerjalan[uid] = nil
			pemain:SetAttribute("SedangMenonton", false)
			pemain:SetAttribute("SprintTakTerbatas", false)
			pemain:SetAttribute("PunyaSenter", nil)
			pemain:SetAttribute("PunyaKertasKode", nil)
			pemain:SetAttribute("PunyaKertasKodeRombongan", nil)
			pemain:SetAttribute("DalamRombongan", nil)
			pemain:SetAttribute("LolosKejarB03", nil)
			pemain:SetAttribute("ModePantauAdmin", false)
			if _G.BebaskanPemainDariKeberangkatan then
				pcall(_G.BebaskanPemainDariKeberangkatan, pemain)
			end
			if okPosOut and PosSvcOut and PosSvcOut.keluarkanPemainDariSesi then
				pcall(PosSvcOut.keluarkanPemainDariSesi, pemain)
			end
			if _G.TeleportKembaliKeLobi and _G.TeleportKembaliKeLobi(pemain) then
				return
			end
			local okChat, ChatSvc = pcall(function()
				return require(game:GetService("ServerScriptService"):WaitForChild("ChatSesiService"))
			end)
			if okChat and ChatSvc and ChatSvc.kembalikanKeLobi then
				pcall(ChatSvc.kembalikanKeLobi, pemain)
			end
			local remStatus = game:GetService("ReplicatedStorage"):FindFirstChild("HorrorRemotes")
				and game:GetService("ReplicatedStorage").HorrorRemotes:FindFirstChild("StatusKeberangkatan")
			remoteCerita:FireClient(pemain, "bab9_kembali_lobi")
			if remStatus then remStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" }) end
			pcall(function() pemain:LoadCharacter() end)
			if okPosOut and PosSvcOut and PosSvcOut.pulihkanInventarisKembaliLobi then
				pcall(PosSvcOut.pulihkanInventarisKembaliLobi, pemain)
			end
			task.delay(0.5, function()
				if pemain.Parent == Players then
					local sp = workspace:FindFirstChild("SpawnLocation", true)
					local cfLobi = (sp and sp:IsA("BasePart")) and (sp.CFrame + Vector3.new(0, 4, 0)) or CFrame.new(83.3, 5.5, 6.5)
					local hrpL = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
					local humL = pemain.Character and pemain.Character:FindFirstChildOfClass("Humanoid")
					if hrpL then
						hrpL.Anchored = false
						hrpL.AssemblyLinearVelocity = Vector3.zero
						hrpL.CFrame = cfLobi
					end
					if humL then
						humL.PlatformStand = false
						humL.WalkSpeed = 12
						humL.JumpPower = 50
						humL.JumpHeight = 7.2
					end
					remoteCerita:FireClient(pemain, "bab9_kembali_lobi")
					if remStatus then remStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" }) end
					local okWin2, KemenanganSvc2 = pcall(function()
						return require(game:GetService("ServerScriptService"):WaitForChild("KemenanganGelarService"))
					end)
					if okWin2 and KemenanganSvc2 and KemenanganSvc2.selesaiKembaliLobi then
						pcall(KemenanganSvc2.selesaiKembaliLobi, pemain)
					end
				end
			end)
		end
	end)
	if klon then
		klon.Destroying:Connect(function()
			if connRemoteBab9 then
				connRemoteBab9:Disconnect()
				connRemoteBab9 = nil
			end
		end)
	end

	if prTurunSelokan and prTurunSelokan:IsA("ProximityPrompt") then
		prTurunSelokan.Triggered:Connect(function(pemain)
			if not sesi.rakDigeser or not sesi.suratDesaDibaca or sesi.pemainTurunSelokan[pemain] or not adalahAnggotaSesi(pemain) then return end
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then return end

			sesi.pemainTurunSelokan[pemain] = true
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0

			local truss = tbt and tbt:FindFirstChild("TrussTanggaSumur")
			local topPos = (dasarSumur and Vector3.new(dasarSumur.Position.X + 1.2, (titikPromptLantai and titikPromptLantai.Position.Y or hrp.Position.Y) + 2.2, dasarSumur.Position.Z)) or (hrp.Position + Vector3.new(0, 2.0, 0))
			local bottomPos = (dasarSumur and dasarSumur.Position or (topPos - Vector3.new(0, 42, 0))) + Vector3.new(0, 4.2, 0)
			local lookPos = mulutGelap and (mulutGelap.Position + Vector3.new(0, 1.0, 0)) or (bottomPos + Vector3.new(4, 0, 2))
			local ladderX = truss and truss.Position.X or (topPos.X - 2.95)
			local ladderZ = truss and truss.Position.Z or topPos.Z

			remoteCerita:FireClient(pemain, "cutscene_turun_selokan", {
				topPos = topPos,
				bottomPos = bottomPos,
				lookPos = lookPos,
				ladderXZ = Vector3.new(ladderX, 0, ladderZ),
			})

			task.delay(3.55, function()
				if not (klon and klon.Parent) or pemain.Parent ~= Players then return end
				local kNow = pemain.Character
				local hNow = kNow and kNow:FindFirstChildOfClass("Humanoid")
				local rNow = kNow and kNow:FindFirstChild("HumanoidRootPart")
				if rNow then
					rNow.CFrame = CFrame.lookAt(bottomPos, Vector3.new(lookPos.X, bottomPos.Y, lookPos.Z))
				end
				if hNow then
					hNow.WalkSpeed = 16
					hNow.JumpPower = 50
					hNow.JumpHeight = 7.2
				end
				remoteCerita:FireClient(pemain, "kunci_sumur_tidak_bisa_naik")
			end)
		end)
	end

	local okT1, t1Mod = pcall(function()
		return require(game:GetService("ServerScriptService"):WaitForChild("Tahap1AulaServisService"))
	end)
	if okT1 and t1Mod and t1Mod.pasang then
		t1Mod.pasang(ctx)
	end
end

return Bab9SampaiTamatService

