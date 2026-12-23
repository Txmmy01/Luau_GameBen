local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local BossService = {}
local DataService,Notify,PushState
local boss,health,maxHealth,lastHit=nil,nil,nil,{}
local contributors={}
local function spawnBoss()
	if boss then boss:Destroy() end
	local model=Instance.new("Model"); model.Name="WorldBoss_Golem"
	local body=Instance.new("Part"); body.Name="Core"; body.Shape=Enum.PartType.Ball; body.Size=Vector3.new(18,18,18); body.Position=Vector3.new(0,12,-360); body.Anchored=true; body.Material=Enum.Material.Neon; body.Color=Color3.fromRGB(150,75,210); body.Parent=model
	local eye=Instance.new("Part"); eye.Name="Eye"; eye.Size=Vector3.new(5,2,1); eye.Position=body.Position+Vector3.new(0,2,-8); eye.Anchored=true; eye.Material=Enum.Material.Neon; eye.Color=Color3.fromRGB(255,70,90); eye.Parent=model
	model.PrimaryPart=body
	local gui=Instance.new("BillboardGui"); gui.Size=UDim2.fromOffset(260,65); gui.StudsOffset=Vector3.new(0,14,0); gui.AlwaysOnTop=true; gui.Parent=body
	local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.TextScaled=true; text.Font=Enum.Font.GothamBlack; text.TextColor3=Color3.new(1,1,1); text.Text="WORLD BOSS • "..health.."/"..maxHealth; text.Parent=gui
	model.Parent=Workspace; boss=model
end
function BossService.Init(ds,notify,push)
	DataService,Notify,PushState=ds,notify,push
	maxHealth=5000; health=maxHealth; spawnBoss()
	task.spawn(function() while true do task.wait(2); if health<=0 then task.wait(15); health=maxHealth; spawnBoss() end end end)
end
function BossService.Attack(player)
	local data=DataService.Get(player); local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not data or not root or not boss or not boss.PrimaryPart or (root.Position-boss.PrimaryPart.Position).Magnitude>55 then Notify:FireClient(player,"error","Du musst näher an den Weltboss heran."); return end
	if os.clock()-(lastHit[player] or 0)<1 then return end
	lastHit[player]=os.clock()
	local damage=math.clamp(math.floor(math.sqrt(data.Power)*2),5,250)
	contributors[player]=true
	health=math.max(0,health-damage)
	local label=boss.PrimaryPart:FindFirstChildOfClass("BillboardGui")
	if label then label.TextLabel.Text="WORLD BOSS • "..health.."/"..maxHealth end
	if health==0 then
		for contributor in pairs(contributors) do
			local rewardData=DataService.Get(contributor)
			if rewardData then
				rewardData.Cash+=25000; rewardData.Power+=100
				Notify:FireClient(contributor,"success","Boss besiegt! +25.000 Coins und +100 Power.")
				PushState(contributor)
			end
		end
		contributors={}
		health=maxHealth
		if boss then boss:Destroy(); boss=nil end
		task.delay(15,function() if not boss then spawnBoss() end end)
	else Notify:FireClient(player,"bossDamage","Boss -" .. damage .. " HP ("..health.." übrig)") end
	PushState(player)
end
return BossService
