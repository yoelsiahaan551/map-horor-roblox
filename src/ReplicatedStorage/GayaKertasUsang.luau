-- GayaKertasUsang: Kertas cerita jadul foto-realistis (usang & robek alami dengan true transparency), font Antique, & ukuran 100% seragam!
local M = {}

M.UKURAN_MIN = Vector2.new(310, 265)
M.UKURAN_MAX = Vector2.new(450, 320)
M.POSISI = UDim2.fromScale(0.5, 0.46)
M.SIZE_SCALE = UDim2.fromScale(0.76, 0.58)
M.TEKSTUR_KERTAS = "rbxassetid://75727254136378"

M.FONT_JADUL = Enum.Font.Antique
M.WARNA_TINTA_JUDUL = Color3.fromRGB(88, 28, 18)
M.WARNA_TINTA_ISI = Color3.fromRGB(28, 20, 14)
M.WARNA_TINTA_REDUP = Color3.fromRGB(82, 62, 42)

function M.terapkan(frame, opts)
	opts = opts or {}
	local zBase = frame.ZIndex or 40

	for _, ch in ipairs(frame:GetChildren()) do
		if ch:IsA("UICorner") or ch:IsA("UIStroke") or ch:IsA("UISizeConstraint") or ch:IsA("UIGradient") or ch.Name == "DekorKertasUsang" then
			ch:Destroy()
		end
	end

	-- Wadah luar 100% transparan, ukuran seragam di seluruh game!
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = M.POSISI
	frame.Size = M.SIZE_SCALE
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0

	local sc = Instance.new("UISizeConstraint", frame)
	sc.MinSize = M.UKURAN_MIN
	sc.MaxSize = M.UKURAN_MAX

	local decor = Instance.new("Frame", frame)
	decor.Name = "DekorKertasUsang"
	decor.Size = UDim2.fromScale(1, 1)
	decor.BackgroundTransparency = 1
	decor.BorderSizePixel = 0
	decor.ZIndex = zBase

	-- Bayangan lembut bentuk kertas di belakang (menggunakan tekstur yang sama warna hitam transparan -> mengikuti lekuk robekan asli!)
	local bayangan = Instance.new("ImageLabel", decor)
	bayangan.Name = "BayanganKertas"
	bayangan.Position = UDim2.fromOffset(5, 7)
	bayangan.Size = UDim2.fromScale(1, 1)
	bayangan.BackgroundTransparency = 1
	bayangan.Image = M.TEKSTUR_KERTAS
	bayangan.ImageColor3 = Color3.fromRGB(0, 0, 0)
	bayangan.ImageTransparency = 0.58
	bayangan.ScaleType = Enum.ScaleType.Stretch
	bayangan.ZIndex = zBase - 1

	-- Lembar kertas tua robek foto-realistis (tanpa garis tepi muda, tanpa kotak palsu!)
	local lembar = Instance.new("ImageLabel", decor)
	lembar.Name = "LembarKertasFoto"
	lembar.Size = UDim2.fromScale(1, 1)
	lembar.BackgroundTransparency = 1
	lembar.Image = M.TEKSTUR_KERTAS
	lembar.ImageColor3 = Color3.fromRGB(238, 224, 198)
	lembar.ImageTransparency = 0
	lembar.ScaleType = Enum.ScaleType.Stretch
	lembar.ZIndex = zBase

	-- Garis tinta tipis halus di bawah judul dokumen (menyatu dengan teks, bukan garis tepi pinggiran!)
	local garisJudul = Instance.new("Frame", decor)
	garisJudul.Position = UDim2.fromOffset(32, 48)
	garisJudul.Size = UDim2.new(1, -64, 0, 1)
	garisJudul.BackgroundColor3 = Color3.fromRGB(82, 58, 36)
	garisJudul.BackgroundTransparency = 0.42
	garisJudul.BorderSizePixel = 0
	garisJudul.ZIndex = zBase + 1

	-- Stempel arsip pudar tipis di pojok kanan bawah
	local cap = Instance.new("TextLabel", decor)
	cap.AnchorPoint = Vector2.new(1, 1)
	cap.Position = UDim2.new(1, -34, 1, -54)
	cap.Size = UDim2.fromOffset(130, 20)
	cap.Rotation = -6
	cap.BackgroundTransparency = 1
	cap.Font = M.FONT_JADUL; cap.TextSize = 13
	cap.TextColor3 = Color3.fromRGB(112, 34, 24)
	cap.TextTransparency = 0.72
	cap.Text = opts.stempel or "ARSIP // KM 20"
	cap.ZIndex = zBase + 1
end

function M.gayaJudul(lbl, teks)
	lbl.Position = UDim2.fromOffset(32, 20)
	lbl.Size = UDim2.new(1, -64, 0, 24)
	lbl.BackgroundTransparency = 1
	lbl.Font = M.FONT_JADUL
	lbl.TextSize = 18
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = M.WARNA_TINTA_JUDUL
	if teks then lbl.Text = teks end
end

function M.gayaTombolTutup(btn, teks)
	for _, ch in ipairs(btn:GetChildren()) do
		if ch:IsA("UICorner") or ch:IsA("UIStroke") then ch:Destroy() end
	end
	btn.AnchorPoint = Vector2.new(0.5, 1)
	btn.Position = UDim2.new(0.5, 0, 1, -24)
	btn.Size = UDim2.fromOffset(136, 28)
	btn.BackgroundColor3 = Color3.fromRGB(54, 40, 28)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Font = M.FONT_JADUL
	btn.TextSize = 16
	btn.TextColor3 = Color3.fromRGB(240, 228, 202)
	if teks then btn.Text = teks end
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 2)
	local st = Instance.new("UIStroke", btn)
	st.Color = Color3.fromRGB(98, 76, 50); st.Thickness = 1
	btn.MouseEnter:Connect(function()
		if btn.BackgroundColor3 == Color3.fromRGB(54, 40, 28) then
			btn.BackgroundColor3 = Color3.fromRGB(70, 52, 36)
		end
	end)
	btn.MouseLeave:Connect(function()
		if btn.BackgroundColor3 == Color3.fromRGB(70, 52, 36) then
			btn.BackgroundColor3 = Color3.fromRGB(54, 40, 28)
		end
	end)
end

return M
