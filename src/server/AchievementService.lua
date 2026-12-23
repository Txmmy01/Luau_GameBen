local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local AchievementService={}
local DataService,Notify,PushState
function AchievementService.Init(ds,notify,push) DataService,Notify,PushState=ds,notify,push end
function AchievementService.Progress(data,achievement)
	if achievement.Metric=="Pets" then return #data.Pets end
	if achievement.Metric=="Rebirths" then return tonumber(data.Rebirths) or 0 end
	return tonumber(data.Stats[achievement.Metric]) or 0
end
function AchievementService.Claim(player,id)
	local data=DataService.Get(player); if not data then return end
	data.AchievementsClaimed=data.AchievementsClaimed or {}
	for _,achievement in ipairs(Config.Achievements) do
		if achievement.Id==id then
			if data.AchievementsClaimed[id] or AchievementService.Progress(data,achievement)<achievement.Goal then
				Notify:FireClient(player,"error","Achievement noch nicht abgeschlossen.")
				return
			end
			data.AchievementsClaimed[id]=true
			data.Cash+=achievement.RewardCash
			data.Power+=achievement.RewardPower
			Notify:FireClient(player,"success",achievement.Name.." freigeschaltet! +"..achievement.RewardCash.." Coins und +"..achievement.RewardPower.." Power.")
			PushState(player)
			return
		end
	end
end
return AchievementService
