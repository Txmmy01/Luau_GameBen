local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local Store = DataStoreService:GetDataStore(Config.DataStoreName)

local DataService = {}
local cache = {}
local saving = {}
local leaving = {}

local TEMPLATE = {
	Version = 1, Cash = Config.StartingCash, Power = Config.StartingPower, CurrentWorld = "Meadow", Rebirths = 0,
	DailyQuests = {Day = "", Progress = {}, Claimed = {}}, AchievementsClaimed = {}, ProcessedReceipts = {},
	Coins = {Starter = true}, EquippedCoin = "Starter", Pets = {}, PlacedPets = {},
	Machines = {}, MachineLevels = {}, UnlockedWorlds = {Meadow = true},
	Stats = {Throws = 0, Distance = 0, HeistsEscaped = 0, HeistsCaught = 0},
}

local function normalize(data)
	if type(data) ~= "table" then data = {} end
	for key, value in pairs(TEMPLATE) do
		if data[key] == nil then data[key] = Util.deepCopy(value) end
	end
	data.Cash = math.max(0, tonumber(data.Cash) or Config.StartingCash)
	data.Power = math.max(Config.StartingPower, tonumber(data.Power) or Config.StartingPower)
	data.Rebirths = math.clamp(math.floor(tonumber(data.Rebirths) or 0), 0, 25)
	if type(data.DailyQuests) ~= "table" then data.DailyQuests = Util.deepCopy(TEMPLATE.DailyQuests) end
	if type(data.DailyQuests.Progress) ~= "table" then data.DailyQuests.Progress = {} end
	if type(data.DailyQuests.Claimed) ~= "table" then data.DailyQuests.Claimed = {} end
	if type(data.AchievementsClaimed) ~= "table" then data.AchievementsClaimed = {} end
	if type(data.ProcessedReceipts) ~= "table" then data.ProcessedReceipts = {} end
	if type(data.CurrentWorld) ~= "string" then data.CurrentWorld = "Meadow" end
	if type(data.Coins) ~= "table" then data.Coins = {Starter = true} end
	if type(data.Pets) ~= "table" then data.Pets = {} end
	if type(data.PlacedPets) ~= "table" then data.PlacedPets = {} end
	if type(data.Machines) ~= "table" then data.Machines = {} end
	if type(data.MachineLevels) ~= "table" then data.MachineLevels = {} end
	if type(data.UnlockedWorlds) ~= "table" then data.UnlockedWorlds = {Meadow = true} end
	if type(data.Stats) ~= "table" then data.Stats = Util.deepCopy(TEMPLATE.Stats) end
	for stat, defaultValue in pairs(TEMPLATE.Stats) do
		data.Stats[stat] = math.max(0, tonumber(data.Stats[stat]) or defaultValue)
	end
	data.Coins.Starter = true
	if type(data.EquippedCoin) ~= "string" or not data.Coins[data.EquippedCoin] then data.EquippedCoin = "Starter" end
	return data
end

function DataService.Load(player)
	local key = "Player_" .. player.UserId
	local loaded
	local loadSucceeded = false
	for attempt = 1, 3 do
		local ok, result = pcall(function() return Store:GetAsync(key) end)
		if ok then loaded = result; loadSucceeded = true; break end
		warn(("Data load %s attempt %d: %s"):format(player.Name, attempt, tostring(result)))
		task.wait(attempt * 2)
	end
	if not loadSucceeded then
		player:Kick("Deine Daten konnten nicht geladen werden. Bitte versuche es erneut.")
		return nil
	end
	if not player.Parent then return nil end
	cache[player] = normalize(loaded)
	return cache[player]
end

function DataService.Get(player) return cache[player] end
function DataService.GetAll() return cache end

function DataService.Save(player)
	local data = cache[player]
	if not data then return false end
	while saving[player] do
		task.wait(0.1)
		if not cache[player] then return false end
	end
	saving[player] = true
	local snapshot = Util.deepCopy(data)
	local key = "Player_" .. player.UserId
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			Store:UpdateAsync(key, function() return snapshot end)
		end)
		if ok then
			saving[player] = nil
			return true
		end
		warn(("Data save %s attempt %d: %s"):format(player.Name, attempt, tostring(err)))
		task.wait(attempt * 2)
	end
	saving[player] = nil
	return false
end

function DataService.Remove(player)
	leaving[player] = true
	while saving[player] do task.wait(0.1) end
	if DataService.Save(player) then
		cache[player] = nil
		leaving[player] = nil
		return
	end

	-- Keep the last in-memory snapshot alive after PlayerRemoving. A transient
	-- DataStore outage must not discard the only copy before BindToClose/retry.
	warn(("Keeping unsaved data for %s in memory; retrying in background."):format(player.Name))
	task.spawn(function()
		for attempt = 1, 5 do
			task.wait(math.min(10 * attempt, 60))
			if DataService.Save(player) then
				cache[player] = nil
				leaving[player] = nil
				return
			end
		end
		warn(("Final save retries failed for %s; data remains cached until shutdown."):format(player.Name))
	end)
end

function DataService.Start()
	Players.PlayerAdded:Connect(function(player) DataService.Load(player) end)
	Players.PlayerRemoving:Connect(DataService.Remove)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(DataService.Load, player) end
	task.spawn(function()
		while true do
			task.wait(Config.AutoSaveSeconds)
			for player in pairs(cache) do task.spawn(DataService.Save, player) end
		end
	end)
	game:BindToClose(function()
		local pending = 0
		for player in pairs(cache) do
			pending += 1
			task.spawn(function() DataService.Save(player); pending -= 1 end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do task.wait(0.1) end
	end)
end

return DataService
