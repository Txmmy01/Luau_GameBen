local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local WorldService = require(script.Parent.WorldService)
local PlotService = require(script.Parent.PlotService)
local EconomyService = require(script.Parent.EconomyService)
local PetService = require(script.Parent.PetService)
local CoinService = require(script.Parent.CoinService)
local TrainingService = require(script.Parent.TrainingService)
local HeistService = require(script.Parent.HeistService)
local QuestService = require(script.Parent.QuestService)
local RebirthService = require(script.Parent.RebirthService)
local AchievementService = require(script.Parent.AchievementService)
local TradeService = require(script.Parent.TradeService)
local PetProgressionService = require(script.Parent.PetProgressionService)
local BossService = require(script.Parent.BossService)
local PremiumService = require(script.Parent.PremiumService)

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name, remotes.Parent = "Remotes", ReplicatedStorage
local function remote(className,name)
	local item=remotes:FindFirstChild(name) or Instance.new(className)
	item.Name,item.Parent=name,remotes
	return item
end
local Action=remote("RemoteEvent","Action")
local Notify=remote("RemoteEvent","Notify")
local State=remote("RemoteEvent","State")
local GetState=remote("RemoteFunction","GetState")

local lastAction={}
local function pushState(player)
	local data=DataService.Get(player)
	if not data then return end
	State:FireClient(player,data)
end

DataService.Start()
WorldService.Init()
PlotService.Init()

-- World portals are server-authoritative: power is checked before unlocking or teleporting.
for _, zone in ipairs(workspace.CoinboundWorld:GetChildren()) do
	local portal = zone:FindFirstChild("Portal")
	local prompt = portal and portal:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(function(player)
			local data = DataService.Get(player)
			local worldId = portal:GetAttribute("WorldId")
			if not data or type(worldId) ~= "string" then return end
			for _, world in ipairs(Config.Worlds) do
				if world.Id == worldId then
					if data.Power < world.RequiredPower then
						Notify:FireClient(player, "error", "Benötigt "..world.RequiredPower.." Wurfkraft.")
						return
					end
					data.UnlockedWorlds[worldId] = true
					data.CurrentWorld = worldId
					local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if root then root.CFrame = CFrame.new(portal.Position + Vector3.new(0, 5, 24)) end
					Notify:FireClient(player, "success", world.Name.." betreten! Pet-Einnahmen und Glück x"..world.Multiplier)
					pushState(player)
					return
				end
			end
		end)
	end
end
EconomyService.Init(DataService,Notify,pushState)
CoinService.Init(DataService,PlotService,PetService,Notify,pushState)
TrainingService.Init(DataService,EconomyService,Notify,pushState)
for _, core in ipairs(workspace.TrainingStations:GetChildren()) do
	if core.Name:sub(-5) == "_Core" then
		local prompt = core:FindFirstChildOfClass("ProximityPrompt")
		local machineId = core:GetAttribute("MachineId")
		if prompt and type(machineId) == "string" then
			prompt.Triggered:Connect(function(player) TrainingService.Train(player, machineId) end)
		end
	end
end
HeistService.Init(DataService,PetService,PlotService,Notify,pushState)
QuestService.Init(DataService,Notify,pushState)
RebirthService.Init(DataService,Notify,pushState)
AchievementService.Init(DataService,Notify,pushState)
TradeService.Init(DataService,Notify,pushState)
PetProgressionService.Init(DataService,Notify,pushState)
BossService.Init(DataService,Notify,pushState)
PremiumService.Init(DataService,Notify,pushState)

local function onPlayer(player)
	task.spawn(function()
		local deadline=os.clock()+20
		while not DataService.Get(player) and os.clock()<deadline and player.Parent do task.wait(0.1) end
		local data=DataService.Get(player); if not data then return end
		QuestService.Ensure(data)
		local plot=PlotService.Assign(player,data)
		player:SetAttribute("ThrowReady",true)
		if plot then
			local spawn=plot.Model:FindFirstChild("PlotSpawn") or Instance.new("Part")
			spawn.Name="PlotSpawn"; spawn.Size=Vector3.new(5,1,5); spawn.Transparency=1; spawn.CanCollide=false; spawn.Anchored=true; spawn.Position=Vector3.new(plot.X,3,plot.Z+35); spawn.Parent=plot.Model
			player.CharacterAdded:Connect(function(character)
				task.wait(0.25)
				local root=character:FindFirstChild("HumanoidRootPart")
				if root then root.CFrame=CFrame.new(spawn.Position+Vector3.new(0,3,0)) end
			end)
			if player.Character then
				local root=player.Character:FindFirstChild("HumanoidRootPart")
				if root then root.CFrame=CFrame.new(spawn.Position+Vector3.new(0,3,0)) end
			end
		end
		pushState(player)
	end)
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(player)
	PlotService.Release(player); CoinService.Clear(player); HeistService.Cancel(player); TradeService.Remove(player); lastAction[player]=nil
end)
for _,player in ipairs(Players:GetPlayers()) do onPlayer(player) end

GetState.OnServerInvoke=function(player) return DataService.Get(player) end

Action.OnServerEvent:Connect(function(player,action,payload)
	if type(action)~="string" then return end
	local now=os.clock()
	if lastAction[player] and now-lastAction[player]<Config.ActionCooldown then return end
	lastAction[player]=now
	local data=DataService.Get(player); if not data then return end
	if action=="Throw" then
		task.spawn(CoinService.Throw,player)
	elseif action=="BuyCoin" and type(payload)=="string" then
		local coin=Config.Coins[payload]
		if coin and not data.Coins[payload] and data.Cash>=coin.Price then
			data.Cash-=coin.Price; data.Coins[payload]=true
			Notify:FireClient(player,"success",coin.Name.." gekauft"); pushState(player)
		else Notify:FireClient(player,"error","Kauf nicht möglich") end
	elseif action=="EquipCoin" and type(payload)=="string" and data.Coins[payload] and Config.Coins[payload] then
		data.EquippedCoin=payload; pushState(player)
	elseif action=="PlacePet" and type(payload)=="table" then
		local ok,result=PetService.Place(data,payload.PetId,tonumber(payload.Slot))
		if ok then PlotService.ShowPet(player,result,tonumber(payload.Slot)); pushState(player) else Notify:FireClient(player,"error",result) end
	elseif action=="RemovePet" then
		local slot=tonumber(payload); local ok=PetService.Remove(data,slot)
		if ok then PlotService.RemovePet(player,slot); pushState(player) end
	elseif action=="BuyMachine" and type(payload)=="string" then
		TrainingService.Buy(player,payload)
	elseif action=="Train" and type(payload)=="string" then
		TrainingService.Train(player,payload)
	elseif action=="Heist" then
		task.spawn(HeistService.Start,player)
	elseif action=="ClaimQuest" and type(payload)=="string" then
		QuestService.Claim(player,payload)
	elseif action=="ClaimAchievement" and type(payload)=="string" then
		AchievementService.Claim(player,payload)
	elseif action=="Rebirth" then
		RebirthService.Rebirth(player)
	elseif action=="ReturnToPlot" then
		local position=PlotService.GetReturnPosition(player)
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if position and root and (root.Position-position).Magnitude<28 then
			player:SetAttribute("ThrowReady",true)
			Notify:FireClient(player,"success","Wurf bereit!")
			pushState(player)
		else
			Notify:FireClient(player,"error","Du bist noch nicht an deinem Plot.")
		end
	elseif action=="TradeRequest" and type(payload)=="number" then
		TradeService.Request(player,payload)
	elseif action=="TradeAction" and type(payload)=="table" then
		TradeService.Respond(player,payload)
	elseif action=="HatchEgg" and type(payload)=="string" then
		PetProgressionService.Hatch(player,payload)
	elseif action=="UpgradePet" and type(payload)=="string" then
		PetProgressionService.Upgrade(player,payload)
	elseif action=="EvolvePet" and type(payload)=="string" then
		PetProgressionService.Evolve(player,payload)
	elseif action=="BossAttack" then
		BossService.Attack(player)
	elseif action=="PremiumPurchase" and type(payload)=="string" then
		PremiumService.Prompt(player,payload)
	elseif action=="UnlockWorld" and type(payload)=="string" then
		for _,world in ipairs(Config.Worlds) do
			if world.Id==payload and data.Power>=world.RequiredPower then data.UnlockedWorlds[payload]=true; Notify:FireClient(player,"success",world.Name.." freigeschaltet"); pushState(player) end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		for _,player in ipairs(Players:GetPlayers()) do
			if player:GetAttribute("ThrowReady")==false then
				local position=PlotService.GetReturnPosition(player)
				local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if position and root and (root.Position-position).Magnitude<12 then player:SetAttribute("ThrowReady",true); Notify:FireClient(player,"success","Zurück am Plot – nächster Wurf bereit!") end
			end
		end
	end
end)
