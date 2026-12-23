local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PetService = require(script.Parent.PetService)
local PetProgressionService = {}
local DataService, Notify, PushState
local Eggs = {
	Meadow = {Price=250, World="Meadow", Name="Meadow Egg"},
	Desert = {Price=2500, World="Desert", Name="Dune Egg"},
	Frost = {Price=18000, World="Frost", Name="Frost Egg"},
	Neon = {Price=125000, World="Neon", Name="Neon Egg"},
	Cosmic = {Price=900000, World="Cosmic", Name="Cosmic Egg"},
}
local function find(data,id) for i,p in ipairs(data.Pets) do if p.Id==id then return p,i end end end
local function isPlaced(data,id) for _,v in pairs(data.PlacedPets) do if v==id then return true end end return false end
function PetProgressionService.Init(ds,notify,push) DataService,Notify,PushState=ds,notify,push end
function PetProgressionService.Hatch(player, eggId)
	local data=DataService.Get(player); local egg=Eggs[eggId]
	if not data or not egg or data.CurrentWorld~=egg.World or not data.UnlockedWorlds[egg.World] then return end
	if data.Cash<egg.Price then Notify:FireClient(player,"error","Nicht genug Coins für dieses Ei."); return end
	data.Cash-=egg.Price
	local pet=PetService.Roll(1)
	pet.Level=1; pet.Evolution=0
	table.insert(data.Pets,pet)
	Notify:FireClient(player,"roll",{Pet=pet,Distance=0,Coin=egg.Name})
	PushState(player)
end
function PetProgressionService.Upgrade(player,petId)
	local data=DataService.Get(player); local pet=data and find(data,petId)
	if not pet or isPlaced(data,petId) then Notify:FireClient(player,"error","Nimm das Pet zuerst vom Plot."); return end
	pet.Level=math.clamp(tonumber(pet.Level) or 1,1,50)
	local price=math.floor(500*(pet.Level^1.65))
	if pet.Level>=50 or data.Cash<price then Notify:FireClient(player,"error","Max-Level oder zu wenig Coins."); return end
	data.Cash-=price; pet.Level+=1; pet.Income=math.floor(pet.Income*1.22)
	Notify:FireClient(player,"success",pet.Name.." ist jetzt Level "..pet.Level.."!")
	PushState(player)
end
function PetProgressionService.Evolve(player,petId)
	local data=DataService.Get(player); local pet,index\n\tif data then pet,index=find(data,petId) end
	if not pet or isPlaced(data,petId) or (tonumber(pet.Level) or 1)<10 then Notify:FireClient(player,"error","Benötigt Level 10 und muss im Inventar sein."); return end
	local duplicateIndex
	for i,other in ipairs(data.Pets) do if i~=index and other.Name==pet.Name and not isPlaced(data,other.Id) then duplicateIndex=i break end end
	if not duplicateIndex then Notify:FireClient(player,"error","Du benötigst ein zweites identisches, nicht platziertes Pet."); return end
	table.remove(data.Pets,duplicateIndex)
	if duplicateIndex<index then index-=1 end
	pet=data.Pets[index]; pet.Evolution=(tonumber(pet.Evolution) or 0)+1; pet.Level=1
	pet.Income=math.floor(pet.Income*3); pet.Name=pet.Name.." ★"
	Notify:FireClient(player,"success","Evolution abgeschlossen: "..pet.Name)
	PushState(player)
end
return PetProgressionService
