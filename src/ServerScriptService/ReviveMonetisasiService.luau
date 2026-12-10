-- ReviveMonetisasiService: Handler Developer Product "Hidup Lagi" (15 Robux)
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ReviveMonetisasiService = {}

-- >>> ISI ID DEVELOPER PRODUCT 15 ROBUX DARI ROBLOX CREATOR HUB DI SINI <<<
-- Cara buat: Creator Hub -> Creations -> Kereta Terakhir: KM 20 -> Monetization -> Developer Products -> Create (Harga 15 Robux) -> salin Product ID ke bawah:
ReviveMonetisasiService.DEV_PRODUCT_HIDUP_LAGI_ID = 0

local pendingCallback = {} -- [userId] = fn()

function ReviveMonetisasiService.daftarCallbackHidupLagi(pemain, cb)
	if not pemain then return end
	pendingCallback[pemain.UserId] = cb
end

function ReviveMonetisasiService.hapusCallback(pemain)
	if not pemain then return end
	pendingCallback[pemain.UserId] = nil
end

function ReviveMonetisasiService.mintaBeliHidupLagi(pemain)
	if not pemain or pemain.Parent ~= Players then return false, "invalid" end
	local cb = pendingCallback[pemain.UserId]
	if not cb then return false, "no_pending" end

	local prodId = tonumber(ReviveMonetisasiService.DEV_PRODUCT_HIDUP_LAGI_ID) or 0
	if prodId > 0 then
		local ok, err = pcall(function()
			MarketplaceService:PromptProductPurchase(pemain, prodId)
		end)
		if not ok then
			warn("[ReviveMonetisasi] PromptProductPurchase gagal:", err)
			return false, "prompt_failed"
		end
		return true, "prompted"
	else
		-- Di Roblox Studio Play Test, izinkan simulasi agar developer bisa langsung tes alur Hidup Lagi tanpa error
		if RunService:IsStudio() then
			pendingCallback[pemain.UserId] = nil
			task.delay(0.35, function()
				if pemain.Parent == Players then
					cb(pemain)
				end
			end)
			return true, "studio_sim"
		end
		return false, "belum_diatur"
	end
end

Players.PlayerRemoving:Connect(function(p)
	pendingCallback[p.UserId] = nil
end)

MarketplaceService.ProcessReceipt = function(receiptInfo)
	local prodId = tonumber(ReviveMonetisasiService.DEV_PRODUCT_HIDUP_LAGI_ID) or 0
	if prodId > 0 and receiptInfo.ProductId == prodId then
		local plr = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if not plr then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local cb = pendingCallback[plr.UserId]
		pendingCallback[plr.UserId] = nil
		if cb then
			local ok, err = pcall(cb, plr)
			if not ok then
				warn("[ReviveMonetisasi] Callback hidup lagi error:", err)
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

return ReviveMonetisasiService
