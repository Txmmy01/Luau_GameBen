local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local QuestService = {}
local DataService, Notify, PushState
local function ensure(data)
	local today = os.date("!%Y-%m-%d")
	if type(data.DailyQuests) ~= "table" then data.DailyQuests = {Day=today,Progress={},Claimed={}} end
	if data.DailyQuests.Day ~= today then data.DailyQuests = {Day=today,Progress={},Claimed={}} end
	data.DailyQuests.Progress = data.DailyQuests.Progress or {}
	data.DailyQuests.Claimed = data.DailyQuests.Claimed or {}
end
function QuestService.Init(ds,notify,push) DataService,Notify,PushState=ds,notify,push end
function QuestService.Ensure(data) ensure(data) end
function QuestService.Add(player,id,amount)
	local data=DataService.Get(player); if not data then return end
	ensure(data)
	for _,q in ipairs(Config.DailyQuests) do
		if q.Id==id then data.DailyQuests.Progress[id]=math.min(q.Goal,(tonumber(data.DailyQuests.Progress[id]) or 0)+math.max(0,tonumber(amount) or 0)); return end
	end
end
function QuestService.Claim(player,id)
	local data=DataService.Get(player); if not data then return end
	ensure(data)
	for _,q in ipairs(Config.DailyQuests) do
		if q.Id==id then
			if data.DailyQuests.Claimed[id] or (tonumber(data.DailyQuests.Progress[id]) or 0)<q.Goal then Notify:FireClient(player,"error","Quest noch nicht abgeschlossen."); return end
			data.DailyQuests.Claimed[id]=true; data.Cash+=q.RewardCash; data.Power+=q.RewardPower
			Notify:FireClient(player,"success",q.Name.." abgeschlossen! +"..q.RewardCash.." Coins und +"..q.RewardPower.." Power.")
			PushState(player); return
		end
	end
end
return QuestService
