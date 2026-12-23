local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local QuestService = require(script.Parent.QuestService)
local TrainingService = {}
local DataService, EconomyService, Notify, PushState

function TrainingService.Init(dataService, economy, notify, pushState)
	DataService, EconomyService, Notify, PushState = dataService, economy, notify, pushState
end

function TrainingService.Buy(player, machineId)
	local data = DataService.Get(player); local machine = Config.Machines[machineId]
	if not data or not machine then return end
	if data.Machines[machineId] then Notify:FireClient(player,"error","Maschine bereits gekauft"); return end
	if not EconomyService.Spend(data,machine.Price) then Notify:FireClient(player,"error","Nicht genug Geld"); return end
	data.Machines[machineId] = true; data.MachineLevels[machineId] = 1
	Notify:FireClient(player,"success",machine.Name.." gekauft!")
	PushState(player)
end

function TrainingService.Train(player, machineId)
	local data = DataService.Get(player); local machine = Config.Machines[machineId]
	if not data or not machine or not data.Machines[machineId] then return end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local station = workspace:FindFirstChild("TrainingStations")
	local core = station and station:FindFirstChild(machineId .. "_Core")
	if not root or not core or (root.Position - core.Position).Magnitude > 18 then
		Notify:FireClient(player, "error", "Geh zur passenden Trainingsmaschine am Spawn.")
		return
	end
	local level = data.MachineLevels[machineId] or 1
	if level >= machine.MaxLevel then Notify:FireClient(player,"error","Maximales Level erreicht"); return end
	local price = math.floor(machine.Price * (0.18 + level * 0.12))
	if not EconomyService.Spend(data,price) then Notify:FireClient(player,"error","Training kostet "..price.." Coins"); return end
	data.MachineLevels[machineId] = level + 1
	QuestService.Add(player, "Train", 1)
	local gain = machine.PowerPerTrain * (1 + math.floor(level / 10) * 0.25)
	data.Power += math.floor(gain)
	Notify:FireClient(player,"train",{Gain=math.floor(gain),Power=data.Power,Level=level+1})
	PushState(player)
end

return TrainingService
