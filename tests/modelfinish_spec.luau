local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local harness = require("./harness")
local describe, it, expect = harness.describe, harness.it, harness.expect
local Instance, Color3, M = roblox.Instance, roblox.Color3, roblox.Enum.Material
local Finish = luau.load(fs.readFile("src/shared/Guns/ModelFinish.luau"), {
	environment = { Instance = Instance, Color3 = Color3, Enum = roblox.Enum, UDim2 = roblox.UDim2, Vector2 = roblox.Vector2 },
})()

local white = Color3.new(1, 1, 1)
local function mesh(parent, name, bare)
	local part = Instance.new("MeshPart")
	part.Name = name
	part.Parent = parent
	if bare then
		return part
	end
	local surface = Instance.new("SurfaceAppearance")
	surface.Name = "Texture"
	surface.ColorMap = "rbxassetid://11"
	surface.NormalMap = "rbxassetid://12"
	surface.RoughnessMap = "rbxassetid://13"
	surface.MetalnessMap = "rbxassetid://14"
	surface.Parent = part
	return part
end

describe("ModelFinish", function()
	it("keeps repeated passes free of projected markings", function()
		local body = Instance.new("Model")
		local plate = mesh(body, "LeftUpperArm_armorDark.001")
		Finish.apply(body, "Soldier")
		Finish.apply(body, "Soldier")
		expect(#plate:GetChildren()).toBe(2)
		expect(plate.Edition:IsA("SurfaceGui")).toBeTruthy()
		expect(plate.Edition.AlwaysOnTop).toBe(false)
		expect(plate:FindFirstChild("FieldPrint")).toBeNil()
		local panel = mesh(body, "Static_Gunmetal")
		Finish.apply(body, "M57")
		expect(#panel:GetChildren()).toBe(2)
		expect(panel.Edition.Print.Number.Text).toBe("57")
	end)

	it("matches nested body and hand finishes and distinguishes armour, joints and trim", function()
		local body, arms = Instance.new("Model"), Instance.new("Model")
		local hand = Instance.new("Model")
		hand.Parent = arms
		local finger = mesh(hand, "RightIndex1_seg.001_metal")
		local plate = mesh(body, "RightLowerArm_plate_armor")
		local dark = mesh(body, "RightUpperArm_armorDark.001")
		local joint = mesh(body, "RightHand_joint")
		local metal = mesh(body, "RightHand_metal")
		local trim = mesh(body, "RightHand_metalLight")
		Finish.apply(body, "Soldier")
		Finish.apply(arms, "SoldierArms")
		expect(finger.Texture.Color).toBe(metal.Texture.Color)
		expect(metal.Texture.Color.B > metal.Texture.Color.R).toBeTruthy()
		expect(trim.Texture.Color.R > trim.Texture.Color.B).toBeTruthy()
		expect(plate.Texture.Color ~= dark.Texture.Color).toBeTruthy()
		expect(joint.Texture.Color ~= white).toBeTruthy()
		expect(dark.Texture.Color.B).toBe(1)
	end)

	it("tints each atlas once and retains maps, part properties and attachments", function()
		local colors = {}
		for _, kind in { "M57", "Longscope", "Energy Pistol" } do
			local model = Instance.new("Model")
			local part = mesh(model, "Static_Steel")
			local surface = part.Texture
			local mount = Instance.new("Attachment")
			mount.Parent = part
			local original, frame, size, material = part.Color, part.CFrame, part.Size, part.Material
			Finish.apply(model, kind)
			local tint = surface.Color
			expect(tint ~= white and math.min(tint.R, tint.G, tint.B) > 0.85).toBeTruthy()
			expect(table.find(colors, tint)).toBeNil()
			table.insert(colors, tint)
			Finish.apply(model, kind)
			expect(part.Texture).toBe(surface)
			expect(surface.Color).toBe(tint)
			expect(surface.ColorMap).toBe("rbxassetid://11")
			expect(surface.NormalMap).toBe("rbxassetid://12")
			expect(surface.RoughnessMap).toBe("rbxassetid://13")
			expect(surface.MetalnessMap).toBe("rbxassetid://14")
			expect(part.Color).toBe(original)
			expect(part.Material).toBe(material)
			expect(part.CFrame).toBe(frame)
			expect(part.Size).toBe(size)
			expect(mount.Parent).toBe(part)
		end
	end)

	it("separates warm painted trim from dark steel without crushing blacks", function()
		local model = Instance.new("Model")
		local trim = mesh(model, "Lever_AccentRed")
		local steel = mesh(model, "Static_DarkSteel")
		local rubber = mesh(model, "Static_Rubber")
		Finish.apply(model, "Longscope")
		expect(trim.Texture.Color.R > trim.Texture.Color.B).toBeTruthy()
		expect(steel.Texture.Color.B > steel.Texture.Color.R).toBeTruthy()
		expect(rubber.Texture.Color.R > 0.95 and rubber.Texture.Color.B == 1).toBeTruthy()
	end)

	it("leaves optics, effects, markings and unknowns alone", function()
		local model = Instance.new("Model")
		for _, name in { "Lens_Front", "sight_glass_low", "CellCore_Steel", "eye_metal", "Static_Neon",
			"Unknown", "FakeSteel", "Static_Steel_Marking", "Head_visor" } do
			mesh(model, name)
		end
		mesh(model, "Static_DarkSteel").Material = M.Glass
		mesh(model, "Static_Steel").Material = M.Neon
		local hidden = mesh(model, "Static_Polymer")
		hidden.Transparency = 1
		for _, kind in { "Soldier", "Energy Pistol", "SMG" } do
			Finish.apply(model, kind)
		end
		for _, part in model:GetChildren() do
			expect(part.Texture.Color).toBe(white)
		end
		expect(hidden.Transparency).toBe(1)
		local known = mesh(model, "Static_Steel")
		Finish.apply(model, "M4")
		expect(known.Texture.Color).toBe(white)
	end)

	it("uses plain materials on reserve meshes and preserves sight paint", function()
		for _, kind in { "B33", "SMG", "Shotgun" } do
			local model = Instance.new("Model")
			local body = mesh(model, "body_low", true)
			local grip = mesh(model, "Grip", true)
			local sight = mesh(model, "sight_steel_low", true)
			local stripe = mesh(model, "body_002", true)
			local unknown = mesh(model, "Spare", true)
			local original = unknown.Color
			sight.Color = Color3.fromRGB(194, 254, 11)
			stripe.Color = sight.Color
			Finish.apply(model, kind)
			local color = body.Color
			Finish.apply(model, kind)
			expect(body.Material).toBe(M.Metal)
			expect(body.Color).toBe(color)
			expect(color.B > color.R).toBeTruthy()
			expect(grip.Material).toBe(M.Rubber)
			expect(sight.Color).toBe(Color3.fromRGB(194, 254, 11))
			expect(stripe.Color).toBe(sight.Color)
			expect(unknown.Color).toBe(original)
			expect(#body:GetChildren()).toBe(0)
		end
	end)
end)
