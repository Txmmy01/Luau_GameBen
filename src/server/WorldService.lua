local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local WorldService = {}
local root

local function part(parent, name, size, position, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position = name, size, position
	p.Anchored, p.TopSurface, p.BottomSurface = true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Color, p.Material, p.Parent = color, material or Enum.Material.SmoothPlastic, parent
	return p
end

function WorldService.Init()
	root = Workspace:FindFirstChild("CoinboundWorld") or Instance.new("Folder")
	root.Name, root.Parent = "CoinboundWorld", Workspace
	part(root, "MainGround", Vector3.new(1800, 2, 1800), Vector3.new(0, -2, 0), Color3.fromRGB(75, 145, 90), Enum.Material.Grass)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name, spawn.Size, spawn.Position = "CoinboundSpawn", Vector3.new(18, 1, 18), Vector3.new(0, 1, 0)
	spawn.Anchored, spawn.Neutral, spawn.Parent = true, true, root
	local stations = Workspace:FindFirstChild("TrainingStations") or Instance.new("Folder")
	stations.Name, stations.Parent = "TrainingStations", Workspace
	local stationIndex = 0
	for machineId, machine in pairs(Config.Machines) do
		stationIndex += 1
		local x = (stationIndex - 2) * 24
		part(stations, machineId .. "_Base", Vector3.new(14, 2, 14), Vector3.new(x, 1, 32), Color3.fromRGB(35, 45, 65), Enum.Material.Metal)
		local core = part(stations, machineId .. "_Core", Vector3.new(6, 8, 6), Vector3.new(x, 6, 32), machine.Color, Enum.Material.Neon)
		core:SetAttribute("MachineId", machineId)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText, prompt.ObjectText = "Train", machine.Name
		prompt.HoldDuration, prompt.MaxActivationDistance = 0.5, 12
		prompt.Parent = core
	end
	for index, world in ipairs(Config.Worlds) do
		local x = (index - 1) * 190 - 380
		local zone = Instance.new("Model")
		zone.Name, zone.Parent = world.Id, root
		part(zone, "Platform", Vector3.new(140, 3, 140), Vector3.new(x, 0, -300), ({Color3.fromRGB(80,160,100), Color3.fromRGB(220,175,90), Color3.fromRGB(155,220,255), Color3.fromRGB(100,70,180), Color3.fromRGB(35,35,75)})[index], Enum.Material.Slate)
		local portal = part(zone, "Portal", Vector3.new(12, 1, 12), Vector3.new(x, 2, -300), Color3.fromRGB(90, 220, 255), Enum.Material.Neon)
		portal:SetAttribute("WorldId", world.Id)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText, prompt.ObjectText = "Enter World", world.Name
		prompt.HoldDuration, prompt.MaxActivationDistance = 1, 14
		prompt.Parent = portal
		local sign = part(zone, "WorldSign", Vector3.new(18, 12, 1), Vector3.new(x, 9, -230), Color3.fromRGB(30,35,50))
		local gui = Instance.new("BillboardGui"); gui.Size = UDim2.fromOffset(260, 70); gui.StudsOffset = Vector3.new(0, 9, 0); gui.AlwaysOnTop = true; gui.Parent = sign
		local label = Instance.new("TextLabel"); label.Size = UDim2.fromScale(1,1); label.BackgroundTransparency = 1; label.Text = world.Name .. "\n" .. world.RequiredPower .. " Power"; label.TextColor3 = Color3.new(1,1,1); label.TextScaled = true; label.Font = Enum.Font.GothamBold; label.Parent = gui
	end
end

return WorldService
