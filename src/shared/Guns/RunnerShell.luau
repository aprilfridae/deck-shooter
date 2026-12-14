-- Cross sections sampled from the Blender mantle. Local Y runs from wrist to elbow.
local Shell = {}
local v, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local dark, alloy = rgb(28,30,38), rgb(151,158,170)
local styles = {
	Acid = {paint=rgb(209,236,16), trim=rgb(198,202,187)},
	Ultramarine = {paint=rgb(32,77,219), trim=rgb(245,117,40)},
	Vermilion = {paint=rgb(235,64,39), trim=rgb(231,202,178)},
}
local metal, rubber, fabric = Enum.Material.Metal, Enum.Material.Rubber, Enum.Material.Fabric

local function sleeve(p,id,s,attach,close)
	local function ring(y,length,width,color,finish)
		attach(p,at(0,y,0)*turn(0,0,math.pi/2),v(length,width,width),color,finish,"Cylinder",0)
	end
	ring(-.42,.16,.328,dark,rubber)
	ring(-.36,.032,.357,alloy,metal)
	ring(-.018,.68,.352,dark,fabric)
	ring(.317,.035,.396,s.trim,metal)
	ring(.37,.077,.382,dark,rubber)
	ring(.428,.055,.348,dark,rubber)
	ring(.48,.06,.31,dark,rubber)
	local function strip(a,y,length,width,radius,color,finish)
		local frame=turn(0,-a,0)*at(radius,y,0)*turn(0,0,-.038)
		attach(p,frame,v(.018,length,width),color,finish,"Block",0)
	end
	local blue = id=="Ultramarine"
	for j=0,11 do
		local angle = j * math.pi/6
		local face = j%6
		local color = if face==5 then (if blue then rgb(216,215,206) else s.paint)
			elseif face==4 and blue then s.paint else dark
		strip(angle,-.018,.644,.102,.178,color,if face==4 and not blue then fabric else metal)
	end
	if close then
		for _,a in {1.82,3.41} do strip(a,-.018,.627,.014,.191,s.trim,metal) end
		local count = if id=="Acid" then 8 else 5
		for i=1,count do
			strip(4*math.pi/6,.259-i*.032,.011,.084,.19,if id=="Acid" then s.paint else dark,rubber)
		end
		for i=0,2 do ring(.357+i*.024,.011,.39,alloy,metal) end
	end
end

function Shell.build(model,id,attach,close)
	local s=styles[id]
	if not s then return end
	for _,p in model:GetDescendants() do
		if p:IsA("MeshPart") and p.Name:lower():find("lowerarm_steel") then
			sleeve(p,id,s,attach,close)
		end
	end
end

return Shell
