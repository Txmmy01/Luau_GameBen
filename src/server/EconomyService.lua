local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local EconomyService = {}
local DataService, Notify, PushState

function EconomyService.Init(dataService, notify, pushState)
	DataService, Notify, PushState = dataService, notify, pushState
	task.spawn(function()
		while true do
			task.wait(Config.IncomeTickSeconds)
			for player, data in pairs(DataService.Cache) do
				local income = 0
				for _, pet in ipairs(data.Pets) do
					for _, placedId in pairs(data.PlacedPets) do
						if placedId == pet.Id then income += pet.Income end
					end
				end
				if income > 0 then
					local amount = math.floor(income * Config.IncomeTickSeconds)
					data.Cash += amount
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
