--[[


 █████╗ ██████╗ ██╗   ██╗ █████╗ ███╗   ██╗ ██████╗███████╗███████╗ █████╗ ██╗     ██╗     ██╗███╗   ██╗ ██████╗     ████████╗███████╗ █████╗ ███╗   ███╗
██╔══██╗██╔══██╗██║   ██║██╔══██╗████╗  ██║██╔════╝██╔════╝██╔════╝██╔══██╗██║     ██║     ██║████╗  ██║██╔════╝     ╚══██╔══╝██╔════╝██╔══██╗████╗ ████║
███████║██║  ██║██║   ██║███████║██╔██╗ ██║██║     █████╗  █████╗  ███████║██║     ██║     ██║██╔██╗ ██║██║  ███╗       ██║   █████╗  ███████║██╔████╔██║
██╔══██║██║  ██║╚██╗ ██╔╝██╔══██║██║╚██╗██║██║     ██╔══╝  ██╔══╝  ██╔══██║██║     ██║     ██║██║╚██╗██║██║   ██║       ██║   ██╔══╝  ██╔══██║██║╚██╔╝██║
██║  ██║██████╔╝ ╚████╔╝ ██║  ██║██║ ╚████║╚██████╗███████╗██║     ██║  ██║███████╗███████╗██║██║ ╚████║╚██████╔╝       ██║   ███████╗██║  ██║██║ ╚═╝ ██║
╚═╝  ╚═╝╚═════╝   ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝╚══════╝╚═╝     ╚═╝  ╚═╝╚══════╝╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝        ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝

]] --
-- AdvanceFalling Team

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer
local cam = Workspace.CurrentCamera

local function livecam()
    local current = Workspace.CurrentCamera
    if current then cam = current end
    return cam
end

if type(shared.randomassist) == "table" and type(shared.randomassist.Destroy) == "function" then
    pcall(shared.randomassist.Destroy)
end
shared.randomassist = nil
local generation = (shared.randomassistGeneration or 0) + 1
shared.randomassistGeneration = generation

local connections = {}

local function track(connection)
    connections[#connections + 1] = connection
    return connection
end

local config = {
    aimbot = false,
    aimmode = "Hold",
    aimmethod = "CFrame",
    targetlogic = "TeamBase",
    wallcheck = true,
    part = "Random",
    stickyaim = false,
    stickytime = 0.2,
    aimshake = 0,
    smooth3d = 0.53,
    smooth2d = 0.10,
    threshold2d = 16,
    fov = true,
    fovangle = 48,
    fovthick = 2,
    fovtrans = 0.5,
    fovcolor = Color3.fromRGB(255, 255, 255),
    maxdist = 500,
    prediction = 0,
    bind = "MB2",
    togglekey = Enum.KeyCode.P,
    fly = false,
    flymethod = "CFrame",
    flyspeed = 100,
    flysmooth = 0.3,
    spin = false,
    spinmethod = "CFrame",
    spinspeed = 30,
}

local player = {
    ws_on = false,
    ws_value = 16,
    default_walk = 16,
    ws_method = "Vector",
    ws_methods = {"Vector", "CFrame", "BodyVelocity", "AlignPosition"},
    ws_conn = nil,
    ws_bv = nil,
    ws_align = nil,
}

local esp = {
    enabled = false,
    boxes = false,
    names = true,
    tracers = true,
    health = true,
    targetlogic = "TeamBase",
    maxdist = 300,
    thickness = 1,
    boxcolor = Color3.fromRGB(140, 170, 220),
    namecolor = Color3.fromRGB(220, 220, 220),
    tracercolor = Color3.fromRGB(140, 170, 220),
    healthcolor = Color3.fromRGB(130, 200, 140),
    objects = {},
}

local esp_controls = {}
local cross = {
    on = true,
    size = 12,
    gap = 8,
    dotsize = 1,
    color = Color3.fromRGB(255, 255, 255),
    outline = false,
    outlinecolor = Color3.fromRGB(255, 255, 255),
}

local fovcircle = Drawing.new("Circle")
fovcircle.Thickness = config.fovthick
fovcircle.Transparency = config.fovtrans
fovcircle.Filled = false
fovcircle.Visible = false
fovcircle.Color = config.fovcolor

local chlines = {
    top = Drawing.new("Line"),
    bottom = Drawing.new("Line"),
    left = Drawing.new("Line"),
    right = Drawing.new("Line"),
}
local chdot = Drawing.new("Circle")
local choutline = {
    top = Drawing.new("Line"),
    bottom = Drawing.new("Line"),
    left = Drawing.new("Line"),
    right = Drawing.new("Line"),
}

local aim_target = nil
local targettime = 0
local fovradius = 0
local aim_rot = nil
local mouse_last_dx, mouse_last_dy = 0, 0
local mouse_damp = 1

local function style(o)
    o.box.Color = esp.boxcolor
    o.box.Thickness = esp.thickness
    o.name.Color = esp.namecolor
    o.dist.Color = esp.namecolor
    o.tracer.Color = esp.tracercolor
    o.tracer.Thickness = esp.thickness
    o.health.Color = esp.healthcolor
end

local function hide(o)
    if o.box then o.box.Visible = false end
    if o.name then o.name.Visible = false end
    if o.dist then o.dist.Visible = false end
    if o.tracer then o.tracer.Visible = false end
    if o.health then o.health.Visible = false end
end

local function remove(plr)
    local o = esp.objects[plr]
    if o then
        for _, drawing in pairs(o) do
            pcall(function()
                drawing:Remove()
            end)
        end
        esp.objects[plr] = nil
    end
end

local function add(plr)
    if plr == lp or esp.objects[plr] then return end
    local box = Drawing.new("Square")
    box.Transparency = 1
    box.Filled = false
    box.Visible = false
    local name = Drawing.new("Text")
    name.Color = esp.namecolor
    name.Center = true
    name.Outline = true
    name.Size = 14
    name.Visible = false
    local dist = Drawing.new("Text")
    dist.Color = esp.namecolor
    dist.Center = true
    dist.Outline = true
    dist.Size = 14
    dist.Visible = false
    local tracer = Drawing.new("Line")
    tracer.Thickness = esp.thickness
    tracer.Color = esp.tracercolor
    tracer.Transparency = 1
    tracer.Visible = false
    local health = Drawing.new("Text")
    health.Color = esp.healthcolor
    health.Center = true
    health.Outline = true
    health.Size = 12
    health.Visible = false
    local o = {box = box, name = name, dist = dist, tracer = tracer, health = health}
    style(o)
    esp.objects[plr] = o
end

local function isenemy(plr)
    if esp.targetlogic == "Everyone" or esp.targetlogic == "FFA" then
        return true
    elseif esp.targetlogic == "TeamBase" then
        if lp.Team and plr.Team and lp.Team == plr.Team then
            return false
        end
        if lp.TeamColor and plr.TeamColor and lp.TeamColor == plr.TeamColor and lp.TeamColor.Name ~= "White" then
            return false
        end
        local lpTeamAttr = lp:GetAttribute("Team")
        local plrTeamAttr = plr:GetAttribute("Team")
        if lpTeamAttr and plrTeamAttr and lpTeamAttr == plrTeamAttr then
            return false
        end
        return true
    end
    return true
end

local function screenbox(camera, root, head)
    local top = head.Position.Y + 0.75
    local bottom = root.Position.Y - 2.4
    local height = math.max(top - bottom, 1)
    local halfWidth = height * 0.275
    local halfHeight = height * 0.5
    local centerY = (top + bottom) * 0.5
    local rootX, rootZ = root.Position.X, root.Position.Z
    local _, bodyOnScreen = camera:WorldToViewportPoint(root.Position)
    if not bodyOnScreen then
        return nil
    end
    local minX, minY, maxX, maxY
    for dx = -1, 1, 2 do
        for dy = -1, 1, 2 do
            for dz = -1, 1, 2 do
                local point = Vector3.new(rootX + halfWidth * dx, centerY + halfHeight * dy, rootZ + halfWidth * dz)
                local screen, onScreen = camera:WorldToViewportPoint(point)
                if onScreen then
                    if minX then
                        minX = math.min(minX, screen.X)
                        minY = math.min(minY, screen.Y)
                        maxX = math.max(maxX, screen.X)
                        maxY = math.max(maxY, screen.Y)
                    else
                        minX, minY, maxX, maxY = screen.X, screen.Y, screen.X, screen.Y
                    end
                end
            end
        end
    end
    local viewport = camera.ViewportSize
    if not minX or maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then
        return nil
    end
    return minX, minY, maxX, maxY
end

local function updateesp(plr, o)
    local char = plr.Character
    if not char then return hide(o) end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChild("Humanoid")
    if not hrp or not head or not hum or hum.Health <= 0 then return hide(o) end
    if not isenemy(plr) then return hide(o) end
    local d = (cam.CFrame.Position - head.Position).Magnitude
    if d > esp.maxdist then return hide(o) end
    style(o)
    local minX, minY, maxX, maxY = nil, nil, nil, nil
    if esp.boxes then
        minX, minY, maxX, maxY = screenbox(cam, hrp, head)
    end
    if minX then
        o.box.Visible = true
        o.box.Position = Vector2.new(minX, minY)
        o.box.Size = Vector2.new(math.max(maxX - minX, 1), math.max(maxY - minY, 1))
    else
        o.box.Visible = false
    end
    local tp, v5 = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0))
    if esp.names and v5 then
        o.name.Visible = true
        o.name.Text = plr.Name
        o.name.Position = Vector2.new(tp.X, tp.Y)
        o.dist.Visible = true
        o.dist.Text = math.floor(d) .. "m"
        o.dist.Position = Vector2.new(tp.X, tp.Y + 14)
    else
        o.name.Visible = false
        o.dist.Visible = false
    end
    if esp.health and v5 then
        o.health.Visible = true
        o.health.Text = math.floor(hum.Health) .. " HP"
        o.health.Position = Vector2.new(tp.X, tp.Y - 16)
    else
        o.health.Visible = false
    end
    local feet, v6 = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.4, 0))
    if esp.tracers and v6 then
        o.tracer.Visible = true
        o.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
        o.tracer.To = Vector2.new(feet.X, feet.Y)
    else
        o.tracer.Visible = false
    end
end

local function sync_esp()
    local c = esp_controls
    if c.toggle then esp.enabled = c.toggle:Get() == true end
    if c.boxes then esp.boxes = c.boxes:Get() == true end
    if c.names then esp.names = c.names:Get() == true end
    if c.health then esp.health = c.health:Get() == true end
    if c.tracers then esp.tracers = c.tracers:Get() == true end
    if c.target then esp.targetlogic = c.target:Get() or esp.targetlogic end
    if c.thickness then
        local value = c.thickness:Get()
        if type(value) == "number" then esp.thickness = value end
    end
    if c.distance then
        local value = c.distance:Get()
        if type(value) == "number" then esp.maxdist = value end
    end
end

local function loop()
    sync_esp()
    if esp.enabled then
        for plr, o in pairs(esp.objects) do
            local ok = pcall(updateesp, plr, o)
            if not ok then hide(o) end
        end
    else
        for _, o in pairs(esp.objects) do hide(o) end
    end
end

local function playeradded(plr)
    if plr == lp then return end
    add(plr)
    track(plr.CharacterAdded:Connect(function() add(plr) end))
    track(plr.CharacterRemoving:Connect(function()
        local o = esp.objects[plr]
        if o then hide(o) end
    end))
end

track(Players.PlayerAdded:Connect(playeradded))
track(Players.PlayerRemoving:Connect(remove))
for _, p in pairs(Players:GetPlayers()) do playeradded(p) end

local function drawfov()
    if not cam then return end
    fovradius = math.tan(math.rad(config.fovangle / 2)) * (cam.ViewportSize.Y / 2)
    fovcircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    fovcircle.Radius = fovradius
end

local function drawcross()
    if cross.on then
        local ss = cam.ViewportSize
        local cx, cy = ss.X / 2, ss.Y / 2
        local s, g = cross.size, cross.gap
        if cross.outline then
            choutline.top.From = Vector2.new(cx + 1, cy - g + 1)
            choutline.top.To = Vector2.new(cx + 1, cy - g - s + 1)
            choutline.top.Color = cross.outlinecolor
            choutline.top.Thickness = 3
            choutline.top.Visible = true
            choutline.bottom.From = Vector2.new(cx + 1, cy + g + 1)
            choutline.bottom.To = Vector2.new(cx + 1, cy + g + s + 1)
            choutline.bottom.Color = cross.outlinecolor
            choutline.bottom.Thickness = 3
            choutline.bottom.Visible = true
            choutline.left.From = Vector2.new(cx - g + 1, cy + 1)
            choutline.left.To = Vector2.new(cx - g - s + 1, cy + 1)
            choutline.left.Color = cross.outlinecolor
            choutline.left.Thickness = 3
            choutline.left.Visible = true
            choutline.right.From = Vector2.new(cx + g + 1, cy + 1)
            choutline.right.To = Vector2.new(cx + g + s + 1, cy + 1)
            choutline.right.Color = cross.outlinecolor
            choutline.right.Thickness = 3
            choutline.right.Visible = true
        else
            for _, l in pairs(choutline) do l.Visible = false end
        end
        chlines.top.From = Vector2.new(cx, cy - g)
        chlines.top.To = Vector2.new(cx, cy - g - s)
        chlines.top.Color = cross.color
        chlines.top.Thickness = 1
        chlines.top.Visible = true
        chlines.bottom.From = Vector2.new(cx, cy + g)
        chlines.bottom.To = Vector2.new(cx, cy + g + s)
        chlines.bottom.Color = cross.color
        chlines.bottom.Thickness = 1
        chlines.bottom.Visible = true
        chlines.left.From = Vector2.new(cx - g, cy)
        chlines.left.To = Vector2.new(cx - g - s, cy)
        chlines.left.Color = cross.color
        chlines.left.Thickness = 1
        chlines.left.Visible = true
        chlines.right.From = Vector2.new(cx + g, cy)
        chlines.right.To = Vector2.new(cx + g + s, cy)
        chlines.right.Color = cross.color
        chlines.right.Thickness = 1
        chlines.right.Visible = true
        chdot.Position = Vector2.new(cx, cy)
        chdot.Radius = cross.dotsize
        chdot.Color = cross.color
        chdot.Filled = true
        chdot.Visible = true
    else
        for _, l in pairs(chlines) do l.Visible = false end
        for _, l in pairs(choutline) do l.Visible = false end
        chdot.Visible = false
    end
end

local function canhit(plr)
    if plr == lp then return false end
    local char = plr.Character
    if not char then return false end
    local hum = char:FindFirstChild("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if config.targetlogic == "TeamBase" then
        if lp.Team and plr.Team and lp.Team == plr.Team then
            return false
        end
        if lp.TeamColor and plr.TeamColor and lp.TeamColor == plr.TeamColor and lp.TeamColor.Name ~= "White" then
            return false
        end
        local lpTeamAttr = lp:GetAttribute("Team")
        local plrTeamAttr = plr:GetAttribute("Team")
        if lpTeamAttr and plrTeamAttr and lpTeamAttr == plrTeamAttr then
            return false
        end
    end
    return true
end

local function wallchecks(targetpos, char)
    if not config.wallcheck then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local ignore = {}
    if lp.Character then
        ignore[#ignore + 1] = lp.Character
    end
    if cam then
        ignore[#ignore + 1] = cam
    end
    params.FilterDescendantsInstances = ignore
    local origin = cam.CFrame.Position
    local res = Workspace:Raycast(origin, targetpos - origin, params)
    if res and res.Instance and not res.Instance:IsDescendantOf(char) then
        return false
    end
    return true
end

local part_aliases = {
    Torso = "UpperTorso",
    UpperTorso = "Torso",
    LowerTorso = "Torso",
    ["Left Arm"] = "LeftUpperArm",
    ["Right Arm"] = "RightUpperArm",
    LeftUpperArm = "Left Arm",
    RightUpperArm = "Right Arm",
    LeftLowerArm = "Left Arm",
    RightLowerArm = "Right Arm",
    LeftHand = "Left Arm",
    RightHand = "Right Arm",
    ["Left Leg"] = "LeftUpperLeg",
    ["Right Leg"] = "RightUpperLeg",
    LeftUpperLeg = "Left Leg",
    RightUpperLeg = "Right Leg",
    LeftLowerLeg = "Left Leg",
    RightLowerLeg = "Right Leg",
    LeftFoot = "Left Leg",
    RightFoot = "Right Leg",
}

local function find_part(char, name)
    local part = char:FindFirstChild(name)
    if part and part:IsA("BasePart") then
        return part
    end
    local alias = part_aliases[name]
    if alias then
        part = char:FindFirstChild(alias)
        if part and part:IsA("BasePart") then
            return part
        end
    end
    return nil
end

local function box_point(char, name)
    if not char or not char:IsA("Model") then return nil end
    local ok, box, size = pcall(function()
        return char:GetBoundingBox(), char:GetExtentsSize()
    end)
    if not ok or not box or not size then return nil end
    if name == "Chest" then
        return box.Position + Vector3.new(0, size.Y * 0.12, 0)
    elseif name == "Center" then
        return box.Position
    elseif name == "Legs" then
        return box.Position - Vector3.new(0, size.Y * 0.3, 0)
    elseif name == "Head" then
        return box.Position + Vector3.new(0, size.Y * 0.35, 0)
    end
    return nil
end

local function aim_point(char, name)
    if not char then return nil end
    if name == "Chest" or name == "Center" or name == "Legs" then
        return box_point(char, name)
    end
    local part = find_part(char, name)
    if part then return part.Position end
    return box_point(char, name)
end

local function onscreen(point)
    if not cam then return false end
    local viewport = cam.ViewportSize
    return point.X >= 0 and point.Y >= 0 and point.X <= viewport.X and point.Y <= viewport.Y
end

local function infov(point, center, mult)
    if not onscreen(point) then return false end
    if not config.fov then return true end
    local limit = fovradius * (mult or 1)
    if not limit or limit <= 0 then return true end
    return (point - center).Magnitude <= limit
end

local function pointinfov(point, mult)
    if not point or not cam then return false end
    local spos, on = cam:WorldToViewportPoint(point)
    if not on then return false end
    return infov(Vector2.new(spos.X, spos.Y), Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2), mult)
end

local function closest_point(char)
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local best, bestdist = nil, math.huge
    local parts = {"Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "Left Arm", "Right Arm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Leg", "Right Leg"}
    for _, name in ipairs(parts) do
        local p = find_part(char, name)
        if p then
            local spos, on = cam:WorldToViewportPoint(p.Position)
            local screenpos = Vector2.new(spos.X, spos.Y)
            if on and onscreen(screenpos) then
                local d = (screenpos - center).Magnitude
                if d < bestdist then
                    bestdist = d
                    best = p.Position
                end
            end
        end
    end
    return best or box_point(char, "Chest")
end

local function gettarget()
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local bestpoint = nil
    local bestchar = nil
    local bestdist = math.huge

    for _, plr in pairs(Players:GetPlayers()) do
        if not canhit(plr) then continue end
        local char = plr.Character
        local point
        if config.part == "Random" then
            point = closest_point(char)
        else
            point = aim_point(char, config.part)
        end
        if not point then continue end

        local screenpos, on = cam:WorldToViewportPoint(point)
        if not on then continue end

        local worlddist = (point - cam.CFrame.Position).Magnitude
        if worlddist > config.maxdist then continue end

        local screendist = (Vector2.new(screenpos.X, screenpos.Y) - center).Magnitude

        if not infov(Vector2.new(screenpos.X, screenpos.Y), center) then continue end

        if not wallchecks(point, char) then continue end

        if screendist < bestdist then
            bestdist = screendist
            bestpoint = point
            bestchar = char
        end
    end

    return bestpoint, bestchar
end

local function getstickytarget()
    if not aim_target then return nil end
    local char = aim_target
    local hum = char:FindFirstChildOfClass("Humanoid")
    local plr = Players:GetPlayerFromCharacter(char)
    if not hum or hum.Health <= 0 or not plr or not canhit(plr) then
        aim_target = nil
        return nil
    end

    local point
    if config.part == "Random" then
        point = closest_point(char)
    else
        point = aim_point(char, config.part)
    end
    if not point then return nil end

    if (point - cam.CFrame.Position).Magnitude > config.maxdist then
        aim_target = nil
        return nil
    end

    local screenpos, on = cam:WorldToViewportPoint(point)
    if not on then return nil end

    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    if not infov(Vector2.new(screenpos.X, screenpos.Y), center, 1.35) then
        aim_target = nil
        return nil
    end

    if config.wallcheck and not wallchecks(point, char) then
        aim_target = nil
        return nil
    end

    return point, char
end

local function predict(point, char)
    if config.prediction <= 0 then return point end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return point end
    local offset = hrp.AssemblyLinearVelocity * config.prediction
    if offset.Magnitude > 60 then
        offset = offset.Unit * 60
    end
    return point + offset
end

local function shoot(point, char)
    if not cam then return end
    local pos = predict(point, char)
    if config.aimshake > 0 then
        local shake = config.aimshake / 10
        pos = pos + Vector3.new(math.random(-shake, shake), math.random(-shake, shake), math.random(-shake, shake))
    end

    local origin = cam.CFrame.Position
    local to = pos - origin
    if to.Magnitude < 0.05 then return end
    local look = CFrame.lookAt(origin, pos)
    local alpha = math.clamp(config.smooth3d, 0.05, 0.9)

    if config.aimmethod == "Mouse" then
        local screen, on = cam:WorldToViewportPoint(pos)
        if not on or screen.Z <= 0 then return end

        if type(mousemoverel) ~= "function" then
            cam.CFrame = cam.CFrame:Lerp(look, alpha)
            return
        end

        local viewport = cam.ViewportSize
        local dx = screen.X - viewport.X / 2
        local dy = screen.Y - viewport.Y / 2
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < 2 then
            mouse_last_dx, mouse_last_dy = 0, 0
            return
        end
        if mouse_last_dx ~= 0 or mouse_last_dy ~= 0 then
            if dx * mouse_last_dx + dy * mouse_last_dy < 0 then
                mouse_damp = math.max(mouse_damp * 0.5, 0.1)
            else
                mouse_damp = math.min(mouse_damp + 0.15, 1)
            end
        end
        mouse_last_dx, mouse_last_dy = dx, dy
        local gain = math.clamp(config.smooth2d, 0.05, 0.9) * mouse_damp
        local step = math.min(dist * gain, math.max(config.threshold2d, 1))
        local moveX = math.floor(dx / dist * step + 0.5)
        local moveY = math.floor(dy / dist * step + 0.5)
        mousemoverel(moveX, moveY)
    elseif config.aimmethod == "Instant" then
        aim_rot = nil
        cam.CFrame = look
    elseif config.aimmethod == "Camera" then
        aim_rot = nil
        cam.CFrame = look
    else
        if aim_rot then
            aim_rot = aim_rot:Lerp(look, alpha)
        else
            aim_rot = look
        end
        cam.CFrame = CFrame.new(origin) * aim_rot.Rotation
    end
end

local aiming = false
local toggled = false
local supports_hidden_bind = false

track(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local kind = input.UserInputType
    local mouse = kind == Enum.UserInputType.MouseButton2
    if mouse and supports_hidden_bind then return end
    if mouse or kind == Enum.UserInputType.Touch then
        if config.aimmode == "Hold" then
            aiming = true
        elseif config.aimmode == "Toggle" then
            toggled = not toggled
            aiming = toggled
        end
    end
end))

track(UserInputService.InputEnded:Connect(function(input)
    local kind = input.UserInputType
    local mouse = kind == Enum.UserInputType.MouseButton2
    if mouse and supports_hidden_bind then return end
    if mouse or kind == Enum.UserInputType.Touch then
        if config.aimmode == "Hold" then
            aiming = false
            toggled = false
        end
    end
end))

local function stopws()
    if player.ws_conn then
        player.ws_conn:Disconnect()
        player.ws_conn = nil
    end
    if player.ws_bv then
        player.ws_bv:Destroy()
        player.ws_bv = nil
    end
    if player.ws_align then
        player.ws_align:Destroy()
        player.ws_align = nil
    end
end

local function startws()
    stopws()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    if player.ws_method == "Vector" then
        player.ws_conn = RunService.RenderStepped:Connect(function(dt)
            if not player.ws_on then return end
            local c = lp.Character
            if not c then return end
            local r = c:FindFirstChild("HumanoidRootPart")
            local h = c:FindFirstChildOfClass("Humanoid")
            if not r or not h then return end
            local dir = h.MoveDirection
            if dir.Magnitude > 0 then
                r.CFrame = r.CFrame + dir.Unit * player.ws_value * dt
            end
        end)
    elseif player.ws_method == "CFrame" then
        player.ws_conn = RunService.RenderStepped:Connect(function(dt)
            if not player.ws_on then return end
            local c = lp.Character
            if not c then return end
            local r = c:FindFirstChild("HumanoidRootPart")
            local h = c:FindFirstChildOfClass("Humanoid")
            if not r or not h then return end
            local dir = h.MoveDirection
            if dir.Magnitude > 0 then
                r.CFrame = r.CFrame:Lerp(r.CFrame + dir.Unit * player.ws_value * dt, 0.5)
            end
        end)
    elseif player.ws_method == "BodyVelocity" then
        player.ws_bv = Instance.new("BodyVelocity")
        player.ws_bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        player.ws_bv.Velocity = Vector3.zero
        player.ws_bv.Parent = root

        player.ws_conn = RunService.RenderStepped:Connect(function()
            if not player.ws_on or not player.ws_bv then return end
            local c = lp.Character
            if not c then return end
            local h = c:FindFirstChildOfClass("Humanoid")
            if not h then return end
            local dir = h.MoveDirection
            if dir.Magnitude > 0 then
                player.ws_bv.Velocity = dir.Unit * player.ws_value
            else
                player.ws_bv.Velocity = Vector3.zero
            end
        end)
    elseif player.ws_method == "AlignPosition" then
        local attach = Instance.new("Attachment", root)
        player.ws_align = Instance.new("AlignPosition")
        player.ws_align.Mode = Enum.PositionAlignmentMode.OneAttachment
        player.ws_align.Attachment0 = attach
        player.ws_align.MaxForce = math.huge
        player.ws_align.Responsiveness = 50
        player.ws_align.Parent = root
        player.ws_conn = RunService.RenderStepped:Connect(function()
            if not player.ws_on or not player.ws_align then return end
            local c = lp.Character
            if not c then return end
            local h = c:FindFirstChildOfClass("Humanoid")
            local r = c:FindFirstChild("HumanoidRootPart")
            if not h or not r then return end
            local dir = h.MoveDirection
            if dir.Magnitude > 0 then
                player.ws_align.Position = r.Position + dir.Unit * player.ws_value * 0.1
            else
                player.ws_align.Position = r.Position
            end
        end)
    end
end

local function applyws()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if player.ws_on then
        stopws()
        startws()
    else
        stopws()
        hum.WalkSpeed = player.default_walk
    end
end

local function charload(char)
    char:WaitForChild("Humanoid")
    task.wait(0.1)
    if player.ws_on then startws() else applyws() end
end

if lp.Character then charload(lp.Character) end
track(lp.CharacterAdded:Connect(charload))

local function startfly()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    if config.flymethod == "BodyVelocity" then
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.zero
        bv.Parent = root
        local conn
        conn = RunService.RenderStepped:Connect(function(dt)
            if not config.fly then
                bv:Destroy()
                conn:Disconnect()
                return
            end
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then dir = dir.Unit end
            bv.Velocity = dir * config.flyspeed
        end)
    elseif config.flymethod == "AlignPosition" then
        local attach = Instance.new("Attachment", root)
        local align = Instance.new("AlignPosition")
        align.Mode = Enum.PositionAlignmentMode.OneAttachment
        align.Attachment0 = attach
        align.MaxForce = math.huge
        align.Responsiveness = 50
        align.Position = root.Position
        align.Parent = root
        local conn
        conn = RunService.RenderStepped:Connect(function(dt)
            if not config.fly then
                align:Destroy()
                conn:Disconnect()
                return
            end
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then dir = dir.Unit end
            local target = root.Position + (dir * config.flyspeed * dt)
            align.Position = target
        end)
    else
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:ChangeState(Enum.HumanoidStateType.Swimming)
        local pos = root.Position
        local conn
        conn = RunService.RenderStepped:Connect(function(dt)
            if not config.fly then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                conn:Disconnect()
                return
            end
            root.Velocity = Vector3.new(root.Velocity.X, 0, root.Velocity.Z)
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then dir = dir.Unit end
            local target = pos + (dir * config.flyspeed * dt)
            root.CFrame = root.CFrame:Lerp(CFrame.new(target, target + cam.CFrame.LookVector), config.flysmooth)
            pos = root.Position
        end)
    end
end

local spin_conn
local function spinloop()
    spin_conn = RunService.RenderStepped:Connect(function(dt)
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local part = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
        if not part then return end
        if config.spin then
            if config.spinmethod == "BodyAngularVelocity" then
                local bav = part:FindFirstChild("SpinBAV")
                if not bav then
                    bav = Instance.new("BodyAngularVelocity")
                    bav.Name = "SpinBAV"
                    bav.AngularVelocity = Vector3.new(0, config.spinspeed, 0)
                    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                    bav.Parent = part
                else
                    bav.AngularVelocity = Vector3.new(0, config.spinspeed, 0)
                end
            else
                local angle = math.rad(config.spinspeed) * dt
                part.CFrame = part.CFrame * CFrame.Angles(0, angle, 0)
            end
        else
            local bav = part:FindFirstChild("SpinBAV")
            if bav then bav:Destroy() end
        end
    end)
end
spinloop()

drawfov()

local main_conn = RunService.RenderStepped:Connect(function()
    if shared.randomassistGeneration ~= generation then return end
    livecam()
    if not cam then return end
    if config.fov then
        fovcircle.Visible = true
        drawfov()
    else
        fovcircle.Visible = false
    end
    drawcross()
    loop()
    if aiming and config.aimbot then
        local now = tick()
        local point, char
        if config.stickyaim and aim_target and (now - targettime) < config.stickytime then
            point, char = getstickytarget()
        end
        if not point or not char then
            point, char = gettarget()
            if point and char then
                aim_target = char
                targettime = now
            end
        end
        if point and char then
            shoot(point, char)
        else
            aim_rot = nil
        end
    elseif config.stickyaim and aim_target then
        if tick() - targettime < config.stickytime then
            local hum = aim_target:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local point
                if config.part == "Random" then
                    point = closest_point(aim_target)
                else
                    point = aim_point(aim_target, config.part)
                end
                point = point or aim_point(aim_target, "Head")
                if point and pointinfov(point, 1.35) then
                    shoot(point, aim_target)
                end
            else
                aim_target = nil
            end
        else
            aim_target = nil
            aim_rot = nil
        end
    else
        aim_rot = nil
    end
end)

local function destroy()
    shared.randomassistGeneration = (shared.randomassistGeneration or 0) + 1
    config.fly = false
    config.spin = false
    esp.enabled = false
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(connections)
    if main_conn then
        main_conn:Disconnect()
        main_conn = nil
    end
    if spin_conn then
        spin_conn:Disconnect()
        spin_conn = nil
    end
    pcall(stopws)
    for plr in pairs(esp.objects) do
        pcall(remove, plr)
    end
    local char = lp.Character
    local part = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso"))
    local bav = part and part:FindFirstChild("SpinBAV")
    if bav then
        bav:Destroy()
    end
    fovcircle:Remove()
    chdot:Remove()
    for _, line in pairs(chlines) do
        line:Remove()
    end
    for _, line in pairs(choutline) do
        line:Remove()
    end
end

shared.randomassist = {
    Destroy = destroy,
    Config = config,
    Esp = esp,
    EspControls = esp_controls,
}

local SOURCE = "https://raw.githubusercontent.com/YellowGregs/Spectrum/refs/heads/main/Spectrum.lua"

local body
local remote_url = SOURCE .. "?v=" .. tostring(os.time()) .. tostring(math.random(100000, 999999))
local request_ok, remote_body = pcall(function()
    return game:HttpGet(remote_url, true)
end)
if request_ok and type(remote_body) == "string" and remote_body ~= "" and remote_body ~= "404: Not Found" then
    body = remote_body
end
if not body and type(readfile) == "function" and type(isfile) == "function" and isfile("Spectrum.lua") then
    local local_ok, local_body = pcall(readfile, "Spectrum.lua")
    if local_ok and type(local_body) == "string" and local_body ~= "" then
        body = local_body
    end
end
if not body then
    error("[RandomAssistV1.2] Could not load Spectrum.lua: " .. tostring(remote_body), 0)
end

if shared.Spectrum and type(shared.Spectrum.Destroy) == "function" then
    pcall(shared.Spectrum.Destroy, shared.Spectrum)
end
shared.Spectrum = nil

local chunk, problem = loadstring(body, "Spectrum")
if not chunk then
    error("[RandomAssistV1.2] Could not compile Spectrum.lua: " .. tostring(problem), 0)
end

local run_ok, Library = pcall(chunk)
if not run_ok then
    error("[RandomAssistV1.2] Spectrum failed to load: " .. tostring(Library), 0)
end
Library = Library or shared.Spectrum
if type(Library) ~= "table" or type(Library.Window) ~= "function" then
    error("[RandomAssistV1.2] Library failed to load", 0)
end

local function build_at_least(target)
    local build = tostring(Library.Build or "0")
    local major, minor, patch = string.match(build, "(%d+)%.(%d+)%.(%d+)")
    local want_major, want_minor, want_patch = string.match(target, "(%d+)%.(%d+)%.(%d+)")
    if not major then return false end
    major, minor, patch = tonumber(major), tonumber(minor) or 0, tonumber(patch) or 0
    want_major, want_minor, want_patch = tonumber(want_major) or 0, tonumber(want_minor) or 0, tonumber(want_patch) or 0
    if major ~= want_major then return major > want_major end
    if minor ~= want_minor then return minor > want_minor end
    return patch >= want_patch
end
supports_hidden_bind = build_at_least("1.3.2")

local main = Library:Window("RandomAssist V1.2", { icon = "combat" })
local visual = Library:Window("Visuals", { icon = "eye" })
local player_win = Library:Window("Player", { icon = "user" })
local settings = Library:Window("Settings", { icon = "gear" })

main:section("Aimbot", "target")

main:toggle("Aimbot toggle", false, function(state)
    config.aimbot = state
end, { icon = "target" })

main:dropdown("Aim Mode", {"Hold", "Toggle"}, "Hold", function(picked)
    config.aimmode = picked
    if picked == "Hold" then toggled = false aiming = false end
end, false, "key")

main:dropdown("Aim Method", {"CFrame", "Mouse", "Instant", "Camera"}, "CFrame", function(picked)
    config.aimmethod = picked
    aim_rot = nil
    mouse_damp = 1
    mouse_last_dx, mouse_last_dy = 0, 0
end, false, "move")

main:dropdown("Target Logic", {"TeamBase", "FFA", "Everyone"}, "TeamBase", function(picked)
    config.targetlogic = picked
end, false, "shield")

main:toggle("WallCheck", true, function(state)
    config.wallcheck = state
end, { icon = "lock" })

main:toggle("Sticky Aim", false, function(state)
    config.stickyaim = state
end, { icon = "target" })

main:slider("Sticky Time", 0.1, 2, 0.2, function(val)
    config.stickytime = val
end, 0.1, "clock")

main:slider("Aim Shake", 0, 50, 0, function(val)
    config.aimshake = val
end, 1, "move")

main:slider("Max Distance", 50, 2000, 500, function(val)
    config.maxdist = val
end, 10, "globe")

main:slider("Prediction", 0, 0.5, 0, function(val)
    config.prediction = val
end, 0.01, "move")

main:dropdown("BodyPart", {"Random", "Head", "Chest", "Center", "Legs", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}, "Random", function(picked)
    config.part = picked
end, false, "target")

main:keybind("Aimbot Key", supports_hidden_bind and "MouseButton2" or "MB2", function(key, pressed)
    if pressed then
        if config.aimmode == "Toggle" then
            toggled = not toggled
            aiming = toggled
        elseif config.aimmode == "Hold" then
            aiming = true
        end
    else
        if config.aimmode == "Hold" then
            aiming = false
            toggled = false
        end
    end
end, "key", supports_hidden_bind and { allowHidden = true } or nil)

main:section("Aimbot Smoothing", "sliders")

main:slider("CFrame Smoothness", 0.05, 0.9, 0.53, function(val)
    config.smooth3d = val
end, 0.01, "sliders")

main:slider("Mouse Smoothness", 0.05, 0.9, 0.10, function(val)
    config.smooth2d = val
end, 0.01, "sliders")

main:slider("Mouse Threshold", 10, 200, 16, function(val)
    config.threshold2d = val
end, 1, "sliders")

main:section("Field Of View", "eye")

main:toggle("FOV toggle", true, function(state)
    config.fov = state
end, { icon = "eye" })

main:slider("FOV Size", 10, 180, 48, function(val)
    config.fovangle = val
    drawfov()
end, 1, "globe")

main:slider("FOV Thickness", 1, 10, 2, function(val)
    config.fovthick = val
    fovcircle.Thickness = val
end, 1, "sliders")

main:slider("Transparency", 0, 100, 50, function(val)
    config.fovtrans = val / 100
    fovcircle.Transparency = config.fovtrans
end, 1, "sliders")

main:colorpicker("FOV Color", Color3.fromRGB(255, 255, 255), function(color)
    config.fovcolor = color
    fovcircle.Color = color
end, "palette")

visual:section("Esp", "eye")

esp_controls.toggle = visual:toggle("ESP toggle", false, function(state)
    esp.enabled = state
end, { icon = "eye" })

esp_controls.target = visual:dropdown("Target Logic", {"TeamBase", "FFA", "Everyone"}, "TeamBase", function(picked)
    esp.targetlogic = picked
end, false, "shield")

esp_controls.boxes = visual:toggle("Esp Box", false, function(state)
    esp.boxes = state
end, { icon = "target" })

esp_controls.names = visual:toggle("Names", true, function(state)
    esp.names = state
end, { icon = "user" })

esp_controls.health = visual:toggle("Health", true, function(state)
    esp.health = state
end, { icon = "check" })

esp_controls.tracers = visual:toggle("Tracers", true, function(state)
    esp.tracers = state
end, { icon = "crosshair" })

visual:section("Esp Settings", "sliders")

esp_controls.thickness = visual:slider("Thickness", 1, 10, 1, function(val)
    esp.thickness = val
end, 1, "sliders")

esp_controls.distance = visual:slider("Max Distance", 50, 2000, 300, function(val)
    esp.maxdist = val
end, 10, "globe")

visual:colorpicker("Box Color", Color3.fromRGB(140, 170, 220), function(color)
    esp.boxcolor = color
end, "palette")

visual:colorpicker("Name Color", Color3.fromRGB(220, 220, 220), function(color)
    esp.namecolor = color
end, "palette")

visual:colorpicker("Tracer Color", Color3.fromRGB(140, 170, 220), function(color)
    esp.tracercolor = color
end, "palette")

visual:colorpicker("Health Color", Color3.fromRGB(130, 200, 140), function(color)
    esp.healthcolor = color
end, "palette")

visual:section("Crosshair", "crosshair")

visual:toggle("Crosshair", true, function(state)
    cross.on = state
    drawcross()
end, { icon = "crosshair" })

visual:slider("Crosshair Size", 2, 20, 12, function(val)
    cross.size = val
end, 1, "menu")

visual:slider("Crosshair Gap", 2, 20, 8, function(val)
    cross.gap = val
end, 1, "menu")

visual:slider("Dot Size", 1, 10, 1, function(val)
    cross.dotsize = val
end, 1, "target")

visual:toggle("Outline", false, function(state)
    cross.outline = state
end, { icon = "check" })

visual:colorpicker("Crosshair Color", Color3.fromRGB(255, 255, 255), function(color)
    cross.color = color
end, "palette")

visual:colorpicker("Outline Color", Color3.fromRGB(255, 255, 255), function(color)
    cross.outlinecolor = color
end, "palette")

player_win:section("WalkSpeed", "speed")

player_win:toggle("Enable WalkSpeed", false, function(state)
    player.ws_on = state
    applyws()
end, { icon = "bolt" })

player_win:dropdown("WS Method", player.ws_methods, "Vector", function(picked)
    player.ws_method = picked
    if player.ws_on then startws() end
end, false, "code")

player_win:slider("WalkSpeed Value", 16, 500, 16, function(val)
    player.ws_value = val
end, 1, "arrow")

player_win:section("Fly", "globe")

player_win:toggle("Enable Fly", false, function(state)
    config.fly = state
    if state then startfly() end
end, { icon = "globe" })

player_win:dropdown("Fly Method", {"CFrame", "BodyVelocity", "AlignPosition"}, "CFrame", function(picked)
    config.flymethod = picked
    if config.fly then startfly() end
end, false, "move")

player_win:slider("Fly Speed", 25, 500, 100, function(val)
    config.flyspeed = val
end, 5, "globe")

player_win:slider("Fly Smoothness", 0, 1, 0.3, function(val)
    config.flysmooth = val
end, 0.01, "sliders")

player_win:section("Spinbot", "refresh")

player_win:toggle("Enable Spinbot", false, function(state)
    config.spin = state
end, { icon = "refresh" })

player_win:dropdown("Spin Method", {"CFrame", "BodyAngularVelocity"}, "CFrame", function(picked)
    config.spinmethod = picked
end, false, "move")

player_win:slider("Spin Speed", 10, 360, 30, function(val)
    config.spinspeed = val
end, 1, "refresh")

settings:section("Configuration", "save")

settings:button("Save Config", function()
    Library:SaveConfig("default")
    Library:Notify("RandomAssistV1.2", "Saved default config.", 2, "good")
end, "save")

settings:button("Reset Theme", function()
    Library:Design(Library:GetDesign())
    Library:Notify("RandomAssistV1.2", "Theme reset.", 2, "info")
end, "palette")

if type(Library.SetAutoSave) == "function" and type(Library.GetAutoSave) == "function" then
    settings:toggle("Auto Save Config", true, function(state)
        Library:SetAutoSave(state)
    end, { icon = "save" })

    if Library:GetAutoSave() ~= true then
        Library:SetAutoSave(true)
    end
end

settings:section("UI Customization", "palette", { open = true })

local ui_defaults = Library:GetDesign()

local accent_picker = settings:colorpicker("Accent Color", ui_defaults.accent, function(color)
    Library:Design({ accent = color })
end, "palette", {
    presets = {
        Color3.fromRGB(230, 162, 58),
        Color3.fromRGB(197, 84, 54),
        "#69A9FF",
        "#74C47A",
    },
    recent = true,
    tooltip = "Accent color for the whole UI.",
})

local radius_slider = settings:slider("Corner Radius", 0, 8, ui_defaults.radius or 3, function(val)
    Library:Design({ radius = val })
end, 1, "sliders", { tooltip = "0 = square corners, max 12." })

local font_pick
if type(Library.GetFonts) == "function" and type(Library.SetFont) == "function" then
    local font_choices = {}
    local font_keys = {}
    for _, entry in ipairs(Library:GetFonts()) do
        font_choices[#font_choices + 1] = entry.label
        font_keys[entry.label] = entry.key
    end
    local _, current_font_label = Library:GetFont()
    font_pick = settings:dropdown("Font", font_choices, current_font_label, function(pick)
        local key = font_keys[pick]
        if key then
            Library:SetFont(key)
        end
    end, false, "code", {
        searchable = true,
        tooltip = "Changes every label, button, and tooltip font.",
    })
end

settings:button("Reset UI theme", function()
    Library:Design(ui_defaults)
    if accent_picker then accent_picker:Set(ui_defaults.accent, true) end
    if radius_slider then radius_slider:Set(ui_defaults.radius or 3) end
    if font_pick and type(Library.SetFont) == "function" then
        Library:SetFont("spectrum")
        font_pick:Set("Spectrum")
    end
    Library:Notify("RandomAssistV1.2", "Theme reset to defaults.", 2, "info")
end, "refresh", { tooltip = "Restores default colors, radius, and font." })

settings:section("Feature List", "list", { open = true })

local feature_list_toggle = settings:toggle("Show feature list", true, function(state)
    Library:SetFeatureListVisible(state)
end, { icon = "list", tooltip = "Lists every active control." })

local function show_feature_list()
    if type(Library.SetFeatureListVisible) == "function" then
        Library:SetFeatureListVisible(true)
    end
    if feature_list_toggle then
        feature_list_toggle:Set(true)
    end
end

show_feature_list()

local feature_list_all
if type(Library.SetFeatureListAll) == "function" then
    feature_list_all = settings:toggle("List every active component", false, function(state)
        Library:SetFeatureListAll(state)
    end, { icon = "list", tooltip = "Includes every compatible active control; off toggles and empty rows stay out." })
end

local feature_list_rgb
if type(Library.SetFeatureListRGB) == "function" then
    feature_list_rgb = settings:toggle("Rainbow feature list", false, function(state)
        Library:SetFeatureListRGB(state)
    end, { icon = "palette", tooltip = "Scrolls a rainbow gradient across the feature labels and rail." })
end

settings:button("Reset feature list", function()
    Library:SetFeatureListVisible(true)
    if feature_list_toggle then feature_list_toggle:Set(true) end
    if feature_list_all then
        Library:SetFeatureListAll(false)
        feature_list_all:Set(false)
    end
    if feature_list_rgb then
        Library:SetFeatureListRGB(false)
        feature_list_rgb:Set(false)
    end
end, "refresh", { variant = "secondary" })

settings:section("Menu Keybind", "key", { open = true })

local default_menu_key = "RightControl+LeftShift"
local menu_bind
menu_bind = settings:keybind("Open/Close UI", Library:GetToggleKey() or default_menu_key, nil, "key", {
    combo = true,
    allowMouse = false,
    resetKey = default_menu_key,
    tooltip = "Click, then hold the key combo.",
    onChange = function(key)
        if not key or key == "" then
            Library:SetToggleKey(default_menu_key)
            if menu_bind then menu_bind:Set(default_menu_key) end
            return
        end
        if key ~= Library:GetToggleKey() then
            Library:SetToggleKey(key)
            Library:Notify("RandomAssistV1.2", "Menu key set to: " .. key, 2, "info")
        end
    end,
})

settings:button("Reset menu key to default", function()
    Library:SetToggleKey(default_menu_key)
    if menu_bind then menu_bind:Set(default_menu_key) end
    Library:Notify("RandomAssistV1.2", "Menu key reset.", 2, "info")
end, "refresh", { variant = "secondary" })

settings:section("Mobile", "menu")

if Library:IsMobile() then
    settings:label("Touch device detected - launcher button recommended.")
else
    settings:label("Toggle the floating launcher to test on desktop.")
end

local mobile_toggle
mobile_toggle = settings:toggle("Mobile Button", Library:GetMobileButton() and true or false, function(state)
    local mounted = Library:SetMobileButton(state)
    if mobile_toggle then mobile_toggle:Set(mounted and true or false) end
end, { icon = "menu", tooltip = "Floating button that opens/closes the UI." })

settings:section("Watermark", "info")

local watermark_toggle
local watermark_box
watermark_toggle = settings:toggle("Show Watermark", false, function(state)
    if state then
        local text = watermark_box and watermark_box:Get() or "RandomAssist V1.2"
        Library:SetWatermark(text ~= "" and text or "RandomAssist V1.2")
    else
        Library:SetWatermarkVisible(false)
    end
end, { icon = "info", tooltip = "Card in the top-left corner." })

watermark_box = settings:textbox("Watermark text", "RandomAssist V1.2", function(text)
    if watermark_toggle and watermark_toggle:Get() then
        Library:SetWatermark(text ~= "" and text or "RandomAssist V1.2")
    end
end, "code", { placeholder = "RandomAssist V1.2" })

settings:section("Credits", "info", { open = true })
settings:label("made by AdvanceFalling Team.")
settings:label("devs: YellowGreg, WspBoy12, MMSVon, ShadowClark, Frostbite.")
Library:Notify("RandomAssistV1.2", "Loaded successfully.", 3, "good")

show_feature_list()
task.delay(0.5, show_feature_list)
task.delay(2, show_feature_list)
sync_esp()
task.delay(0.5, sync_esp)
task.delay(2, sync_esp)
