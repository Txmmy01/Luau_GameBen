local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local HeistService = {}
local DataService, PetService, Notify, PushState
local active = {}

function HeistService.Init(dataService, petService, notify, pushState)
	DataService, PetService, Notify, PushState = dataService, petService, notify, pushState
end

function HeistService.Start(player, petId)
	local data = DataService.Get(player)
	if not data or active[player] then return end
	local pet = PetService.Find(data,petId)
	if not pet then Notify:FireClient(player,"error","Pet nicht gefunden"); return end
	for _, id in pairs(data.PlacedPets) do if id == petId then Notify:FireClient(player,"error","Nimm das Pet zuerst vom Plot"); return end end
	local character = player.Character; local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	active[player] = true
	local distance = math.clamp(data.Power*1.8,25,Config.MaxThrowDistance)
	local guard = Instance.new("Model"); guard.Name = "CoinboundPolice"
	local humanoid = Instance.new("Humanoid"); humanoid.WalkSpeed = Config.HeistBaseSpeed + distance/65; humanoid.Parent = guard
	local body = Instance.new("Part"); body.Name="HumanoidRootPart"; body.Size=Vector3.new(2,2,1); body.Position=root.Position+Vector3.new(0,0,14); body.Parent=guard
	local head=Instance.new("Part"); head.Name="Head"; head.Size=Vector3.new(2,1,1); head.Position=body.Position+Vector3.new(0,1.5,0); head.Parent=guard
	local weld=Instance.new("WeldConstraint"); weld.Part0=body; weld.Part1=head; weld.Parent=body
	local mesh=Instance.new("SpecialMesh"); mesh.MeshType=Enum.MeshType.Head; mesh.Parent=head
	guard.PrimaryPart=body; guard.Parent=workspace
	Notify:FireClient(player,"heist","Polizei verfolgt dich! Fliehe "..math.floor(distance).." Studs.")
	local startPos=root.Position
	local escaped=false
	local started=os.clock()
	while os.clock()-started < math.clamp(distance/12,5,28) do
		if not player.Parent or not root.Parent or humanoid.Health <= 0 then break end
		humanoid:MoveTo(root.Position)
		local separation=(body.Position-root.Position).Magnitude
		if separation < 4 then break end
		if (root.Position-startPos).Magnitude >= distance then escaped=true break end
		task.wait(0.25)
	end
	if escaped then
		table.insert(data.Pets,pet)
		table.remove(data.Pets,table.find(data.Pets,pet))
		local clone={}; for k,v in pairs(pet) do clone[k]=v end
		clone.Id=require(ReplicatedStorage.Shared.Util).newId()
		table.insert(data.Pets,clone)
		data.Stats.HeistsEscaped += 1
		Notify:FireClient(player,"success","Flucht gelungen! "..pet.Name.." gestohlen.")
	else
		data.Stats.HeistsCaught += 1
		local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health=0 end
		Notify:FireClient(player,"error","Der Polizist hat dich erwischt!")
	end
	guard:Destroy(); active[player]=nil; PushState(player)
end

function HeistService.Cancel(player)
	active[player]=nil
end

return HeistService
