local Players, RunService, UIS, Lighting, TS, TeleportService = 
	game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), 
	game:GetService("Lighting"), game:GetService("TweenService"), game:GetService("TeleportService")

local plr = Players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")
if pgui:FindFirstChild("CommandUI") then pgui.CommandUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "CommandUI", false, true, 999
gui.Parent = pgui

-- Main Floating Bar (Modern Slate Carbon)
local main = Instance.new("Frame")
main.Size, main.Position = UDim2.new(0, 430, 0, 52), UDim2.new(0, 24, 1, -76)
main.BackgroundColor3, main.BorderSizePixel = Color3.fromRGB(18, 19, 26), 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local mStroke = Instance.new("UIStroke", main)
mStroke.Color, mStroke.Thickness = Color3.fromRGB(52, 56, 76), 1.5

-- Subtle Top Accent Line
local topAccent = Instance.new("Frame", main)
topAccent.Size, topAccent.Position, topAccent.BorderSizePixel = UDim2.new(0.4, 0, 0, 2), UDim2.new(0.3, 0, 0, 0), 0
topAccent.BackgroundColor3 = Color3.fromRGB(99, 102, 241)
Instance.new("UICorner", topAccent).CornerRadius = UDim.new(1, 0)

-- Left Terminal Pill
local pill = Instance.new("TextLabel", main)
pill.Size, pill.Position, pill.BackgroundColor3 = UDim2.new(0, 34, 0, 34), UDim2.new(0, 9, 0.5, -17), Color3.fromRGB(28, 31, 44)
pill.Text, pill.TextColor3, pill.Font, pill.TextSize = "⌘", Color3.fromRGB(129, 140, 248), Enum.Font.GothamBold, 16
Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 9)
Instance.new("UIStroke", pill).Color = Color3.fromRGB(45, 50, 72)

-- Command Input Box
local box = Instance.new("TextBox", main)
box.Size, box.Position, box.BackgroundTransparency = UDim2.new(1, -162, 1, -10), UDim2.new(0, 52, 0, 5), 1
box.TextColor3, box.PlaceholderColor3, box.PlaceholderText = Color3.fromRGB(244, 246, 255), Color3.fromRGB(115, 122, 148), "Search 40+ commands (';')..."
box.Text, box.TextSize, box.Font, box.TextXAlignment, box.ClearTextOnFocus = "", 14, Enum.Font.GothamMedium, Enum.TextXAlignment.Left, false

-- Action Buttons
local function makeIconBtn(offsetX, bg, fg, txt)
	local b = Instance.new("TextButton", main)
	b.Size, b.Position, b.BackgroundColor3 = UDim2.new(0, 30, 0, 30), UDim2.new(1, offsetX, 0.5, -15), bg
	b.TextColor3, b.Text, b.Font, b.TextSize, b.BorderSizePixel = fg, txt, Enum.Font.GothamBold, 13, 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	b.MouseEnter:Connect(function() TS:Create(b, TweenInfo.new(0.15), {BackgroundTransparency = 0.2}):Play() end)
	b.MouseLeave:Connect(function() TS:Create(b, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play() end)
	return b
end

local runBtn = makeIconBtn(-106, Color3.fromRGB(79, 70, 229), Color3.new(1, 1, 1), "▶")
local minBtn = makeIconBtn(-72, Color3.fromRGB(32, 35, 48), Color3.fromRGB(180, 186, 210), "—")
local closeBtn = makeIconBtn(-38, Color3.fromRGB(48, 28, 34), Color3.fromRGB(248, 113, 113), "✕")

-- Toast Notification
local note = Instance.new("TextLabel", gui)
note.Size, note.Position, note.BackgroundColor3 = UDim2.new(0, 430, 0, 32), UDim2.new(0, 24, 1, -114), Color3.fromRGB(22, 24, 34)
note.BackgroundTransparency, note.TextTransparency, note.TextSize, note.Font, note.TextXAlignment = 1, 1, 13, Enum.Font.GothamBold, Enum.TextXAlignment.Left
Instance.new("UIPadding", note).PaddingLeft = UDim.new(0, 14)
Instance.new("UICorner", note).CornerRadius = UDim.new(0, 10)
local nStroke = Instance.new("UIStroke", note)
nStroke.Color, nStroke.Transparency = Color3.fromRGB(52, 211, 153), 1

local noteTask
local function notify(msg, err)
	if noteTask then task.cancel(noteTask) end
	local col = err and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(52, 211, 153)
	note.Text, note.TextColor3, nStroke.Color = msg, col, col
	note.BackgroundTransparency, note.TextTransparency, nStroke.Transparency = 0.05, 0, 0.2
	noteTask = task.delay(2.8, function()
		TS:Create(note, TweenInfo.new(0.3), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
		TS:Create(nStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
	end)
end

-- Command Palette Dropdown
local list = Instance.new("ScrollingFrame", gui)
list.Size, list.Position = UDim2.new(0, 430, 0, 280), UDim2.new(0, 24, 1, -364)
list.BackgroundColor3, list.BorderSizePixel = Color3.fromRGB(18, 19, 26), 0
list.Visible, list.AutomaticCanvasSize, list.CanvasSize, list.ScrollBarThickness = false, Enum.AutomaticSize.Y, UDim2.new(), 3
list.ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241)
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", list).Color = Color3.fromRGB(48, 52, 72)
Instance.new("UIListLayout", list).Padding = UDim.new(0, 6)
local pad = Instance.new("UIPadding", list)
pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)

-- Color Palette for Categories
local C_HP  = Color3.fromRGB(52, 211, 153)  -- Health / Survival
local C_MOV = Color3.fromRGB(96, 165, 250)  -- Movement
local C_PHY = Color3.fromRGB(167, 139, 250) -- Physics / Body
local C_TP  = Color3.fromRGB(251, 191, 36)  -- Teleport / Waypoints
local C_VIS = Color3.fromRGB(244, 114, 182) -- Visuals / Camera
local C_ENV = Color3.fromRGB(56, 189, 248)  -- World / Lighting
local C_UTL = Color3.fromRGB(148, 163, 184) -- Utility

local cmds = {
	-- Survival & Health
	{"antifling / unantifling", "antifling", "Auto-recover & teleport back if flung", C_HP},
	{"god / ungod", "god", "Immortality + anti-ragdoll", C_HP},
	{"hp (num)", "hp 1000000", "Set custom max health", C_HP},
	{"heal", "heal", "Restore health to max", C_HP},
	{"ff / unff", "ff", "Toggle visible ForceField", C_HP},
	{"antivoid / unantivoid", "antivoid", "Save self from falling into void", C_HP},
	{"antiafk", "antiafk", "Prevent idle kick", C_HP},
	
	-- Movement
	{"fly (spd) / unfly", "fly 75", "Flight (WASD + Space/Ctrl)", C_MOV},
	{"vfly (spd) / unvfly", "vfly 90", "Vehicle/Seat flight mode", C_MOV},
	{"speed (num)", "speed 65", "Set walk speed (default 16)", C_MOV},
	{"jumppower (num)", "jumppower 120", "Set jump power (default 50)", C_MOV},
	{"infjump / uninfjump", "infjump", "Jump infinitely in mid-air", C_MOV},
	{"airwalk / unairwalk", "airwalk", "Walk on invisible air platform", C_MOV},
	{"swim / unswim", "swim", "Swim in mid-air", C_MOV},
	{"clicktp / unclicktp", "clicktp", "Ctrl + Click to teleport", C_MOV},
	{"walltp / unwalltp", "walltp", "Ctrl + Right-Click to TP through walls", C_MOV},
	{"dash (dist)", "dash 35", "Dash forward instantly", C_MOV},

	-- Physics & Body
	{"noclip / clip", "noclip", "Walk through walls", C_PHY},
	{"spin (spd) / unspin", "spin 25", "Spin character continuously", C_PHY},
	{"fling / unfling", "fling", "High-velocity spin physics", C_PHY},
	{"freeze / unfreeze", "freeze", "Anchor / unanchor character", C_PHY},
	{"invisible / visible", "invisible", "Toggle local transparency", C_PHY},
	{"hipheight (num)", "hipheight 5", "Adjust height off ground", C_PHY},
	{"noanim / anim", "noanim", "Disable / enable animations", C_PHY},
	{"ragdoll / stand", "ragdoll", "Toggle PlatformStand state", C_PHY},
	{"sit / lay", "sit", "Force sit or lie flat", C_PHY},
	{"reset", "reset", "Respawn your character", C_PHY},

	-- Teleport & Waypoints
	{"tp (player)", "tp ", "Teleport to a player", C_TP},
	{"goto (x y z)", "goto 0 50 0", "Teleport to coordinates", C_TP},
	{"setwp (name)", "setwp base", "Save current position waypoint", C_TP},
	{"wp (name)", "wp base", "Teleport to saved waypoint", C_TP},
	{"back", "back", "Return to pre-teleport spot", C_TP},
	{"pos", "pos", "Show & copy current XYZ coords", C_TP},

	-- Visuals & Camera
	{"esp / unesp", "esp", "Highlight all players", C_VIS},
	{"chams / unchams", "chams", "See-through neon player outlines", C_VIS},
	{"view (player) / unview", "view ", "Spectate another player", C_VIS},
	{"freecam / unfreecam", "freecam", "Detach camera (WASD + Q/E)", C_VIS},
	{"fov (num)", "fov 100", "Camera field of view (30-120)", C_VIS},
	{"maxzoom (num)", "maxzoom 500", "Unlock camera zoom distance", C_VIS},
	{"fullbright / unfullbright", "fullbright", "See clearly in dark areas", C_VIS},
	{"nofog", "nofog", "Remove atmospheric fog", C_VIS},

	-- World & Lighting
	{"gravity (num)", "gravity 50", "World gravity (default 196.2)", C_ENV},
	{"time (0-24)", "time 14", "Set local time of day", C_ENV},
	{"day / night", "day", "Quick switch noon or midnight", C_ENV},
	{"lowgfx / unlowgfx", "lowgfx", "Toggle FPS boost (textures/FX)", C_ENV},
	{"shadows (on/off)", "shadows off", "Toggle global shadows", C_ENV},
	{"xray / unxray", "xray", "Make walls semi-transparent", C_ENV},

	-- Utility
	{"btools", "btools", "Give classic build tools", C_UTL},
	{"rejoin", "rejoin", "Rejoin current server", C_UTL},
	{"players", "players", "Notify current player count", C_UTL},
	{"clear", "clear", "Reset all active effects", C_UTL}
}

local itemButtons = {}
for _, d in ipairs(cmds) do
	local b = Instance.new("TextButton", list)
	b.Size, b.BackgroundColor3, b.BorderSizePixel = UDim2.new(1, 0, 0, 32), Color3.fromRGB(25, 27, 37), 0
	b.Text, b.AutoButtonColor = "", false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local badge = Instance.new("TextLabel", b)
	badge.Size, badge.Position, badge.BackgroundColor3 = UDim2.new(0, 165, 0, 22), UDim2.new(0, 6, 0.5, -11), Color3.fromRGB(34, 37, 52)
	badge.Text, badge.TextColor3, badge.Font, badge.TextSize = d[1], d[4], Enum.Font.GothamBold, 11
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

	local desc = Instance.new("TextLabel", b)
	desc.Size, desc.Position, desc.BackgroundTransparency = UDim2.new(1, -182, 1, 0), UDim2.new(0, 178, 0, 0), 1
	desc.Text, desc.TextColor3, desc.Font, desc.TextSize, desc.TextXAlignment = d[3], Color3.fromRGB(185, 192, 215), Enum.Font.Gotham, 12, Enum.TextXAlignment.Left

	b.MouseEnter:Connect(function() TS:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(36, 40, 56)}):Play() end)
b.MouseLeave:Connect(function() TS:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(25, 27, 37)}):Play() end)
b.MouseButton1Click:Connect(function() box.Text = d[2] box:CaptureFocus() end)
table.insert(itemButtons, {btn = b, key = string.lower(d[1] .. " " .. d[3])})
end
-- Drag, Minimize & Search Logic
local dragging, dragStart, startPos, minimized, hov, foc = false, nil, nil, false, false, false
local function updLayout()
list.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset, main.Position.Y.Scale, main.Position.Y.Offset - 288)
note.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset, main.Position.Y.Scale, main.Position.Y.Offset - 40)
list.Visible = (not minimized) and (hov or foc)
end
main.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging, dragStart, startPos = true, i.Position, main.Position end end)
UIS.InputChanged:Connect(function(i)
if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
local d = i.Position - dragStart
main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
updLayout()
end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
minBtn.MouseButton1Click:Connect(function()
minimized = not minimized
box.Visible, runBtn.Visible = not minimized, not minimized
minBtn.Text = minimized and "+" or "—"
TS:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {Size = minimized and UDim2.new(0, 130, 0, 52) or UDim2.new(0, 430, 0, 52)}):Play()
updLayout()
end)
box:GetPropertyChangedSignal("Text"):Connect(function()
local q = string.lower(box.Text)
for _, it in ipairs(itemButtons) do it.btn.Visible = (q == "" or string.find(it.key, q, 1, true) ~= nil) end
end)
main.MouseEnter:Connect(function() hov = true updLayout() end) main.MouseLeave:Connect(function() hov = false updLayout() end)
list.MouseEnter:Connect(function() hov = true updLayout() end) list.MouseLeave:Connect(function() hov = false updLayout() end)
box.Focused:Connect(function() foc = true updLayout() TS:Create(mStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(129, 140, 248)}):Play() end)
box.FocusLost:Connect(function() task.wait(0.1) foc = false updLayout() TS:Create(mStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(52, 56, 76)}):Play() end)
UIS.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.Semicolon and not minimized then task.wait() box:CaptureFocus() end end)
-- State & Connection Manager
local st = {
	antivoid = false, antifling = false,
	freecam = false, fullbright = false, xray = false, hp = nil, spd = 75,
	waypoints = {}, lastPos = nil, safePos = nil, airPart = nil, origLighting = {}, xrayParts = {}, origGfx = nil
}
local con = {}
local function disc(k) if con[k] then con[k]:Disconnect() con[k] = nil end end
local function findPlayer(q)
q = string.lower(q)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= plr and (string.sub(string.lower(p.Name), 1, #q) == q or string.sub(string.lower(p.DisplayName), 1, #q) == q) then return p end
end
end
-- God Mode
local function applyGod(c)
if not c or not st.god then return end
local h = c:WaitForChild("Humanoid", 5)
if not h then return end
local t = st.hp or math.huge
h.MaxHealth, h.Health = t, t
h:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
if not c:FindFirstChild("GodFF") then
local ff = Instance.new("ForceField", c)
ff.Name, ff.Visible = "GodFF", false
end
disc("godHp")
con.godHp = h.HealthChanged:Connect(function(v) if st.god and v < t then h.MaxHealth, h.Health = t, t end end)
end
local function setGod(on)
st.god = on disc("godLoop") disc("godHp")
local c = plr.Character
if on then
if c then applyGod(c) end
con.godLoop = RunService.Heartbeat:Connect(function()
local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
if h then local t = st.hp or math.huge h.MaxHealth, h.Health = t, t h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end
end)
notify("God Mode: ENABLED")
else
if c then
local h = c:FindFirstChildOfClass("Humanoid")
if h then
h:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
h.MaxHealth, h.Health = 100, 100
end
if c:FindFirstChild("GodFF") then c.GodFF:Destroy() end
end
notify("God Mode: DISABLED")
end
end
-- Flight & Vehicle Flight
local function stopFly()
st.fly, st.vfly = false, false
disc("flyLoop")
local c = plr.Character
local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
if h then h.PlatformStand = false end
if r then for _, n in ipairs({"FlyAtt", "FlyLV", "FlyAO"}) do if r:FindFirstChild(n) then r[n]:Destroy() end end end
end
local function startFly(spd, vehicleMode)
stopFly()
local c = plr.Character
local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
if not r or not h then notify("Character not found!", true) return end
st.fly, st.vfly, st.spd = not vehicleMode, vehicleMode, spd or 75
if not vehicleMode then h.PlatformStand = true end
local att = Instance.new("Attachment", r) att.Name = "FlyAtt"
local lv = Instance.new("LinearVelocity", r) lv.Name, lv.Attachment0, lv.MaxForce = "FlyLV", att, math.huge
local ao = Instance.new("AlignOrientation", r) ao.Name, ao.Attachment0, ao.Mode, ao.MaxTorque, ao.Responsiveness = "FlyAO", att, Enum.OrientationAlignmentMode.OneAttachment, math.huge, 200
con.flyLoop = RunService.RenderStepped:Connect(function()
if (not st.fly and not st.vfly) or not r.Parent then stopFly() return end
local cam, dir = workspace.CurrentCamera, Vector3.zero
if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
lv.VectorVelocity, ao.CFrame = (dir.Magnitude > 0 and dir.Unit or Vector3.zero) * st.spd, cam.CFrame
end)
notify((vehicleMode and "Vehicle Flight: ON (" or "Flight: ON (") .. "Speed " .. st.spd .. ")")
end
-- ESP & Chams (Auto-updates for new/respawning players)
local function applyHighlight(p)
if p == plr or not p.Character then return end
local old = p.Character:FindFirstChild("CmdESP")
if old then old:Destroy() end
if st.esp or st.chams then
local hl = Instance.new("Highlight", p.Character)
hl.Name = "CmdESP"
hl.FillColor = st.chams and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(129, 140, 248)
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = st.chams and 0.25 or 0.5
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
end
end
local function refreshAllHighlights()
for _, p in ipairs(Players:GetPlayers()) do applyHighlight(p) end
end
for _, p in ipairs(Players:GetPlayers()) do
p.CharacterAdded:Connect(function() task.wait(0.2) applyHighlight(p) end)
end
Players.PlayerAdded:Connect(function(p)
p.CharacterAdded:Connect(function() task.wait(0.2) applyHighlight(p) end)
end)
-- Freecam
local fcPos, fcRot = Vector3.zero, Vector2.zero
local function setFreecam(on)
st.freecam = on
disc("fcLoop")
local cam = workspace.CurrentCamera
local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if on then
fcPos = cam.CFrame.Position
local rx, ry = cam.CFrame:ToEulerAnglesYXZ()
fcRot = Vector2.new(rx, ry)
if r then r.Anchored = true end
cam.CameraType = Enum.CameraType.Scriptable
con.fcLoop = RunService.RenderStepped:Connect(function(dt)
local delta = UIS:GetMouseDelta()
if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
fcRot = Vector2.new(math.clamp(fcRot.X - delta.Y * 0.004, -1.5, 1.5), fcRot.Y - delta.X * 0.004)
else
UIS.MouseBehavior = Enum.MouseBehavior.Default
end
local cf = CFrame.new(fcPos) * CFrame.Angles(0, fcRot.Y, 0) * CFrame.Angles(fcRot.X, 0, 0)
local move = Vector3.zero
if UIS:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.E) then move += Vector3.yAxis end
if UIS:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.yAxis end
local mult = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 140 or 55
if move.Magnitude > 0 then fcPos += move.Unit * mult * dt end
cam.CFrame = CFrame.new(fcPos) * CFrame.Angles(0, fcRot.Y, 0) * CFrame.Angles(fcRot.X, 0, 0)
end)
notify("Freecam: ON (Hold Right-Click to look)")
else
UIS.MouseBehavior = Enum.MouseBehavior.Default
if r then r.Anchored = false end
cam.CameraType = Enum.CameraType.Custom
notify("Freecam: OFF")
end
end
-- Airwalk
local function setAirwalk(on)
st.airwalk = on
disc("airLoop")
if st.airPart then st.airPart:Destroy() st.airPart = nil end
if on then
local p = Instance.new("Part", workspace)
p.Name, p.Size, p.Anchored, p.Transparency, p.Material = "CmdAirwalk", Vector3.new(12, 1, 12), true, 0.75, Enum.Material.ForceField
p.Color = Color3.fromRGB(99, 102, 241)
st.airPart = p
con.airLoop = RunService.Heartbeat:Connect(function()
local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if r and st.airPart then
local yOffset = UIS:IsKeyDown(Enum.KeyCode.LeftControl) and -4.2 or -3.5
st.airPart.CFrame = CFrame.new(r.Position.X, r.Position.Y + yOffset, r.Position.Z)
end
end)
notify("Airwalk: ON (Hold Ctrl to descend)")
else
notify("Airwalk: OFF")
end
end
-- Fullbright & X-Ray
local function setFullbright(on)
st.fullbright = on
disc("fbLoop")
if on then
st.origLighting = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, Ambient = Lighting.Ambient}
con.fbLoop = RunService.RenderStepped:Connect(function()
Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.Ambient = 2, 14, 100000, Color3.fromRGB(178, 178, 178)
end)
notify("Fullbright: ON")
else
if st.origLighting.Brightness then
Lighting.Brightness = st.origLighting.Brightness
Lighting.ClockTime = st.origLighting.ClockTime
Lighting.FogEnd = st.origLighting.FogEnd
Lighting.Ambient = st.origLighting.Ambient
end
notify("Fullbright: OFF")
end
end
local function setXray(on)
st.xray = on
if on then
st.xrayParts = {}
for _, o in ipairs(workspace:GetDescendants()) do
if o:IsA("BasePart") and not o:IsDescendantOf(plr.Character or workspace) and o.Transparency < 0.5 then
st.xrayParts[o] = o.LocalTransparencyModifier
o.LocalTransparencyModifier = 0.7
end
end
notify("X-Ray: ON")
else
for part, orig in pairs(st.xrayParts) do
if part and part.Parent then part.LocalTransparencyModifier = orig end
end
st.xrayParts = {}
notify("X-Ray: OFF")
end
end
-- Respawn Persistence
plr.CharacterAdded:Connect(function(c)
if st.god then applyGod(c) end
if st.swim then
local h = c:WaitForChild("Humanoid", 5)
if h then h:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false) h:ChangeState(Enum.HumanoidStateType.Swimming) end
end
end)
-- Anti-Fling Detection & Auto-Recovery (Ignores Normal Falling)
local function setAntifling(on)
	st.antifling = on
	disc("flingDetectLoop")
	st.safePos = nil
	if on then
		local cooldown = 0
		con.flingDetectLoop = RunService.Stepped:Connect(function()
			local c = plr.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if not r or not h or st.fly or st.vfly or con.spinLoop then return end

			-- Briefly keep velocity zeroed right after a recovery teleport
			if tick() < cooldown then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then
						p.AssemblyLinearVelocity = Vector3.zero
						p.AssemblyAngularVelocity = Vector3.zero
					end
				end
				return
			end

			local vel = r.AssemblyLinearVelocity
			local horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude -- Sideways speed only
			local upwardSpeed = vel.Y -- Positive = launched up, Negative = falling down
			local angVel = r.AssemblyAngularVelocity.Magnitude
			local maxHoriz = math.max(h.WalkSpeed * 2.2, 85)

			-- Trigger ONLY on extreme sideways launch, upward launch, or violent spin (ignores downward falling!)
			if horizSpeed > maxHoriz or upwardSpeed > 75 or angVel > 22 then
				if st.safePos then
					for _, p in ipairs(c:GetDescendants()) do
						if p:IsA("BasePart") then
							p.AssemblyLinearVelocity = Vector3.zero
							p.AssemblyAngularVelocity = Vector3.zero
						end
					end
					r.CFrame = st.safePos
					st.safePos = nil
					cooldown = tick() + 0.25
					notify("Fling detected! Teleported back & cleared save point.")
				end
			else
				-- Only save safe position when standing on solid ground
				if h.FloorMaterial ~= Enum.Material.Air and horizSpeed < 55 then
					st.safePos = r.CFrame
				end
			end
		end)
		notify("Anti-Fling: ON")
	else
		notify("Anti-Fling: OFF")
	end
end



-- Low GFX Toggle
local function setLowGfx(on)
	if on then
		if st.origGfx then notify("Low GFX is already ON") return end
		st.origGfx = {
			shadows = Lighting.GlobalShadows,
			parts = {},
			fx = {}
		}
		Lighting.GlobalShadows = false
		for _, o in ipairs(workspace:GetDescendants()) do
			if o:IsA("BasePart") then
				st.origGfx.parts[o] = {o.Material, o.Reflectance}
				o.Material, o.Reflectance = Enum.Material.SmoothPlastic, 0
			elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Fire") or o:IsA("Smoke") then
				st.origGfx.fx[o] = o.Enabled
				o.Enabled = false
			end
		end
		notify("Low GFX: ON")
	else
		if not st.origGfx then notify("Low GFX is already OFF") return end
		Lighting.GlobalShadows = st.origGfx.shadows
		for part, data in pairs(st.origGfx.parts) do
			if part and part.Parent then
				part.Material, part.Reflectance = data[1], data[2]
			end
		end
		for fx, wasEnabled in pairs(st.origGfx.fx) do
			if fx and fx.Parent then
				fx.Enabled = wasEnabled
			end
		end
		st.origGfx = nil
		notify("Low GFX: OFF (Restored)")
	end
end

-- Cleanup All Function
local function cleanupAll()
setGod(false)
stopFly()
setFreecam(false)
setAirwalk(false)
setFullbright(false)
setXray(false)
setAntifling(false)
setLowGfx(false)
st.esp, st.chams, st.infjump, st.swim, st.clicktp, st.antivoid = false, false, false, false, false, false
refreshAllHighlights()
for k in pairs(con) do disc(k) end
local c = plr.Character
local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
if r then r.Anchored = false end
if h then h.PlatformStand = false h.Sit = false end
workspace.CurrentCamera.CameraSubject = h
end
closeBtn.MouseButton1Click:Connect(function()
cleanupAll()
gui:Destroy()
end)
-- Command Execution Engine
local function runCmd(raw)
local clean = string.lower(string.gsub(raw, "^%s*(.-)%s*$", "%1"))
if clean == "" then return end
local args = {}
for w in string.gmatch(clean, "%S+") do table.insert(args, w) end
local cmd = table.remove(args, 1) or ""
local arg1 = args[1] or ""
local num = tonumber(arg1)
local c = plr.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
local h = c and c:FindFirstChildOfClass("Humanoid")
-- Survival & Health
if cmd == "god" then setGod(true)
elseif cmd == "ungod" then setGod(false)
elseif cmd == "hp" and num and h then st.hp, h.MaxHealth, h.Health = num, num, num notify("Max Health: " .. num)
elseif cmd == "heal" and h then h.Health = h.MaxHealth notify("Healed to full")
elseif cmd == "ff" and c then
if not c:FindFirstChild("CmdFF") then local f = Instance.new("ForceField", c) f.Name = "CmdFF" end
notify("ForceField: ON")
elseif cmd == "unff" and c then
if c:FindFirstChild("CmdFF") then c.CmdFF:Destroy() end
notify("ForceField: OFF")
elseif cmd == "antivoid" then
disc("voidLoop")
st.antivoid = true
con.voidLoop = RunService.Heartbeat:Connect(function()
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if root and root.Position.Y < workspace.FallenPartsDestroyHeight + 25 then
root.Velocity = Vector3.zero
root.CFrame = st.lastPos or CFrame.new(root.Position.X, 100, root.Position.Z)
notify("Saved from void!")
end
end)
notify("Anti-Void: ON")
elseif cmd == "unantivoid" then disc("voidLoop") st.antivoid = false notify("Anti-Void: OFF")
elseif cmd == "antiafk" then
disc("afkLoop")
con.afkLoop = plr.Idled:Connect(function()
game:GetService("VirtualUser"):CaptureController()
game:GetService("VirtualUser"):ClickButton2(Vector2.new())
end)
notify("Anti-AFK: ENABLED")
elseif cmd == "antifling" then setAntifling(true) 
	elseif cmd == "unantifling" then setAntifling(false)
-- Movement
elseif cmd == "fly" then startFly(num or 75, false)
elseif cmd == "unfly" or cmd == "unvfly" then stopFly() notify("Flight: OFF")
elseif cmd == "vfly" then startFly(num or 90, true)
elseif cmd == "speed" and num and h then h.WalkSpeed = num notify("WalkSpeed: " .. num)
elseif cmd == "jumppower" and num and h then h.UseJumpPower, h.JumpPower = true, num notify("JumpPower: " .. num)
elseif cmd == "infjump" then
disc("jumpLoop")
st.infjump = true
con.jumpLoop = UIS.JumpRequest:Connect(function()
local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
notify("Infinite Jump: ON")
elseif cmd == "uninfjump" then disc("jumpLoop") st.infjump = false notify("Infinite Jump: OFF")
elseif cmd == "airwalk" then setAirwalk(true)
elseif cmd == "unairwalk" then setAirwalk(false)
elseif cmd == "swim" and h then
st.swim = true
h:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
h:ChangeState(Enum.HumanoidStateType.Swimming)
notify("Air Swim: ON")
elseif cmd == "unswim" and h then
st.swim = false
h:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
h:ChangeState(Enum.HumanoidStateType.Running)
notify("Air Swim: OFF")
elseif cmd == "clicktp" then
disc("ctpLoop")
st.clicktp = true
con.ctpLoop = UIS.InputBegan:Connect(function(i, gp)
if not gp and i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
local hit = plr:GetMouse().Hit
if root and hit then
st.lastPos = root.CFrame
root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
end
end
end)
notify("Click-TP: ON (Hold Ctrl + Click)")
elseif cmd == "unclicktp" then disc("ctpLoop") st.clicktp = false notify("Click-TP: OFF")
					elseif cmd == "walltp" then
		disc("wallTpLoop")
		con.wallTpLoop = UIS.InputBegan:Connect(function(i, gp)
			if not gp and i.UserInputType == Enum.UserInputType.MouseButton2 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
				local c = plr.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if not r then return end

				local cam = workspace.CurrentCamera
				local mousePos = UIS:GetMouseLocation()
				local unitRay = cam:ViewportPointToRay(mousePos.X, mousePos.Y)

				local params = RaycastParams.new()
				params.FilterDescendantsInstances = {c}
				params.FilterType = Enum.RaycastFilterType.Exclude

				local hit = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, params)
				if hit and hit.Instance then
					st.lastPos = r.CFrame
					local wall = hit.Instance

					-- Check if it's an actual wall (vertical face AND taller than 3.5 studs, not a floor/step)
					local isWall = math.abs(hit.Normal.Y) < 0.25 and wall:IsA("BasePart") and wall.Size.Y > 3.5

					if not isWall then
						-- Floor, step, or roof: always place safely on top
						r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.5, 0)) * r.CFrame.Rotation
						return
					end

					-- Step horizontally ONLY until we exit this single wall part
					local flatDir = Vector3.new(unitRay.Direction.X, 0, unitRay.Direction.Z)
					flatDir = (flatDir.Magnitude > 0.01) and flatDir.Unit or r.CFrame.LookVector

					-- Keep Y at your current standing height so you stay level with the floor
					local startPos = Vector3.new(hit.Position.X, math.max(hit.Position.Y, r.Position.Y), hit.Position.Z)

					-- Only check collision against the ONE wall part you clicked
					local wallOnlyOverlap = OverlapParams.new()
					wallOnlyOverlap.FilterDescendantsInstances = {wall}
					wallOnlyOverlap.FilterType = Enum.RaycastFilterType.Include

					local finalPos = nil
					for dist = 1, 35, 1 do
						local checkPos = startPos + flatDir * dist
						local stillInWall = workspace:GetPartBoundsInRadius(checkPos, 1.5, wallOnlyOverlap)
						if #stillInWall == 0 then
							finalPos = checkPos + flatDir * 1.5
							break
						end
					end

					if finalPos then
						r.CFrame = CFrame.new(finalPos) * r.CFrame.Rotation
						notify("Phased through " .. wall.Name)
					else
						notify("Wall too thick!", true)
					end
				end
			end
		end)
		notify("Wall Click-TP: ON (Hold Ctrl + Right-Click)")

elseif cmd == "dash" and r then
local dist = num or 35
st.lastPos = r.CFrame
r.CFrame = r.CFrame * CFrame.new(0, 0, -dist)
notify("Dashed " .. dist .. " studs")
-- Physics & Body
elseif cmd == "noclip" then
disc("noclipLoop")
st.noclip = true
con.noclipLoop = RunService.Stepped:Connect(function()
if plr.Character then
for _, p in ipairs(plr.Character:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = false end
end
end
end)
notify("Noclip: ON")
elseif cmd == "clip" then
disc("noclipLoop")
st.noclip = false
if c then
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = true end
end
end
notify("Noclip: OFF")
elseif cmd == "spin" and r then
disc("spinLoop")
local spd = num or 25
con.spinLoop = RunService.RenderStepped:Connect(function() if r.Parent then r.CFrame *= CFrame.Angles(0, math.rad(spd), 0) end end)
notify("Spinning (Speed " .. spd .. ")")
elseif cmd == "unspin" or cmd == "unfling" then
disc("spinLoop")
if r then r.RotVelocity = Vector3.zero r.Velocity = Vector3.zero end
notify("Spin / Fling stopped")
elseif cmd == "fling" and r then
disc("spinLoop")
con.spinLoop = RunService.Heartbeat:Connect(function()
if r.Parent then
r.RotVelocity = Vector3.new(0, 9999, 0)
r.Velocity = Vector3.new(0, 0, 0)
end
end)
notify("Fling physics: ON")
elseif cmd == "freeze" and r then r.Anchored = true notify("Character Anchored")
elseif cmd == "unfreeze" and r then r.Anchored = false notify("Character Unanchored")
elseif cmd == "invisible" and c then
for _, o in ipairs(c:GetDescendants()) do
if o:IsA("BasePart") or o:IsA("Decal") then o.LocalTransparencyModifier = 1 end
end
notify("Local Invisibility: ON")
elseif cmd == "visible" and c then
for _, o in ipairs(c:GetDescendants()) do
if o:IsA("BasePart") or o:IsA("Decal") then o.LocalTransparencyModifier = 0 end
end
notify("Local Invisibility: OFF")
elseif cmd == "hipheight" and num and h then h.HipHeight = num notify("HipHeight: " .. num)
elseif cmd == "noanim" and c then
local anim = c:FindFirstChild("Animate")
if anim then anim.Disabled = true end
notify("Animations: DISABLED")
elseif cmd == "anim" and c then
local anim = c:FindFirstChild("Animate")
if anim then anim.Disabled = false end
notify("Animations: ENABLED")
elseif cmd == "ragdoll" and h then h.PlatformStand = true notify("PlatformStand: ON")
elseif cmd == "stand" and h then h.PlatformStand = false h.Sit = false notify("Standing up")
elseif cmd == "sit" and h then h.Sit = true notify("Sitting")
elseif cmd == "lay" and r and h then
h.Sit = true
task.wait(0.05)
r.CFrame *= CFrame.Angles(math.rad(-90), 0, 0)
notify("Laying down")
elseif cmd == "reset" and h then h.Health = 0 notify("Resetting character...")
-- Teleport & Waypoints
elseif cmd == "tp" and arg1 ~= "" and r then
local target = findPlayer(arg1)
local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
if tr then
st.lastPos = r.CFrame
r.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
notify("Teleported to " .. target.DisplayName)
else
notify("Player not found", true)
end
elseif cmd == "goto" and #args >= 3 and r then
local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
if x and y and z then
st.lastPos = r.CFrame
r.CFrame = CFrame.new(x, y, z)
notify(string.format("Teleported to %.0f, %.0f, %.0f", x, y, z))
else
notify("Invalid coordinates", true)
end
elseif cmd == "setwp" and arg1 ~= "" and r then
st.waypoints[arg1] = r.CFrame
notify("Waypoint '" .. arg1 .. "' saved!")
elseif cmd == "wp" and arg1 ~= "" and r then
if st.waypoints[arg1] then
st.lastPos = r.CFrame
r.CFrame = st.waypoints[arg1]
notify("Teleported to waypoint '" .. arg1 .. "'")
else
notify("Waypoint not found", true)
end
elseif cmd == "back" and r then
if st.lastPos then
local cur = r.CFrame
r.CFrame = st.lastPos
st.lastPos = cur
notify("Returned to previous position")
else
notify("No previous position saved", true)
end
elseif cmd == "pos" and r then
local p = r.Position
local str = string.format("%.1f %.1f %.1f", p.X, p.Y, p.Z)
if setclipboard then pcall(setclipboard, str) end
notify("XYZ: " .. str .. (setclipboard and " (Copied)" or ""))
-- Visuals & Camera
elseif cmd == "esp" then st.esp = true refreshAllHighlights() notify("Player ESP: ON")
elseif cmd == "unesp" then st.esp = false refreshAllHighlights() notify("Player ESP: OFF")
elseif cmd == "chams" then st.chams = true refreshAllHighlights() notify("Player Chams: ON")
elseif cmd == "unchams" then st.chams = false refreshAllHighlights() notify("Player Chams: OFF")
elseif cmd == "view" and arg1 ~= "" then
local target = findPlayer(arg1)
local th = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
if th then
workspace.CurrentCamera.CameraSubject = th
notify("Spectating " .. target.DisplayName)
else
notify("Player not found", true)
end
elseif cmd == "unview" and h then
workspace.CurrentCamera.CameraSubject = h
notify("Camera restored")
elseif cmd == "freecam" then setFreecam(true)
elseif cmd == "unfreecam" then setFreecam(false)
elseif cmd == "fov" and num then workspace.CurrentCamera.FieldOfView = math.clamp(num, 10, 120) notify("FOV: " .. num)
elseif cmd == "maxzoom" and num then plr.CameraMaxZoomDistance = num notify("Max Zoom: " .. num)
elseif cmd == "fullbright" then setFullbright(true)
elseif cmd == "unfullbright" then setFullbright(false)
elseif cmd == "nofog" then Lighting.FogEnd = 100000 notify("Fog removed")
-- World & Lighting
elseif cmd == "gravity" and num then workspace.Gravity = num notify("Gravity: " .. num)
elseif cmd == "time" and num then Lighting.ClockTime = math.clamp(num, 0, 24) notify("Time: " .. num)
elseif cmd == "day" then Lighting.ClockTime = 14 notify("Time set to Day")
elseif cmd == "night" then Lighting.ClockTime = 0 notify("Time set to Night")
	elseif cmd == "lowgfx" then setLowGfx(true)
	elseif cmd == "unlowgfx" then setLowGfx(false)
elseif cmd == "shadows" then Lighting.GlobalShadows = (arg1 == "on") notify("Shadows: " .. arg1)
elseif cmd == "xray" then setXray(true)
elseif cmd == "unxray" then setXray(false)
-- Utility
elseif cmd == "btools" then
for _, t in ipairs({2, 3, 4}) do local hb = Instance.new("HopperBin", plr.Backpack) hb.BinType = t end
notify("Build Tools added to Backpack")
elseif cmd == "rejoin" then
notify("Rejoining server...")
TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
elseif cmd == "players" then
notify("Players in server: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
elseif cmd == "clear" then
cleanupAll()
notify("All active effects cleared!")
else
notify("Unknown command: " .. cmd, true)
end
end
local function submit() if box.Text ~= "" then runCmd(box.Text) box.Text = "" end end
box.FocusLost:Connect(function(enter) if enter then submit() end end)
runBtn.MouseButton1Click:Connect(submit)
notify("Modern CommandUI (45+ Commands) Loaded! Press ';'")
-- Script in ServerScriptService named AdminCommands.
-- Chat commands for the user IDs in ADMINS: /kick, /tp, /speed, /heal, /kill.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

-- Your user ID is the number in your profile link: roblox.com/users/123456/profile
local ADMINS: { [number]: boolean } = {
	[123456] = true,
}

local function isAdmin(userId: number): boolean
	-- In a Studio playtest of a place you own yourself, you count as an admin too
	local ownerInStudio = RunService:IsStudio() and game.CreatorType == Enum.CreatorType.User and userId == game.CreatorId
	return ADMINS[userId] == true or ownerInStudio
end

-- Finds players by the start of their name or display name, or "me", "all", "others"
local function findPlayers(text: string?, caller: Player): { Player }
	local found: { Player } = {}
	if not text or text == "" or text == "me" then
		table.insert(found, caller)
		return found
	end
	local lower = string.lower(text)
	for _, player in Players:GetPlayers() do
		local name = string.lower(player.Name)
		local display = string.lower(player.DisplayName)
		if lower == "all"
			or (lower == "others" and player ~= caller)
			or string.sub(name, 1, #lower) == lower
			or string.sub(display, 1, #lower) == lower
		then
			table.insert(found, player)
		end
	end
	return found
end

local function getHumanoid(player: Player): Humanoid?
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

type Handler = (caller: Player, args: { string }) -> ()

local commands: { [string]: Handler } = {
	kick = function(caller, args)
		for _, target in findPlayers(args[2], caller) do
			if target ~= caller then
				target:Kick("Kicked by an admin")
			end
		end
	end,
	tp = function(caller, args)
		-- /tp name: go to them. /tp name1 name2: send name1 to name2.
		local destination = if args[3] then findPlayers(args[3], caller)[1] else findPlayers(args[2], caller)[1]
		local movers: { Player } = if args[3] then findPlayers(args[2], caller) else { caller }
		local destCharacter = destination and destination.Character
		if not destCharacter then
			return
		end
		for _, mover in movers do
			local character = mover.Character
			if character and mover ~= destination then
				character:PivotTo(destCharacter:GetPivot() * CFrame.new(0, 0, 4))
			end
		end
	end,
	speed = function(caller, args)
		-- /speed name 50
		local speed = tonumber(args[3]) or 16
		for _, target in findPlayers(args[2], caller) do
			local humanoid = getHumanoid(target)
			if humanoid then
				humanoid.WalkSpeed = math.clamp(speed, 0, 200)
			end
		end
	end,
	heal = function(caller, args)
		for _, target in findPlayers(args[2], caller) do
			local humanoid = getHumanoid(target)
			if humanoid then
				humanoid.Health = humanoid.MaxHealth
			end
		end
	end,
	kill = function(caller, args)
		for _, target in findPlayers(args[2], caller) do
			local humanoid = getHumanoid(target)
			if humanoid then
				humanoid.Health = 0
			end
		end
	end,
}
	
