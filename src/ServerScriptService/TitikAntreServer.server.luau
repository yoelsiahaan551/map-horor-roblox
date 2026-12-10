-- Menyambungkan empat titik antre (SOLO/DUO/TRIO/SQUAD) ke sistem rombongan.
-- Membuka panel rombongan dengan fokus mode titik antre yang ditekan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PartyService = require(ServerScriptService:WaitForChild("HorrorPartyService"))
local pushEvent = ReplicatedStorage:WaitForChild("HorrorPartyPush")

local titik = workspace:WaitForChild("HorrorLobby"):WaitForChild("StasiunBesar"):WaitForChild("TitikAntre")
local jumlah = 0
for _, pr in ipairs(titik:GetDescendants()) do
    if pr:IsA("ProximityPrompt") then
        jumlah += 1
        pr.Triggered:Connect(function(player)
            if not player or player:GetAttribute("DalamRombongan") then return end
            local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local parentPart = pr.Parent
            if hrp and parentPart and parentPart:IsA("BasePart") then
                if (hrp.Position - parentPart.Position).Magnitude > 22 then return end
            end
            local mode = pr:GetAttribute("Mode") or "SOLO"
            local ok, err = pcall(function()
                local state = PartyService.getStateFor(player)
                state.modeFokus = mode
                pushEvent:FireClient(player, { open = true, state = state, modeFokus = mode })
            end)
            print(string.format("[TitikAntre] %s membuka antre %s (ok=%s %s)", player.Name, mode, tostring(ok), tostring(err or "")))
        end)
    end
end
print("[TitikAntre] siap: " .. jumlah .. " titik antre (SOLO/DUO/TRIO/SQUAD)")
