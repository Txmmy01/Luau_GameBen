local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local Config=require(ReplicatedStorage.Shared.Config)
local Remotes=ReplicatedStorage:WaitForChild("Remotes")
local Action,Notify,State,GetState=Remotes:WaitForChild("Action"),Remotes:WaitForChild("Notify"),Remotes:WaitForChild("State"),Remotes:WaitForChild("GetState")
local data
local gui=Instance.new("ScreenGui"); gui.Name="CoinboundUI"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.Parent=player:WaitForChild("PlayerGui")
local function corner(obj,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 12); c.Parent=obj end
local function label(parent,text,size,pos,fontSize,color)
	local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Text=text; l.Size=size; l.Position=pos; l.Font=Enum.Font.GothamBold; l.TextSize=fontSize; l.TextColor3=color or Color3.new(1,1,1); l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent; return l
end
local function button(parent,text,size,pos,color,callback)
	local b=Instance.new("TextButton"); b.Size=size; b.Position=pos; b.BackgroundColor3=color or Color3.fromRGB(55,90,140); b.Text=text; b.TextColor3=Color3.new(1,1,1); b.TextSize=14; b.Font=Enum.Font.GothamBold; b.AutoButtonColor=true; b.Parent=parent; corner(b,10); b.Activated:Connect(callback); return b
end
local function panel(name,size,pos)
	local f=Instance.new("Frame"); f.Name=name; f.Size=size; f.Position=pos; f.BackgroundColor3=Color3.fromRGB(22,28,43); f.BackgroundTransparency=0.06; f.Visible=false; f.Parent=gui; corner(f,16)
	local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(80,110,160); stroke.Transparency=0.35; stroke.Parent=f
	return f
end
local hud=Instance.new("Frame"); hud.Size=UDim2.fromOffset(280,112); hud.Position=UDim2.fromOffset(18,18); hud.BackgroundColor3=Color3.fromRGB(20,27,42); hud.Parent=gui; corner(hud,14)
local cashLabel=label(hud,"Coins: loading",UDim2.new(1,-24,0,30),UDim2.fromOffset(14,10),20,Color3.fromRGB(255,220,100))
local powerLabel=label(hud,"Throw Power: --",UDim2.new(1,-24,0,25),UDim2.fromOffset(14,43),16)
local coinLabel=label(hud,"Coin: --",UDim2.new(1,-24,0,25),UDim2.fromOffset(14,72),15,Color3.fromRGB(120,220,255))
local throw=button(gui,"THROW",UDim2.fromOffset(190,58),UDim2.new(0.5,-95,1,-88),Color3.fromRGB(45,170,115),function() Action:FireServer("Throw") end)
local nav=Instance.new("Frame"); nav.Size=UDim2.fromOffset(150,560); nav.Position=UDim2.new(1,-168,0.5,-145); nav.BackgroundTransparency=1; nav.Parent=gui
local shop=panel("CoinShop",UDim2.fromOffset(430,440),UDim2.new(0.5,-215,0.5,-220))
local training=panel("TrainingShop",UDim2.fromOffset(430,440),UDim2.new(0.5,-215,0.5,-220))
local petsPanel=panel("Pets",UDim2.fromOffset(500,460),UDim2.new(0.5,-250,0.5,-230))
local questPanel=panel("DailyQuests",UDim2.fromOffset(470,440),UDim2.new(0.5,-235,0.5,-220))
local rebirthPanel=panel("Rebirth",UDim2.fromOffset(430,300),UDim2.new(0.5,-215,0.5,-150))
local tradePanel=panel("Trading",UDim2.fromOffset(500,460),UDim2.new(0.5,-250,0.5,-230))
local eggPanel=panel("Eggs",UDim2.fromOffset(440,420),UDim2.new(0.5,-220,0.5,-210))
local premiumPanel=panel("Premium",UDim2.fromOffset(430,300),UDim2.new(0.5,-215,0.5,-150))
local function closeAll() shop.Visible=false; training.Visible=false; petsPanel.Visible=false; questPanel.Visible=false; rebirthPanel.Visible=false; tradePanel.Visible=false; eggPanel.Visible=false; premiumPanel.Visible=false end
button(nav,"COIN SHOP",UDim2.fromOffset(145,42),UDim2.fromOffset(0,0),nil,function() closeAll(); shop.Visible=true end)
button(nav,"TRAINING",UDim2.fromOffset(145,42),UDim2.fromOffset(0,50),nil,function() closeAll(); training.Visible=true end)
button(nav,"PETS / PLOT",UDim2.fromOffset(145,42),UDim2.fromOffset(0,100),nil,function() closeAll(); petsPanel.Visible=true end)
button(nav,"RETURN",UDim2.fromOffset(145,42),UDim2.fromOffset(0,150),Color3.fromRGB(45,145,100),function() Action:FireServer("ReturnToPlot") end)
button(nav,"PET HEIST",UDim2.fromOffset(145,42),UDim2.fromOffset(0,200),Color3.fromRGB(170,65,75),function() Action:FireServer("Heist") end)
button(nav,"DAILY QUESTS",UDim2.fromOffset(145,42),UDim2.fromOffset(0,250),Color3.fromRGB(110,90,175),function() closeAll(); questPanel.Visible=true end)
button(nav,"REBIRTH",UDim2.fromOffset(145,42),UDim2.fromOffset(0,300),Color3.fromRGB(190,125,45),function() closeAll(); rebirthPanel.Visible=true end)
button(nav,"TRADING",UDim2.fromOffset(145,42),UDim2.fromOffset(0,350),Color3.fromRGB(60,135,180),function() closeAll(); tradePanel.Visible=true end)
button(nav,"EGGS",UDim2.fromOffset(145,42),UDim2.fromOffset(0,400),Color3.fromRGB(125,95,175),function() closeAll(); eggPanel.Visible=true end)
button(nav,"WORLD BOSS",UDim2.fromOffset(145,42),UDim2.fromOffset(0,450),Color3.fromRGB(165,65,90),function() Action:FireServer("BossAttack") end)
button(nav,"PREMIUM",UDim2.fromOffset(145,42),UDim2.fromOffset(0,500),Color3.fromRGB(190,145,55),function() closeAll(); premiumPanel.Visible=true end)
local function clearRows(frame)
	for _,child in ipairs(frame:GetChildren()) do if child:GetAttribute("DynamicRow") then child:Destroy() end end
end
local function header(frame,title)
	label(frame,title,UDim2.new(1,-60,0,38),UDim2.fromOffset(18,12),22)
	button(frame,"X",UDim2.fromOffset(34,32),UDim2.new(1,-46,0,10),Color3.fromRGB(130,55,65),function() frame.Visible=false end)
end
header(shop,"Coin Market"); header(training,"Training Machines"); header(petsPanel,"Your Pet Collection")
header(questPanel,"Daily Quests & Achievements"); header(rebirthPanel,"Rebirth & Permanent Boost"); header(tradePanel,"Player Trading"); header(eggPanel,"World Eggs"); header(premiumPanel,"Premium Shop")
local function scroll(frame,y)
	local s=Instance.new("ScrollingFrame"); s.Size=UDim2.new(1,-28,1,-y-14); s.Position=UDim2.fromOffset(14,y); s.BackgroundTransparency=1; s.BorderSizePixel=0; s.ScrollBarThickness=5; s.CanvasSize=UDim2.new(); s.Parent=frame
	local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,8); layout.Parent=s
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() s.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8) end)
	return s
end
local coinList=scroll(shop,58); local machineList=scroll(training,58); local petList=scroll(petsPanel,58)
local questList=scroll(questPanel,58)
local tradeList=scroll(tradePanel,58); local eggList=scroll(eggPanel,58); local premiumList=scroll(premiumPanel,58)
local tradeId=nil; local tradeSelected={}; local tradeStatus=label(tradePanel,"Wähle Spieler oder Pets für ein Angebot.",UDim2.new(1,-30,0,26),UDim2.fromOffset(16,54),12,Color3.fromRGB(180,205,235))
local rebirthInfo=label(rebirthPanel,"",UDim2.new(1,-36,0,120),UDim2.fromOffset(18,65),16,Color3.fromRGB(230,220,190))
local rebirthButton=button(rebirthPanel,"REBIRTH NOW",UDim2.new(1,-36,0,54),UDim2.fromOffset(18,220),Color3.fromRGB(190,125,45),function() Action:FireServer("Rebirth") end)
local function row(parent,title,desc,actionText,color,callback)
	local f=Instance.new("Frame"); f:SetAttribute("DynamicRow",true); f.Size=UDim2.new(1,-8,0,70); f.BackgroundColor3=Color3.fromRGB(36,45,65); f.Parent=parent; corner(f,10)
	label(f,title,UDim2.new(0.62,0,0,27),UDim2.fromOffset(12,7),15)
	label(f,desc,UDim2.new(0.62,0,0,24),UDim2.fromOffset(12,36),12,Color3.fromRGB(175,190,215))
	button(f,actionText,UDim2.fromOffset(112,42),UDim2.new(1,-122,0.5,-21),color,callback)
end
local function refresh()
	if not data then return end
	cashLabel.Text="Coins: "..tostring(math.floor(data.Cash))
	powerLabel.Text="Throw Power: "..tostring(math.floor(data.Power))
	local coin=Config.Coins[data.EquippedCoin]; coinLabel.Text="Coin: "..(coin and coin.Name or "--").." • "..tostring(data.CurrentWorld or "Meadow")
	clearRows(coinList); clearRows(machineList); clearRows(petList); clearRows(questList); clearRows(tradeList); clearRows(eggList); clearRows(premiumList)
	local rebirths=tonumber(data.Rebirths) or 0
	local cashNeed=math.floor(100000 * (2 ^ rebirths))
	local powerNeed=math.floor(500 * (1.8 ^ rebirths))
	rebirthInfo.Text=("Rebirths: %d / 25\nPermanent bonus: x%.2f luck & pet income\nNext requirement: %s Coins + %s Power\nPets and coins stay; cash, power, machines and worlds reset."):format(rebirths,1.5^rebirths,cashNeed,powerNeed)
	rebirthButton.Text=rebirths>=25 and "MAX REBIRTH" or "REBIRTH • "..tostring(cashNeed).." Coins"
	for id,c in pairs(Config.Coins) do
		local owned=data.Coins[id]==true
		row(coinList,c.Name,"Luck x"..c.Luck.." • "..c.Rarity,owned and (data.EquippedCoin==id and "EQUIPPED" or "EQUIP") or ("BUY "..c.Price),c.Color,function()
			Action:FireServer(owned and "EquipCoin" or "BuyCoin",id)
		end)
	end
	for id,m in pairs(Config.Machines) do
		local owned=data.Machines[id]==true; local level=data.MachineLevels[id] or 0
		row(machineList,m.Name,owned and ("Level "..level.." • +"..m.PowerPerTrain.." power") or ("+"..m.PowerPerTrain.." power / train"),owned and "TRAIN" or ("BUY "..m.Price),m.Color,function()
			Action:FireServer(owned and "Train" or "BuyMachine",id)
		end)
	end
	for _,quest in ipairs(Config.DailyQuests) do
		local qdata=data.DailyQuests or {}
		local progress=math.min(quest.Goal,tonumber((qdata.Progress or {})[quest.Id]) or 0)
		local claimed=(qdata.Claimed or {})[quest.Id]==true
		row(questList,quest.Name,quest.Description.." • "..progress.."/"..quest.Goal,claimed and "CLAIMED" or (progress>=quest.Goal and "CLAIM" or "IN PROGRESS"),Color3.fromRGB(115,100,180),function()
			if progress>=quest.Goal and not claimed then Action:FireServer("ClaimQuest",quest.Id) end
		end)
	end
	for _,achievement in ipairs(Config.Achievements) do
		local claimed=(data.AchievementsClaimed or {})[achievement.Id]==true
		local progress=math.min(achievement.Goal,tonumber(achievement.Metric=="Pets" and #data.Pets or achievement.Metric=="Rebirths" and data.Rebirths or (data.Stats or {})[achievement.Metric]) or 0)
		row(questList,"★ "..achievement.Name,achievement.Description.." • "..progress.."/"..achievement.Goal,claimed and "CLAIMED" or (progress>=achievement.Goal and "CLAIM" or "LOCKED"),Color3.fromRGB(180,145,65),function()
			if progress>=achievement.Goal and not claimed then Action:FireServer("ClaimAchievement",achievement.Id) end
		end)
	end
	for _,pet in ipairs(data.Pets) do
		local placed=false; local slot
		for s,id in pairs(data.PlacedPets) do if id==pet.Id then placed=true; slot=s end end
		row(petList,pet.Name,pet.Rarity.." • +"..pet.Income.."/sec • Lv."..tostring(pet.Level or 1).." • Evo "..tostring(pet.Evolution or 0),placed and ("REMOVE #"..slot) or "PLACE",Color3.fromRGB(65,120,175),function()
			if placed then Action:FireServer("RemovePet",slot) else
				for i=1,12 do if not data.PlacedPets[tostring(i)] then Action:FireServer("PlacePet",{PetId=pet.Id,Slot=i}); break end end
			end
		end)

		row(petList,"Train "..pet.Name,"Upgrade income • level "..tostring(pet.Level or 1),"UPGRADE",Color3.fromRGB(80,145,100),function() Action:FireServer("UpgradePet",pet.Id) end)
		row(petList,"Evolve "..pet.Name,"Level 10 + identical duplicate","EVOLVE",Color3.fromRGB(150,95,190),function() Action:FireServer("EvolvePet",pet.Id) end)
	end
	for _,egg in ipairs({"Meadow","Desert","Frost","Neon","Cosmic"}) do
		row(eggList,egg.." Egg","Random pet • "..tostring(Config.Eggs[egg] or 0).." Coins","HATCH",Color3.fromRGB(125,95,175),function() Action:FireServer("HatchEgg",egg) end)
	end
	row(premiumList,"Coin Pack • 50K","Robux Developer Product","BUY",Color3.fromRGB(190,145,55),function() Action:FireServer("PremiumPurchase","CashSmall") end)
	row(premiumList,"Coin Pack • 500K","Robux Developer Product","BUY",Color3.fromRGB(190,145,55),function() Action:FireServer("PremiumPurchase","CashLarge") end)
	for _,other in ipairs(Players:GetPlayers()) do
		if other~=player then row(tradeList,"Trade with "..other.DisplayName,"@"..other.Name,"REQUEST",Color3.fromRGB(60,135,180),function() Action:FireServer("TradeRequest",other.UserId) end) end
	end
	if tradeId then
		for _,pet in ipairs(data.Pets) do
			local placed=false; for _,id in pairs(data.PlacedPets) do if id==pet.Id then placed=true end end
			if not placed then row(tradeList,pet.Name,"Add/remove from offer","TOGGLE",Color3.fromRGB(65,120,175),function() tradeSelected[pet.Id]=not tradeSelected[pet.Id]; tradeStatus.Text="Selected: "..tostring((function() local n=0 for _ in pairs(tradeSelected) do if _ then n+=1 end end return n end)()) end) end
		end
		row(tradeList,"Send offer","Both acceptances reset","SEND",Color3.fromRGB(70,145,110),function() local ids={} for id,yes in pairs(tradeSelected) do if yes then table.insert(ids,id) end end; Action:FireServer("TradeAction",{Id=tradeId,Offer=ids}) end)
		row(tradeList,"Accept trade","Both players must accept","ACCEPT",Color3.fromRGB(70,145,110),function() Action:FireServer("TradeAction",{Id=tradeId,Accept=true}) end)
		row(tradeList,"Cancel trade","End current session","CANCEL",Color3.fromRGB(160,70,80),function() Action:FireServer("TradeAction",{Id=tradeId,Cancel=true}); tradeId=nil; tradeSelected={} end)
	end
end
State.OnClientEvent:Connect(function(newData) data=newData; refresh() end)
Notify.OnClientEvent:Connect(function(kind,payload)
	if kind=="trade" and type(payload)=="table" then
		tradeId=payload.Id; tradeStatus.Text="Trading with "..tostring(payload.Other).." | You: "..table.concat(payload.Offered or {},", ").." | Them: "..table.concat(payload.TheirOffer or {},", ").." | Accepted: "..tostring(payload.Accepted).."/"..tostring(payload.TheirAccepted); closeAll(); tradePanel.Visible=true; refresh(); return
	elseif kind=="tradeRequest" and type(payload)=="table" then
		tradeId=payload.Id; closeAll(); tradePanel.Visible=true
		local prompt=Instance.new("Frame"); prompt.Size=UDim2.fromOffset(360,110); prompt.Position=UDim2.new(0.5,-180,0.5,-55); prompt.BackgroundColor3=Color3.fromRGB(35,45,65); prompt.Parent=gui; corner(prompt,12)
		label(prompt,"Trade request from "..tostring(payload.From),UDim2.new(1,-20,0,35),UDim2.fromOffset(12,8),16)
		button(prompt,"ACCEPT",UDim2.fromOffset(145,38),UDim2.fromOffset(12,58),Color3.fromRGB(55,145,100),function() Action:FireServer("TradeAction",{Id=tradeId,AcceptRequest=true}); prompt:Destroy() end)
		button(prompt,"DECLINE",UDim2.fromOffset(145,38),UDim2.fromOffset(195,58),Color3.fromRGB(155,65,75),function() Action:FireServer("TradeAction",{Id=tradeId,Decline=true}); prompt:Destroy(); tradeId=nil end)
		return
	end
	local message=type(payload)=="table" and (payload.Pet and (payload.Pet.Name.." • "..payload.Pet.Rarity.." • +"..payload.Pet.Income.."/s • "..payload.Distance.." studs") or (payload.Gain and ("+"..payload.Gain.." Throw Power") or tostring(payload))) or tostring(payload)
	local toast=Instance.new("TextLabel"); toast.Size=UDim2.fromOffset(420,54); toast.Position=UDim2.new(0.5,-210,0,140); toast.BackgroundColor3=(kind=="error" and Color3.fromRGB(170,55,65) or kind=="roll" and Color3.fromRGB(100,70,170) or Color3.fromRGB(40,135,100)); toast.Text=message; toast.TextColor3=Color3.new(1,1,1); toast.TextWrapped=true; toast.TextSize=16; toast.Font=Enum.Font.GothamBold; toast.Parent=gui; corner(toast,12)
	TweenService:Create(toast,TweenInfo.new(0.3),{Position=UDim2.new(0.5,-210,0,155)}):Play()
	task.delay(3,function() if toast.Parent then toast:Destroy() end end)
	if kind=="roll" and type(payload)=="table" and payload.Pet then
		local pet=payload.Pet
		local result=Instance.new("Frame"); result.Size=UDim2.fromOffset(360,150); result.Position=UDim2.new(0.5,-180,0.5,-75); result.BackgroundColor3=Config.Rarities[pet.Rarity].Color; result.Parent=gui; corner(result,18)
		label(result,"NEW PET!",UDim2.new(1,-24,0,30),UDim2.fromOffset(14,12),18)
		label(result,pet.Name.."  •  "..pet.Rarity,UDim2.new(1,-24,0,35),UDim2.fromOffset(14,48),21)
		label(result,"+"..pet.Income.." Coins / second",UDim2.new(1,-24,0,28),UDim2.fromOffset(14,91),15)
		task.delay(3,function() if result.Parent then result:Destroy() end end)
	end
end)
player:GetAttributeChangedSignal("ThrowReady"):Connect(function() throw.Text=player:GetAttribute("ThrowReady") and "THROW" or "RETURN TO PLOT" end)
local ok,result=pcall(function() return GetState:InvokeServer() end); if ok then data=result; refresh() end
