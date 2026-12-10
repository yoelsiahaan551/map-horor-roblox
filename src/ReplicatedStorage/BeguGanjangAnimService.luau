local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local BeguGanjangAnimService = {}

local FINGER_NAMES_L = { "Thumb_L", "Index_L", "Middle_L", "Ring_L", "Pinky_L" }
local FINGER_NAMES_R = { "Thumb_R", "Index_R", "Middle_R", "Ring_R", "Pinky_R" }

local function easeInOutCubic(t: number): number
	local u = math.clamp(t, 0, 1)
	if u < 0.5 then
		return 4 * u * u * u
	end
	return 1 - ((-2 * u + 2) ^ 3) / 2
end

function BeguGanjangAnimService.mulaiAnimasiPenampakan(model: Instance, durasi: number?): () -> ()
	if not model or not model.Parent then
		return function() end
	end

	local bones: { [string]: Bone } = {}
	local motors: { [string]: Motor6D } = {}
	local baseC0: { [string]: CFrame } = {}
	local tubuhPart: MeshPart? = nil
	local rambutPart: MeshPart? = nil
	local auraHolder: BasePart? = nil
	local headPart: BasePart? = nil
	local upperTorsoPart: BasePart? = nil
	local lowerTorsoPart: BasePart? = nil
	local isRealistis = (model:GetAttribute("IsR15Realistis") == true)
	local function scanPartsAndBones()
		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("Bone") and not bones[desc.Name] then
				bones[desc.Name] = desc
				desc.Transform = CFrame.identity
			elseif desc:IsA("Motor6D") and not motors[desc.Name] then
				motors[desc.Name] = desc
				baseC0[desc.Name] = desc.C0
			elseif desc:IsA("MeshPart") then
				if desc.Name == "BeguGanjang_Tubuh" then
					tubuhPart = desc
				elseif desc.Name == "BeguGanjang_Rambut" then
					rambutPart = desc
				elseif desc.Name == "Head" then
					headPart = desc
				elseif desc.Name == "UpperTorso" then
					upperTorsoPart = desc
				elseif desc.Name == "LowerTorso" then
					lowerTorsoPart = desc
				end
			elseif desc:IsA("BasePart") and desc.Name == "AuraBayanganHolder" then
				auraHolder = desc
			end
		end
	end
	scanPartsAndBones()
	local function setM(name: string, delta: CFrame)
		local m = motors[name]
		local b = baseC0[name]
		if m and b and m.Parent then
			m.C0 = b * delta
		end
	end

	-- Tetap gunakan Transparency = 0 (opaque) agar kaca jendela pos tidak membuat mesh tembus/hilang di render pass transparan.
	-- Efek "wujud & tinggi tertutup bayangan dulu" dibuat lewat Highlight hitam pekat (FillTransparency 0 -> 0.86) + jongkok rendah -5.2 studs lalu bangkit perlahan.
	if tubuhPart then
		tubuhPart.Transparency = 0
	end
	if rambutPart then
		rambutPart.Transparency = 0
	end

	local anim = model:FindFirstChildOfClass("AnimationController")
	if anim then
		-- Reset any leftover tracks if present
		for _, child in ipairs(anim:GetChildren()) do
			if child:IsA("Animator") then
				for _, track in ipairs(child:GetPlayingAnimationTracks()) do
					track:Stop(0)
				end
			end
		end
	end

	-- Pasang emitter aura bayangan langsung mengikuti Head, Chest, dan Pelvis agar siluet kabut hitam menyelimuti seluruh tubuh yang bangkit
	local function buatAuraAttachment(nama: string): Attachment?
		if not auraHolder then return nil end
		local att = auraHolder:FindFirstChild(nama)
		if not att then
			att = Instance.new("Attachment")
			att.Name = nama
			att.Parent = auraHolder

			local peHitam = Instance.new("ParticleEmitter")
			peHitam.Name = "AuraBayanganHitam"
			peHitam.Texture = "rbxasset://textures/particles/smoke_main.dds"
			peHitam.Color = ColorSequence.new(Color3.fromRGB(2, 3, 5))
			peHitam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.18, 0.06),
				NumberSequenceKeypoint.new(0.65, 0.26),
				NumberSequenceKeypoint.new(1, 1),
			})
			peHitam.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 2.8),
				NumberSequenceKeypoint.new(0.5, 4.0),
				NumberSequenceKeypoint.new(1, 5.2),
			})
			peHitam.Lifetime = NumberRange.new(0.85, 1.45)
			peHitam.Rate = 75
			peHitam.Speed = NumberRange.new(0.25, 1.1)
			peHitam.SpreadAngle = Vector2.new(180, 180)
			peHitam.RotSpeed = NumberRange.new(-42, 42)
			peHitam.LightEmission = 0
			peHitam.LightInfluence = 0.05
			peHitam.ZOffset = 1.6
			peHitam.Parent = att

			local peKabut = Instance.new("ParticleEmitter")
			peKabut.Name = "AuraBayanganDingin"
			peKabut.Texture = "rbxasset://textures/particles/smoke_main.dds"
			peKabut.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 76, 110)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 28, 44)),
			})
			peKabut.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.36),
				NumberSequenceKeypoint.new(0.75, 0.62),
				NumberSequenceKeypoint.new(1, 1),
			})
			peKabut.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 3.0),
				NumberSequenceKeypoint.new(0.6, 4.4),
				NumberSequenceKeypoint.new(1, 5.6),
			})
			peKabut.Lifetime = NumberRange.new(0.95, 1.55)
			peKabut.Rate = 55
			peKabut.Speed = NumberRange.new(0.35, 1.35)
			peKabut.SpreadAngle = Vector2.new(180, 180)
			peKabut.RotSpeed = NumberRange.new(-30, 30)
			peKabut.LightEmission = 0.24
			peKabut.LightInfluence = 0
			peKabut.ZOffset = 0.4
			peKabut.Parent = att
		end
		return att :: Attachment
	end

	local attKepala = buatAuraAttachment("AttAuraKepala")
	local attDada = buatAuraAttachment("AttAuraDada")
	local attPinggul = buatAuraAttachment("AttAuraPinggul")

	-- Highlight aura bayangan khusus pada Tubuh & Rambut (Occluded) agar di awal seluruh tubuh terlihat sebagai siluet bayangan hitam beraura dingin, lalu perlahan menyingkap detail tubuh arang
	local function buatShadowHighlight(target: MeshPart?): Highlight?
		if not target then return nil end
		local hl = target:FindFirstChild("AuraShadowHighlight") :: Highlight?
		if not hl then
			hl = Instance.new("Highlight")
			hl.Name = "AuraShadowHighlight"
			hl.Adornee = target
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.FillColor = Color3.fromRGB(2, 3, 5)
			hl.FillTransparency = 0.0
			hl.OutlineColor = Color3.fromRGB(64, 102, 148)
			hl.OutlineTransparency = 0.35
			hl.Parent = target
		end
		return hl
	end

	local hlTubuh = buatShadowHighlight(tubuhPart)
	local hlRambut = buatShadowHighlight(rambutPart)

	local initialEmitted = false

	-- Cari lampu rim tipis pada model untuk fade-in perlahan agar tubuh tidak langsung terang di awal
	local cahayaTubuh = model:FindFirstChild("CahayaPenampakan", true)
	local sorotDepan = model:FindFirstChild("SorotDepanBeguGanjang", true)
	local spDepan = sorotDepan and sorotDepan:FindFirstChildOfClass("SpotLight")
	if cahayaTubuh and cahayaTubuh:IsA("PointLight") then
		cahayaTubuh.Brightness = 0
		TweenService:Create(cahayaTubuh, TweenInfo.new(2.3, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Brightness = 0.68,
		}):Play()
	end
	if spDepan then
		spDepan.Brightness = 0
		TweenService:Create(spDepan, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Brightness = 1.25,
		}):Play()
	end

	local t0 = os.clock()
	local maxDur = durasi or 5.2
	local active = true
	local conn: RBXScriptConnection

	local function stopFn()
		if not active then return end
		active = false
		if conn then
			conn:Disconnect()
		end
		for _, bone in pairs(bones) do
			if bone.Parent then
				bone.Transform = CFrame.identity
			end
		end
		for name, m in pairs(motors) do
			if m.Parent and baseC0[name] then
				m.C0 = baseC0[name]
			end
		end
	end

	conn = RunService.RenderStepped:Connect(function()
		if not active or not model.Parent then
			stopFn()
			return
		end

		local t = os.clock() - t0
		if t > maxDur then
			stopFn()
			return
		end

		if not bones.Head or not tubuhPart or not auraHolder then
			scanPartsAndBones()
			if auraHolder and not attDada then
				attKepala = buatAuraAttachment("AttAuraKepala")
				attDada = buatAuraAttachment("AttAuraDada")
				attPinggul = buatAuraAttachment("AttAuraPinggul")
			end
			if tubuhPart and not hlTubuh then
				tubuhPart.Transparency = 0
				hlTubuh = buatShadowHighlight(tubuhPart)
			end
			if rambutPart and not hlRambut then
				rambutPart.Transparency = 0
				hlRambut = buatShadowHighlight(rambutPart)
			end
		end

		-- Fase 0..0.75s: Merunduk rendah (-5.2 studs) sebagai siluet bayangan hitam pekat beraura biru-gelap + hanya mata putih kebiruan yang menusuk
		-- Fase 0.75..2.75s: Aura bayangan bangkit menegak perlahan ke tinggi penuh ~12.2 studs sambil siluet bayangan menyingkap tekstur arang & kepala menoleh ke pemain
		-- Fase 2.75s+: Menahan tatapan tinggi menjulang dengan jari bergerak pelan
		local riseAlpha = easeInOutCubic((t - 0.75) / 2.00)
		local bodyAlpha = easeInOutCubic((t - 0.90) / 1.85)
		local turnAlpha = easeInOutCubic((t - 0.95) / 1.25)
		local breathe = math.sin(t * 1.45)
		local microTwitch = math.sin(t * 2.9) * math.rad(0.65) * turnAlpha

		local fillT = 0.86 * bodyAlpha
		local outlineT = 0.35 + 0.30 * bodyAlpha
		if hlTubuh then
			hlTubuh.FillTransparency = fillT
			hlTubuh.OutlineTransparency = outlineT
		end
		if hlRambut then
			hlRambut.FillTransparency = fillT
			hlRambut.OutlineTransparency = outlineT
		end

		if isRealistis and motors.Root then
			local riseY = -4.2 * (1 - riseAlpha)
			setM("Root", CFrame.new(0, riseY, 0))
			local hunchW = math.rad(-22.0) * (1 - riseAlpha) + math.rad(-12.0) * riseAlpha
			setM("Waist", CFrame.Angles(hunchW + breathe * math.rad(0.8), math.rad(6.0) * (1 - turnAlpha), 0))
			local yawH = math.rad(28.0) * (1 - turnAlpha) + microTwitch
			local pitchH = math.rad(16.0) * (1 - riseAlpha) + math.rad(12.0) * riseAlpha
			local rollH = math.rad(10.0) - math.rad(2.5) * turnAlpha
			setM("Neck", CFrame.Angles(pitchH, yawH, rollH))
			setM("LeftShoulder", CFrame.Angles(math.rad(10.0), 0, math.rad(9.0) + breathe * math.rad(0.5)))
			setM("RightShoulder", CFrame.Angles(math.rad(10.0), 0, math.rad(-9.0) - breathe * math.rad(0.5)))
			setM("LeftElbow", CFrame.Angles(math.rad(18.0), 0, 0))
			setM("RightElbow", CFrame.Angles(math.rad(18.0), 0, 0))
			if auraHolder and auraHolder.Parent then
				if upperTorsoPart then auraHolder.CFrame = CFrame.new(upperTorsoPart.Position) end
				if attKepala and headPart then attKepala.WorldPosition = headPart.Position end
				if attDada and upperTorsoPart then attDada.WorldPosition = upperTorsoPart.Position end
				if attPinggul and lowerTorsoPart then attPinggul.WorldPosition = lowerTorsoPart.Position end
				if not initialEmitted then
					initialEmitted = true
					for _, d in ipairs(auraHolder:GetDescendants()) do
						if d:IsA("ParticleEmitter") then d:Emit(18) end
					end
				end
			end
			return
		end

		if bones.Root then
			-- Mulai -5.2 studs merunduk rendah di dalam aura bayangan bawah, lalu bangkit perlahan ke tinggi penuh
			local riseY = -5.2 * (1 - riseAlpha)
			bones.Root.Transform = CFrame.new(0, riseY, 0)
		end

		if bones.Spine then
			local bend = math.rad(14.0) * (1 - riseAlpha) + math.rad(-0.6) * riseAlpha
			bones.Spine.Transform = CFrame.Angles(bend + breathe * math.rad(0.45), 0, 0)
		end

		if bones.Chest then
			local bend = math.rad(16.0) * (1 - riseAlpha) + math.rad(-0.8) * riseAlpha
			local yaw = math.rad(5.0) * (1 - turnAlpha)
			bones.Chest.Transform = CFrame.Angles(bend + breathe * math.rad(0.6), yaw, math.rad(0.5))
		end

		if auraHolder and auraHolder.Parent then
			local chestPos = bones.Chest and bones.Chest.TransformedWorldCFrame.Position
			if chestPos then
				auraHolder.CFrame = CFrame.new(chestPos)
			end
			if attKepala and bones.Head then
				attKepala.WorldPosition = bones.Head.TransformedWorldCFrame.Position
			end
			if attDada and bones.Chest then
				attDada.WorldPosition = bones.Chest.TransformedWorldCFrame.Position
			end
			if attPinggul and bones.Pelvis then
				attPinggul.WorldPosition = bones.Pelvis.TransformedWorldCFrame.Position
			end
			if not initialEmitted then
				initialEmitted = true
				for _, d in ipairs(auraHolder:GetDescendants()) do
					if d:IsA("ParticleEmitter") then
						d:Emit(24)
					end
				end
			end
		end

		if bones.Neck then
			local yaw = math.rad(11.0) * (1 - turnAlpha)
			local pitch = math.rad(-10.0) * (1 - riseAlpha) + math.rad(-2.0) * riseAlpha
			local roll = math.rad(2.5) - math.rad(0.8) * turnAlpha
			bones.Neck.Transform = CFrame.Angles(pitch, yaw, roll)
		end

		if bones.Head then
			local yaw = math.rad(28.0) * (1 - turnAlpha) + microTwitch
			local pitch = math.rad(-14.0) * (1 - riseAlpha) + math.rad(-4.5) * riseAlpha
			local roll = math.rad(10.0) - math.rad(1.2) * turnAlpha
			bones.Head.Transform = CFrame.Angles(pitch, yaw, roll)
		end

		-- Lengan panjang menggantung hampir diam dengan ayunan napas sangat tipis
		if bones.UpperArm_L then
			bones.UpperArm_L.Transform = CFrame.Angles(math.rad(1.4), 0, math.rad(-1.6) + breathe * math.rad(0.4))
		end
		if bones.UpperArm_R then
			bones.UpperArm_R.Transform = CFrame.Angles(math.rad(1.4), 0, math.rad(1.6) - breathe * math.rad(0.4))
		end
		if bones.Forearm_L then
			bones.Forearm_L.Transform = CFrame.Angles(math.rad(-3.2), 0, 0)
		end
		if bones.Forearm_R then
			bones.Forearm_R.Transform = CFrame.Angles(math.rad(-3.2), 0, 0)
		end

		-- Jari panjang sedikit melengkung bergerak pelan asimetris
		for i, prefix in ipairs(FINGER_NAMES_L) do
			local phase = t * 2.1 + i * 0.95
			local wave = 0.5 + 0.5 * math.sin(phase)
			local b1 = bones[prefix .. "_1"]
			local b2 = bones[prefix .. "_2"]
			local b3 = bones[prefix .. "_3"]
			if b1 then
				b1.Transform = CFrame.Angles(0, 0, math.rad(4 + 14 * wave))
			end
			if b2 then
				b2.Transform = CFrame.Angles(0, 0, math.rad(6 + 18 * wave))
			end
			if b3 then
				b3.Transform = CFrame.Angles(0, 0, math.rad(5 + 21 * wave))
			end
		end

		for i, prefix in ipairs(FINGER_NAMES_R) do
			local phase = t * 1.9 + i * 1.05 + 1.8
			local wave = 0.5 + 0.5 * math.sin(phase)
			local b1 = bones[prefix .. "_1"]
			local b2 = bones[prefix .. "_2"]
			local b3 = bones[prefix .. "_3"]
			if b1 then
				b1.Transform = CFrame.Angles(0, 0, -math.rad(4 + 14 * wave))
			end
			if b2 then
				b2.Transform = CFrame.Angles(0, 0, -math.rad(6 + 18 * wave))
			end
			if b3 then
				b3.Transform = CFrame.Angles(0, 0, -math.rad(5 + 21 * wave))
			end
		end
	end)

	return stopFn
end

-- Animasi prosedural JALAN MENGENDAP HOROR (stalking) & LARI MENERKAM dengan aura bayangan rapi menempel tubuh untuk Begu Ganjang (Bab 12 Aula)
-- Sumbu tulang terverifikasi dari rig Blender:
--   Spine/Chest/Neck/Head: up=(0,+1,0), look=(0,0,-1) -> X NEGATIF = condong/membungkuk maju (-Z)
--   Thigh/Shin/UpperArm/Forearm: up=(0,-1,0), look=(0,0,+1) -> X POSITIF = ayun/tekuk ke DEPAN (-Z), X NEGATIF = ke BELAKANG (+Z)
function BeguGanjangAnimService.mulaiAnimasiPatroliKejar(model: Instance, onStep: ((string, string?) -> ())?): () -> ()
	if not model or not model.Parent then
		return function() end
	end

	local bones: { [string]: Bone } = {}
	local motors: { [string]: Motor6D } = {}
	local baseC0: { [string]: CFrame } = {}
	local r15Parts: { [string]: BasePart } = {}
	local rootPart: BasePart? = nil
	local auraHolder: BasePart? = nil
	local isRealistis = (model:GetAttribute("IsR15Realistis") == true)
	local function scanBones()
		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("Bone") and not bones[desc.Name] then
				bones[desc.Name] = desc
				desc.Transform = CFrame.identity
			elseif desc:IsA("Motor6D") and not motors[desc.Name] then
				motors[desc.Name] = desc
				baseC0[desc.Name] = desc.C0
			elseif desc:IsA("BasePart") then
				if desc.Name == "RootPart" or desc.Name == "HumanoidRootPart" then
					rootPart = desc
				elseif desc.Name == "AuraBayanganHolder" then
					auraHolder = desc
				elseif desc.Name == "UpperTorso" or desc.Name == "LowerTorso" or desc.Name == "Head"
					or desc.Name == "LeftLowerLeg" or desc.Name == "RightLowerLeg"
					or desc.Name == "LeftFoot" or desc.Name == "RightFoot" then
					r15Parts[desc.Name] = desc
				end
			end
		end
	end
	scanBones()
	local function setMotor(name: string, delta: CFrame)
		local m = motors[name]
		local b = baseC0[name]
		if m and b and m.Parent then
			m.C0 = b * delta
		end
	end

	-- Anchor lokal khusus klien (60 FPS) untuk aura bayangan kabut gelap tipis & bara abu horor (TANPA part primitif tempelan!)
	local shroudAnchor = Instance.new("Part")
	shroudAnchor.Name = "AuraShroudClientAnchor"
	shroudAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
	shroudAnchor.Transparency = 1
	shroudAnchor.Anchored = true
	shroudAnchor.CanCollide = false
	shroudAnchor.CanQuery = false
	shroudAnchor.CanTouch = false
	shroudAnchor.CastShadow = false
	shroudAnchor.CFrame = model:GetPivot()
	shroudAnchor.Parent = model

	local COLOR_PATROL_SHROUD = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 4, 7)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 16, 22)),
	})
	local COLOR_CHASE_SHROUD = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 2, 3)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(56, 6, 8)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 2, 3)),
	})

	local shroudEmitters: { ParticleEmitter } = {}
	local trailEmitters: { ParticleEmitter } = {}

	local function buatZonaAura(nama: string, szStart: number, szMid: number, szEnd: number, rate: number, locked: boolean, speedMax: number, lifeMin: number, lifeMax: number, accelY: number, zOff: number): Attachment
		local att = Instance.new("Attachment")
		att.Name = nama
		att.Parent = shroudAnchor

		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Shroud_" .. nama
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Color = COLOR_PATROL_SHROUD
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.24, locked and 0.32 or 0.46),
			NumberSequenceKeypoint.new(0.74, locked and 0.62 or 0.74),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, szStart),
			NumberSequenceKeypoint.new(0.45, szMid),
			NumberSequenceKeypoint.new(1, szEnd),
		})
		pe.Lifetime = NumberRange.new(lifeMin, lifeMax)
		pe.Rate = rate
		pe.Speed = NumberRange.new(speedMax * 0.25, speedMax)
		pe.Drag = locked and 4.8 or 2.8
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.RotSpeed = NumberRange.new(-26, 26)
		pe.Rotation = NumberRange.new(0, 360)
		pe.Acceleration = Vector3.new(0, accelY, 0)
		pe.LightEmission = 0
		pe.LightInfluence = 0.08
		pe.LockedToPart = locked
		pe.ZOffset = zOff
		pe.Parent = att

		if locked then
			table.insert(shroudEmitters, pe)
		else
			table.insert(trailEmitters, pe)
		end
		return att
	end

	-- Untuk model R15 realistis, kabut dibuat SANGAT TIPIS di kaki/jejak lantai agar detail kulit, rusuk, & kain compang-camping terlihat tajam saat disenter!
	local attDada = buatZonaAura("Dada", 1.10, 1.75, 0.95, isRealistis and 0 or 18, true, 0.35, 0.45, 0.72, 0.55, -0.55)
	local attPinggul = buatZonaAura("Pinggul", 1.35, 2.10, 1.15, isRealistis and 0 or 20, true, 0.42, 0.50, 0.80, -1.15, -0.45)
	local attKakiL = buatZonaAura("KakiKiri", 0.85, 1.35, 0.65, isRealistis and 5 or 18, true, 0.25, 0.42, 0.68, -1.45, -0.25)
	local attKakiR = buatZonaAura("KakiKanan", 0.85, 1.35, 0.65, isRealistis and 5 or 18, true, 0.25, 0.42, 0.68, -1.45, -0.25)
	local attJejak = buatZonaAura("JejakLangkah", 1.05, 1.85, 0.45, isRealistis and 8 or 20, false, 0.45, 0.45, 0.78, -1.60, -0.20)
	if isRealistis then
		for _, pe in ipairs(shroudEmitters) do
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.28, 0.74),
				NumberSequenceKeypoint.new(0.76, 0.88),
				NumberSequenceKeypoint.new(1, 1),
			})
		end
		for _, pe in ipairs(trailEmitters) do
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.28, 0.76),
				NumberSequenceKeypoint.new(0.76, 0.90),
				NumberSequenceKeypoint.new(1, 1),
			})
		end
	end

	-- Partikel bara merah gelap & abu melayang halus dari tubuh (memberi aura gaib menarik saat gelap maupun disenter!)
	local peBara = Instance.new("ParticleEmitter")
	peBara.Name = "BaraGaibBegu"
	peBara.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 48, 32)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(165, 18, 14)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 6, 6)),
	})
	peBara.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.5, 0.05),
		NumberSequenceKeypoint.new(1, 0),
	})
	peBara.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	peBara.Lifetime = NumberRange.new(0.65, 1.25)
	peBara.Rate = 10
	peBara.Speed = NumberRange.new(0.4, 1.3)
	peBara.SpreadAngle = Vector2.new(180, 180)
	peBara.Acceleration = Vector3.new(0, 1.8, 0)
	peBara.LightEmission = 0.85
	peBara.Parent = attDada

	local active = true
	local stridePhase = 0
	local gaitCycle = 0.0
	local lastStepL = 0
	local lastStepR = 0
	local lastStepIndex = 0
	local smoothSpeed = 0
	local chaseBlend = 0
	local revealBlend = 0
	local lastRootPos: Vector3? = nil
	local ikReady = false
	local L1_L, L2_L, restDown_L = 2.15, 2.38, 4.45
	local L1_R, L2_R, restDown_R = 2.00, 2.60, 4.52
	local t0 = os.clock()
	local lastAttackSeen = 0
	local attackStartAt = -10
	local wasChaseVisual = false
	local conn: RBXScriptConnection

	local function ukurKakiIK()
		if not isRealistis then return end
		local mHL, mKL, mAL = motors.LeftHip, motors.LeftKnee, motors.LeftAnkle
		local mHR, mKR, mAR = motors.RightHip, motors.RightKnee, motors.RightAnkle
		local fL = r15Parts.LeftFoot
		local fR = r15Parts.RightFoot
		local pHL, pAL, pHR, pAR
		if mHL and mKL and mAL and mHL.Part0 and mKL.Part0 and mAL.Part0 then
			pHL = (mHL.Part0.CFrame * baseC0.LeftHip).Position
			local pKL = (mKL.Part0.CFrame * baseC0.LeftKnee).Position
			pAL = (mAL.Part0.CFrame * baseC0.LeftAnkle).Position
			local l1 = (pKL - pHL).Magnitude
			local l2 = (pAL - pKL).Magnitude
			if l1 > 0.3 and l2 > 0.3 then
				L1_L, L2_L = l1, l2
				ikReady = true
			end
		end
		if mHR and mKR and mAR and mHR.Part0 and mKR.Part0 and mAR.Part0 then
			pHR = (mHR.Part0.CFrame * baseC0.RightHip).Position
			local pKR = (mKR.Part0.CFrame * baseC0.RightKnee).Position
			pAR = (mAR.Part0.CFrame * baseC0.RightAnkle).Position
			local l1 = (pKR - pHR).Magnitude
			local l2 = (pAR - pKR).Magnitude
			if l1 > 0.3 and l2 > 0.3 then
				L1_R, L2_R = l1, l2
			end
		end
		if pHL and pAL and pHR and pAR and fL and fR then
			local soleL = fL.Position.Y - fL.Size.Y * 0.5
			local soleR = fR.Position.Y - fR.Size.Y * 0.5
			local minSole = math.min(soleL, soleR)
			local ankOffL = pAL.Y - soleL
			local ankOffR = pAR.Y - soleR
			restDown_L = math.clamp(pHL.Y - (minSole + ankOffL), (L1_L + L2_L) * 0.78, (L1_L + L2_L) * 1.02)
			restDown_R = math.clamp(pHR.Y - (minSole + ankOffR), (L1_R + L2_R) * 0.78, (L1_R + L2_R) * 1.04)
		elseif pHL and pAL then
			restDown_L = math.clamp(pHL.Y - pAL.Y, (L1_L + L2_L) * 0.78, (L1_L + L2_L) * 0.99)
			restDown_R = restDown_L
		end
	end
	ukurKakiIK()

	local function stopFn()
		if not active then return end
		active = false
		if conn then
			conn:Disconnect()
		end
		if shroudAnchor and shroudAnchor.Parent then
			shroudAnchor:Destroy()
		end
		for _, bone in pairs(bones) do
			if bone.Parent then
				bone.Transform = CFrame.identity
			end
		end
		for name, m in pairs(motors) do
			if m.Parent and baseC0[name] then
				m.C0 = baseC0[name]
			end
		end
	end

	conn = RunService.RenderStepped:Connect(function(dt)
		if not active or not model.Parent then
			stopFn()
			return
		end
		if (not isRealistis and (not bones.Thigh_L or not bones.Head)) or (isRealistis and not motors.Root) or not rootPart then
			scanBones()
		end

		local mode = tostring(model:GetAttribute("BeguMode") or "patrol")
		local speed = tonumber(model:GetAttribute("BeguSpeed")) or 0
		local atkAttr = tonumber(model:GetAttribute("BeguAttackAt")) or 0
		if atkAttr > lastAttackSeen then
			lastAttackSeen = atkAttr
			attackStartAt = os.clock()
		end

		local isChase = (mode == "chase")
		local isReveal = (mode == "reveal")
		local tNow = os.clock() - t0
		local atkEl = os.clock() - attackStartAt
		local atkAlpha = 0
		if atkEl >= 0 and atkEl < 0.48 then
			atkAlpha = math.sin((atkEl / 0.48) * math.pi)
		end

		if isChase ~= wasChaseVisual then
			wasChaseVisual = isChase
			local colSeq = isChase and COLOR_CHASE_SHROUD or COLOR_PATROL_SHROUD
			for _, pe in ipairs(shroudEmitters) do
				pe.Color = colSeq
			end
			for _, pe in ipairs(trailEmitters) do
				pe.Color = colSeq
				pe.Rate = isRealistis and (isChase and 14 or 6) or (isChase and 28 or 14)
			end
		end

		local function lerpNum(a: number, b: number, t: number): number
			return a + (b - a) * t
		end

		-- Haluskan transisi kecepatan & mode (patrol <-> idle <-> chase) agar TIDAK pernah kaku/patah 1 frame!
		local dtClamped = math.min(dt, 0.05)
		smoothSpeed += (speed - smoothSpeed) * math.min(1, dtClamped * 5.5)
		chaseBlend += ((isChase and 1 or 0) - chaseBlend) * math.min(1, dtClamped * 5.0)
		revealBlend += ((isReveal and 1 or 0) - revealBlend) * math.min(1, dtClamped * 5.0)
		local moveWeight = math.clamp(smoothSpeed / 3.2, 0, 1)

		-- Ukur jarak tempuh nyata di dunia agar telapak kaki menapak MENEMPEL di lantai (0 slip / tidak meluncur!)
		local actualFwdDist = smoothSpeed * dtClamped
		if rootPart and rootPart.Parent then
			local curP = rootPart.Position
			if lastRootPos then
				local rawFwd = (curP - lastRootPos):Dot(rootPart.CFrame.LookVector)
				if rawFwd >= -0.05 and rawFwd < 1.8 then
					actualFwdDist = math.max(0, rawFwd)
				end
			end
			lastRootPos = curP
		end

		local stanceFrac = lerpNum(0.58, 0.50, chaseBlend)
		local groundStroke = lerpNum(3.95, 4.65, chaseBlend)
		if isRealistis then
			if not ikReady then ukurKakiIK() end
			if smoothSpeed > 0.12 or actualFwdDist > 0.002 then
				gaitCycle += (actualFwdDist / math.max(0.5, groundStroke)) * stanceFrac
			end
			local stepL = math.floor(gaitCycle)
			local stepR = math.floor(gaitCycle + 0.5)
			if stepL > lastStepL then
				lastStepL = stepL
				if moveWeight > 0.15 and onStep then onStep(mode, "L") end
			end
			if stepR > lastStepR then
				lastStepR = stepR
				if moveWeight > 0.15 and onStep then onStep(mode, "R") end
			end
			stridePhase = gaitCycle * math.pi * 2
		else
			local freq = 0
			if smoothSpeed > 0.12 then
				local strideLen = isChase and 4.3 or 3.80
				freq = (smoothSpeed / strideLen) * math.pi
			end
			stridePhase += dtClamped * freq
			if freq > 0 then
				local stepIdx = math.floor((stridePhase + math.pi * 0.5) / math.pi)
				if stepIdx > lastStepIndex then
					lastStepIndex = stepIdx
					if onStep then
						onStep(mode, (stepIdx % 2 == 0) and "L" or "R")
					end
				end
			end
		end

		local warpPhase = stridePhase
		local s = math.sin(warpPhase)
		local c = math.cos(warpPhase)
		local breath = math.sin(tNow * 1.45)

		-- Biomekanika jalan halus untuk legacy rig (dipertahankan) & kurva 2-harmonik luwes untuk R15 realistis
		local thighL = (s >= 0 and (s * math.rad(isChase and 30 or 19)) or (s * math.rad(isChase and 24 or 16))) * moveWeight
		local thighR = ((-s) >= 0 and ((-s) * math.rad(isChase and 30 or 19)) or ((-s) * math.rad(isChase and 24 or 16))) * moveWeight
		local kneeSwing = isChase and math.rad(50) or math.rad(32)
		local kneePlant = isChase and math.rad(14) or math.rad(8)
		local kneeL = (kneePlant + math.max(0, c) * kneeSwing) * moveWeight
		local kneeR = (kneePlant + math.max(0, -c) * kneeSwing) * moveWeight
		local footL = (thighL * 0.45 - kneeL * 0.35) * moveWeight
		local footR = (thighR * 0.45 - kneeR * 0.35) * moveWeight

		local spreadDrop = (isChase and 0.36 or 0.16) * (s * s) * moveWeight
		local hunchDrop = isChase and 0.32 or 0.14
		local lungeZ = -0.55 * atkAlpha
		local microTwitch = (math.sin(tNow * 13.0) ^ 7) * math.rad(lerpNum(3.8, 6.5, chaseBlend))
		local atkReach = math.rad(48) * atkAlpha
		local atkSweep = math.rad(24) * atkAlpha

		local headYaw, headPitch, headRoll = 0, math.rad(15), math.rad(10)
		if isReveal then
			local glance = 0
			if tNow >= 0.42 and tNow <= 1.28 then
				local u = (tNow - 0.42) / 0.86
				glance = math.sin(u * math.pi)
			end
			headYaw = math.rad(28) * glance
			headPitch = math.rad(13)
			headRoll = math.rad(12) * glance + math.rad(4)
		elseif isChase then
			headYaw = math.sin(tNow * 16.0) * math.rad(4.5) + microTwitch
			headPitch = math.rad(30)
			headRoll = math.rad(10) * math.sin(tNow * 6.8) + math.rad(6) + microTwitch * 1.3
		else
			headYaw = math.sin(tNow * 0.85) * math.rad(16) + microTwitch * 0.8
			headPitch = math.rad(18)
			headRoll = math.rad(8) + math.sin(tNow * 1.15) * math.rad(4.5) + microTwitch * 1.4
		end

		-- =====================================================================
		-- ANIMASI MODEL R15 REALISTIS: TRUE 2-BONE ANALYTICAL IK ZERO-SLIP WALK!
		-- Telapak kaki menapak mati pada lantai beton (0 slip), lutut menekuk &
		-- meluruskan otomatis lewat Hukum Kosinus, pinggul naik-turun & transfer berat X!
		-- =====================================================================
		if isRealistis and motors.Root then
			local theta = gaitCycle * math.pi * 2 -- 0 = Left heel-strike, pi/2 = Left mid-stance, pi = Right heel-strike

			-- 1. Pinggul: tekukan mengendap alami + ayunan naik-turun beban raksasa + transfer berat kiri/kanan (X)!
			local baseCrouch = lerpNum(-0.42, -0.62, chaseBlend)
			local vaultBob = -math.cos(2 * theta - 0.32) * lerpNum(0.16, 0.24, chaseBlend) * moveWeight
			local rootY = baseCrouch + vaultBob + (1 - moveWeight) * (0.04 * breath)
			local latShift = -math.sin(theta) * lerpNum(0.36, 0.44, chaseBlend) * moveWeight

			local pitchP = lerpNum(-math.rad(4.0), -math.rad(6.5), chaseBlend) + math.cos(2 * theta - 0.35) * math.rad(1.6) * moveWeight
			local hipYaw = math.cos(theta) * lerpNum(math.rad(9.0), math.rad(13.0), chaseBlend) * moveWeight
			local hipRoll = -math.sin(theta) * lerpNum(math.rad(4.2), math.rad(5.8), chaseBlend) * moveWeight
			setMotor("Root", CFrame.new(latShift, rootY, lungeZ) * CFrame.Angles(pitchP, hipYaw, hipRoll))

			-- 2. Solver 2-Bone Analytical IK (Hukum Kosinus: persis mencapai target kaki tanpa meluncur!)
			local function solve2BoneIK(targetFwd: number, targetDown: number, L1: number, L2: number): (number, number)
				local dMin = math.abs(L1 - L2) + 0.14
				local dMax = (L1 + L2) - 0.08
				local d = math.clamp(math.sqrt(targetFwd * targetFwd + targetDown * targetDown), dMin, dMax)
				local alpha = math.atan2(targetFwd, targetDown)
				local cosBeta = math.clamp((L1 * L1 + d * d - L2 * L2) / (2 * L1 * d), -1, 1)
				local cosGamma = math.clamp((L1 * L1 + L2 * L2 - d * d) / (2 * L1 * L2), -1, 1)
				local hipA = alpha + math.acos(cosBeta)
				local kneeA = math.pi - math.acos(cosGamma)
				return hipA, kneeA
			end

			local function evalLegIK(uRaw: number, isRight: boolean, L1: number, L2: number, restDown: number)
				local u = uRaw % 1
				local groundDown = restDown + rootY
				local liftHeight = lerpNum(isRight and 0.96 or 1.12, isRight and 1.32 or 1.48, chaseBlend)
				local stroke = groundStroke * (isRight and 0.94 or 1.0)

				local targetFwd: number
				local liftY = 0
				local ankleWalk: number

				if u < stanceFrac then
					-- FASE MENAPAK (58% siklus): mundur linear tepat secepat gerak maju tubuh -> 0 SLIP di lantai!
					local sT = u / stanceFrac
					targetFwd = (0.52 - sT) * stroke
					-- Tumit sedikit turun-ratakan lalu telapak datar penuh, lalu tumit terangkat saat dorong jari (toe-off)
					local heelSlap = (sT < 0.14) and (((1 - sT / 0.14) ^ 2) * math.rad(13.0)) or 0
					local toeOff = (sT > 0.78) and ((((sT - 0.78) / 0.22) ^ 1.5) * lerpNum(math.rad(20.0), math.rad(26.0), chaseBlend)) or 0
					-- Sedikit angkat pergelangan saat tumit terkelupas agar kaki belakang mendorong mulus
					liftY = (sT > 0.80) and ((((sT - 0.80) / 0.20) ^ 1.4) * 0.24) or 0
					local hipW, kneeW = solve2BoneIK(targetFwd, groundDown - liftY, L1, L2)
					ankleWalk = math.clamp(-(hipW - kneeW) + heelSlap - toeOff, math.rad(-32.0), math.rad(22.0))
					-- Gabungkan halus dengan postur idle
					local idleFwd = isRight and -0.45 or 0.55
					local hipI, kneeI = solve2BoneIK(idleFwd, groundDown, L1, L2)
					local ankI = math.clamp(-(hipI - kneeI), math.rad(-20), math.rad(20))
					local splayY = (isRight and -1 or 1) * math.rad(3.0)
					local splayR = (isRight and -1 or 1) * math.rad(1.6)
					return lerpNum(hipI, hipW, moveWeight), lerpNum(kneeI, kneeW, moveWeight), lerpNum(ankI, ankleWalk, moveWeight), splayY, splayR
				else
					-- FASE MENGAYUN (42% siklus): kaki terangkat melengkung mulus dari belakang, lutut terlipat alami, lalu menjulur ke depan!
					local wT = (u - stanceFrac) / (1 - stanceFrac)
					local ease = wT * wT * (3 - 2 * wT)
					-- Sedikit bias percepatan awal agar kaki mantap melambat saat siap mendarat di depan
					local swingProg = ease * 0.82 + (1 - (1 - wT) * (1 - wT)) * 0.18
					targetFwd = (-0.48 + swingProg) * stroke
					liftY = (math.sin(wT * math.pi) ^ 1.12) * liftHeight
					-- Awal ayun masih ada angkat sedikit dari toe-off (0.24 -> halus menyatu)
					liftY = math.max(liftY, (1 - math.min(1, wT * 4)) * 0.24)
					local hipW, kneeW = solve2BoneIK(targetFwd, groundDown - liftY, L1, L2)
					-- Pergelangan kaki rileks agak menggantung saat mengayun, lalu naikkan ujung kaki sedikit sebelum tumit mendarat
					local swingAnkle = lerpNum(-math.rad(18.0), math.rad(13.0), wT * wT) - math.sin(wT * math.pi) * math.rad(6.0)
					ankleWalk = math.clamp(swingAnkle, math.rad(-28.0), math.rad(18.0))
					local idleFwd = isRight and -0.45 or 0.55
					local hipI, kneeI = solve2BoneIK(idleFwd, groundDown, L1, L2)
					local ankI = math.clamp(-(hipI - kneeI), math.rad(-20), math.rad(20))
					local splayY = (isRight and -1 or 1) * (math.rad(3.0) + math.sin(wT * math.pi) * math.rad(3.0) * moveWeight)
					local splayR = (isRight and -1 or 1) * math.rad(1.8)
					return lerpNum(hipI, hipW, moveWeight), lerpNum(kneeI, kneeW, moveWeight), lerpNum(ankI, ankleWalk, moveWeight), splayY, splayR
				end
			end

			local hL, kL, aL, yL, rL = evalLegIK(gaitCycle, false, L1_L, L2_L, restDown_L)
			local hR, kR, aR, yR, rR = evalLegIK(gaitCycle + 0.5, true, L1_R, L2_R, restDown_R)

			-- 3. Tulang belakang & dada (Waist): counter-twist & bungkuk organik mengikuti fase langkah (lag 0.36 rad!)
			local cSpine = math.cos(theta - 0.36)
			local sSpine = math.sin(theta - 0.36)
			local c2Spine = math.cos(2 * theta - 0.55)
			local hunchBase = lerpNum(-math.rad(19.0), -math.rad(28.0), chaseBlend) - math.rad(10.0) * atkAlpha
			local hunchBob = c2Spine * lerpNum(math.rad(2.6), math.rad(3.8), chaseBlend) * moveWeight + breath * math.rad(1.8) * (1 - moveWeight * 0.5)
			local torsoYaw = -cSpine * lerpNum(math.rad(11.0), math.rad(15.0), chaseBlend) * moveWeight
			local torsoRoll = sSpine * lerpNum(math.rad(4.6), math.rad(6.4), chaseBlend) * moveWeight
			setMotor("Waist", CFrame.Angles(hunchBase + hunchBob, torsoYaw, torsoRoll + microTwitch * 0.16))

			-- 4. Kepala (Neck): menstabilkan tatapan tajam ke depan saat bahu bergoyang di bawahnya + miring & kedut angker
			local glance = (isReveal and tNow >= 0.42 and tNow <= 1.28) and math.sin(((tNow - 0.42) / 0.86) * math.pi) or 0
			local neckPitchWalk = lerpNum(math.rad(10.0), math.rad(18.5), chaseBlend) - hunchBob * 0.45 + breath * math.rad(1.1)
			local neckYawPatrol = math.sin(tNow * 0.45) * math.rad(9.0) - torsoYaw * 0.38 + microTwitch * 0.90
			local neckYawChase = math.sin(tNow * 11.5) * math.rad(3.2) - torsoYaw * 0.48 + microTwitch * 0.95
			local neckYawWalk = lerpNum(neckYawPatrol, neckYawChase, chaseBlend)
			local neckRollWalk = lerpNum(math.rad(8.5) + math.sin(tNow * 0.9) * math.rad(3.0), math.rad(9.5) + math.sin(tNow * 6.2) * math.rad(3.2), chaseBlend) - torsoRoll * 0.42 + microTwitch * 1.15

			local neckPitch = lerpNum(neckPitchWalk, math.rad(8.0), revealBlend)
			local neckYaw = lerpNum(neckYawWalk, math.rad(24.0) * glance, revealBlend)
			local neckRoll = lerpNum(neckRollWalk, math.rad(8.0) * glance + math.rad(3.5), revealBlend)
			setMotor("Neck", CFrame.Angles(neckPitch, neckYaw, neckRoll))

			-- 5. Pasang motor kaki hasil 2-Bone IK
			setMotor("LeftHip", CFrame.Angles(hL, yL, rL))
			setMotor("RightHip", CFrame.Angles(hR, yR, rR))
			setMotor("LeftKnee", CFrame.Angles(-kL, 0, 0))
			setMotor("RightKnee", CFrame.Angles(-kR, 0, 0))
			setMotor("LeftAnkle", CFrame.Angles(aL, 0, 0))
			setMotor("RightAnkle", CFrame.Angles(aR, 0, 0))

			-- 6. Lengan berantai luwes (berlawanan dengan kaki: saat kaki kiri maju theta=0, tangan kanan maju!)
			local cSh = math.cos(theta - 0.35)
			local cElb = math.cos(theta - 0.80)
			local cWri = math.cos(theta - 1.25)

			local shBaseL = lerpNum(math.rad(16.0), math.rad(34.0), chaseBlend) + breath * math.rad(2.2) * (1 - moveWeight * 0.4)
			local shBaseR = lerpNum(math.rad(19.0), math.rad(38.0), chaseBlend) + breath * math.rad(2.0) * (1 - moveWeight * 0.4)
			local shAmpL = lerpNum(math.rad(20.0), math.rad(32.0), chaseBlend) * moveWeight
			local shAmpR = lerpNum(math.rad(15.0), math.rad(26.0), chaseBlend) * moveWeight

			local shPitchL = shBaseL - cSh * shAmpL + atkReach * 0.78 + microTwitch * 0.22
			local shPitchR = shBaseR + cSh * shAmpR + atkReach * 0.78 - microTwitch * 0.22
			local shRollL = math.rad(8.5) + math.max(0, -cSh) * math.rad(4.5) * moveWeight - atkSweep * 0.25
			local shRollR = -math.rad(8.5) - math.max(0, cSh) * math.rad(3.8) * moveWeight + atkSweep * 0.25
			local shYawL = math.rad(4.0) - cSh * math.rad(5.0) * moveWeight
			local shYawR = -math.rad(4.0) - cSh * math.rad(4.0) * moveWeight

			local elbL = lerpNum(math.rad(22.0), math.rad(30.0), chaseBlend) + (0.5 - 0.5 * cElb) * lerpNum(math.rad(22.0), math.rad(28.0), chaseBlend) * moveWeight + math.rad(12.0) * atkAlpha + breath * math.rad(2.5)
			local elbR = lerpNum(math.rad(26.0), math.rad(34.0), chaseBlend) + (0.5 + 0.5 * cElb) * lerpNum(math.rad(16.0), math.rad(24.0), chaseBlend) * moveWeight + math.rad(12.0) * atkAlpha + breath * math.rad(2.2)

			local wriL = lerpNum(math.rad(14.0), math.rad(18.0), chaseBlend) - cWri * lerpNum(math.rad(11.0), math.rad(14.0), chaseBlend) * moveWeight + math.sin(tNow * 2.1) * math.rad(3.5)
			local wriR = lerpNum(math.rad(16.0), math.rad(20.0), chaseBlend) + cWri * lerpNum(math.rad(9.0), math.rad(13.0), chaseBlend) * moveWeight + math.sin(tNow * 2.1 + 1.3) * math.rad(3.5)

			setMotor("LeftShoulder", CFrame.Angles(shPitchL, shYawL, shRollL))
			setMotor("RightShoulder", CFrame.Angles(shPitchR, shYawR, shRollR))
			setMotor("LeftElbow", CFrame.Angles(elbL, 0, 0))
			setMotor("RightElbow", CFrame.Angles(elbR, 0, 0))
			setMotor("LeftWrist", CFrame.Angles(wriL, 0, -cWri * math.rad(4.5) * moveWeight))
			setMotor("RightWrist", CFrame.Angles(wriR, 0, cWri * math.rad(4.5) * moveWeight))

			if peBara and peBara.Parent then
				peBara.Rate = isChase and 18 or 0
			end

			if shroudAnchor and shroudAnchor.Parent then
				shroudAnchor.CFrame = (rootPart and rootPart.Parent) and rootPart.CFrame or model:GetPivot()
				local pChest = r15Parts.UpperTorso and r15Parts.UpperTorso.Position
				local pPelvis = r15Parts.LowerTorso and r15Parts.LowerTorso.Position
				local pFootL = r15Parts.LeftFoot and r15Parts.LeftFoot.Position
				local pFootR = r15Parts.RightFoot and r15Parts.RightFoot.Position
				if pChest then attDada.WorldPosition = pChest end
				if pPelvis then attPinggul.WorldPosition = pPelvis end
				if pFootL then attKakiL.WorldPosition = pFootL + Vector3.new(0, 0.5, 0) end
				if pFootR then attKakiR.WorldPosition = pFootR + Vector3.new(0, 0.5, 0) end
				if pFootL and pFootR then
					attJejak.WorldPosition = (pFootL + pFootR) * 0.5 + Vector3.new(0, 0.35, 0)
				end
				if auraHolder and auraHolder.Parent and pChest then
					auraHolder.CFrame = CFrame.new(pChest)
				end
			end
			return
		end

		if bones.Root then
			bones.Root.Transform = CFrame.new(0, -(hunchDrop + spreadDrop), lungeZ)
		end

		-- Pinggul bergerak simetris berat & mencekam (tanpa miring pincang!)
		if bones.Pelvis then
			local pitchP = isChase and -math.rad(6.0) or -math.rad(3.0)
			local hipRoll = (isChase and math.rad(4.8) or math.rad(2.8)) * s * moveWeight
			local hipYaw = (isChase and math.rad(8.0) or math.rad(4.8)) * s * moveWeight
			bones.Pelvis.Transform = CFrame.Angles(pitchP, hipYaw, hipRoll)
		end

		-- Punggung membungkuk mengerikan mengendap-endap saat patroli, makin menukik buas saat mengejar!
		if bones.Spine then
			local hunchS = isChase and -math.rad(21.0) or -math.rad(12.0)
			hunchS -= math.rad(12.0) * atkAlpha
			bones.Spine.Transform = CFrame.Angles(hunchS, -math.rad(4.2) * s * moveWeight, 0)
		end
		if bones.Chest then
			local hunchC = isChase and -math.rad(19.0) or -math.rad(11.0)
			hunchC -= math.rad(10.0) * atkAlpha
			bones.Chest.Transform = CFrame.Angles(hunchC + math.sin(tNow * 2.5) * math.rad(1.2), -math.rad(5.5) * s * moveWeight, microTwitch * 0.35)
		end

		-- Kepala miring mengerikan + kedutan horor mendadak!
		if bones.Neck then
			bones.Neck.Transform = CFrame.Angles(headPitch * 0.45, headYaw * 0.45, headRoll * 0.45)
		end
		if bones.Head then
			bones.Head.Transform = CFrame.Angles(headPitch * 0.55, headYaw * 0.55, headRoll * 0.55)
		end

		-- Kaki menapak melangkah simetris & rapat
		if bones.Thigh_L then bones.Thigh_L.Transform = CFrame.Angles(thighL, 0, math.rad(2.5)) end
		if bones.Thigh_R then bones.Thigh_R.Transform = CFrame.Angles(thighR, 0, -math.rad(2.5)) end
		if bones.Shin_L then bones.Shin_L.Transform = CFrame.Angles(-kneeL, 0, 0) end
		if bones.Shin_R then bones.Shin_R.Transform = CFrame.Angles(-kneeR, 0, 0) end
		if bones.Foot_L then bones.Foot_L.Transform = CFrame.Angles(footL, 0, 0) end
		if bones.Foot_R then bones.Foot_R.Transform = CFrame.Angles(footR, 0, 0) end

		-- Lengan panjang horor simetris: menjuntai berat agak ke depan dengan siku bengkok seperti cakar saat mengendap, terulur buas ke depan saat mengejar!
		if isChase then
			local armSwingC = math.rad(18) * moveWeight
			if bones.UpperArm_L then
				bones.UpperArm_L.Transform = CFrame.Angles(math.rad(54) - s * armSwingC + atkReach, 0, math.rad(-12) - atkSweep * 0.4)
			end
			if bones.UpperArm_R then
				bones.UpperArm_R.Transform = CFrame.Angles(math.rad(54) + s * armSwingC + atkReach, 0, math.rad(12) + atkSweep * 0.4)
			end
			if bones.Forearm_L then
				bones.Forearm_L.Transform = CFrame.Angles(math.rad(42) + math.max(0, -s) * math.rad(14) * moveWeight + math.rad(20) * atkAlpha, 0, math.rad(8))
			end
			if bones.Forearm_R then
				bones.Forearm_R.Transform = CFrame.Angles(math.rad(42) + math.max(0, s) * math.rad(14) * moveWeight + math.rad(20) * atkAlpha, 0, math.rad(-8))
			end
		else
			local creepyDrag = math.rad(7.0) * moveWeight
			if bones.UpperArm_L then
				bones.UpperArm_L.Transform = CFrame.Angles(math.rad(14) - s * creepyDrag + microTwitch * 0.35, 0, math.rad(-5))
			end
			if bones.UpperArm_R then
				bones.UpperArm_R.Transform = CFrame.Angles(math.rad(14) + s * creepyDrag - microTwitch * 0.35, 0, math.rad(5))
			end
			if bones.Forearm_L then
				bones.Forearm_L.Transform = CFrame.Angles(math.rad(24) + math.sin(tNow * 2.0) * math.rad(3.5), 0, math.rad(4))
			end
			if bones.Forearm_R then
				bones.Forearm_R.Transform = CFrame.Angles(math.rad(24) + math.sin(tNow * 2.0 + 0.8) * math.rad(3.5), 0, math.rad(-4))
			end
		end

		-- Jari-jari panjang mencakar pelan saat mengendap, mencengkeram liar saat mengejar/menyerang
		for i, prefix in ipairs(FINGER_NAMES_L) do
			local wave = 0.5 + 0.5 * math.sin(tNow * (isChase and 8.0 or 2.4) + i * 0.9)
			local curl = (isChase and 28 or 16) + 18 * wave + 24 * atkAlpha
			local b1 = bones[prefix .. "_1"]
			local b2 = bones[prefix .. "_2"]
			if b1 then b1.Transform = CFrame.Angles(0, 0, math.rad(curl)) end
			if b2 then b2.Transform = CFrame.Angles(0, 0, math.rad(curl * 1.15)) end
		end
		for i, prefix in ipairs(FINGER_NAMES_R) do
			local wave = 0.5 + 0.5 * math.sin(tNow * (isChase and 8.0 or 2.4) + i * 0.9 + 1.5)
			local curl = (isChase and 28 or 16) + 18 * wave + 24 * atkAlpha
			local b1 = bones[prefix .. "_1"]
			local b2 = bones[prefix .. "_2"]
			if b1 then b1.Transform = CFrame.Angles(0, 0, -math.rad(curl)) end
			if b2 then b2.Transform = CFrame.Angles(0, 0, -math.rad(curl * 1.15)) end
		end

		if peBara and peBara.Parent then
			peBara.Rate = isChase and 26 or 10
		end

		-- Sinkronkan anchor & kabut bayangan tipis di tepi jubah & kaki
		if shroudAnchor and shroudAnchor.Parent then
			if rootPart and rootPart.Parent then
				shroudAnchor.CFrame = rootPart.CFrame
			else
				shroudAnchor.CFrame = model:GetPivot()
			end
			local pChest = bones.Chest and bones.Chest.TransformedWorldCFrame.Position
			local pPelvis = bones.Pelvis and bones.Pelvis.TransformedWorldCFrame.Position
			local pShinL = bones.Shin_L and bones.Shin_L.TransformedWorldCFrame.Position
			local pShinR = bones.Shin_R and bones.Shin_R.TransformedWorldCFrame.Position
			local pFootL = bones.Foot_L and bones.Foot_L.TransformedWorldCFrame.Position
			local pFootR = bones.Foot_R and bones.Foot_R.TransformedWorldCFrame.Position

			if pChest then attDada.WorldPosition = pChest end
			if pPelvis then attPinggul.WorldPosition = pPelvis end
			if pShinL and pFootL then
				attKakiL.WorldPosition = pShinL:Lerp(pFootL, 0.45)
			elseif pShinL then
				attKakiL.WorldPosition = pShinL
			end
			if pShinR and pFootR then
				attKakiR.WorldPosition = pShinR:Lerp(pFootR, 0.45)
			elseif pShinR then
				attKakiR.WorldPosition = pShinR
			end
			if pFootL and pFootR then
				attJejak.WorldPosition = (pFootL + pFootR) * 0.5 + Vector3.new(0, 0.65, 0)
			elseif pPelvis then
				attJejak.WorldPosition = pPelvis - Vector3.new(0, 3.6, 0)
			end

			if auraHolder and auraHolder.Parent and pChest then
				auraHolder.CFrame = CFrame.new(pChest)
			end
		end
	end)

	return stopFn
end

return BeguGanjangAnimService
