local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local QuestService = require(script.Parent.QuestService)
local RebirthService = require(script.Parent.RebirthService)
local CoinService = {}
local DataService, PlotService, PetService, Notify, PushState
local activeThrows = {}

function CoinService.Init(dataService, plotService, petService, notify, pushState)
	DataService, PlotService, PetService, Notify, PushState = dataService, plotService, petService, notify, pushState
end

function CoinService.Throw(player)
	local data = DataService.Get(player)
	if not data then return end
	if activeThrows[player] then return end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if player:GetAttribute("ThrowReady") == false then
		Notify:FireClient(player, "error", "Kehre zuerst zu deinem Plot zurück!")
		return
	end
	local coin = Config.Coins[data.EquippedCoin]
	if not coin or not data.Coins[data.EquippedCoin] then return end
	activeThrows[player] = true
	player:SetAttribute("ThrowReady", false)
	local distance = math.clamp(math.sqrt(data.Power / Config.StartingPower) * 45 * coin.Power, 25, Config.MaxThrowDistance)
	local direction = root.CFrame.LookVector
	local landing = root.Position + direction * distance
	landing = Vector3.new(landing.X, 3, landing.Z)
	local token = Instance.new("Part")
	token.Name, token.Shape, token.Size = "ThrownCoin", Enum.PartType.Cylinder, Vector3.new(0.35,2.4,2.4)
	token.Material, token.Color, token.Anchored = Enum.Material.Metal, coin.Color, true
	token.CanCollide, token.CFrame, token.Parent = false, CFrame.new(root.Position + Vector3.new(0,3,0)), workspace
	token.Orientation = Vector3.new(0,0,90)
	local start = token.Position
	local duration = math.clamp(distance / 115, 0.45, 2.5)
	local started = os.clock()
	while token.Parent and os.clock() - started < duration do
		local alpha = math.clamp((os.clock()-started)/duration,0,1)
		local pos = start:Lerp(landing,alpha) + Vector3.new(0, math.sin(alpha*math.pi)*math.min(distance*0.12,35), 0)
		token.Position = pos
		token.Orientation += Vector3.new(0,0,28)
		task.wait()
	end
	if token.Parent then token.Position = landing end
	task.delay(2, function() if token.Parent then token:Destroy() end end)
	local worldMultiplier = 1
	for _, world in ipairs(Config.Worlds) do
		if world.Id == data.CurrentWorld then worldMultiplier = world.Multiplier break end
	end
	local rebirthMultiplier = RebirthService.GetMultiplier(data.Rebirths)
	local pet = PetService.Roll(coin.Luck * worldMultiplier * rebirthMultiplier)
	pet.Income = math.floor(pet.Income * worldMultiplier * rebirthMultiplier)
	pet.Value = math.floor(pet.Value * worldMultiplier)
	table.insert(data.Pets, pet)
	QuestService.Add(player, "Throws", 1)
	QuestService.Add(player, "Collect", 1)
	data.Stats.Throws += 1
	data.Stats.Distance = math.max(data.Stats.Distance, distance)
	Notify:FireClient(player, "roll", {Pet=pet, Distance=math.floor(distance), Coin=coin.Name})
	PushState(player)
	activeThrows[player] = nil
end

function CoinService.Clear(player) activeThrows[player] = nil end
return CoinService
