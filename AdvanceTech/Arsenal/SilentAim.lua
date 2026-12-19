-- Credits: YellowGreg, Constant
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

if not (debug.getconstants and debug.getupvalues) then
	error('Bad executor - missing debug library', 2)
end
if not (hookfunction and getgc) then
	error('Bad executor - missing hookfunction/getgc', 2)
end

local function target(): Instance?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end

	local middle = camera.ViewportSize / 2
	local myTeam = localPlayer.Team
	local bestHead: Instance? = nil
	local bestDist = math.huge

	for _, player in Players:GetPlayers() do
		if player == localPlayer then
			continue
		end
		
		if myTeam ~= nil and player.Team == myTeam then
			continue
		end

		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChild("Humanoid")
		local head = char and char:FindFirstChild("Head")
		if not (root and head and humanoid and humanoid.Health > 0) then
			continue
		end

		local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
		if not onScreen then
			continue
		end

		local dist = (Vector2.new(screenPos.X, screenPos.Y) - middle).Magnitude
		if dist < bestDist then
			bestDist = dist
			bestHead = head
		end
	end

	return bestHead
end

const CAST_SIG = {
	"Exclude", "FilterDescendantsInstances", "IgnoreWater",
	"Origin", "Direction", "Instance", "Position", "Normal", "Material",
}

local function hasConstants(fn, required: {string}): boolean
	local constants = debug.getconstants(fn)

	for _, key in required do
		if not table.find(constants, key) then
			return false
		end
	end
	return true
end

local function isCastFunction(fn): boolean
	if not hasConstants(fn, CAST_SIG) then
		return false
	end

	local argCount, _, name = debug.info(fn, 'an')
	if argCount ~= 2 or name ~= 'cast' then
		return false
	end

	local upvalues = debug.getupvalues(fn)
	if #upvalues ~= 2 then
		return false
	end

	local a, b = upvalues[1], upvalues[2]
	if a == workspace then
		return typeof(b) == "function"
	end

	return b == workspace and typeof(a) == "function"
end

local function aim(ray: Ray): Ray
	local target = target()
	local char = target and target.Parent and localPlayer.Character
	local head = char and char:FindFirstChild("Head")
	if head then
		return Ray.new(head.Position, target.Position - head.Position)
	end

	return ray
end

local done = {}
local added = 0
for _, fn in getgc() do
	if typeof(fn) == 'function' and not done[fn] and islclosure(fn) and isCastFunction(fn) then
		local oldRaycast
		oldRaycast = hookfunction(fn, function(ray: Ray, filter)
			return oldRaycast(aim(ray), filter)
		end)
	
		done[fn] = true
		done[oldRaycast] = true
		added += 1
	end
end

print(`Loaded - Hooks: cast {added}`)
