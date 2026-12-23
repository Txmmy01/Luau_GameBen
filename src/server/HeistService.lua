local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local HeistService = {}
local DataService, PetService, PlotService, Notify, PushState
local active = {}

function HeistService.Init(dataService, petService, plotService, notify, pushState)
	DataService, PetService, PlotService, Notify, PushState = dataService, petService, plotService, notify, pushState
end

local function chooseTarget(thief)
	local candidates = {}
	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= thief then
			local data = DataService.Get(target)
			if data then
				for slot, petId in pairs(data.PlacedPets) do
					local pet = PetService.Find(data, petId)
					if pet then table.insert(candidates, {Player=target, Data=data, Pet=pet, Slot=tonumber(slot)}) end
				end
			end
		end
	end
	if #candidates == 0 then return nil end
	return candidates[Random.new():NextInteger(1,#candidates)]
end

function HeistService.Start(player)
	local data = DataService.Get(player)
	if not data or active[player] then return end
	local target = chooseTarget(player)
	if not target then
		Notify:FireClient(player, "error", "Zum Stehlen muss ein anderer Spieler ein Pet auf seinem Plot haben.")
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	active[player] = true
	local distance = math.clamp(data.Power * 1.8, 35, Config.MaxThrowDistance)
	local policeSpeed = Config.HeistBaseSpeed + distance / 65
	local startPosition = root.Position
	local guard = Instance.new("Model")
	guard.Name = "CoinboundPolice"
	local guardOrigin = root.Position - root.CFrame.LookVector * 12
	local function policePart(name, size, offset, color, material)
		local part = Instance.new("Part")
		part.Name, part.Size = name, size
		part.Position = guardOrigin + offset
		part.Color, part.Material = color, material or Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide = true, false
		part.Parent = guard
		return part
	end
	local body = policePart("HumanoidRootPart", Vector3.new(2.2, 3.2, 1.3), Vector3.new(0, 0, 0), Color3.fromRGB(30, 65, 145))
	policePart("Head", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 2.35, 0), Color3.fromRGB(235, 190, 150))
	policePart("Cap", Vector3.new(1.9, 0.35, 1.9), Vector3.new(0, 3.25, 0), Color3.fromRGB(20, 40, 100))
	policePart("Badge", Vector3.new(0.45, 0.55, 0.12), Vector3.new(0.55, 0.45, -0.72), Color3.fromRGB(255, 205, 55), Enum.Material.Metal)
	guard.PrimaryPart = body
	guard.Parent = workspace

	local escaped, caught = false, false
	local started = os.clock()
	local timeLimit = math.clamp(distance / 13, 7, 32)
	Notify:FireClient(player, "heist", ("Polizei! Fliehe %.0f Studs – Ziel: %s"):format(distance, target.Pet.Name))

	while player.Parent and root.Parent and os.clock() - started < timeLimit do
		local offset = root.Position - body.Position
		local separation = offset.Magnitude
		if separation < 4.5 then caught = true break end
		if (root.Position - startPosition).Magnitude >= distance then escaped = true break end
		if separation > 0.05 then
			local step = math.min(policeSpeed * 0.1, separation)
			local nextPosition = body.Position + offset.Unit * step
			guard:PivotTo(CFrame.lookAt(nextPosition, root.Position))
		end
		task.wait(0.1)
	end

	if not escaped and not caught and root.Parent then
		escaped = (root.Position - startPosition).Magnitude >= distance * 0.7
	end

	if escaped and player.Parent and target.Player.Parent and DataService.Get(player) then
		local victimData = DataService.Get(target.Player)
		if victimData and PetService.Find(victimData, target.Pet.Id) then
			local clone = Util.deepCopy(target.Pet)
			clone.Id = Util.newId()
			local slotKey = tostring(target.Slot)
			if victimData.PlacedPets[slotKey] == target.Pet.Id then
				victimData.PlacedPets[slotKey] = nil
				PlotService.RemovePet(target.Player, target.Slot)
			end
			local index = table.find(victimData.Pets, target.Pet)
			if index then table.remove(victimData.Pets, index) end
			table.insert(data.Pets, clone)
			data.Stats.HeistsEscaped += 1
			Notify:FireClient(player, "success", "Flucht gelungen! " .. clone.Name .. " gestohlen.")
			Notify:FireClient(target.Player, "error", clone.Name .. " wurde von einem Dieb gestohlen!")
			PushState(target.Player)
		else
			Notify:FireClient(player, "error", "Das Ziel-Pet ist nicht mehr verfügbar.")
		end
	elseif caught and player.Parent and DataService.Get(player) then
		data.Stats.HeistsCaught += 1
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.Health = 0 end
		Notify:FireClient(player, "error", "Der Polizist hat dich erwischt! Diebstahl fehlgeschlagen.")
	elseif player.Parent then
		Notify:FireClient(player, "error", "Die Flucht ist gescheitert.")
	end

	if guard.Parent then guard:Destroy() end
	active[player] = nil
	if player.Parent then PushState(player) end
end

function HeistService.Cancel(player)
	active[player] = nil
end

return HeistService
