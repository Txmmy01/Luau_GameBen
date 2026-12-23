local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local RebirthService={}
local DataService,Notify,PushState
function RebirthService.Init(ds,notify,push) DataService,Notify,PushState=ds,notify,push end
function RebirthService.Requirements(count) count=math.max(0,math.floor(tonumber(count) or 0)); return math.floor(100000*2^count),math.floor(500*1.8^count) end
function RebirthService.GetMultiplier(count) return 1.5^math.clamp(tonumber(count) or 0,0,25) end
function RebirthService.Rebirth(player)
	local data=DataService.Get(player); if not data then return end
	local count=math.floor(tonumber(data.Rebirths) or 0)
	if count>=25 then Notify:FireClient(player,"error","Maximale Rebirth-Stufe erreicht."); return end
	local cash,power=RebirthService.Requirements(count)
	if data.Cash<cash or data.Power<power then Notify:FireClient(player,"error",("Benötigt %s Coins und %s Power."):format(cash,power)); return end
	data.Rebirths=count+1; data.Cash=Config.StartingCash; data.Power=Config.StartingPower
	data.Machines={}; data.MachineLevels={}; data.CurrentWorld="Meadow"; data.UnlockedWorlds={Meadow=true}
	Notify:FireClient(player,"success",("REBIRTH %d! Permanenter Glücks- und Einkommensbonus x%.2f."):format(data.Rebirths,RebirthService.GetMultiplier(data.Rebirths)))
	PushState(player)
end
return RebirthService
