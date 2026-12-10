-- Menggulirkan tekstur air kotor (curahan pipa & arus sungai selokan)
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local daftar = {}
local function tambah(t) if t:IsA("Texture") then daftar[t] = t:GetAttribute("Kecepatan") or 3 end end
local function hapus(t) daftar[t] = nil end
for _, t in ipairs(CS:GetTagged("AliranAirKotor")) do tambah(t) end
CS:GetInstanceAddedSignal("AliranAirKotor"):Connect(tambah)
CS:GetInstanceRemovedSignal("AliranAirKotor"):Connect(hapus)
RunService.RenderStepped:Connect(function(dt)
	for t, v in pairs(daftar) do
		if t.Parent then
			t.OffsetStudsV = (t.OffsetStudsV + v * dt) % (t.StudsPerTileV * 100)
		else
			daftar[t] = nil
		end
	end
end)
