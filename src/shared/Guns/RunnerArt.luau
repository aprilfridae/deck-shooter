-- Client-only surface treatments. Anchors use the original local mesh axes.
local Art = {}
local rgb, v, cf, rot = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material
local black, silver, white = rgb(24,26,32), rgb(170,179,188), rgb(245,240,225)
local lime, blue, red, orange = rgb(216,255,12), rgb(26,55,232), rgb(235,51,27), rgb(255,97,10)
local schemes = {
	Acid = {shell=lime, secondary=black, frame=black, trim=silver, inset=rgb(115,141,20)},
	Ultramarine = {shell=blue, secondary=white, frame=white, trim=orange, inset=rgb(18,32,121)},
	Vermilion = {shell=red, secondary=black, frame=red, trim=white, inset=rgb(132,24,17)},
}

local function forearm(part, id, scheme, attach)
	local side = if part.Name:find("Left") then -1 else 1
	local function piece(frame, size, color, material, shape, transparency)
		attach(part,frame,size,color,material or M.SmoothPlastic,shape or "Block",transparency or 0)
	end
	local turn = rot(0,0,math.pi/2)
	for _,y in {-.39,.36} do
		piece(cf(0,y,0)*turn,v(.085,.67,.58),if id=="Vermilion" then black else silver,M.Metal,"Cylinder")
	end
	if id == "Acid" then
		piece(cf(side*.257,0,0),v(.064,.69,.415),lime)
		piece(cf(0,0,.308),v(.34,.69,.055),lime)
		piece(cf(side*.191,0,.24)*rot(0,-side*.69,0),v(.065,.69,.234),lime)
	else
		for _,z in {-.11,.105} do
			piece(cf(side*.125,0,z)*turn,v(.76,.10,.10),silver,M.Metal,"Cylinder")
			piece(cf(side*.125,.095,z)*turn,v(.22,.115,.115),scheme.inset,M.Metal,"Cylinder")
		end
		piece(cf(0,0,.188)*turn,v(.755,.092,.092),silver,M.Metal,"Cylinder")
		if id=="Vermilion" then
			for j=0,3 do
				piece(cf(0,.405+j*.038,0)*turn,v(.034,.66,.57),black,M.Rubber,"Cylinder")
			end
		end
	end
end

-- Shallow cosmetic panels follow the long axis of the rigid housing, independently of animation.
local function panels(part, id, scheme, attach)
	local x,y,z = part.Size.X,part.Size.Y,part.Size.Z
	local function add(frame,size,color,mat,shape,alpha)
		attach(part,frame,size,color,mat or M.SmoothPlastic,shape or "Block",alpha or 0)
	end
	local middle = if part.Name=="Static_Gunmetal" then .125 else 0
	for _,sign in {-1,1} do
		local origin = cf(sign*x*.49,y*.145,z*middle)
		add(origin,v(x*.12,y*.34,z*.29),scheme.inset)
		add(origin*cf(sign*x*.055,0,0),v(x*.075,y*.28,z*.268),scheme.shell,M.SmoothPlastic,"Block",.28)
		add(origin*cf(0,y*.19,0),v(x*.18,y*.063,z*.31),if id=="Vermilion" then white else scheme.shell)
		if id=="Ultramarine" then
			local last
			for i=0,8 do
				local pos=v(sign*x*(.54+.28*math.sin(math.pi*i/8)),y*(.045-.20*math.sin(math.pi*i/8)),z*(i/8-.5)*.195)
				if last then
					local frame=origin*CFrame.lookAt((last+pos)*.5,pos)*rot(0,math.pi/2,0)
					add(frame,v((pos-last).Magnitude+.012,x*.19,x*.19),orange,M.SmoothPlastic,"Cylinder")
				end
				if i==0 or i==8 then
					add(origin*cf(pos),v(x*.34,x*.31,x*.31),silver,M.Metal,"Cylinder")
				end
				last=pos
			end
		end
	end
end

local function tint(part,color,mat)
	part.MaterialVariant = ""
	part.Material = mat or M.SmoothPlastic
	part.Color = color
end

function Art.apply(model,kind,id,attach)
	local s=schemes[id]
	if not s then return end
	local panel
	for _,p in model:GetDescendants() do
		if not p:IsA("BasePart") or p.Transparency>=1 then continue end
		local n=p.Name:lower()
		if n:find("lens") or n:find("glass") or n:find("sight") or n:find("cellcore") or n:find("decal") then continue end
		if kind=="Equipment" then
			if n=="static_gunmetal" or n=="frame_mesh" or n=="frame_low" or n=="topcase_low" then
				panel=p
				tint(p,s.frame)
			elseif n:find("accent") or n:find("copper") or n:find("topred") then
				tint(p,s.trim)
			elseif n:find("polymer") or n:find("front_low") or n:find("stock") or n:find("slide_gunmetal") or n:find("base_low") then
				tint(p,if id=="Vermilion" then white else s.shell)
			elseif n:find("rubber") or n:find("grip") or n:find("dark") or n:find("handle") then
				tint(p,black,M.Rubber)
			elseif n:find("steel") or n:find("bolt") then
				tint(p,if id=="Ultramarine" then blue else black,M.Metal)
			end
		elseif p:IsA("MeshPart") then
			if n:find("lowerarm_steel") then
				tint(p,if id=="Acid" then black else s.shell)
				if id~="Acid" then p.Transparency=.39 end
				if kind=="Arms" then forearm(p,id,s,attach) end
			elseif n:find("eye") then
				tint(p,s.shell)
			elseif n:find("visor") then
				tint(p,black)
			elseif n:find("joint") or n:find("hand") or n:find("seg") or n:find("finger") then
				tint(p,black,M.Rubber)
			elseif n:find("metallight") then
				tint(p,if id=="Ultramarine" then white else silver,M.Metal)
			elseif n:find("armor") or n:find("metal") or n:find("steel") then
				local leg=n:find("leg") or n:find("lowertorso")
				local color=if n:find("foot") and id=="Vermilion" then white
					elseif leg and id~="Ultramarine" then black
					elseif n:find("dark") then s.secondary else s.shell
				tint(p,color)
			end
		end
	end
	if panel then panels(panel,id,s,attach) end
end

return Art
