local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local QuestService = require(script.Parent.QuestService)
local RebirthService = require(script.Parent.RebirthService)
local EconomyService = {}
local DataService, Notify, PushState

function EconomyService.Init(dataService, notify, pushState)
	DataService, Notify, PushState = dataService, notify, pushState
	task.spawn(function()
		while true do
			task.wait(Config.IncomeTickSeconds)
			for player, data in pairs(DataService.GetAll()) do
				local income = 0
				local placed = {}
				for _, petId in pairs(data.PlacedPets) do placed[petId] = true end
				for _, pet in ipairs(data.Pets) do
					if placed[pet.Id] then income += tonumber(pet.Income) or 0 end
				end
				if income > 0 then
					local multiplier = RebirthService.GetMultiplier(data.Rebirths)
					local amount = math.floor(income * Config.IncomeTickSeconds * multiplier)
					data.Cash += amount
					QuestService.Add(player, "Earned", amount)
					Notify:FireClient(player, "income", amount)
					PushState(player)
				end
			end
		end
	end)
end

function EconomyService.CanAfford(data, price) return data.Cash >= price end
function EconomyService.Spend(data, price)
	if not EconomyService.CanAfford(data, price) then return false end
	data.Cash -= price
	return true
end

return EconomyService
