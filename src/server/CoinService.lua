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
	if not data or activeThrows[player] then return end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or player:GetAttribute("ThrowReady") == false then
		if root then Notify:FireClient(player, "error", "Kehre zuerst zu deinem Plot zurück!") end
		return
	end
	local coin = Config.Coins[data.EquippedCoin]
	if not coin or not data.Coins[data.EquippedCoin] then return end

	activeThrows[player] = true
	player:SetAttribute("ThrowReady", false)
	local token
	local ok, err = xpcall(function()
		local distance = math.clamp(math.sqrt(math.max(0, tonumber(data.Power) or Config.StartingPower) / Config.StartingPower) * 45 * coin.Power, 25, Config.MaxThrowDistance)
		local landing = root.Position + root.CFrame.LookVector * distance
		landing = Vector3.new(landing.X, 3, landing.Z)
		token = Instance.new("Part")
		token.Name, token.Shape, token.Size = "ThrownCoin", Enum.PartType.Cylinder, Vector3.new(0.35, 2.4, 2.4)
		token.Material, token.Color, token.Anchored = Enum.Material.Metal, coin.Color, true
		token.CanCollide, token.CanTouch, token.CanQuery = false, false, false
		token.CFrame, token.Parent = CFrame.new(root.Position + Vector3.new(0, 3, 0)), workspace
		token.Orientation = Vector3.new(0, 0, 90)
		local start, duration, started = token.Position, math.clamp(distance / 115, 0.45, 2.5), os.clock()
		while token.Parent and player.Parent and root.Parent and os.clock() - started < duration do
			local alpha = math.clamp((os.clock() - started) / duration, 0, 1)
			token.Position = start:Lerp(landing, alpha) + Vector3.new(0, math.sin(alpha * math.pi) * math.min(distance * 0.12, 35), 0)
			token.Orientation += Vector3.new(0, 0, 28)
			task.wait()
		end
		if not player.Parent or not root.Parent or not DataService.Get(player) then
			if player.Parent and DataService.Get(player) then player:SetAttribute("ThrowReady", true) end
			return
		end
		if token.Parent then token.Position = landing end

		local worldMultiplier = 1
		for _, world in ipairs(Config.Worlds) do
			if world.Id == data.CurrentWorld then worldMultiplier = world.Multiplier break end
		end
		local pet = PetService.Roll(coin.Luck * worldMultiplier * RebirthService.GetMultiplier(data.Rebirths))
		pet.Income, pet.Value = math.floor(pet.Income * worldMultiplier), math.floor(pet.Value * worldMultiplier)
		table.insert(data.Pets, pet)
		QuestService.Add(player, "Throws", 1)
		QuestService.Add(player, "Collect", 1)
		data.Stats.Throws += 1
		data.Stats.Distance = math.max(data.Stats.Distance, distance)
		Notify:FireClient(player, "roll", {Pet = pet, Distance = math.floor(distance), Coin = coin.Name})
		PushState(player)
	end, debug.traceback)

	if token and token.Parent then task.delay(2, function() if token.Parent then token:Destroy() end end) end
	activeThrows[player] = nil
	if not ok then
		warn(("Coin throw failed for %s: %s"):format(player.Name, tostring(err)))
		if player.Parent then
			player:SetAttribute("ThrowReady", true)
			Notify:FireClient(player, "error", "Der Wurf ist fehlgeschlagen. Bitte versuche es erneut.")
		end
	end
end

function CoinService.Clear(player)
	activeThrows[player] = nil
end

return CoinService
