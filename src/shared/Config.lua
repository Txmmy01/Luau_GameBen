local Config = {}

Config.DataStoreName = "Coinbound_PlayerData_v1"
Config.StartingCash = 500
Config.StartingPower = 25
Config.PlotCount = 24
Config.PlotSpacing = 150
Config.PlotSlots = 12
Config.AutoSaveSeconds = 90
Config.IncomeTickSeconds = 5
Config.ActionCooldown = 0.35
Config.PremiumProducts = {CashSmall = 0, CashLarge = 0}
Config.Eggs = {Meadow = 250, Desert = 2500, Frost = 18000, Neon = 125000, Cosmic = 900000}
Config.MaxThrowDistance = 3000
Config.HeistBaseSpeed = 17

Config.Rarities = {
	Common = {Weight = 6000, Color = Color3.fromRGB(185, 190, 200), Multiplier = 1},
	Uncommon = {Weight = 2500, Color = Color3.fromRGB(80, 210, 120), Multiplier = 2.2},
	Rare = {Weight = 1000, Color = Color3.fromRGB(65, 150, 255), Multiplier = 5},
	Epic = {Weight = 400, Color = Color3.fromRGB(180, 90, 255), Multiplier = 12},
	Legendary = {Weight = 90, Color = Color3.fromRGB(255, 190, 55), Multiplier = 35},
	Mythic = {Weight = 9, Color = Color3.fromRGB(255, 75, 110), Multiplier = 110},
	Secret = {Weight = 1, Color = Color3.fromRGB(35, 245, 240), Multiplier = 500},
}

Config.Pets = {
	{Name="Mossling", Rarity="Common", Income=1, Value=25, Shape="Ball", Color=Color3.fromRGB(100,190,110)},
	{Name="Pebble Pup", Rarity="Common", Income=2, Value=40, Shape="Block", Color=Color3.fromRGB(145,135,125)},
	{Name="Bramble Boar", Rarity="Common", Income=3, Value=55, Shape="Block", Color=Color3.fromRGB(115,145,85)},
	{Name="Cloud Chick", Rarity="Uncommon", Income=5, Value=120, Shape="Ball", Color=Color3.fromRGB(220,235,255)},
	{Name="Ember Fox", Rarity="Uncommon", Income=7, Value=180, Shape="Ball", Color=Color3.fromRGB(255,125,65)},
	{Name="Moon Moth", Rarity="Uncommon", Income=9, Value=240, Shape="Ball", Color=Color3.fromRGB(180,175,255)},
	{Name="Tide Turtle", Rarity="Rare", Income=18, Value=650, Shape="Block", Color=Color3.fromRGB(60,175,210)},
	{Name="Neon Mantis", Rarity="Rare", Income=25, Value=900, Shape="Block", Color=Color3.fromRGB(120,255,90)},
	{Name="Frost Lynx", Rarity="Rare", Income=32, Value=1200, Shape="Ball", Color=Color3.fromRGB(150,220,255)},
	{Name="Prism Stag", Rarity="Epic", Income=65, Value=3500, Shape="Ball", Color=Color3.fromRGB(185,100,255)},
	{Name="Solar Serpent", Rarity="Epic", Income=90, Value=5000, Shape="Ball", Color=Color3.fromRGB(255,175,55)},
	{Name="Storm Golem", Rarity="Epic", Income=125, Value=7200, Shape="Block", Color=Color3.fromRGB(110,150,255)},
	{Name="Crown Griffin", Rarity="Legendary", Income=260, Value=18000, Shape="Ball", Color=Color3.fromRGB(255,215,70)},
	{Name="Void Whale", Rarity="Legendary", Income=340, Value=25000, Shape="Ball", Color=Color3.fromRGB(80,65,155)},
	{Name="Inferno Phoenix", Rarity="Legendary", Income=480, Value=42000, Shape="Ball", Color=Color3.fromRGB(255,95,35)},
	{Name="Galaxy Kitsune", Rarity="Mythic", Income=1200, Value=125000, Shape="Ball", Color=Color3.fromRGB(255,75,170)},
	{Name="Chrono Dragon", Rarity="Mythic", Income=1800, Value=200000, Shape="Ball", Color=Color3.fromRGB(70,235,255)},
	{Name="Abyss Leviathan", Rarity="Mythic", Income=2600, Value=360000, Shape="Ball", Color=Color3.fromRGB(45,65,180)},
	{Name="???", Rarity="Secret", Income=10000, Value=2500000, Shape="Ball", Color=Color3.fromRGB(30,255,245)},
	{Name="Null Sovereign", Rarity="Secret", Income=18000, Value=5000000, Shape="Block", Color=Color3.fromRGB(15,15,30)},
}

Config.Coins = {
	Starter = {Name="Starter Coin", Price=0, Luck=1, Rarity="Common", Color=Color3.fromRGB(190,190,190), Power=1},
	Copper = {Name="Copper Coin", Price=750, Luck=1.25, Rarity="Uncommon", Color=Color3.fromRGB(190,110,65), Power=1.05},
	Silver = {Name="Silver Coin", Price=4500, Luck=1.8, Rarity="Rare", Color=Color3.fromRGB(190,215,235), Power=1.1},
	Gold = {Name="Golden Coin", Price=25000, Luck=2.8, Rarity="Epic", Color=Color3.fromRGB(255,195,40), Power=1.2},
	Crystal = {Name="Crystal Coin", Price=150000, Luck=4.5, Rarity="Legendary", Color=Color3.fromRGB(70,235,255), Power=1.35},
	Phantom = {Name="Phantom Coin", Price=1250000, Luck=8, Rarity="Mythic", Color=Color3.fromRGB(170,90,255), Power=1.6},
	Celestial = {Name="Celestial Coin", Price=10000000, Luck=12, Rarity="Mythic", Color=Color3.fromRGB(255,245,150), Power=1.9},
	Singularity = {Name="Singularity Coin", Price=75000000, Luck=20, Rarity="Secret", Color=Color3.fromRGB(25,25,40), Power=2.4},
}

Config.Machines = {
	Basic = {Name="Treadmill", Price=300, PowerPerTrain=2, MaxLevel=25, Color=Color3.fromRGB(70,170,255)},
	Pro = {Name="Power Press", Price=5000, PowerPerTrain=8, MaxLevel=120, Color=Color3.fromRGB(255,145,55)},
	Quantum = {Name="Quantum Reactor", Price=85000, PowerPerTrain=80, MaxLevel=300, Color=Color3.fromRGB(190,80,255)},
	Astral = {Name="Astral Forge", Price=4000000, PowerPerTrain=160, MaxLevel=800, Color=Color3.fromRGB(80,235,220)},
}

Config.DailyQuests = {
	{Id="Throws", Name="Coin Collector", Description="Wirf 10 Münzen", Goal=10, RewardCash=2500, RewardPower=5},
	{Id="Collect", Name="Pet Hunter", Description="Sammle 3 Pets", Goal=3, RewardCash=5000, RewardPower=10},
	{Id="Train", Name="Training Routine", Description="Trainiere 5-mal", Goal=5, RewardCash=4000, RewardPower=15},
	{Id="Earned", Name="Money Maker", Description="Verdiene 10.000 Coins", Goal=10000, RewardCash=7500, RewardPower=20},
}

Config.Achievements = {
	{Id="FirstThrow", Name="First Flight", Description="Wirf deine erste Münze", Metric="Throws", Goal=1, RewardCash=1000, RewardPower=5},
	{Id="Throw100", Name="Coin Addict", Description="Wirf 100 Münzen", Metric="Throws", Goal=100, RewardCash=10000, RewardPower=25},
	{Id="PetCollector", Name="Pet Collector", Description="Besitze 25 Pets", Metric="Pets", Goal=25, RewardCash=25000, RewardPower=50},
	{Id="LongThrow", Name="Long Distance", Description="Erreiche 1.000 Studs Wurfweite", Metric="Distance", Goal=1000, RewardCash=10000, RewardPower=50},
	{Id="FirstRebirth", Name="A New Beginning", Description="Führe deinen ersten Rebirth aus", Metric="Rebirths", Goal=1, RewardCash=25000, RewardPower=100},
}

Config.Worlds = {
	{Id="Meadow", Name="Coin Meadow", RequiredPower=0, Multiplier=1},
	{Id="Desert", Name="Sunken Dunes", RequiredPower=250, Multiplier=1.5},
	{Id="Frost", Name="Frostfall", RequiredPower=1200, Multiplier=2.5},
	{Id="Neon", Name="Neon District", RequiredPower=6000, Multiplier=5},
	{Id="Cosmic", Name="Cosmic Rift", RequiredPower=30000, Multiplier=12},
}

return Config
