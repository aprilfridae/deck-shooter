-- Dress only the game templates. World-scale grain stays consistent on a close-up
-- forearm without sharing a small UV island with every finger on both hands.
local ModelFinish = {}
local rgb = Color3.fromRGB
local M = Enum.Material

local suit = {
	armor = { rgb(60, 88, 129), M.Metal },
	armordark = { rgb(35, 49, 72), M.Metal },
	joint = { rgb(28, 32, 39), M.SmoothPlastic },
	steel = { rgb(68, 82, 100), M.Metal },
	metal = { rgb(120, 131, 141), M.Metal },
	metallight = { rgb(147, 153, 155), M.Metal },
}
local equipment = {
	M57 = rgb(73, 82, 94),
	Longscope = rgb(89, 87, 83),
	["Energy Pistol"] = rgb(73, 93, 100),
}
local reserve = {
	B33 = rgb(83, 97, 119),
	SMG = rgb(76, 100, 111),
	Shotgun = rgb(98, 101, 111),
}
local plain = {
	barreldark = "dark", copper = "copper",
	frame = "housing", base = "housing", topcase = "housing", front = "housing",
	handle = "rubber", foregrip = "rubber", frontgrip = "rubber", innergrip = "rubber",
	toprail = "steel", hammer = "steel", hammerstrike = "steel", charginghandle = "steel",
	uppergriptab = "steel", griptab = "steel", topred = "accent", internal = "dark",
	body = "housing", receiver = "housing", gunmetal = "housing",
	steel = "steel", bolt = "steel", slide = "steel",
	darksteel = "dark", barrel = "dark", mag = "dark", magazine = "dark",
	grip = "rubber", rubber = "rubber", griptexture = "rubber",
	stock = "polymer", polymer = "polymer", handguard = "polymer",
	trigger = "accent", accentred = "accent",
}
local finishes = {
	steel = { rgb(169, 183, 198), M.Metal },
	dark = { rgb(59, 68, 83), M.Metal },
	rubber = { rgb(44, 50, 62), M.Rubber },
	polymer = { rgb(39, 44, 53), M.SmoothPlastic },
	accent = { rgb(153, 71, 56), M.Metal },
	copper = { rgb(179, 124, 87), M.Metal },
}

local function finishPart(part, isSuit, base)
	local name = string.lower(part.Name)
	if name:find("decal", 1, true) or name:find("marking", 1, true) then
		-- Keep the original mesh and its connections intact.
		part.Transparency = 1
		return
	end
	if part.Transparency > 0 or part.Material == M.Glass or part.Material == M.Neon then
		return
	end
	for _, word in {"lens", "glass", "neon", "cellcore", "eye", "visor", "sight", "glow"} do
		if name:find(word, 1, true) then return end
	end
	local style
	for word in name:gmatch("%a+") do
		if isSuit then
			style = suit[word] or style
		else
			local role = plain[word]
			if role == "housing" then
				style = { base, M.Metal }
			else
				style = finishes[role] or style
			end
		end
	end
	if not style then return end
	local surface = part:FindFirstChildOfClass("SurfaceAppearance")
	if surface then
		surface:Destroy()
	elseif part.Color.G > 0.85 and part.Color.G > part.Color.R and part.Color.B < 0.25 then
		return
	end
	part.Color, part.Material = style[1], style[2]
	if part.Material == M.Metal then
		part.MaterialVariant = "SD_Satin"
	end
end

function ModelFinish.apply(model: Model, kind: string)
	local isSuit = kind == "Soldier" or kind == "SoldierArms"
	local base = equipment[kind] or reserve[kind]
	if not isSuit and not base then return end
	for _, item in model:GetDescendants() do
		if item:IsA("Decal") or item:IsA("SurfaceGui") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			finishPart(item, isSuit, base)
		end
	end
end

return ModelFinish
