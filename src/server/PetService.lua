local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local PetService = {}

function PetService.Roll(luck, rng)
	rng = rng or Random.new()
	local total = 0
	local weights = {}
	for rarity, info in pairs(Config.Rarities) do
		local weight = info.Weight
		if rarity ~= "Common" then weight *= math.max(1, luck) ^ (rarity == "Secret" and 1.65 or 0.72) end
		weights[rarity] = weight; total += weight
	end
	local roll, cursor = rng:NextNumber(0,total), 0
	local chosen = "Common"
	for rarity, weight in pairs(weights) do
		cursor += weight
		if roll <= cursor then chosen = rarity break end
	end
	local pool = {}
	for _, pet in ipairs(Config.Pets) do if pet.Rarity == chosen then table.insert(pool, pet) end end
	if #pool == 0 then pool = {Config.Pets[1]} end
	local source = pool[rng:NextInteger(1,#pool)]
	local result = Util.deepCopy(source)
	-- DataStoreService does not serialize Color3 values; store plain numeric channels.
	result.Color = {R = source.Color.R, G = source.Color.G, B = source.Color.B}
	result.Id = Util.newId()
	result.ObtainedAt = os.time()
	return result
end

function PetService.Find(data, id)
	for _, pet in ipairs(data.Pets) do if pet.Id == id then return pet end end
	return nil
end

function PetService.Place(data, petId, slot)
	if type(slot) ~= "number" or slot < 1 or slot > Config.PlotSlots or slot % 1 ~= 0 then return false, "Invalid slot" end
	for _, id in pairs(data.PlacedPets) do if id == petId then return false, "Pet already placed" end end
	local pet = PetService.Find(data, petId)
	if not pet then return false, "Pet not owned" end
	if data.PlacedPets[tostring(slot)] then return false, "Slot occupied" end
	data.PlacedPets[tostring(slot)] = petId
	return true, pet
end

function PetService.Remove(data, slot)
	local id = data.PlacedPets[tostring(slot)]
	if not id then return false, "Empty slot" end
	data.PlacedPets[tostring(slot)] = nil
	return true, id
end

return PetService
