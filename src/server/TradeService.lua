local Players = game:GetService("Players")
local TradeService = {}
local DataService, Notify, PushState
local sessions, active, cooldown = {}, {}, {}
local nextId = 0

local function message(player, kind, text) if player and player.Parent then Notify:FireClient(player, kind, text) end end
local function unplaced(data, petId)
	for _, id in pairs(data.PlacedPets) do if id == petId then return false end end
	return true
end
local function findPet(data, id)
	for i, pet in ipairs(data.Pets) do if pet.Id == id then return pet, i end end
end
local function snapshot(session, player)
	local other = session.A == player and session.B or session.A
	local data = DataService.Get(other)
	local ids = session.Offers[player]
	local names, theirNames = {}, {}
	for _, id in ipairs(ids) do local p = findPet(DataService.Get(player), id); if p then table.insert(names, p.Name) end end
	for _, id in ipairs(session.Offers[other]) do local p = findPet(DataService.Get(other), id); if p then table.insert(theirNames, p.Name) end end
	message(player, "trade", {Id=session.Id, Other=other.Name, Offered=names, TheirOffer=theirNames, Accepted=session.Accepted[player], TheirAccepted=session.Accepted[other]})
end
local function close(session, reason)
	if not session then return end
	sessions[session.Id] = nil
	active[session.A], active[session.B] = nil, nil
	message(session.A, "success", reason or "Trade beendet.")
	message(session.B, "success", reason or "Trade beendet.")
end
local function validOffer(player, ids)
	if type(ids) ~= "table" or #ids > 12 then return false end
	local data, seen = DataService.Get(player), {}
	if not data then return false end
	for _, id in ipairs(ids) do
		if type(id) ~= "string" or #id > 80 or seen[id] then return false end
		seen[id] = true
		if not findPet(data, id) or not unplaced(data, id) then return false end
	end
	return true
end
local function complete(session)
	local a, b = session.A, session.B
	local da, db = DataService.Get(a), DataService.Get(b)
	if not a.Parent or not b.Parent or not da or not db then close(session, "Trade abgebrochen."); return end
	if not validOffer(a, session.Offers[a]) or not validOffer(b, session.Offers[b]) then close(session, "Trade ungültig – Pets haben sich verändert."); return end
	local giveA, giveB = {}, {}
	for _, id in ipairs(session.Offers[a]) do local p = findPet(da,id); table.insert(giveA,p) end
	for _, id in ipairs(session.Offers[b]) do local p = findPet(db,id); table.insert(giveB,p) end
	for _, p in ipairs(giveA) do findPet(da,p.Id); for i=#da.Pets,1,-1 do if da.Pets[i].Id==p.Id then table.remove(da.Pets,i); break end end end
	for _, p in ipairs(giveB) do for i=#db.Pets,1,-1 do if db.Pets[i].Id==p.Id then table.remove(db.Pets,i); break end end end
	for _, p in ipairs(giveA) do table.insert(db.Pets,p) end
	for _, p in ipairs(giveB) do table.insert(da.Pets,p) end
	close(session, "Trade erfolgreich abgeschlossen!")
	PushState(a); PushState(b)
end

function TradeService.Init(dataService, notify, pushState)
	DataService, Notify, PushState = dataService, notify, pushState
end
function TradeService.Request(player, targetUserId)
	local target = Players:GetPlayerByUserId(tonumber(targetUserId) or -1)
	if not target or target == player or active[player] or active[target] then message(player,"error","Spieler ist nicht verfügbar."); return end
	if os.clock()-(cooldown[player] or 0)<5 then return end
	cooldown[player]=os.clock()
	nextId += 1
	local session={Id=nextId,A=player,B=target,Offers={[player]={},[target]={}},Accepted={[player]=false,[target]=false}}
	sessions[session.Id]=session; active[player]=session; active[target]=session
	message(target,"tradeRequest",{From=player.Name,Id=session.Id})
	message(player,"trade",{Id=session.Id,Other=target.Name,Offered={},TheirOffer={},Accepted=false,TheirAccepted=false})
	message(player,"success","Handelsanfrage gesendet.")
	task.delay(60,function() if sessions[session.Id] then close(session,"Handelsanfrage abgelaufen.") end end)
end
function TradeService.Respond(player, payload)
	if type(payload)~="table" then return end
	local session=sessions[tonumber(payload.Id)]
	if not session or (session.A~=player and session.B~=player) then return end
	if payload.AcceptRequest==true then
		session.Accepted[player]=false
		snapshot(session,session.A)
		snapshot(session,session.B)
	elseif payload.Decline==true then close(session,"Handel abgelehnt.")
	elseif payload.Cancel==true then close(session,"Handel abgebrochen.")
	elseif payload.Offer~=nil then
		if not validOffer(player,payload.Offer) then message(player,"error","Angebot enthält ungültige oder platzierte Pets."); return end
		session.Offers[player]=table.clone(payload.Offer)
		session.Accepted[session.A]=false; session.Accepted[session.B]=false
		snapshot(session,session.A); snapshot(session,session.B)
	elseif payload.Accept==true then
		session.Accepted[player]=true
		snapshot(session,player)
		if session.Accepted[session.A] and session.Accepted[session.B] then complete(session) end
	end
end
function TradeService.Remove(player)
	local session=active[player]
	if session then close(session,"Trade abgebrochen – Spieler hat verlassen.") end
	active[player]=nil; cooldown[player]=nil
end
return TradeService
