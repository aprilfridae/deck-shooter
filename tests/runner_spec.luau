local fs = require("@lune/fs")
local r = require("@lune/roblox")
local luau = require("@lune/luau")
local h = require("./harness")
local env = {Color3=r.Color3, Vector3=r.Vector3, CFrame=r.CFrame, Enum=r.Enum, Instance=r.Instance}
local function load(name)
	return luau.load(fs.readFile("src/shared/Guns/"..name..".luau"), {environment=env})()
end
h.describe("Runner cosmetics", function()
	local art = load("RunnerArt")
	local shell = load("RunnerShell")
	for _, id in {"Acid","Ultramarine","Vermilion"} do
		h.it(id.." dresses the view and leaves geometry and optics intact", function()
			local model = r.Instance.new("Model")
			local function mesh(name)
				local part = r.Instance.new("MeshPart")
				part.Name, part.Parent = name, model
				return part
			end
			local forearm, lens = mesh("LeftLowerArm_steel.002"), mesh("Static_Lens")
			local size, color = forearm.Size, lens.Color
			local count = 0
			local function attach(target, cf, dims, _, _, shape)
				h.expect(target.Parent).toBe(model)
				h.expect(math.min(dims.X,dims.Y,dims.Z)>0).toBe(true)
				h.expect(dims.Z <= .46 and (shape ~= "Cylinder" or dims.Y <= .46)).toBe(true)
				count += 1
			end
			art.apply(model, "Arms", id)
			shell.build(model, id, attach, true)
			h.expect(count >= 3 and count <= 40).toBe(true)
			h.expect(forearm.Transparency).toBe(1)
			h.expect(forearm.Size).toBe(size)
			local casing = mesh("Static_Gunmetal")
			local before = #model:GetChildren()
			art.apply(model, "Equipment", id, error)
			h.expect(#model:GetChildren()).toBe(before)
			h.expect(lens.Color).toBe(color)
			h.expect(casing.Color ~= color).toBe(true)
			model:Destroy()
		end)
	end
	h.it("narrows decorative leg meshes without resizing queryable parts",function()
		local m = r.Instance.new("Model")
		for _,query in {true,false} do
			local part = r.Instance.new("MeshPart")
			part.Name,part.Parent="LeftUpperLeg_armor.001",m
			part.CanCollide=false
			part.CanQuery=query
			part.Size=r.Vector3.new(1,2,1)
			art.apply(m,"Body","Acid")
			local expected = if query then r.Vector3.new(1,2,1) else r.Vector3.new(.84,2,.86)
			h.expect((part.Size-expected).Magnitude < .00001).toBe(true)
			part:Destroy()
		end
		m:Destroy()
	end)
	h.it("ignores unknown and standard selections",function()
		local m = r.Instance.new("Model")
		local p = r.Instance.new("MeshPart")
		p.Name,p.Parent="Static_Gunmetal",m
		local initial=p.Color
		for _,id in {"Standard","Bad"} do art.apply(m,"Equipment",id,error) end
		h.expect(p.Color).toBe(initial)
		m:Destroy()
	end)
end)
