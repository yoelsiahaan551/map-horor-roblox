-- Mengatur visibilitas PromptMulai ("E — Main") di 4 pintu kereta lobi:
-- Aktif saat pemain berada di peron (belum di dalam zona tunggu rombongan),
-- dan disembunyikan selama pemain sedang menunggu di dalam zona tunggu kereta atau dalam sinematik.
local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local M = workspace:WaitForChild("HorrorLobby")
local T = M:WaitForChild("KeretaLobi")

local daftar = {}
local function kumpulkan()
	daftar = {}
	for _, d in ipairs(T:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:find("^ZonaNaik") then
			local pr = d:FindFirstChild("PromptMulai")
			if pr then
				pr.ActionText = "Main"
				table.insert(daftar, { mark = d, prompt = pr, mode = (d.Name:gsub("ZonaNaik", "")) })
			end
		end
	end
end
kumpulkan()
T.DescendantAdded:Connect(function(d)
	if d:IsA("BasePart") and d.Name:find("^ZonaNaik") then
		task.wait(0.2)
		kumpulkan()
	end
end)

while task.wait(0.12) do
	local sedangMenunggu = (plr:GetAttribute("DiZonaTungguLobi") == true) or (plr:GetAttribute("DalamRombongan") == true)
	for _, z in ipairs(daftar) do
		if z.prompt and z.prompt.Parent then
			z.prompt.Enabled = not sedangMenunggu
		end
	end
end
