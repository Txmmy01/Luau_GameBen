local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PremiumService = {}
local DataService,Notify,PushState
-- Set these IDs in Config after creating matching Developer Products in Creator Dashboard.
local function products()
	return {
		[tonumber(require(game:GetService("ReplicatedStorage").Shared.Config).PremiumProducts.CashSmall) or 0]={Cash=50000},
		[tonumber(require(game:GetService("ReplicatedStorage").Shared.Config).PremiumProducts.CashLarge) or 0]={Cash=500000},
	}
end
function PremiumService.Init(ds,notify,push)
	DataService,Notify,PushState=ds,notify,push
	MarketplaceService.ProcessReceipt=function(receipt)
		local player=Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local item=products()[receipt.ProductId]
		if not item then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local data=DataService.Get(player); if not data then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local receiptKey=tostring(receipt.PurchaseId)
		if data.ProcessedReceipts and data.ProcessedReceipts[receiptKey] then return Enum.ProductPurchaseDecision.PurchaseGranted end
		data.ProcessedReceipts=data.ProcessedReceipts or {}
		data.ProcessedReceipts[receiptKey]=true
		data.Cash+=item.Cash
		if not DataService.Save(player) then data.ProcessedReceipts[receiptKey]=nil; data.Cash-=item.Cash; return Enum.ProductPurchaseDecision.NotProcessedYet end
		Notify:FireClient(player,"success","Premium-Kauf gutgeschrieben: +"..item.Cash.." Coins.")
		PushState(player)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end
function PremiumService.Prompt(player,productKey)
	local config=require(game:GetService("ReplicatedStorage").Shared.Config).PremiumProducts
	local id=config[productKey]
	if type(id)~="number" or id<=0 then Notify:FireClient(player,"error","Developer-Product-ID fehlt noch in Config.PremiumProducts."); return end
	MarketplaceService:PromptProductPurchase(player,id)
end
return PremiumService
