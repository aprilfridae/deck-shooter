-- The Blender colour studies use the existing mesh material boundaries.
local Art = {}
local rgb = Color3.fromRGB
local M = Enum.Material
local black, graphite, silver = rgb(24,26,32), rgb(65,69,77), rgb(147,154,165)
local schemes = {
	Acid = {paint=rgb(209,236,16), ink=rgb(48,59,50), trim=rgb(198,202,187)},
	Ultramarine = {paint=rgb(32,77,219), ink=rgb(26,38,73), trim=rgb(245,117,40)},
	Vermilion = {paint=rgb(235,64,39), ink=rgb(73,34,36), trim=rgb(231,202,178)},
}

local function finish(p, color, material)
	if material == M.Fabric then
		p.Material = M.Metal
		p.MaterialVariant = "SD_RunnerGrain"
	else
		p.Material = material or M.Metal
		p.MaterialVariant = if p.Material == M.Metal then "SD_RunnerPaint" else ""
	end
	p.Color = color
end

local function equipment(p,n,s,id)
	if n:find("accent") or n:find("copper") or n:find("topred") then
		finish(p,s.trim)
	elseif n:find("grip") or n:find("rubber") or n:find("handle") then
		finish(p,black,M.Rubber)
	elseif n:find("polymer") or n:find("front_low") or n:find("stock") or n:find("slide_gunmetal") or n:find("base_low") or n:find("topcase") then
		finish(p,s.paint)
	elseif n:find("dark") then
		finish(p,graphite,M.Fabric)
	elseif n:find("gunmetal") or n:find("frame") or n:find("body") then
		finish(p,if id=="Ultramarine" then rgb(224,222,213) else s.ink)
	elseif n:find("steel") or n:find("bolt") then
		finish(p,silver)
	end
end

local function suit(p,n,s,id,body)
	-- Scale only nonphysical decoration, never a rig pivot or a queryable hitbox.
	if body and not p.CanCollide and not p.CanQuery then
		if n:find("leg_") then
			p.Size *= Vector3.new(.84,1,.86)
		elseif n:find("upperarm_") or n:find("torso_") then
			p.Size *= Vector3.new(.93,1,.91)
		end
	end
	if (n:find("lowerarm_") and not n:find("joint")) or (not body and n:find("upperarm_metallight")) then
		p.Transparency = 1
	elseif n:find("eye") or n:find("foot_steel") or n:find("head_armor%.") then
		finish(p,s.paint)
	elseif n:find("visor") or n:find("joint") or n:find("hand") or n:find("seg") then
		finish(p,black,M.Rubber)
	elseif n:find("armordark") or n:find("upperleg_armor") or n:find("lowertorso_armor") then
		finish(p,graphite,M.Fabric)
	elseif n:find("uppertorso_metallight") then
		finish(p,if id=="Acid" then s.paint else silver)
	elseif n:find("metallight") then
		finish(p,silver)
	elseif n:find("uppertorso_armor") then
		if id=="Acid" then finish(p,graphite,M.Fabric)
		else finish(p,if id=="Vermilion" then s.paint else s.ink) end
	elseif n:find("upperarm_armor") then
		finish(p,if id=="Vermilion" then graphite else s.ink)
	elseif n:find("leg") then
		finish(p,graphite)
	elseif n:find("metal") or n:find("steel") then
		finish(p,s.ink)
	end
end

function Art.apply(model,kind,id)
	local s=schemes[id]
	if not s then return end
	for _,p in model:GetDescendants() do
		if not p:IsA("MeshPart") or p.Transparency>=1 then continue end
		local n=p.Name:lower()
		if n:find("lens") or n:find("glass") or n:find("sight") or n:find("cellcore") or n:find("decal") then continue end
		if kind=="Equipment" then equipment(p,n,s,id) else suit(p,n,s,id,kind=="Body") end
	end
end

return Art
