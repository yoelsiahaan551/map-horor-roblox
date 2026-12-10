-- Menampilkan pesan gerbang hanya di layar pemain yang menekan E.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local ev = ReplicatedStorage:WaitForChild("HorrorLobbyGateEvent", 30)
if not ev then
    warn("[HorrorLobby] RemoteEvent tidak ditemukan di klien")
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "HorrorLobbyPesan"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

local holder = Instance.new("Frame")
holder.Name = "KotakPesan"
holder.AnchorPoint = Vector2.new(0.5, 1)
holder.Position = UDim2.fromScale(0.5, 0.86)
holder.Size = UDim2.fromOffset(640, 140)
holder.BackgroundColor3 = Color3.fromRGB(8, 9, 12)
holder.BackgroundTransparency = 1
holder.BorderSizePixel = 0
holder.Visible = false
holder.Active = false
holder.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 4)
corner.Parent = holder

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(150, 132, 92)
stroke.Thickness = 1
stroke.Transparency = 0.35
stroke.Parent = holder

local judul = Instance.new("TextLabel")
judul.Name = "Judul"
judul.BackgroundTransparency = 1
judul.Position = UDim2.fromScale(0, 0.10)
judul.Size = UDim2.fromScale(1, 0.58)
judul.Font = Enum.Font.Antique
judul.TextScaled = true
judul.TextColor3 = Color3.fromRGB(232, 226, 206)
judul.TextTransparency = 1
judul.Text = "Kereta belum tiba."
judul.Parent = holder

local sub = Instance.new("TextLabel")
sub.Name = "Sub"
sub.BackgroundTransparency = 1
sub.Position = UDim2.fromScale(0, 0.70)
sub.Size = UDim2.fromScale(1, 0.22)
sub.Font = Enum.Font.Code
sub.TextSize = 18
sub.TextColor3 = Color3.fromRGB(154, 146, 126)
sub.TextTransparency = 1
sub.Text = "PERON 03"
sub.Parent = holder

local function fade(obj, prop, target, time)
    TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad), { [prop] = target }):Play()
end

local function tampilkan(teks, teksSub)
    judul.Text = teks
    sub.Text = teksSub or "PERON 03"
    holder.Visible = true
    holder.BackgroundTransparency = 1
    judul.TextTransparency = 1
    sub.TextTransparency = 1
    fade(holder, "BackgroundTransparency", 0.32, 0.35)
    fade(judul, "TextTransparency", 0, 0.35)
    fade(sub, "TextTransparency", 0.15, 0.35)
    task.delay(5, function()
        fade(holder, "BackgroundTransparency", 1, 0.6)
        fade(judul, "TextTransparency", 1, 0.6)
        fade(sub, "TextTransparency", 1, 0.6)
        task.wait(0.7)
        holder.Visible = false
    end)
end

ev.OnClientEvent:Connect(function(teks, teksSub)
    print("[HorrorLobby][client] pesan gerbang diterima: " .. tostring(teks))
    player:SetAttribute("LastGateMessage", tostring(teks))
    player:SetAttribute("GateMessageCount", (player:GetAttribute("GateMessageCount") or 0) + 1)
    tampilkan(teks, teksSub)
end)

print("[HorrorLobby][client] siap menerima pesan gerbang")
