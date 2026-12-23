-- Procedural, asset-free pet rigs. Each pet is assembled from smooth Roblox Parts
-- so the first playable build does not depend on unpublished mesh or texture IDs.
local PetModels = {}

local profiles = {
	["Mossling"] = {kind="sprout", ears="leaf", tail="leaf", horns=2, spots=3},
	["Pebble Pup"] = {kind="quadruped", ears="dog", tail="curled", muzzle=true, legs=4},
	["Bramble Boar"] = {kind="boar", ears="boar", tail="curled", tusks=2, spikes=4, legs=4},
	["Cloud Chick"] = {kind="bird", beak=true, wings=true, tail="feathers", legs=2},
	["Ember Fox"] = {kind="fox", ears="fox", tail="flame", muzzle=true, legs=4},
	["Moon Moth"] = {kind="moth", antenna=2, wings=true, tail="dust"},
	["Tide Turtle"] = {kind="turtle", shell=true, fins=4},
	["Neon Mantis"] = {kind="mantis", antenna=2, wings=true, scythes=true, legs=4},
	["Frost Lynx"] = {kind="lynx", ears="tuft", tail="fluffy", muzzle=true, spikes=3, legs=4},
	["Prism Stag"] = {kind="stag", antlers=4, tail="tuft", legs=4},
	["Solar Serpent"] = {kind="serpent", horns=2, tail="coil", spikes=5},
	["Storm Golem"] = {kind="golem", horns=2, spikes=6, arms=true},
	["Crown Griffin"] = {kind="griffin", beak=true, wings=true, crown=true, tail="feathers", legs=4},
	["Void Whale"] = {kind="whale", fins=3, tail="fluke"},
	["Inferno Phoenix"] = {kind="phoenix", beak=true, wings=true, tail="feathers", crest=3, legs=2},
	["Galaxy Kitsune"] = {kind="kitsune", ears="fox", tail="flame", tails=3, muzzle=true, horns=2, legs=4},
	["Chrono Dragon"] = {kind="dragon", horns=2, wings=true, tail="spiked", spikes=5, legs=4},
	["Abyss Leviathan"] = {kind="leviathan", fins=5, tail="tentacles", horns=2},
	["???"] = {kind="mystery", horns=3, wings=true, tail="void", spikes=4},
	["Null Sovereign"] = {kind="sovereign", crown=true, wings=true, horns=4, tail="void", spikes=6},
}

local rarityGlow = {
	Common=Color3.fromRGB(205,215,225), Uncommon=Color3.fromRGB(80,255,140),
	Rare=Color3.fromRGB(75,165,255), Epic=Color3.fromRGB(195,95,255),
	Legendary=Color3.fromRGB(255,195,55), Mythic=Color3.fromRGB(255,75,155),
	Secret=Color3.fromRGB(40,255,245),
}

local function makePart(model, name, size, offset, color, material, shape, angles)
	local part = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
	part.Name = name
	part.Size = size
	if shape ~= "Wedge" then part.Shape = shape or Enum.PartType.Ball end
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = name == "Body"
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.CFrame = CFrame.new(offset) * (angles or CFrame.new())
	part.Parent = model
	return part
end

local function build(pet, parent)
	local model = Instance.new("Model")
	model.Name = (pet.Name or "Pet"):gsub("[^%w_%- ]", "") .. "_Rig"
	model.Parent = parent

	local stored = pet.Color
	local bodyColor = typeof(stored) == "Color3" and stored
		or (type(stored) == "table" and Color3.new(stored.R or 1, stored.G or 1, stored.B or 1))
		or Color3.fromRGB(160,190,170)
	local accent = bodyColor:Lerp(Color3.new(1,1,1), 0.28)
	local dark = bodyColor:Lerp(Color3.new(0,0,0), 0.35)
	local modelKey = (pet.Name or ""):gsub(" ★","")
	local profile = profiles[modelKey] or {kind="orb"}
	local glow = rarityGlow[pet.Rarity] or rarityGlow.Common
	local bodySize = profile.kind == "whale" and Vector3.new(3.9,2.7,4.2)
		or profile.kind == "serpent" and Vector3.new(2.5,2.3,3.4)
		or Vector3.new(2.9,2.6,2.8)
	local bodyShape = (profile.kind=="golem" or profile.kind=="sovereign") and Enum.PartType.Block or Enum.PartType.Ball
	local body = makePart(model,"Body",bodySize,Vector3.new(0,1.35,0),bodyColor,Enum.Material.SmoothPlastic,bodyShape)
	model.PrimaryPart = body

	-- Head, cheeks and a readable face looking toward the front (-Z).
	local headSize = profile.kind=="bird" and Vector3.new(1.75,1.65,1.65)
		or profile.kind=="whale" and Vector3.new(2.25,1.8,1.7)
		or Vector3.new(1.9,1.8,1.75)
	makePart(model,"Head",headSize,Vector3.new(0,2.55,-0.9),accent)
	for _, side in ipairs({-1,1}) do
		makePart(model,"Eye",Vector3.new(0.27,0.31,0.16),Vector3.new(side*0.43,2.7,-1.69),Color3.fromRGB(18,23,35),Enum.Material.SmoothPlastic)
		makePart(model,"EyeGlint",Vector3.new(0.08,0.09,0.05),Vector3.new(side*0.43-0.045,2.78,-1.78),Color3.new(1,1,1),Enum.Material.Neon)
	end
	if profile.muzzle or profile.beak then
		local muzzleColor = profile.beak and Color3.fromRGB(255,190,65) or accent
		makePart(model,profile.beak and "Beak" or "Muzzle",Vector3.new(0.85,0.55,0.65),Vector3.new(0,2.27,-1.78),muzzleColor,profile.beak and Enum.Material.SmoothPlastic or Enum.Material.SmoothPlastic)
		if profile.tusks then
			for _,side in ipairs({-1,1}) do makePart(model,"Tusk",Vector3.new(0.22,0.48,0.22),Vector3.new(side*0.53,2.12,-1.72),Color3.fromRGB(245,235,205),Enum.Material.SmoothPlastic,Enum.PartType.Ball,CFrame.Angles(math.rad(25),0,math.rad(side*18))) end
		end
	else
		makePart(model,"Nose",Vector3.new(0.22,0.16,0.12),Vector3.new(0,2.43,-1.82),dark)
	end

	-- Feet / flippers are deliberately chunky and colored separately for silhouette.
	local limbCount = profile.legs or (profile.fins and 0) or 4
	for i=1,limbCount do
		local side = (i%2==0) and 1 or -1
		local front = i<=2
		local z = front and -0.85 or 0.85
		local x = side*0.9
		makePart(model,"Leg_"..i,Vector3.new(0.62,0.9,0.68),Vector3.new(x,0.55,z),dark)
		makePart(model,"Foot_"..i,Vector3.new(0.78,0.25,0.85),Vector3.new(x,0.16,z-0.08),accent)
	end
	if profile.fins then
		for i=1,profile.fins do
			local side=(i%2==0) and 1 or -1
			local z=-1.1+math.floor((i-1)/2)*0.85
			makePart(model,"Fin_"..i,Vector3.new(0.25,0.95,0.85),Vector3.new(side*1.65,1.3,z),accent,Enum.Material.SmoothPlastic,"Wedge",CFrame.Angles(0,0,math.rad(side*22)))
		end
	end

	-- Ears and antennae identify foxes, pups, moths and forest creatures.
	local earShape = profile.ears
	if earShape then
		for _,side in ipairs({-1,1}) do
			local earSize = earShape=="boar" and Vector3.new(0.55,0.7,0.32) or Vector3.new(0.55,1.05,0.4)
			local ear = makePart(model,"Ear",earSize,Vector3.new(side*0.68,3.35,-0.72),accent,Enum.Material.SmoothPlastic,earShape=="leaf" and "Wedge" or Enum.PartType.Ball,CFrame.Angles(0,0,math.rad(side*18)))
			if earShape=="fox" or earShape=="tuft" then makePart(model,"EarInner",Vector3.new(0.22,0.6,0.08),Vector3.new(side*0.68,3.37,-0.94),Color3.fromRGB(255,175,185)) end
		end
	end
	for i=1,(profile.antenna or 0) do
		local side=i==1 and -1 or 1
		makePart(model,"Antenna",Vector3.new(0.13,0.95,0.13),Vector3.new(side*0.42,3.65,-0.8),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.rad(side*25)))
		makePart(model,"AntennaTip",Vector3.new(0.34,0.34,0.34),Vector3.new(side*0.62,4.05,-0.8),glow,Enum.Material.Neon)
	end

	-- Tail silhouettes: curled balls, feathers, coils or multi-tail fox.
	local tailKind=profile.tail
	if tailKind then
		local count=tailKind=="void" and 2 or tailKind=="tentacles" and 4 or tailKind=="feathers" and 3 or tailKind=="coil" and 3 or tailKind=="kitsune" and 3 or 1
		if profile.tails then count=profile.tails end
		for i=1,count do
			local spread=(i-(count+1)/2)*0.42
			local tailColor=(tailKind=="flame" or tailKind=="void") and glow or accent
			local tailSize=tailKind=="feathers" and Vector3.new(0.42,0.95,0.45) or Vector3.new(0.58,0.75,0.72)
			makePart(model,"Tail_"..i,tailSize,Vector3.new(spread,1.55,1.65+math.abs(spread)*0.3),tailColor,(tailKind=="flame" or tailKind=="void") and Enum.Material.Neon or Enum.Material.SmoothPlastic,tailKind=="feathers" and "Wedge" or Enum.PartType.Ball,CFrame.Angles(math.rad(-25),0,math.rad(spread*35)))
			if tailKind=="spiked" or tailKind=="coil" then makePart(model,"TailTip",Vector3.new(0.32,0.45,0.35),Vector3.new(spread,1.85,2.05),glow,Enum.Material.Neon,"Wedge") end
		end
	end

	-- Wings are built as layered feather plates, not flat decals.
	if profile.wings then
		for _,side in ipairs({-1,1}) do
			local wingBase=Vector3.new(side*1.65,2.05,0.25)
			makePart(model,"Wing",Vector3.new(0.45,1.7,1.55),wingBase,accent,Enum.Material.SmoothPlastic,Enum.PartType.Ball,CFrame.Angles(0,0,math.rad(side*24)))
			for feather=1,3 do
				makePart(model,"WingFeather",Vector3.new(0.28,0.85,0.48),Vector3.new(side*(1.72+feather*0.12),1.55-feather*0.22,-0.25+feather*0.48),glow,Enum.Material.SmoothPlastic,"Wedge",CFrame.Angles(0,0,math.rad(side*20)))
			end
		end
	end

	if profile.shell then
		makePart(model,"Shell",Vector3.new(2.6,1.1,2.6),Vector3.new(0,2.35,0.25),dark,Enum.Material.Slate)
		makePart(model,"ShellPlate",Vector3.new(1.8,0.22,1.8),Vector3.new(0,2.9,0.25),accent,Enum.Material.SmoothPlastic)
	end
	if profile.crown then
		makePart(model,"CrownBand",Vector3.new(1.5,0.22,0.75),Vector3.new(0,3.5,-0.85),glow,Enum.Material.Metal,Enum.PartType.Block)
		for _,side in ipairs({-1,0,1}) do makePart(model,"CrownPoint",Vector3.new(0.22,0.65,0.22),Vector3.new(side*0.52,3.88,-0.85),glow,Enum.Material.Neon,"Wedge") end
	end
	if profile.antlers or profile.horns then
		for i=1,(profile.antlers or profile.horns) do
			local side=(i%2==0) and 1 or -1
			local x=side*(0.35+math.floor((i-1)/2)*0.23)
			local y=3.45+math.floor((i-1)/2)*0.18
			makePart(model,profile.antlers and "Antler" or "Horn",Vector3.new(0.22,0.9,0.22),Vector3.new(x,y,-0.72),glow,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.rad(side*22)))
			if profile.antlers then makePart(model,"AntlerBranch",Vector3.new(0.18,0.52,0.18),Vector3.new(x+side*0.2,y+0.28,-0.72),glow,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.rad(-side*40))) end
		end
	end
	if profile.spikes then
		for i=1,profile.spikes do
			local z=-0.95+(i-1)*0.48
			makePart(model,"BackSpine",Vector3.new(0.35,0.62,0.42),Vector3.new(0,2.62,z),glow,Enum.Material.Neon,"Wedge",CFrame.Angles(math.rad(-12),0,0))
		end
	end
	if profile.scythes then
		for _,side in ipairs({-1,1}) do makePart(model,"MantisScythe",Vector3.new(0.35,1.45,0.42),Vector3.new(side*1.45,1.9,-1.15),glow,Enum.Material.Neon,"Wedge",CFrame.Angles(0,0,math.rad(side*28))) end
	end
	if profile.spots then
		for i=1,profile.spots do makePart(model,"Marking",Vector3.new(0.24,0.24,0.12),Vector3.new((i-2)*0.42,1.8, -1.32),accent,Enum.Material.Neon) end
	end
	if profile.crest then
		for i=1,profile.crest do makePart(model,"Crest",Vector3.new(0.3,0.65,0.28),Vector3.new((i-2)*0.38,3.45,-0.78),glow,Enum.Material.Neon,"Wedge") end
	end

	local level=math.max(1,tonumber(pet.Level) or 1)
	local evolution=math.max(0,tonumber(pet.Evolution) or 0)
	local highlight=Instance.new("Highlight")
	highlight.Name="RarityAura"
	highlight.Adornee=model
	highlight.FillColor=glow
	highlight.OutlineColor=glow
	highlight.FillTransparency=0.88
	highlight.OutlineTransparency=0.18
	highlight.DepthMode=Enum.HighlightDepthMode.Occluded
	highlight.Parent=model
	local light=Instance.new("PointLight")
	light.Name="RarityGlow"; light.Color=glow; light.Brightness=0.35+(evolution*0.15); light.Range=7+evolution
	light.Parent=body
	if evolution>0 then
		for i=1,math.min(evolution,3) do
			makePart(model,"EvolutionRing",Vector3.new(3.8+i*0.35,0.12,3.8+i*0.35),Vector3.new(0,0.15+i*0.12,0),glow,Enum.Material.Neon,Enum.PartType.Cylinder)
		end
	end
	local badge=Instance.new("BillboardGui")
	badge.Name="PetBadge"; badge.Size=UDim2.fromOffset(150,34); badge.StudsOffset=Vector3.new(0,4.5,0); badge.AlwaysOnTop=true; badge.Parent=body
	local text=Instance.new("TextLabel")
	text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Text=string.format("%s  •  Lv.%d",pet.Name or "Pet",level)
	text.TextColor3=Color3.new(1,1,1); text.TextStrokeTransparency=0.25; text.TextScaled=true; text.Font=Enum.Font.GothamBold; text.Parent=badge
	return model
end

function PetModels.Build(pet, parent)
	return build(pet, parent)
end

return PetModels
