-- Builds the Outpost and the Relay map at startup, moves players between them and the test room,
-- and loads each character, since the body depends on the zone: your Roblox avatar here, the
-- game's own elsewhere.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Zones = require(ReplicatedStorage:WaitForChild("Guns"):WaitForChild("Zones"))
local Map = require(script.Parent.Map)
local Relay = require(script.Parent.Relay)
local Hex = require(script.Parent.Hex)
local MoveGrace = require(script.Parent.Parent.MoveGrace)
local Places = require(script.Parent.Places)

local ORIGIN = CFrame.new(4000, 0, 0) -- far from the test room, which sits at the world origin
local RELAY_ORIGIN = CFrame.new(-4000, 300, 0) -- the Relay map's centre, high enough to fall from
local HEX_ORIGIN = CFrame.new(0, 100, -4000) -- the Hex map's centre
local TRAVEL_GRACE_SECONDS = 1
local TRAVEL_COOLDOWN_SECONDS = 1
local STREAM_TIMEOUT_SECONDS = 2
local LOST_HEIGHT = 1.5 -- a root part this low has fallen out of the building
local MAX_RANGE = 320 -- nothing is built this far out
local CHECK_EVERY_SECONDS = 0.25
local SPAWN_DRIFT = 60 -- a new character this far from its zone's spawn gets moved there

-- Before anyone can load: Roblox would otherwise give everyone StarterCharacter straight away.
Players.CharacterAutoLoads = false
local gameBody = StarterPlayer:FindFirstChild("StarterCharacter")
if gameBody then
	gameBody.Parent = ServerStorage
end

-- Finish the templates once, before the first loadout or respawn clones them.
local Finish = require(ReplicatedStorage.Guns:WaitForChild("ModelFinish"))
if gameBody and gameBody:GetAttribute("SoldierRig") then
	Finish.apply(gameBody, "Soldier")
end
local models = ReplicatedStorage:FindFirstChild("GunModels")
if models then
	for _, model in models:GetChildren() do
		Finish.apply(model, model.Name)
	end
end

local outpost = Map.build(ORIGIN)
local testRoom = workspace:WaitForChild("TestRoom")
local testSpawn = testRoom:WaitForChild("Spawn") :: SpawnLocation
local testRoomTerminal = Map.buildReturnTerminal(testRoom, testSpawn)
local relay = Relay.build(RELAY_ORIGIN)
local relayTerminal = Relay.buildTerminal(testRoom, testSpawn.Position + Vector3.new(-9, -testSpawn.Size.Y / 2, 0), Vector3.xAxis)

local hex = Hex.build(HEX_ORIGIN)

local spawns: { [string]: SpawnLocation } = {
	[Zones.Outpost] = outpost.spawn,
	[Zones.TestRoom] = testSpawn,
	[Zones.Relay] = relay.spawns[1],
}
local lastTravel: { [Player]: number } = {}
-- Which side of a 1v1 map (Relay or Hex) each player there spawns on: 1 or 2.
local relaySide: { [Player]: number } = {}
local hexSide: { [Player]: number } = {}

-- The side with fewer players, so two players get one each.
local function emptierSide(sides: { [Player]: number }): number
	local counts = { 0, 0 }
	for other, side in sides do
		if other.Parent == Players then
			counts[side] += 1
		end
	end
	return if counts[2] < counts[1] then 2 else 1
end

local function spawnFor(player: Player, zone: string): SpawnLocation
	local override = Places.spawnOverride[player]
	if override and override.Parent then
		return override -- a match's own spawn, in its own copy of the map
	elseif zone == Zones.Relay then
		return relay.spawns[relaySide[player] or 1]
	elseif zone == Zones.Hex then
		return hex.spawns[hexSide[player] or 1]
	end
	return spawns[zone]
end
local moving: { [Player]: boolean } = {}

-- StarterCharacter applies to whoever loads while it's in StarterPlayer, so loads go one at a time.
local loading = false
local function loadBody(player: Player)
	while loading do
		task.wait()
	end
	if player.Parent ~= Players then
		return
	end
	loading = true
	if gameBody then
		gameBody.Parent = if Zones.usesAvatar(Zones.of(player)) then ServerStorage else StarterPlayer
	end
	local loaded, problem = pcall(player.LoadCharacter, player)
	if gameBody then
		gameBody.Parent = ServerStorage
	end
	loading = false
	if not loaded then
		warn("Could not load a character for", player.Name, problem)
	end
end

local function standingOn(spawn: SpawnLocation): CFrame
	return spawn.CFrame * CFrame.new(0, spawn.Size.Y / 2 + 3, 0)
end

local function moveTo(player: Player, zone: string)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not character or not root or moving[player] then
		return
	end
	moving[player] = true
	local target = standingOn(spawnFor(player, zone))
	-- Loads the far side first if the place streams. Does nothing otherwise.
	pcall(player.RequestStreamAroundAsync, player, target.Position, STREAM_TIMEOUT_SECONDS)
	if player.Character == character then
		MoveGrace.give(player, TRAVEL_GRACE_SECONDS)
		root.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(target)
	end
	moving[player] = nil
end

local function setZone(player: Player, zone: string)
	if zone ~= Zones.Relay then
		relaySide[player] = nil
	elseif not relaySide[player] then
		relaySide[player] = emptierSide(relaySide)
	end
	if zone ~= Zones.Hex then
		hexSide[player] = nil
	elseif not hexSide[player] then
		hexSide[player] = emptierSide(hexSide)
	end
	player:SetAttribute("Zone", zone)
	player.RespawnLocation = spawnFor(player, zone)
end

local function travel(player: Player, zone: string)
	local now = os.clock()
	if now - (lastTravel[player] or -math.huge) < TRAVEL_COOLDOWN_SECONDS then
		return
	end
	lastTravel[player] = now
	setZone(player, zone)
	MoveGrace.give(player, TRAVEL_GRACE_SECONDS)
	loadBody(player)
end

outpost.testRoomDoor.Triggered:Connect(function(player)
	travel(player, Zones.TestRoom)
end)
testRoomTerminal.Triggered:Connect(function(player)
	travel(player, Zones.Outpost)
end)
relayTerminal.Triggered:Connect(function(player)
	travel(player, Zones.Relay)
end)

-- The Play page's area list (PlayPanel.luau) asks to travel. The menu only exists in the Outpost, so that's the
-- only place a request is taken from, and only to the areas on the list.
local MENU_AREAS = { [Zones.TestRoom] = true, [Zones.Relay] = true, [Zones.Hex] = true }
local remotes = Instance.new("Folder")
remotes.Name = "OutpostRemotes"
local travelRemote = Instance.new("RemoteEvent")
travelRemote.Name = "Travel"
travelRemote.Parent = remotes
remotes.Parent = ReplicatedStorage
travelRemote.OnServerEvent:Connect(function(player, zone)
	if type(zone) == "string" and MENU_AREAS[zone] and Zones.of(player) == Zones.Outpost then
		travel(player, zone)
	end
end)
for _, prompt in hex.terminals do
	prompt.Triggered:Connect(function(player)
		travel(player, Zones.Outpost)
	end)
end
for _, prompt in relay.terminals do
	prompt.Triggered:Connect(function(player)
		travel(player, Zones.Outpost)
	end)
end

-- A new character can land on the wrong spawn if it loaded before RespawnLocation was set.
local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if humanoid then
		humanoid.Died:Once(function()
			task.wait(Players.RespawnTime)
			-- In a match the dead wait for the next round, which loads everyone itself.
			if player.Character == character and not Places.holdRespawn[player] then
				loadBody(player)
			end
		end)
	end
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not root or player.Character ~= character then
		return
	end
	task.wait()
	local zone = Zones.of(player)
	if (root.Position - spawnFor(player, zone).Position).Magnitude > SPAWN_DRIFT then
		moveTo(player, zone)
	end
end

local function onPlayer(player: Player)
	setZone(player, Zones.Outpost)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	loadBody(player)
end

Places.setZone = setZone
Places.loadBody = loadBody
Places.travel = function(player: Player, zone: string)
	lastTravel[player] = nil -- a match sending players about isn't held to the travel cooldown
	travel(player, zone)
end
Places.markReady()

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end
Players.PlayerRemoving:Connect(function(player)
	lastTravel[player] = nil
	moving[player] = nil
	relaySide[player] = nil
	hexSide[player] = nil
	Places.spawnOverride[player] = nil
	Places.holdRespawn[player] = nil
end)

-- Getting out of the building somehow sends you back to the spawn.
local function isLost(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local offset = ORIGIN:PointToObjectSpace(root.Position)
	return offset.Y < LOST_HEIGHT or Vector2.new(offset.X, offset.Z).Magnitude > MAX_RANGE
end

-- Falling off the Relay map into the fog kills you; you respawn in your tower.
local function fellOffRelay(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid and humanoid.Health > 0 and root.Position.Y < RELAY_ORIGIN.Y + Relay.fallDepth then
		humanoid.Health = 0
	end
end

local waited = 0
RunService.Heartbeat:Connect(function(dt)
	waited += dt
	if waited < CHECK_EVERY_SECONDS then
		return
	end
	waited = 0
	for _, player in Players:GetPlayers() do
		local zone = Zones.of(player)
		if zone == Zones.Outpost and not moving[player] and isLost(player) then
			task.spawn(moveTo, player, Zones.Outpost)
		elseif zone == Zones.Relay and not moving[player] then
			fellOffRelay(player)
		end
	end
end)
