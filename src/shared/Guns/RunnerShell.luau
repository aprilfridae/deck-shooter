-- Cosmetic layers for the Split Deck rig. Its R15 parts are invisible pivots.
-- Coordinates below are local to those pivots, with the visor facing -Z.
local RunnerShell = {}

local v, at, rot = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local metal, fabric, smooth = Enum.Material.Metal, Enum.Material.Fabric, Enum.Material.SmoothPlastic
local black, carbon, alloy = rgb(12, 12, 17), rgb(44, 43, 51), rgb(181, 178, 177)
local lime, blue, red = rgb(218, 246, 0), rgb(19, 46, 212), rgb(227, 45, 24)
local ivory, orange = rgb(241, 234, 225), rgb(255, 106, 4)

local function acid(add, head, chest)
	-- Swept canopy and wraparound face shield.
	add(head, at(0,.26,-.02)*rot(-.18,0,0), v(1.28,.49,1.48), lime, smooth, "Ball")
	add(head, at(0,.3,.34)*rot(-.06,0,0), v(.95,.21,.71), lime, smooth, "Wedge")
	add(head, at(0,.045,-.46)*rot(-.2,0,0), v(1.03,.39,.27), black)
	add(head, at(0,.14,-.586)*rot(-.2,0,0), v(.86,.042,.024), carbon, metal)
	for _,s in {-1,1} do
		add(head, at(.5*s,.04,-.28)*rot(0,-s*.42,0), v(.16,.35,.49), black)
		add(head, at(.535*s,.02,.04)*rot(-.27,0,0), v(.13,.34,.62), lime)
		add(head, at(.606*s,.04,.1), v(.04,.13,.13), carbon, metal, "Cylinder")
		add(chest, at(.39*s,.05,-.65)*rot(.18,-s*.23,s*.29), v(.93,.63,.29), lime)
		add(chest, at(.32*s,.06,.63)*rot(0,s*.16,s*.49), v(.18,.81,.13), carbon, metal)
		add(chest, at(.49*s,.28,.53)*rot(0,s*.26,s*.28), v(.82,.39,.24), lime)
	end
	add(chest, at(0,-.12,-.78)*rot(.35,0,0), v(.54,.54,.18), lime, smooth, "Wedge")

	-- A single tall fin on the wearer's left shoulder.
	add(chest, at(-1.07,.46,0)*rot(0,0,.25), v(.59,.67,.88), lime)
	add(chest, at(-1.17,.92,0)*rot(0,0,.26)*rot(0,-math.pi/2,0), v(.84,.59,.54), lime, smooth, "Wedge")
	add(chest, at(-1.34,.17,0)*rot(0,0,-.22), v(.16,.96,.77), lime)
	add(chest, at(-1.42,.28,0), v(.12,.49,.49), black, metal, "Cylinder")
	add(chest, at(-1.49,.28,0), v(.06,.29,.29), carbon, metal, "Cylinder")
end

local function ultramarine(add, head, chest)
	add(head, at(0,.14,-.04), v(1.13,.62,.99), ivory)
	add(head, at(0,.14,-.53), v(1.08,.51,.2), black)
	add(head, at(0,.14,-.61), v(.98,.414,.18), blue, metal)
	add(head, at(0,.19,-.71), v(.81,.05,.023), rgb(80,127,255), smooth)
	add(head, at(0,.46,.02), v(.73,.05,.66), carbon)
	for _,s in {-1,1} do
		add(head, at(.59*s,.13,-.22), v(.26,.66,.66), ivory, smooth, "Cylinder")
		add(head, at(.73*s,.13,-.22), v(.04,.24,.24), carbon, metal, "Cylinder")
		add(chest, at(.59*s,.58,-.07)*rot(-.2,0,-.2*s), v(.32,.54,1.3), ivory, fabric)
	end
	add(chest, at(0,.63,.46)*rot(.27,0,0), v(1.45,.65,.51), ivory, fabric)
	add(chest, at(0,.51,-.69)*rot(-.24,0,-.09), v(1.32,.43,.32), ivory, fabric)
	local ice = rgb(160,179,255)
	add(chest, at(.12,.03,-.81)*rot(.13,0,.23), v(1.96,.57,.19), ice, smooth, "Block", .34)
	add(chest, at(1,.37,-.06)*rot(0,0,-.23), v(.92,.32,1.23), ice, smooth, "Block", .3)
	add(chest, at(.22,.11,.62)*rot(0,0,.23), v(1.86,.49,.22), ice, smooth, "Block", .3)

	-- Keep the entire hose on one pivot so it stays continuous through arm swings.
	local function point(t)
		return v(-1.09+.52*math.cos(t), .38+.55*math.sin(t), -.68+.32*t/math.pi)
	end
	for i=1,10 do
		local a,b = point((i-1)*math.pi/10), point(i*math.pi/10)
		local socket = i==1 or i==10
		local d = if socket then .225 else .148
		add(chest, CFrame.lookAt((a+b)/2,b)*rot(0,math.pi/2,0),
			v((b-a).Magnitude+.034,d,d), if socket then alloy else orange, if socket then metal else smooth, "Cylinder")
	end
	add(chest, at(-1.28,.31,-.07), v(.68,.58,.85), blue, fabric, "Ball")
	add(chest, at(-1.46,.34,-.28), v(.39,.31,.43), blue, fabric)
end

local function vermilion(add, head, chest)
	local seam = rgb(143,23,14)
	add(head, at(0,.16,-.05)*rot(-.12,0,0), v(1.17,.61,1.07), red)
	add(head, at(0,.17,-.6)*rot(-.12,0,0), v(1.15,.3,.122), black)
	add(head, at(0,.17,-.665)*rot(-.12,0,0), v(.95,.087,.024), carbon, metal)
	-- Cropped jacket, raised hood and gathered sleeves.
	add(chest, at(0,.61,.44)*rot(.32,0,0), v(1.96,1.1,1.01), red, fabric, "Ball")
	add(chest, at(0,.22,.73)*rot(.2,0,0), v(1.43,.105,.19), seam, fabric)
	add(chest, at(0,.08,.44), v(2.16,1.24,.84), red, fabric, "Ball")
	for _,s in {-1,1} do
		add(chest, at(.72*s,.64,-.16)*rot(-.35,0,-s*.18), v(.48,.76,1.43), red, fabric)
		add(chest, at(.395*s,.53,-.86)*rot(-.22,-s*.21,s*.23), v(.85,.66,.33), red, fabric)
		add(chest, at(.44*s,.07,-.49)*rot(0,0,-s*.17), v(1.17,1.12,.85), red, fabric, "Ball")
		add(chest, at(.46*s,-.33,-.62)*rot(0,-s*.19,-s*.21), v(.91,.1,.3), seam, fabric)
		add(chest, at(1.14*s,.24,0)*rot(0,0,s*.36), v(1.21,1.38,1.35), red, fabric, "Ball")
		add(chest, at(1.26*s,-.02,-.05)*rot(0,0,s*.26), v(1.12,1.04,1.26), red, fabric, "Ball")
		add(chest, at(1.28*s,-.34,-.05)*rot(0,0,math.pi/2+s*.2), v(.19,.85,.85), seam, fabric, "Cylinder")
		add(chest, at(.69*s,.05,-.89)*rot(.21,0,.14*s), v(.037,.59,.037), ivory, fabric)
		add(chest, at(.73*s,-.24,-.95), v(.065,.092,.065), alloy, metal)
	end
	add(chest, at(0,.52,-1.125)*rot(-.22,0,0), v(.055,.53,.04), black)
	add(chest, at(0,.064,-.941)*rot(-.25,0,0), v(.05,.54,.041), black)
	add(chest, at(0,.24,-1.023), v(.095,.16,.15), alloy, metal)
end

local styles = {Acid=acid, Ultramarine=ultramarine, Vermilion=vermilion}

function RunnerShell.build(character, id, attach)
	local style = styles[id]
	if not style then return end
	local function add(part, cf, size, color, material, shape, transparency)
		if part then
			attach(part, cf, size, color, material or smooth, shape or "Block", transparency or 0)
		end
	end
	style(add, character:FindFirstChild("Head"), character:FindFirstChild("UpperTorso"))
	local cobalt = id == "Ultramarine"
	local volt = id == "Acid"
	local boot = if volt then lime elseif cobalt then blue else ivory
	for _,s in {-1,1} do
		local side = if s < 0 then "Left" else "Right"
		local thigh = character:FindFirstChild(side.."UpperLeg")
		local shin = character:FindFirstChild(side.."LowerLeg")
		local foot = character:FindFirstChild(side.."Foot")
		add(shin, at(.32*s,.54,-.08), v(.14,.36,.36), alloy, metal, "Cylinder")
		add(shin, at(.4*s,.54,-.08), v(.043,.16,.16), carbon, metal, "Cylinder")
		if volt then
			for _,k in {-1,1} do
				add(thigh, at(.25*k,-.18,-.49)*rot(.08,0,-k*.14), v(.085,1.45,.12), carbon, metal)
				add(shin, at(.18*k,-.1,-.43)*rot(.08,0,-k*.22), v(.081,1.01,.12), carbon, metal)
			end
			add(thigh, at(0,-.23,-.56)*rot(0,0,s*.57), v(.7,.095,.09), alloy, metal)
			add(shin, at(0,-.1,-.49)*rot(0,0,-s*.98), v(.075,.5,.08), carbon, metal)
			add(shin, at(0,-.52,-.34), v(.55,.18,.27), alloy, metal)
		elseif cobalt then
			add(thigh, at(0,-.13,0), v(.88,1.67,1.13), blue, fabric, "Ball")
			add(thigh, at(.31*s,-.71,-.26)*rot(0,0,-s*.43), v(.21,.71,.53), ivory)
			add(shin, at(.21*s,.08,-.38)*rot(0,0,-s*.23), v(.2,.99,.26), ivory)
			add(shin, at(0,-.49,-.05)*rot(.17,0,0), v(.79,.46,1.01), ivory)
			if s == 1 then
				add(thigh, at(.47,-.14,0)*rot(0,0,.18), v(.2,1.75,1.16), blue, fabric, "Wedge")
				add(thigh, at(.44,.05,-.14)*rot(0,0,.31), v(.21,1.16,1.06), blue, fabric)
			end
		else
			add(thigh, at(.26*s,-.21,-.34)*rot(math.pi,0,-s*.19), v(.32,1.24,.42), carbon, smooth, "Wedge")
			add(shin, at(0,-.02,-.38)*rot(math.pi,0,0), v(.5,1.13,.34), carbon, smooth, "Wedge")
			add(shin, at(.33*s,-.12,.04)*rot(0,0,math.pi/2), v(1.14,.1,.1), alloy, metal, "Cylinder")
		end
		add(foot, at(0,-.145,-.068), v(.82,.15,1.43), if cobalt then ivory else black)
		add(foot, at(0,.052,-.079), v(.8,.27,1.38), boot)
		add(foot, at(0,.263,-.25), v(.68,.37,.92), boot, smooth, "Wedge")
	end
end

return RunnerShell
