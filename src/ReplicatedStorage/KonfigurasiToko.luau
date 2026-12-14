-- KonfigurasiToko: konfigurasi terpusat Toko, Misi (Poin), & Event
-- =====================================================================
-- CARA MENGISI ID DI ROBLOX CREATOR DASHBOARD:
-- 1. Buka https://create.roblox.com/dashboard/creations -> pilih "Kereta Terakhir: KM 20"
-- 2. Untuk "Penanda Cahaya" (1x Pakai, 9 Robux):
--    Monetization -> Developer Products -> Create a Developer Product (9 Robux)
--    Salin Product ID ke KonfigurasiToko.ITEM.PenandaCahaya.id
-- 3. Untuk "Senter Dewa" (99 Robux) & "Stamina Tanpa Batas" (150 Robux):
--    Monetization -> Passes -> Create a Pass -> Sales -> Item for Sale -> Save
--    Salin Pass ID ke KonfigurasiToko.ITEM.SenterDewa.id & StaminaTanpaBatas.id
-- Selama `id` masih 0, tombol "Beli" item tersebut otomatis dinonaktifkan.
-- =====================================================================
local KonfigurasiToko = {}

KonfigurasiToko.IKON_TAS = "rbxassetid://91362212294609"
KonfigurasiToko.IKON_QUEST = "rbxassetid://134636672716036"
KonfigurasiToko.IKON_TOKEN = "rbxassetid://121115902218166"
-- Gambar tombol tiket HUD kiri
KonfigurasiToko.TIKET_TOKO = "rbxassetid://98910079217792"
KonfigurasiToko.TIKET_MISI = "rbxassetid://82900080543796"
KonfigurasiToko.TIKET_EVENT = "rbxassetid://75335232247490"
-- Aset tampilan Toko stasiun vintage
KonfigurasiToko.TOKO_HDR_STASIUN = "rbxassetid://121821923841637"
KonfigurasiToko.TOKO_BADGE_JUDUL = "rbxassetid://100906297722230"
KonfigurasiToko.TOKO_BTN_HIJAU = "rbxassetid://123426686830823"
KonfigurasiToko.TOKO_BTN_REDUP = "rbxassetid://109720007170695"
KonfigurasiToko.TOKO_BTN_DIMILIKI = "rbxassetid://100877606972566"
KonfigurasiToko.TOKO_BG_SENTER = "rbxassetid://104332965073751"
KonfigurasiToko.TOKO_BG_PENANDA = "rbxassetid://133194519742999"
KonfigurasiToko.TOKO_BG_STAMINA = "rbxassetid://101761499906551"
-- Isi panel Event (ubah saat ada event baru)
KonfigurasiToko.TEKS_EVENT = "Belum ada event yang berjalan.\nNantikan event berikutnya!"

KonfigurasiToko.URUTAN = { "PenandaCahaya", "SenterDewa", "StaminaTanpaBatas" }

KonfigurasiToko.ITEM = {
	PenandaCahaya = {
		jenis = "Product",
		id = 0, -- << ISI DEVELOPER PRODUCT ID "Penanda Cahaya" DI SINI
		nama = "Penanda Cahaya",
		deskripsi = "Tandai jalur untuk satu tim.",
		labelTag = "1x Pakai",
		hargaDasar = 9,
		ikon = "rbxassetid://128622819825140",
		atribut = "StokPenandaCahaya",
	},
	SenterDewa = {
		jenis = "GamePass",
		id = 0, -- << ISI GAME PASS ID "Senter Dewa" DI SINI
		nama = "Senter Dewa",
		deskripsi = "Gelap gulita jadi seterang siang! Sorotan super lebar & tembus jauh.",
		labelTag = "Permanen",
		hargaDasar = 99,
		ikon = "rbxassetid://106952678139750",
		atribut = "PunyaSenterDewa",
	},
	StaminaTanpaBatas = {
		jenis = "GamePass",
		id = 0, -- << ISI GAME PASS ID "Stamina Tanpa Batas" DI SINI
		nama = "Stamina Tanpa Batas",
		deskripsi = "Sprint tanpa menghabiskan stamina.",
		labelTag = "Eksklusif",
		hargaDasar = 49,
		ikon = "rbxassetid://116877467623898",
		atribut = "PunyaStaminaTanpaBatas",
	},
}

-- Bonus poin otomatis tiap kali pemain menamatkan Chapter 1 (+40 Poin per kemenangan baru)
KonfigurasiToko.POIN_PER_MENANG = 40

-- Daftar Misi (hadiah Poin).
-- Anda bisa bebas ubah judul, deskripsi, target, hadiahPoin, atau tambah misi baru di sini.
KonfigurasiToko.QUEST_MISI = {
	{
		id = "perbaiki_generator",
		judul = "Teknisi Bawah Tanah",
		deskripsi = "Nyalakan 3 generator di Aula Servis (bisa diulang).",
		target = 3,
		hadiahPoin = 50,
		berulang = true,
	},
	{
		id = "tamat_pertama",
		judul = "Selamat dari KM 20",
		deskripsi = "Tamatkan Chapter 1 dan hubungi 0417.",
		target = 1,
		hadiahPoin = 100,
	},
	{
		id = "pemancar_pulih",
		judul = "Pemancar Pulih",
		deskripsi = "Pasang relai dan aktifkan pemancar.",
		target = 1,
		hadiahPoin = 250,
	},
	{
		id = "tamat_mabar",
		judul = "Tamat Bareng Teman",
		deskripsi = "Tamatkan Chapter 1 dalam mode mabar.",
		target = 1,
		hadiahPoin = 500,
	},
}
KonfigurasiToko.EVENT_QUEST = KonfigurasiToko.QUEST_MISI

-- Penukaran Token: Lentera (semua lentera yang dibeli tetap ada di inventory di lobi & di game)
KonfigurasiToko.TUKAR_LENTERA = {
	{
		id = "lentera_minyak",
		nama = "Lentera Bebek",
		namaTool = "LenteraBebek",
		labelTag = "Eksklusif",
		deskripsi = "Lentera cahaya hangat berisi bebek lucu di dalamnya.",
		hargaToken = 2500,
		ikon = "rbxassetid://95541872806690",
		isi = "bebek",
		warnaLogam = Color3.fromRGB(116, 78, 48),
		warnaCahaya = Color3.fromRGB(255, 206, 102),
		brightness = 1.6,
		range = 24,
		percikan = false,
	},
	{
		id = "lentera_stasiun",
		nama = "Lentera Sapi",
		namaTool = "LenteraSapi",
		labelTag = "Eksklusif",
		deskripsi = "Lentera cahaya putih terang berisi sapi lucu di dalamnya.",
		hargaToken = 10000,
		ikon = "rbxassetid://87000623590620",
		isi = "sapi",
		warnaLogam = Color3.fromRGB(82, 88, 96),
		warnaCahaya = Color3.fromRGB(255, 255, 255),
		brightness = 2.1,
		range = 30,
		percikan = false,
	},
	{
		id = "lentera_pusaka",
		nama = "Lentera Kunang",
		namaTool = "LenteraKunang",
		labelTag = "Eksklusif",
		deskripsi = "Lentera kunang-kunang hijau bercahaya yang bergerak di dalamnya.",
		hargaToken = 25000,
		ikon = "rbxassetid://99314177674197",
		isi = "kunang",
		warnaLogam = Color3.fromRGB(54, 92, 62),
		warnaCahaya = Color3.fromRGB(110, 255, 138),
		brightness = 2.6,
		range = 36,
		percikan = true,
	},
}

KonfigurasiToko.SENTER_DEWA = {
	sorotUtama = { Brightness = 6.5, Range = 60, Angle = 82 },
	sorotLebar = { Brightness = 4.2, Range = 60, Angle = 120 },
	cahayaDekat = { Brightness = 1.6, Range = 45 },
}

return KonfigurasiToko
