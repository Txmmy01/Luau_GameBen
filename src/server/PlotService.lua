local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PlotService = {}
local plots = {}
local petModels = {}

local function makePart(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Color, p.Material, p.TopSurface, p.BottomSurface = color, material or Enum.Material.SmoothPlastic, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function petModel(pet, parent)
	local model = Instance.new("Model"); model.Name = pet.Name; model.Parent = parent
	local storedColor = pet.Color
	local color = typeof(storedColor) == "Color3" and storedColor
		or (type(storedColor) == "table" and Color3.new(storedColor.R or 1, storedColor.G or 1, storedColor.B or 1))
		or Color3.new(1,1,1)
	local body = makePart(model, "Body", Vector3.new(3,3,3), CFrame.new(), color, Enum.Material.Neon)
	body.Shape = pet.Shape == "Ball" and Enum.PartType.Ball or Enum.PartType.Block
	local eyeColor = Color3.fromRGB(20,25,35)
	for _, x in ipairs({-0.65,0.65}) do
		local eye = makePart(model, "Eye", Vector3.new(0.35,0.35,0.2), CFrame.new(x,0.35,-1.38), eyeColor)
	end
	model.PrimaryPart = body
	return model
end

function PlotService.Init()
	local folder = Workspace:FindFirstChild("PlayerPlots") or Instance.new("Folder")
	folder.Name, folder.Parent = "PlayerPlots", Workspace
	for i = 1, Config.PlotCount do
		local x = ((i - 1) % 4) * Config.PlotSpacing - 225
		local z = math.floor((i - 1) / 4) * Config.PlotSpacing + 90
		local model = Instance.new("Model"); model.Name = "Plot_" .. i; model.Parent = folder
		makePart(model, "Base", Vector3.new(110,2,100), CFrame.new(x,0,z), Color3.fromRGB(55,85,115), Enum.Material.Slate)
		local sign = makePart(model, "Sign", Vector3.new(14,8,1), CFrame.new(x,6,z-48), Color3.fromRGB(25,35,55))
		local gui = Instance.new("BillboardGui"); gui.Size = UDim2.fromOffset(220,55); gui.StudsOffset = Vector3.new(0,6,0); gui.AlwaysOnTop = true; gui.Parent = sign
		local label = Instance.new("TextLabel"); label.Name="Owner"; label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Text="Unclaimed Plot"; label.TextColor3=Color3.new(1,1,1); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Parent=gui
		local slots = {}
		for slot = 1, Config.PlotSlots do
			local col, row = (slot-1)%4, math.floor((slot-1)/4)
			local pad = makePart(model, "PetSlot_"..slot, Vector3.new(17,1,17), CFrame.new(x-38+col*25,1.5,z-28+row*27), Color3.fromRGB(80,110,145))
			pad:SetAttribute("Slot", slot)
			slots[slot] = pad
		end
		local returnPad = makePart(model, "ReturnPad", Vector3.new(18,1,18), CFrame.new(x+42,1.5,z+34), Color3.fromRGB(65,220,140), Enum.Material.Neon)
		returnPad.Name = "ReturnPad"
		plots[i] = {Model=model, Owner=nil, X=x, Z=z, Slots=slots, Label=label}
	end
end

function PlotService.Assign(player, data)
	for _, plot in ipairs(plots) do
		if not plot.Owner then
			plot.Owner = player
			plot.Label.Text = player.DisplayName .. "'s Plot"
			player:SetAttribute("PlotIndex", table.find(plots, plot))
			PlotService.Restore(player, data)
			return plot
		end
	end
	return nil
end

function PlotService.Get(player)
	for _, plot in ipairs(plots) do if plot.Owner == player then return plot end end
	return nil
end

function PlotService.Restore(player, data)
	local plot = PlotService.Get(player); if not plot then return end
	for slot, petId in pairs(data.PlacedPets) do
		local pet
		for _, owned in ipairs(data.Pets) do if owned.Id == petId then pet = owned break end end
		if pet and plot.Slots[tonumber(slot)] then PlotService.ShowPet(player, pet, tonumber(slot)) end
	end
end

function PlotService.ShowPet(player, pet, slot)
	local plot = PlotService.Get(player); if not plot or not plot.Slots[slot] then return false end
	local key = player.UserId .. "_" .. slot
	if petModels[key] then petModels[key]:Destroy() end
	local model = petModel(pet, plot.Model)
	model:PivotTo(plot.Slots[slot].CFrame * CFrame.new(0,3,0))
	petModels[key] = model
	return true
end

function PlotService.RemovePet(player, slot)
	local key = player.UserId .. "_" .. slot
	if petModels[key] then petModels[key]:Destroy(); petModels[key] = nil end
end

function PlotService.Release(player)
	local plot = PlotService.Get(player)
	if plot then
		for slot = 1, Config.PlotSlots do PlotService.RemovePet(player, slot) end
		plot.Owner, plot.Label.Text = nil, "Unclaimed Plot"
	end
end

function PlotService.GetReturnPosition(player)
	local plot = PlotService.Get(player)
	if not plot then return nil end
	return Vector3.new(plot.X + 42, 4, plot.Z + 34)
end

return PlotService
