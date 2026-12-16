-- Tahap1AulaServisService: 4 Ruang Bergembok (Gudang Alat, Ruang Pompa, Ruang Arsip, Ruang Pengawas) + Denah 6 Generator (Mabar Shared Progress)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Tahap1AulaServisService = {}
local KODE_PENGAWAS = "472" -- Urutan Gambar: I (Pipa Merah = 4) -> II (Pipa Kuning = 7) -> III (Pipa Biru = 2)

local function buatToolMisi(namaTool, tip, warna, ukuran)
	local t = Instance.new("Tool")
	t.Name = namaTool
	t.ToolTip = tip
	t.CanBeDropped = false
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = ukuran or Vector3.new(0.3, 0.3, 0.8)
	h.Material = Enum.Material.Metal
	h.Color = warna or Color3.fromRGB(196, 162, 68)
	h.CanCollide = false
	h.Massless = true
	h.Parent = t
	return t
end

function Tahap1AulaServisService.pasang(ctx)
	local klon = ctx.klon
	local menaraMdl = ctx.menaraMdl
	local sesi = ctx.sesi
	local daftarAktif = ctx.daftarAktif
	local kirimObjektifSemua = ctx.kirimObjektifSemua
	local kirimMonologSemua = ctx.kirimMonologSemua
	local kirimObjektifPemainCtx = ctx.kirimObjektifPemain
	local kirimMonologPemainCtx = ctx.kirimMonologPemain
	local remoteCerita = ctx.remoteCerita
	local remStatusT1 = ReplicatedStorage:FindFirstChild("HorrorRemotes")
		and ReplicatedStorage.HorrorRemotes:FindFirstChild("StatusKeberangkatan")

	local function kirimObjektifPemainT1(pemain, teks)
		if not pemain or pemain.Parent ~= Players then return end
		if kirimObjektifPemainCtx then
			kirimObjektifPemainCtx(pemain, teks, true)
		elseif remStatusT1 then
			remStatusT1:FireClient(pemain, {
				jenis = "fase",
				nama = "perbarui_objektif",
				tujuan = teks,
				objektifUtama = true,
			})
		elseif kirimObjektifSemua then
			kirimObjektifSemua(teks)
		end
	end

	local function kirimMonologPemainT1(pemain, teks)
		if not pemain or pemain.Parent ~= Players then return end
		if kirimMonologPemainCtx then
			kirimMonologPemainCtx(pemain, teks)
		elseif remStatusT1 then
			remStatusT1:FireClient(pemain, { jenis = "pengumuman", teks = teks, gaya = "normal" })
		elseif kirimMonologSemua then
			kirimMonologSemua(teks)
		end
	end

	local bawah = menaraMdl and menaraMdl:FindFirstChild("RuangBawahTanahMenara")
	local aula = bawah and bawah:FindFirstChild("AulaPenyimpananBawahTanah")
	local lantaiAula = aula and aula:FindFirstChild("LantaiAula")
	local hermes = aula and aula:FindFirstChild("Tahap1Hermes")
	if not hermes or not lantaiAula then return end

	-- Bersihkan Terrain untuk aula yang diperbesar (165 stud) beserta ke-4 ruang tambahan & LabirinServis
	local function bersihkanTerrainRuangAula()
		local terrain = workspace.Terrain
		if not terrain then return end
		pcall(function()
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(0, 8.8, 11.75)), Vector3.new(178.0, 18.2, 83.5), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-17.0, 8.8, -38.25)), Vector3.new(142.0, 18.2, 24.5), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-92.0, 7.2, 5.0)), Vector3.new(28.0, 15.5, 72.0), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(92.0, 7.2, 25.5)), Vector3.new(28.0, 15.5, 28.0), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(-5.0, 8.2, -62.0)), Vector3.new(46.0, 16.5, 28.0), Enum.Material.Air)
			-- Bersihkan Terrain untuk seluruh area LabirinServis 13x10 (Utara, Tengah, Timur, B-03, Tangga Menara)
			terrain:FillBlock(CFrame.new(lantaiAula.Position + Vector3.new(92.5, 1.8, -78.0)), Vector3.new(174.0, 32.0, 144.0), Enum.Material.Air)
		end)
	end

	local function bersihkanPohonMenembusBawah()
		local hutanAwal = klon and klon:FindFirstChild("HutanAwal")
		if not hutanAwal then return end
		local baseX, baseZ = lantaiAula.Position.X, lantaiAula.Position.Z
		for _, namaF in ipairs({"HutanSawitTinggi", "PohonTropis", "VegetasiTepi", "VegetasiLembahMenara"}) do
			local fld = hutanAwal:FindFirstChild(namaF)
			if fld then
				for _, item in ipairs(fld:GetChildren()) do
					local cf, sz
					if item:IsA("Model") then cf, sz = item:GetBoundingBox()
					elseif item:IsA("BasePart") then cf, sz = item.CFrame, item.Size end
					if cf and sz then
						local p = cf.Position
						local botY = p.Y - sz.Y * 0.5
						if p.X >= baseX - 110 and p.X <= baseX + 185 and p.Z >= baseZ - 150 and p.Z <= baseZ + 170 and botY < -4.2 then
							local dy = -3.6 - botY
							if item:IsA("Model") then item:PivotTo(item:GetPivot() + Vector3.new(0, dy, 0))
							elseif item:IsA("BasePart") then item.CFrame = item.CFrame + Vector3.new(0, dy, 0) end
						end
					end
				end
			end
		end
	end
	bersihkanTerrainRuangAula()
	bersihkanPohonMenembusBawah()
	task.delay(0.8, bersihkanPohonMenembusBawah)
	sesi.bersihkanTerrainRuangAula = bersihkanTerrainRuangAula

	local function adalahAnggotaSesi(pemain)
		if not pemain or pemain.Parent ~= Players then return false end
		for _, p in ipairs(daftarAktif()) do
			if p == pemain then return true end
		end
		return false
	end

	-- Sinkronisasi Tool Misi Bersama Rombongan (kebal pemain mati / keluar!)
	local specTools = {
		KunciGudang = { flagAmbil = "kunciGudangDiambil", flagPakai = "gudangAlatTerbuka", tip = "Kunci gembok Gudang Alat", col = Color3.fromRGB(196, 162, 68), sz = Vector3.new(0.2, 0.4, 0.7) },
		PengaitPerawatan = { flagAmbil = "pengaitDiambil", flagPakai = "kunciPompaDitarik", tip = "Pengait besi untuk menarik barang di saluran", col = Color3.fromRGB(142, 148, 156), sz = Vector3.new(0.2, 0.2, 2.6) },
		KunciPompa = { flagAmbil = "kunciPompaDiambil", flagPakai = "ruangPompaTerbuka", tip = "Kunci gembok Ruang Pompa", col = Color3.fromRGB(208, 174, 72), sz = Vector3.new(0.2, 0.4, 0.7) },
		RodaKatup = { flagAmbil = "rodaKatupDiambil", flagPakai = "rodaKatupTerpasang", tip = "Roda katup pembuangan saluran", col = Color3.fromRGB(154, 46, 38), sz = Vector3.new(0.9, 0.2, 0.9) },
		KunciArsip = { flagAmbil = "kunciArsipDiambil", flagPakai = "ruangArsipTerbuka", tip = "Kunci gembok Ruang Arsip", col = Color3.fromRGB(118, 168, 196), sz = Vector3.new(0.2, 0.4, 0.7) },
	}

	sesi.itemDiambilPemain = sesi.itemDiambilPemain or {}

	local function sinkronkanToolPemain(p)
		if not p or p.Parent ~= Players then return end
		local bp = p:FindFirstChildOfClass("Backpack") or p:WaitForChild("Backpack", 4)
		local kar = p.Character
		if not bp or bp.Parent ~= p then return end
		for nama, sp in pairs(specTools) do
			local diambilPribadi = (sesi.itemDiambilPemain[nama] and sesi.itemDiambilPemain[nama][p.UserId] == true)
				or (sesi._itemAdminSkip == true and sesi[sp.flagAmbil] == true)
			local aktif = diambilPribadi and not (sesi[sp.flagPakai] == true)
			local diBp = bp:FindFirstChild(nama)
			local diKar = kar and kar:FindFirstChild(nama)
			if aktif and not diBp and not diKar then
				buatToolMisi(nama, sp.tip, sp.col, sp.sz).Parent = bp
			elseif (not aktif) then
				if diBp then diBp:Destroy() end
				if diKar then diKar:Destroy() end
			end
		end
		if (sesi.punyaKertasRombongan or p:GetAttribute("PunyaKertasKodeRombongan") == true or p:GetAttribute("PunyaKertasKode") == true)
			and not bp:FindFirstChild("KertasKode") and not (kar and kar:FindFirstChild("KertasKode")) then
			local okPos, posMod = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("PosKM20StoryService")) end)
			if okPos and posMod and posMod.buatToolKertasKode then
				posMod.buatToolKertasKode().Parent = bp
			end
		end
		local aktifDenah = (sesi.denahDibaca == true) and not (sesi.kejarPelarianSelesai == true) and not (sesi.progresPribadiMenaraAktif == true) and not (sesi.pemainLolosKejar and sesi.pemainLolosKejar[p] == true)
		local dBp = bp:FindFirstChild("DenahLabirin")
		local dKar = kar and kar:FindFirstChild("DenahLabirin")
		if aktifDenah and not dBp and not dKar then
			local tDenah = Instance.new("Tool")
			tDenah.Name = "DenahLabirin"
			tDenah.ToolTip = "Peta Labirin Servis (Klik atau tekan M untuk buka layar penuh)"
			tDenah.RequiresHandle = true
			tDenah.CanBeDropped = false
			tDenah.Grip = CFrame.new(0, -0.15, -0.55) * CFrame.Angles(math.rad(-22), 0, 0)

			local hDenah = Instance.new("Part")
			hDenah.Name = "Handle"
			hDenah.Size = Vector3.new(1.50, 0.05, 1.05)
			hDenah.Material = Enum.Material.SmoothPlastic
			hDenah.Color = Color3.fromRGB(218, 204, 174)
			hDenah.CanCollide = false
			hDenah.Massless = true
			hDenah.Parent = tDenah

			local sg = Instance.new("SurfaceGui", hDenah)
			sg.Face = Enum.NormalId.Top
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 72
			local bg = Instance.new("Frame", sg)
			bg.Size = UDim2.fromScale(1, 1)
			bg.BackgroundColor3 = Color3.fromRGB(224, 212, 184)
			bg.BorderSizePixel = 0
			local st = Instance.new("UIStroke", bg)
			st.Color = Color3.fromRGB(94, 76, 54)
			st.Thickness = 2
			local ttl = Instance.new("TextLabel", bg)
			ttl.Size = UDim2.new(1, -8, 0.28, 0); ttl.Position = UDim2.fromOffset(4, 2)
			ttl.BackgroundTransparency = 1; ttl.Font = Enum.Font.Antique; ttl.TextScaled = true
			ttl.TextColor3 = Color3.fromRGB(42, 34, 24); ttl.Text = "PETA LABIRIN KM 20"
			local sub = Instance.new("TextLabel", bg)
			sub.Size = UDim2.new(1, -8, 0.58, 0); sub.Position = UDim2.fromScale(0, 0.34)
			sub.BackgroundTransparency = 1; sub.Font = Enum.Font.GothamBold; sub.TextScaled = true
			sub.TextColor3 = Color3.fromRGB(88, 68, 46); sub.Text = "⚡ 6 GEN  →  🔧 B-03  →  ★ PULANG"

			tDenah.Parent = bp
		elseif not aktifDenah then
			if dBp then dBp:Destroy() end
			if dKar then dKar:Destroy() end
		end
		local sudahPasangPribadi = (sesi.modulRelaiTerpasangPemain and sesi.modulRelaiTerpasangPemain[p.UserId] == true)
		local punyaRelaiPribadi = (sesi.itemDiambilPemain.ModulRelai and sesi.itemDiambilPemain.ModulRelai[p.UserId] == true)
			or (sesi._modulRelaiAdminSkip == true and sesi.modulRelaiDiambil == true)
		local aktifRelai = punyaRelaiPribadi and (sesi.modulRelaiDiambil == true) and not sudahPasangPribadi
		local rBp = bp:FindFirstChild("ModulRelai")
		local rKar = kar and kar:FindFirstChild("ModulRelai")
		if aktifRelai and not rBp and not rKar then
			local tRelai = Instance.new("Tool")
			tRelai.Name = "ModulRelai"
			tRelai.ToolTip = "Modul Relai B-03 — pasang di panel pemancar puncak menara"
			tRelai.RequiresHandle = true
			tRelai.CanBeDropped = false
			tRelai.Grip = CFrame.new(0, -0.10, -0.35)

			local hRelai = Instance.new("Part")
			hRelai.Name = "Handle"
			hRelai.Size = Vector3.new(0.85, 0.45, 0.65)
			hRelai.Material = Enum.Material.Metal
			hRelai.Color = Color3.fromRGB(58, 66, 76)
			hRelai.CanCollide = false
			hRelai.Massless = true
			hRelai.Parent = tRelai

			local ledR = Instance.new("Part")
			ledR.Name = "LedRelaiTool"
			ledR.Size = Vector3.new(0.18, 0.14, 0.14)
			ledR.Material = Enum.Material.Neon
			ledR.Color = Color3.fromRGB(72, 234, 212)
			ledR.CanCollide = false
			ledR.Massless = true
			ledR.CFrame = hRelai.CFrame * CFrame.new(0.24, 0.22, -0.14)
			ledR.Parent = tRelai
			local wLed = Instance.new("WeldConstraint", hRelai)
			wLed.Part0 = hRelai; wLed.Part1 = ledR

			tRelai.Parent = bp
		elseif not aktifRelai then
			if rBp then rBp:Destroy() end
			if rKar then rKar:Destroy() end
		end
	end

	local function sinkronkanToolRombongan()
		for _, p in ipairs(daftarAktif()) do
			sinkronkanToolPemain(p)
		end
	end
	local function tandaiItemDiambilPribadi(pemain, itemKey, itemMdl, prItem)
		if not pemain or pemain.Parent ~= Players then return end
		sesi.itemDiambilPemain = sesi.itemDiambilPemain or {}
		sesi.itemDiambilPemain[itemKey] = sesi.itemDiambilPemain[itemKey] or {}
		sesi.itemDiambilPemain[itemKey][pemain.UserId] = true
		sinkronkanToolPemain(pemain)
		remoteCerita:FireClient(pemain, "tahap1_sembunyi_item_lokal", {
			model = itemMdl,
			prompt = prItem,
		})
	end
	sesi.sinkronkanToolPemain = sinkronkanToolPemain
	sesi.sinkronkanToolRombongan = sinkronkanToolRombongan

	-- Pastikan jika pemain respawn/masuk ulang, item misi rombongan tetap tersedia
	local connChar = {}
	local function pantauPemain(p)
		if connChar[p] then return end
		connChar[p] = p.CharacterAdded:Connect(function()
			task.wait(0.4)
			if klon and klon.Parent and adalahAnggotaSesi(p) then
				sinkronkanToolPemain(p)
			end
		end)
	end
	for _, p in ipairs(daftarAktif()) do pantauPemain(p) end

	local function sembunyikanModel(mdl)
		if not mdl then return end
		for _, d in ipairs(mdl:GetDescendants()) do
			if d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false
			elseif d:IsA("ProximityPrompt") then d.Enabled = false end
		end
	end

	local function bukaGembokDanPintu(gembokMdl, pintuMdl, sudutDerajat)
		if gembokMdl and gembokMdl.PrimaryPart then
			local leher = gembokMdl:FindFirstChild("LeherGembok") or gembokMdl:FindFirstChild("LeherGembokAngka")
			if leher then
				TweenService:Create(leher, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					CFrame = leher.CFrame + Vector3.new(0, 0.18, 0),
				}):Play()
			end
			task.delay(0.24, function()
				sembunyikanModel(gembokMdl)
			end)
		end
		if pintuMdl and pintuMdl.PrimaryPart then
			for _, d in ipairs(pintuMdl:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false
				elseif d:IsA("ProximityPrompt") then d.Enabled = false end
			end
			local cfAwal = pintuMdl:GetPivot()
			local cfAkhir = cfAwal * CFrame.Angles(0, math.rad(sudutDerajat), 0)
			task.delay(0.26, function()
				local nv = Instance.new("NumberValue")
				nv.Value = 0
				local c = nv.Changed:Connect(function(v)
					if pintuMdl and pintuMdl.Parent then pintuMdl:PivotTo(cfAwal:Lerp(cfAkhir, v)) end
				end)
				local tw = TweenService:Create(nv, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = 1 })
				tw.Completed:Connect(function()
					c:Disconnect(); nv:Destroy()
					if pintuMdl and pintuMdl.Parent then pintuMdl:PivotTo(cfAkhir) end
				end)
				tw:Play()
			end)
		end
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "tahap1_sfx", "buka_gembok_pintu")
		end
	end

	local function sorotTargetAula(_target)
		-- Sorotan menyala dinonaktifkan sesuai arahan desain agar pemain mengecek secara alami
	end

	local tempatSembunyiAula = hermes:FindFirstChild("TempatSembunyiAula")

	local function aturPromptSembunyiAula(aktif)
		if not tempatSembunyiAula then return end
		for _, pr in ipairs(tempatSembunyiAula:GetDescendants()) do
			if pr:IsA("ProximityPrompt") and pr.Name == "PromptSembunyiLemari" then
				pr.Enabled = aktif and true or false
			end
		end
	end
	aturPromptSembunyiAula(false)

	local function aturPromptZonaLaci(zona, aktif)
		for _, pr in ipairs(hermes:GetDescendants()) do
			if pr:IsA("ProximityPrompt") and pr.Name == "PromptBukaLaciSisi" then
				local laciMdl = pr.Parent and pr.Parent.Parent
				if laciMdl and laciMdl:IsA("Model") and laciMdl:GetAttribute("ZonaLaci") == zona then
					pr.Enabled = aktif and true or false
				end
			end
		end
	end

	local function animasikanLaciAtauPintu(laciMdl, buka)
		if not laciMdl then return end
		if laciMdl:GetAttribute("TipeBuka") == "AyunPintu" and laciMdl.PrimaryPart then
			local daun = laciMdl.PrimaryPart
			local gagang = laciMdl:FindFirstChild("PeganganPintu")
			local cfTutup = laciMdl:GetAttribute("_SavedCFTutup")
			if not cfTutup then
				cfTutup = daun.CFrame
				laciMdl:SetAttribute("_SavedCFTutup", cfTutup)
				if gagang then
					laciMdl:SetAttribute("_OffGagang", cfTutup:ToObjectSpace(gagang.CFrame))
				end
			end
			local engselX = tonumber(laciMdl:GetAttribute("EngselLokalX")) or 0
			local sudutDeg = tonumber(laciMdl:GetAttribute("SudutAyun")) or 95
			local engselOffset = CFrame.new(engselX, 0, 0)
			local cfBuka = (cfTutup * engselOffset) * CFrame.Angles(0, math.rad(sudutDeg), 0) * engselOffset:Inverse()
			local cfAwal = daun.CFrame
			local cfAkhir = buka and cfBuka or cfTutup
			local offGagang = laciMdl:GetAttribute("_OffGagang")
			daun.CanCollide = false

			local nv = Instance.new("NumberValue")
			nv.Value = 0
			local c = nv.Changed:Connect(function(v)
				if daun and daun.Parent then
					local cfNow = cfAwal:Lerp(cfAkhir, v)
					daun.CFrame = cfNow
					if gagang and gagang.Parent and offGagang then
						gagang.CFrame = cfNow * offGagang
					end
				end
			end)
			local tw = TweenService:Create(nv, TweenInfo.new(0.40, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = 1 })
			tw.Completed:Connect(function()
				c:Disconnect()
				nv:Destroy()
				if daun and daun.Parent then
					daun.CFrame = cfAkhir
					if gagang and gagang.Parent and offGagang then
						gagang.CFrame = cfAkhir * offGagang
					end
					if not buka then daun.CanCollide = true end
				end
				laciMdl:SetAttribute("_SedangAnimasi", false)
			end)
			tw:Play()
			return
		end

		local arah = laciMdl:GetAttribute("ArahTarik")
		if typeof(arah) ~= "Vector3" or arah.Magnitude < 0.05 then
			arah = Vector3.new(0, 0, -1)
		else
			arah = arah.Unit
		end
		local cfTutup = laciMdl:GetAttribute("_SavedCFTutup")
		if not cfTutup then
			cfTutup = laciMdl:GetPivot()
			laciMdl:SetAttribute("_SavedCFTutup", cfTutup)
		end
		local cfBuka = cfTutup + arah * 1.12
		local cfAwal = laciMdl:GetPivot()
		local cfAkhir = buka and cfBuka or cfTutup

		local nv = Instance.new("NumberValue")
		nv.Value = 0
		local c = nv.Changed:Connect(function(v)
			if laciMdl and laciMdl.Parent then
				laciMdl:PivotTo(cfAwal:Lerp(cfAkhir, v))
			end
		end)
		local tw = TweenService:Create(nv, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = 1 })
		tw.Completed:Connect(function()
			c:Disconnect()
			nv:Destroy()
			if laciMdl and laciMdl.Parent then
				laciMdl:PivotTo(cfAkhir)
			end
			laciMdl:SetAttribute("_SedangAnimasi", false)
		end)
		tw:Play()
	end

	local function aktifkanAulaAwal()
		if sesi.aulaTercapai then return end
		sesi.aulaTercapai = true
		bersihkanTerrainRuangAula()
		local bolehSembunyiAula = not sesi.beguAulaBab12Nonaktif and not sesi.ruangPengawasTerbuka and not sesi.denahDibaca and not sesi.kejarPelarianAktif and not sesi.modulRelaiDiambil
		aturPromptSembunyiAula(bolehSembunyiAula)
		if not sesi.kunciGudangDiambil then
			-- Tetap aktifkan laci aula (dan tetap bisa dibuka-tutup setelah item diambil!)
		end
		aturPromptZonaLaci("Aula", true)
		if not sesi.gudangAlatTerbuka then
			kirimObjektifSemua("Periksa setiap laci di aula untuk mencari Kunci Gudang Alat.")
		end
		if not sesi.beguAulaBab12Nonaktif and not sesi.beguAulaBab12Terpicu and not sesi.ruangPengawasTerbuka and not sesi.denahDibaca then
			task.delay(0.28, function()
				if klon and klon.Parent and sesi.mulaiPertemuanBeguBab12 then
					sesi.mulaiPertemuanBeguBab12()
				end
			end)
		end
	end
	sesi.aktifkanAulaAwal = aktifkanAulaAwal

	-- =====================================================================
	-- BAB 12: PERTEMUAN PERTAMA BEGU GANJANG DI AULA (SOROTAN -> PATROLI -> KEJAR LOS)
	-- =====================================================================
	-- Angka kecepatan diambil langsung dari SprintStaminaClient (jalan = 12, sprint normal = 16)
	local KECEPATAN_SPRINT_PEMAIN = 16
	local KECEPATAN_PATROLI_BEGU = 9.0 -- Lincah berpatroli mengitari aula (setara/lebih gesit dari labirin)
	local KECEPATAN_KEJAR_BEGU = 13.8 -- Lebih cepat dari jalan pemain (12) saat mengejar & menghampiri persembunyian
	local KECEPATAN_KEJAR_BEGU_SPRINT = 15.8 -- Kejaran intens saat pemain sprint, tipis di bawah 16 agar masih bisa kabur/bersembunyi!
	local WAKTU_BERDIRI_PERSEMBUNYIAN = 3.0
	local connBeguAula = nil
	local beguAulaMdl = nil
	sesi.beguKebalSampai = sesi.beguKebalSampai or {}

	local function matikanBeguAula()
		if connBeguAula then
			connBeguAula:Disconnect()
			connBeguAula = nil
		end
		if beguAulaMdl and beguAulaMdl.Parent then
			beguAulaMdl:Destroy()
		end
		beguAulaMdl = nil
		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "tahap1_begu_status", { mode = "off" })
		end
	end
	sesi.matikanBeguAula = matikanBeguAula

	-- =====================================================================
	-- SISTEM MATI SAAT TERTANGKAP & MODE MENONTON TEMAN (SPECTATOR MABAR)
	-- =====================================================================
	sesi.pemainMatiKejar = sesi.pemainMatiKejar or {}
	local connPenontonChar = {}

	local function sembunyikanKarakterPenonton(p, kar)
		if not (p and kar and sesi.pemainMatiKejar[p]) then return end
		local hrp = kar:WaitForChild("HumanoidRootPart", 4)
		local hum = kar:WaitForChild("Humanoid", 4)
		if not sesi.pemainMatiKejar[p] then return end
		if hum then
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			hum.PlatformStand = true
		end
		if hrp and lantaiAula then
			hrp.Anchored = true
			hrp.CFrame = CFrame.new(lantaiAula.Position + Vector3.new(0, 62, 0))
		end
		for _, d in ipairs(kar:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Transparency = 1
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
			elseif d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = 1
			elseif d:IsA("BillboardGui") then
				d.Enabled = false
			end
		end
	end

	local function daftarTemanHidup()
		local hasil = {}
		for _, pl in ipairs(daftarAktif()) do
			if pl and pl.Parent == Players and not sesi.pemainMatiKejar[pl] then
				table.insert(hasil, pl)
			end
		end
		return hasil
	end

	local function sinkronkanDaftarMenonton()
		local hidup = daftarTemanHidup()
		local bolehRevive = (sesi.terakhirPakaiRobux == true)
		for pMati, _ in pairs(sesi.pemainMatiKejar) do
			if pMati and pMati.Parent == Players then
				remoteCerita:FireClient(pMati, "tahap1_spectate_mulai", {
					daftarTarget = hidup,
					hargaRobux = 15,
					bolehBeliHidupLagi = bolehRevive,
				})
			end
		end
	end

	local function bangkitkanSatuPemain(pMati, tujuanCF, pesan)
		if not pMati or not sesi.pemainMatiKejar[pMati] then return false end
		sesi.pemainMatiKejar[pMati] = nil
		if connPenontonChar[pMati] then
			connPenontonChar[pMati]:Disconnect()
			connPenontonChar[pMati] = nil
		end
		if pMati.Parent == Players then
			pMati:SetAttribute("SedangMenonton", false)
			if sesi.kejarPelarianAktif then
				pMati:SetAttribute("SprintTakTerbatas", true)
			end
			sesi.beguKebalSampai[pMati] = os.clock() + 6.5
			if sesi.aturKebalPelarianPemain then
				sesi.aturKebalPelarianPemain(pMati, 6.5)
			end
			local okRev, RevSvc = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService")) end)
			if okRev and RevSvc and RevSvc.hapusCallback then RevSvc.hapusCallback(pMati) end
			remoteCerita:FireClient(pMati, "tahap1_tutup_layar_mati")
			remoteCerita:FireClient(pMati, "tahap1_spectate_selesai")
			local kar = pMati.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if (not kar) or (not hum) or hum.Health <= 0 then
				pcall(function() pMati:LoadCharacter() end)
				task.delay(0.55, function()
					if pMati and pMati.Parent == Players and klon and klon.Parent then
						if tujuanCF then
							pcall(function() pMati:RequestStreamAroundAsync(tujuanCF.Position, 2) end)
						end
						local k2 = pMati.Character
						local r2 = k2 and k2:FindFirstChild("HumanoidRootPart")
						local h2 = k2 and k2:FindFirstChildOfClass("Humanoid")
						if r2 and tujuanCF then
							r2.Anchored = false
							r2.AssemblyLinearVelocity = Vector3.zero
							r2.CFrame = tujuanCF
						end
						if h2 then
							h2.Health = h2.MaxHealth
							h2.PlatformStand = false
							h2.WalkSpeed = 16
							h2.JumpPower = 50
							h2.JumpHeight = 7.2
						end
						if sesi.kejarPelarianAktif then
							pMati:SetAttribute("SprintTakTerbatas", true)
						end
						sinkronkanToolRombongan()
						if tujuanCF then
							remoteCerita:FireClient(pMati, "tahap1_hadapkan_kamera", { arah = tujuanCF.LookVector })
						end
					end
				end)
			else
				if tujuanCF then
					pcall(function() pMati:RequestStreamAroundAsync(tujuanCF.Position, 2) end)
				end
				for _, d in ipairs(kar:GetDescendants()) do
					if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
						d.Transparency = 0
						if d.Name == "Torso" or d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "Head" then
							d.CanCollide = true
						end
						d.CanTouch = true
						d.CanQuery = true
					elseif d:IsA("Decal") or d:IsA("Texture") then
						d.Transparency = 0
					elseif d:IsA("BillboardGui") then
						d.Enabled = true
					end
				end
				if hrp then
					hrp.Anchored = false
					hrp.AssemblyLinearVelocity = Vector3.zero
					if tujuanCF then hrp.CFrame = tujuanCF end
				end
				hum.Health = hum.MaxHealth
				hum.PlatformStand = false
				hum.WalkSpeed = 16
				hum.JumpPower = 50
				hum.JumpHeight = 7.2
				sinkronkanToolRombongan()
				if tujuanCF then
					remoteCerita:FireClient(pMati, "tahap1_hadapkan_kamera", { arah = tujuanCF.LookVector })
				end
			end
			sinkronkanDaftarMenonton()
			if pesan and kirimMonologSemua then
				kirimMonologSemua(pesan)
			end
			return true
		end
		return false
	end

	local function bangkitkanSemuaPenonton(tujuanCF, pesan)
		local daftarMati = {}
		for pMati, _ in pairs(sesi.pemainMatiKejar) do
			table.insert(daftarMati, pMati)
		end
		local adaPenonton = false
		for _, pMati in ipairs(daftarMati) do
			if bangkitkanSatuPemain(pMati, tujuanCF, nil) then
				adaPenonton = true
			end
		end
		if adaPenonton and pesan and kirimMonologSemua then
			kirimMonologSemua(pesan)
		end
	end
	sesi.bangkitkanSemuaPenonton = bangkitkanSemuaPenonton

	local function cariCFReviveMabarAktif(kembaliCF)
		-- Khusus saat kejar-kejaran pelarian aktif di Mabar: spawn langsung sedikit di depan teman yang paling depan mengikuti jalur 1 arah!
		if sesi.kejarPelarianAktif and sesi.hitungSpawnDepanTemanPelarian then
			local cfDepan = sesi.hitungSpawnDepanTemanPelarian()
			if cfDepan then
				return cfDepan, true
			end
		end
		-- Fase lain saat masih ada teman hidup (Aula / Labirin Generator): spawn dekat teman yang masih bertahan
		for _, teman in ipairs(daftarTemanHidup()) do
			local rT = teman.Character and teman.Character:FindFirstChild("HumanoidRootPart")
			if rT then
				return CFrame.new(rT.Position + Vector3.new(0, 0.5, 0)) * (rT.CFrame - rT.CFrame.Position), false
			end
		end
		return kembaliCF, false
	end

	local function tampilkanLayarMatiKePemain(daftarKorban, kembaliCF, onTeamWipe)
		local okRev, RevSvc = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService")) end)
		for _, pMati in ipairs(daftarKorban) do
			if pMati and pMati.Parent == Players then
				if okRev and RevSvc and RevSvc.daftarCallbackHidupLagi then
					RevSvc.daftarCallbackHidupLagi(pMati, function()
						if not (klon and klon.Parent) then return end
						if #daftarTemanHidup() > 0 then
							local cfMabar, dariKejar = cariCFReviveMabarAktif(kembaliCF)
							bangkitkanSatuPemain(pMati, cfMabar, pMati.DisplayName .. " hidup kembali!")
							if dariKejar and cfMabar then
								remoteCerita:FireClient(pMati, "tahap1_begu_status", {
									mode = "chase",
									posStart = cfMabar.Position,
									arahDepan = cfMabar.LookVector,
									escapeWPs = sesi.escapeWPsKejar,
									floorY = sesi.floorYKejar,
									batasMulutLorongZ = sesi.batasMulutLorongZ,
									batasLorongNaikZ = sesi.batasLorongNaikZ,
									corridorCenterX = sesi.corridorCenterX,
								})
							end
						else
							-- SOLO / seluruh tim tumbang: reset misi (khusus kejar-kejaran wajib klik item Modul Relai lagi lalu dikejar!)
							if onTeamWipe then onTeamWipe() end
							bangkitkanSemuaPenonton(kembaliCF, "Hidup kembali!")
						end
					end)
				end
				remoteCerita:FireClient(pMati, "tahap1_spectate_selesai")
				remoteCerita:FireClient(pMati, "tahap1_tampil_layar_mati", { hargaRobux = 15 })
			end
		end
	end

	local function tanganiPemainTertangkap(korban, kembaliCF, onTeamWipe, pakaiRobux)
		if not korban or korban.Parent ~= Players or sesi.pemainMatiKejar[korban] then return end
		local adalahKejaranAkhirRobux = (pakaiRobux == true)
		sesi.terakhirKembaliCF = kembaliCF
		sesi.terakhirOnTeamWipe = onTeamWipe
		sesi.terakhirPakaiRobux = adalahKejaranAkhirRobux
		if sesi.hentikanPerbaikanPemain then sesi.hentikanPerbaikanPemain(korban) end
		if sesi.keluarkanPaksaDariSembunyi then sesi.keluarkanPaksaDariSembunyi(korban, true) end
		sesi.pemainMatiKejar[korban] = true
		sesi.prosesTertangkapSampai = sesi.prosesTertangkapSampai or {}
		sesi.prosesTertangkapSampai[korban] = os.clock() + 1.55
		sesi.beguKebalSampai[korban] = os.clock() + 999
		-- Putar jumpscare 3D asli di klien korban
		remoteCerita:FireClient(korban, "tahap1_begu_kena_serang", {
			fatal = true,
			durasi = 1.45,
		})

		-- Untuk misi non-Robux (cek laci / aula & generator labirin), baik SOLO maupun MABAR langsung bangkit kembali gratis di titik aman bawah tanah (dekat lorong / Ruang Pengawas), TANPA mati ke Lobby atau layar Robux!
		if not adalahKejaranAkhirRobux then
			korban:SetAttribute("SedangMenonton", false)
			local kKarAwal = korban.Character
			local kHumAwal = kKarAwal and kKarAwal:FindFirstChildOfClass("Humanoid")
			local kHrpAwal = kKarAwal and kKarAwal:FindFirstChild("HumanoidRootPart")
			if kHumAwal and kHumAwal.Health > 0 then
				kHumAwal.WalkSpeed = 0
				kHumAwal.JumpPower = 0
				kHumAwal.JumpHeight = 0
			end
			if kHrpAwal then
				kHrpAwal.Anchored = true
				kHrpAwal.AssemblyLinearVelocity = Vector3.zero
			end
			if kembaliCF then
				task.spawn(function()
					pcall(function() korban:RequestStreamAroundAsync(kembaliCF.Position, 2) end)
				end)
			end
			local hidupSekarang = daftarTemanHidup()
			for _, pl in ipairs(hidupSekarang) do
				remoteCerita:FireClient(pl, "tahap1_info_geledah", korban.DisplayName .. " tertangkap Begu Ganjang!")
			end
			task.delay(1.45, function()
				if sesi.prosesTertangkapSampai then sesi.prosesTertangkapSampai[korban] = nil end
				if not (klon and klon.Parent) or korban.Parent ~= Players or not sesi.pemainMatiKejar[korban] then return end
				if #daftarTemanHidup() > 0 then
					bangkitkanSatuPemain(korban, kembaliCF, nil)
				else
					if onTeamWipe then onTeamWipe() end
					bangkitkanSemuaPenonton(kembaliCF, nil)
				end
			end)
			return
		end

		korban:SetAttribute("SedangMenonton", true)

		-- Begitu karakter respawn setelah mati di kejaran akhir, tahan & sembunyikan otomatis selama masih mode menonton / layar mati
		if connPenontonChar[korban] then connPenontonChar[korban]:Disconnect() end
		connPenontonChar[korban] = korban.CharacterAdded:Connect(function(karBaru)
			if sesi.pemainMatiKejar[korban] and klon and klon.Parent then
				task.defer(function()
					sembunyikanKarakterPenonton(korban, karBaru)
				end)
			end
		end)

		local hidupSekarang = daftarTemanHidup()
		if #hidupSekarang > 0 then
			-- MABAR: Masih ada teman yang hidup -> Korban mati & menonton teman. Opsi beli Hidup Lagi (15 Robux) HANYA aktif saat kejar-kejaran akhir B-03!
			if adalahKejaranAkhirRobux then
				local okRevM, RevSvcM = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService")) end)
				if okRevM and RevSvcM and RevSvcM.daftarCallbackHidupLagi then
					RevSvcM.daftarCallbackHidupLagi(korban, function()
						if not (klon and klon.Parent) then return end
						if #daftarTemanHidup() > 0 then
							local cfMabar, dariKejar = cariCFReviveMabarAktif(kembaliCF)
							bangkitkanSatuPemain(korban, cfMabar, korban.DisplayName .. (dariKejar and " hidup kembali di barisan paling depan!" or " hidup kembali!"))
							if dariKejar and cfMabar then
								remoteCerita:FireClient(korban, "tahap1_begu_status", {
									mode = "chase",
									posStart = cfMabar.Position,
									arahDepan = cfMabar.LookVector,
									escapeWPs = sesi.escapeWPsKejar,
									floorY = sesi.floorYKejar,
									batasMulutLorongZ = sesi.batasMulutLorongZ,
									batasLorongNaikZ = sesi.batasLorongNaikZ,
									corridorCenterX = sesi.corridorCenterX,
								})
							end
						else
							if onTeamWipe then onTeamWipe() end
							bangkitkanSemuaPenonton(kembaliCF, "Hidup kembali!")
						end
					end)
				end
			end
			for _, pl in ipairs(hidupSekarang) do
				remoteCerita:FireClient(pl, "tahap1_info_geledah", korban.DisplayName .. " tertangkap Begu Ganjang! Bertahanlah!")
			end
			task.delay(1.26, function()
				if sesi.prosesTertangkapSampai then sesi.prosesTertangkapSampai[korban] = nil end
				if not (klon and klon.Parent) or korban.Parent ~= Players or not sesi.pemainMatiKejar[korban] then return end
				local kKar = korban.Character
				local kHum = kKar and kKar:FindFirstChildOfClass("Humanoid")
				if kHum and kHum.Health > 0 then
					kHum.Health = 0
				end
				local hidupNow = daftarTemanHidup()
				if #hidupNow > 0 then
					remoteCerita:FireClient(korban, "tahap1_spectate_mulai", {
						daftarTarget = hidupNow,
						hargaRobux = 15,
						bolehBeliHidupLagi = adalahKejaranAkhirRobux,
					})
					sinkronkanDaftarMenonton()
				else
					local semuaMati = {}
					for pm, _ in pairs(sesi.pemainMatiKejar) do table.insert(semuaMati, pm) end
					if adalahKejaranAkhirRobux then
						tampilkanLayarMatiKePemain(semuaMati, kembaliCF, onTeamWipe)
					else
						if onTeamWipe then onTeamWipe() end
						bangkitkanSemuaPenonton(kembaliCF, nil)
					end
				end
			end)
		else
			-- SOLO atau pemain terakhir tertangkap: bayar Robux HANYA untuk kejar-kejaran akhir B-03; tahap aula & generator otomatis bangkit gratis di titik aman!
			task.delay(1.26, function()
				if not (klon and klon.Parent) then return end
				local kKar = korban.Character
				local kHum = kKar and kKar:FindFirstChildOfClass("Humanoid")
				if kHum and kHum.Health > 0 then
					kHum.Health = 0
				end
				local semuaMati = {}
				for pm, _ in pairs(sesi.pemainMatiKejar) do table.insert(semuaMati, pm) end
				if adalahKejaranAkhirRobux then
					tampilkanLayarMatiKePemain(semuaMati, kembaliCF, onTeamWipe)
				else
					task.delay(0.55, function()
						if not (klon and klon.Parent) then return end
						if onTeamWipe then onTeamWipe() end
						bangkitkanSemuaPenonton(kembaliCF, nil)
					end)
				end
			end)
		end
	end

		-- Mabar: Bersihkan status pemain saat disconnect atau kembali ke lobi & tangani penonton yang tersisa agar tidak pernah soft-lock!
		sesi.saatPemainKeluarTahap1 = function(pemainKeluar)
			if not pemainKeluar then return end
			if sesi.hentikanPerbaikanPemain then
				pcall(sesi.hentikanPerbaikanPemain, pemainKeluar)
			end
			if sesi.keluarkanPaksaDariSembunyi then
				pcall(sesi.keluarkanPaksaDariSembunyi, pemainKeluar, true)
			end
			if sesi.sedangNaikSumur then
				sesi.sedangNaikSumur[pemainKeluar] = nil
			end
			pemainKeluar:SetAttribute("LolosKejarB03", nil)
			local duluMati = sesi.pemainMatiKejar[pemainKeluar] == true
			sesi.pemainMatiKejar[pemainKeluar] = nil
			if connPenontonChar[pemainKeluar] then
				connPenontonChar[pemainKeluar]:Disconnect()
				connPenontonChar[pemainKeluar] = nil
			end
			local okRevOut, RevSvcOut = pcall(function()
				return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService"))
			end)
			if okRevOut and RevSvcOut and RevSvcOut.hapusCallback then
				pcall(RevSvcOut.hapusCallback, pemainKeluar)
			end

			local hidupSisa = daftarTemanHidup()
			local semuaMatiSisa = {}
			for pm, _ in pairs(sesi.pemainMatiKejar) do
				if pm and pm.Parent == Players and adalahAnggotaSesi(pm) then
					table.insert(semuaMatiSisa, pm)
				else
					sesi.pemainMatiKejar[pm] = nil
				end
			end

			if #hidupSisa == 0 then
				if #semuaMatiSisa > 0 then
					if sesi.terakhirPakaiRobux then
						-- Teman hidup terakhir keluar/disconnect saat rekan lain sedang menonton di kejaran akhir -> tampilkan layar Kamu Mati (Hidup Lagi 15 Robux / Kembali ke Lobi)
						tampilkanLayarMatiKePemain(semuaMatiSisa, sesi.terakhirKembaliCF, sesi.terakhirOnTeamWipe)
					else
						if sesi.terakhirOnTeamWipe then sesi.terakhirOnTeamWipe() end
						bangkitkanSemuaPenonton(sesi.terakhirKembaliCF, "Bangkit kembali di dekat lorong...")
					end
				else
					-- Tidak ada lagi pemain di sesi -> matikan seluruh loop Begu
					matikanBeguAula()
					if sesi.matikanBeguLabirin then sesi.matikanBeguLabirin(false) end
					if sesi.hentikanKejarPelarian then sesi.hentikanKejarPelarian(false) end
				end
			elseif (not duluMati) and #semuaMatiSisa > 0 then
				sinkronkanDaftarMenonton()
			end
		end

	function sesi.resetBeguAulaAdmin()
		matikanBeguAula()
		if sesi.matikanBeguLabirin then sesi.matikanBeguLabirin() end
		if sesi.hentikanKejarPelarian then sesi.hentikanKejarPelarian(false) end
		bangkitkanSemuaPenonton(nil)
		sesi.beguAulaBab12Terpicu = false
		sesi.beguAulaBab12Nonaktif = false
		sesi.aulaTercapai = false
		sesi.beguKebalSampai = {}
	end

	function sesi.mulaiPertemuanBeguBab12()
		if sesi.beguAulaBab12Terpicu or sesi.beguAulaBab12Nonaktif or sesi.ruangPengawasTerbuka or sesi.denahDibaca then
			return
		end
		local templateBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
		if not templateBegu then return end
		sesi.beguAulaBab12Terpicu = true

		local base = lantaiAula.Position
		local floorY = base.Y + 2.1 -- Permukaan lantai trotoar aula (-20.2)

		templateBegu.PrimaryPart = nil
		local bg = templateBegu:Clone()
		bg.Name = "BeguGanjangAula"
		bg.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local rootPartBg = bg:FindFirstChild("RootPart")
		if rootPartBg and rootPartBg:IsA("BasePart") then
			bg.PrimaryPart = rootPartBg
		else
			bg.PrimaryPart = nil
		end

		-- Ukur tinggi & telapak kaki secara presisi (mendukung model R15 realistis PBR baru maupun rig lama!)
		local isRealistis = (bg:GetAttribute("IsR15Realistis") == true)
		local tubuhMesh = bg:FindFirstChild("BeguGanjang_Tubuh")
		local targetHeight = 13.0
		if isRealistis then
			local _, sz0 = bg:GetBoundingBox()
			if sz0.Y > 0.1 then
				bg:ScaleTo(bg:GetScale() * (targetHeight / sz0.Y))
			end
		elseif tubuhMesh and tubuhMesh:IsA("BasePart") and tubuhMesh.Size.Y > 0.1 then
			bg:ScaleTo(bg:GetScale() * (targetHeight / tubuhMesh.Size.Y))
		end

		local minFootY
		if (not isRealistis) and tubuhMesh and tubuhMesh:IsA("BasePart") then
			minFootY = tubuhMesh.Position.Y - tubuhMesh.Size.Y * 0.5
		else
			local cf1, sz1 = bg:GetBoundingBox()
			minFootY = cf1.Position.Y - sz1.Y * 0.5
		end
		local bottomOffset = minFootY - bg:GetPivot().Position.Y
		local pivotY = floorY - bottomOffset - 0.06 -- Kaki telanjang menapak mantap di permukaan lantai aula!

		for _, d in ipairs(bg:GetDescendants()) do
			if d:IsA("BasePart") then
				local isRoot = (d.Name == "RootPart" or d.Name == "RootPivot" or d.Name == "HumanoidRootPart")
				local isHiddenHead = (d.Name == "Head" and d:FindFirstChild("KepalaRealistisBegu") ~= nil)
				local isHiddenHand = ((d.Name == "LeftHand" or d.Name == "RightHand") and d:FindFirstChild("TanganRealistisBegu") ~= nil)
				local isMata = (d.Name == "BeguGanjang_Mata")
				d.Transparency = (isRoot or isHiddenHead or isHiddenHand) and 1 or 0
				-- PENTING: Hanya RootPart yang Anchored! Seluruh MeshPart anak wajib Anchored = false agar Motor6D Active & animasi berjalan mulus!
				d.Anchored = isRoot
				d.Massless = not isRoot
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = isRealistis and (not isRoot) and (not isHiddenHead) and (not isHiddenHand)
				if not isRealistis then
					if isMata then
						d.Material = Enum.Material.Neon
						d.Color = Color3.fromRGB(255, 20, 16)
					elseif d.Name == "BeguGanjang_Tubuh" then
						if d:IsA("MeshPart") then
							d.TextureID = ""
							local oldSA = d:FindFirstChildOfClass("SurfaceAppearance")
							if oldSA then oldSA:Destroy() end
						end
						d.Material = Enum.Material.Slate
						d.MaterialVariant = "KulitBeguGanjangHoror"
						d.Reflectance = 0
						d.Color = Color3.fromRGB(14, 13, 15)
					elseif d.Name == "BeguGanjang_Rambut" then
						d.Material = Enum.Material.Fabric
						d.Reflectance = 0
						d.Color = Color3.fromRGB(6, 6, 8)
					end
				end
			end
		end

		local hlBeguList = {}
		local function pasangHighlightBegu(target, warna, transFill)
			if not target then return end
			local hl = Instance.new("Highlight")
			hl.Name = "AuraShadowHighlight"
			hl.Adornee = target
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.FillColor = warna
			hl.FillTransparency = transFill
			hl.OutlineColor = Color3.fromRGB(185, 16, 16)
			hl.OutlineTransparency = 1
			hl.Enabled = true
			hl.Parent = target
			table.insert(hlBeguList, hl)
		end
		if isRealistis then
			-- Model R15 realistis memakai PBR matte asli (jangan ditutup Fill hitam!). Hanya garis rim merah tipis saat chase.
			pasangHighlightBegu(bg, Color3.fromRGB(20, 4, 4), 1.0)
		else
			pasangHighlightBegu(bg:FindFirstChild("BeguGanjang_Tubuh"), Color3.fromRGB(2, 2, 4), 0.28)
			pasangHighlightBegu(bg:FindFirstChild("BeguGanjang_Rambut"), Color3.fromRGB(2, 2, 4), 0.28)
		end

		local mataPart = bg:FindFirstChild("BeguGanjang_Mata")
		local plMataRef = nil
		if mataPart and mataPart:IsA("BasePart") then
			local hlMata = Instance.new("Highlight")
			hlMata.Name = "AuraMataMerah"
			hlMata.Adornee = mataPart
			hlMata.DepthMode = Enum.HighlightDepthMode.Occluded
			hlMata.FillColor = Color3.fromRGB(255, 32, 28)
			hlMata.FillTransparency = 0
			hlMata.OutlineTransparency = 1
			hlMata.Parent = mataPart

			local plMata = Instance.new("PointLight")
			plMata.Name = "PendarMataBeguGanjang"
			plMata.Color = Color3.fromRGB(255, 28, 24)
			plMata.Brightness = 2.0
			plMata.Range = 4.2
			plMata.Shadows = false
			plMata.Parent = mataPart
			plMataRef = plMata
		end

		local auraHolder = Instance.new("Part")
		auraHolder.Name = "AuraBayanganHolder"
		auraHolder.Size = Vector3.new(0.4, 0.4, 0.4)
		auraHolder.Transparency = 1
		auraHolder.Anchored = true
		auraHolder.CanCollide = false
		auraHolder.CanQuery = false
		auraHolder.CanTouch = false
		auraHolder.Parent = bg

		local plRim = Instance.new("PointLight")
		plRim.Name = "CahayaSiluetBegu"
		plRim.Color = Color3.fromRGB(120, 138, 168)
		plRim.Brightness = isRealistis and 0.14 or 0.28
		plRim.Range = isRealistis and 10 or 13
		plRim.Shadows = false
		plRim.Parent = auraHolder

		local plMerahKejar = Instance.new("PointLight")
		plMerahKejar.Name = "CahayaMerahKejarBegu"
		plMerahKejar.Color = Color3.fromRGB(255, 20, 16)
		plMerahKejar.Brightness = 0
		plMerahKejar.Range = 36
		plMerahKejar.Shadows = false
		plMerahKejar.Parent = auraHolder

		local startPos = Vector3.new(base.X + 16.0, pivotY, base.Z + 5.5)
		local firstGoal = Vector3.new(base.X - 24.5, pivotY, base.Z + 5.5)
		bg:PivotTo(CFrame.lookAt(startPos, firstGoal))
		auraHolder.CFrame = CFrame.new(startPos.X, floorY + 8.2, startPos.Z)

		bg:SetAttribute("BeguMode", "reveal")
		bg:SetAttribute("BeguSpeed", KECEPATAN_PATROLI_BEGU)
		bg:SetAttribute("BeguChaseSpeed", KECEPATAN_KEJAR_BEGU)
		bg:SetAttribute("BeguActive", true)
		bg.Parent = aula
		beguAulaMdl = bg

		-- Kirim sinyal sorotan 1.75 detik ke seluruh pemain sesi (sekali per sesi)
		local DURASI_SOROTAN = 1.75
		local JEDA_AMAN_LEMARI = 2.0
		local tMulai = os.clock()
		local waktuSelesaiSorotan = tMulai + DURASI_SOROTAN
		local waktuMulaiDeteksi = waktuSelesaiSorotan + JEDA_AMAN_LEMARI

		for _, p in ipairs(daftarAktif()) do
			remoteCerita:FireClient(p, "tahap1_begu_sorotan_awal", {
				begu = bg,
				durasi = DURASI_SOROTAN,
			})
		end

		-- Jaringan 16 titik patroli ACAK (melintasi seluruh aula, menembus saluran air tengah tanpa arus & melewati genangan tanpa kepleset!)
		local waypoints = {
			Vector3.new(base.X - 24.5, pivotY, base.Z + 5.5),   -- 1: barat jembatan tengah
			Vector3.new(base.X - 24.5, pivotY, base.Z + 37.5),  -- 2: lorong selatan-barat (depan lemari masuk)
			Vector3.new(base.X - 8.5,  pivotY, base.Z + 36.0),  -- 3: dekat pintu masuk barat
			Vector3.new(base.X + 8.5,  pivotY, base.Z + 34.0),  -- 4: dekat pintu masuk timur
			Vector3.new(base.X + 24.5, pivotY, base.Z + 37.5),  -- 5: lorong selatan-timur
			Vector3.new(base.X + 24.5, pivotY, base.Z + 5.5),   -- 6: lorong timur tengah
			Vector3.new(base.X + 24.5, pivotY, base.Z - 16.5),  -- 7: lorong timur-utara
			Vector3.new(base.X - 24.5, pivotY, base.Z - 16.5),  -- 8: lorong barat-utara
			Vector3.new(base.X + 0.0,  pivotY, base.Z + 18.0),  -- 9: MELINTASI AIR kanal selatan (kebal arus!)
			Vector3.new(base.X + 0.0,  pivotY, base.Z - 5.0),   -- 10: MELINTASI AIR kanal utara (kebal arus!)
			Vector3.new(base.X - 46.0, pivotY, base.Z + 14.0),  -- 11: sisi barat dekat laci aula
			Vector3.new(base.X - 68.0, pivotY, base.Z + 14.0),  -- 12: melewati genangan KolamJatuhAula_1 (kebal kepleset!)
			Vector3.new(base.X + 46.0, pivotY, base.Z - 14.0),  -- 13: sisi timur dekat laci aula
			Vector3.new(base.X + 68.0, pivotY, base.Z - 14.0),  -- 14: melewati genangan KolamJatuhAula_2 (kebal kepleset!)
			Vector3.new(base.X - 45.0, pivotY, base.Z - 26.0),  -- 15: sudut barat-utara
			Vector3.new(base.X + 45.0, pivotY, base.Z + 22.0),  -- 16: sudut timur-selatan
		}
		local jembatanDZ = { 29.5, 5.5, -16.5, -31.5 }
		local pilarOffsets = {
			{ -34, 31 }, { -15, 31 }, { 15, 31 }, { 34, 31 },
			{ -34, 11 }, { -15, 11 }, { 15, 11 }, { 34, 11 },
			{ -34, -9 }, { -15, -9 }, { 15, -9 }, { 34, -9 },
		}

		local curPos = startPos
		local curLook = (firstGoal - startPos).Unit
		local wpIdx = 1
		local mode = "reveal"
		local targetKejar = nil
		local posisiTerakhirTerlihat = nil
		local lihatTimer = {}
		local hilangPandangSejak = 0
		local waktuTerakhirTargetSprint = 0
		local lastDetectCheck = 0
		local jedaSerangSampai = 0
		local jedaPatroliSampai = 0
		local stuckChaseDur = 0
		local hindarDir = nil
		local hindarSampai = 0
		local anchorPos = startPos
		local anchorTime = os.clock()
		local periksaSembunyi = nil -- { pos = Vector3, lookDir = Vector3, waitUntil = number, sampai = boolean, deadline = number, targetPemain = Player }
		local lastSembunyiDiperiksaAt = 0
		local rngPatroli = Random.new()

		local function pilihWaypointAcak(excludeIdx, hindariPos, minJarakHindari)
			local kandidat = {}
			local kandidatFallback = {}
			for idx, wp in ipairs(waypoints) do
				if idx ~= excludeIdx then
					local d = Vector3.new(wp.X - curPos.X, 0, wp.Z - curPos.Z).Magnitude
					if d >= 18 then
						table.insert(kandidatFallback, idx)
						local lolosHindari = true
						if typeof(hindariPos) == "Vector3" and (minJarakHindari or 0) > 0 then
							local dH = Vector3.new(wp.X - hindariPos.X, 0, wp.Z - hindariPos.Z).Magnitude
							if dH < minJarakHindari then
								lolosHindari = false
							end
						end
						if lolosHindari then
							table.insert(kandidat, idx)
						end
					end
				end
			end
			if #kandidat == 0 then
				kandidat = kandidatFallback
			end
			if #kandidat == 0 then
				return rngPatroli:NextInteger(1, #waypoints)
			end
			return kandidat[rngPatroli:NextInteger(1, #kandidat)]
		end

		local function hitungTinggiLantaiBegu(x, z)
			-- Jika melintasi air saluran tengah (di luar 4 jembatan), turunkan kaki mulus ke air dangkal tanpa kena arus!
			if math.abs(x - base.X) < 5.0 then
				local diJembatan = false
				for _, dz in ipairs(jembatanDZ) do
					if math.abs(z - (base.Z + dz)) <= 3.8 then
						diJembatan = true
						break
					end
				end
				if not diJembatan then
					return pivotY - 0.85
				end
			end
			return pivotY
		end

		local function pilihTitikSpawnJauhDariSemuaPemain(posisiEkstra)
			local posisiPemain = {}
			if typeof(posisiEkstra) == "Vector3" then
				table.insert(posisiPemain, posisiEkstra)
			end
			for _, pl in ipairs(daftarAktif()) do
				local pHrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if pHrp then
					table.insert(posisiPemain, pHrp.Position)
				end
			end

			local skor = {}
			for idx, wp in ipairs(waypoints) do
				local minD = 1e9
				for _, pPos in ipairs(posisiPemain) do
					local d = Vector3.new(wp.X - pPos.X, 0, wp.Z - pPos.Z).Magnitude
					if d < minD then minD = d end
				end
				table.insert(skor, { idx = idx, wp = wp, minD = minD })
			end
			table.sort(skor, function(a, b) return a.minD > b.minD end)

			-- Utamakan titik yang sangat jauh (>= 68 stud) dari seluruh pemain/spawn agar tidak spawn-camp; fallback >= 48 stud lalu 3 titik terjauh
			local kandidat = {}
			for _, item in ipairs(skor) do
				if item.minD >= 68 then
					table.insert(kandidat, item)
				end
			end
			if #kandidat < 2 then
				kandidat = {}
				for _, item in ipairs(skor) do
					if item.minD >= 48 then
						table.insert(kandidat, item)
					end
				end
			end
			if #kandidat < 2 then
				kandidat = {}
				for i = 1, math.min(3, #skor) do
					table.insert(kandidat, skor[i])
				end
			end
			local terpilih = kandidat[rngPatroli:NextInteger(1, #kandidat)]
			local spawnY = hitungTinggiLantaiBegu(terpilih.wp.X, terpilih.wp.Z)
			return terpilih.idx, Vector3.new(terpilih.wp.X, spawnY, terpilih.wp.Z)
		end

		local function adalahDiDalamAula(pos)
			return pos.X >= (base.X - 80.5) and pos.X <= (base.X + 80.5)
				and pos.Z >= (base.Z - 46.0) and pos.Z <= (base.Z + 46.5)
				and pos.Y < (base.Y + 16.5)
		end

		local function buatRaycastParamsBegu()
			local excludeList = { bg }
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl.Character then table.insert(excludeList, pl.Character) end
			end
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.RespectCanCollide = true
			rp.FilterDescendantsInstances = excludeList
			return rp
		end

		local function cekGarisPandang(p, abaikanSudut)
			if not p or p.Parent ~= Players or sesi.pemainSembunyi[p] or sesi.pemainMatiKejar[p] or p:GetAttribute("AdminTakTerlihat") == true then return false, 999 end
			if os.clock() < (sesi.beguKebalSampai[p] or 0) then return false, 999 end
			local kar = p.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or hum.Health <= 0 or not hrp then return false, 999 end
			if not adalahDiDalamAula(hrp.Position) then return false, 999 end

			local diffXZ = Vector3.new(hrp.Position.X - curPos.X, 0, hrp.Position.Z - curPos.Z)
			local dist = diffXZ.Magnitude
			local maxDist = abaikanSudut and 52 or 48
			if dist > maxDist then return false, dist end
			if not abaikanSudut then
				local dot = (dist > 0.05) and curLook:Dot(diffXZ.Unit) or 1
				-- Di belakang punggung penuh (dot < -0.25) tetap titik buta
				if dot < -0.25 then
					return false, dist
				end
				-- Dekat (<= 15 stud) di depan/samping langsung sadar; lebih jauh memakai kerucut pandang lebar (~157 derajat)
				if dist > 15.0 and dot < 0.20 then
					return false, dist
				end
			end

			-- Setan setinggi 13 stud mengecek pandangan mata ke kepala/dada atas; terhalang hanya jika TEMBOK/TIANG solid menutup keduanya!
			local rp = buatRaycastParamsBegu()
			local originMata = Vector3.new(curPos.X, floorY + 8.4, curPos.Z)
			local targetKepala = hrp.Position + Vector3.new(0, 1.65, 0)
			if workspace:Raycast(originMata, targetKepala - originMata, rp) == nil then
				return true, dist
			end
			local originDada = Vector3.new(curPos.X, floorY + 5.0, curPos.Z)
			local targetDada = hrp.Position + Vector3.new(0, 0.95, 0)
			if workspace:Raycast(originDada, targetDada - originDada, rp) == nil then
				return true, dist
			end
			return false, dist
		end

		local function pilihWaypointTerdekat()
			local bestI, bestD = 1, 1e9
			for idx, wp in ipairs(waypoints) do
				local d = (Vector3.new(wp.X - curPos.X, 0, wp.Z - curPos.Z)).Magnitude
				if d < bestD then bestD = d; bestI = idx end
			end
			return bestI
		end

		local function ubahModeBegu(modeBaru, spdBaru)
			if mode == modeBaru then return end
			mode = modeBaru
			if modeBaru ~= "chase" then
				waktuTerakhirTargetSprint = 0
			end
			bg:SetAttribute("BeguMode", modeBaru)
			bg:SetAttribute("BeguSpeed", spdBaru)
			if plMerahKejar and plMerahKejar.Parent then
				plMerahKejar.Brightness = (modeBaru == "chase") and 3.8 or 0
				plMerahKejar.Range = (modeBaru == "chase") and 42 or 20
			end
			if plRim and plRim.Parent then
				plRim.Color = (modeBaru == "chase") and Color3.fromRGB(255, 32, 24) or Color3.fromRGB(120, 138, 168)
				plRim.Brightness = (modeBaru == "chase") and 1.85 or 0.28
			end
			if plMataRef and plMataRef.Parent then
				plMataRef.Brightness = (modeBaru == "chase") and 3.8 or 2.0
				plMataRef.Range = (modeBaru == "chase") and 7.5 or 4.2
			end
			for _, hl in ipairs(hlBeguList) do
				if hl and hl.Parent then
					hl.OutlineTransparency = 1
				end
			end
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "tahap1_begu_status", { mode = modeBaru })
			end
		end

		connBeguAula = RunService.Heartbeat:Connect(function(dt)
			if not (klon and klon.Parent and bg and bg.Parent) or sesi.ruangPengawasTerbuka or sesi.beguAulaBab12Nonaktif then
				matikanBeguAula()
				aturPromptSembunyiAula(false)
				-- Bangkitkan kembali rekan yang sempat mati/menonton di Ruang Pengawas!
				local mejaRP2 = rPengawas and rPengawas:FindFirstChild("MejaPengawas")
				local cfReviveRP = mejaRP2 and CFrame.new(mejaRP2.Position + Vector3.new(0, 2.8, 4.5)) or nil
				bangkitkanSemuaPenonton(cfReviveRP, "Ruang Pengawas terbuka! Rekan yang tumbang kembali bergabung.")
				return
			end
			local now = os.clock()
			dt = math.min(dt, 0.1)

			if mode == "reveal" and now >= waktuSelesaiSorotan then
				ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
			end

			-- Helper menuju tempat persembunyian lalu berdiri 3 detik di depan lemari tersebut
			local function mulaiCekPersembunyian(pemainSemb, infoSemb)
				if not (infoSemb and infoSemb.keluarCF) then return false end
				local off = infoSemb.lookOffset or infoSemb.keluarCF.LookVector
				local flatOff = Vector3.new(off.X, 0, off.Z)
				if flatOff.Magnitude > 0.05 then flatOff = flatOff.Unit else flatOff = Vector3.new(0, 0, 1) end
				local pKeluar = infoSemb.keluarCF.Position + flatOff * 0.35
				local posBerdiri = Vector3.new(pKeluar.X, hitungTinggiLantaiBegu(pKeluar.X, pKeluar.Z), pKeluar.Z)
				periksaSembunyi = {
					pos = posBerdiri,
					lookDir = -flatOff,
					waitUntil = 0,
					sampai = false,
					deadline = now + 7.5,
					targetPemain = pemainSemb,
				}
				targetKejar = nil
				posisiTerakhirTerlihat = nil
				hilangPandangSejak = 0
				bg:SetAttribute("BeguStandSembunyiUntil", 0)
				ubahModeBegu("investigate", KECEPATAN_KEJAR_BEGU)
				for _, p in ipairs(daftarAktif()) do
					remoteCerita:FireClient(p, "tahap1_begu_status", { mode = "chase" })
				end
				return true
			end

			-- 1. Deteksi pemain yang terlihat di luar lemari (berlaku saat patrol DAN saat sedang mengecek persembunyian!)
			if (mode == "patrol" or mode == "investigate") and now >= waktuMulaiDeteksi and (now - lastDetectCheck) >= 0.08 then
				local stepDt = math.min(0.25, now - lastDetectCheck)
				lastDetectCheck = now
				local bestTarget, bestDist = nil, 1e9
				for _, p in ipairs(daftarAktif()) do
					local terlihat, dist = cekGarisPandang(p, false)
					if terlihat then
						-- Jika jarak <= 16 stud atau terlihat jelas, langsung kunci & kejar responsif!
						if dist <= 16.0 then
							lihatTimer[p] = 0.25
						else
							lihatTimer[p] = (lihatTimer[p] or 0) + stepDt
						end
						if lihatTimer[p] >= 0.08 and dist < bestDist then
							bestTarget = p
							bestDist = dist
						end
					else
						lihatTimer[p] = 0
					end
				end
				if bestTarget then
					periksaSembunyi = nil
					targetKejar = bestTarget
					local bHrp = bestTarget.Character and bestTarget.Character:FindFirstChild("HumanoidRootPart")
					posisiTerakhirTerlihat = bHrp and Vector3.new(bHrp.Position.X, pivotY, bHrp.Position.Z) or nil
					hilangPandangSejak = 0
					bg:SetAttribute("BeguStandSembunyiUntil", 0)
					ubahModeBegu("chase", KECEPATAN_KEJAR_BEGU)
				elseif mode == "patrol" and sesi.terakhirSembunyiAula and sesi.terakhirSembunyiAula.waktu > lastSembunyiDiperiksaAt and (now - sesi.terakhirSembunyiAula.waktu) <= 0.6 then
					local catatanS = sesi.terakhirSembunyiAula
					local pSemb = catatanS.pemain
					local infoS = pSemb and sesi.pemainSembunyi[pSemb]
					if infoS then
						local dSemb = Vector3.new(catatanS.posKeluar.X - curPos.X, 0, catatanS.posKeluar.Z - curPos.Z)
						local distS = dSemb.Magnitude
						local dotS = (distS > 0.05) and curLook:Dot(dSemb.Unit) or 1
						if distS <= 46 and (distS <= 16 or dotS >= 0.05) then
							local rpS = buatRaycastParamsBegu()
							local oriS = Vector3.new(curPos.X, floorY + 8.4, curPos.Z)
							local tgtS = catatanS.posKeluar + Vector3.new(0, 2.0, 0)
							if workspace:Raycast(oriS, tgtS - oriS, rpS) == nil then
								lastSembunyiDiperiksaAt = catatanS.waktu
								mulaiCekPersembunyian(pSemb, infoS)
							end
						end
					end
				end
			end

			-- 2. Tentukan tujuan gerak & kecepatan
			local moveGoal = waypoints[wpIdx]
			local speed = KECEPATAN_PATROLI_BEGU

			if mode == "chase" then
				speed = KECEPATAN_KEJAR_BEGU
				local tKar = targetKejar and targetKejar.Parent == Players and targetKejar.Character
				local tHrp = tKar and tKar:FindFirstChild("HumanoidRootPart")
				local tSembInfo = targetKejar and sesi.pemainSembunyi[targetKejar] or nil
				if tSembInfo then
					-- Pemain baru saja bersembunyi! Setan mendatangi tempat persembunyiannya lalu berdiri 3 detik di situ
					if not mulaiCekPersembunyian(targetKejar, tSembInfo) then
						targetKejar = nil
						posisiTerakhirTerlihat = nil
						wpIdx = pilihWaypointTerdekat()
						ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
					else
						moveGoal = periksaSembunyi.pos
					end
				else
					local tAman = (not targetKejar) or (targetKejar:GetAttribute("AdminTakTerlihat") == true) or (not tHrp) or (not adalahDiDalamAula(tHrp.Position))
					if tAman then
						targetKejar = nil
						posisiTerakhirTerlihat = nil
						wpIdx = pilihWaypointTerdekat()
						ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
					else
						local terlihat, dist = cekGarisPandang(targetKejar, true)
						if terlihat then
							hilangPandangSejak = 0
							-- Perbarui posisi target HANYA saat benar-benar terlihat (bukan tembus tembok!)
							posisiTerakhirTerlihat = Vector3.new(tHrp.Position.X, pivotY, tHrp.Position.Z)
							-- Saat pemain terlihat sedang sprint/lari, Begu ikut mempercepat ke 15.8 stud/detik!
							local tHum = tKar and tKar:FindFirstChildOfClass("Humanoid")
							local velTarget = tHrp.AssemblyLinearVelocity
							local spdTargetHoriz = Vector3.new(velTarget.X, 0, velTarget.Z).Magnitude
							local targetSedangSprint = (spdTargetHoriz >= 13.0) or (tHum ~= nil and tHum.WalkSpeed >= 14.5 and spdTargetHoriz >= 7.5)
							if targetSedangSprint then
								waktuTerakhirTargetSprint = now
							end
							if (now - waktuTerakhirTargetSprint) <= 0.65 then
								speed = KECEPATAN_KEJAR_BEGU_SPRINT
							end
						else
							if hilangPandangSejak == 0 then hilangPandangSejak = now end
						end
						if math.abs((bg:GetAttribute("BeguSpeed") or 0) - speed) > 0.05 then
							bg:SetAttribute("BeguSpeed", speed)
						end

						local jarakKeTitikTerakhir = posisiTerakhirTerlihat and Vector3.new(posisiTerakhirTerlihat.X - curPos.X, 0, posisiTerakhirTerlihat.Z - curPos.Z).Magnitude or 0
						local sampaiTitikTerakhirTanpaLihat = (not terlihat) and (jarakKeTitikTerakhir <= 3.0)

						-- Berhenti mengejar jika: pemain menjauh (>50 stud), kehilangan pandang >= 2.2 detik di balik tembok/tiang, atau sampai di posisi terakhir terlihat tapi pemain sudah hilang!
						if dist > 50 or sampaiTitikTerakhirTanpaLihat or (hilangPandangSejak > 0 and (now - hilangPandangSejak) >= 2.2) then
							targetKejar = nil
							posisiTerakhirTerlihat = nil
							wpIdx = pilihWaypointTerdekat()
							ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
						elseif terlihat and dist <= 4.8 and not sesi.pemainSembunyi[targetKejar] and not sesi.pemainMatiKejar[targetKejar] and now >= (sesi.beguKebalSampai[targetKejar] or 0) then
							-- Tertangkap Begu Ganjang -> Langsung mati & menonton teman yang masih hidup (atau ulang jika semua tertangkap)!
							local korban = targetKejar
							bg:SetAttribute("BeguAttackAt", now)
							jedaSerangSampai = now + 0.75
							local kembaliCF = CFrame.lookAt(
								Vector3.new(base.X - 7.0, floorY + 3.4, base.Z + 43.5),
								Vector3.new(base.X, floorY + 3.4, base.Z - 6.0)
							)
							tanganiPemainTertangkap(korban, kembaliCF, function()
								local sIdx, sPos = pilihTitikSpawnJauhDariSemuaPemain(kembaliCF.Position)
								curPos = sPos
								wpIdx = pilihWaypointAcak(sIdx, kembaliCF.Position, 52)
								jedaPatroliSampai = os.clock() + 1.8
								stuckChaseDur = 0
								table.clear(lihatTimer)
								targetKejar = nil
								posisiTerakhirTerlihat = nil
								periksaSembunyi = nil
								ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
							end)
							-- Jika masih ada teman hidup, Begu langsung lanjut berburu mencari teman lain!
							table.clear(lihatTimer)
							targetKejar = nil
							posisiTerakhirTerlihat = nil
							periksaSembunyi = nil
							wpIdx = pilihWaypointTerdekat()
							ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
						else
							-- Kejar langsung ke posisi terakhir terlihat (bisa memotong lurus menyeberangi air & genangan tanpa kena arus/kepleset!)
							moveGoal = posisiTerakhirTerlihat or Vector3.new(tHrp.Position.X, pivotY, tHrp.Position.Z)
						end
					end
				end
			end

			if mode == "investigate" and periksaSembunyi then
				moveGoal = periksaSembunyi.pos
				local distSemb = Vector3.new(periksaSembunyi.pos.X - curPos.X, 0, periksaSembunyi.pos.Z - curPos.Z).Magnitude
				if (not periksaSembunyi.sampai) and (distSemb <= 2.4 or now >= periksaSembunyi.deadline) then
					periksaSembunyi.sampai = true
					periksaSembunyi.waitUntil = now + WAKTU_BERDIRI_PERSEMBUNYIAN
					bg:SetAttribute("BeguSpeed", 0)
					bg:SetAttribute("BeguStandSembunyiUntil", periksaSembunyi.waitUntil)
					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "tahap1_begu_status", { mode = "patrol" })
					end
				end
				if periksaSembunyi.sampai then
					speed = 0
					bg:SetAttribute("BeguSpeed", 0)
					curLook = curLook:Lerp(periksaSembunyi.lookDir, math.min(1, dt * 12))
					if curLook.Magnitude > 0.01 then curLook = curLook.Unit end
					if now >= periksaSembunyi.waitUntil then
						periksaSembunyi = nil
						bg:SetAttribute("BeguStandSembunyiUntil", 0)
						wpIdx = pilihWaypointAcak(pilihWaypointTerdekat())
						ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
					end
				else
					speed = KECEPATAN_KEJAR_BEGU
					if math.abs((bg:GetAttribute("BeguSpeed") or 0) - speed) > 0.05 then
						bg:SetAttribute("BeguSpeed", speed)
					end
				end
			elseif mode ~= "chase" and mode ~= "investigate" then
				speed = KECEPATAN_PATROLI_BEGU
				moveGoal = waypoints[wpIdx]
				local dWp = Vector3.new(moveGoal.X - curPos.X, 0, moveGoal.Z - curPos.Z).Magnitude
				if dWp <= 2.4 then
					wpIdx = pilihWaypointAcak(wpIdx)
					moveGoal = waypoints[wpIdx]
					-- 15% peluang berhenti sebentar (0.25-0.45s) agar patroli tetap lincah dan terus bergerak
					if mode == "patrol" and rngPatroli:NextNumber() < 0.15 then
						jedaPatroliSampai = now + rngPatroli:NextNumber(0.25, 0.45)
					end
				end
				if mode == "patrol" and now < jedaPatroliSampai then
					speed = 0
					bg:SetAttribute("BeguSpeed", 0)
				elseif mode == "patrol" and (bg:GetAttribute("BeguSpeed") or 0) < 0.5 then
					bg:SetAttribute("BeguSpeed", KECEPATAN_PATROLI_BEGU)
				end
			end

			-- 3. Gerakkan posisi & arah hadap secara halus (hindari pilar & tembok solid, bebas melintasi air & genangan!)
			if now < jedaSerangSampai then
				speed = 0
			end
			local toGoal = Vector3.new(moveGoal.X - curPos.X, 0, moveGoal.Z - curPos.Z)
			if toGoal.Magnitude > 0.1 and speed > 0.05 then
				local moveDir = toGoal.Unit
				-- Hindari pilar TiangKumuh agar tidak pernah menembus tiang
				for _, po in ipairs(pilarOffsets) do
					local px, pz = base.X + po[1], base.Z + po[2]
					local away = Vector3.new(curPos.X - px, 0, curPos.Z - pz)
					local dP = away.Magnitude
					if dP > 0.01 and dP < 3.6 then
						moveDir = (moveDir + away.Unit * ((3.6 - dP) * 0.9)).Unit
					end
				end
				local stepDist = math.min(speed * dt, toGoal.Magnitude)
				local rpMove = buatRaycastParamsBegu()
				local function cekJalanTerhalang(dir, jarakCek)
					local side = Vector3.new(-dir.Z, 0, dir.X)
					for _, yOff in ipairs({ 3.2, 5.2 }) do
						for _, sOff in ipairs({ 0, 1.15, -1.15 }) do
							local orig = Vector3.new(curPos.X + side.X * sOff, floorY + yOff, curPos.Z + side.Z * sOff)
							local h = workspace:Raycast(orig, dir * jarakCek, rpMove)
							if h then return h end
						end
					end
					return nil
				end
				local function cariArahTerbuka(prefDir)
					local terbaikDir = nil
					local terbaikSkor = -1e9
					for k = 0, 7 do
						local ang = k * (math.pi * 0.25)
						local cand = Vector3.new(math.cos(ang), 0, math.sin(ang))
						if not cekJalanTerhalang(cand, stepDist + 3.2) then
							local skor = cand:Dot(prefDir)
							if skor > terbaikSkor then
								terbaikSkor = skor
								terbaikDir = cand
							end
						end
					end
					return terbaikDir
				end

				-- Gunakan arah menghindar yang sudah dikunci sementara agar tidak bolak-balik di sudut tembok L
				if hindarDir and now < hindarSampai then
					if not cekJalanTerhalang(hindarDir, stepDist + 1.8) then
						moveDir = hindarDir
					else
						hindarDir = nil
						hindarSampai = 0
					end
				end

				local wallHit = cekJalanTerhalang(moveDir, stepDist + 2.0)
				if wallHit then
					local nXZ = Vector3.new(wallHit.Normal.X, 0, wallHit.Normal.Z)
					local gerakDitemukan = false
					if nXZ.Magnitude > 0.05 then
						nXZ = nXZ.Unit
						local slideDir = moveDir - nXZ * moveDir:Dot(nXZ)
						if slideDir.Magnitude > 0.15 then
							local cand = slideDir.Unit
							if not cekJalanTerhalang(cand, stepDist + 2.0) then
								moveDir = cand
								hindarDir = cand
								hindarSampai = now + 0.55
								gerakDitemukan = true
							end
						end
					end
					if not gerakDitemukan then
						local candOpen = cariArahTerbuka(toGoal.Unit)
						if candOpen then
							moveDir = candOpen
							hindarDir = candOpen
							hindarSampai = now + 0.75
							gerakDitemukan = true
						end
					end
					if not gerakDitemukan then
						stepDist = 0
					end
				end

				local nextX = math.clamp(curPos.X + moveDir.X * stepDist, base.X - 79.0, base.X + 79.0)
				local nextZ = math.clamp(curPos.Z + moveDir.Z * stepDist, base.Z - 45.0, base.Z + 44.5)

				-- Deteksi macet berbasis perpindahan bersih selama 1.2 detik (anti-osilasi di belakang puing/tembok L)
				if now >= jedaSerangSampai then
					if (now - anchorTime) >= 1.2 then
						local netMove = Vector3.new(nextX - anchorPos.X, 0, nextZ - anchorPos.Z).Magnitude
						anchorPos = Vector3.new(nextX, curPos.Y, nextZ)
						anchorTime = now
						if netMove < 3.2 then
							hindarDir = nil
							hindarSampai = 0
							stuckChaseDur = 0
							if mode == "chase" then
								targetKejar = nil
								posisiTerakhirTerlihat = nil
								hilangPandangSejak = 0
								wpIdx = pilihWaypointAcak(wpIdx)
								ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
							elseif mode == "investigate" then
								periksaSembunyi = nil
								bg:SetAttribute("BeguStandSembunyiUntil", 0)
								wpIdx = pilihWaypointAcak(wpIdx)
								ubahModeBegu("patrol", KECEPATAN_PATROLI_BEGU)
							else
								wpIdx = pilihWaypointAcak(wpIdx)
							end
							if netMove < 1.2 then
								-- Jika benar-benar terjepit di dalam/sudut puing, geser keluar ke ruang terbuka terdekat
								local openEsc = cariArahTerbuka(-curLook)
								if openEsc then
									nextX = math.clamp(curPos.X + openEsc.X * 4.5, base.X - 79.0, base.X + 79.0)
									nextZ = math.clamp(curPos.Z + openEsc.Z * 4.5, base.Z - 45.0, base.Z + 44.5)
								else
									local wpFallback = waypoints[wpIdx]
									nextX, nextZ = wpFallback.X, wpFallback.Z
								end
								anchorPos = Vector3.new(nextX, curPos.Y, nextZ)
							end
						end
					end
				else
					anchorPos = Vector3.new(nextX, curPos.Y, nextZ)
					anchorTime = now
				end
				local targetY = hitungTinggiLantaiBegu(nextX, nextZ)
				local nextY = curPos.Y + (targetY - curPos.Y) * math.min(1, dt * 8)
				curPos = Vector3.new(nextX, nextY, nextZ)
				curLook = curLook:Lerp(moveDir, math.min(1, dt * ((mode == "chase" or mode == "investigate") and 16 or 11)))
				if curLook.Magnitude > 0.01 then curLook = curLook.Unit end
			else
				stuckChaseDur = 0
				anchorPos = curPos
				anchorTime = now
			end

			bg:PivotTo(CFrame.lookAt(curPos, curPos + curLook))
			auraHolder.CFrame = CFrame.new(curPos.X, floorY + 7.2, curPos.Z)
		end)
	end

	-- Deteksi saat rombongan tiba di mulut Aula Bawah Tanah dari terowongan 30m
	task.spawn(function()
		while klon and klon.Parent and not sesi.aulaTercapai do
			task.wait(0.35)
			if sesi.rakDigeser then
				for _, p in ipairs(daftarAktif()) do
					pantauPemain(p)
					local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if hrp and (hrp.Position.Z <= (lantaiAula.Position.Z + 49.0)) and hrp.Position.Y < -5 then
						aktifkanAulaAwal()
						break
					end
				end
			end
		end
	end)

	-- =====================================================================
	-- RUANG 1: GUDANG ALAT (Meja Laci 4 Sisi di Aula -> Buka Pintu Gudang -> Pengait di Laci Gudang)
	-- =====================================================================
	local rGudang = hermes:FindFirstChild("RuangGudangAlat")
	local rPompa = hermes:FindFirstChild("RuangPompa")
	local paritPompa = hermes:FindFirstChild("SaluranDangkalPompa")
	local kunciPompaMdl = paritPompa and paritPompa:FindFirstChild("KunciPompaModel")
	local animHook = paritPompa and paritPompa:FindFirstChild("AnimasiPengaitTarik")
	local prTarikKP = paritPompa and paritPompa:FindFirstChild("PromptTarikKunciPompa", true)
	if prTarikKP then
		prTarikKP.ObjectText = "Selokan Depan Ruang Pompa"
		prTarikKP.ActionText = "Ambil Kunci Pakai Pengait"
		prTarikKP.MaxActivationDistance = 9.5
		prTarikKP.RequiresLineOfSight = false
		prTarikKP.Enabled = false
	end

	local prInventaris = hermes:FindFirstChild("PromptBacaInventaris", true)
	local kunciGudangMdl = hermes:FindFirstChild("KunciGudangModel", true)
	local prKunciGudang = kunciGudangMdl and kunciGudangMdl:FindFirstChild("PromptAmbilKunciGudang", true)
	if prKunciGudang then prKunciGudang.Enabled = false end

	local prPintuGudang = rGudang and rGudang:FindFirstChild("PromptBukaPintu", true)
	if prPintuGudang then prPintuGudang.Enabled = false end
	if prInventaris then prInventaris.Enabled = false end

	local pengaitMdl = rGudang and rGudang:FindFirstChild("PengaitPerawatanModel", true)
	local prPengait = pengaitMdl and pengaitMdl:FindFirstChild("PromptAmbilPengait", true)
	if prPengait then prPengait.Enabled = false end

	local prPintuPompa = rPompa and rPompa:FindFirstChild("PromptBukaPintu", true)
	if prPintuPompa then prPintuPompa.Enabled = false end
	local rodaMdl = rPompa and rPompa:FindFirstChild("RodaKatupModel", true)
	local prRoda = rodaMdl and rodaMdl:FindFirstChild("PromptAmbilRodaKatup", true)
	local prCatPompa = rPompa and rPompa:FindFirstChild("PromptBacaCatatanPompa", true)
	if prRoda then prRoda.Enabled = false end
	if prCatPompa then prCatPompa.Enabled = false end

	aturPromptZonaLaci("Aula", sesi.aulaTercapai == true)
	aturPromptZonaLaci("Gudang", sesi.gudangAlatTerbuka == true)
	aturPromptZonaLaci("Pompa", sesi.ruangPompaTerbuka == true)

	local tokenLaciMap = {} -- [laciMdl] = { mdl, pr, key, nominal }
	sesi.tokenLaciDiambil = sesi.tokenLaciDiambil or {}

	-- Pasang interaksi buka-tutup laci & lemari pada seluruh zona (tetap bisa dibuka-tutup meski kunci sudah diambil!)
	for _, pr in ipairs(hermes:GetDescendants()) do
		if pr:IsA("ProximityPrompt") and pr.Name == "PromptBukaLaciSisi" then
			local laciMdl = pr.Parent and pr.Parent.Parent
			if laciMdl and laciMdl:IsA("Model") then
				local adalahLemari = (laciMdl:GetAttribute("TipeBuka") == "AyunPintu")
				pr.ObjectText = ""
				pr.ActionText = adalahLemari and "Buka Lemari" or "Buka Laci"
				pr.Triggered:Connect(function(pemain)
					if laciMdl:GetAttribute("_SedangAnimasi") or not sesi.aulaTercapai or not adalahAnggotaSesi(pemain) then return end
					local zona = tostring(laciMdl:GetAttribute("ZonaLaci") or "")
					local isi = tostring(laciMdl:GetAttribute("IsiItem") or "")

					-- Urutan misi: hanya kunci zona yang belum terbuka yang diblokir; jika sudah terbuka, bebas buka-tutup!
					if zona == "Gudang" and not sesi.gudangAlatTerbuka then return end
					if zona == "Pompa" and not sesi.ruangPompaTerbuka then return end

					local buka = not (laciMdl:GetAttribute("_SedangTerbuka") == true)
					laciMdl:SetAttribute("_SedangAnimasi", true)
					laciMdl:SetAttribute("_SedangTerbuka", buka)
					if adalahLemari then
						pr.ActionText = buka and "Tutup Lemari" or "Buka Lemari"
					else
						pr.ActionText = buka and "Tutup Laci" or "Buka Laci"
					end
					animasikanLaciAtauPintu(laciMdl, buka)
					local sfxLaciAtauLemari = adalahLemari and "buka_lemari" or "buka_laci"
					for _, p in ipairs(daftarAktif()) do
						remoteCerita:FireClient(p, "tahap1_sfx", sfxLaciAtauLemari)
					end

					local infoTok = tokenLaciMap[laciMdl]
					if infoTok then
						if buka then
							task.delay(0.36, function()
								if klon and klon.Parent and infoTok.pr and (laciMdl:GetAttribute("_SedangTerbuka") == true) then
									infoTok.pr.Enabled = true
								end
							end)
						elseif infoTok.pr then
							infoTok.pr.Enabled = false
						end
					end

					if isi == "KunciGudang" then
						if buka then
							sesi.lemariKunciGudangDibuka = true
							task.delay(0.36, function()
								if klon and klon.Parent and prKunciGudang and (laciMdl:GetAttribute("_SedangTerbuka") == true) and not sesi.gudangAlatTerbuka then
									prKunciGudang.ObjectText = "Kunci Gudang Alat"
									prKunciGudang.ActionText = "Ambil Kunci"
									prKunciGudang.ClickablePrompt = true
									prKunciGudang.Enabled = true
								end
							end)
							if not sesi.kunciGudangDiambil and kirimMonologSemua then
								kirimMonologSemua("Ada Kunci Gudang Alat di dalam laci! Tekan [E] atau klik untuk mengambilnya.")
							end
						elseif prKunciGudang then
							prKunciGudang.Enabled = false
						end
					elseif isi == "Pengait" then
						if buka then
							sesi.lemariPengaitDibuka = true
							task.delay(0.36, function()
								if klon and klon.Parent and prPengait and (laciMdl:GetAttribute("_SedangTerbuka") == true) and not sesi.kunciPompaDitarik then
									prPengait.ObjectText = "Besi Pengait"
									prPengait.ActionText = "Ambil Pengait"
									prPengait.ClickablePrompt = true
									prPengait.Enabled = true
								end
							end)
							if not sesi.pengaitDiambil and kirimMonologSemua then
								kirimMonologSemua("Itu besi pengaitnya! Tekan [E] atau klik untuk mengambilnya.")
							end
						elseif prPengait then
							prPengait.Enabled = false
						end
					elseif isi == "RodaKatup" then
						if buka then
							sesi.lemariRodaDibuka = true
							task.delay(0.36, function()
								if klon and klon.Parent and prRoda and (laciMdl:GetAttribute("_SedangTerbuka") == true) and not sesi.saluranArsipDikuras then
									prRoda.ObjectText = "Roda Katup"
									prRoda.ActionText = "Ambil Roda Katup"
									prRoda.ClickablePrompt = true
									prRoda.Enabled = true
								end
							end)
							if not sesi.rodaKatupDiambil and kirimMonologSemua then
								kirimMonologSemua("Ada roda katup di dalam laci! Tekan [E] atau klik untuk mengambilnya.")
							end
						elseif prRoda then
							prRoda.Enabled = false
						end
					end
				end)
			end
		end
	end

	local function hubungkanAmbilItem(itemMdl, prItem, fungsiAmbil)
		if not itemMdl then return end
		if prItem then
			prItem.ClickablePrompt = true
			prItem.RequiresLineOfSight = false
			prItem.Triggered:Connect(function(pemain)
				if not prItem.Enabled then return end
				fungsiAmbil(pemain)
			end)
		end
		for _, part in ipairs(itemMdl:GetDescendants()) do
			if part:IsA("BasePart") then
				local cd = part:FindFirstChildOfClass("ClickDetector") or Instance.new("ClickDetector", part)
				cd.MaxActivationDistance = 10
				cd.MouseClick:Connect(function(pemain)
					if prItem and not prItem.Enabled then return end
					fungsiAmbil(pemain)
				end)
			end
		end
	end

	-- Acak Token (50 atau 100 Token) pada sebagian laci kosong di Aula, Gudang, & Ruang Pompa (per pemain: hilang untuk pengambil, tetap ada untuk pemain lain!)
	do
		local kandidatLaci = {}
		for _, pr in ipairs(hermes:GetDescendants()) do
			if pr:IsA("ProximityPrompt") and pr.Name == "PromptBukaLaciSisi" then
				local laciMdl = pr.Parent and pr.Parent.Parent
				if laciMdl and laciMdl:IsA("Model")
					and tostring(laciMdl:GetAttribute("IsiItem") or "") == ""
					and laciMdl:GetAttribute("TipeBuka") ~= "AyunPintu" then
					local alas = laciMdl:FindFirstChild("AlasDalamLaci")
					if alas and alas:IsA("BasePart") then
						table.insert(kandidatLaci, { laci = laciMdl, alas = alas })
					end
				end
			end
		end
		for i = #kandidatLaci, 2, -1 do
			local j = math.random(1, i)
			kandidatLaci[i], kandidatLaci[j] = kandidatLaci[j], kandidatLaci[i]
		end
		local jumlahTokenLaci = math.clamp(math.floor(#kandidatLaci * 0.38), 6, 14)
		jumlahTokenLaci = math.min(jumlahTokenLaci, #kandidatLaci)
		for idxTok = 1, jumlahTokenLaci do
			local entri = kandidatLaci[idxTok]
			local laciMdl, alas = entri.laci, entri.alas
			local nominal = (math.random(1, 2) == 1) and 50 or 100
			local tokenKey = "TokenLaci_" .. tostring(idxTok)
			sesi.tokenLaciDiambil[tokenKey] = sesi.tokenLaciDiambil[tokenKey] or {}

			local tokenMdl = Instance.new("Model")
			tokenMdl.Name = "TokenLaciModel"

			local muka = laciMdl:FindFirstChild("MukaLaci")
			local dirDepan = alas.CFrame.LookVector
			if muka and muka:IsA("BasePart") then
				local v = Vector3.new(muka.Position.X - alas.Position.X, 0, muka.Position.Z - alas.Position.Z)
				if v.Magnitude > 0.05 then dirDepan = v.Unit end
			end
			local posBaseTok = alas.Position + dirDepan * 0.40 + alas.CFrame.RightVector * (math.random(-12, 12) * 0.06) + Vector3.new(0, alas.Size.Y * 0.5 + 0.14, 0)
			local cfBaseTok = CFrame.lookAt(posBaseTok, posBaseTok + dirDepan) * CFrame.Angles(math.rad(-22), 0, 0)

			local keping = Instance.new("Part")
			keping.Name = "KepingToken"
			keping.Shape = Enum.PartType.Cylinder
			keping.Size = Vector3.new(0.14, 0.72, 0.72)
			keping.Color = Color3.fromRGB(248, 198, 56)
			keping.Material = Enum.Material.Metal
			keping.Reflectance = 0.28
			keping.Anchored = true
			keping.CanCollide = false
			keping.Massless = true
			keping.CFrame = cfBaseTok * CFrame.Angles(0, 0, math.rad(90))
			keping.Parent = tokenMdl
			tokenMdl.PrimaryPart = keping

			local plat = Instance.new("Part")
			plat.Name = "CincinToken"
			plat.Shape = Enum.PartType.Block
			plat.Size = Vector3.new(0.52, 0.03, 0.52)
			plat.Color = Color3.fromRGB(255, 232, 118)
			plat.Material = Enum.Material.Neon
			plat.Anchored = true
			plat.CanCollide = false
			plat.Massless = true
			plat.CFrame = cfBaseTok * CFrame.new(0, 0.075, 0)
			plat.Parent = tokenMdl

			local sgTok = Instance.new("SurfaceGui", plat)
			sgTok.Face = Enum.NormalId.Top
			sgTok.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sgTok.PixelsPerStud = 120
			local lblTok = Instance.new("TextLabel", sgTok)
			lblTok.Size = UDim2.fromScale(1, 1)
			lblTok.BackgroundTransparency = 1
			lblTok.Font = Enum.Font.GothamBlack
			lblTok.TextScaled = true
			lblTok.TextColor3 = Color3.fromRGB(68, 40, 8)
			lblTok.Text = tostring(nominal)

			local plTok = Instance.new("PointLight", keping)
			plTok.Color = Color3.fromRGB(255, 214, 86)
			plTok.Brightness = 0.95
			plTok.Range = 5.5
			plTok.Shadows = false

			local peTok = Instance.new("ParticleEmitter", plat)
			peTok.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			peTok.Color = ColorSequence.new(Color3.fromRGB(255, 242, 164), Color3.fromRGB(255, 202, 56))
			peTok.LightEmission = 1
			peTok.LightInfluence = 0
			peTok.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.35, 0.16),
				NumberSequenceKeypoint.new(1, 0),
			})
			peTok.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			peTok.Lifetime = NumberRange.new(0.55, 1.05)
			peTok.Rate = 6
			peTok.Speed = NumberRange.new(0.2, 0.65)
			peTok.SpreadAngle = Vector2.new(40, 40)

			local hlTok = Instance.new("Highlight", tokenMdl)
			hlTok.Name = "HighlightTokenLaci"
			hlTok.Adornee = tokenMdl
			hlTok.DepthMode = Enum.HighlightDepthMode.Occluded
			hlTok.FillColor = Color3.fromRGB(255, 206, 62)
			hlTok.FillTransparency = 0.72
			hlTok.OutlineColor = Color3.fromRGB(255, 240, 148)
			hlTok.OutlineTransparency = 0.12

			local prToken = Instance.new("ProximityPrompt")
			prToken.Name = "PromptAmbilTokenLaci"
			prToken.ObjectText = tostring(nominal) .. " Token"
			prToken.ActionText = "Ambil +" .. tostring(nominal) .. " Token"
			prToken.KeyboardKeyCode = Enum.KeyCode.R
			prToken.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
			prToken.UIOffset = Vector2.new(0, -68)
			prToken.MaxActivationDistance = 8.5
			prToken.RequiresLineOfSight = false
			prToken.ClickablePrompt = true
			prToken.Enabled = false
			prToken.Parent = keping

			tokenMdl.Parent = laciMdl
			tokenLaciMap[laciMdl] = { mdl = tokenMdl, pr = prToken, key = tokenKey, nominal = nominal }

			hubungkanAmbilItem(tokenMdl, prToken, function(pemain)
				if not (laciMdl:GetAttribute("_SedangTerbuka") == true) or not adalahAnggotaSesi(pemain) then return end
				if sesi.tokenLaciDiambil[tokenKey][pemain.UserId] then return end
				sesi.tokenLaciDiambil[tokenKey][pemain.UserId] = true
				remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
				remoteCerita:FireClient(pemain, "tahap1_sembunyi_item_lokal", {
					model = tokenMdl,
					prompt = prToken,
				})
				local evQ = game:GetService("ServerStorage"):FindFirstChild("_EventQuestProgres")
				if evQ and evQ:IsA("BindableEvent") then
					evQ:Fire(pemain, "token_laci", nominal)
				end
				remoteCerita:FireClient(pemain, "tahap1_anim_token_laci", {
					nominal = nominal,
					pos = tokenMdl:GetPivot().Position,
				})
			end)
		end
	end

	hubungkanAmbilItem(kunciGudangMdl, prKunciGudang, function(pemain)
		if not sesi.lemariKunciGudangDibuka or not adalahAnggotaSesi(pemain) then return end
		if sesi.itemDiambilPemain.KunciGudang and sesi.itemDiambilPemain.KunciGudang[pemain.UserId] then return end
		if sesi.gudangAlatTerbuka then return end
		local pertama = not sesi.kunciGudangDiambil
		sesi.kunciGudangDiambil = true
		tandaiItemDiambilPribadi(pemain, "KunciGudang", kunciGudangMdl, prKunciGudang)
		remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
		if pertama then
			if prPintuGudang and not sesi.gudangAlatTerbuka then prPintuGudang.Enabled = true end
			for _, p in ipairs(daftarAktif()) do
				if p ~= pemain then remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item") end
			end
			if kirimMonologSemua then
				kirimMonologSemua("Dapat Kunci Gudang Alat! Sekarang buka pintu Gudang Alat.")
			end
			if not sesi.gudangAlatTerbuka then
				kirimObjektifSemua("Buka pintu Gudang Alat.")
			end
		end
	end)

	if prInventaris then
		prInventaris.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) then return end
			remoteCerita:FireClient(pemain, "tahap1_buka_catatan", {
				judul = "Papan Inventaris Aula · Catatan Petugas",
				isi = "Kunci gembok Gudang Alat tersimpan di salah satu sisi meja laci besi di aula.\n\nPeriksa ke-4 sisi meja laci untuk menemukannya. Di dalam Gudang Alat tersimpan besi pengait perawatan.",
			})
			if not sesi.inventarisDibaca then
				sesi.inventarisDibaca = true
				if not sesi.kunciGudangDiambil then
					kirimObjektifSemua("Periksa setiap laci di aula untuk mencari Kunci Gudang Alat.")
				end
			end
		end)
	end

	if prPintuGudang then
		prPintuGudang.Triggered:Connect(function(pemain)
			if sesi.gudangAlatTerbuka or not adalahAnggotaSesi(pemain) then return end
			if not sesi.kunciGudangDiambil then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Gudang Alatnya digembok. Periksa laci di aula dulu untuk cari kuncinya.")
				end
				return
			end
			sesi.gudangAlatTerbuka = true
			if prKunciGudang then prKunciGudang.Enabled = false end
			sembunyikanModel(kunciGudangMdl)
			sinkronkanToolRombongan()
			bukaGembokDanPintu(rGudang:FindFirstChild("GembokPintu"), rGudang:FindFirstChild("PintuModel"), 92)
			aturPromptZonaLaci("Gudang", true)
			kirimObjektifSemua("Periksa laci di dalam Gudang Alat untuk mencari besi pengait.")
		end)
	end

	-- =====================================================================
	-- RUANG 2: RUANG POMPA (Tarik kunci tersangkut pakai Pengait -> Roda Katup di Laci 4 Sisi)
	-- =====================================================================

	hubungkanAmbilItem(pengaitMdl, prPengait, function(pemain)
		if not sesi.lemariPengaitDibuka or not sesi.gudangAlatTerbuka or not adalahAnggotaSesi(pemain) then return end
		if sesi.itemDiambilPemain.PengaitPerawatan and sesi.itemDiambilPemain.PengaitPerawatan[pemain.UserId] then return end
		if sesi.kunciPompaDitarik then return end
		local pertama = not sesi.pengaitDiambil
		sesi.pengaitDiambil = true
		tandaiItemDiambilPribadi(pemain, "PengaitPerawatan", pengaitMdl, prPengait)
		remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
		if pertama then
			if prTarikKP and not sesi.kunciPompaDitarik then
				prTarikKP.ObjectText = "Selokan Depan Ruang Pompa"
				prTarikKP.ActionText = "Ambil Kunci Pakai Pengait"
				prTarikKP.Enabled = true
			end
			for _, p in ipairs(daftarAktif()) do
				if p ~= pemain then remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item") end
			end
			if kirimMonologSemua then
				kirimMonologSemua("Dapat besi pengait! Pakai buat ambil kunci di selokan depan pintu Ruang Pompa.")
			end
			if not sesi.kunciPompaDitarik then
				kirimObjektifSemua("Ambil kunci di selokan depan pintu Ruang Pompa menggunakan pengait.")
			end
		end
	end)

	if prTarikKP then
		prTarikKP.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) then return end
			-- Tahap B: Kunci sudah ditarik ke tepi aman -> Pemain lain (yang belum ambil) tetap melihat kunci & bisa mengambilnya!
			if sesi.kunciPompaSiapDiambil then
				if sesi.ruangPompaTerbuka then return end
				if sesi.itemDiambilPemain.KunciPompa and sesi.itemDiambilPemain.KunciPompa[pemain.UserId] then return end
				local pertamaK = not sesi.kunciPompaDiambil
				sesi.kunciPompaDiambil = true
				tandaiItemDiambilPribadi(pemain, "KunciPompa", kunciPompaMdl, prTarikKP)
				remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
				if pertamaK and not sesi.ruangPompaTerbuka then
					kirimObjektifSemua("Buka pintu Ruang Pompa.")
				end
				return
			end

			-- Tahap A1: Pemain menemukan kunci duluan sebelum punya pengait!
			if not sesi.pengaitDiambil then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Kuncinya di dalam selokan. Cari besi pengait dulu di Gudang Alat.")
				end
				return
			end

			-- Tahap A2: Tarik kunci dengan pengait (Mutex sinkron!)
			if sesi.kunciPompaDitarik then return end
			sesi.kunciPompaDitarik = true
			prTarikKP.Enabled = false
			if prPengait then prPengait.Enabled = false end
			sembunyikanModel(pengaitMdl)
			sinkronkanToolRombongan()

			for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "tahap1_sfx", "tarik_besi") end

			-- Animasi terlihat: pengait menjulur masuk jeruji lalu menarik kunci bergerak ke tepi aman!
			if animHook then
				for _, d in ipairs(animHook:GetDescendants()) do
					if d:IsA("BasePart") then d.Transparency = 0 end
				end
			end
			local cfKPAwal = kunciPompaMdl and kunciPompaMdl:GetPivot()
			local cfKPAkhir = cfKPAwal and (cfKPAwal + Vector3.new(-3.9, 0.55, 0))
			local cfHookAwal = animHook and animHook:GetPivot()
			local cfHookTengah = cfHookAwal and (cfHookAwal + Vector3.new(1.1, -0.15, 0))
			local cfHookAkhir = cfHookAwal and (cfHookAwal + Vector3.new(-2.8, 0.40, 0))

			task.spawn(function()
				if animHook and cfHookAwal and cfHookTengah then
					local nv1 = Instance.new("NumberValue")
					local c1 = nv1.Changed:Connect(function(v)
						if animHook.Parent then animHook:PivotTo(cfHookAwal:Lerp(cfHookTengah, v)) end
					end)
					local t1 = TweenService:Create(nv1, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = 1 })
					t1:Play(); t1.Completed:Wait()
					c1:Disconnect(); nv1:Destroy()
				end
				local nv2 = Instance.new("NumberValue")
				local c2 = nv2.Changed:Connect(function(v)
					if kunciPompaMdl and kunciPompaMdl.Parent and cfKPAwal then
						kunciPompaMdl:PivotTo(cfKPAwal:Lerp(cfKPAkhir, v))
					end
					if animHook and animHook.Parent and cfHookTengah then
						animHook:PivotTo(cfHookTengah:Lerp(cfHookAkhir, v))
					end
				end)
				local t2 = TweenService:Create(nv2, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Value = 1 })
				t2:Play(); t2.Completed:Wait()
				c2:Disconnect(); nv2:Destroy()

				if animHook then sembunyikanModel(animHook) end
				sesi.kunciPompaSiapDiambil = true
				sesi.kunciPompaDiambil = true
				prTarikKP.ObjectText = "Kunci Ruang Pompa"
				prTarikKP.ActionText = "Ambil Kunci"
				prTarikKP.Enabled = true
				tandaiItemDiambilPribadi(pemain, "KunciPompa", kunciPompaMdl, prTarikKP)
				for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item") end
				if not sesi.ruangPompaTerbuka then
					if prPintuPompa then prPintuPompa.Enabled = true end
					kirimObjektifSemua("Buka pintu Ruang Pompa.")
				end
			end)
		end)
	end

	if prPintuPompa then
		prPintuPompa.Triggered:Connect(function(pemain)
			if sesi.ruangPompaTerbuka or not adalahAnggotaSesi(pemain) then return end
			if not sesi.kunciPompaDiambil then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Ruang Pompanya masih digembok. Ambil kuncinya di selokan depan pintu ini pakai pengait.")
				end
				return
			end
			sesi.ruangPompaTerbuka = true
			if prTarikKP then prTarikKP.Enabled = false end
			sembunyikanModel(kunciPompaMdl)
			sinkronkanToolRombongan()
			bukaGembokDanPintu(rPompa:FindFirstChild("GembokPintu"), rPompa:FindFirstChild("PintuModel"), -92)
			aturPromptZonaLaci("Pompa", true)
			if prCatPompa then prCatPompa.Enabled = true end
			kirimObjektifSemua("Periksa laci di dalam Ruang Pompa untuk mencari roda katup.")
		end)
	end

	if prCatPompa then
		prCatPompa.Triggered:Connect(function(pemain)
			if not sesi.ruangPompaTerbuka or not adalahAnggotaSesi(pemain) then return end
			remoteCerita:FireClient(pemain, "tahap1_buka_catatan", {
				judul = "Catatan Ruang Pompa · Saluran Arsip",
				isi = "Genangan di depan pintu Ruang Arsip bisa dikuras dari luar melalui tiang pipa pembuangan bertanda ARSIP.\n\nPasang roda katup cadangan pada poros katup ARSIP lalu putar sampai air surut ke bawah saringan lantai.",
			})
			if sesi.rodaKatupDiambil and not sesi.saluranArsipDikuras then
				kirimObjektifSemua("Pasang dan putar roda katup pada pipa di depan pintu Ruang Arsip.")
			end
		end)
	end

	hubungkanAmbilItem(rodaMdl, prRoda, function(pemain)
		if not sesi.lemariRodaDibuka or not sesi.ruangPompaTerbuka or not adalahAnggotaSesi(pemain) then return end
		if sesi.itemDiambilPemain.RodaKatup and sesi.itemDiambilPemain.RodaKatup[pemain.UserId] then return end
		if sesi.saluranArsipDikuras then return end
		local pertama = not sesi.rodaKatupDiambil
		sesi.rodaKatupDiambil = true
		tandaiItemDiambilPribadi(pemain, "RodaKatup", rodaMdl, prRoda)
		remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
		if pertama then
			local bakA = hermes:FindFirstChild("BakSaluranArsip")
			local prPA = bakA and bakA:FindFirstChild("PromptPorosKatupArsip", true)
			if prPA and not sesi.saluranArsipDikuras then prPA.Enabled = true end
			for _, p in ipairs(daftarAktif()) do
				if p ~= pemain then remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item") end
			end
			if kirimMonologSemua then
				kirimMonologSemua("Dapat roda katup! Pasang di tiang pipa depan pintu Ruang Arsip buat kuras air.")
			end
			kirimObjektifSemua("Pasang dan putar roda katup pada pipa di depan pintu Ruang Arsip.")
		end
	end)

	-- =====================================================================
	-- RUANG 3: RUANG ARSIP (Pasang Roda Katup -> Putar & Air Surut -> Kunci di Saringan -> Gambar 3 Pipa)
	-- =====================================================================
	local rArsip = hermes:FindFirstChild("RuangArsip")
	local bakArsip = hermes:FindFirstChild("BakSaluranArsip")
	local airArsip = bakArsip and bakArsip:FindFirstChild("AirDepanArsip")
	local kunciArsipMdl = bakArsip and bakArsip:FindFirstChild("KunciArsipModel")
	local prKunciArsip = kunciArsipMdl and kunciArsipMdl:FindFirstChild("PromptAmbilKunciArsip", true)
	local posKatup = bakArsip and bakArsip:FindFirstChild("PosKatupArsip")
	local rodaTerpasang = posKatup and posKatup:FindFirstChild("RodaKatupTerpasang")
	local prPorosArsip = posKatup and posKatup:FindFirstChild("PromptPorosKatupArsip", true)
	local prPintuArsip = rArsip and rArsip:FindFirstChild("PromptBukaPintu", true)
	if prPorosArsip then prPorosArsip.Enabled = false end
	if prKunciArsip then prKunciArsip.Enabled = false end
	if prPintuArsip then prPintuArsip.Enabled = false end
	local prCatArsip = rArsip and rArsip:FindFirstChild("PromptBacaCatatanArsip", true)
	local rPengawas = hermes:FindFirstChild("RuangPengawas")
	local pintuPengawasMdl = rPengawas and rPengawas:FindFirstChild("PintuPengawasModel")
	local daunPintuPengawas = pintuPengawasMdl and pintuPengawasMdl:FindFirstChild("DaunPintuPengawas")
	local cfDaunPengawasAwal = daunPintuPengawas and daunPintuPengawas.CFrame
	local blokZonaAwal = rPengawas and rPengawas:FindFirstChild("BlokZonaKembaliAwal")
	if not blokZonaAwal and rPengawas and daunPintuPengawas and daunPintuPengawas:IsA("BasePart") then
		blokZonaAwal = Instance.new("Part")
		blokZonaAwal.Name = "BlokZonaKembaliAwal"
		blokZonaAwal.Anchored = true
		blokZonaAwal.CanCollide = false
		blokZonaAwal.CanTouch = false
		blokZonaAwal.CanQuery = false
		blokZonaAwal.Transparency = 1
		blokZonaAwal.CastShadow = false
		blokZonaAwal.Size = Vector3.new(daunPintuPengawas.Size.X + 0.8, daunPintuPengawas.Size.Y + 1.4, 1.4)
		blokZonaAwal.CFrame = cfDaunPengawasAwal
		blokZonaAwal.Parent = rPengawas
	end

	local function kunciPintuPengawasKeAwal(_pakaiAnim)
		if sesi.modulRelaiDiambil or sesi.pintuPengawasDikunciLabirin then return end
		sesi.pintuPengawasDikunciLabirin = true
		if cfDaunPengawasAwal then
			-- Mabar safety: bawa rekan satu sesi yang masih di luar lorong awal masuk ke Ruang Pengawas sebelum blok zona aktif
			local mejaRP = rPengawas and rPengawas:FindFirstChild("MejaPengawas")
			local batasX = cfDaunPengawasAwal.Position.X + 1.2
			for _, anggota in ipairs(daftarAktif()) do
				if sesi.pemainMatiKejar[anggota] then continue end
				if sesi.hentikanPerbaikanPemain then sesi.hentikanPerbaikanPemain(anggota) end
				if sesi.keluarkanPaksaDariSembunyi then sesi.keluarkanPaksaDariSembunyi(anggota, false) end
				local kar = anggota.Character
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 and hrp.Position.X < batasX then
					local tujuan = mejaRP and (mejaRP.Position + Vector3.new(0, 2.5, 4.5)) or (cfDaunPengawasAwal.Position + Vector3.new(6.5, 0.2, 0))
					hrp.Anchored = false
					hrp.CFrame = CFrame.new(tujuan)
				end
			end
		end
		if blokZonaAwal and blokZonaAwal:IsA("BasePart") then
			blokZonaAwal.CanCollide = true
		end
	end

	local function bukaKembaliPintuPengawas(_pakaiAnim)
		sesi.pintuPengawasDikunciLabirin = false
		if blokZonaAwal and blokZonaAwal:IsA("BasePart") then
			blokZonaAwal.CanCollide = false
		end
	end

	local prGembokRP = rPengawas and rPengawas:FindFirstChild("PromptGembokPengawas", true)
	local prDenah = rPengawas and rPengawas:FindFirstChild("PromptBacaDenah", true)
	if prGembokRP then prGembokRP.Enabled = false end
	if prDenah then prDenah.Enabled = false end

	if prCatArsip then prCatArsip.Enabled = false end

	if prPorosArsip then
		prPorosArsip.ActionText = "Pasang & Putar Katup"
		prPorosArsip.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) then return end
			if not sesi.rodaKatupDiambil and not sesi.rodaKatupTerpasang then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Poros katupnya kosong. Ambil roda katup dulu di Ruang Pompa.")
				end
				return
			end
			if sesi.saluranArsipDikuras then return end
			sesi.rodaKatupTerpasang = true
			sesi.saluranArsipDikuras = true
			prPorosArsip.Enabled = false
			if prRoda then prRoda.Enabled = false end
			sembunyikanModel(rodaMdl)
			sinkronkanToolRombongan()
			if rodaTerpasang then
				for _, d in ipairs(rodaTerpasang:GetDescendants()) do
					if d:IsA("BasePart") then d.Transparency = 0 end
				end
			end

			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "tahap1_sfx", "pasang_besi")
				remoteCerita:FireClient(p, "tahap1_sfx", "kuras_air")
			end

			if rodaTerpasang then
				local cfR0 = rodaTerpasang:GetPivot()
				local nv = Instance.new("NumberValue")
				local c = nv.Changed:Connect(function(v)
					if rodaTerpasang.Parent then
						rodaTerpasang:PivotTo(cfR0 * CFrame.Angles(math.rad(v * 720), 0, 0))
					end
				end)
				local twR = TweenService:Create(nv, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Value = 1 })
				twR.Completed:Connect(function() c:Disconnect(); nv:Destroy() end)
				twR:Play()
			end

			if airArsip then
				local shimArsip = airArsip:FindFirstChild("PermukaanRiakArsip")
				if shimArsip and shimArsip:IsA("BasePart") then
					TweenService:Create(shimArsip, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Position = shimArsip.Position - Vector3.new(0, 1.38, 0),
						Transparency = 1,
					}):Play()
				end
				local twAir = TweenService:Create(airArsip, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Position = airArsip.Position - Vector3.new(0, 1.38, 0),
					Transparency = 0.65,
				})
				twAir:Play()
				twAir.Completed:Connect(function()
					if airArsip and airArsip.Parent then airArsip.Transparency = 1 end
					if shimArsip and shimArsip.Parent then shimArsip.Transparency = 1 end
					if prKunciArsip and not sesi.kunciArsipDiambil then
						prKunciArsip.Enabled = true
					end
					if kirimMonologSemua then
						kirimMonologSemua("Airnya surut… ada kunci Ruang Arsip di lantai itu!")
					end
					kirimObjektifSemua("Ambil Kunci Ruang Arsip di lantai depan pintu Ruang Arsip.")
				end)
			end
		end)
	end

	if prKunciArsip then
		prKunciArsip.Triggered:Connect(function(pemain)
			if not sesi.saluranArsipDikuras or not adalahAnggotaSesi(pemain) then return end
			if sesi.itemDiambilPemain.KunciArsip and sesi.itemDiambilPemain.KunciArsip[pemain.UserId] then return end
			if sesi.ruangArsipTerbuka then return end
			local pertama = not sesi.kunciArsipDiambil
			sesi.kunciArsipDiambil = true
			tandaiItemDiambilPribadi(pemain, "KunciArsip", kunciArsipMdl, prKunciArsip)
			remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
			if pertama then
				for _, p in ipairs(daftarAktif()) do
					if p ~= pemain then remoteCerita:FireClient(p, "tahap1_sfx", "ambil_item") end
				end
				if not sesi.ruangArsipTerbuka then
					if prPintuArsip then prPintuArsip.Enabled = true end
					kirimObjektifSemua("Buka pintu Ruang Arsip.")
				end
			end
		end)
	end

	if prPintuArsip then
		prPintuArsip.Triggered:Connect(function(pemain)
			if sesi.ruangArsipTerbuka or not adalahAnggotaSesi(pemain) then return end
			if not sesi.kunciArsipDiambil then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Ruang Arsipnya digembok, dan lantai depannya masih tergenang keruh.")
				end
				return
			end
			sesi.ruangArsipTerbuka = true
			if prKunciArsip then prKunciArsip.Enabled = false end
			sembunyikanModel(kunciArsipMdl)
			sinkronkanToolRombongan()
			bukaGembokDanPintu(rArsip:FindFirstChild("GembokPintu"), rArsip:FindFirstChild("PintuModel"), 92)
			if prCatArsip then prCatArsip.Enabled = true end
			kirimObjektifSemua("Baca catatan petunjuk kode di meja Ruang Arsip.")
		end)
	end

	local pipaFolder = hermes:FindFirstChild("PipaKodeAula")
	local function aturPromptPipa(aktif)
		if not pipaFolder then return end
		for _, pm in ipairs(pipaFolder:GetChildren()) do
			local prL = pm:FindFirstChild("PromptCekLabelPipa", true)
			if prL then prL.Enabled = aktif end
		end
	end
	aturPromptPipa(false)

	if prCatArsip then
		prCatArsip.Triggered:Connect(function(pemain)
			if not sesi.ruangArsipTerbuka or not adalahAnggotaSesi(pemain) then return end
			sesi.catatanArsipDibaca = true
			sesi.gambarPipaDibaca = true
			remoteCerita:FireClient(pemain, "tahap1_buka_catatan", {
				judul = "Catatan Kode Gembok Ruang Pengawas",
				isi = "Cari 3 pipa berwarna di aula, lalu catat angkanya sesuai urutan:\n\n1. Angka ke-1  →  Pipa MERAH (Dinding Barat)\n2. Angka ke-2  →  Pipa KUNING (Pilar Tengah)\n3. Angka ke-3  →  Pipa BIRU (Dinding Timur)\n\nGabungkan angkanya berurutan (Merah - Kuning - Biru) untuk membuka gembok Ruang Pengawas.",
			})
			if not sesi.ruangPengawasTerbuka then
				aturPromptPipa(true)
				if prGembokRP then prGembokRP.Enabled = true end
				kirimObjektifSemua("Cek angka Pipa Merah, Kuning, dan Biru lalu buka Ruang Pengawas lewat lorong kiri.")
			end
		end)
	end

	-- Prompt pada ke-4 pelat label pipa di aula (hanya aktif setelah catatan kode di Ruang Arsip dibaca!)
	if pipaFolder then
		for _, pm in ipairs(pipaFolder:GetChildren()) do
			local prL = pm:FindFirstChild("PromptCekLabelPipa", true)
			if prL then
				prL.Enabled = false
				prL.Triggered:Connect(function(pemain)
					if not sesi.gambarPipaDibaca or not adalahAnggotaSesi(pemain) then return end
					local namaPipa = prL.ObjectText
					local angka = "?"
					for _, t in ipairs(pm:GetDescendants()) do
						if t:IsA("TextLabel") and tonumber(t.Text) then angka = t.Text end
					end
					remoteCerita:FireClient(pemain, "tahap1_buka_catatan", {
						judul = "Pelat Label · " .. namaPipa,
						isi = "Label tertera pada batang " .. namaPipa .. ":\n\nANGKA LABEL:  " .. angka,
					})
				end)
			end
		end
	end

	-- =====================================================================
	-- RUANG 4: RUANG PENGAWAS (Gembok Angka 472 -> Denah Besar 6 Generator & Bengkel B-03)
	-- =====================================================================
	if prGembokRP then
		prGembokRP.Triggered:Connect(function(pemain)
			if sesi.ruangPengawasTerbuka or not sesi.ruangArsipTerbuka or not sesi.gambarPipaDibaca or not adalahAnggotaSesi(pemain) then return end
			remoteCerita:FireClient(pemain, "tahap1_buka_gembok_pengawas")
		end)
	end

	-- =====================================================================
	-- LABIRIN SERVIS: GENERATOR 1, GENERATOR 2, PERSEMBUNYIAN, & SEKTOR
	-- =====================================================================
	local rbt = menaraMdl and menaraMdl:FindFirstChild("RuangBawahTanahMenara")
	local labirin = rbt and rbt:FindFirstChild("LabirinServis")
	local pintuBesiMdl = rbt and rbt:FindFirstChild("PintuBesiLorongServis")
	local daunPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("DaunPintuBesi")
	local palangPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("PalangPintuBesi")
	local gagangPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("GagangPintuBesi")
	local lampuPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("LampuPintuBesi")
	local prPintuBesi = pintuBesiMdl and pintuBesiMdl:FindFirstChild("PromptPeriksaPintuBesi", true)
	sesi.generatorNyala = sesi.generatorNyala or {}
	sesi.jumlahGeneratorNyala = sesi.jumlahGeneratorNyala or 0
	sesi.pemainSembunyi = sesi.pemainSembunyi or {}
	sesi.lemariDipakai = sesi.lemariDipakai or {}

	local function bukaPintuBesiLabirin(tanpaAnimKunciAwal)
		if sesi.pintuBesiLabirinTerbuka then return end
		sesi.pintuBesiLabirinTerbuka = true
		if not sesi.modulRelaiDiambil then
			kunciPintuPengawasKeAwal(not tanpaAnimKunciAwal)
		end
		if not tanpaAnimKunciAwal and (sesi.jumlahGeneratorNyala or 0) < 6 and not sesi.modulRelaiDiambil and not sesi.kejarPelarianAktif then
			task.delay(0.35, function()
				if klon and klon.Parent and (sesi.jumlahGeneratorNyala or 0) < 6 and not sesi.modulRelaiDiambil and not sesi.kejarPelarianAktif and sesi.mulaiBeguLabirinGenerator then
					sesi.mulaiBeguLabirinGenerator()
				end
			end)
		end
		if prPintuBesi and prPintuBesi:IsA("ProximityPrompt") then
			prPintuBesi.Enabled = false
		end
		if lampuPintuBesi and lampuPintuBesi:IsA("BasePart") then
			lampuPintuBesi.Color = Color3.fromRGB(68, 224, 110)
			local pl = lampuPintuBesi:FindFirstChildOfClass("PointLight")
			if pl then pl.Color = Color3.fromRGB(68, 224, 110) end
		end
		if daunPintuBesi and daunPintuBesi:IsA("BasePart") then
			local cfAwal = daunPintuBesi.CFrame
			local localEngsel = CFrame.new(-daunPintuBesi.Size.X * 0.5, 0, 0)
			local engselCF = cfAwal * localEngsel
			local cfTarget = engselCF * CFrame.Angles(0, math.rad(98), 0) * localEngsel:Inverse()

			local subBagian = {}
			for _, partSub in ipairs({ palangPintuBesi, gagangPintuBesi }) do
				if partSub and partSub:IsA("BasePart") then
					partSub.CanCollide = false
					table.insert(subBagian, { part = partSub, offset = cfAwal:ToObjectSpace(partSub.CFrame) })
				end
			end
			daunPintuBesi.CanCollide = false

			local nv = Instance.new("NumberValue")
			nv.Value = 0
			local conn = nv.Changed:Connect(function(v)
				if daunPintuBesi and daunPintuBesi.Parent then
					local cfNow = cfAwal:Lerp(cfTarget, v)
					daunPintuBesi.CFrame = cfNow
					for _, sb in ipairs(subBagian) do
						if sb.part.Parent then
							sb.part.CFrame = cfNow * sb.offset
						end
					end
				end
			end)
			local tw = TweenService:Create(nv, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = 1 })
			tw.Completed:Connect(function()
				conn:Disconnect()
				nv:Destroy()
				if daunPintuBesi and daunPintuBesi.Parent then
					daunPintuBesi.CFrame = cfTarget
					for _, sb in ipairs(subBagian) do
						if sb.part.Parent then
							sb.part.CFrame = cfTarget * sb.offset
						end
					end
				end
			end)
			tw:Play()
		end
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_sfx", "buka_gembok_pintu")
		end
	end

	local function animasikanPintuLemari(mdlSpot, lookOffset, buka, durasi)
		local pintuL = mdlSpot and mdlSpot:FindFirstChild("PintuLemariTeknisi")
		if not (pintuL and pintuL:IsA("BasePart")) then return end

		local cfTutup = pintuL:GetAttribute("_SavedCFTutupLemari")
		local signHinge = pintuL:GetAttribute("_SignEngselLemari")
		local signSudut = pintuL:GetAttribute("_SignSudutLemari")
		if not cfTutup then
			cfTutup = pintuL.CFrame
			pintuL:SetAttribute("_SavedCFTutupLemari", cfTutup)

			local gagang = mdlSpot:FindFirstChild("GagangLemariHitam")
			signHinge = 1
			if gagang and gagang:IsA("BasePart") then
				local locG = cfTutup:PointToObjectSpace(gagang.Position)
				signHinge = (locG.Z >= 0) and -1 or 1
			end
			pintuL:SetAttribute("_SignEngselLemari", signHinge)

			local localHinge = CFrame.new(0, 0, signHinge * pintuL.Size.Z * 0.5)
			local engselCF = cfTutup * localHinge
			local testPos = (engselCF * CFrame.Angles(0, math.rad(88), 0) * localHinge:Inverse()).Position
			signSudut = ((testPos - cfTutup.Position):Dot(lookOffset) > 0) and 1 or -1
			pintuL:SetAttribute("_SignSudutLemari", signSudut)

			for _, sub in ipairs(mdlSpot:GetChildren()) do
				if sub:IsA("BasePart") and (sub.Name == "GagangLemariHitam" or sub.Name:find("^KisiVentilasi_")) then
					sub:SetAttribute("_OffsetDariPintu", cfTutup:ToObjectSpace(sub.CFrame))
				end
			end
		end

		local localHinge = CFrame.new(0, 0, signHinge * pintuL.Size.Z * 0.5)
		local engselCF = cfTutup * localHinge
		local cfBuka = engselCF * CFrame.Angles(0, math.rad(88 * signSudut), 0) * localHinge:Inverse()
		local cfAwal = pintuL.CFrame
		local cfTarget = buka and cfBuka or cfTutup

		local subParts = {}
		for _, sub in ipairs(mdlSpot:GetChildren()) do
			if sub:IsA("BasePart") and sub:GetAttribute("_OffsetDariPintu") then
				table.insert(subParts, sub)
			end
		end

		pintuL.CanCollide = false
		local nv = Instance.new("NumberValue")
		nv.Value = 0
		local c = nv.Changed:Connect(function(v)
			if pintuL and pintuL.Parent then
				local cfNow = cfAwal:Lerp(cfTarget, v)
				pintuL.CFrame = cfNow
				for _, sp in ipairs(subParts) do
					if sp.Parent then
						sp.CFrame = cfNow * sp:GetAttribute("_OffsetDariPintu")
					end
				end
			end
		end)
		local tw = TweenService:Create(nv, TweenInfo.new(durasi or 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = 1 })
		tw.Completed:Connect(function()
			c:Disconnect()
			nv:Destroy()
			if pintuL and pintuL.Parent then
				pintuL.CFrame = cfTarget
				for _, sp in ipairs(subParts) do
					if sp.Parent then
						sp.CFrame = cfTarget * sp:GetAttribute("_OffsetDariPintu")
					end
				end
				if not buka then
					pintuL.CanCollide = true
				end
			end
		end)
		tw:Play()
	end

	local prCariTuas = labirin and labirin:FindFirstChild("PromptCariTuasStarter", true)
	local kisiPompa = labirin and labirin:FindFirstChild("PintuKisiRuangPompa")
	local airPompa = labirin and labirin:FindFirstChild("AirRuangPompa")
	local kotorSaringan = labirin and labirin:FindFirstChild("KotoranSaringan")
	local prSaringan = labirin and labirin:FindFirstChild("PromptBersihkanSaringan", true)
	local prSoketKabel = labirin and labirin:FindFirstChild("PromptSoketKabel", true)
	local pintuPenghubung = labirin and labirin:FindFirstChild("PintuPenghubungDalam")
	local prBukaPenghubung = labirin and labirin:FindFirstChild("PromptBukaPintuPenghubung", true)
	local prGerbangSektor = labirin and labirin:FindFirstChild("PromptCekGerbangSektor", true)
	local prSembunyiLemari = labirin and labirin:FindFirstChild("PromptSembunyiLemari", true)
	local prSembunyiCeruk = labirin and labirin:FindFirstChild("PromptSembunyiCeruk", true)

	local function aturPromptGeneratorAktif(aktif)
		if not labirin then return end
		if prCariTuas and prCariTuas:IsA("ProximityPrompt") then
			prCariTuas.Enabled = false
		end
		-- Langsung aktifkan SEMUA Generator 1-6 tanpa perlu cari tuas di laci atau puzzle penghalang!
		for idx = 1, 6 do
			local genMdl = labirin:FindFirstChild("Generator" .. idx)
			local prG = genMdl and genMdl:FindFirstChild("PromptNyalakanGenerator", true)
			if prG and prG:IsA("ProximityPrompt") and not sesi.generatorNyala[idx] then
				prG.ActionText = "Perbaiki Generator " .. idx
				prG.Enabled = aktif
			end
		end
		-- Pastikan semua jalur labirin menuju Generator 1-6 terbuka lancar
		if aktif then
			for _, nmBuka in ipairs({ "PintuKisiRuangPompa", "PintuPenghubungDalam", "GerbangSektorBerikutnya", "PintuPenghubungSektorDalam", "AirRuangPompa", "KotoranSaringan" }) do
				local partBuka = labirin:FindFirstChild(nmBuka)
				if partBuka and partBuka:IsA("BasePart") then
					partBuka.CanCollide = false
					partBuka.Transparency = 1
				end
			end
		end
		-- Tempat persembunyian labirin aktif HANYA selama misi 6 generator berlangsung (< 6/6); otomatis mati begitu 6/6 selesai / masuk pelarian!
		local bolehSembunyiLab = aktif and ((sesi.jumlahGeneratorNyala or 0) < 6) and not sesi.modulRelaiDiambil and not sesi.kejarPelarianAktif
		for _, inst in ipairs(labirin:GetDescendants()) do
			if inst:IsA("ProximityPrompt") and (inst.Name == "PromptSembunyiLemari" or inst.Name == "PromptSembunyiCeruk") then
				inst.Enabled = bolehSembunyiLab
			end
		end
	end
	local function aturPromptSembunyiLabirin(aktif)
		if not labirin then return end
		for _, inst in ipairs(labirin:GetDescendants()) do
			if inst:IsA("ProximityPrompt") and (inst.Name == "PromptSembunyiLemari" or inst.Name == "PromptSembunyiCeruk") then
				inst.Enabled = aktif and true or false
			end
		end
	end
	aturPromptGeneratorAktif(false)
	if prSaringan and prSaringan:IsA("ProximityPrompt") then prSaringan.Enabled = false end
	if prSoketKabel and prSoketKabel:IsA("ProximityPrompt") then prSoketKabel.Enabled = false end
	if prBukaPenghubung and prBukaPenghubung:IsA("ProximityPrompt") then prBukaPenghubung.Enabled = false end
	if prGerbangSektor and prGerbangSektor:IsA("ProximityPrompt") then prGerbangSektor.Enabled = false end
	if labirin then
		for _, nmLanjut in ipairs({ "PromptBacaPetaSektorDalam", "PromptTuasJembatan", "PromptPintuPenghubungDalam2" }) do
			local prLanjut = labirin:FindFirstChild(nmLanjut, true)
			if prLanjut and prLanjut:IsA("ProximityPrompt") then prLanjut.Enabled = false end
		end
	end

	local function nyalakanLampuFolder(namaFolder, warnaNeon, warnaLight, kecerahan, jangkauan)
		if not labirin then return end
		local folder = labirin:FindFirstChild(namaFolder)
		if not folder then return end
		for _, inst in ipairs(folder:GetChildren()) do
			if inst:IsA("BasePart") then
				inst.Color = warnaNeon
				local pl = inst:FindFirstChildOfClass("PointLight")
				if pl then
					pl.Color = warnaLight
					pl.Brightness = kecerahan
					pl.Range = jangkauan
				end
			end
		end
	end

	local function tandaiGeneratorVisual(genMdl, idx)
		if not genMdl then return end
		local lampuStatus = genMdl:FindFirstChild("LampuStatusGen")
		if lampuStatus and lampuStatus:IsA("BasePart") then
			lampuStatus.Color = Color3.fromRGB(68, 224, 110)
			local pl = lampuStatus:FindFirstChildOfClass("PointLight")
			if pl then pl.Color = Color3.fromRGB(68, 224, 110) end
		end
		local teksStatus = genMdl:FindFirstChild("TeksStatusGen", true)
		if teksStatus and teksStatus:IsA("TextLabel") then
			teksStatus.Text = "GEN " .. idx .. " · 100%"
			teksStatus.TextColor3 = Color3.fromRGB(92, 244, 134)
		end
	end

	sesi.progresGen = sesi.progresGen or { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 0 }
	sesi.perbaikanAktif = sesi.perbaikanAktif or {}
	sesi.perbaikanGeneratorPemain = sesi.perbaikanGeneratorPemain or {} -- [idxGen] = pemain (maksimal 1 orang per generator!)

	local function hentikanPerbaikanPemain(pemain)
		local idxGen = sesi.perbaikanAktif[pemain]
		if not idxGen then return end
		sesi.perbaikanAktif[pemain] = nil
		if sesi.perbaikanGeneratorPemain[idxGen] == pemain then
			sesi.perbaikanGeneratorPemain[idxGen] = nil
			if labirin and sesi.denahDibaca and not sesi.generatorNyala[idxGen] then
				local genMdl = labirin:FindFirstChild("Generator" .. idxGen)
				local prG = genMdl and genMdl:FindFirstChild("PromptNyalakanGenerator", true)
				if prG and prG:IsA("ProximityPrompt") then
					prG.Enabled = true
				end
			end
		end
		if pemain and pemain.Parent == Players then
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = 16
				hum.JumpPower = 50
				hum.JumpHeight = 7.2
			end
			remoteCerita:FireClient(pemain, "tahap1_gen_berhenti")
		end
	end
	sesi.hentikanPerbaikanPemain = hentikanPerbaikanPemain

	local function buatPayloadStatusPetaGen(aktifCount)
		local nyalaTbl = {}
		for iG = 1, 6 do
			nyalaTbl[iG] = (sesi.generatorNyala and sesi.generatorNyala[iG] == true)
		end
		return {
			aktif = aktifCount or (sesi.jumlahGeneratorNyala or 0),
			relaiTerbuka = ((aktifCount or (sesi.jumlahGeneratorNyala or 0)) >= 6),
			relaiDiambil = (sesi.modulRelaiDiambil == true),
			nyala = nyalaTbl,
		}
	end

	local function perbaruiTeksProgresGen(idx)
		if not labirin then return end
		local genMdl = labirin:FindFirstChild("Generator" .. idx)
		local teksStatus = genMdl and genMdl:FindFirstChild("TeksStatusGen", true)
		if teksStatus and teksStatus:IsA("TextLabel") and not sesi.generatorNyala[idx] then
			teksStatus.Text = string.format("GEN %d · %d%%", idx, math.floor(sesi.progresGen[idx] or 0))
		end
	end

	local function selesaikanGenerator(idx)
		if not labirin or sesi.generatorNyala[idx] then return end
		sesi.progresGen[idx] = 100
		sesi.generatorNyala[idx] = true
		local hitungNyala = 0
		for iG = 1, 6 do
			if sesi.generatorNyala[iG] then hitungNyala += 1 end
		end
		sesi.jumlahGeneratorNyala = hitungNyala

		for p, gIdx in pairs(sesi.perbaikanAktif) do
			if gIdx == idx then hentikanPerbaikanPemain(p) end
		end

		local genMdl = labirin:FindFirstChild("Generator" .. idx)
		local prGen = genMdl and genMdl:FindFirstChild("PromptNyalakanGenerator", true)
		if prGen and prGen:IsA("ProximityPrompt") then prGen.Enabled = false end
		tandaiGeneratorVisual(genMdl, idx)

		local evQuest = game:GetService("ServerStorage"):FindFirstChild("_EventQuestProgres")
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_sfx", "gen_nyala")
			if evQuest and evQuest:IsA("BindableEvent") then
				evQuest:Fire(anggota, "generator", 1)
			end
		end

		-- Nyalakan lampu sektor secara bertahap seiring generator yang aktif (1..6)
		if idx == 1 then
			nyalakanLampuFolder("LampuSektor1", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.85, 28)
			nyalakanLampuFolder("LampuLorongBiru", Color3.fromRGB(72, 176, 255), Color3.fromRGB(78, 184, 255), 0.95, 28)
		elseif idx == 2 then
			nyalakanLampuFolder("LampuSektor2", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.85, 28)
		elseif idx >= 3 then
			nyalakanLampuFolder("LampuSektorBaru", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.85, 28)
		end

		local aktifNow = sesi.jumlahGeneratorNyala
		local payloadPeta = buatPayloadStatusPetaGen(aktifNow)
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_status_peta_gen", payloadPeta)
		end
		if aktifNow >= 6 then
			-- Begitu 6/6 generator selesai diperbaiki, langsung hilangkan setan labirin & matikan aura/musik kejar!
			matikanBeguAula()
			if sesi.matikanBeguLabirin then sesi.matikanBeguLabirin(true) end
			-- Mabar: Bangkitkan kembali rekan yang sempat tertangkap selama misi generator!
			local l0Rev = labirin and labirin:FindFirstChild("Lantai_0_0", true)
			local mejaRPRev = rPengawas and rPengawas:FindFirstChild("MejaPengawas")
			local cfReviveGen = (l0Rev and CFrame.new(l0Rev.Position + Vector3.new(0, 3.6, 0)))
				or (mejaRPRev and CFrame.new(mejaRPRev.Position + Vector3.new(0, 2.8, 4.5)))
				or nil
			bangkitkanSemuaPenonton(cfReviveGen, "Semua 6 generator aktif! Rekan yang tumbang kembali bergabung.")
			nyalakanLampuFolder("LampuSektor1", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			nyalakanLampuFolder("LampuLorongBiru", Color3.fromRGB(72, 176, 255), Color3.fromRGB(78, 184, 255), 1.0, 30)
			nyalakanLampuFolder("LampuSektor2", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			nyalakanLampuFolder("LampuSektorBaru", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			if sesi.aktifkanAksesModulRelai then sesi.aktifkanAksesModulRelai() end
			if kirimMonologSemua then
				kirimMonologSemua("Semua 6 generator aktif dan sosok di labirin menghilang! Akses Bengkel B-03 terbuka — segera ambil Modul Relai di sana.")
			end
			kirimObjektifSemua("6/6 generator aktif! Ambil Modul Relai di Bengkel B-03.")
		else
			if kirimMonologSemua then
				kirimMonologSemua(string.format("Generator %d menyala! (%d dari 6 generator aktif).", idx, aktifNow))
			end
			kirimObjektifSemua(string.format("Nyalakan 6 generator (%d/6) untuk membuka Bengkel B-03.", aktifNow))
		end
	end

	task.spawn(function()
		while klon and klon.Parent do
			task.wait(0.25)
			local penggarapList = {}
			for p, idx in pairs(sesi.perbaikanAktif) do
				table.insert(penggarapList, { p = p, idx = idx })
			end
			for _, ent in ipairs(penggarapList) do
				local p, idx = ent.p, ent.idx
				local kar = (p.Parent == Players) and p.Character or nil
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				if p.Parent ~= Players or sesi.generatorNyala[idx] or sesi.pemainMatiKejar[p] or not kar or not hum or hum.Health <= 0 then
					hentikanPerbaikanPemain(p)
				else
					sesi.progresGen[idx] = math.min(100, (sesi.progresGen[idx] or 0) + 1.5)
					perbaruiTeksProgresGen(idx)
					remoteCerita:FireClient(p, "tahap1_gen_progres", { gen = idx, progres = sesi.progresGen[idx] })
					if sesi.progresGen[idx] >= 100 then
						selesaikanGenerator(idx)
					end
				end
			end
		end
	end)

	-- Semua Generator 1-6 bisa langsung diperbaiki tanpa tuas di laci maupun puzzle penghalang!
	if labirin then
		for idx = 1, 6 do
			local genMdl = labirin:FindFirstChild("Generator" .. idx)
			local prGen = genMdl and genMdl:FindFirstChild("PromptNyalakanGenerator", true)
			if prGen and prGen:IsA("ProximityPrompt") then
				prGen.ActionText = "Perbaiki Generator " .. idx
				prGen.Triggered:Connect(function(pemain)
					if not sesi.denahDibaca or sesi.generatorNyala[idx] or not adalahAnggotaSesi(pemain) then return end
					if sesi.perbaikanAktif[pemain] == idx then return end
					local penggarapSaatIni = sesi.perbaikanGeneratorPemain[idx]
					if penggarapSaatIni and penggarapSaatIni ~= pemain and penggarapSaatIni.Parent == Players and not sesi.pemainMatiKejar[penggarapSaatIni] then
						remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Generator " .. idx .. " sedang diperbaiki oleh pemain lain.")
						return
					end
					if sesi.perbaikanAktif[pemain] then
						hentikanPerbaikanPemain(pemain)
					end
					sesi.perbaikanGeneratorPemain[idx] = pemain
					sesi.perbaikanAktif[pemain] = idx
					prGen.Enabled = false
					local kar = pemain.Character
					local hum = kar and kar:FindFirstChildOfClass("Humanoid")
					local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
					local bodyG = genMdl:FindFirstChild("BadanGenerator") or genMdl:FindFirstChildWhichIsA("BasePart")
					if hum then hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0 end
					if hrp and bodyG then
						hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(bodyG.Position.X, hrp.Position.Y, bodyG.Position.Z))
					end
					remoteCerita:FireClient(pemain, "tahap1_gen_mulai", { gen = idx, progres = sesi.progresGen[idx] or 0 })
				end)
			end
		end

		if prBukaPenghubung and prBukaPenghubung:IsA("ProximityPrompt") then
			prBukaPenghubung.Triggered:Connect(function(pemain)
				if sesi.pintuPenghubungTerbuka or not sesi.generatorNyala[2] or not adalahAnggotaSesi(pemain) then return end
				local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
				if not hrp or (pintuPenghubung and hrp.Position.X < pintuPenghubung.Position.X - 1.5) then
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Pintu penghubung hanya bisa dibuka dari sisi dalam.")
					return
				end
				sesi.pintuPenghubungTerbuka = true
				prBukaPenghubung.Enabled = false
				if pintuPenghubung and pintuPenghubung:IsA("BasePart") then
					pintuPenghubung.CanCollide = false
					TweenService:Create(pintuPenghubung, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						Position = pintuPenghubung.Position + Vector3.new(0, 11.2, 0),
					}):Play()
				end
				for _, p in ipairs(daftarAktif()) do remoteCerita:FireClient(p, "tahap1_sfx", "buka_gembok_pintu") end
			end)
		end

		if prGerbangSektor and prGerbangSektor:IsA("ProximityPrompt") then
			prGerbangSektor.Triggered:Connect(function(pemain)
				if not adalahAnggotaSesi(pemain) then return end
				if sesi.jumlahGeneratorNyala >= 2 then
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "2 dari 6 generator aktif. Sektor selanjutnya masih terkunci pada draf ini.")
				else
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Gerbang terkunci. Nyalakan Generator 1 & 2 di sektor utara terlebih dahulu.")
				end
			end)
		end

		-- Tempat Persembunyian: Lemari Hitam Aula, Lemari Teknisi Labirin, & Ceruk Balik Pipa
		local function masukSembunyi(pemain, spotName, titikDalam, titikKeluar, lookOffset, mdlSpot, dariAula)
			-- Persembunyian aktif di Aula (Bab 12) ATAU di Labirin selama misi 6 generator belum selesai (< 6/6); nonaktif total saat pelarian/Bab 16+ agar anti-bug!
			local bolehAula = (dariAula == true)
				and (sesi.aulaTercapai == true)
				and not sesi.ruangPengawasTerbuka
				and not sesi.beguAulaBab12Nonaktif
				and not sesi.kejarPelarianAktif
				and not sesi.modulRelaiDiambil
			local bolehLabirin = (not dariAula)
				and (sesi.denahDibaca == true)
				and ((sesi.jumlahGeneratorNyala or 0) < 6)
				and not sesi.modulRelaiDiambil
				and not sesi.kejarPelarianAktif
			local bolehSembunyi = bolehAula or bolehLabirin
			if not bolehSembunyi or sesi.pemainSembunyi[pemain] or not adalahAnggotaSesi(pemain) then return end
			if spotName == "lemari" and mdlSpot then
				local pemakai = sesi.lemariDipakai[mdlSpot]
				if pemakai and pemakai ~= pemain and pemakai.Parent == Players then
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Lemari ini sedang dipakai pemain lain.")
					return
				end
			end
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp or not titikDalam or not titikKeluar then return end

			if spotName == "lemari" and mdlSpot then
				sesi.lemariDipakai[mdlSpot] = pemain
			end
			sesi.pemainSembunyi[pemain] = {
				spot = spotName,
				lemariMdl = mdlSpot,
				lookOffset = lookOffset,
				keluarCF = CFrame.lookAt(titikKeluar.Position, titikKeluar.Position + lookOffset),
			}
			if dariAula then
				sesi.terakhirSembunyiAula = {
					pemain = pemain,
					posKeluar = titikKeluar.Position,
					lookOffset = lookOffset,
					waktu = os.clock(),
				}
			end
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			hrp.Anchored = true
			hrp.CFrame = CFrame.lookAt(titikDalam.Position - Vector3.new(0, 1.35, 0), titikDalam.Position - Vector3.new(0, 1.35, 0) + lookOffset)
			remoteCerita:FireClient(pemain, "tahap1_sfx", "buka_lemari")

			if spotName == "lemari" and mdlSpot then
				animasikanPintuLemari(mdlSpot, lookOffset, true, 0.34)
				task.delay(0.42, function()
					if klon and klon.Parent and sesi.pemainSembunyi[pemain] and not sesi.pemainSembunyi[pemain].sedangKeluar then
						animasikanPintuLemari(mdlSpot, lookOffset, false, 0.32)
					end
				end)
			end

			local pintuL = mdlSpot and mdlSpot:FindFirstChild("PintuLemariTeknisi")
			local camOrigin = titikDalam.Position + Vector3.new(0, 1.4, 0)
			if spotName == "lemari" and pintuL and pintuL:IsA("BasePart") then
				camOrigin = Vector3.new(pintuL.Position.X, titikDalam.Position.Y, pintuL.Position.Z) + lookOffset * 0.25
			end
			remoteCerita:FireClient(pemain, "tahap1_sembunyi_masuk", {
				spot = spotName,
				entryCF = CFrame.lookAt(titikKeluar.Position + Vector3.new(0, 1.5, 0), camOrigin),
				lookCF = CFrame.lookAt(camOrigin, camOrigin + lookOffset * 10),
				label = spotName == "lemari" and "Keluar Lemari [E]" or "Keluar Ceruk [E]",
			})
		end

		local function hubungkanPromptLemari(inst, dariAula)
			inst.Triggered:Connect(function(pemain)
				local mdl = inst.Parent and inst.Parent.Parent
				if mdl then
					local tk = mdl:FindFirstChild("TitikKameraLemari")
					local tx = mdl:FindFirstChild("TitikKeluarLemari")
					local dir = (tk and tx) and Vector3.new(tx.Position.X - tk.Position.X, 0, tx.Position.Z - tk.Position.Z) or Vector3.new(1, 0, 0)
					if dir.Magnitude < 0.05 then dir = Vector3.new(1, 0, 0) end
					masukSembunyi(pemain, "lemari", tk, tx, dir.Unit, mdl, dariAula)
				end
			end)
		end

		if tempatSembunyiAula then
			for _, inst in ipairs(tempatSembunyiAula:GetDescendants()) do
				if inst:IsA("ProximityPrompt") and inst.Name == "PromptSembunyiLemari" then
					hubungkanPromptLemari(inst, true)
				end
			end
		end

		for _, inst in ipairs(labirin:GetDescendants()) do
			if inst:IsA("ProximityPrompt") and inst.Name == "PromptSembunyiLemari" then
				hubungkanPromptLemari(inst, false)
			elseif inst:IsA("ProximityPrompt") and inst.Name == "PromptSembunyiCeruk" then
				inst.Triggered:Connect(function(pemain)
					local mdl = inst.Parent and inst.Parent.Parent
					if mdl then
						masukSembunyi(pemain, "ceruk", mdl:FindFirstChild("TitikDalamCeruk"), mdl:FindFirstChild("TitikKeluarCeruk"), Vector3.new(0, 0, 1), mdl, false)
					end
				end)
			end
		end
		local prPetaDalam = labirin:FindFirstChild("PromptBacaPetaSektorDalam", true)
		if prPetaDalam and prPetaDalam:IsA("ProximityPrompt") then
			prPetaDalam.Triggered:Connect(function(pemain)
				if not adalahAnggotaSesi(pemain) then return end
				remoteCerita:FireClient(pemain, "tahap1_buka_peta_sektor_dalam")
			end)
		end
		local prTuasJ = labirin:FindFirstChild("PromptTuasJembatan", true)
		if prTuasJ and prTuasJ:IsA("ProximityPrompt") then
			prTuasJ.Enabled = false
		end
		local prPenghubung2 = labirin:FindFirstChild("PromptPintuPenghubungDalam2", true)
		if prPenghubung2 and prPenghubung2:IsA("ProximityPrompt") then
			prPenghubung2.Triggered:Connect(function(pemain)
				if not adalahAnggotaSesi(pemain) then return end
				remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Pintu penghubung sektor dalam akan aktif pada tahap berikutnya.")
			end)
		end
	end

	if prPintuBesi and prPintuBesi:IsA("ProximityPrompt") then
		prPintuBesi.ActionText = "Buka Pintu Labirin"
		prPintuBesi.ObjectText = "Pintu Besi Labirin"
		prPintuBesi.Enabled = false
		prPintuBesi.Triggered:Connect(function(pemain)
			if not sesi.ruangPengawasTerbuka or not adalahAnggotaSesi(pemain) then return end
			bukaPintuBesiLabirin()
			if not sesi.denahDibaca then
				sesi.denahDibaca = true
				sorotTargetAula(nil)
				if prDenah then prDenah.ActionText = "Lihat Ulang Denah" end
				sinkronkanToolRombongan()
				aturPromptGeneratorAktif(true)
				for _, anggota in ipairs(daftarAktif()) do
					remoteCerita:FireClient(anggota, "tahap1_dapat_denah")
				end
				if sesi.jumlahGeneratorNyala == 0 then
					kirimObjektifSemua("Nyalakan 6 generator (0/6) untuk membuka Bengkel B-03.")
				end
			end
		end)
	end

	if prDenah then
		prDenah.Triggered:Connect(function(pemain)
			if not sesi.ruangPengawasTerbuka or not adalahAnggotaSesi(pemain) then return end
			local payloadDenah = buatPayloadStatusPetaGen(sesi.jumlahGeneratorNyala or 0)
			remoteCerita:FireClient(pemain, "tahap1_status_peta_gen", payloadDenah)
			remoteCerita:FireClient(pemain, "tahap1_buka_denah")

			-- Hanya pada pembukaan denah PERTAMA KALI oleh rombongan (Mutex sinkron!)
			if not sesi.denahDibaca then
				sesi.denahDibaca = true
				sorotTargetAula(nil)
				prDenah.ActionText = "Lihat Ulang Denah"
				sinkronkanToolRombongan()
				aturPromptGeneratorAktif(true)
				bukaPintuBesiLabirin()
				for _, anggota in ipairs(daftarAktif()) do
					remoteCerita:FireClient(anggota, "tahap1_benturan_denah")
					remoteCerita:FireClient(anggota, "tahap1_dapat_denah")
				end
				task.delay(0.7, function()
					if not (klon and klon.Parent) then return end
					if kirimMonologSemua then
						kirimMonologSemua("Pintu besi labirin terbuka! Nyalakan 6 generator di bawah sini agar akses Bengkel B-03 terbuka — ambil Modul Relai di sana untuk memperbaiki ujung menara atas.")
					end
					kirimObjektifSemua("✓ Temukan denah ruang servis (Selesai)")
					task.delay(3.5, function()
						if klon and klon.Parent and sesi.jumlahGeneratorNyala == 0 then
							kirimObjektifSemua("Nyalakan 6 generator (0/6) untuk membuka Bengkel B-03.")
						end
					end)
				end)
			end
		end)
	end

	-- Helper paksa keluar dari lemari/ceruk persembunyian (dipakai saat transisi paksa Mabar, tertangkap, atau disconnect)
	sesi.keluarkanPaksaDariSembunyi = function(pemain, tanpaTeleportKeluar)
		local infoS = sesi.pemainSembunyi and sesi.pemainSembunyi[pemain]
		if not infoS then return end
		sesi.pemainSembunyi[pemain] = nil
		if infoS.lemariMdl and sesi.lemariDipakai and sesi.lemariDipakai[infoS.lemariMdl] == pemain then
			sesi.lemariDipakai[infoS.lemariMdl] = nil
		end
		if infoS.spot == "lemari" and infoS.lemariMdl and infoS.lookOffset and klon and klon.Parent then
			animasikanPintuLemari(infoS.lemariMdl, infoS.lookOffset, false, 0.22)
		end
		if pemain and pemain.Parent == Players then
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.Anchored = false
				if not tanpaTeleportKeluar and infoS.keluarCF then
					hrp.CFrame = infoS.keluarCF
				end
			end
			if hum then
				hum.WalkSpeed = 16
				hum.JumpPower = 50
				hum.JumpHeight = 7.2
			end
			remoteCerita:FireClient(pemain, "tahap1_sembunyi_keluar", {
				exitCF = (infoS.keluarCF or CFrame.new()) + Vector3.new(0, 1.5, 0),
			})
		end
	end

	-- Handler Remote dari Klien untuk Gembok Angka Pengawas, Hidup Lagi 15 Robux, & Kembali ke Lobi
	local connRemoteTahap1 = nil
	connRemoteTahap1 = remoteCerita.OnServerEvent:Connect(function(pemain, aksi, arg)
		if not (klon and klon.Parent) or not adalahAnggotaSesi(pemain) then return end
		if aksi == "mati_beli_hidup_lagi" then
			if not sesi.pemainMatiKejar[pemain] then return end
			local okRev, RevSvc = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService")) end)
			if okRev and RevSvc and RevSvc.mintaBeliHidupLagi then
				local ok, status = RevSvc.mintaBeliHidupLagi(pemain)
				if status == "studio_sim" then
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Mode Studio Test: simulasi Hidup Lagi (15 Robux) berhasil!")
				elseif not ok and status == "belum_diatur" then
					remoteCerita:FireClient(pemain, "tahap1_info_geledah", "Produk 15 Robux belum diisi di ReviveMonetisasiService.")
				end
			end
			return
		elseif aksi == "mati_kembali_lobi" then
			if not sesi.pemainMatiKejar[pemain] then return end
			local okPosMati, PosSvcMati = pcall(function()
				return require(game:GetService("ServerScriptService"):WaitForChild("PosKM20StoryService"))
			end)
			if okPosMati and PosSvcMati and PosSvcMati.kunciDanBersihkanInventarisKembaliLobi then
				if not PosSvcMati.kunciDanBersihkanInventarisKembaliLobi(pemain) then
					return
				end
			end
			sesi.pemainMatiKejar[pemain] = nil
			if connPenontonChar[pemain] then
				connPenontonChar[pemain]:Disconnect()
				connPenontonChar[pemain] = nil
			end
			local okRev, RevSvc = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ReviveMonetisasiService")) end)
			if okRev and RevSvc and RevSvc.hapusCallback then RevSvc.hapusCallback(pemain) end
			pemain:SetAttribute("SedangMenonton", false)
			pemain:SetAttribute("SprintTakTerbatas", false)
			pemain:SetAttribute("PunyaSenter", nil)
			pemain:SetAttribute("PunyaKertasKode", nil)
			pemain:SetAttribute("PunyaKertasKodeRombongan", nil)
			pemain:SetAttribute("DalamRombongan", nil)
			pemain:SetAttribute("ModePantauAdmin", false)
			if _G.BebaskanPemainDariKeberangkatan then
				pcall(_G.BebaskanPemainDariKeberangkatan, pemain)
			end
			if okPosMati and PosSvcMati and PosSvcMati.keluarkanPemainDariSesi then
				pcall(PosSvcMati.keluarkanPemainDariSesi, pemain)
			end
			local okChat, ChatSvc = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("ChatSesiService")) end)
			if okChat and ChatSvc and ChatSvc.kembalikanKeLobi then
				pcall(ChatSvc.kembalikanKeLobi, pemain)
			end
			-- Jika tidak ada lagi pemain aktif yang hidup di sesi ini, hentikan setan
			if #daftarTemanHidup() == 0 then
				matikanBeguAula()
				if sesi.matikanBeguLabirin then sesi.matikanBeguLabirin() end
				if sesi.hentikanKejarPelarian then sesi.hentikanKejarPelarian(false) end
			end
			if _G.TeleportKembaliKeLobi and _G.TeleportKembaliKeLobi(pemain) then
				return
			end
			local remStatus = ReplicatedStorage:FindFirstChild("HorrorRemotes") and ReplicatedStorage.HorrorRemotes:FindFirstChild("StatusKeberangkatan")
			remoteCerita:FireClient(pemain, "tahap1_tutup_layar_mati")
			remoteCerita:FireClient(pemain, "tahap1_spectate_selesai")
			remoteCerita:FireClient(pemain, "bab9_kembali_lobi")
			if remStatus then remStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" }) end
			pcall(function() pemain:LoadCharacter() end)
			if okPosMati and PosSvcMati and PosSvcMati.pulihkanInventarisKembaliLobi then
				pcall(PosSvcMati.pulihkanInventarisKembaliLobi, pemain)
			end
			task.delay(0.45, function()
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
					if humL then humL.PlatformStand = false; humL.WalkSpeed = 12 end
					remoteCerita:FireClient(pemain, "bab9_kembali_lobi")
					if remStatus then remStatus:FireClient(pemain, { jenis = "reset_lobi_penuh" }) end
				end
			end)
			return
		end
		if aksi == "cek_kode_pengawas" then
			if sesi.ruangPengawasTerbuka or not sesi.ruangArsipTerbuka or not sesi.gambarPipaDibaca then return end
			local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
			local daunRP = rPengawas and rPengawas:FindFirstChild("DaunPintuPengawas", true)
			if not hrp or (daunRP and (hrp.Position - daunRP.Position).Magnitude > 18) then return end

			if tostring(arg or "") == KODE_PENGAWAS then
				sesi.ruangPengawasTerbuka = true -- Mutex sinkron!
				aturPromptSembunyiAula(false)
				if prGembokRP then prGembokRP.Enabled = false end
				aturPromptPipa(false)
				for _, anggota in ipairs(daftarAktif()) do
					remoteCerita:FireClient(anggota, "tahap1_gembok_pengawas_benar")
				end
				bukaGembokDanPintu(rPengawas:FindFirstChild("GembokAngkaPengawas"), rPengawas:FindFirstChild("PintuPengawasModel"), 95)
				if prDenah then prDenah.Enabled = true end
				if prPintuBesi and prPintuBesi:IsA("ProximityPrompt") then prPintuBesi.Enabled = true end
				kirimObjektifSemua("Ambil denah ruang servis di meja Ruang Pengawas.")
			else
				remoteCerita:FireClient(pemain, "tahap1_gembok_pengawas_salah")
			end
		elseif aksi == "selesai_soket_gen2" then
			if sesi.soketGen2Selesai or not sesi.saringanGen2Bersih then return end
			sesi.soketGen2Selesai = true
			if prSoketKabel and prSoketKabel:IsA("ProximityPrompt") then prSoketKabel.Enabled = false end
			if labirin then
				local g2 = labirin:FindFirstChild("Generator2")
				local prG2 = g2 and g2:FindFirstChild("PromptNyalakanGenerator", true)
				if prG2 and prG2:IsA("ProximityPrompt") and not sesi.generatorNyala[2] then
					prG2.Enabled = true
				end
			end
			for _, anggota in ipairs(daftarAktif()) do
				remoteCerita:FireClient(anggota, "tahap1_soket_kabel_selesai")
				remoteCerita:FireClient(anggota, "tahap1_sfx", "pasang_besi")
			end
			if kirimMonologSemua then
				kirimMonologSemua("Semua kabel cocok! Sekarang nyalakan Generator 2.")
			end
			if not sesi.generatorNyala[2] then
				kirimObjektifSemua("Perbaiki Generator 2 sampai 100%.")
			end
		elseif aksi == "keluar_sembunyi" then
			local infoS = sesi.pemainSembunyi[pemain]
			if not infoS or infoS.sedangKeluar then return end
			infoS.sedangKeluar = true

			local punyaPintu = (infoS.spot == "lemari" and infoS.lemariMdl and infoS.lookOffset)
			if punyaPintu then
				animasikanPintuLemari(infoS.lemariMdl, infoS.lookOffset, true, 0.30)
			end
			remoteCerita:FireClient(pemain, "tahap1_sfx", "buka_lemari")
			remoteCerita:FireClient(pemain, "tahap1_sembunyi_keluar", {
				exitCF = infoS.keluarCF + Vector3.new(0, 1.5, 0),
			})

			task.delay(punyaPintu and 0.34 or 0.12, function()
				if not (klon and klon.Parent) then return end
				if infoS.lemariMdl and sesi.lemariDipakai and sesi.lemariDipakai[infoS.lemariMdl] == pemain then
					sesi.lemariDipakai[infoS.lemariMdl] = nil
				end
				sesi.pemainSembunyi[pemain] = nil
				local kar = pemain.Character
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.Anchored = false
					hrp.CFrame = infoS.keluarCF
				end
				if hum then
					hum.WalkSpeed = 16
					hum.JumpPower = 50
					hum.JumpHeight = 7.2
				end
				if punyaPintu then
					task.delay(0.18, function()
						if klon and klon.Parent then
							animasikanPintuLemari(infoS.lemariMdl, infoS.lookOffset, false, 0.34)
						end
					end)
				end
			end)
		elseif aksi == "berhenti_perbaiki_gen" then
			hentikanPerbaikanPemain(pemain)
		elseif aksi == "hasil_skillcheck_gen" and type(arg) == "table" then
			local idx = arg.gen
			if not idx or sesi.perbaikanAktif[pemain] ~= idx or sesi.generatorNyala[idx] then return end
			local hasil = arg.hasil
			if hasil == "great" then
				sesi.progresGen[idx] = math.min(100, (sesi.progresGen[idx] or 0) + 12)
				remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
				perbaruiTeksProgresGen(idx)
				for pAktif, gIdx in pairs(sesi.perbaikanAktif) do
					if gIdx == idx and pAktif.Parent == Players then
						remoteCerita:FireClient(pAktif, "tahap1_gen_progres", { gen = idx, progres = sesi.progresGen[idx] })
					end
				end
				if sesi.progresGen[idx] >= 100 then
					selesaikanGenerator(idx)
				end
			elseif hasil == "good" then
				sesi.progresGen[idx] = math.min(100, (sesi.progresGen[idx] or 0) + 5)
				remoteCerita:FireClient(pemain, "tahap1_sfx", "pasang_besi")
				perbaruiTeksProgresGen(idx)
				for pAktif, gIdx in pairs(sesi.perbaikanAktif) do
					if gIdx == idx and pAktif.Parent == Players then
						remoteCerita:FireClient(pAktif, "tahap1_gen_progres", { gen = idx, progres = sesi.progresGen[idx] })
					end
				end
				if sesi.progresGen[idx] >= 100 then
					selesaikanGenerator(idx)
				end
			else
				-- Meleset: reset progres ke 0%, keluar percikan ledakan aman (tanpa merusak objek), hentikan perbaikan (buka kunci agar bisa diklik cepat lagi), & pental sedikit pemain!
				sesi.progresGen[idx] = 0
				perbaruiTeksProgresGen(idx)
				local genMdl = labirin and labirin:FindFirstChild("Generator" .. idx)
				local bodyG = genMdl and (genMdl:FindFirstChild("BadanGenerator") or genMdl:FindFirstChildWhichIsA("BasePart"))
				local percikan = genMdl and genMdl:FindFirstChild("PercikanGagal", true)
				if percikan and percikan:IsA("ParticleEmitter") then
					percikan:Emit(75)
				end
				if bodyG and bodyG:IsA("BasePart") then
					local exp = Instance.new("Explosion")
					exp.BlastRadius = 0
					exp.BlastPressure = 0
					exp.DestroyJointRadiusPercent = 0
					exp.ExplosionType = Enum.ExplosionType.NoCraters
					exp.Position = bodyG.Position + Vector3.new(0, 1.3, 0)
					exp.Parent = genMdl

					local plFlash = Instance.new("PointLight")
					plFlash.Color = Color3.fromRGB(255, 165, 58)
					plFlash.Brightness = 4.5
					plFlash.Range = 20
					plFlash.Shadows = false
					plFlash.Parent = bodyG
					local twFlash = TweenService:Create(plFlash, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0, Range = 4 })
					twFlash.Completed:Connect(function()
						if plFlash and plFlash.Parent then plFlash:Destroy() end
					end)
					twFlash:Play()
				end
				for _, anggota in ipairs(daftarAktif()) do
					remoteCerita:FireClient(anggota, "tahap1_sfx", "ledakan_gen")
				end
				if sesi.tarikBeguLabirinKeGen then
					sesi.tarikBeguLabirinKeGen(idx)
				end
				hentikanPerbaikanPemain(pemain)
				remoteCerita:FireClient(pemain, "tahap1_gen_ledakan", {
					gen = idx,
					origin = bodyG and bodyG.Position or nil,
				})
			end
		end
	end)
	if klon then
		klon.Destroying:Connect(function()
			if connRemoteTahap1 then
				connRemoteTahap1:Disconnect()
				connRemoteTahap1 = nil
			end
		end)
	end

	-- =====================================================================
	-- BAB 16: BENGKEL B-03 (MODUL RELAI), TUTUP CABANG LABIRIN & NAIK SUMUR
	-- =====================================================================
	local bengkelB03 = labirin and labirin:FindFirstChild("BengkelB03")
	local modulRelaiMdl = bengkelB03 and bengkelB03:FindFirstChild("ModulRelaiB03")
	local prAmbilRelai = modulRelaiMdl and modulRelaiMdl:FindFirstChild("PromptAmbilModulRelai", true)
	local penutupFolder = labirin and labirin:FindFirstChild("PenutupJalurBalik")
	local tbt = bawah and bawah:FindFirstChild("TanggaBawahTanah")
	local dasarSumur = tbt and tbt:FindFirstChild("LantaiDasarSumur")
	local prNaikSumur = dasarSumur and dasarSumur:FindFirstChild("PromptNaikSumur", true)
	sesi.sedangNaikSumur = sesi.sedangNaikSumur or {}

	local function aturPenutupJalurBalik(tutup, pakaiTween)
		if penutupFolder then
			for _, p in ipairs(penutupFolder:GetDescendants()) do
				if p:IsA("BasePart") then
					local closedY = p:GetAttribute("ClosedY") or -13.9
					local openY = p:GetAttribute("OpenY") or (closedY + 14.5)
					local _, rx, ry, rz = 0, 0, 0, 0
					local rotCF = p.CFrame - p.CFrame.Position
					if tutup then
						p.CanCollide = true
						p.Transparency = 0
						local targetCF = CFrame.new(p.Position.X, closedY, p.Position.Z) * rotCF
						if pakaiTween then
							p.CFrame = CFrame.new(p.Position.X, openY, p.Position.Z) * rotCF
							TweenService:Create(p, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								CFrame = targetCF,
							}):Play()
						else
							p.CFrame = targetCF
						end
					else
						p.CanCollide = false
						p.Transparency = 1
						p.CFrame = CFrame.new(p.Position.X, openY, p.Position.Z) * rotCF
					end
				end
			end
		end
		-- Mabar safety: jika ada rekan yang masih berada di cabang samping saat batu menutup, pindahkan ke jalur pulang utama (dekat Bengkel B-03)
		if tutup and labirin then
			local l11 = labirin:FindFirstChild("Lantai_11_3", true)
			local l0 = labirin:FindFirstChild("Lantai_0_0", true)
			if l11 and l0 then
				local jalurSah = {
					["12,3"]=true,["11,3"]=true,["11,2"]=true,["10,2"]=true,["9,2"]=true,["9,1"]=true,
					["8,1"]=true,["7,1"]=true,["6,1"]=true,["6,0"]=true,["5,0"]=true,["4,0"]=true,
					["3,0"]=true,["2,0"]=true,["1,0"]=true,["0,0"]=true,
				}
				local baseX, baseZ = l0.Position.X, l0.Position.Z
				for _, anggota in ipairs(daftarAktif()) do
					local kar = anggota.Character
					local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
					local hum = kar and kar:FindFirstChildOfClass("Humanoid")
					if hrp and hum and hum.Health > 0 and hrp.Position.X >= baseX - 6.0 and hrp.Position.Y < -5.5 then
						local gx = math.floor((hrp.Position.X - baseX) / 12 + 0.5)
						local gz = math.floor((hrp.Position.Z - baseZ) / 12 + 0.5)
						if gx >= 0 and gx <= 12 and gz >= -6 and gz <= 3 and not jalurSah[gx .. "," .. gz] then
							hrp.CFrame = CFrame.new(l11.Position + Vector3.new(0, 3.8, 0))
						end
					end
				end
			end
		end
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_tutup_labirin_pulang", tutup == true)
		end
	end

	if prAmbilRelai and prAmbilRelai:IsA("ProximityPrompt") then
		prAmbilRelai.Enabled = false
	end
	if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then
		prNaikSumur.ObjectText = "Tangga Sumur Bawah Tanah"
		prNaikSumur.ActionText = "Naik ke Halaman Menara"
		prNaikSumur.Enabled = false
	end
	aturPenutupJalurBalik(false, false)

	local function aturVisualModulRelaiB03(tampil)
		if not modulRelaiMdl then return end
		for _, d in ipairs(modulRelaiMdl:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Transparency = tampil and 0 or 1
				d.CanCollide = tampil
			elseif d:IsA("PointLight") then
				d.Enabled = tampil
			elseif d:IsA("SurfaceGui") then
				d.Enabled = tampil
			end
		end
	end

	function sesi.aktifkanAksesModulRelai()
		if (sesi.jumlahGeneratorNyala or 0) < 6 then return end
		aturPromptSembunyiAula(false)
		aturPromptSembunyiLabirin(false)
		if sesi.matikanBeguLabirin then
			sesi.matikanBeguLabirin()
		end
		local l11Rev = labirin and labirin:FindFirstChild("Lantai_11_3", true)
		local cfReviveGen = l11Rev and CFrame.lookAt(
			Vector3.new(l11Rev.Position.X, l11Rev.Position.Y + l11Rev.Size.Y * 0.5 + 3.4, l11Rev.Position.Z),
			Vector3.new(l11Rev.Position.X + 12, l11Rev.Position.Y + l11Rev.Size.Y * 0.5 + 3.4, l11Rev.Position.Z)
		) or nil
		bangkitkanSemuaPenonton(cfReviveGen, "6/6 generator aktif! Rekan yang tumbang kembali bergabung menuju Bengkel B-03.")
		local payloadRelai = buatPayloadStatusPetaGen(sesi.jumlahGeneratorNyala or 6)
		payloadRelai.relaiTerbuka = true
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_status_peta_gen", payloadRelai)
		end
		if not sesi.modulRelaiDiambil then
			aturVisualModulRelaiB03(true)
			aturPenutupJalurBalik(false, false)
			if prAmbilRelai and prAmbilRelai:IsA("ProximityPrompt") then
				prAmbilRelai.ObjectText = "Modul Relai B-03"
				prAmbilRelai.ActionText = "Ambil Modul Relai"
				prAmbilRelai.Enabled = true
			end
			if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then
				prNaikSumur.Enabled = false
			end
		else
			aturVisualModulRelaiB03(false)
			aturPenutupJalurBalik(true, false)
			bukaKembaliPintuPengawas(false)
			if prAmbilRelai and prAmbilRelai:IsA("ProximityPrompt") then prAmbilRelai.Enabled = false end
			if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then prNaikSumur.Enabled = true end
			for _, anggota in ipairs(daftarAktif()) do
				anggota:SetAttribute("SprintTakTerbatas", true)
				remoteCerita:FireClient(anggota, "buka_sumur_untuk_naik")
			end
		end
	end

	-- =====================================================================
	-- PATROLI & KEJAR BEGU GANJANG DI LABIRIN SELAMA MISI 6 GENERATOR (BAB 14-15)
	-- =====================================================================
	local connBeguLabirin = nil
	local beguLabirinAktif = nil

	local function matikanBeguLabirin(pakaiEfekAsap)
		sesi.beguLabirinAktif = false
		sesi.tarikBeguLabirinKeGen = nil
		if connBeguLabirin then
			connBeguLabirin:Disconnect()
			connBeguLabirin = nil
		end
		local posTerakhir = nil
		if beguLabirinAktif and beguLabirinAktif.Parent then
			posTerakhir = beguLabirinAktif:GetPivot().Position
			beguLabirinAktif:Destroy()
		end
		beguLabirinAktif = nil
		-- Sapu bersih seluruh instance BeguGanjangAula yang tersisa di ruang bawah tanah/labirin agar tidak ada satupun yang tertinggal!
		if rbt and rbt.Parent then
			for _, desc in ipairs(rbt:GetDescendants()) do
				if desc:IsA("Model") and desc.Name == "BeguGanjangAula" then
					if not posTerakhir then posTerakhir = desc:GetPivot().Position end
					desc:Destroy()
				end
			end
		end
		if pakaiEfekAsap and posTerakhir and rbt and rbt.Parent then
			local burstPart = Instance.new("Part")
			burstPart.Name = "AsapHilangBeguLabirin"
			burstPart.Anchored = true
			burstPart.CanCollide = false
			burstPart.CanQuery = false
			burstPart.CanTouch = false
			burstPart.Transparency = 1
			burstPart.Size = Vector3.new(3, 8, 3)
			burstPart.CFrame = CFrame.new(posTerakhir + Vector3.new(0, 3.0, 0))
			burstPart.Parent = rbt
			local pe = Instance.new("ParticleEmitter", burstPart)
			pe.Color = ColorSequence.new(Color3.fromRGB(16, 10, 12), Color3.fromRGB(120, 16, 16))
			pe.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 3.0),
				NumberSequenceKeypoint.new(0.5, 6.2),
				NumberSequenceKeypoint.new(1, 9.0),
			})
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})
			pe.Lifetime = NumberRange.new(0.8, 1.4)
			pe.Speed = NumberRange.new(3, 8)
			pe.SpreadAngle = Vector2.new(180, 180)
			pe.Rate = 0
			pe:Emit(45)
			game:GetService("Debris"):AddItem(burstPart, 2.2)
		end
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "tahap1_begu_status", { mode = "off" })
		end
	end
	sesi.matikanBeguLabirin = matikanBeguLabirin

	local function mulaiBeguLabirinGenerator()
		if sesi.beguLabirinAktif or (sesi.jumlahGeneratorNyala or 0) >= 6 or sesi.modulRelaiDiambil or sesi.kejarPelarianAktif then
			return
		end
		if not labirin then return end
		local templateBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
		local l0 = labirin:FindFirstChild("Lantai_0_0", true)
		if not (templateBegu and l0) then return end

		matikanBeguAula()
		matikanBeguLabirin()
		local oldBegu = rbt and rbt:FindFirstChild("BeguGanjangAula", true)
		if oldBegu then oldBegu:Destroy() end

		-- 1) Bangun graf 97 sel labirin berbasis dinding aktual (kecuali Bengkel B-03 sel 12_3 yang masih terkunci)
		local selMap = {}
		local selList = {}
		local dindingSet = {}
		local minX, maxX, minZ, maxZ = 1e9, -1e9, 1e9, -1e9
		for _, d in ipairs(labirin:GetDescendants()) do
			if d:IsA("BasePart") then
				local sx, sz = string.match(d.Name, "^Lantai_(%-?%d+)_(%-?%d+)$")
				if sx and sz then
					local gx, gz = tonumber(sx), tonumber(sz)
					local k = gx .. "_" .. gz
					if k ~= "12_3" then
						selMap[k] = { key = k, gx = gx, gz = gz, pos = d.Position }
						table.insert(selList, k)
						if d.Position.X < minX then minX = d.Position.X end
						if d.Position.X > maxX then maxX = d.Position.X end
						if d.Position.Z < minZ then minZ = d.Position.Z end
						if d.Position.Z > maxZ then maxZ = d.Position.Z end
					end
				else
					local arah, wx, wz = string.match(d.Name, "^Dinding([NSEW])_(%-?%d+)_(%-?%d+)$")
					if arah and wx and wz then
						dindingSet[arah .. "_" .. tonumber(wx) .. "_" .. tonumber(wz)] = true
					end
				end
			end
		end
		if #selList < 8 then return end

		local dirsGrid = {
			{ dx = 0, dz = -1, w1 = "N", w2 = "S" },
			{ dx = 0, dz =  1, w1 = "S", w2 = "N" },
			{ dx = 1, dz =  0, w1 = "E", w2 = "W" },
			{ dx = -1, dz = 0, w1 = "W", w2 = "E" },
		}
		local adj = {}
		for k, info in pairs(selMap) do
			adj[k] = {}
			for _, dir in ipairs(dirsGrid) do
				local nx, nz = info.gx + dir.dx, info.gz + dir.dz
				local nk = nx .. "_" .. nz
				if selMap[nk] then
					local terhalang = dindingSet[dir.w1 .. "_" .. info.gx .. "_" .. info.gz]
						or dindingSet[dir.w2 .. "_" .. nx .. "_" .. nz]
					if not terhalang then
						table.insert(adj[k], nk)
					end
				end
			end
		end

		local genCellKeys = {
			[1] = "0_-6",
			[2] = "5_-6",
			[3] = "3_-1",
			[4] = "12_-6",
			[5] = "12_0",
			[6] = "6_3",
		}

		local function cariSelTerdekat(pos)
			local bestK, bestD = "0_0", 1e9
			for k, info in pairs(selMap) do
				local dd = Vector3.new(pos.X - info.pos.X, 0, pos.Z - info.pos.Z).Magnitude
				if dd < bestD then bestD = dd; bestK = k end
			end
			return bestK
		end

		local function cariJalurBFS(startK, goalK)
			if not (selMap[startK] and selMap[goalK]) then return {} end
			if startK == goalK then return { goalK } end
			local parent = { [startK] = false }
			local q = { startK }
			local head = 1
			local found = false
			while head <= #q do
				local cur = q[head]; head += 1
				if cur == goalK then found = true; break end
				for _, nxt in ipairs(adj[cur] or {}) do
					if parent[nxt] == nil then
						parent[nxt] = cur
						table.insert(q, nxt)
					end
				end
			end
			if not found then return {} end
			local rev = {}
			local step = goalK
			while step and step ~= startK do
				table.insert(rev, step)
				step = parent[step]
			end
			local path = {}
			for i = #rev, 1, -1 do
				table.insert(path, rev[i])
			end
			return path
		end

		-- 2) Siapkan klon Begu Ganjang (tinggi 10.6 stud agar mulus di bawah plafon labirin 12.6 stud)
		local floorY = l0.Position.Y + l0.Size.Y * 0.5
		templateBegu.PrimaryPart = nil
		local bg = templateBegu:Clone()
		bg.Name = "BeguGanjangAula"
		bg.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local rootPartBg = bg:FindFirstChild("RootPart")
		if rootPartBg and rootPartBg:IsA("BasePart") then
			bg.PrimaryPart = rootPartBg
		else
			bg.PrimaryPart = nil
		end

		local isRealistis = (bg:GetAttribute("IsR15Realistis") == true)
		local tubuhMesh = bg:FindFirstChild("BeguGanjang_Tubuh")
		local targetHeight = 10.6
		if isRealistis then
			local _, sz0 = bg:GetBoundingBox()
			if sz0.Y > 0.1 then bg:ScaleTo(bg:GetScale() * (targetHeight / sz0.Y)) end
		elseif tubuhMesh and tubuhMesh:IsA("BasePart") and tubuhMesh.Size.Y > 0.1 then
			bg:ScaleTo(bg:GetScale() * (targetHeight / tubuhMesh.Size.Y))
		end

		local minFootY
		if (not isRealistis) and tubuhMesh and tubuhMesh:IsA("BasePart") then
			minFootY = tubuhMesh.Position.Y - tubuhMesh.Size.Y * 0.5
		else
			local cf1, sz1 = bg:GetBoundingBox()
			minFootY = cf1.Position.Y - sz1.Y * 0.5
		end
		local pivotY = floorY - (minFootY - bg:GetPivot().Position.Y) - 0.05

		for _, d in ipairs(bg:GetDescendants()) do
			if d:IsA("BasePart") then
				local isRoot = (d.Name == "RootPart" or d.Name == "RootPivot" or d.Name == "HumanoidRootPart")
				local isHiddenHead = (d.Name == "Head" and d:FindFirstChild("KepalaRealistisBegu") ~= nil)
				local isHiddenHand = ((d.Name == "LeftHand" or d.Name == "RightHand") and d:FindFirstChild("TanganRealistisBegu") ~= nil)
				d.Transparency = (isRoot or isHiddenHead or isHiddenHand) and 1 or 0
				d.Anchored = isRoot
				d.Massless = not isRoot
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = isRealistis and (not isRoot) and (not isHiddenHead) and (not isHiddenHand)
			end
		end

		local hlBeguList = {}
		local function pasangHighlight(target, warna, transFill)
			if not target then return end
			local hl = Instance.new("Highlight")
			hl.Name = "AuraShadowHighlight"
			hl.Adornee = target
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.FillColor = warna
			hl.FillTransparency = transFill
			hl.OutlineColor = Color3.fromRGB(190, 14, 14)
			hl.OutlineTransparency = 1
			hl.Parent = target
			table.insert(hlBeguList, hl)
		end
		if isRealistis then
			pasangHighlight(bg, Color3.fromRGB(20, 4, 4), 1.0)
		else
			pasangHighlight(bg:FindFirstChild("BeguGanjang_Tubuh"), Color3.fromRGB(2, 2, 4), 0.28)
			pasangHighlight(bg:FindFirstChild("BeguGanjang_Rambut"), Color3.fromRGB(2, 2, 4), 0.28)
		end

		local mataPart = bg:FindFirstChild("BeguGanjang_Mata")
		local plMataRef = nil
		if mataPart and mataPart:IsA("BasePart") then
			local plMata = Instance.new("PointLight", mataPart)
			plMata.Name = "PendarMataBeguGanjang"
			plMata.Color = Color3.fromRGB(255, 28, 24)
			plMata.Brightness = 2.0
			plMata.Range = 4.2
			plMata.Shadows = false
			plMataRef = plMata
		end

		local auraHolder = Instance.new("Part")
		auraHolder.Name = "AuraBeguLabirin"
		auraHolder.Size = Vector3.new(1, 1, 1)
		auraHolder.Transparency = 1
		auraHolder.Anchored = true
		auraHolder.CanCollide = false
		auraHolder.CanTouch = false
		auraHolder.CanQuery = false
		auraHolder.Parent = bg

		local plMerahKejar = Instance.new("PointLight", auraHolder)
		plMerahKejar.Name = "CahayaKejarMerah"
		plMerahKejar.Color = Color3.fromRGB(245, 22, 18)
		plMerahKejar.Brightness = 0
		plMerahKejar.Range = 36
		plMerahKejar.Shadows = false

		local plRim = Instance.new("PointLight", auraHolder)
		plRim.Name = "CahayaSiluetBegu"
		plRim.Color = Color3.fromRGB(120, 138, 168)
		plRim.Brightness = 0.28
		plRim.Range = 18
		plRim.Shadows = false

		local rngLab = Random.new(math.floor(os.clock() * 1000) + 77)
		local function pilihSelJauhDariSemuaPemain(posEkstra)
			local posList = {}
			if typeof(posEkstra) == "Vector3" then table.insert(posList, posEkstra) end
			for _, pl in ipairs(daftarAktif()) do
				local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if hrp then table.insert(posList, hrp.Position) end
			end
			local skor = {}
			for _, k in ipairs(selList) do
				local p = selMap[k].pos
				local minD = 1e9
				for _, pp in ipairs(posList) do
					local dd = Vector3.new(p.X - pp.X, 0, p.Z - pp.Z).Magnitude
					if dd < minD then minD = dd end
				end
				table.insert(skor, { k = k, minD = minD })
			end
			table.sort(skor, function(a, b) return a.minD > b.minD end)
			local kandidat = {}
			for _, item in ipairs(skor) do
				if item.minD >= 55 then table.insert(kandidat, item.k) end
			end
			if #kandidat < 3 then
				kandidat = {}
				for i = 1, math.min(6, #skor) do table.insert(kandidat, skor[i].k) end
			end
			return kandidat[rngLab:NextInteger(1, #kandidat)]
		end

		local function adalahDiDalamLabirin(pos)
			return pos.X >= (minX - 5.5) and pos.X <= (maxX + 6.5)
				and pos.Z >= (minZ - 6.5) and pos.Z <= (maxZ + 6.5)
				and pos.Y < (floorY + 14.5)
		end

		local startKey = pilihSelJauhDariSemuaPemain(l0.Position)
		local curPos = Vector3.new(selMap[startKey].pos.X, pivotY, selMap[startKey].pos.Z)
		local curLook = Vector3.new(-1, 0, 0)

		sesi.beguLabirinAktif = true
		bg:SetAttribute("BeguMode", "patrol")
		bg:SetAttribute("BeguSpeed", 8.2)
		bg:PivotTo(CFrame.lookAt(curPos, curPos + curLook))
		auraHolder.CFrame = CFrame.new(curPos.X, floorY + 4.4, curPos.Z)
		bg.Parent = labirin
		beguLabirinAktif = bg

		local KECEPATAN_PATROLI_LAB = 8.2
		local KECEPATAN_SELIDIK_LEDAKAN_LAB = 9.8
		local KECEPATAN_KEJAR_LAB = 11.5
		local KECEPATAN_KEJAR_LAB_SPRINT = 13.8

		local mode = "patrol"
		local targetKejar = nil
		local posisiTerakhirTerlihat = nil
		local selTerakhirTerlihat = nil
		local hilangPandangSejak = 0
		local waktuTerakhirTargetSprint = 0
		local lihatTimer = {}
		local lastDetectCheck = 0
		local lastChasePathCheck = 0
		local jedaSerangSampai = 0
		local waktuMulaiDeteksi = os.clock() + 2.0
		local curPath = {}
		local curPathIdx = 1
		local waktuKunjungSel = { [startKey] = os.clock() }
		local antreanPatroliGen = {}
		local sedangMenujuLedakan = false

		-- Status diam sejenak melihat kanan-kiri lalu mayoritas lanjut menyisir lorong generator!
		local sedangDiamTengok = false
		local mulaiTengok = 0
		local durasiTengok = 0.70
		local arahDasarTengok = curLook
		local arahKananKiri = 1
		local langkahSejakTengok = 0
		local targetLangkahTengok = rngLab:NextInteger(7, 10)
		local cooldownTengokSampai = os.clock() + 5.5

		local function cariJalurBFSHindariAwal(startK, goalK, hindariK)
			if not (selMap[startK] and selMap[goalK]) then return {} end
			if startK == goalK then return { goalK } end
			local parent = { [startK] = false }
			if hindariK and hindariK ~= startK and hindariK ~= goalK then
				parent[hindariK] = false
			end
			local q = { startK }
			local head = 1
			local found = false
			while head <= #q do
				local cur = q[head]; head += 1
				if cur == goalK then found = true; break end
				for _, nxt in ipairs(adj[cur] or {}) do
					if parent[nxt] == nil then
						parent[nxt] = cur
						table.insert(q, nxt)
					end
				end
			end
			if not found then
				return cariJalurBFS(startK, goalK)
			end
			local rev = {}
			local step = goalK
			while step and step ~= startK do
				table.insert(rev, step)
				step = parent[step]
			end
			local path = {}
			for i = #rev, 1, -1 do
				table.insert(path, rev[i])
			end
			return path
		end

		local function isiUlangAntreanGen(hindariKey)
			table.clear(antreanPatroliGen)
			local listGen = {}
			for gIdx = 1, 6 do
				local gk = genCellKeys[gIdx]
				if gk and selMap[gk] and not (sesi.generatorNyala and sesi.generatorNyala[gIdx]) and gk ~= hindariKey then
					table.insert(listGen, gk)
				end
			end
			if #listGen == 0 then
				for gIdx = 1, 6 do
					local gk = genCellKeys[gIdx]
					if gk and selMap[gk] and gk ~= hindariKey then
						table.insert(listGen, gk)
					end
				end
			end
			for i = #listGen, 2, -1 do
				local j = rngLab:NextInteger(1, i)
				listGen[i], listGen[j] = listGen[j], listGen[i]
			end
			for _, gk in ipairs(listGen) do
				table.insert(antreanPatroliGen, gk)
			end
		end

		local function pilihJalurPatroliBaru(dariKey, langkahPertamaOpsional)
			sedangMenujuLedakan = false
			local asalBFS = (langkahPertamaOpsional and selMap[langkahPertamaOpsional]) and langkahPertamaOpsional or dariKey
			local dirAwal = nil
			if langkahPertamaOpsional and selMap[langkahPertamaOpsional] and selMap[dariKey] then
				local dv = selMap[langkahPertamaOpsional].pos - selMap[dariKey].pos
				local dh = Vector3.new(dv.X, 0, dv.Z)
				if dh.Magnitude > 0.1 then dirAwal = dh.Unit end
			end

			-- Prioritaskan menyapu SELURUH 6 lorong generator secara merata lewat antrean teracak (80%), sesekali lewat koridor jauh acak (20%)!
			local targetKey = nil
			if rngLab:NextNumber() < 0.80 then
				if #antreanPatroliGen == 0 then
					isiUlangAntreanGen(dariKey)
				end
				while #antreanPatroliGen > 0 do
					local cand = table.remove(antreanPatroliGen, 1)
					if cand ~= dariKey and cand ~= asalBFS and selMap[cand] then
						targetKey = cand
						break
					end
				end
			end

			if not targetKey then
				local skorSel = {}
				for _, k in ipairs(selList) do
					if k ~= dariKey and k ~= asalBFS then
						local p = selMap[k].pos
						local d = Vector3.new(p.X - selMap[asalBFS].pos.X, 0, p.Z - selMap[asalBFS].pos.Z).Magnitude
						if d >= 22 then
							local cocokArah = true
							if dirAwal then
								local toK = Vector3.new(p.X - selMap[dariKey].pos.X, 0, p.Z - selMap[dariKey].pos.Z)
								if toK.Magnitude > 0.1 and toK.Unit:Dot(dirAwal) < -0.15 then
									cocokArah = false
								end
							end
							table.insert(skorSel, { k = k, t = waktuKunjungSel[k] or 0, cocok = cocokArah })
						end
					end
				end

				local kandidat = {}
				if dirAwal then
					local cocokList = {}
					for _, item in ipairs(skorSel) do
						if item.cocok then table.insert(cocokList, item) end
					end
					if #cocokList >= 4 then
						skorSel = cocokList
					end
				end
				table.sort(skorSel, function(a, b) return a.t < b.t end)
				local ambilN = math.min(#skorSel, math.max(12, math.floor(#skorSel * 0.55)))
				for i = 1, ambilN do
					table.insert(kandidat, skorSel[i].k)
				end
				targetKey = (#kandidat > 0) and kandidat[rngLab:NextInteger(1, #kandidat)] or selList[rngLab:NextInteger(1, #selList)]
			end

			if langkahPertamaOpsional and selMap[langkahPertamaOpsional] then
				local sisa = cariJalurBFSHindariAwal(langkahPertamaOpsional, targetKey, dariKey)
				curPath = { langkahPertamaOpsional }
				for _, kStep in ipairs(sisa) do
					table.insert(curPath, kStep)
				end
			else
				curPath = cariJalurBFS(dariKey, targetKey)
			end
			curPathIdx = 1
		end

		pilihJalurPatroliBaru(startKey)

		sesi.tarikBeguLabirinKeGen = function(genIdx)
			if not (sesi.beguLabirinAktif and bg and bg.Parent) then return end
			local goalK = genCellKeys[genIdx]
			if not (goalK and selMap[goalK]) then return end
			if mode == "chase" then return end
			sedangDiamTengok = false
			sedangMenujuLedakan = true
			local fromK = cariSelTerdekat(curPos)
			local pathBaru = cariJalurBFS(fromK, goalK)
			if #pathBaru > 0 then
				curPath = pathBaru
				curPathIdx = 1
			end
			bg:SetAttribute("BeguSpeed", KECEPATAN_SELIDIK_LEDAKAN_LAB)
		end

		local function buatRaycastParamsLab()
			local excludeList = { bg }
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl.Character then table.insert(excludeList, pl.Character) end
			end
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.RespectCanCollide = true
			rp.FilterDescendantsInstances = excludeList
			return rp
		end

		local function cekGarisPandangLab(p, abaikanSudut)
			if not p or p.Parent ~= Players or sesi.pemainSembunyi[p] or sesi.pemainMatiKejar[p] or p:GetAttribute("AdminTakTerlihat") == true then
				return false, 999
			end
			if (not abaikanSudut) and os.clock() < (sesi.beguKebalSampai[p] or 0) then
				return false, 999
			end
			local kar = p.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or hum.Health <= 0 or not hrp then return false, 999 end
			if not adalahDiDalamLabirin(hrp.Position) then return false, 999 end

			local diffXZ = Vector3.new(hrp.Position.X - curPos.X, 0, hrp.Position.Z - curPos.Z)
			local dist = diffXZ.Magnitude
			local maxDist = abaikanSudut and 48 or 42
			if dist > maxDist then return false, dist end
			if not abaikanSudut then
				local dot = (dist > 0.05) and curLook:Dot(diffXZ.Unit) or 1
				if dot < -0.20 then return false, dist end
				if dist > 14.0 and dot < 0.25 then return false, dist end
			end

			local rp = buatRaycastParamsLab()
			local originMata = Vector3.new(curPos.X, floorY + 7.2, curPos.Z)
			local targetKepala = hrp.Position + Vector3.new(0, 1.6, 0)
			if workspace:Raycast(originMata, targetKepala - originMata, rp) == nil then
				return true, dist
			end
			local originDada = Vector3.new(curPos.X, floorY + 4.4, curPos.Z)
			local targetDada = hrp.Position + Vector3.new(0, 0.9, 0)
			if workspace:Raycast(originDada, targetDada - originDada, rp) == nil then
				return true, dist
			end
			return false, dist
		end

		local function ubahModeLab(modeBaru, spdBaru)
			if mode == modeBaru then return end
			mode = modeBaru
			if modeBaru == "chase" then
				sedangDiamTengok = false
			else
				waktuTerakhirTargetSprint = 0
			end
			bg:SetAttribute("BeguMode", modeBaru)
			bg:SetAttribute("BeguSpeed", spdBaru)
			if plMerahKejar and plMerahKejar.Parent then
				plMerahKejar.Brightness = (modeBaru == "chase") and 3.8 or 0
				plMerahKejar.Range = (modeBaru == "chase") and 38 or 18
			end
			if plRim and plRim.Parent then
				plRim.Color = (modeBaru == "chase") and Color3.fromRGB(255, 32, 24) or Color3.fromRGB(120, 138, 168)
				plRim.Brightness = (modeBaru == "chase") and 1.85 or 0.28
			end
			if plMataRef and plMataRef.Parent then
				plMataRef.Brightness = (modeBaru == "chase") and 3.8 or 2.0
				plMataRef.Range = (modeBaru == "chase") and 7.5 or 4.2
			end
			for _, hl in ipairs(hlBeguList) do
				if hl and hl.Parent then
					hl.OutlineTransparency = 1
				end
			end
			for _, p in ipairs(daftarAktif()) do
				remoteCerita:FireClient(p, "tahap1_begu_status", { mode = modeBaru })
			end
		end

		-- Titik kembali/revive saat mati di misi generator: awal Ruang Pengawas (ruang tempat ambil peta/denah labirin), menghadap pintu besi ke labirin
		local mejaRPRev = rPengawas and rPengawas:FindFirstChild("MejaPengawas")
		local posAwalRuangPeta = mejaRPRev
			and Vector3.new(mejaRPRev.Position.X, floorY + 3.4, l0.Position.Z)
			or Vector3.new(l0.Position.X - 20.5, floorY + 3.4, l0.Position.Z)
		local kembaliLabirinCF = CFrame.lookAt(
			posAwalRuangPeta,
			Vector3.new(l0.Position.X, floorY + 3.4, l0.Position.Z)
		)

		connBeguLabirin = RunService.Heartbeat:Connect(function(dt)
			if not (klon and klon.Parent and bg and bg.Parent)
				or not sesi.beguLabirinAktif
				or (sesi.jumlahGeneratorNyala or 0) >= 6
				or sesi.modulRelaiDiambil
				or sesi.kejarPelarianAktif
			then
				matikanBeguLabirin()
				return
			end
			dt = math.min(dt, 0.08)
			local now = os.clock()

			-- Jika seluruh pemain sedang mati (layar Kamu Mati), jeda gerakan setan
			if #daftarTemanHidup() == 0 then
				bg:SetAttribute("BeguSpeed", 0)
				return
			end

			-- 1) Deteksi pemain saat patroli
			if mode == "patrol" and now >= waktuMulaiDeteksi and (now - lastDetectCheck) >= 0.08 then
				local stepDt = math.min(0.25, now - lastDetectCheck)
				lastDetectCheck = now
				local bestTarget, bestDist = nil, 1e9
				for _, p in ipairs(daftarAktif()) do
					local terlihat, dist = cekGarisPandangLab(p, false)
					if terlihat then
						if dist <= 14.0 then
							lihatTimer[p] = 0.25
						else
							lihatTimer[p] = (lihatTimer[p] or 0) + stepDt
						end
						if lihatTimer[p] >= 0.10 and dist < bestDist then
							bestTarget = p
							bestDist = dist
						end
					else
						lihatTimer[p] = 0
					end
				end
				if bestTarget then
					targetKejar = bestTarget
					local bHrp = bestTarget.Character and bestTarget.Character:FindFirstChild("HumanoidRootPart")
					if bHrp then
						posisiTerakhirTerlihat = Vector3.new(bHrp.Position.X, pivotY, bHrp.Position.Z)
						selTerakhirTerlihat = cariSelTerdekat(bHrp.Position)
						curPath = cariJalurBFS(cariSelTerdekat(curPos), selTerakhirTerlihat)
						curPathIdx = 1
					end
					hilangPandangSejak = 0
					ubahModeLab("chase", KECEPATAN_KEJAR_LAB)
				end
			end

			-- 2) Tentukan tujuan gerak & kecepatan
			local moveGoal = curPos
			local speed = KECEPATAN_PATROLI_LAB

			if mode == "chase" then
				speed = KECEPATAN_KEJAR_LAB
				local tKar = targetKejar and targetKejar.Parent == Players and targetKejar.Character
				local tHrp = tKar and tKar:FindFirstChild("HumanoidRootPart")
				local tAman = (not targetKejar)
					or (sesi.pemainSembunyi[targetKejar] ~= nil)
					or (sesi.pemainMatiKejar[targetKejar] ~= nil)
					or (targetKejar:GetAttribute("AdminTakTerlihat") == true)
					or (not tHrp)
					or (not adalahDiDalamLabirin(tHrp.Position))

				if tAman then
					targetKejar = nil
					posisiTerakhirTerlihat = nil
					selTerakhirTerlihat = nil
					pilihJalurPatroliBaru(cariSelTerdekat(curPos))
					ubahModeLab("patrol", KECEPATAN_PATROLI_LAB)
				else
					local terlihat, dist = cekGarisPandangLab(targetKejar, true)
					if terlihat then
						hilangPandangSejak = 0
						posisiTerakhirTerlihat = Vector3.new(tHrp.Position.X, pivotY, tHrp.Position.Z)
						local newSel = cariSelTerdekat(tHrp.Position)
						if newSel ~= selTerakhirTerlihat or (now - lastChasePathCheck) >= 0.45 then
							selTerakhirTerlihat = newSel
							lastChasePathCheck = now
							curPath = cariJalurBFS(cariSelTerdekat(curPos), selTerakhirTerlihat)
							curPathIdx = 1
						end
						local tHum = tKar and tKar:FindFirstChildOfClass("Humanoid")
						local velTarget = tHrp.AssemblyLinearVelocity
						local spdTargetHoriz = Vector3.new(velTarget.X, 0, velTarget.Z).Magnitude
						local targetSedangSprint = (spdTargetHoriz >= 13.2) or (tHum ~= nil and tHum.WalkSpeed >= 14.5 and spdTargetHoriz >= 8.0)
						if targetSedangSprint then waktuTerakhirTargetSprint = now end
						if (now - waktuTerakhirTargetSprint) <= 0.65 then
							speed = KECEPATAN_KEJAR_LAB_SPRINT
						end
					else
						if hilangPandangSejak == 0 then hilangPandangSejak = now end
					end
					if math.abs((bg:GetAttribute("BeguSpeed") or 0) - speed) > 0.05 then
						bg:SetAttribute("BeguSpeed", speed)
					end

					local jarakAkhir = posisiTerakhirTerlihat and Vector3.new(posisiTerakhirTerlihat.X - curPos.X, 0, posisiTerakhirTerlihat.Z - curPos.Z).Magnitude or 0
					local habisJalurTanpaLihat = (not terlihat) and ((curPathIdx > #curPath and jarakAkhir <= 3.0) or jarakAkhir <= 2.4)

					if dist > 46 or habisJalurTanpaLihat or (hilangPandangSejak > 0 and (now - hilangPandangSejak) >= 2.4) then
						targetKejar = nil
						posisiTerakhirTerlihat = nil
						selTerakhirTerlihat = nil
						pilihJalurPatroliBaru(cariSelTerdekat(curPos))
						ubahModeLab("patrol", KECEPATAN_PATROLI_LAB)
					elseif terlihat and dist <= 4.6 and not sesi.pemainSembunyi[targetKejar] and not sesi.pemainMatiKejar[targetKejar] and now >= (sesi.beguKebalSampai[targetKejar] or 0) then
						local korban = targetKejar
						bg:SetAttribute("BeguAttackAt", now)
						jedaSerangSampai = now + 0.75
						tanganiPemainTertangkap(korban, kembaliLabirinCF, function()
							-- Semua pemain tertangkap & pilih Hidup Lagi 15 Robux -> pindahkan Begu jauh & jaga progres generator!
							local farK = pilihSelJauhDariSemuaPemain(kembaliLabirinCF.Position)
							curPos = Vector3.new(selMap[farK].pos.X, pivotY, selMap[farK].pos.Z)
							table.clear(lihatTimer)
							targetKejar = nil
							posisiTerakhirTerlihat = nil
							selTerakhirTerlihat = nil
							waktuMulaiDeteksi = os.clock() + 2.5
							pilihJalurPatroliBaru(farK)
							ubahModeLab("patrol", KECEPATAN_PATROLI_LAB)
						end)
						table.clear(lihatTimer)
						targetKejar = nil
						posisiTerakhirTerlihat = nil
						selTerakhirTerlihat = nil
						pilihJalurPatroliBaru(cariSelTerdekat(curPos))
						ubahModeLab("patrol", KECEPATAN_PATROLI_LAB)
					else
						-- Jika terlihat langsung & sangat dekat atau garis lurus bersih, langsung arahkan ke posisi target; selain itu ikuti BFS berbelok rapi di koridor!
						if terlihat and dist <= 14.5 then
							moveGoal = posisiTerakhirTerlihat
						elseif curPath[curPathIdx] and selMap[curPath[curPathIdx]] then
							local wpPos = selMap[curPath[curPathIdx]].pos
							if Vector3.new(wpPos.X - curPos.X, 0, wpPos.Z - curPos.Z).Magnitude <= 2.2 then
								curPathIdx += 1
							end
							if curPath[curPathIdx] and selMap[curPath[curPathIdx]] then
								local np = selMap[curPath[curPathIdx]].pos
								moveGoal = Vector3.new(np.X, pivotY, np.Z)
							else
								moveGoal = posisiTerakhirTerlihat or curPos
							end
						else
							moveGoal = posisiTerakhirTerlihat or curPos
						end
					end
				end
			end

			if mode ~= "chase" then
				if sedangDiamTengok then
					speed = 0
					if (bg:GetAttribute("BeguSpeed") or 0) > 0.1 then
						bg:SetAttribute("BeguSpeed", 0)
					end
					local u = math.clamp((now - mulaiTengok) / math.max(0.2, durasiTengok), 0, 1)
					local maxSudut = math.rad(64)
					local yawRad = 0
					if u < 0.34 then
						local t = u / 0.34
						local s = t * t * (3 - 2 * t)
						yawRad = maxSudut * arahKananKiri * s
					elseif u < 0.44 then
						yawRad = maxSudut * arahKananKiri
					elseif u < 0.78 then
						local t = (u - 0.44) / 0.34
						local s = t * t * (3 - 2 * t)
						yawRad = maxSudut * arahKananKiri * (1 - 2 * s)
					elseif u < 0.88 then
						yawRad = -maxSudut * arahKananKiri
					else
						local t = (u - 0.88) / 0.12
						local s = t * t * (3 - 2 * t)
						yawRad = -maxSudut * arahKananKiri * (1 - s)
					end
					local rotLook = (CFrame.Angles(0, yawRad, 0):VectorToWorldSpace(arahDasarTengok))
					local rotH = Vector3.new(rotLook.X, 0, rotLook.Z)
					if rotH.Magnitude > 0.01 then
						curLook = rotH.Unit
					end

					if u >= 1 then
						sedangDiamTengok = false
						langkahSejakTengok = 0
						targetLangkahTengok = rngLab:NextInteger(7, 10)
						cooldownTengokSampai = now + rngLab:NextNumber(5.5, 8.5)

						-- Setelah lihat kanan-kiri, mayoritas lanjut menyisir ke depan menuju generator berikut (20% putar balik)
						local curK = cariSelTerdekat(curPos)
						local belakangList, depanList = {}, {}
						for _, nk in ipairs(adj[curK] or {}) do
							local dVec = selMap[nk].pos - selMap[curK].pos
							local dHoriz = Vector3.new(dVec.X, 0, dVec.Z)
							if dHoriz.Magnitude > 0.1 then
								local dot = dHoriz.Unit:Dot(arahDasarTengok)
								if dot < -0.45 then
									table.insert(belakangList, nk)
								else
									table.insert(depanList, nk)
								end
							end
						end
						local mauPutarBalik = (rngLab:NextNumber() < 0.20)
						local step1 = nil
						if mauPutarBalik and #belakangList > 0 then
							step1 = belakangList[rngLab:NextInteger(1, #belakangList)]
						elseif #depanList > 0 then
							step1 = depanList[rngLab:NextInteger(1, #depanList)]
						elseif #belakangList > 0 then
							step1 = belakangList[rngLab:NextInteger(1, #belakangList)]
						end
						pilihJalurPatroliBaru(curK, step1)
						bg:SetAttribute("BeguSpeed", KECEPATAN_PATROLI_LAB)
					end
				else
					speed = sedangMenujuLedakan and KECEPATAN_SELIDIK_LEDAKAN_LAB or KECEPATAN_PATROLI_LAB
					if math.abs((bg:GetAttribute("BeguSpeed") or 0) - speed) > 0.2 then
						bg:SetAttribute("BeguSpeed", speed)
					end
					if curPath[curPathIdx] and selMap[curPath[curPathIdx]] then
						local wpKey = curPath[curPathIdx]
						local wpPos = selMap[wpKey].pos
						moveGoal = Vector3.new(wpPos.X, pivotY, wpPos.Z)
						if Vector3.new(wpPos.X - curPos.X, 0, wpPos.Z - curPos.Z).Magnitude <= 1.8 then
							waktuKunjungSel[wpKey] = now
							langkahSejakTengok += 1
							curPathIdx += 1

							local sampaiUjung = (curPathIdx > #curPath)
							local waktunyaTengok = (not sedangMenujuLedakan) and (now >= cooldownTengokSampai) and (
								langkahSejakTengok >= targetLangkahTengok
								or (sampaiUjung and rngLab:NextNumber() < 0.35)
							)
							if waktunyaTengok then
								sedangDiamTengok = true
								mulaiTengok = now
								durasiTengok = rngLab:NextNumber(0.55, 0.80)
								arahDasarTengok = Vector3.new(curLook.X, 0, curLook.Z)
								if arahDasarTengok.Magnitude > 0.01 then
									arahDasarTengok = arahDasarTengok.Unit
								else
									arahDasarTengok = Vector3.new(-1, 0, 0)
								end
								arahKananKiri = (rngLab:NextNumber() < 0.5) and 1 or -1
								speed = 0
								bg:SetAttribute("BeguSpeed", 0)
							elseif sampaiUjung then
								pilihJalurPatroliBaru(wpKey)
							elseif curPath[curPathIdx] and selMap[curPath[curPathIdx]] then
								local np = selMap[curPath[curPathIdx]].pos
								moveGoal = Vector3.new(np.X, pivotY, np.Z)
							end
						end
					else
						pilihJalurPatroliBaru(cariSelTerdekat(curPos))
					end
				end
			end

			if now < jedaSerangSampai then speed = 0 end
			local toGoal = Vector3.new(moveGoal.X - curPos.X, 0, moveGoal.Z - curPos.Z)
			if toGoal.Magnitude > 0.08 and speed > 0.05 then
				local moveDir = toGoal.Unit
				local step = math.min(speed * dt, toGoal.Magnitude)
				curPos = Vector3.new(curPos.X + moveDir.X * step, pivotY, curPos.Z + moveDir.Z * step)
				curLook = curLook:Lerp(moveDir, math.min(1, dt * 14))
				if curLook.Magnitude > 0.01 then curLook = curLook.Unit end
			end
			bg:PivotTo(CFrame.lookAt(curPos, curPos + curLook))
			auraHolder.CFrame = CFrame.new(curPos.X, floorY + 4.4, curPos.Z)
		end)
	end
	sesi.mulaiBeguLabirinGenerator = mulaiBeguLabirinGenerator

	-- =====================================================================
	-- CUTSCENE TRAILER ASAP + KEJAR PELARIAN LABIRIN -> HILANG DI LORONG NAIK
	-- =====================================================================
	local connKejarPelarian = nil
	local beguPelarianAktif = nil

	local blokMulutLorongPart = nil
	local blokBalikSumurPart = nil

	local function bersihkanBlokKoridorKejar()
		if blokMulutLorongPart and blokMulutLorongPart.Parent then
			blokMulutLorongPart:Destroy()
		end
		blokMulutLorongPart = nil
		if blokBalikSumurPart and blokBalikSumurPart.Parent then
			blokBalikSumurPart:Destroy()
		end
		blokBalikSumurPart = nil
	end

	local function pasangBlokKoridorServer(namaPart, posZ, lantaiRef, yFloor)
		local p = Instance.new("Part")
		p.Name = namaPart
		p.Size = Vector3.new(26, 24, 2.0)
		p.Position = Vector3.new(lantaiRef.Position.X, (yFloor or -20.2) + 9.0, posZ)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.CastShadow = false
		p.Parent = rbt or workspace
		return p
	end

	local function hentikanKejarPelarian(pakaiEfekHilang)
		if not pakaiEfekHilang then
			bersihkanBlokKoridorKejar()
		end
		if connKejarPelarian then
			connKejarPelarian:Disconnect()
			connKejarPelarian = nil
		end
		local bg = beguPelarianAktif
		beguPelarianAktif = nil
		if bg and bg.Parent then
			if pakaiEfekHilang then
				local pCF = bg:GetPivot()
				local burstPart = Instance.new("Part")
				burstPart.Name = "LedakanAsapHilangBegu"
				burstPart.Anchored = true
				burstPart.CanCollide = false
				burstPart.CanQuery = false
				burstPart.CanTouch = false
				burstPart.Transparency = 1
				burstPart.Size = Vector3.new(3, 8, 3)
				burstPart.CFrame = CFrame.new(pCF.Position + Vector3.new(0, 3.0, 0))
				burstPart.Parent = rbt

				local peHilang = Instance.new("ParticleEmitter", burstPart)
				peHilang.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 6, 8)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(48, 10, 14)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 10)),
				})
				peHilang.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 3.0),
					NumberSequenceKeypoint.new(0.45, 7.5),
					NumberSequenceKeypoint.new(1, 10.5),
				})
				peHilang.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(0.6, 0.55),
					NumberSequenceKeypoint.new(1, 1),
				})
				peHilang.Lifetime = NumberRange.new(1.0, 1.8)
				peHilang.Speed = NumberRange.new(3, 9)
				peHilang.SpreadAngle = Vector2.new(180, 180)
				peHilang.Rate = 0
				peHilang:Emit(65)
				game:GetService("Debris"):AddItem(burstPart, 2.5)

				for _, d in ipairs(bg:GetDescendants()) do
					if d:IsA("BasePart") and d.Transparency < 1 then
						TweenService:Create(d, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Transparency = 1,
						}):Play()
					elseif d:IsA("Light") then
						TweenService:Create(d, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Brightness = 0,
						}):Play()
					elseif d:IsA("ParticleEmitter") then
						d.Enabled = false
					elseif d:IsA("Highlight") then
						d.Enabled = false
					end
				end
				task.delay(0.48, function()
					if bg and bg.Parent then bg:Destroy() end
				end)
			else
				bg:Destroy()
			end
		end
		for _, anggota in ipairs(daftarAktif()) do
			if not pakaiEfekHilang then
				anggota:SetAttribute("LolosKejarB03", nil)
			end
			remoteCerita:FireClient(anggota, "tahap1_begu_status", { mode = "idle" })
			if pakaiEfekHilang then
				remoteCerita:FireClient(anggota, "tahap1_begu_hilang_lorong")
			end
		end
	end

	local function mulaiKejarPelarianLabirin()
		if sesi.kejarPelarianAktif or sesi.kejarPelarianSelesai then return end
		local templateBegu = ReplicatedStorage:FindFirstChild("BeguGanjang_Penampakan")
		local l12 = labirin and labirin:FindFirstChild("Lantai_12_3", true)
		local l11 = labirin and labirin:FindFirstChild("Lantai_11_3", true)
		local l0 = labirin and labirin:FindFirstChild("Lantai_0_0", true)
		if not (templateBegu and l12 and l11 and l0 and lantaiAula) then return end

		sesi.kejarPelarianAktif = true
		sesi.beguAulaBab12Nonaktif = true
		matikanBeguLabirin()
		aturPromptSembunyiAula(false)
		if labirin then
			for _, inst in ipairs(labirin:GetDescendants()) do
				if inst:IsA("ProximityPrompt") and (inst.Name == "PromptSembunyiLemari" or inst.Name == "PromptSembunyiCeruk") then
					inst.Enabled = false
				end
			end
		end
		hentikanKejarPelarian(false)

		-- Pastikan Begu lama dari Bab 12 sudah tidak ada
		local oldBegu = rbt and rbt:FindFirstChild("BeguGanjangAula", true)
		if oldBegu then oldBegu:Destroy() end

		local floorY = l12.Position.Y + l12.Size.Y * 0.5 -- -20.20

		-- Kloning & siapkan Begu Ganjang (tinggi 10.6 stud agar gagah & mulus di bawah plafon labirin 12.6 stud)
		templateBegu.PrimaryPart = nil
		local bg = templateBegu:Clone()
		bg.Name = "BeguGanjangAula"
		bg.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local rootPartBg = bg:FindFirstChild("RootPart")
		if rootPartBg and rootPartBg:IsA("BasePart") then
			bg.PrimaryPart = rootPartBg
		else
			bg.PrimaryPart = nil
		end

		local isRealistis = (bg:GetAttribute("IsR15Realistis") == true)
		local tubuhMesh = bg:FindFirstChild("BeguGanjang_Tubuh")
		local targetHeight = 10.6
		if isRealistis then
			local _, sz0 = bg:GetBoundingBox()
			if sz0.Y > 0.1 then bg:ScaleTo(bg:GetScale() * (targetHeight / sz0.Y)) end
		elseif tubuhMesh and tubuhMesh:IsA("BasePart") and tubuhMesh.Size.Y > 0.1 then
			bg:ScaleTo(bg:GetScale() * (targetHeight / tubuhMesh.Size.Y))
		end

		local minFootY
		if (not isRealistis) and tubuhMesh and tubuhMesh:IsA("BasePart") then
			minFootY = tubuhMesh.Position.Y - tubuhMesh.Size.Y * 0.5
		else
			local cf1, sz1 = bg:GetBoundingBox()
			minFootY = cf1.Position.Y - sz1.Y * 0.5
		end
		local bottomOffset = minFootY - bg:GetPivot().Position.Y
		local pivotY = floorY - bottomOffset - 0.05

		local visibleParts = {}
		for _, d in ipairs(bg:GetDescendants()) do
			if d:IsA("BasePart") then
				local isRoot = (d.Name == "RootPart" or d.Name == "RootPivot" or d.Name == "HumanoidRootPart")
				local isHiddenHead = (d.Name == "Head" and d:FindFirstChild("KepalaRealistisBegu") ~= nil)
				local isHiddenHand = ((d.Name == "LeftHand" or d.Name == "RightHand") and d:FindFirstChild("TanganRealistisBegu") ~= nil)
				local isMata = (d.Name == "BeguGanjang_Mata")
				d.Anchored = isRoot
				d.Massless = not isRoot
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = isRealistis and (not isRoot) and (not isHiddenHead) and (not isHiddenHand)
				if not (isRoot or isHiddenHead or isHiddenHand) then
					table.insert(visibleParts, d)
				end
				d.Transparency = 1 -- Mulai tersembunyi di dalam asap sebelum bangkit!
				if not isRealistis then
					if isMata then
						d.Material = Enum.Material.Neon
						d.Color = Color3.fromRGB(255, 20, 16)
					elseif d.Name == "BeguGanjang_Tubuh" then
						d.Material = Enum.Material.Slate
						d.MaterialVariant = "KulitBeguGanjangHoror"
						d.Color = Color3.fromRGB(14, 13, 15)
					elseif d.Name == "BeguGanjang_Rambut" then
						d.Material = Enum.Material.Fabric
						d.Color = Color3.fromRGB(6, 6, 8)
					end
				end
			end
		end

		if not isRealistis then
			local hlBegu = Instance.new("Highlight")
			hlBegu.Name = "AuraShadowHighlight"
			hlBegu.Adornee = bg
			hlBegu.DepthMode = Enum.HighlightDepthMode.Occluded
			hlBegu.FillColor = Color3.fromRGB(3, 3, 5)
			hlBegu.FillTransparency = 0.30
			hlBegu.OutlineTransparency = 1
			hlBegu.Parent = bg
		end

		local auraHolder = Instance.new("Part")
		auraHolder.Name = "AuraBayanganHolder"
		auraHolder.Size = Vector3.new(1.5, 5.0, 1.5)
		auraHolder.Transparency = 1
		auraHolder.Anchored = true
		auraHolder.CanCollide = false
		auraHolder.CanQuery = false
		auraHolder.CanTouch = false
		auraHolder.Parent = bg

		local plMerah = Instance.new("PointLight", auraHolder)
		plMerah.Name = "CahayaKejarMerah"
		plMerah.Color = Color3.fromRGB(255, 24, 20)
		plMerah.Brightness = 0
		plMerah.Range = 36
		plMerah.Shadows = false

		-- Asap gelap membuntuti tubuh setan sepanjang pengejaran
		local peJejak = Instance.new("ParticleEmitter", auraHolder)
		peJejak.Name = "AsapJejakKejar"
		peJejak.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 6, 8)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(54, 10, 14)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 10)),
		})
		peJejak.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.6),
			NumberSequenceKeypoint.new(0.6, 4.2),
			NumberSequenceKeypoint.new(1, 5.8),
		})
		peJejak.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.32),
			NumberSequenceKeypoint.new(0.7, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		peJejak.Lifetime = NumberRange.new(0.9, 1.6)
		peJejak.Speed = NumberRange.new(1.0, 3.2)
		peJejak.SpreadAngle = Vector2.new(45, 45)
		peJejak.Rate = 32
		peJejak.Enabled = false

		local spawnX = l12.Position.X + 2.4
		local spawnZ = l12.Position.Z
		local startLookDir = Vector3.new(-1, 0, 0) -- Menghadap Barat ke arah pemain di (11,3)
		bg:SetAttribute("BeguMode", "patrol")
		bg:SetAttribute("BeguSpeed", 0)
		bg:PivotTo(CFrame.lookAt(Vector3.new(spawnX, pivotY - 5.2, spawnZ), Vector3.new(spawnX - 6, pivotY - 5.2, spawnZ)))
		auraHolder.CFrame = CFrame.new(spawnX, floorY + 4.0, spawnZ)
		bg.Parent = aula or rbt
		beguPelarianAktif = bg

		-- Emitter asap tebal ala trailer horor di lantai Bengkel B-03
		local kabutAnchor = Instance.new("Part")
		kabutAnchor.Name = "KabutMunculBegu"
		kabutAnchor.Anchored = true
		kabutAnchor.CanCollide = false
		kabutAnchor.CanQuery = false
		kabutAnchor.CanTouch = false
		kabutAnchor.Transparency = 1
		kabutAnchor.Size = Vector3.new(6.5, 0.6, 6.5)
		kabutAnchor.CFrame = CFrame.new(spawnX, floorY + 0.3, spawnZ)
		kabutAnchor.Parent = rbt

		local peHitam = Instance.new("ParticleEmitter", kabutAnchor)
		peHitam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 8, 10)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 22, 24)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 10)),
		})
		peHitam.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2.4),
			NumberSequenceKeypoint.new(0.45, 6.2),
			NumberSequenceKeypoint.new(1, 8.8),
		})
		peHitam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.14),
			NumberSequenceKeypoint.new(0.65, 0.50),
			NumberSequenceKeypoint.new(1, 1),
		})
		peHitam.Lifetime = NumberRange.new(1.5, 2.5)
		peHitam.Speed = NumberRange.new(2.8, 7.2)
		peHitam.SpreadAngle = Vector2.new(65, 65)
		peHitam.Rate = 90

		local peDarah = Instance.new("ParticleEmitter", kabutAnchor)
		peDarah.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 10, 14)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 4, 6)),
		})
		peDarah.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.8),
			NumberSequenceKeypoint.new(0.6, 4.8),
			NumberSequenceKeypoint.new(1, 6.8),
		})
		peDarah.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.30),
			NumberSequenceKeypoint.new(1, 1),
		})
		peDarah.LightEmission = 0.28
		peDarah.Lifetime = NumberRange.new(1.2, 2.1)
		peDarah.Speed = NumberRange.new(3.5, 7.8)
		peDarah.SpreadAngle = Vector2.new(55, 55)
		peDarah.Rate = 44

		local peBara = Instance.new("ParticleEmitter", kabutAnchor)
		peBara.Color = ColorSequence.new(Color3.fromRGB(255, 68, 28), Color3.fromRGB(165, 12, 12))
		peBara.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.26),
			NumberSequenceKeypoint.new(1, 0),
		})
		peBara.LightEmission = 1
		peBara.Lifetime = NumberRange.new(0.9, 1.8)
		peBara.Speed = NumberRange.new(4.5, 10.5)
		peBara.SpreadAngle = Vector2.new(70, 70)
		peBara.Rate = 30

		local plKabut = Instance.new("PointLight", kabutAnchor)
		plKabut.Color = Color3.fromRGB(245, 26, 20)
		plKabut.Brightness = 0
		plKabut.Range = 28
		plKabut.Shadows = false
		TweenService:Create(plKabut, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Brightness = 4.6 }):Play()

		-- Posisikan seluruh anggota aktif jauh di koridor pelarian sel (10,2) dengan jarak samping tipis agar 2-4 pemain Mabar tidak bertumpuk!
		local posPemainCutscene = Vector3.new(l11.Position.X - 1.0, floorY + 3.4, l11.Position.Z - 4.0)
		local posStartLari = Vector3.new(l11.Position.X - 12.0, floorY + 3.4, l11.Position.Z - 12.0)
		local arahLariPos = Vector3.new(l11.Position.X - 24.0, floorY + 3.4, l11.Position.Z - 12.0)
		local arahDepanLari = Vector3.new(arahLariPos.X - posStartLari.X, 0, arahLariPos.Z - posStartLari.Z).Unit
		-- Mabar safety: bangkitkan penonton yang tersisa & keluarkan semua rekan dari lemari/generator sebelum teleport cutscene!
		bangkitkanSemuaPenonton(CFrame.lookAt(posPemainCutscene, Vector3.new(spawnX, posPemainCutscene.Y, spawnZ)))
		local sebaranZ = { 0, -1.6, 1.6, -2.8 }
		for idxAng, anggota in ipairs(daftarAktif()) do
			if sesi.hentikanPerbaikanPemain then sesi.hentikanPerbaikanPemain(anggota) end
			if sesi.keluarkanPaksaDariSembunyi then sesi.keluarkanPaksaDariSembunyi(anggota, true) end
			anggota:SetAttribute("SprintTakTerbatas", true)
			local kar = anggota.Character
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local zOff = sebaranZ[((idxAng - 1) % #sebaranZ) + 1] or 0
				hrp.Anchored = false
				hrp.CFrame = CFrame.lookAt(posPemainCutscene + Vector3.new(0, 0, zOff), Vector3.new(spawnX, posPemainCutscene.Y, spawnZ))
				hum.WalkSpeed = 0
				hum.JumpPower = 0
				hum.JumpHeight = 0
			end
			remoteCerita:FireClient(anggota, "tahap1_trailer_muncul_begu", {
				begu = bg,
				fokusPos = Vector3.new(spawnX, floorY + 6.4, spawnZ),
				camStartPos = Vector3.new(l11.Position.X - 2.6, floorY + 3.6, l11.Position.Z + 1.2),
				kabutPos = Vector3.new(spawnX, floorY + 0.8, spawnZ),
				arahLari = arahLariPos,
				arahDepan = arahDepanLari,
				durasi = 3.9,
			})
		end

		-- Animasi server: 0..1.1s asap mengepul -> 1.1..2.65s Begu bangkit perlahan dari asap -> 2.65..3.9s menerjang maju!
		task.spawn(function()
			local t0 = os.clock()
			local durCut = 3.9
			local terungkap = false
			local modeKejarCut = false
			while klon and klon.Parent and bg and bg.Parent and beguPelarianAktif == bg do
				local el = os.clock() - t0
				if el >= durCut then break end
				if el >= 0.85 and not terungkap then
					terungkap = true
					for _, vp in ipairs(visibleParts) do
						if vp and vp.Parent then
							TweenService:Create(vp, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								Transparency = 0,
							}):Play()
						end
					end
					TweenService:Create(plMerah, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Brightness = 3.6 }):Play()
				end
				if el >= 2.65 and not modeKejarCut then
					modeKejarCut = true
					bg:SetAttribute("BeguMode", "chase")
					bg:SetAttribute("BeguSpeed", 16.5)
					peJejak.Enabled = true
				end

				local curY = pivotY - 5.2
				local curX = spawnX
				local sway = math.sin(el * 4.5) * 0.14
				local tilt = 0
				if el >= 1.05 and el < 2.65 then
					local u = math.clamp((el - 1.05) / 1.60, 0, 1)
					local ease = u * u * (3 - 2 * u)
					curY = (pivotY - 5.2) + 5.2 * ease
					tilt = math.sin(u * math.pi) * math.rad(-7)
				elseif el >= 2.65 then
					local u = math.clamp((el - 2.65) / 1.25, 0, 1)
					curY = pivotY
					curX = spawnX - (1.4 * u)
					tilt = math.rad(10 * u)
				end
				local cfNow = CFrame.lookAt(Vector3.new(curX, curY, spawnZ + sway), Vector3.new(curX - 8, curY, spawnZ)) * CFrame.Angles(tilt, 0, 0)
				bg:PivotTo(cfNow)
				auraHolder.CFrame = CFrame.new(curX, floorY + 4.4, spawnZ + sway)
				task.wait(0.03)
			end

			-- Matikan asap awal di Bengkel B-03 perlahan
			peHitam.Enabled = false
			peDarah.Enabled = false
			peBara.Enabled = false
			TweenService:Create(plKabut, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			game:GetService("Debris"):AddItem(kabutAnchor, 3.0)

			if not (klon and klon.Parent and bg and bg.Parent and beguPelarianAktif == bg) then return end

			-- Rantai waypoint deterministik 1 jalur bersih dari Bengkel B-03 -> Ruang Pengawas -> Aula -> Mulut Lorong Naik
			local escapeWPs = {}
			local gridSeq = {
				{12,3},{11,3},{11,2},{10,2},{9,2},{9,1},{8,1},{7,1},
				{6,1},{6,0},{5,0},{4,0},{3,0},{2,0},{1,0},{0,0},
			}
			for _, g in ipairs(gridSeq) do
				table.insert(escapeWPs, Vector3.new(l0.Position.X + g[1] * 12, pivotY, l0.Position.Z + g[2] * 12))
			end
			-- Ruang Pengawas -> Lorong Kiri -> Aula -> Mulut Lorong Menuju Atas
			table.insert(escapeWPs, Vector3.new(l0.Position.X - 10.0, pivotY, l0.Position.Z))
			table.insert(escapeWPs, Vector3.new(l0.Position.X - 24.0, pivotY, l0.Position.Z - 2.0))
			table.insert(escapeWPs, Vector3.new(l0.Position.X - 34.5, pivotY, l0.Position.Z - 2.0))
			table.insert(escapeWPs, Vector3.new(l0.Position.X - 42.5, pivotY, l0.Position.Z - 2.0))
			table.insert(escapeWPs, Vector3.new(l0.Position.X - 42.5, pivotY, lantaiAula.Position.Z - 42.0))
			table.insert(escapeWPs, Vector3.new(lantaiAula.Position.X - 10.0, pivotY, lantaiAula.Position.Z - 22.0))
			table.insert(escapeWPs, Vector3.new(lantaiAula.Position.X, pivotY, lantaiAula.Position.Z + 2.0))
			table.insert(escapeWPs, Vector3.new(lantaiAula.Position.X, pivotY, lantaiAula.Position.Z + 24.0))
			table.insert(escapeWPs, Vector3.new(lantaiAula.Position.X, pivotY, lantaiAula.Position.Z + 38.5))
			table.insert(escapeWPs, Vector3.new(lantaiAula.Position.X, pivotY, lantaiAula.Position.Z + 46.5))

			local batasMulutLorongZ = lantaiAula.Position.Z + 48.0 -- Pintu masuk lorong batu bata selepas Aula (-655.5)
			local batasLorongNaikZ = lantaiAula.Position.Z + 52.0 -- Begitu seluruh pemain/solo menginjak masuk lorong sebelum naik ke atas, setan langsung hilang!
			sesi.escapeWPsKejar = escapeWPs
			sesi.floorYKejar = floorY
			sesi.batasMulutLorongZ = batasMulutLorongZ
			sesi.batasLorongNaikZ = batasLorongNaikZ
			sesi.corridorCenterX = lantaiAula.Position.X

			-- Bebaskan gerak seluruh pemain dengan jarak awal yang lebih jauh (~20 stud) & formasi berjajar tipis agar Mabar 2-4 pemain tidak saling dorong!
			local sebaranStartZ = { 0, -1.5, 1.5, -2.6 }
			for idxAng, anggota in ipairs(daftarAktif()) do
				anggota:SetAttribute("LolosKejarB03", nil)
				anggota:SetAttribute("SprintTakTerbatas", true)
				local kar = anggota.Character
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				local hum = kar and kar:FindFirstChildOfClass("Humanoid")
				local zOff = sebaranStartZ[((idxAng - 1) % #sebaranStartZ) + 1] or 0
				local posLariAng = posStartLari + Vector3.new(0, 0, zOff)
				if hrp and hum and hum.Health > 0 then
					hrp.Anchored = false
					hrp.CFrame = CFrame.lookAt(posLariAng, Vector3.new(arahLariPos.X, posLariAng.Y, arahLariPos.Z + zOff))
					hum.WalkSpeed = 16
					hum.JumpPower = 50
					hum.JumpHeight = 7.2
				end
				remoteCerita:FireClient(anggota, "tahap1_begu_status", {
					mode = "chase",
					posStart = posLariAng,
					arahDepan = arahDepanLari,
					escapeWPs = escapeWPs,
					floorY = floorY,
					batasMulutLorongZ = batasMulutLorongZ,
					batasLorongNaikZ = batasLorongNaikZ,
					corridorCenterX = lantaiAula.Position.X,
				})
			end
			kirimObjektifSemua("LARI! Ikuti 1 jalur pulang menuju lorong tangga ke atas dan pasang Modul Relai di puncak menara!")

			local wpIdx = 2
			local curPos = Vector3.new(spawnX - 1.4, pivotY, spawnZ)
			local curLook = startLookDir
			local kebalPelarian = {}
			sesi.pemainLolosKejar = {}
			sesi.pemainSudahMasukLorong = {}
			local posAmanLolosTerakhir = nil
			local jedaMulaiKejarSampai = os.clock() + 0.55 -- Jeda singkat 0.55 dtk setelah kamera kembali agar pemain sempat mulai berlari
			bersihkanBlokKoridorKejar()
			blokMulutLorongPart = pasangBlokKoridorServer("BlokMulutLorongKejar", batasMulutLorongZ, lantaiAula, floorY)
			blokBalikSumurPart = pasangBlokKoridorServer("BlokBalikSumurSelesai", batasLorongNaikZ - 3.5, lantaiAula, floorY)

			sesi.aturKebalPelarianPemain = function(plrTarget, durasiDetik)
				if plrTarget then
					kebalPelarian[plrTarget] = os.clock() + (tonumber(durasiDetik) or 3.5)
				end
			end

			-- Helper Mabar: cari teman hidup paling depan sepanjang rantai jalur 1 arah escapeWPs, lalu maju +7.5 stud di depannya secara aman (anti nembus tembok)!
			sesi.hitungSpawnDepanTemanPelarian = function()
				local temanHidup = daftarTemanHidup()
				local bestProg = -1
				local bestSeg = 1
				local bestT = 0
				local bestHrpPos = nil
				for _, pl in ipairs(temanHidup) do
					local rT = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if rT then
						local pXZ = Vector3.new(rT.Position.X, 0, rT.Position.Z)
						local minDistSq = 1e18
						local segPl, tPl = 1, 0
						for i = 1, #escapeWPs - 1 do
							local a = Vector3.new(escapeWPs[i].X, 0, escapeWPs[i].Z)
							local b = Vector3.new(escapeWPs[i + 1].X, 0, escapeWPs[i + 1].Z)
							local ab = b - a
							local lenSq = ab:Dot(ab)
							local t = (lenSq > 1e-4) and math.clamp((pXZ - a):Dot(ab) / lenSq, 0, 1) or 0
							local proj = a + ab * t
							local dSq = (pXZ - proj):Dot(pXZ - proj)
							if dSq < minDistSq then
								minDistSq = dSq
								segPl = i
								tPl = t
							end
						end
						local prog = segPl + tPl
						if prog > bestProg then
							bestProg = prog
							bestSeg = segPl
							bestT = tPl
							bestHrpPos = rT.Position
						end
					end
				end
				if bestProg < 0 or not bestHrpPos then return nil end

				local function majuSepanjangJalur(segAwal, tAwal, jarakMaju)
					local seg = segAwal
					local a0 = escapeWPs[seg]
					local b0 = escapeWPs[seg + 1] or a0
					local cur = a0:Lerp(b0, tAwal)
					local sisa = jarakMaju
					while sisa > 0.05 and seg < #escapeWPs do
						local nxt = escapeWPs[seg + 1]
						local dVec = Vector3.new(nxt.X - cur.X, 0, nxt.Z - cur.Z)
						local dLen = dVec.Magnitude
						if dLen <= 0.05 then
							seg += 1
						elseif sisa <= dLen then
							cur = cur + (dVec / dLen) * sisa
							sisa = 0
						else
							cur = nxt
							sisa -= dLen
							seg += 1
						end
					end
					return cur, seg
				end

				local posMaju, segMaju = majuSepanjangJalur(bestSeg, bestT, 7.5)
				-- Jaga agar spawn tidak langsung melewati garis finish mulut lorong naik
				if posMaju.Z >= (batasLorongNaikZ - 4.5) then
					posMaju = Vector3.new(posMaju.X, posMaju.Y, batasLorongNaikZ - 4.5)
				end
				local spawnY = math.max(floorY + 3.6, bestHrpPos.Y)
				local spawnPos = Vector3.new(posMaju.X, spawnY, posMaju.Z)
				local lookPt = majuSepanjangJalur(math.min(segMaju, #escapeWPs - 1), 0, 6.5)
				local lookTarget = Vector3.new(lookPt.X, spawnY, lookPt.Z)
				if (lookTarget - spawnPos).Magnitude < 0.5 then
					lookTarget = spawnPos + Vector3.new(0, 0, 6)
				end
				return CFrame.lookAt(spawnPos, lookTarget)
			end

			connKejarPelarian = RunService.Heartbeat:Connect(function(dt)
				if not (klon and klon.Parent and bg and bg.Parent and beguPelarianAktif == bg) then
					hentikanKejarPelarian(false)
					return
				end
				dt = math.min(dt, 0.08)
				if os.clock() < jedaMulaiKejarSampai then
					return
				end

				-- 1) Pantau seluruh pemain: setan tetap mengejar SAMPAI SEMUA pemain hidup melewati lorong sebelum Menara!
				local targetPlr, targetHrp = nil, nil
				local bestDist = 1e9
				local adaPemainHidup = false
				local adaPemainBelumMasukLorong = false
				local adaPemainBelumLolos = false
				for _, pl in ipairs(daftarAktif()) do
					if sesi.pemainMatiKejar[pl] then
						if sesi.prosesTertangkapSampai and os.clock() < (sesi.prosesTertangkapSampai[pl] or 0) then
							adaPemainBelumLolos = true
						end
						continue
					end
					adaPemainHidup = true
					local kar = pl.Character
					local hum = kar and kar:FindFirstChildOfClass("Humanoid")
					local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
					if hum and hum.Health > 0 and hrp then
						if hrp.Position.Z >= (batasMulutLorongZ + 2.5) or hrp.Position.Y > -5.5 then
							sesi.pemainSudahMasukLorong[pl] = true
						elseif not sesi.pemainSudahMasukLorong[pl] then
							adaPemainBelumMasukLorong = true
						end

						if hrp.Position.Z >= batasLorongNaikZ or hrp.Position.Y > -5.5 then
							if not sesi.pemainLolosKejar[pl] then
								sesi.pemainLolosKejar[pl] = true
								pl:SetAttribute("LolosKejarB03", true)
								sinkronkanToolPemain(pl)
								posAmanLolosTerakhir = hrp.Position
								if hrp.Position.Y > -5.5 then
									if sesi.mulaiProgresPribadiMenaraPemain then
										sesi.mulaiProgresPribadiMenaraPemain(pl)
									end
								else
									kirimObjektifPemainT1(pl, "Naik tangga sumur ke halaman menara, lalu bawa Modul Relai ke puncak menara.")
									if #daftarTemanHidup() > 1 then
										kirimMonologPemainT1(pl, "Kamu sudah aman di ujung lorong! Boleh tunggu temanmu atau langsung naik—mulai sini misimu berjalan masing-masing.")
									end
								end
							else
								posAmanLolosTerakhir = posAmanLolosTerakhir or hrp.Position
							end
						end

						-- Pengaman server: pemain yang sudah selamat / sudah masuk lorong tetap boleh menunggu teman, tapi tidak boleh balik ke belakang!
						if sesi.pemainLolosKejar[pl] and hrp.Position.Y <= -5.5 and hrp.Position.Z < (batasLorongNaikZ - 0.8) then
							hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y, batasLorongNaikZ + 0.8) * (hrp.CFrame - hrp.CFrame.Position)
						elseif sesi.pemainSudahMasukLorong[pl] and not sesi.pemainLolosKejar[pl] and hrp.Position.Y <= -5.5 and hrp.Position.Z < (batasMulutLorongZ - 0.8) then
							hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y, batasMulutLorongZ + 0.8) * (hrp.CFrame - hrp.CFrame.Position)
						end

						if not sesi.pemainLolosKejar[pl] then
							adaPemainBelumLolos = true
							if pl:GetAttribute("AdminTakTerlihat") ~= true and not sesi.pemainSembunyi[pl] and os.clock() >= (kebalPelarian[pl] or 0) then
								local d = Vector3.new(hrp.Position.X - curPos.X, 0, hrp.Position.Z - curPos.Z).Magnitude
								if d < bestDist then
									bestDist = d
									targetPlr = pl
									targetHrp = hrp
								end
							end
						end
					else
						if not sesi.pemainSudahMasukLorong[pl] then
							adaPemainBelumMasukLorong = true
						end
						if not sesi.pemainLolosKejar[pl] then
							adaPemainBelumLolos = true
						end
					end
				end

				-- Tutup pintu mulut lorong di server HANYA jika SEMUA pemain hidup sudah terlanjur masuk lorong (tidak menghalangi teman yang tertinggal!)
				if blokMulutLorongPart and blokMulutLorongPart.Parent then
					local bolehKunciMulut = adaPemainHidup and (not adaPemainBelumMasukLorong)
					if blokMulutLorongPart.CanCollide ~= bolehKunciMulut then
						blokMulutLorongPart.CanCollide = bolehKunciMulut
					end
				end

				-- Baru hentikan kejaran & hilangkan setan jika SEMUA pemain hidup sudah melewati lorong!
				if adaPemainHidup and not adaPemainBelumLolos then
					sesi.kejarPelarianSelesai = true
					sesi.kejarPelarianAktif = false
					if blokMulutLorongPart and blokMulutLorongPart.Parent then
						blokMulutLorongPart.CanCollide = true
					end
					if blokBalikSumurPart and blokBalikSumurPart.Parent then
						blokBalikSumurPart.CanCollide = true
					end
					hentikanKejarPelarian(true)
					sinkronkanToolRombongan()
					local cfBangkit = posAmanLolosTerakhir and CFrame.new(posAmanLolosTerakhir + Vector3.new(0, 0.5, 0))
						or CFrame.new(Vector3.new(lantaiAula.Position.X, floorY + 3.6, batasLorongNaikZ + 3.0))
					bangkitkanSemuaPenonton(cfBangkit)
					for _, anggotaFinish in ipairs(daftarAktif()) do
						local uidF = anggotaFinish.UserId
						if not (sesi.progresPribadiMenaraDimulaiPemain and sesi.progresPribadiMenaraDimulaiPemain[uidF]) then
							kirimMonologPemainT1(anggotaFinish, "Hampir aja ketangkep!! Untung dia berhenti ngejar di sini… aku harus cepat naik ke atas menara sekarang!")
						end
					end
					if sesi.tibaKembaliMenaraEvakuasi and not sesi.progresPribadiMenaraAktif and sesi.mulaiProgresPribadiMenara then
						sesi.mulaiProgresPribadiMenara()
					end
					return
				end

				-- Jika semua pemain sedang mati (menunggu pilihan Kembali ke Lobi / Hidup Lagi 15 Robux), jeda gerakan setan
				if not adaPemainHidup then
					bg:SetAttribute("BeguSpeed", 0)
					return
				end

				-- 2) Kejar mulus mengikuti rantai waypoint koridor 1 arah (kecepatan seimbang 14.2 / 15.8 melawan sprint unlimited 16)
				local spd = (bestDist > 44 and bestDist < 300) and 15.8 or 14.2
				bg:SetAttribute("BeguMode", "chase")
				bg:SetAttribute("BeguSpeed", spd)

				local tujuanWP = escapeWPs[math.min(wpIdx, #escapeWPs)]
				-- Jika sangat dekat dengan pemain ATAU sudah di ujung waypoint sementara pemain masih di lorong, kejar langsung!
				local tujuanGerak = tujuanWP
				if targetHrp and (bestDist <= 15.0 or wpIdx >= #escapeWPs) then
					tujuanGerak = Vector3.new(targetHrp.Position.X, pivotY, targetHrp.Position.Z)
				end

				local delta = Vector3.new(tujuanGerak.X - curPos.X, 0, tujuanGerak.Z - curPos.Z)
				local distToGoal = delta.Magnitude
				if distToGoal <= 2.2 and tujuanGerak == tujuanWP and wpIdx < #escapeWPs then
					wpIdx += 1
				elseif distToGoal > 0.05 then
					local step = math.min(distToGoal, spd * dt)
					local dir = delta / distToGoal
					curPos = curPos + dir * step
					curLook = curLook:Lerp(dir, math.min(1, dt * 10))
					if curLook.Magnitude > 0.01 then curLook = curLook.Unit else curLook = dir end
				end

				bg:PivotTo(CFrame.lookAt(curPos, curPos + curLook))
				auraHolder.CFrame = CFrame.new(curPos.X, floorY + 4.4, curPos.Z)

				-- 3) Cek tertangkap saat pelarian -> Langsung mati & menonton teman (atau layar Kamu Mati -> jika Hidup Lagi 20 Robux, mulai lagi dari ambil Modul Relai di Bengkel B-03!)
				if targetPlr and targetHrp and bestDist <= 4.3 then
					kebalPelarian[targetPlr] = os.clock() + 999
					local mejaB03 = bengkelB03 and bengkelB03:FindFirstChild("MejaBengkelB03")
					local kembaliAmbilRelaiCF = mejaB03
						and CFrame.lookAt(Vector3.new(l11.Position.X, floorY + 3.6, l11.Position.Z), Vector3.new(mejaB03.Position.X, floorY + 3.6, mejaB03.Position.Z))
						or CFrame.lookAt(Vector3.new(l11.Position.X, floorY + 3.6, l11.Position.Z), Vector3.new(spawnX, floorY + 3.6, spawnZ))
					tanganiPemainTertangkap(targetPlr, kembaliAmbilRelaiCF, function()
						-- Reset misi kembali tepat sebelum mengambil Modul Relai B-03!
						hentikanKejarPelarian(false)
						sesi.kejarPelarianAktif = false
						sesi.kejarPelarianSelesai = false
						sesi.pemainLolosKejar = {}
						sesi.pemainSudahMasukLorong = {}
						sesi.prosesTertangkapSampai = {}
						sesi.modulRelaiDiambil = false
						if sesi.itemDiambilPemain then
							sesi.itemDiambilPemain.ModulRelai = {}
						end
						sesi._modulRelaiAdminSkip = false
						for _, anggota in ipairs(daftarAktif()) do
							remoteCerita:FireClient(anggota, "tahap1_reset_item_lokal", { model = modulRelaiMdl })
							anggota:SetAttribute("LolosKejarB03", nil)
							anggota:SetAttribute("SprintTakTerbatas", false)
							for _, wadah in ipairs({ anggota:FindFirstChildOfClass("Backpack"), anggota.Character }) do
								if wadah then
									local tRel = wadah:FindFirstChild("ModulRelai")
									if tRel then tRel:Destroy() end
								end
							end
						end
						kunciPintuPengawasKeAwal(false)
						if sesi.aktifkanAksesModulRelai then
							sesi.aktifkanAksesModulRelai()
						end
						kirimObjektifSemua("6/6 generator aktif! Ambil Modul Relai di Bengkel B-03.")
					end, true)
				end
			end)
		end)
	end
	sesi.hentikanKejarPelarian = hentikanKejarPelarian

	if modulRelaiMdl then
		hubungkanAmbilItem(modulRelaiMdl, prAmbilRelai, function(pemain)
			if (sesi.jumlahGeneratorNyala or 0) < 6 or not adalahAnggotaSesi(pemain) then return end
			if sesi.itemDiambilPemain.ModulRelai and sesi.itemDiambilPemain.ModulRelai[pemain.UserId] then return end
			local pertama = not sesi.modulRelaiDiambil
			sesi.modulRelaiDiambil = true
			tandaiItemDiambilPribadi(pemain, "ModulRelai", modulRelaiMdl, prAmbilRelai)
			remoteCerita:FireClient(pemain, "tahap1_sfx", "ambil_item")
			if not pertama then return end
			aturPenutupJalurBalik(true, true)
			bukaKembaliPintuPengawas(true)
			if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then
				prNaikSumur.ObjectText = "Tangga Sumur Bawah Tanah"
				prNaikSumur.ActionText = "Naik ke Halaman Menara"
				prNaikSumur.Enabled = true
			end
			if sesi.bukaAksesPuncakMenara then
				sesi.bukaAksesPuncakMenara()
			end
			for _, anggota in ipairs(daftarAktif()) do
				anggota:SetAttribute("SprintTakTerbatas", true)
				if anggota ~= pemain then
					remoteCerita:FireClient(anggota, "tahap1_sfx", "ambil_item")
				end
				remoteCerita:FireClient(anggota, "buka_sumur_untuk_naik")
			end
			task.delay(0.12, function()
				if not (klon and klon.Parent) then return end
				for _, anggota in ipairs(daftarAktif()) do
					remoteCerita:FireClient(anggota, "tahap1_sfx", "buka_gembok_pintu")
				end
			end)
			task.delay(0.35, function()
				if klon and klon.Parent then
					mulaiKejarPelarianLabirin()
				end
			end)
		end)
	end

	if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then
		prNaikSumur.Triggered:Connect(function(pemain)
			if not adalahAnggotaSesi(pemain) or sesi.sedangNaikSumur[pemain] then return end
			if not sesi.modulRelaiDiambil then
				remoteCerita:FireClient(pemain, "tahap1_sfx", "terkunci")
				if kirimMonologSemua then
					kirimMonologSemua("Ambil Modul Relai di Bengkel B-03 dulu sebelum kembali ke Menara Sinyal.")
				end
				return
			end
			local kar = pemain.Character
			local hum = kar and kar:FindFirstChildOfClass("Humanoid")
			local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then return end

			sesi.sedangNaikSumur[pemain] = true
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			hum.JumpHeight = 0
			remoteCerita:FireClient(pemain, "bab9_transisi_fade", { label = "Menaiki Tangga Sumur ke Menara..." })
			remoteCerita:FireClient(pemain, "tahap1_sfx", "tarik_besi")

			task.delay(0.42, function()
				if not (klon and klon.Parent) or pemain.Parent ~= Players then
					sesi.sedangNaikSumur[pemain] = nil
					return
				end
				local pbl = menaraMdl and menaraMdl:FindFirstChild("PintuBesiLantaiAkses", true)
				local titikAtasSumur = pbl and pbl:FindFirstChild("TitikPromptKodeLantai")
				local pintuMenara = menaraMdl and menaraMdl:FindFirstChild("PintuMenaraSinyal", true)
				local pondasi = menaraMdl and menaraMdl:FindFirstChild("PondasiMenara")
				local destPos = (titikAtasSumur and (titikAtasSumur.Position + Vector3.new(3.5, 3.0, 2.0)))
					or (pondasi and (pondasi.Position + Vector3.new(-1.0, 5.2, 1.5)))
					or (hrp.Position + Vector3.new(0, 44, 0))
				local lookPos = (pintuMenara and Vector3.new(pintuMenara.Position.X, destPos.Y, pintuMenara.Position.Z))
					or (pondasi and Vector3.new(pondasi.Position.X, destPos.Y, pondasi.Position.Z))
					or (destPos + Vector3.new(10, 0, 4))

				pcall(function() pemain:RequestStreamAroundAsync(destPos, 2) end)
				local kNow = pemain.Character
				local rNow = kNow and kNow:FindFirstChild("HumanoidRootPart")
				local hNow = kNow and kNow:FindFirstChildOfClass("Humanoid")
				if rNow then
					rNow.CFrame = CFrame.lookAt(destPos, lookPos)
				end
				if hNow then
					hNow.WalkSpeed = 16
					hNow.JumpPower = 50
					hNow.JumpHeight = 7.2
				end
				sesi.pemainLolosKejar = sesi.pemainLolosKejar or {}
				sesi.pemainLolosKejar[pemain] = true
				pemain:SetAttribute("LolosKejarB03", true)
				sinkronkanToolPemain(pemain)
				sesi.tibaKembaliMenaraEvakuasi = true
				kirimMonologPemainT1(pemain, "Akhirnya keluar dari bawah tanah! Masuk ke Menara Sinyal, naik ke lantai 2 lalu lewat pintu belakang menuju puncak.")
				-- Langsung jalankan misi pribadi Menara Sinyal KHUSUS pemain ini begitu naik dari sumur (tidak perlu menunggu rekan tim lain!)
				if sesi.mulaiProgresPribadiMenaraPemain then
					sesi.mulaiProgresPribadiMenaraPemain(pemain)
				elseif not sesi.progresPribadiMenaraAktif and sesi.mulaiProgresPribadiMenara then
					sesi.mulaiProgresPribadiMenara()
				end
				task.delay(0.5, function()
					sesi.sedangNaikSumur[pemain] = nil
				end)
			end)
		end)
	end

	-- Helper khusus Admin Teleport: lompat cepat ke Bab 13 (Ruang Pengawas), Bab 14 (Labirin 6 Gen), Bab 15 (Gen 6 Terakhir), Bab 16 (Bengkel B-03 & Pemancar)
	function sesi.siapkanBabLabirinAdmin(babTarget)
		sesi.beguAulaBab12Nonaktif = true
		if sesi.matikanBeguAula then sesi.matikanBeguAula() end
		if sesi.matikanBeguLabirin then sesi.matikanBeguLabirin() end
		if sesi.hentikanKejarPelarian then sesi.hentikanKejarPelarian(false) end
		if sesi.bersihkanTerrainRuangAula then sesi.bersihkanTerrainRuangAula() end
		if sesi.bersihkanTerrainBawahTanah then sesi.bersihkanTerrainBawahTanah() end
		if sesi.bukaPenutupBesiLantai then sesi.bukaPenutupBesiLantai(false) end
		if sesi.aktifkanAulaAwal then sesi.aktifkanAulaAwal() end
		aturPromptSembunyiAula(false)
		if labirin then
			for _, inst in ipairs(labirin:GetDescendants()) do
				if inst:IsA("ProximityPrompt") and (inst.Name == "PromptSembunyiLemari" or inst.Name == "PromptSembunyiCeruk") then
					inst.Enabled = false
				end
			end
		end
		sorotTargetAula(nil)

		-- Reset status tahap Bab 16+ agar re-test dari admin selalu bersih
		sesi.modulRelaiDiambil = false
		sesi.modulRelaiTerpasang = false
		sesi.pemancarMenaraAktif = false
		sesi.teleponMenaraSelesai = false
		sesi.telMenaraDipakaiOleh = nil
		sesi.tibaKembaliMenaraEvakuasi = false
		aturVisualModulRelaiB03(true)
		aturPenutupJalurBalik(false, false)
		if prAmbilRelai and prAmbilRelai:IsA("ProximityPrompt") then prAmbilRelai.Enabled = false end
		if prNaikSumur and prNaikSumur:IsA("ProximityPrompt") then prNaikSumur.Enabled = false end
		for _, anggota in ipairs(daftarAktif()) do
			remoteCerita:FireClient(anggota, "kunci_sumur_tidak_bisa_naik")
		end
		if sesi.resetPuncakDanTeleponAdmin then sesi.resetPuncakDanTeleponAdmin() end

		-- Tandai 4 ruangan aula sudah tuntas & pintu Ruang Pengawas terbuka
		sesi.kunciGudangAlatDiambil = true
		sesi.gudangAlatTerbuka = true
		sesi.kunciRuangPompaDiambil = true
		sesi.ruangPompaTerbuka = true
		sesi.kunciRuangArsipDiambil = true
		sesi.ruangArsipTerbuka = true
		sesi.catatanArsipDibaca = true
		sesi.gambarPipaDibaca = true
		sesi.ruangPengawasTerbuka = true
		aturPromptPipa(false)
		if prGembokRP and prGembokRP:IsA("ProximityPrompt") then prGembokRP.Enabled = false end
		if rPengawas then
			bukaGembokDanPintu(rPengawas:FindFirstChild("GembokAngkaPengawas"), rPengawas:FindFirstChild("PintuPengawasModel"), 95)
			if babTarget >= 14 then
				kunciPintuPengawasKeAwal(false)
			end
		end
		if prDenah and prDenah:IsA("ProximityPrompt") then prDenah.Enabled = true end
		if prPintuBesi and prPintuBesi:IsA("ProximityPrompt") then prPintuBesi.Enabled = true end

		if babTarget >= 14 then
			-- Bab 14+: Denah sudah dibaca, Tool DenahLabirin masuk tas, Pintu Besi terbuka, Pintu ke lorong awal terkunci, & Generator 1-6 aktif!
			sesi.denahDibaca = true
			if prDenah and prDenah:IsA("ProximityPrompt") then prDenah.ActionText = "Lihat Ulang Denah" end
			sinkronkanToolRombongan()
			aturPromptGeneratorAktif(true)
			bukaPintuBesiLabirin(true)
		end

		if babTarget >= 13 and babTarget <= 14 and labirin then
			-- Reset penuh status generator ke 0/6 agar re-test Bab 13/14 setelah Bab 15/16 selalu bersih!
			sesi.jumlahGeneratorNyala = 0
			for idx = 1, 6 do
				local gMdl = labirin:FindFirstChild("Generator" .. idx)
				local prG = gMdl and gMdl:FindFirstChild("PromptNyalakanGenerator", true)
				sesi.progresGen[idx] = 0
				sesi.generatorNyala[idx] = false
				if prG and prG:IsA("ProximityPrompt") then
					prG.Enabled = (babTarget >= 14)
				end
				perbaruiTeksProgresGen(idx)
			end
		end

		if babTarget >= 15 and labirin then
			-- Bab 15: Generator 1-5 sudah 100%, tinggal Generator 6; Bab 16: Semua Generator 1-6 sudah 100%!
			local batasSelesai = (babTarget >= 16) and 6 or 5
			sesi.jumlahGeneratorNyala = 0
			for idx = 1, 6 do
				local gMdl = labirin:FindFirstChild("Generator" .. idx)
				local prG = gMdl and gMdl:FindFirstChild("PromptNyalakanGenerator", true)
				if idx <= batasSelesai then
					sesi.progresGen[idx] = 100
					sesi.generatorNyala[idx] = true
					sesi.jumlahGeneratorNyala += 1
					if prG and prG:IsA("ProximityPrompt") then prG.Enabled = false end
					tandaiGeneratorVisual(gMdl, idx)
				else
					sesi.progresGen[idx] = 0
					sesi.generatorNyala[idx] = false
					if prG and prG:IsA("ProximityPrompt") then prG.Enabled = true end
					perbaruiTeksProgresGen(idx)
				end
			end
			nyalakanLampuFolder("LampuSektor1", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			nyalakanLampuFolder("LampuLorongBiru", Color3.fromRGB(72, 176, 255), Color3.fromRGB(78, 184, 255), 1.0, 30)
			nyalakanLampuFolder("LampuSektor2", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			nyalakanLampuFolder("LampuSektorBaru", Color3.fromRGB(218, 230, 188), Color3.fromRGB(235, 242, 204), 0.9, 30)
			if babTarget >= 16 and sesi.aktifkanAksesModulRelai then
				sesi.aktifkanAksesModulRelai()
			end
		end
		if babTarget >= 14 and babTarget <= 15 then
			aturPromptSembunyiLabirin(true)
			if sesi.mulaiBeguLabirinGenerator then
				sesi.mulaiBeguLabirinGenerator()
			end
		else
			aturPromptSembunyiLabirin(false)
		end
		sinkronkanToolRombongan()

		return {
			rPengawas = rPengawas,
			labirin = labirin,
		}
	end
end

return Tahap1AulaServisService

