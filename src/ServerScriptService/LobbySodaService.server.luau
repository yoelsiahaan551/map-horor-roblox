local Players = game:GetService("Players")

local bekasLemparan = {} -- [userId] = { Model, ... }

local function hapusBekasLemparan(userId)
	local daftar = bekasLemparan[userId]
	if not daftar then return end
	bekasLemparan[userId] = nil
	for _, m in ipairs(daftar) do
		if m and m.Parent then
			m:Destroy()
		end
	end
end

Players.PlayerRemoving:Connect(function(pemain)
	hapusBekasLemparan(pemain.UserId)
end)

-- Jika pemain keluar dari area map lobi (berangkat naik kereta / pindah ke hutan), hapus bekas lemparannya
task.spawn(function()
	while true do
		task.wait(1.5)
		for userId, _ in pairs(bekasLemparan) do
			local plr = Players:GetPlayerByUserId(userId)
			if not plr then
				hapusBekasLemparan(userId)
			else
				local kar = plr.Character
				local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
				if hrp and math.abs(hrp.Position.X) > 500 then
					hapusBekasLemparan(userId)
				end
			end
		end
	end
end)

local rasaSoda = {
	{ nama = "Cola Merah", warna = Color3.fromRGB(198, 36, 32), label = "COLA", buih = Color3.fromRGB(255, 232, 210) },
	{ nama = "Soda Lemon", warna = Color3.fromRGB(56, 168, 68), label = "LEMON", buih = Color3.fromRGB(224, 255, 212) },
	{ nama = "Soda Jeruk", warna = Color3.fromRGB(232, 124, 30), label = "JERUK", buih = Color3.fromRGB(255, 234, 188) },
	{ nama = "Soda Biru", warna = Color3.fromRGB(40, 122, 208), label = "SODA", buih = Color3.fromRGB(206, 238, 255) },
}

local function buatToolSoda(pilihan, pemilik)
	local tool = Instance.new("Tool")
	tool.Name = "MinumanSoda"
	tool.ToolTip = pilihan.nama .. " — Klik untuk minum sampai habis"
	tool.CanBeDropped = false
	tool:SetAttribute("SisaTegukan", 1)
	tool:SetAttribute("NamaRasa", pilihan.nama)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Shape = Enum.PartType.Cylinder
	handle.Size = Vector3.new(0.82, 0.44, 0.44)
	handle.Color = pilihan.warna
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	for idx, offX in ipairs({ 0.41, -0.41 }) do
		local tutup = Instance.new("Part")
		tutup.Name = "TutupKaleng_" .. idx
		tutup.Shape = Enum.PartType.Cylinder
		tutup.Size = Vector3.new(0.05, 0.42, 0.42)
		tutup.Color = Color3.fromRGB(214, 220, 226)
		tutup.Material = Enum.Material.Metal
		tutup.CanCollide = false
		tutup.Massless = true
		tutup.Parent = tool
		local w = Instance.new("Weld")
		w.Part0 = handle
		w.Part1 = tutup
		w.C0 = CFrame.new(offX, 0, 0)
		w.Parent = tutup
	end

	local gripNormal = CFrame.new(0, -0.10, 0) * CFrame.Angles(0, 0, math.rad(90))
	local gripMinum = CFrame.new(0.04, 0.08, -0.12) * CFrame.Angles(math.rad(-52), math.rad(12), math.rad(90))
	tool.Grip = gripNormal

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui", handle)
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 90
		local t = Instance.new("TextLabel", sg)
		t.Size = UDim2.fromScale(0.9, 0.65); t.Position = UDim2.fromScale(0.05, 0.17)
		t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.Text = pilihan.label; t.TextColor3 = Color3.fromRGB(250, 248, 240); t.TextScaled = true
	end

	local buih = Instance.new("ParticleEmitter", handle)
	buih.Name = "BuihSoda"; buih.Enabled = false
	buih.Color = ColorSequence.new(pilihan.buih)
	buih.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08), NumberSequenceKeypoint.new(1, 0.01) })
	buih.Lifetime = NumberRange.new(0.25, 0.55); buih.Rate = 30; buih.Speed = NumberRange.new(1.5, 3.2)
	buih.SpreadAngle = Vector2.new(35, 35); buih.EmissionDirection = Enum.NormalId.Right

	local sBuka = Instance.new("Sound", handle)
	sBuka.Name = "SuaraBukaSoda"; sBuka.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"; sBuka.Volume = 0.70; sBuka.PlaybackSpeed = 2.1

	local sMinum = Instance.new("Sound", handle)
	sMinum.Name = "SuaraMinum"; sMinum.SoundId = "rbxasset://sounds/action_swim.mp3"; sMinum.Volume = 0.68; sMinum.PlaybackSpeed = 1.45

	local sedangMinum = false
	local sudahDilempar = false

	local function lemparBotolKosong(kar, hrp)
		if pemilik and pemilik:GetAttribute("DalamRombongan") then return end
		if math.abs(hrp.Position.X) > 450 then return end
		local wadah = Instance.new("Model")
		wadah.Name = "BotolSodaLempar"

		local startPos = hrp.Position + hrp.CFrame.LookVector * 2.1 + hrp.CFrame.RightVector * 0.7 + Vector3.new(0, 1.35, 0)
		local botol = Instance.new("Part")
		botol.Name = "Botol"
		botol.Shape = Enum.PartType.Cylinder
		botol.Size = Vector3.new(0.84, 0.45, 0.45)
		botol.Color = pilihan.warna
		botol.Material = Enum.Material.Metal
		botol.CanCollide = true
		botol.Anchored = false
		botol.Massless = true
		botol.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0.35, 0.48, 1.0, 1.0)
		botol.CFrame = CFrame.new(startPos) * CFrame.Angles(0, 0, math.rad(90))
		botol.Parent = wadah

		for idx, offX in ipairs({ 0.42, -0.42 }) do
			local tutup = Instance.new("Part")
			tutup.Name = "Tutup_" .. idx
			tutup.Shape = Enum.PartType.Cylinder
			tutup.Size = Vector3.new(0.05, 0.43, 0.43)
			tutup.Color = Color3.fromRGB(214, 220, 226)
			tutup.Material = Enum.Material.Metal
			tutup.CanCollide = false
			tutup.Massless = true
			tutup.CFrame = botol.CFrame * CFrame.new(offX, 0, 0)
			tutup.Parent = wadah
			local wc = Instance.new("WeldConstraint")
			wc.Part0 = botol
			wc.Part1 = tutup
			wc.Parent = tutup
		end

		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new("SurfaceGui", botol)
			sg.Face = face
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 90
			local t = Instance.new("TextLabel", sg)
			t.Size = UDim2.fromScale(0.9, 0.65); t.Position = UDim2.fromScale(0.05, 0.17)
			t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.Text = pilihan.label; t.TextColor3 = Color3.fromRGB(250, 248, 240); t.TextScaled = true
		end

		local sLempar = Instance.new("Sound", botol)
		sLempar.SoundId = "rbxasset://sounds/action_jump.mp3"
		sLempar.Volume = 0.35
		sLempar.PlaybackSpeed = 1.65

		local sPantul = Instance.new("Sound", botol)
		sPantul.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
		sPantul.Volume = 0.55
		sPantul.PlaybackSpeed = 1.85

		local lastHit = 0
		botol.Touched:Connect(function(hit)
			if not hit or hit:IsDescendantOf(kar) or hit:IsDescendantOf(wadah) then return end
			if not hit.CanCollide then return end
			local now = os.clock()
			if now - lastHit < 0.18 then return end
			local spd = botol.AssemblyLinearVelocity.Magnitude
			if spd < 4.5 then return end
			lastHit = now
			sPantul.Volume = math.clamp(spd / 45, 0.15, 0.72)
			sPantul.PlaybackSpeed = 1.55 + math.random() * 0.55
			sPantul:Play()
		end)

		wadah.Parent = workspace
		pcall(function() botol:SetNetworkOwner(nil) end)

		local dir = hrp.CFrame.LookVector
		botol.AssemblyLinearVelocity = dir * 48 + Vector3.new(0, 14, 0)
		botol.AssemblyAngularVelocity = Vector3.new(math.random(-18, 18), math.random(-14, 14), math.random(-18, 18))
		sLempar:Play()

		-- Batasi maksimal 1 botol lemparan aktif per pemain & hapus otomatis setelah 25 detik
		if pemilik then
			local uid = pemilik.UserId
			bekasLemparan[uid] = bekasLemparan[uid] or {}
			for _, lama in ipairs(bekasLemparan[uid]) do
				if lama and lama.Parent then lama:Destroy() end
			end
			bekasLemparan[uid] = { wadah }
		end
		game:GetService("Debris"):AddItem(wadah, 25)
	end

	tool.Activated:Connect(function()
		if sedangMinum or sudahDilempar then return end
		local kar = tool.Parent
		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then return end

		-- Harus diminum sampai habis dulu baru bisa dilempar!
		if tool:GetAttribute("Kosong") == true then
			sudahDilempar = true
			kar:SetAttribute("SedangLemparSoda", true)
			task.delay(0.32, function()
				if kar and kar.Parent then
					kar:SetAttribute("SedangLemparSoda", false)
				end
			end)
			lemparBotolKosong(kar, hrp)
			if tool and tool.Parent then
				tool:Destroy()
			end
			return
		end

		if (tonumber(tool:GetAttribute("SisaTegukan")) or 0) <= 0 then return end

		-- Pemain meminum soda lagi -> hapus bekas botol yang sebelumnya dilempar oleh pemain ini
		if pemilik then
			hapusBekasLemparan(pemilik.UserId)
		end

		sedangMinum = true
		tool:SetAttribute("SisaTegukan", 0)

		-- Buka kaleng (pssshh!) + aktifkan animasi lengan & kepala minum di klien
		sBuka:Play()
		buih.Enabled = true
		kar:SetAttribute("SedangMinumSoda", true)
		task.wait(0.24)

		tool.Grip = gripMinum
		sMinum:Play()
		task.wait(1.15)

		if buih and buih.Parent then buih.Enabled = false end
		tool.Grip = gripNormal
		if kar and kar.Parent then
			kar:SetAttribute("SedangMinumSoda", false)
		end

		-- Efek segar ringan (+2 WalkSpeed selama 4 detik)
		local wsAwal = hum.WalkSpeed
		if wsAwal >= 14 and wsAwal <= 17 then
			hum.WalkSpeed = wsAwal + 2
			task.delay(4.0, function()
				if hum and hum.Parent and hum.WalkSpeed == wsAwal + 2 then
					hum.WalkSpeed = wsAwal
				end
			end)
		end

		-- Soda habis -> tetap di tangan sebagai botol kosong yang bisa dilempar saat diklik lagi
		if tool and tool.Parent then
			tool:SetAttribute("Kosong", true)
			tool.Name = "BotolSodaKosong"
			tool.ToolTip = pilihan.nama .. " (Kosong) — Klik untuk lempar!"
		end
		sedangMinum = false
	end)

	return tool
end

local lobby = workspace:WaitForChild("HorrorLobby")
local cooldown = {}
local rng = Random.new()

local function pasangMesin(mesin)
	local bodi = mesin:WaitForChild("BodiUtama", 5)
	if not bodi then return end
	local prompt = bodi:WaitForChild("PromptBeliSoda", 5)
	if not prompt then return end
	local lampuLub = mesin:FindFirstChild("LampuLubangAmbil")
	local plLub = lampuLub and lampuLub:FindFirstChild("CahayaLubang")

	prompt.Triggered:Connect(function(pemain)
		if not pemain or pemain.Parent ~= Players then return end
		if pemain:GetAttribute("DalamRombongan") then return end
		local hrp = pemain.Character and pemain.Character:FindFirstChild("HumanoidRootPart")
		if not hrp or math.abs(hrp.Position.X) > 450 or (hrp.Position - bodi.Position).Magnitude > 18 then return end
		local now = os.clock()
		if cooldown[pemain.UserId] and (now - cooldown[pemain.UserId]) < 1.0 then return end
		cooldown[pemain.UserId] = now

		if plLub then plLub.Brightness = 2.4 end
		task.delay(0.75, function() if plLub then plLub.Brightness = 0.65 end end)

		local kar = pemain.Character
		for _, wadah in ipairs({ kar, pemain.Backpack }) do
			if wadah then
				for _, ch in ipairs(wadah:GetChildren()) do
					if ch:IsA("Tool") and (ch.Name == "MinumanSoda" or ch.Name == "BotolSodaKosong") then
						ch:Destroy()
					end
				end
			end
		end

		local pilihan = rasaSoda[rng:NextInteger(1, #rasaSoda)]
		local tool = buatToolSoda(pilihan, pemain)
		tool.Parent = pemain.Backpack

		local hum = kar and kar:FindFirstChildOfClass("Humanoid")
		if hum then
			task.delay(0.30, function()
				if hum.Parent and tool.Parent == pemain.Backpack then
					hum:EquipTool(tool)
				end
			end)
		end
	end)
end

local jumlahMesin = 0
for _, ch in ipairs(lobby:GetChildren()) do
	if ch:IsA("Model") and string.sub(ch.Name, 1, 16) == "MesinMinumanSoda" then
		pasangMesin(ch)
		jumlahMesin += 1
	end
end

print("[LobbySoda] " .. jumlahMesin .. " Mesin Minuman Bersoda (minum habis + lempar botol kosong) siap!")
