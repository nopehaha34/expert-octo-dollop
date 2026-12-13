-- PHIM 2 - PHẦN 2: "THÁNH GIÁ" (LocalScript, chỉ chạy phía client)
-- Sau phòng Figure: người chơi bí ẩn, 300 thánh giá, Rush, Seek, nổ tung Hotel+, rơi xuống The Mines.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera
if pg:FindFirstChild("PhimDoors2") then return end
local myChar = me.Character or me.CharacterAdded:Wait()
local myRoot = myChar:WaitForChild("HumanoidRootPart")

local C = Color3.fromRGB
local O = Vector3.new(0, 7000, 0)
local TOTAL = 16 * 60
local function V(x, y, z) return O + Vector3.new(x, y, z) end
local set = Instance.new("Folder", workspace)
local stopped, speed, clock, orbit = false, 1, 0, nil
local follow = nil

-- ===== GIAO DIỆN =====
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn = "PhimDoors2", true, false
gui.DisplayOrder = 999
gui.Parent = pg
local function ui(class, sx, sy, x, y, z)
	local o = Instance.new(class)
	o.Size, o.Position, o.ZIndex = UDim2.fromScale(sx, sy), UDim2.fromScale(x, y), z or 2
	o.BackgroundColor3, o.BorderSizePixel = Color3.new(), 0
	if class ~= "Frame" then
		o.TextColor3, o.Font, o.TextScaled, o.Text = Color3.new(1, 1, 1), Enum.Font.GothamBold, true, ""
		o.BackgroundTransparency = 1
	end
	o.Parent = gui
	return o
end
ui("Frame", 1, .1, 0, 0, 1)
ui("Frame", 1, .15, 0, .85, 1)
local sub = ui("TextLabel", .9, .11, .05, .865, 3)
local hud = ui("TextLabel", .6, .05, .2, .11)
hud.TextColor3, hud.TextStrokeTransparency = C(255, 90, 90), 0
local lvl = ui("TextLabel", .3, .045, .02, .2)
lvl.TextColor3, lvl.TextStrokeTransparency = C(255, 220, 90), 0
local dayLbl = ui("TextLabel", .3, .045, .68, .2)
dayLbl.TextColor3, dayLbl.TextStrokeTransparency = C(255, 200, 60), 0
local sys = ui("TextLabel", .7, .16, .15, .2, 3)
sys.TextColor3, sys.BackgroundColor3, sys.Visible = C(90, 230, 255), C(5, 20, 40), false
sys.BackgroundTransparency = .25
local fader = ui("Frame", 1, 1, 0, 0, 5)
local title = ui("TextLabel", .85, .13, .075, .43, 6)
local barBg = ui("Frame", .6, .008, .2, .098, 2)
barBg.BackgroundColor3 = C(50, 50, 60)
local barFill = ui("Frame", 0, .008, .2, .098, 3)
barFill.BackgroundColor3 = C(255, 200, 60)
local skip = ui("TextButton", .16, .05, .82, .03, 7)
skip.Text = "Thoát ✖"
skip.Activated:Connect(function() stopped = true end)
local ff = ui("TextButton", .16, .05, .02, .14, 7)
ff.Text = "Tua x1"
ff.Activated:Connect(function()
	speed = speed == 1 and 4 or 1
	ff.Text = "Tua x" .. speed
end)

local conn = RunService.RenderStepped:Connect(function(dt)
	clock = clock + dt * speed
	barFill.Size = UDim2.fromScale(.6 * math.clamp(clock / TOTAL, 0, 1), .008)
	if orbit and orbit.p.Parent then
		local a = clock * orbit.s
		cam.CFrame = CFrame.lookAt(orbit.p.Position + Vector3.new(math.sin(a) * orbit.r, orbit.h, math.cos(a) * orbit.r), orbit.p.Position)
	end
end)

-- ===== HÀM PHỤ =====
local function waitUntil(t)
	while clock < t do
		if stopped then error("SKIP") end
		RunService.Heartbeat:Wait()
	end
end
local function wait_(t) waitUntil(clock + t) end
local function tween(o, t, props, style)
	local tw = TweenService:Create(o, TweenInfo.new(t / speed, style or Enum.EasingStyle.Quad), props)
	tw:Play()
	return tw
end
local function fade(dark)
	tween(fader, 1, {BackgroundTransparency = dark and 0 or 1})
	wait_(1.1)
end
local function system(text, t)
	sys.Text, sys.Visible = "【HỆ THỐNG】\n" .. text, true
	wait_((t or 4) * .6)
	sys.Visible = false
end
local function card(text, t)
	title.Text = text
	wait_(t or 3)
	title.Text = ""
end
local function shot(from, at, to, t)
	orbit, follow = nil, nil
	cam.CFrame = CFrame.lookAt(from, at)
	if to then tween(cam, t or 5, {CFrame = CFrame.lookAt(to, at)}, Enum.EasingStyle.Sine) end
end
local function part(size, pos, color, mat, parent)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide = true, false
	p.Size, p.Position, p.Color = size, pos, color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = parent or set
	return p
end
local function ball(size, pos, color, mat, parent)
	local p = part(Vector3.one * size, pos, color, mat, parent)
	p.Shape = Enum.PartType.Ball
	return p
end

-- ===== HIỆU ỨNG =====
local function boom(pos, color, size)
	for i = 1, 3 do
		local b = ball(1, pos, i == 1 and Color3.new(1, 1, 1) or color, Enum.Material.Neon)
		tween(b, .35 + i * .2, {Size = Vector3.one * size * i / 2, Transparency = 1})
		Debris:AddItem(b, 2)
	end
	for _ = 1, 14 do
		local d = part(Vector3.one * math.random(3, 9) / 10, pos, color, Enum.Material.Neon)
		local dir = Vector3.new(math.random(-10, 10), math.random(-3, 10), math.random(-10, 10))
		tween(d, .8, {Position = pos + dir * size / 10, Orientation = dir * 30, Transparency = 1})
		Debris:AddItem(d, 1.5)
	end
	local home = cam.CFrame
	if not orbit then
		for _ = 1, 6 do
			cam.CFrame = home * CFrame.new(math.random(-5, 5) / 10, math.random(-5, 5) / 10, 0)
			RunService.RenderStepped:Wait()
		end
		cam.CFrame = home
	end
end
local function beam(a, b, color)
	local len = (b - a).Magnitude
	if len < .1 then return end
	local p = part(Vector3.new(.8, .8, len), (a + b) / 2, color, Enum.Material.Neon)
	p.CFrame = CFrame.lookAt((a + b) / 2, b)
	tween(p, .5, {Size = Vector3.new(.05, .05, len), Transparency = 1})
	Debris:AddItem(p, 1)
end
local function popup(pos, text, color)
	local anchor = part(Vector3.one * .2, pos, color, Enum.Material.Neon)
	anchor.Transparency = 1
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop = UDim2.fromOffset(260, 38), true
	g.Parent = anchor
	local l = Instance.new("TextLabel", g)
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.TextColor3, l.TextStrokeTransparency = color, 0
	l.Font, l.TextSize, l.Text = Enum.Font.GothamBold, 22, text
	tween(anchor, 1.2, {Position = pos + Vector3.new(0, 6, 0)})
	tween(l, 1.2, {TextTransparency = 1, TextStrokeTransparency = 1})
	Debris:AddItem(anchor, 1.6)
end
local function ring(pos, color, size)
	local r = part(Vector3.new(.3, 4, 4), pos, color, Enum.Material.Neon)
	r.Shape = Enum.PartType.Cylinder
	r.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	tween(r, .8, {Size = Vector3.new(.1, size, size), Transparency = 1})
	Debris:AddItem(r, 2)
end
local function lightning(x, z, color)
	local prev = V(x, 60, z)
	for i = 5, 0, -1 do
		local nxt = V(x + math.random(-4, 4), i * 11, z + math.random(-4, 4))
		beam(prev, nxt, color)
		prev = nxt
	end
	boom(prev, color, 10)
end
local function rain(t)
	for _ = 1, math.floor(t * 5) do
		for _ = 1, 5 do
			local x, z = math.random(-70, 70), math.random(-70, 70)
			local d = part(Vector3.new(.15, 2.5, .15), V(x, 60, z), C(150, 190, 255), Enum.Material.Neon)
			d.Transparency = .3
			tween(d, .7, {Position = V(x, 1, z)})
			Debris:AddItem(d, .9)
		end
		wait_(.2)
	end
end

-- ===== DIỄN VIÊN NGƯỜI (tween từng khớp) =====
local others = {}
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= me and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
		table.insert(others, p.Character)
	end
end
local n = 0
local function otherSkin()
	if #others == 0 then return myChar end
	n = n % #others + 1
	return others[n]
end

local function actor(src)
	local old = src.Archivable
	src.Archivable = true
	local m = src:Clone()
	src.Archivable = old
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide = false, false
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = m.HumanoidRootPart
	root.Anchored, m.PrimaryPart = true, root
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Parent = set
	local a = {m = m, root = root, joints = {},
		h = hum.RigType == Enum.HumanoidRigType.R15 and (hum.HipHeight + root.Size.Y / 2) or 3}
	for _, d in ipairs(m:GetDescendants()) do
		local obj, prop
		if d:IsA("Motor6D") then
			obj, prop = d, "C0"
		elseif d:IsA("AnimationConstraint") and d.Attachment0 then
			obj, prop = d.Attachment0, "CFrame"
		end
		if obj then
			local nm = d.Name:gsub(" ", "")
			a.joints[nm] = {obj = obj, prop = prop, base = obj[prop]}
		end
	end
	function a:joint(name, x, z, t)
		local j = self.joints[name]
		if not j then return end
		local goal = CFrame.new(j.base.Position) * CFrame.Angles(math.rad(x), 0, math.rad(z)) * j.base.Rotation
		tween(j.obj, t or .25, {[j.prop] = goal})
	end
	function a:pose(rs, ls, rh, lh, t)
		self:joint("RightShoulder", rs, 0, t)
		self:joint("LeftShoulder", ls, 0, t)
		self:joint("RightHip", rh, 0, t)
		self:joint("LeftHip", lh, 0, t)
	end
	function a:place(x, z, lx, lz)
		self.root.CFrame = CFrame.lookAt(V(x, self.h, z), V(lx, self.h, lz))
		self:pose(0, 0, 0, 0, .1)
	end
	return a
end

local cast, flaps = {}, {}

local function setJoint(a, name, x, z)
	local j = a.joints[name]
	if not j then return end
	j.obj[j.prop] = CFrame.new(j.base.Position)
		* CFrame.Angles(math.rad(x), 0, math.rad(z or 0))
		* j.base.Rotation
end

local function smooth(t) return t * t * (3 - 2 * t) end

local function nameTag(a, tagName, color)
	local head = a.m:FindFirstChild("Head")
	if not tagName or not head then return end
	local g = Instance.new("BillboardGui")
	g.Size, g.StudsOffset = UDim2.fromOffset(220, 26), Vector3.new(0, 3, 0)
	g.Parent = head
	local l = Instance.new("TextLabel", g)
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.TextColor3, l.TextStrokeTransparency = color or Color3.new(1, 1, 1), 0
	l.Font, l.TextSize, l.Text = Enum.Font.GothamBold, 15, tagName
	a.tag = l
end

local function upgrade(a, tagName, color)
	a.name = tagName
	a.busy = false
	a.seed = math.random() * 6
	table.insert(cast, a)

	function a:walk(x, z, t)
		local from = self.root.Position
		local to = V(x, self.h, z)
		if (to - from).Magnitude < .1 then return end
		self.busy = true
		local start = clock
		while clock - start < t do
			if stopped then error("SKIP") end
			local k = (clock - start) / t
			local swing = math.sin((clock - start) * 9) * 35
			local pos = from:Lerp(to, k)
			local bob = Vector3.new(0, math.abs(math.sin((clock - start) * 9)) * .15, 0)
			self.root.CFrame = CFrame.lookAt(pos + bob, to + bob)
			setJoint(self, "RightShoulder", -swing)
			setJoint(self, "LeftShoulder", swing)
			setJoint(self, "RightHip", swing)
			setJoint(self, "LeftHip", -swing)
			RunService.RenderStepped:Wait()
		end
		self.root.CFrame = CFrame.lookAt(to, to + (to - from).Unit)
		self:pose(0, 0, 0, 0, .25)
		self.busy = false
	end

	function a:face(other)
		local p = other.root.Position
		local me_ = self.root.Position
		tween(self.root, .4, {CFrame = CFrame.lookAt(me_, Vector3.new(p.X, me_.Y, p.Z))})
	end

	function a:jump(x, z, height, t)
		local from = self.root.CFrame
		local goal = V(x, self.h, z)
		self.busy = true
		self:pose(150, 150, 40, -20, .2)
		local start = clock
		while clock - start < t do
			if stopped then error("SKIP") end
			local k = smooth((clock - start) / t)
			local up = Vector3.new(0, math.sin(k * math.pi) * height, 0)
			self.root.CFrame = from.Rotation + from.Position:Lerp(goal, k) + up
			RunService.RenderStepped:Wait()
		end
		self.root.CFrame = from.Rotation + goal
		self:pose(0, 0, 0, 0, .2)
		self.busy = false
	end

	function a:punch(target, color)
		local home = self.root.CFrame
		self.busy = true
		self:pose(-40, 20, 20, -20, .2)
		wait_(.25)
		local dir = (target - home.Position) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 4 then
			tween(self.root, .2, {CFrame = home + dir.Unit * (dir.Magnitude - 4)})
		end
		self:pose(110, -30, -25, 30, .15)
		wait_(.25)
		boom(target, color, 9)
		wait_(.4)
		tween(self.root, .3, {CFrame = home})
		self:pose(0, 0, 0, 0)
		wait_(.35)
		self.busy = false
	end

	function a:flurry(target, color, times)
		local home = self.root.CFrame
		self.busy = true
		local dir = (target - home.Position) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 4 then
			tween(self.root, .25, {CFrame = home + dir.Unit * (dir.Magnitude - 4)})
		end
		wait_(.3)
		for i = 1, times do
			local odd = i % 2 == 1
			self:joint("RightShoulder", odd and 110 or -20, 0, .08)
			self:joint("LeftShoulder", odd and -20 or 110, 0, .08)
			local jitter = Vector3.new(math.random(-2, 2), math.random(-1, 3), math.random(-2, 2))
			boom(target + jitter, color, 5)
			wait_(.12)
		end
		tween(self.root, .3, {CFrame = home})
		self:pose(0, 0, 0, 0)
		wait_(.35)
		self.busy = false
	end

	function a:spinKick(target, color)
		local home = self.root.CFrame
		self.busy = true
		local dir = (target - home.Position) * Vector3.new(1, 0, 1)
		local stop = home.Position + dir.Unit * math.max(dir.Magnitude - 4, 0)
		tween(self.root, .25, {CFrame = CFrame.lookAt(stop, stop + dir)})
		wait_(.3)
		for _ = 1, 8 do
			self.root.CFrame = self.root.CFrame * CFrame.Angles(0, math.pi / 4, 0)
			self:joint("RightHip", 100, 0, .1)
			wait_(.05)
		end
		boom(target, color, 16)
		tween(self.root, .35, {CFrame = home})
		self:joint("RightHip", 0, 0)
		wait_(.4)
		self.busy = false
	end

	function a:blast(target, color)
		self.busy = true
		self:pose(95, 95, 10, -10)
		wait_(.4)
		beam(self.root.Position, target, color)
		boom(target, color, 14)
		wait_(.6)
		self:pose(0, 0, 0, 0)
		self.busy = false
	end

	function a:fall()
		self:pose(60, 30, 40, 10)
		tween(self.root, .5, {CFrame = self.root.CFrame * CFrame.new(0, 1.2 - self.h, 0) * CFrame.Angles(math.rad(90), 0, 0)})
	end

	function a:down()
		self.busy = true
		self:fall()
		wait_(.8)
	end

	function a:aura(col, times)
		for _ = 1, times do
			ring(self.root.Position - Vector3.new(0, self.h - .4, 0), col, 18)
			wait_(.4)
		end
	end

	function a:dash(x, z, t)
		self.busy = true
		local from = self.root.Position
		local to = V(x, self.h, z)
		if (to - from).Magnitude < .1 then
			self.busy = false
			return
		end
		local start = clock
		while clock - start < t do
			if stopped then error("SKIP") end
			local k = (clock - start) / t
			local swing = math.sin((clock - start) * 18) * 55
			self.root.CFrame = CFrame.lookAt(from:Lerp(to, k), to) * CFrame.Angles(math.rad(-12), 0, 0)
			setJoint(self, "RightShoulder", -swing)
			setJoint(self, "LeftShoulder", swing)
			setJoint(self, "RightHip", swing)
			setJoint(self, "LeftHip", -swing)
			RunService.RenderStepped:Wait()
		end
		self.root.CFrame = CFrame.lookAt(to, to + (to - from).Unit)
		self:pose(0, 0, 0, 0, .2)
		self.busy = false
	end

	function a:dodge(dx, dz)
		self.busy = true
		local home = self.root.CFrame
		tween(self.root, .18, {CFrame = home + Vector3.new(dx, 0, dz)})
		self:pose(40, -40, 30, -30, .1)
		popup(self.root.Position + Vector3.new(0, 4, 0), "NÉ!", C(255, 255, 255))
		wait_(.3)
		self:pose(0, 0, 0, 0, .2)
		self.busy = false
	end

	function a:kneel()
		self.busy = true
		self:pose(30, 30, 80, 80, .5)
		tween(self.root, .6, {CFrame = self.root.CFrame * CFrame.new(0, -self.h * .45, 0)})
		self:joint("Neck", -25, 0, .5)
		wait_(.7)
	end

	function a:standUp()
		local p = self.root.Position
		tween(self.root, .5, {CFrame = CFrame.lookAt(V(p.X - O.X, self.h, p.Z - O.Z), V(0, self.h, 0))})
		self:pose(0, 0, 0, 0, .4)
		self:joint("Neck", 0, 0, .4)
		wait_(.6)
		self.busy = false
	end

	function a:crouch(t)
		self.busy = true
		self:joint("Waist", -55, 0, .2)
		self:pose(75, 75, 20, 20, .2)
		wait_(t or .5)
		self:joint("Waist", 0, 0, .2)
		self:pose(0, 0, 0, 0, .2)
		self.busy = false
	end

	-- nằm ngủ trên giường
	function a:sleep(x, y, z)
		self.busy = true
		self:pose(0, 0, 0, 0, .1)
		self.root.CFrame = CFrame.new(V(x, y, z)) * CFrame.Angles(math.rad(90), 0, 0)
	end

	-- bật dậy khỏi giường
	function a:wake(x, z, lx, lz)
		tween(self.root, .6, {CFrame = CFrame.lookAt(V(x, self.h, z), V(lx, self.h, lz))})
		wait_(.7)
		self:pose(0, 0, 0, 0, .3)
		self.busy = false
	end

	function a:wear(size, col, offset, mat)
		local head = self.m:FindFirstChild("Head")
		if not head then return nil end
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material = size, col, mat or Enum.Material.SmoothPlastic
		p.CanCollide, p.Massless, p.Anchored = false, true, false
		p.CFrame = head.CFrame * CFrame.new(offset)
		p.Parent = self.m
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = head, p
		w.Parent = p
		return p
	end

	function a:tint(col)
		for _, d in ipairs(self.m:GetDescendants()) do
			if d:IsA("BasePart") then d.Color = col end
		end
	end

	nameTag(a, tagName, color)
	return a
end
local function closeUp(a, side)
	local head = a.m:FindFirstChild("Head")
	if not head then return end
	orbit, follow = nil, nil
	local look = a.root.CFrame.LookVector
	local right = a.root.CFrame.RightVector
	local at = head.Position
	local from = at + look * 8 + right * (side or 2) + Vector3.new(0, .8, 0)
	cam.CFrame = CFrame.lookAt(from, at)
	tween(cam, 4, {CFrame = CFrame.lookAt(from - look * 1.2, at)}, Enum.EasingStyle.Sine)
end

local lastSide = 2
local function talk(a, text)
	lastSide = -lastSide
	closeUp(a, lastSide)
	local t = math.clamp(utf8.len(text) / 16, 2, 4.6)
	if not a.busy then
		a:joint("RightShoulder", 35, 0, .35)
		a:joint("Neck", -6, 0, .35)
	end
	sub.Text = a.name .. ": " .. text
	wait_(t * .5)
	if not a.busy then
		a:joint("RightShoulder", 10, 0, .5)
		a:joint("Neck", 4, 0, .5)
	end
	wait_(t * .5)
	sub.Text = ""
	if not a.busy then
		a:joint("RightShoulder", 0, 0, .3)
		a:joint("Neck", 0, 0, .3)
	end
end

local function narrate(text)
	sub.Text = text
	wait_(math.clamp(utf8.len(text) / 16, 2.6, 5))
	sub.Text = ""
end

local function wide(dist, height, t)
	shot(V(-dist * .6, height, -dist), V(0, 4, 0), V(dist * .6, height * .8, -dist), t or 8)
end

local function topShot(h, t)
	shot(V(0, h, -4), V(0, 0, 0), V(0, h * 1.3, -4), t or 6)
end

-- ===== PHẦN RIÊNG CỦA PHIM DOORS =====
local shake = 0
local gold, roomNo = 0, 0
local G = {token = 0}
local oldFov = cam.FieldOfView
local oldAmbient, oldBright = Lighting.Ambient, Lighting.Brightness
local oldFog, oldFogColor = Lighting.FogEnd, Lighting.FogColor

local function setRoom(n)
	roomNo = n or roomNo
	lvl.Text = n and string.format("🚪 PHÒNG %03d", n) or ""
end
local function setGold(n)
	gold = n or gold
	dayLbl.Text = n and ("🪙 VÀNG: " .. gold) or ""
end

local function darkHotel()
	Lighting.Ambient = C(30, 24, 32)
	Lighting.Brightness = .6
	Lighting.FogColor = C(10, 8, 12)
	Lighting.FogEnd = 420
end
local function brightRoom()
	Lighting.Ambient = C(125, 125, 135)
	Lighting.Brightness = 1.6
	Lighting.FogColor = oldFogColor
	Lighting.FogEnd = oldFog
end

-- ===== LỚP PHỦ: KHE TỦ VÀ NHIỄU GLITCH =====
local bars = {}
for i = 0, 4 do
	local b = ui("Frame", .19, 1, i * .2025, 0, 4)
	b.Visible = false
	bars[#bars + 1] = b
end
local function closetView(on)
	for _, b in ipairs(bars) do b.Visible = on end
end

local strips = {}
for i = 1, 8 do
	local f = ui("Frame", 1, .03, 0, 0, 4)
	f.Visible = false
	strips[i] = f
end
local glitchColors = {C(10, 0, 15), C(150, 50, 230), C(40, 255, 90), Color3.new()}
local function hideStrips()
	for _, f in ipairs(strips) do f.Visible = false end
end
local function glitchScreen(t)
	local start = clock
	while clock - start < t do
		if stopped then error("SKIP") end
		for _, f in ipairs(strips) do
			f.Visible = math.random() > .3
			f.Size = UDim2.fromScale(math.random(30, 100) / 100, math.random(1, 7) / 100)
			f.Position = UDim2.fromScale(math.random(0, 50) / 100, math.random())
			f.BackgroundColor3 = glitchColors[math.random(1, 4)]
			f.BackgroundTransparency = math.random(2, 6) / 10
		end
		wait_(.05)
	end
	hideStrips()
end

-- ===== CAMERA THEO DÕI =====
local followConn = RunService.RenderStepped:Connect(function(dt)
	if follow then
		local ok, cf = pcall(follow)
		if ok and cf then
			cam.CFrame = cam.CFrame:Lerp(cf, math.clamp(dt * 14, 0, 1))
			if shake > 0 then
				cam.CFrame = cam.CFrame * CFrame.new((math.random() - .5) * shake, (math.random() - .5) * shake, 0)
				shake = math.max(shake - dt * 2.5, 0)
			end
		end
	end
end)

local idleConn = RunService.Heartbeat:Connect(function()
	for _, a in ipairs(cast) do
		if a.m and a.m.Parent and not a.busy then
			setJoint(a, "Waist", math.sin(clock * 2 + a.seed) * 1.5)
		end
	end
end)

local function chapter(titleText, hour, bright)
	fade(true)
	sys.Visible = false
	sub.Text = ""
	closetView(false)
	hideStrips()
	follow, orbit = nil, nil
	shake = 0
	G.token = G.token + 1
	cam.FieldOfView = oldFov
	for _, c in ipairs(set:GetChildren()) do c:Destroy() end
	cast, flaps = {}, {}
	Lighting.ClockTime = hour
	if bright then brightRoom() else darkHotel() end
	card(titleText)
end

local function burst(pos, color, size)
	for i = 1, 3 do
		local b = ball(1, pos, i == 1 and Color3.new(1, 1, 1) or color, Enum.Material.Neon)
		tween(b, .3 + i * .15, {Size = Vector3.one * size * i / 2, Transparency = 1})
		Debris:AddItem(b, 1.5)
	end
	for _ = 1, 8 do
		local d = part(Vector3.one * math.random(3, 9) / 10, pos, color, Enum.Material.Neon)
		local dir = Vector3.new(math.random(-10, 10), math.random(-2, 10), math.random(-10, 10))
		tween(d, .7, {Position = pos + dir * size / 10, Transparency = 1})
		Debris:AddItem(d, 1.2)
	end
end

local function smoke(pos, col, size)
	local s = size or 3
	local p = ball(s, pos + Vector3.new(math.random(-2, 2), math.random(-2, 2), math.random(-2, 2)), col, Enum.Material.SmoothPlastic)
	p.Transparency = .3
	tween(p, .8, {Transparency = 1, Size = Vector3.one * s * 2})
	Debris:AddItem(p, 1)
end

-- ===== XÂY DỰNG KHÁCH SẠN =====
local D = {}
local WALL, FLOORC, TRIM = C(96, 64, 50), C(72, 38, 36), C(44, 27, 22)
local WOOD, FAB, METAL = Enum.Material.Wood, Enum.Material.Fabric, Enum.Material.Metal

function D.label(p, text, color, w, h, off, onTop)
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.StudsOffset = UDim2.fromOffset(w or 240, h or 34), onTop == true, off or Vector3.new(0, 3, 0)
	g.Parent = p
	local l = Instance.new("TextLabel", g)
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.TextColor3, l.TextStrokeTransparency = color or Color3.new(1, 1, 1), 0
	l.Font, l.TextSize, l.Text = Enum.Font.GothamBold, 20, text
	return l
end

function D.lampOn(lp)
	lp.on = true
	lp.light.Enabled = true
	lp.bulb.Material = Enum.Material.Neon
	lp.bulb.Color = C(255, 214, 140)
end
function D.lampOff(lp)
	lp.on = false
	lp.light.Enabled = false
	lp.bulb.Material = Enum.Material.SmoothPlastic
	lp.bulb.Color = C(40, 34, 30)
end
function D.allLamps(r, on)
	for _, lp in ipairs(r.lamps) do
		if on then D.lampOn(lp) else D.lampOff(lp) end
	end
end
function D.popLamps(r, z, forward)
	for _, lp in ipairs(r.lamps) do
		if lp.on and ((forward and lp.z <= z + 10) or (not forward and lp.z >= z - 10)) then
			D.lampOff(lp)
		end
	end
end

local function flicker(r, t)
	local start = clock
	while clock - start < t do
		if stopped then error("SKIP") end
		D.allLamps(r, math.random() > .5)
		wait_(.06 + math.random() * .12)
	end
	D.allLamps(r, true)
end

function D.sconce(r, side, z, range)
	part(Vector3.new(.6, 1.6, .6), V(side * (r.W / 2 - .5), 8, z), C(150, 120, 60), METAL)
	local bulb = ball(1.3, V(side * (r.W / 2 - 1.3), 8.8, z), C(255, 214, 140), Enum.Material.Neon)
	local l = Instance.new("PointLight", bulb)
	l.Range, l.Color, l.Brightness = range or 26, C(255, 205, 140), 1.2
	table.insert(r.lamps, {bulb = bulb, light = l, z = z, on = true})
end

-- hành lang khách sạn: sàn, trần, tường, cửa ở cuối, đèn tường
function D.hall(L, W, H, style)
	style = style or {}
	local r = {L = L, W = W, H = H, lamps = {}}
	r.dec = Instance.new("Folder")
	r.dec.Parent = set
	local wall = style.wall or WALL
	r.floor = part(Vector3.new(W, 1, L + 20), V(0, -.5, L / 2), style.floor or FLOORC, FAB)
	r.ceil = part(Vector3.new(W, 1, L + 20), V(0, H + .5, L / 2), C(38, 26, 22), WOOD)
	part(Vector3.new(1, H, L + 20), V(-W / 2 - .5, H / 2, L / 2), wall, WOOD)
	part(Vector3.new(1, H, L + 20), V(W / 2 + .5, H / 2, L / 2), wall, WOOD)
	part(Vector3.new(W + 2, H, 1), V(0, H / 2, -10.5), wall, WOOD)
	part(Vector3.new(W + 2, H, 1), V(0, H / 2, L + 10.5), wall, WOOD)
	local dw = 3
	local sw = W / 2 - dw
	part(Vector3.new(sw, H, 1), V(-(dw + sw / 2), H / 2, L), wall, WOOD)
	part(Vector3.new(sw, H, 1), V(dw + sw / 2, H / 2, L), wall, WOOD)
	part(Vector3.new(dw * 2, H - 9, 1), V(0, 9 + (H - 9) / 2, L), wall, WOOD)
	part(Vector3.new(7, .1, L + 10), V(0, .05, L / 2 - 5), C(110, 30, 38), FAB)
	local step = style.step or 12
	for _, s in ipairs({-1, 1}) do
		part(Vector3.new(.5, 1.2, L + 20), V(s * (W / 2 - .25), .6, L / 2), TRIM, WOOD)
		part(Vector3.new(.5, .8, L + 20), V(s * (W / 2 - .25), H - .4, L / 2), TRIM, WOOD)
		for z = 6, L - 6, step do
			part(Vector3.new(.5, H - 2, .8), V(s * (W / 2 - .25), H / 2, z), C(70, 45, 35), WOOD)
		end
	end
	local ls = style.lampStep or 24
	local side = 1
	for z = 8, L - 6, ls do
		D.sconce(r, side, z, style.range)
		side = -side
	end
	return r
end

function D.door(r, number, par)
	local z, d = r.L, {}
	part(Vector3.new(.9, 9.6, 1.6), V(-3.45, 4.8, z), TRIM, WOOD, par)
	part(Vector3.new(.9, 9.6, 1.6), V(3.45, 4.8, z), TRIM, WOOD, par)
	part(Vector3.new(7.8, .9, 1.6), V(0, 9.45, z), TRIM, WOOD, par)
	d.hinge = V(-3, 0, z - .2)
	d.closed = CFrame.new(d.hinge) * CFrame.new(3, 4.5, 0)
	d.panel = part(Vector3.new(6, 9, .6), d.closed.Position, C(130, 84, 52), WOOD, par)
	d.panel.CFrame = d.closed
	local plate = part(Vector3.new(4, 1.6, .4), V(0, 11.4, z - .8), C(30, 22, 18), METAL, par)
	d.label = D.label(plate, string.format("%03d", number), C(255, 220, 130), 120, 36, Vector3.new(0, 0, -.5))
	function d.open(t)
		tween(d.panel, t or .7, {CFrame = CFrame.new(d.hinge) * CFrame.Angles(0, math.rad(-95), 0) * CFrame.new(3, 4.5, 0)})
	end
	function d.close(t)
		tween(d.panel, t or .3, {CFrame = d.closed})
	end
	return d
end

-- tủ quần áo để trốn (mở về phía giữa hành lang)
function D.closet(px, z, side, par)
	local c = {side = side, z = z, x = px}
	local col, front = C(104, 68, 42), C(128, 86, 54)
	part(Vector3.new(4, .6, 6), V(px, 10.2, z), col, WOOD, par)
	part(Vector3.new(4, .6, 6), V(px, .3, z), col, WOOD, par)
	part(Vector3.new(.4, 10, 6), V(px + side * 1.8, 5, z), col, WOOD, par)
	part(Vector3.new(4, 10, .4), V(px, 5, z - 2.8), col, WOOD, par)
	part(Vector3.new(4, 10, .4), V(px, 5, z + 2.8), col, WOOD, par)
	c.l = part(Vector3.new(.4, 9.6, 2.65), V(px - side * 1.8, 5.2, z - 1.45), front, WOOD, par)
	c.r = part(Vector3.new(.4, 9.6, 2.65), V(px - side * 1.8, 5.2, z + 1.45), front, WOOD, par)
	for i = -2, 2 do
		part(Vector3.new(.2, 8, .25), V(px - side * 2.05, 5.2, z + i), C(70, 44, 28), WOOD, par)
	end
	return c
end
function D.openCloset(c, on)
	tween(c.l, .4, {Transparency = on and 1 or 0})
	tween(c.r, .4, {Transparency = on and 1 or 0})
end

function D.drawer(r, side, z, par)
	local d = {side = side, z = z}
	local x = side * (r.W / 2 - 1.8)
	part(Vector3.new(3, 3.4, 5.6), V(x, 1.7, z), C(100, 66, 40), WOOD, par)
	part(Vector3.new(3.4, .4, 6), V(x, 3.6, z), C(120, 80, 48), WOOD, par)
	d.front = part(Vector3.new(.4, 1.2, 4.4), V(x - side * 1.55, 2.4, z), C(150, 100, 60), WOOD, par)
	d.home = d.front.Position
	d.top = V(x, 4.3, z)
	d.coins = {}
	return d
end
function D.openDrawer(d)
	tween(d.front, .4, {Position = d.home + Vector3.new(-d.side * 1.8, 0, 0)})
	for _, c in ipairs(d.coins) do c.Transparency = 0 end
	wait_(.5)
end
function D.coin(pos, par)
	local p = part(Vector3.new(.3, 1.3, 1.3), pos, C(255, 205, 40), Enum.Material.Neon, par)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- bày đồ trong phòng theo "kế hoạch"
function D.dress(r, plan)
	if r.dec then r.dec:Destroy() end
	r.dec = Instance.new("Folder")
	r.dec.Parent = set
	local info = {drawers = {}, closets = {}}
	for _, it in ipairs(plan) do
		if it.k == "paint" then
			part(Vector3.new(.3, 4, 3.4), V(it.side * (r.W / 2 - .2), 7, it.z), C(math.random(60, 200), math.random(60, 200), math.random(60, 200)), WOOD, r.dec)
			part(Vector3.new(.2, 3, 2.4), V(it.side * (r.W / 2 - .35), 7, it.z), C(math.random(120, 255), math.random(120, 255), math.random(120, 255)), Enum.Material.SmoothPlastic, r.dec)
		elseif it.k == "drawer" then
			local d = D.drawer(r, it.side, it.z, r.dec)
			for i = 1, it.coins or 0 do
				local c = D.coin(d.top + Vector3.new(0, .3, (i - 1.5) * 1.6), r.dec)
				c.Transparency = 1
				table.insert(d.coins, c)
			end
			table.insert(info.drawers, d)
		elseif it.k == "closet" then
			table.insert(info.closets, D.closet(it.side * (r.W / 2 - 2.2), it.z, it.side, r.dec))
		end
	end
	return info
end

-- thang máy ở cuối sảnh
function D.elevator()
	local e = {}
	local m = C(150, 150, 165)
	part(Vector3.new(.6, 11, 10), V(-5.3, 5.5, -5), m, METAL)
	part(Vector3.new(.6, 11, 10), V(5.3, 5.5, -5), m, METAL)
	part(Vector3.new(10.6, 11, .6), V(0, 5.5, -10), m, METAL)
	local roof = part(Vector3.new(10.6, .6, 10), V(0, 11, -5), m, METAL)
	local li = Instance.new("PointLight", roof)
	li.Range, li.Color, li.Brightness = 18, C(255, 245, 220), 1.4
	e.l = part(Vector3.new(2.6, 10, .5), V(-1.3, 5, 0), C(190, 190, 200), METAL)
	e.r = part(Vector3.new(2.6, 10, .5), V(1.3, 5, 0), C(190, 190, 200), METAL)
	local sign = part(Vector3.new(6, 1.4, .3), V(0, 10.8, -.4), C(20, 20, 25), METAL)
	D.label(sign, "HOTEL+", C(255, 225, 140), 160, 34, Vector3.new(0, 0, -.4))
	function e.open()
		tween(e.l, 1, {Position = e.l.Position + Vector3.new(-2.6, 0, 0)})
		tween(e.r, 1, {Position = e.r.Position + Vector3.new(2.6, 0, 0)})
		wait_(1.1)
	end
	return e
end

-- phòng ngủ thật của main (có máy tính, tủ quần áo)
function D.bedroom()
	local r = {}
	part(Vector3.new(34, 1, 34), V(0, -.5, 0), C(150, 110, 75), WOOD)
	part(Vector3.new(34, 18, 1), V(0, 9, 17.5), C(88, 104, 140), FAB)
	part(Vector3.new(1, 18, 34), V(-17.5, 9, 0), C(84, 98, 135), FAB)
	part(Vector3.new(1, 18, 34), V(17.5, 9, 0), C(84, 98, 135), FAB)
	part(Vector3.new(36, 18, 1), V(0, 9, -17.5), C(88, 104, 140), FAB)
	part(Vector3.new(34, 1, 34), V(0, 18.5, 0), C(230, 230, 235), Enum.Material.SmoothPlastic)
	local lamp = part(Vector3.new(3, .4, 3), V(0, 17.8, 0), C(255, 250, 230), Enum.Material.Neon)
	local li = Instance.new("PointLight", lamp)
	li.Range, li.Color, li.Brightness = 40, C(255, 245, 225), 1.2
	part(Vector3.new(12, .8, 6), V(0, 5, 13), C(130, 90, 55), WOOD)
	for _, dx in ipairs({-5.4, 5.4}) do
		part(Vector3.new(.8, 5, .8), V(dx, 2.5, 13), C(100, 70, 40), WOOD)
	end
	part(Vector3.new(1, 1.4, 1), V(0, 5.9, 14.5), C(40, 40, 46), METAL)
	r.monitor = part(Vector3.new(7, 4.4, .5), V(0, 8.6, 14.8), C(25, 25, 30), METAL)
	r.screen = part(Vector3.new(6.4, 3.8, .2), V(0, 8.6, 14.5), C(20, 45, 80), Enum.Material.Neon)
	r.screenLabel = D.label(r.screen, "DOORS", C(255, 230, 160), 200, 40, Vector3.new(0, 0, -.5))
	part(Vector3.new(4, .3, 1.4), V(0, 5.55, 11.2), C(60, 60, 66), Enum.Material.SmoothPlastic)
	part(Vector3.new(4, .6, 4), V(0, 2.6, 7.4), C(60, 70, 110), FAB)
	part(Vector3.new(4, 4, .5), V(0, 4.9, 5.6), C(60, 70, 110), FAB)
	part(Vector3.new(12, 2, 20), V(-9, 1.2, -6), C(110, 70, 40), WOOD)
	part(Vector3.new(11, 1.4, 19), V(-9, 2.6, -6), C(235, 235, 245), FAB)
	r.closet = D.closet(-14.9, 10, -1)
	return r
end

-- ===== NHÂN VẬT VÀ QUÁI =====
local Ch = {}

local function mkHero()
	local h = upgrade(actor(myChar), me.DisplayName, C(255, 220, 90))
	G.hero = h
	return h
end

local function flashlight(a)
	local body = a:wear(Vector3.new(.5, .5, 1.2), C(60, 60, 70), Vector3.new(1.6, -1.8, -1.2), METAL)
	if not body then return nil end
	local sl = Instance.new("SpotLight")
	sl.Range, sl.Angle, sl.Brightness, sl.Face = 46, 70, 2.5, Enum.NormalId.Front
	sl.Color = C(255, 240, 200)
	sl.Parent = body
	return body
end

local function flash(col)
	fader.BackgroundColor3 = col or Color3.new(1, 1, 1)
	fader.BackgroundTransparency = 0
	tween(fader, .6, {BackgroundTransparency = 1})
	wait_(.7)
	fader.BackgroundColor3 = Color3.new()
end

-- Seek: nhân vật đen thui, không mặt, không áo
local function mkSeek(x, z, lx, lz)
	local a = upgrade(actor(myChar), "Seek", C(255, 70, 70))
	for _, d in ipairs(a.m:GetDescendants()) do
		if d:IsA("Decal") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") or d:IsA("CharacterMesh") then
			d:Destroy()
		end
	end
	a:tint(C(5, 5, 5))
	a:place(x, z, lx, lz)
	return a
end

local function fadeOut(a, t)
	for _, d in ipairs(a.m:GetDescendants()) do
		if d:IsA("BasePart") then tween(d, t, {Transparency = 1}) end
	end
end

-- Figure: một khối nâu đi loanh quanh
local function mkFigure(x, z)
	local fig = {alert = nil, manual = false}
	fig.p = part(Vector3.new(7, 13, 7), V(x, 6.5, z), C(112, 70, 38), WOOD)
	fig.p.Name = "Figure"
	D.label(fig.p, "Figure", C(255, 190, 120), 140, 30, Vector3.new(0, 8.5, 0), true)
	function fig:moveTo(tx, tz, spd)
		self.manual = true
		while true do
			if stopped then error("SKIP") end
			local pos = self.p.Position
			local d = Vector3.new(tx - pos.X, 0, tz - pos.Z)
			if d.Magnitude < .8 then break end
			local dt = RunService.Heartbeat:Wait() * speed
			local mv = d.Unit * math.min(spd * dt, d.Magnitude)
			local np = Vector3.new(pos.X + mv.X, O.Y + 6.5 + math.abs(math.sin(clock * 6)) * .3, pos.Z + mv.Z)
			self.p.CFrame = CFrame.lookAt(np, np + d.Unit) * CFrame.Angles(0, 0, math.sin(clock * 6) * .04)
		end
	end
	function fig:look(lx, lz, t)
		local pos = self.p.Position
		tween(self.p, t or .5, {CFrame = CFrame.lookAt(pos, Vector3.new(lx, pos.Y, lz))})
		wait_(t or .5)
	end
	function fig:sway(t)
		local t0 = clock
		while clock - t0 < t do
			if stopped then error("SKIP") end
			self.p.CFrame = CFrame.new(self.p.Position) * CFrame.Angles(0, math.sin((clock - t0) * 2.4) * 1.3, 0)
			RunService.Heartbeat:Wait()
		end
	end
	return fig
end

local function figurePatrol(fig, pts, token)
	task.spawn(function()
		local i = 1
		while G.token == token and not stopped do
			if fig.manual then
				RunService.Heartbeat:Wait()
			else
				local tx, tz = pts[i][1], pts[i][2]
				if fig.alert then tx, tz = fig.alert[1], fig.alert[2] end
				local pos = fig.p.Position
				local d = Vector3.new(tx - pos.X, 0, tz - pos.Z)
				if d.Magnitude < 1.2 then
					if fig.alert then fig.alert = nil else i = i % #pts + 1 end
					local t0 = clock
					while clock - t0 < 1.8 and G.token == token and not fig.manual do
						fig.p.CFrame = CFrame.new(fig.p.Position) * CFrame.Angles(0, math.sin((clock - t0) * 2.2) * 1.2, 0)
						RunService.Heartbeat:Wait()
					end
				else
					local dt = RunService.Heartbeat:Wait() * speed
					local mv = d.Unit * math.min((fig.alert and 18 or 7.5) * dt, d.Magnitude)
					local np = Vector3.new(pos.X + mv.X, O.Y + 6.5 + math.abs(math.sin(clock * 6)) * .3, pos.Z + mv.Z)
					fig.p.CFrame = CFrame.lookAt(np, np + d.Unit)
				end
			end
		end
	end)
end

-- ===== TRỐN TỦ =====
local function closetEnter(hero, c)
	D.openCloset(c, true)
	wait_(.3)
	hero:walk(c.x, c.z, 1.1)
	D.openCloset(c, false)
	wait_(.3)
end

local function closetPeek(hero, c, lookZ, lookX)
	hero.stash = hero.root.CFrame
	hero.root.CFrame = hero.root.CFrame + Vector3.new(0, -300, 0)
	D.openCloset(c, true)
	closetView(true)
	follow, orbit = nil, nil
	cam.CFrame = CFrame.lookAt(V(c.x + c.side * 1.5, 5.4, c.z), V(lookX or 0, 5.2, lookZ or (c.z + 8)))
end

local function closetLeave(hero, c)
	closetView(false)
	if hero.stash then
		hero.root.CFrame = hero.stash
		hero.stash = nil
	end
	D.openCloset(c, true)
	wait_(.4)
	hero:walk(c.exitX or (c.side * 3.5), c.z, .9)
	D.openCloset(c, false)
end

-- ===== RUSH: MỘT KHỐI ĐEN VUÔNG, KHÔNG CÓ HÌNH GÌ KHÁC =====
local function rushPass(r, z0, z1, dur, camShake)
	local cube = part(Vector3.new(9, 9, 9), V(0, 5.2, z0), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	cube.Name = "Rush"
	local hl = Instance.new("Highlight")
	hl.FillColor, hl.FillTransparency = Color3.new(0, 0, 0), 0
	hl.OutlineColor, hl.OutlineTransparency = C(150, 150, 165), .35
	hl.Parent = cube
	local base = cam.CFrame
	local dir = z1 > z0 and 1 or -1
	local start = clock
	while clock - start < dur do
		if stopped then cube:Destroy() error("SKIP") end
		local z = z0 + (z1 - z0) * ((clock - start) / dur)
		cube.CFrame = CFrame.new(V(0, 5.2 + math.sin(clock * 50) * .25, z)) * CFrame.Angles(0, 0, math.sin(clock * 40) * .04)
		smoke(V(0, 5, z - dir * 6), C(8, 8, 8), 4)
		D.popLamps(r, z, dir > 0)
		if camShake then
			cam.CFrame = base * CFrame.new((math.random() - .5) * camShake, (math.random() - .5) * camShake, 0)
		end
		RunService.RenderStepped:Wait()
	end
	cube:Destroy()
	cam.CFrame = base
end

-- ===== AMBUSH: KHỐI XANH LÁ, GLITCH ĐEN TÍM =====
local glyphs = {"#", "@", "%", "&", "?", "/", "▒", "▓", "0", "1"}
local function glitchText(s)
	local out = ""
	for i = 1, #s do
		out = out .. (math.random() < .35 and glyphs[math.random(1, #glyphs)] or s:sub(i, i))
	end
	return out
end

local function ambushPass(r, z0, z1, dur, camShake)
	local main = part(Vector3.new(8, 8, 8), V(0, 5, z0), C(40, 255, 90), Enum.Material.Neon)
	main.Name = "Ambush"
	local tag = D.label(main, "AMBUSH", C(120, 255, 150), 160, 30, Vector3.new(0, 6, 0), true)
	local ghosts = {}
	for i = 1, 5 do
		local g = part(Vector3.new(8, 8, 8), main.Position, i % 2 == 0 and C(10, 0, 15) or C(150, 50, 230), Enum.Material.Neon)
		g.Transparency = .3
		ghosts[i] = g
	end
	local base = cam.CFrame
	local dir = z1 > z0 and 1 or -1
	local start = clock
	task.spawn(glitchScreen, math.max(dur, .8))
	while clock - start < dur do
		if stopped then
			main:Destroy()
			for _, g in ipairs(ghosts) do g:Destroy() end
			error("SKIP")
		end
		local z = z0 + (z1 - z0) * ((clock - start) / dur)
		local center = V(0, 5 + math.sin(clock * 55) * .4, z)
		main.CFrame = CFrame.new(center)
		local roll = math.random()
		main.Color = roll < .12 and C(10, 0, 15) or (roll < .24 and C(150, 50, 230) or C(40, 255, 90))
		for _, g in ipairs(ghosts) do
			g.CFrame = CFrame.new(center + Vector3.new((math.random() - .5) * 5, (math.random() - .5) * 4, (math.random() - .5) * 9))
			g.Size = Vector3.new(math.random(30, 120) / 10, math.random(10, 100) / 10, math.random(30, 110) / 10)
			g.Transparency = .15 + math.random() * .5
		end
		tag.Text = glitchText("AMBUSH")
		smoke(V(0, 5, z - dir * 6), roll < .5 and C(30, 0, 40) or C(30, 200, 80), 3)
		D.popLamps(r, z, dir > 0)
		if camShake then
			cam.CFrame = base * CFrame.new((math.random() - .5) * camShake, (math.random() - .5) * camShake, 0)
		end
		RunService.RenderStepped:Wait()
	end
	main:Destroy()
	for _, g in ipairs(ghosts) do g:Destroy() end
	cam.CFrame = base
end

-- ===== HÀNH LANG MỚI =====
local function newHall(len, no, lampStep)
	local r = D.hall(len, 24, 14, {lampStep = lampStep or 22})
	r.door = D.door(r, no + 1)
	return r
end

-- nhặt vàng
local function collect(hero, coin, amount)
	local cx, cz = coin.Position.X, coin.Position.Z
	hero:walk(cx * .75, cz, 1.2)
	hero:crouch(.4)
	tween(coin, .5, {Position = hero.root.Position + Vector3.new(0, 3, 0), Transparency = 1})
	setGold(gold + amount)
	popup(hero.root.Position + Vector3.new(0, 5, 0), "+" .. amount .. " vàng", C(255, 215, 60))
	wait_(.3)
end

-- qua cửa: đi tới cửa, mở cửa, đổi sang phòng kế tiếp
local function hop(hero, r, nextNo, plan)
	hero:walk(0, r.L - 3, 2.2)
	r.door.open(.7)
	wait_(.7)
	hero:walk(0, r.L + 5, 1.4)
	tween(fader, .35, {BackgroundTransparency = 0})
	wait_(.4)
	r.door.close(.01)
	setRoom(nextNo)
	r.door.label.Text = string.format("%03d", nextNo + 1)
	D.allLamps(r, true)
	local info = D.dress(r, plan or {})
	hero:place(0, 4, 0, r.L)
	tween(fader, .35, {BackgroundTransparency = 1})
	wait_(.4)
	return info
end


-- =================================================
-- THÁNH GIÁ VÀ CÁC THỰC THỂ MỚI
-- =================================================
local crossCount = 0
local crossLbl = ui("TextLabel", .3, .045, .02, .26)
crossLbl.TextColor3, crossLbl.TextStrokeTransparency = C(255, 235, 140), 0
local GOLDC = C(255, 214, 90)

local function setCross(n)
	if n then
		crossCount = n
		crossLbl.Text = "✝ THÁNH GIÁ: " .. crossCount
	else
		crossLbl.Text = ""
	end
end

local function addCross(d)
	crossCount = math.max(crossCount + d, 0)
	crossLbl.Text = "✝ THÁNH GIÁ: " .. crossCount
end

local function mkCross(pos, s)
	s = s or 1
	local c = {s = s}
	c.v = part(Vector3.new(.5, 3, .5) * s, pos, GOLDC, Enum.Material.Neon)
	c.h = part(Vector3.new(2, .5, .5) * s, pos + Vector3.new(0, .6 * s, 0), GOLDC, Enum.Material.Neon)
	return c
end

local function crossPos(c, pos)
	c.v.Position = pos
	c.h.Position = pos + Vector3.new(0, .6 * c.s, 0)
end

local function crossMove(c, pos, t, style)
	tween(c.v, t, {Position = pos}, style)
	tween(c.h, t, {Position = pos + Vector3.new(0, .6 * c.s, 0)}, style)
end

local function crossPaint(c, col, t)
	tween(c.v, t or .3, {Color = col})
	tween(c.h, t or .3, {Color = col})
end

local function crossFade(c, t)
	tween(c.v, t, {Transparency = 1})
	tween(c.h, t, {Transparency = 1})
	Debris:AddItem(c.v, t + .2)
	Debris:AddItem(c.h, t + .2)
end

local function crossKill(c)
	c.v:Destroy()
	c.h:Destroy()
end

local function crossHit(pos, size)
	burst(pos, GOLDC, size or 14)
	ring(pos, GOLDC, (size or 14) * 1.6)
	ring(pos, Color3.new(1, 1, 1), size or 14)
	shake = math.max(shake, .6)
end

-- mảnh vỡ bay tung toé (không huỷ vật thể gốc)
local function shatter(pos, col, n)
	for _ = 1, n or 16 do
		local d = part(Vector3.one * math.random(8, 30) / 10, pos, col, Enum.Material.SmoothPlastic)
		local dir = Vector3.new(math.random(-10, 10), math.random(-2, 10), math.random(-10, 10))
		tween(d, 1.1, {Position = pos + dir * 2.2, Orientation = dir * 40, Transparency = 1})
		Debris:AddItem(d, 1.3)
	end
end

local function thought(a, text, t)
	sub.Text = a.name .. ": " .. text
	wait_(t or 2.6)
	sub.Text = ""
end

local function dashIn(hero, c)
	D.openCloset(c, true)
	hero:dash(c.x, c.z, 1.5)
	D.openCloset(c, false)
	wait_(.3)
end

local function turn(a, lx, lz, t)
	tween(a.root, t or .4, {CFrame = CFrame.lookAt(a.root.Position, V(lx, a.h, lz))})
	wait_((t or .4) + .1)
end

-- ném một cây thánh giá từ tay nhân vật tới mục tiêu
local function throwCross(hero, target, size, t)
	local from = hero.root.Position + Vector3.new(0, 3.5, 0) + hero.root.CFrame.LookVector * 2
	local c = mkCross(from, size or 2)
	hero:joint("RightShoulder", 170, 0, .12)
	wait_(.12)
	crossMove(c, target, t or .35, Enum.EasingStyle.Linear)
	wait_(t or .35)
	hero:joint("RightShoulder", 0, 0, .25)
	addCross(-1)
	return c
end

-- người chơi bí ẩn tạo 300 thánh giá xoay quanh mình rồi ném hết về phía main
local function crossStorm(owner, hero, n)
	local crosses = {}
	local base = owner.root.Position
	for i = 1, n do
		local a = i * 2.399
		local rad = 3 + (i % 25) * .5
		local c = mkCross(base + Vector3.new(math.cos(a) * rad, 4 + (i / n) * 14, math.sin(a) * rad), 1)
		c.v.Transparency, c.h.Transparency = 1, 1
		crosses[i] = c
	end
	local per = math.floor(n / 10)
	for w = 1, 10 do
		for i = (w - 1) * per + 1, w * per do
			local c = crosses[i]
			if c then
				tween(c.v, .3, {Transparency = 0})
				tween(c.h, .3, {Transparency = 0})
			end
		end
		wait_(.15)
	end
	local t0 = clock
	while clock - t0 < 2.2 do
		if stopped then error("SKIP") end
		local spin = (clock - t0) * 3.2
		local c0 = owner.root.Position
		for i, c in ipairs(crosses) do
			local a = i * 2.399 + spin
			local rad = 3 + (i % 25) * .5
			crossPos(c, c0 + Vector3.new(math.cos(a) * rad, 4 + (i / n) * 14, math.sin(a) * rad))
		end
		RunService.Heartbeat:Wait()
	end
	local target = hero.root.Position + Vector3.new(0, 4, 0)
	local waves = math.ceil(n / 20)
	for w = 1, waves do
		for i = (w - 1) * 20 + 1, math.min(w * 20, n) do
			local c = crosses[i]
			crossMove(c, target + Vector3.new(math.random(-2, 2), math.random(-1, 2), math.random(-2, 2)), .9, Enum.EasingStyle.Quad)
			Debris:AddItem(c.v, 1.1)
			Debris:AddItem(c.h, 1.1)
		end
		wait_(.1)
		if w >= 4 then
			addCross(20)
			shake = math.max(shake, .3)
		end
	end
	wait_(.9)
	setCross(n)
	crossHit(target, 24)
end

-- Rush: khối đen vuông
local function mkRush(z)
	local cube = part(Vector3.new(9, 9, 9), V(0, 5.2, z), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	cube.Name = "Rush"
	local hl = Instance.new("Highlight")
	hl.FillColor, hl.FillTransparency = Color3.new(0, 0, 0), 0
	hl.OutlineColor, hl.OutlineTransparency = C(150, 150, 165), .35
	hl.Parent = cube
	return cube
end

-- cho Rush lao từ z0 tới z1; nếu có stopZ thì dừng khi tới đó
local function rushRun(r, cube, z0, z1, dur, stopZ, shk)
	local base = cam.CFrame
	local dir = z1 > z0 and 1 or -1
	local start = clock
	local z = z0
	while clock - start < dur do
		if stopped then cube:Destroy() error("SKIP") end
		z = z0 + (z1 - z0) * ((clock - start) / dur)
		if stopZ and ((dir > 0 and z >= stopZ) or (dir < 0 and z <= stopZ)) then break end
		cube.CFrame = CFrame.new(V(0, 5.2 + math.sin(clock * 50) * .25, z)) * CFrame.Angles(0, 0, math.sin(clock * 40) * .04)
		smoke(V(0, 5, z - dir * 6), C(8, 8, 8), 4)
		D.popLamps(r, z, dir > 0)
		if shk then
			cam.CFrame = base * CFrame.new((math.random() - .5) * shk, (math.random() - .5) * shk, 0)
		end
		RunService.RenderStepped:Wait()
	end
	cam.CFrame = base
	return z
end

-- Rush lao tới, main ném thánh giá làm nó vỡ tan
local function beatRush(r, hero, startZ, gap)
	local cube = mkRush(startZ)
	local hz = hero.root.Position.Z - O.Z
	rushRun(r, cube, startZ, hz + 90, 2.4, hz - (gap or 22), 1.0)
	local c = throwCross(hero, cube.Position + Vector3.new(0, 1, 0), 2.6, .3)
	crossHit(cube.Position, 22)
	tween(cube, .25, {Color = Color3.new(1, 1, 1)})
	wait_(.3)
	local pos = cube.Position
	shatter(pos, C(15, 15, 15), 24)
	cube:Destroy()
	crossKill(c)
	D.allLamps(r, true)
	popup(pos + Vector3.new(0, 8, 0), "RUSH ĐÃ BỊ ĐÁNH BẠI!", GOLDC)
	wait_(.6)
end

-- Screech: quả cầu đen có hai mắt trắng
local function mkScreech(pos)
	local s = {parts = {}, home = pos}
	local function add(p, off)
		s.parts[#s.parts + 1] = {p = p, off = off}
		return p
	end
	local body = add(ball(3.4, pos, C(12, 12, 16), Enum.Material.SmoothPlastic), Vector3.new(0, 0, 0))
	for _, sx in ipairs({-1, 1}) do
		add(ball(1.1, pos, Color3.new(1, 1, 1), Enum.Material.Neon), Vector3.new(sx * .85, .5, -1.4))
	end
	add(part(Vector3.new(2, .4, .3), pos, Color3.new(1, 1, 1), Enum.Material.Neon), Vector3.new(0, -.8, -1.6))
	s.body = body
	s.lbl = D.label(body, "PSST...", C(255, 255, 255), 160, 30, Vector3.new(0, 3.6, 0), true)
	function s.at(p)
		for _, it in ipairs(s.parts) do it.p.Position = p + it.off end
	end
	function s.destroy()
		s.dead = true
		for _, it in ipairs(s.parts) do it.p:Destroy() end
	end
	s.at(pos)
	local tk = G.token
	task.spawn(function()
		while G.token == tk and not s.dead and not stopped do
			s.at(s.home + Vector3.new(math.sin(clock * 2.4) * .8, math.sin(clock * 3.3) * .6, 0))
			RunService.Heartbeat:Wait()
		end
	end)
	return s
end

-- Eyes: quả cầu đen nhiều mắt
local function mkEyes(pos)
	local list = {}
	list[1] = ball(11, pos, C(8, 8, 10), Enum.Material.SmoothPlastic)
	for i = 1, 16 do
		local y = 1 - 2 * (i - .5) / 16
		local rr = math.sqrt(1 - y * y)
		local a = i * 2.4
		local d = Vector3.new(math.cos(a) * rr, y, -math.abs(math.sin(a) * rr) - .2).Unit
		list[#list + 1] = ball(2, pos + d * 5.2, Color3.new(1, 1, 1), Enum.Material.Neon)
		list[#list + 1] = ball(.9, pos + d * 6.1, C(255, 40, 40), Enum.Material.Neon)
	end
	D.label(list[1], "EYES", C(255, 90, 90), 140, 30, Vector3.new(0, 8, 0), true)
	return list
end

-- sợi xích: nhiều đoạn ngắn nối hai điểm
local function chainLine(a, b, col)
	local links = {}
	local n = 7
	for i = 0, n - 1 do
		local p0 = a:Lerp(b, i / n)
		local p1 = a:Lerp(b, (i + .72) / n)
		local len = math.max((p1 - p0).Magnitude, .2)
		local p = part(Vector3.new(.45, .45, len), (p0 + p1) / 2, col, Enum.Material.Neon)
		p.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
		links[#links + 1] = p
	end
	return links
end

-- 5 thánh giá xếp ngũ giác, xích Seek lại 8 giây rồi xích đỏ lên và vỡ
local function chainSeek(hero, seek, cx, cz)
	local pts, cs, links = {}, {}, {}
	for k = 0, 4 do
		local a = k / 5 * math.pi * 2 + math.pi / 2
		pts[k + 1] = V(cx + math.cos(a) * 9, 6, cz + math.sin(a) * 9)
	end
	for k = 1, 5 do
		cs[k] = throwCross(hero, pts[k], 1.8, .3)
		crossHit(pts[k], 10)
		local one = chainLine(pts[k], V(cx, 4, cz), GOLDC)
		for _, p in ipairs(one) do links[#links + 1] = p end
	end
	system("Xích thánh giá đã khoá Seek.\nThời gian giữ: 8 giây.", 3)
	local sk = seek.root.CFrame
	seek.busy = true
	seek:pose(150, 150, 20, -20, .3)
	local lines = {
		{0, "Ngồi yên nha. Tui không có ý xấu... chắc vậy."},
		{2, "Một, hai, ba... tui đếm tới tám là thôi."},
		{4.2, "Sợi xích sao nhìn... hơi cam cam vậy?"},
		{6.2, "Cam chuyển đỏ rồi! Đỏ là không tốt đúng không?!"},
		{7.4, "Má ơi nó rạn rồi nè!"},
	}
	local nextLine = 1
	local red = false
	local t0 = clock
	while clock - t0 < 8 do
		if stopped then error("SKIP") end
		local e = clock - t0
		seek.root.CFrame = sk * CFrame.new((math.random() - .5) * .5, 0, (math.random() - .5) * .5)
		hud.Text = string.format("⛓ XÍCH THÁNH GIÁ: %.1f GIÂY", 8 - e)
		if lines[nextLine] and e >= lines[nextLine][1] then
			sub.Text = hero.name .. ": " .. lines[nextLine][2]
			nextLine = nextLine + 1
		end
		if e > 4 and e <= 6.2 then
			local col = (math.floor(e * 5) % 2 == 0) and GOLDC or C(255, 140, 40)
			for _, p in ipairs(links) do p.Color = col end
			for _, c in ipairs(cs) do c.v.Color, c.h.Color = col, col end
		elseif e > 6.2 and not red then
			red = true
			for _, p in ipairs(links) do tween(p, .4, {Color = C(255, 30, 30)}) end
			for _, c in ipairs(cs) do crossPaint(c, C(255, 30, 30), .4) end
			shake = 1.2
		end
		RunService.RenderStepped:Wait()
	end
	sub.Text = ""
	hud.Text = "🏨 HOTEL+  |  XÍCH ĐÃ VỠ"
	for _, p in ipairs(links) do
		shatter(p.Position, C(255, 40, 40), 1)
		p:Destroy()
	end
	for k = 1, 5 do
		crossHit(pts[k], 12)
		crossFade(cs[k], .4)
	end
	seek.root.CFrame = sk
	seek.busy = false
	seek:pose(0, 0, 0, 0, .3)
	task.spawn(glitchScreen, 1)
	wait_(.5)
end

-- gom hết thánh giá còn lại thành quả cầu sáng rồi nổ tung cả khách sạn
local function megaBlast(hero, seek, camPos)
	local N = 150
	local center = hero.root.Position + Vector3.new(0, 5, 0)
	local dirs, crosses = {}, {}
	for i = 1, N do
		local y = 1 - 2 * (i - .5) / N
		local rr = math.sqrt(1 - y * y)
		local a = i * 2.399963
		dirs[i] = Vector3.new(math.cos(a) * rr, y, math.sin(a) * rr)
		crosses[i] = mkCross(center + dirs[i] * 11, 1.4)
	end
	local core = ball(1, center, Color3.new(1, 1, 1), Enum.Material.Neon)
	local light = Instance.new("PointLight", core)
	light.Range, light.Color, light.Brightness = 40, GOLDC, 3
	hero.busy = true
	hero:pose(170, 170, 0, 0, .4)
	local startCount = crossCount
	local camBase = cam.CFrame
	local base = hero.root.CFrame
	local t0, dur = clock, 5
	local last = clock
	local spin = 0
	while clock - t0 < dur do
		if stopped then error("SKIP") end
		local dt = math.max(clock - last, 0)
		last = clock
		local k = (clock - t0) / dur
		spin = spin + dt * (1.5 + 14 * k * k)
		local R = 11 * (1 - k) + 2.4 * k
		local cs, sn = math.cos(spin), math.sin(spin)
		local c0 = base.Position + Vector3.new(0, 5 + 3 * k, 0)
		for i, c in ipairs(crosses) do
			local d = dirs[i]
			local rot = Vector3.new(d.X * cs + d.Z * sn, d.Y, -d.X * sn + d.Z * cs)
			crossPos(c, c0 + rot * R)
		end
		core.Position = c0
		core.Size = Vector3.one * (1 + 7 * k * k)
		light.Brightness = 3 + 12 * k
		hero.root.CFrame = base + Vector3.new(0, 3 * k, 0)
		crossCount = math.floor(startCount * (1 - k))
		crossLbl.Text = "✝ THÁNH GIÁ: " .. crossCount
		cam.CFrame = camBase * CFrame.new((math.random() - .5) * k * 1.4, (math.random() - .5) * k * 1.4, 0)
		RunService.RenderStepped:Wait()
	end
	crossCount = 0
	crossLbl.Text = "✝ THÁNH GIÁ: 0"
	local center2 = core.Position
	local list = {}
	for _, p in ipairs(set:GetDescendants()) do
		if p:IsA("BasePart") and p ~= core and not p:IsDescendantOf(hero.m) and not p:IsDescendantOf(seek.m) then
			list[#list + 1] = p
		end
	end
	local sp = seek.root.Position
	shatter(sp, C(5, 5, 5), 26)
	seek.m:Destroy()
	fader.BackgroundColor3 = Color3.new(1, 1, 1)
	fader.BackgroundTransparency = 0
	for _, p in ipairs(list) do
		local d = p.Position - center2
		if d.Magnitude < 1 then d = Vector3.new(math.random(-5, 5), 2, math.random(-5, 5)) end
		local dist = 50 + math.random(0, 140)
		tween(p, 1.8, {
			Position = p.Position + d.Unit * dist + Vector3.new(0, math.random(8, 40), 0),
			Orientation = Vector3.new(math.random(0, 360), math.random(0, 360), math.random(0, 360)),
			Transparency = 1,
		})
	end
	tween(core, 1.6, {Size = Vector3.one * 520, Transparency = 1})
	for i = 1, 4 do
		ring(center2, i % 2 == 0 and GOLDC or Color3.new(1, 1, 1), 60 * i)
	end
	wait_(.4)
	hero.root.CFrame = base + Vector3.new(0, 3, 0)
	tween(fader, 1.5, {BackgroundTransparency = 1})
	for _ = 1, 14 do
		cam.CFrame = camBase * CFrame.new((math.random() - .5) * 3, (math.random() - .5) * 3, 0)
		RunService.RenderStepped:Wait()
	end
	cam.CFrame = camBase
	fader.BackgroundColor3 = Color3.new()
	wait_(1)
	core:Destroy()
end

-- rơi xuống sâu: nhân vật lộn nhào, mảnh vụn khách sạn bay ngược lên
local function fallScene(hero, dur, depth)
	local from = hero.root.CFrame
	local start = clock
	hero.busy = true
	hero:pose(160, 160, 30, -30, .3)
	follow = function()
		local p = hero.root.Position
		return CFrame.lookAt(p + Vector3.new(7, 11, 15), p)
	end
	local nextFx = 0
	while clock - start < dur do
		if stopped then error("SKIP") end
		local k = (clock - start) / dur
		local y = -depth * k * k
		hero.root.CFrame = CFrame.new(from.Position + Vector3.new(0, y, 0)) * from.Rotation * CFrame.Angles(k * 7, k * 3, 0)
		if clock >= nextFx then
			nextFx = clock + .04
			local p = hero.root.Position
			for _ = 1, 3 do
				local brown = math.random() > .5
				local d = part(
					brown and Vector3.new(.6, math.random(3, 9), .6) or Vector3.new(.4, math.random(8, 20), .4),
					p + Vector3.new(math.random(-22, 22), -50, math.random(-22, 22)),
					brown and C(120, 80, 50) or C(255, 220, 120),
					brown and WOOD or Enum.Material.Neon
				)
				tween(d, .5, {Position = d.Position + Vector3.new(0, 110, 0)})
				Debris:AddItem(d, .6)
			end
		end
		RunService.RenderStepped:Wait()
	end
	follow = nil
end

-- =================================================
-- CHƯƠNG 0: QUAY LẠI VỚI DOORS
-- =================================================
function Ch.a0()
	chapter("PHIM 2 - PHẦN 2: THÁNH GIÁ", 22, true)
	local r = D.bedroom()
	local hero = mkHero()
	hero:place(0, 6, 0, 14)
	hero:pose(75, 75, 80, 80, .1)
	hero.root.CFrame = hero.root.CFrame - Vector3.new(0, 1.6, 0)
	hero.busy = true
	setRoom(nil)
	setGold(nil)
	setCross(nil)
	hud.Text = "🌙 THỨ HAI  |  00:17"
	shot(V(-10, 12, -2), V(0, 7, 12), V(8, 10, 0), 10)
	fade(false)
	narrate("Phần trước: Đấng Sửa Chữ chê đồ họa Doors, bị hút vào, sống sót qua Rush, Ambush và Seek, rồi chạy về nhà.")
	narrate("Nhưng cái hộp đen đó vẫn bám theo hắn tới tận phòng ngủ.")
	talk(hero, "Cả đêm qua tui không chợp mắt được. Nhắm mắt lại là nghe tiếng gió rít.")
	talk(hero, "Tui ngủ trong tủ ba tiếng rồi. Lưng tui đau hơn cả hồi bị Seek rượt.")
	talk(hero, "Mà lạ ghê, sao tui cứ muốn biết sau phòng 50 còn có gì.")
	r.screenLabel.Text = "TIẾP TỤC TỪ PHÒNG 50?"
	narrate("Màn hình máy tính tự bật sáng. Dòng chữ nhấp nháy như đang mời gọi.")
	talk(hero, "Tiếp tục từ phòng năm mươi? Tui đâu có bấm lưu game.")
	talk(hero, "Thôi kệ. Thua keo này bày keo khác. Lần này tui sẽ đi tới cùng.")
	talk(hero, "Với lại, tui quên xin lỗi cái cục đen đó. Biết đâu nó vẫn giận.")
	system("Người chơi đã nhấn TIẾP TỤC.\nĐang nạp lại ký chủ vào Hotel+...\nGợi ý: lần này hãy chuẩn bị kỹ hơn.", 6)
	talk(hero, "Chuẩn bị gì? Tui có mỗi cái đèn pin với một trái tim nhát gan.")
	hero:aura(C(120, 200, 255), 2)
	tween(hero.root, 1.8, {CFrame = CFrame.lookAt(V(0, 8.2, 13.6), V(0, 8.6, 16))}, Enum.EasingStyle.Quad)
	for i = 10, 3, -1 do
		pcall(function() hero.m:ScaleTo(i / 10) end)
		wait_(.12)
	end
	flash(C(255, 255, 255))
	narrate("Màn hình nuốt chửng Đấng Sửa Chữ lần thứ hai. Lần này, hắn tự nguyện bước vào.")
end

-- =================================================
-- CHƯƠNG 1: FIGURE VÀ NGƯỜI CHƠI BÍ ẨN (PHÒNG 50, 51)
-- =================================================
function Ch.a1()
	chapter("CHƯƠNG 1: FIGURE VÀ CÁNH CỬA 51", 0)
	local r = newHall(110, 50)
	local info = D.dress(r, {{k = "paint", side = -1, z = 20}, {k = "closet", side = -1, z = 40}, {k = "paint", side = 1, z = 60}, {k = "closet", side = 1, z = 80}})
	local c = info.closets[1]
	local hero = mkHero()
	flashlight(hero)
	hero:place(0, 4, 0, r.L)
	setRoom(50)
	setGold(335)
	setCross(nil)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 50  |  FIGURE"
	local fig = mkFigure(0, 100)
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 9)
	fade(false)
	narrate("Phòng năm mươi. Hành lang dài, hai cái tủ, và một khối gỗ nâu cao ba mét đang đi lòng vòng ở cuối đường.")
	hero:walk(0, 24, 3)
	talk(hero, "Đó là Figure. Hồi trước tui qua nó nhờ giải đố ở thư viện. Giờ nó đổi chỗ ở sao?")
	talk(hero, "Con này không có mắt. Nó nghe. Tui thở mạnh là nó biết liền.")
	task.spawn(flicker, r, 2)
	system("FIGURE ở đây không có mắt nhưng nghe rất rõ.\nĐừng chạy khi nó ở gần. Nghe bước chân thì nấp.", 6)
	talk(hero, "Tui nín thở luôn cho chắc.")
	dashIn(hero, c)
	closetPeek(hero, c, 70)
	narrate("Qua khe tủ, một khối gỗ nâu đang tiến lại, từng bước nặng nề.")
	fig:moveTo(0, 72, 7)
	thought(hero, "Tới rồi... nó tới rồi... đừng nghe tim tui...", 2.6)
	fig:moveTo(0, 48, 6)
	fig:look(-9, 40, .6)
	fig:sway(2.6)
	thought(hero, "Nó đang ngửi cái tủ. Cái tủ này không có mùi gì đâu bạn ơi...", 3)
	fig:look(0, 20, .6)
	fig:moveTo(0, 20, 7)
	fig:moveTo(0, -4, 7)
	wait_(.5)
	closetLeave(hero, c)
	talk(hero, "Hú vía. Giờ đi nhẹ, đi khẽ, như ăn trộm.")
	hero:walk(0, 56, 7)
	narrate("Phía sau, khối gỗ nâu từ từ quay lại. Có điều gì đó vừa đụng vào lỗ tai nó.")
	fig:look(0, 56, .5)
	task.spawn(fig.moveTo, fig, 0, 100, 15)
	talk(hero, "Nó quay lại rồi! Chạy! Chạy! Chạy!")
	local plan = {{k = "paint", side = -1, z = 24}, {k = "paint", side = 1, z = 58}, {k = "drawer", side = -1, z = 40, coins = 1}}
	hop(hero, r, 51, plan)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 51"
	if fig.p then fig.p:Destroy() end
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 10)
	narrate("Cánh cửa 051 đóng sầm. Tiếng bước chân nặng nề ở phía sau tan dần vào bóng tối.")
	talk(hero, "Hộc... hộc... Cánh cửa là bạn thân của tui từ nay.")

	-- người chơi bí ẩn
	local pl = upgrade(actor(otherSkin()), "xXCrossMasterXx", C(255, 235, 140))
	pl:place(0, 70, 0, 0)
	narrate("Nhưng trong hành lang này không chỉ có mình hắn. Cuối đường, một bóng người đứng quay lưng.")
	hero:walk(0, 34, 3)
	talk(hero, "Người? Có người chơi khác ở đây hả? Tui tưởng chỉ có tui mới dại vậy.")
	pl:walk(0, 52, 3)
	talk(pl, "Chào. Tôi thấy bạn từ lúc bạn chạy khỏi Figure. Hơi thở như ngựa chạy.")
	talk(hero, "Bạn xem tui từ hồi nào vậy?")
	talk(pl, "Tôi chơi Doors bốn nghìn giờ rồi. Còn bạn?")
	talk(hero, "Dạ hai tiếng, tính luôn thời gian bị Seek rượt.")
	talk(pl, "Hai tiếng mà tới phòng 51? Tôi thích bạn rồi đấy.")
	talk(pl, "Nhưng bạn đừng đi tiếp tay không. Phía trước còn Rush, Ambush, rồi Seek lần hai.")
	talk(hero, "Tui có đèn pin! Với một cái tủ trong mỗi phòng.")
	talk(pl, "Tủ đâu có ở mọi nơi. Có phòng trống trơn, bạn sẽ không còn chỗ nấp.")
	talk(hero, "Vậy tui phải làm sao?")
	talk(pl, "Cầm lấy cái này. Đừng khách sáo.")
	pl:joint("RightShoulder", 170, 0, .3)
	pl:joint("LeftShoulder", 170, 0, .3)
	talk(hero, "Khoan, khoan, bạn định cho cái gì vậy... sao bạn đưa hai tay lên trời?")
	system("Người chơi xXCrossMasterXx đang triệu hồi 300 THÁNH GIÁ (Crucifix).", 4)
	crossStorm(pl, hero, 300)
	system("Bạn nhận được 300 THÁNH GIÁ.\nMỗi cây dùng một lần: đánh đuổi hoặc trói một thực thể.", 6)
	talk(hero, "Ba trăm cây?! Bạn tặng tui hay bạn ném tui vậy trời?!")
	talk(pl, "Một chút của cả hai. Tôi gõ /give crucifix 300 vào console.")
	talk(hero, "Bạn có console hả? Bạn là dev hay sao?")
	talk(pl, "Không. Tôi chỉ là người biết nhiều lỗi của cái khách sạn này.")
	talk(pl, "Nhớ nhé: thánh giá chạm vào nhau sẽ cộng hưởng. Đừng bao giờ gom hết chúng một chỗ.")
	talk(hero, "Cộng hưởng gì? Cộng hưởng như loa karaoke hả?")
	talk(pl, "Nổ. Rất lớn. Cho nên tôi mới nói là đừng.")
	talk(hero, "Tui sẽ nhớ. Tui cam đoan tui không dại tới mức đó... chắc vậy.")
	talk(pl, "Tôi phải đi rồi. Server tôi sắp hết giờ.")
	fadeOut(pl, 1.4)
	pl.tag.Text = ""
	wait_(1.5)
	pl.m:Destroy()
	system("Người chơi xXCrossMasterXx đã rời khỏi trận.", 4)
	talk(hero, "Ơ... biến mất rồi. Mà tui còn chưa kịp hỏi tên thiệt của bạn.")
	talk(hero, "Ba trăm cây thánh giá. Tui giàu quá. Giàu mà thấy lo lo.")
end

-- =================================================
-- CHƯƠNG 2: RUSH CỬA 53
-- =================================================
function Ch.a2()
	chapter("CHƯƠNG 2: RUSH CỬA 53", 0)
	local r = newHall(110, 52)
	local info = D.dress(r, {{k = "paint", side = -1, z = 20}, {k = "drawer", side = 1, z = 35, coins = 2}, {k = "paint", side = 1, z = 70}})
	local hero = mkHero()
	flashlight(hero)
	hero:place(0, 4, 0, r.L)
	setRoom(52)
	setGold(gold)
	setCross(300)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 52"
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 9)
	fade(false)
	narrate("Phòng năm mươi hai. Ba trăm cây thánh giá lủng lẳng trong túi, nặng như ba trăm ổ bánh mì.")
	hero:walk(0, 30, 3)
	D.openDrawer(info.drawers[1])
	collect(hero, info.drawers[1].coins[1], 20)
	collect(hero, info.drawers[1].coins[2], 25)
	talk(hero, "Tui giàu cả vàng lẫn thánh giá. Chỉ thiếu cái dũng cảm.")
	talk(hero, "Thử xem cái thứ này làm được gì. Nhắm vào cái bóng đèn kia.")
	local lp = r.lamps[3]
	local c1 = throwCross(hero, lp.bulb.Position, 1.8, .45)
	crossHit(lp.bulb.Position, 12)
	D.lampOff(lp)
	crossKill(c1)
	wait_(.4)
	talk(hero, "Ô! Nó phát sáng rồi làm bóng đèn tắt luôn. Hiệu ứng nhìn ngầu ghê.")
	talk(hero, "Mất một cây rồi. Còn hai trăm chín mươi chín.")
	narrate("Con số trên cánh cửa nhảy lên năm mươi ba.")
	local plan = {{k = "paint", side = -1, z = 30}, {k = "paint", side = 1, z = 55}, {k = "drawer", side = 1, z = 40, coins = 2}}
	local info2 = hop(hero, r, 53, plan)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 53"
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 9)
	narrate("Phòng năm mươi ba. Hành lang dài, hai bức tranh, và tuyệt nhiên không có một cái tủ nào.")
	hero:walk(0, 36, 3)
	D.openDrawer(info2.drawers[1])
	collect(hero, info2.drawers[1].coins[1], 15)
	collect(hero, info2.drawers[1].coins[2], 15)
	talk(hero, "Không tủ. Tui nhìn kỹ rồi, không có cái tủ nào hết. Bao giờ mới có tủ vậy?")
	task.spawn(flicker, r, 3)
	narrate("Đèn bắt đầu nháy. Từng bóng một.")
	hero:walk(0, 60, 2.5)
	system("CẢNH BÁO: RUSH ĐANG TỚI!\nKhông có chỗ nấp trong phòng này.", 4)
	talk(hero, "Không có tủ mà có Rush?! Đây là âm mưu! Đây là lừa đảo!")
	hero:walk(0, 52, .8)
	hero:walk(0, 60, .8)
	narrate("Từ phía cuối hành lang, một tiếng rít kéo dài lao tới như tàu hoả.")
	talk(hero, "Khoan... tui còn ba trăm cây thánh giá cơ mà.")
	turn(hero, 0, 0, .4)
	shot(V(11, 8, 76), V(0, 5, 30))
	system("Dùng thánh giá để đánh đuổi Rush.\nNhắm đúng lúc, ném đúng chỗ.", 3)
	hero:pose(40, 40, 0, 0, .2)
	beatRush(r, hero, -60, 22)
	flash(C(255, 255, 255))
	shot(V(-9, 8, 50), V(0, 5, 40), V(6, 8, 56), 6)
	talk(hero, "Tui... tui vừa đánh bại Rush?! Tui vừa ném thánh giá vô cái cục đen?!")
	talk(hero, "Nó vỡ ra thành mấy cục nhỏ xíu. Nhìn như cái kính cường lực bị rơi.")
	talk(hero, "Hồi nãy nó doạ tui muốn đứng tim. Giờ tui thấy tội nghiệp nó ghê.")
	system("Rush đã bị tiêu diệt.\nPhần thưởng: +50 vàng.\nThánh giá còn lại: " .. crossCount, 5)
	setGold(gold + 50)
	talk(hero, "Hai trăm chín mươi tám cây. Mình đi tiếp thôi.")
	narrate("Con số trên cánh cửa nhảy lên năm mươi bốn.")
end

-- =================================================
-- CHƯƠNG 3: BA MƯƠI CÁNH CỬA, SCREECH VÀ EYES
-- =================================================
function Ch.a3()
	chapter("CHƯƠNG 3: BA MƯƠI CÁNH CỬA", 0)
	local r = newHall(100, 54)
	local info = D.dress(r, {{k = "paint", side = -1, z = 25}, {k = "drawer", side = 1, z = 40, coins = 2}, {k = "paint", side = 1, z = 70}})
	local hero = mkHero()
	flashlight(hero)
	hero:place(0, 4, 0, r.L)
	setRoom(54)
	setGold(gold)
	setCross(298)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 54"
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 9)
	fade(false)
	narrate("Từ phòng năm mươi bốn, khách sạn như đổi nhịp. Cứ vài phút lại có một cánh cửa, và không phải cánh cửa nào cũng tử tế.")
	hero:walk(0, 38, 3)
	D.openDrawer(info.drawers[1])
	collect(hero, info.drawers[1].coins[1], 10)
	collect(hero, info.drawers[1].coins[2], 15)
	talk(hero, "Giờ tui đã biết cách chơi. Thấy đèn nháy là chuẩn bị thánh giá.")

	local stops = {
		{no = 57, q = "Phòng 57. Tui bắt đầu quen với mùi gỗ cũ rồi."},
		{no = 60, q = "Phòng 60. Số tròn chục mà vẫn không có phần quà nào cho tui."},
		{no = 63, q = "Phòng 63. Cái bức tranh này nhìn tui chằm chằm. Thôi mặc kệ."},
	}
	for _, s in ipairs(stops) do
		local plan = {{k = "paint", side = -1, z = 25}, {k = "drawer", side = 1, z = 45, coins = 2}, {k = "paint", side = 1, z = 70}}
		local inf = hop(hero, r, s.no, plan)
		hud.Text = "🏨 HOTEL+  |  PHÒNG " .. s.no
		shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 6)
		hero:walk(0, 38, 2.4)
		D.openDrawer(inf.drawers[1])
		collect(hero, inf.drawers[1].coins[1], 10)
		collect(hero, inf.drawers[1].coins[2], 10)
		thought(hero, s.q, 3)
	end

	-- SCREECH
	local inf = hop(hero, r, 66, {{k = "paint", side = -1, z = 28}, {k = "paint", side = 1, z = 60}, {k = "closet", side = -1, z = 80}})
	hud.Text = "🏨 HOTEL+  |  PHÒNG 66"
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 8)
	hero:walk(0, 46, 3)
	narrate("Phòng sáu mươi sáu. Im lặng quá mức bình thường.")
	local hz = hero.root.Position.Z - O.Z
	local sc = mkScreech(V(-5, 8, hz + 7))
	talk(hero, "Tui nghe tiếng ai gọi... Hình như có người nói 'psst'.")
	task.spawn(glitchScreen, 1.2)
	system("CẢNH BÁO: SCREECH!\nQuay lại nhìn nó ngay, nếu không bạn sẽ bị thương.", 4)
	turn(hero, -5, hz + 7, .3)
	talk(hero, "Ơ, cái bóng bay đen thui với hai con mắt trắng. Dễ thương dữ.")
	talk(hero, "Nhưng tui chưa kịp cười thì nó đã cười trước rồi.")
	local c2 = throwCross(hero, sc.body.Position, 1.8, .3)
	crossHit(sc.body.Position, 14)
	sc.lbl.Text = "AAAAH!"
	wait_(.25)
	shatter(sc.body.Position, C(20, 20, 26), 16)
	sc.destroy()
	crossKill(c2)
	popup(V(0, 12, hz + 7), "SCREECH ĐÃ BỊ ĐÁNH BẠI!", GOLDC)
	wait_(.8)
	talk(hero, "Ba lần ném, ba lần hiệu quả. Thánh giá này tốt hơn thuốc diệt gián.")
	talk(hero, "Còn hai trăm chín mươi bảy cây thôi nha.")

	local stops2 = {
		{no = 68, q = "Phòng 68. Tui đang nghĩ về cái người cho tui thánh giá. Ổng là ai ta?"},
		{no = 70, q = "Phòng 70. Bảy mươi phòng rồi, chân tui tê hết rồi."},
	}
	for _, s in ipairs(stops2) do
		local plan = {{k = "paint", side = -1, z = 25}, {k = "drawer", side = 1, z = 45, coins = 2}, {k = "paint", side = 1, z = 70}}
		local ii = hop(hero, r, s.no, plan)
		hud.Text = "🏨 HOTEL+  |  PHÒNG " .. s.no
		shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 6)
		hero:walk(0, 38, 2.4)
		D.openDrawer(ii.drawers[1])
		collect(hero, ii.drawers[1].coins[1], 15)
		collect(hero, ii.drawers[1].coins[2], 15)
		thought(hero, s.q, 3)
	end

	-- EYES
	hop(hero, r, 72, {{k = "paint", side = -1, z = 28}, {k = "paint", side = 1, z = 62}})
	hud.Text = "🏨 HOTEL+  |  PHÒNG 72"
	shot(V(-9, 8, -6), V(0, 5, 50), V(9, 8, 0), 8)
	local eyes = mkEyes(V(0, 9, 86))
	narrate("Phòng bảy mươi hai. Ở cuối hành lang, một quả cầu đen đầy mắt đang lơ lửng.")
	talk(hero, "Cái gì mà nhiều mắt vậy trời? Nhìn như cái nệm bi-da bị mọc mắt.")
	system("CẢNH BÁO: EYES!\nĐừng nhìn thẳng vào nó. Hãy nhìn đi chỗ khác.", 4)
	talk(hero, "Không được nhìn? Tui có thánh giá mà!")
	system("Thánh giá không có tác dụng với Eyes.", 3)
	talk(hero, "Hả? Cái gì cũng có ngoại lệ hết hả?")
	talk(hero, "Thôi tui nhắm mắt đi qua vậy.")
	tween(fader, .3, {BackgroundTransparency = 0})
	wait_(.4)
	sub.Text = hero.name .. ": Nhắm mắt... nhắm mắt... đi thẳng... đi thẳng..."
	hero:walk(0, 60, 3)
	sub.Text = hero.name .. ": Ái! Đụng cột!"
	wait_(1.6)
	hero:walk(0, 86, 3.5)
	sub.Text = hero.name .. ": Ái! Lại đụng nữa! Cái hành lang này có bao nhiêu cái cột vậy trời!"
	wait_(2)
	sub.Text = ""
	for _, p in ipairs(eyes) do p:Destroy() end
	hop(hero, r, 73, {{k = "paint", side = -1, z = 28}, {k = "paint", side = 1, z = 62}})
	hud.Text = "🏨 HOTEL+  |  PHÒNG 73"
	talk(hero, "Mở mắt được chưa? Chưa chắc. Cho tui mở một mắt trước.")
	talk(hero, "Qua rồi! Tui qua Eyes mà chỉ bị đụng đầu hai lần. Thành tích tốt.")

	local stops3 = {
		{no = 76, q = "Phòng 76. Cái cục u trên đầu tui còn đau."},
		{no = 79, q = "Phòng 79. Hơn bảy mươi rồi. Tui bắt đầu tin là mình đi tới cửa 100 được."},
		{no = 82, q = "Phòng 82. Tui đã quen. Quen hơi, quen cả cái cảm giác lo lắng."},
	}
	for _, s in ipairs(stops3) do
		local plan = {{k = "paint", side = -1, z = 25}, {k = "drawer", side = 1, z = 45, coins = 2}, {k = "paint", side = 1, z = 70}}
		local ii = hop(hero, r, s.no, plan)
		hud.Text = "🏨 HOTEL+  |  PHÒNG " .. s.no
		shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 6)
		hero:walk(0, 38, 2.4)
		D.openDrawer(ii.drawers[1])
		collect(hero, ii.drawers[1].coins[1], 20)
		collect(hero, ii.drawers[1].coins[2], 20)
		thought(hero, s.q, 3)
	end
	system("Tiến độ: 82 / 100.\nGiữ vững. Phía trước có thứ chờ bạn.", 5)
	talk(hero, "Chờ tui? Chờ tui làm gì? Tui đâu có hẹn ai.")
	narrate("Cánh cửa 083 đã hiện ra ở cuối hành lang. Và dưới khe cửa, có một thứ gì đó đang rỉ ra.")
end

-- =================================================
-- CHƯƠNG 4: CỬA 83 - RUSH, SEEK, NỔ TUNG HOTEL+
-- =================================================
function Ch.a4()
	chapter("CHƯƠNG 4: CỬA 83", 0)
	local r = newHall(150, 83)
	local info = D.dress(r, {{k = "paint", side = -1, z = 30}, {k = "drawer", side = 1, z = 45, coins = 2}, {k = "paint", side = 1, z = 100}})
	local hero = mkHero()
	flashlight(hero)
	hero:place(0, 4, 0, r.L)
	setRoom(83)
	setGold(gold)
	setCross(297)
	hud.Text = "🏨 HOTEL+  |  PHÒNG 83"
	shot(V(-9, 8, -6), V(0, 4, 40), V(9, 8, -2), 9)
	fade(false)
	narrate("Phòng tám mươi ba. Hành lang dài một trăm rưỡi, trống trơn, và lạnh như tủ đông.")
	hero:walk(0, 40, 3)
	D.openDrawer(info.drawers[1])
	collect(hero, info.drawers[1].coins[1], 25)
	collect(hero, info.drawers[1].coins[2], 25)
	talk(hero, "Nếu đây là phim kinh dị thì giờ là lúc nhạc nền ngưng.")
	hero:walk(0, 72, 3)
	talk(hero, "Tui thấy gió thổi từ cuối hành lang rồi. Mùi này tui nhớ lắm.")
	task.spawn(flicker, r, 3)
	system("CẢNH BÁO: RUSH ĐANG TỚI!", 3)
	talk(hero, "Rush lần nữa à? Chào cục đen. Hôm trước tui quên xin lỗi bạn.")
	turn(hero, 0, 0, .4)
	shot(V(11, 8, 88), V(0, 5, 40))
	hero:pose(40, 40, 0, 0, .2)
	beatRush(r, hero, -60, 24)
	flash(C(255, 255, 255))
	shot(V(-9, 8, 56), V(0, 5, 50), V(6, 8, 70), 5)
	talk(hero, "Cái đó là lần thứ hai tui đánh bại Rush. Tui cảm thấy mình giống đại hiệp.")
	talk(hero, "Còn hai trăm chín mươi sáu cây. Đủ xài tới cuối game luôn.")
	narrate("Sàn nhà bỗng rung nhẹ. Từ hành lang phía sau, từng bóng đèn tắt dần.")
	hero:pose(0, 0, 0, 0, .3)
	talk(hero, "Khoan. Sao sàn nhà rung? Tui đâu có nhảy.")
	system("CẢNH BÁO: SEEK ĐÃ THỨC DẬY!", 4)
	talk(hero, "Seek?! Con nhân vật đen thui không mặt hôm trước hả?!")
	hero:walk(0, 74, .5)
	turn(hero, 0, 0, .4)
	local seek = mkSeek(0, -10, 0, 60)
	seek.root.CFrame = CFrame.lookAt(V(0, -7, -10), V(0, -7, 60))
	shot(V(13, 9, 92), V(0, 6, 40))
	tween(seek.root, 1.8, {CFrame = CFrame.lookAt(V(0, seek.h, -10), V(0, seek.h, 60))})
	burst(V(0, 1, -10), C(10, 0, 10), 20)
	wait_(1.9)
	narrate("Từ sàn nhà, bóng người đen kịt trồi lên. Không mặt, không áo, không chi tiết nào.")
	talk(hero, "Lần trước tui chạy hết một ngàn hai trăm mét. Lần này tui không chạy nữa.")
	talk(hero, "Tui có hai trăm chín mươi sáu cây thánh giá. Cùng nhau xích nó lại.")
	system("Xích thánh giá: dùng 5 cây xếp ngũ giác để trói một thực thể.", 4)
	task.spawn(seek.dash, seek, 0, 40, 3)
	wait_(.6)
	chainSeek(hero, seek, 0, 40)
	narrate("Tám giây trôi qua. Những sợi xích đỏ rực vỡ tan thành tro.")
	talk(hero, "Tám giây... đúng tám giây... Ai chỉnh thời gian của xích vậy trời?")
	talk(hero, "Còn hai trăm chín mươi mốt cây. Còn đủ để tính chuyện khác.")
	task.spawn(seek.dash, seek, 0, 64, 5)
	shot(V(13, 9, 92), V(0, 6, 56))
	talk(hero, "Nó lại chạy rồi. Nó chạy nhanh hơn cả lúc nãy nữa.")
	talk(hero, "Tui nhớ ông kia dặn là đừng gom hết thánh giá lại một chỗ.")
	talk(hero, "Nhưng chạy không được, trốn không được, xích cũng hết hạn rồi.")
	talk(hero, "Cho tui xin lỗi trước nha, khách sạn Hotel+.")
	system("Ký chủ kích hoạt: TRIỆU HỒI TOÀN BỘ THÁNH GIÁ.\nCảnh báo: Phản ứng cộng hưởng không thể đảo ngược.", 4)
	megaBlast(hero, seek)
	narrate("Cả khách sạn nổ tung. Tường, trần, sàn, từng tấm gỗ bay đi như lá khô.")
	talk(hero, "Á á á! Sàn đâu rồi?! Tui đứng trên cái gì vậy?!")
	system("Hotel+ không còn tồn tại.\nPhát hiện lối thoát bất thường: Tầng 2 - THE MINES.", 4)
	talk(hero, "Tui rớt xuống tầng dưới hả?! Mà tầng nào cũng được, làm ơn có sàn!")
	fallScene(hero, 5, 900)
	setCross(0)
	flash(C(0, 0, 0))
end

-- =================================================
-- HẦM MỎ (THE MINES)
-- =================================================
function D.mines()
	local ROCK = Enum.Material.Slate
	local rockC, darkC, woodC = C(84, 72, 62), C(44, 38, 34), C(110, 78, 48)
	local L = 170
	part(Vector3.new(50, 1, L + 40), V(0, -.5, L / 2), C(96, 82, 68), ROCK)
	part(Vector3.new(1, 30, L + 40), V(-25.5, 15, L / 2), rockC, ROCK)
	part(Vector3.new(1, 30, L + 40), V(25.5, 15, L / 2), rockC, ROCK)
	part(Vector3.new(52, 1, L + 40), V(0, 30.5, L / 2), darkC, ROCK)
	part(Vector3.new(52, 30, 1), V(0, 15, -20.5), darkC, ROCK)
	part(Vector3.new(52, 30, 1), V(0, 15, L + 20.5), darkC, ROCK)
	for _ = 1, 32 do
		local s = math.random(3, 8)
		local x = (math.random() > .5 and 1 or -1) * math.random(11, 22)
		part(Vector3.new(s, s * .8, s), V(x, s * .4, math.random(5, L)), rockC, ROCK)
	end
	for z = 10, L, 24 do
		part(Vector3.new(1.4, 22, 1.4), V(-20, 11, z), woodC, WOOD)
		part(Vector3.new(1.4, 22, 1.4), V(20, 11, z), woodC, WOOD)
		part(Vector3.new(42, 1.4, 1.4), V(0, 22, z), woodC, WOOD)
	end
	for _, x in ipairs({-3, 3}) do
		part(Vector3.new(.5, .4, L + 30), V(x, .2, L / 2), C(120, 120, 130), METAL)
	end
	for z = -10, L + 10, 3 do
		part(Vector3.new(9, .3, .8), V(0, .1, z), woodC, WOOD)
	end
	for z = 0, L, 30 do
		for _, sd in ipairs({-1, 1}) do
			part(Vector3.new(.4, 6, .4), V(sd * 18, 12, z + 12), C(60, 50, 40), METAL)
			local b = ball(1.6, V(sd * 18, 8.6, z + 12), C(255, 190, 90), Enum.Material.Neon)
			local li = Instance.new("PointLight", b)
			li.Range, li.Color, li.Brightness = 26, C(255, 180, 90), 1.2
		end
	end
	-- xe goòng
	part(Vector3.new(6, .6, 8), V(0, 1.6, 70), C(80, 80, 90), METAL)
	part(Vector3.new(.5, 3, 8), V(-3, 3.1, 70), C(100, 100, 112), METAL)
	part(Vector3.new(.5, 3, 8), V(3, 3.1, 70), C(100, 100, 112), METAL)
	part(Vector3.new(6, 3, .5), V(0, 3.1, 66), C(100, 100, 112), METAL)
	part(Vector3.new(6, 3, .5), V(0, 3.1, 74), C(100, 100, 112), METAL)
	for _, p in ipairs({{-2, 66}, {2, 66}, {-2, 74}, {2, 74}}) do
		local w = ball(1.4, V(p[1], .9, p[2]), C(50, 50, 56), METAL)
		w.Name = "BanhXe"
	end
	-- biển
	local plank = part(Vector3.new(16, 3.4, .5), V(0, 14, 24), woodC, WOOD)
	D.label(plank, "THE MINES - TẦNG 2", C(255, 225, 150), 300, 40, Vector3.new(0, 0, -.6))
end

-- =================================================
-- CHƯƠNG 5: THE MINES
-- =================================================
function Ch.a5()
	chapter("CHƯƠNG 5: THE MINES", 0)
	Lighting.FogEnd = 340
	D.mines()
	local hero = mkHero()
	flashlight(hero)
	hero:place(0, 30, 0, 150)
	hero.root.CFrame = hero.root.CFrame + Vector3.new(0, 70, 0)
	setRoom(nil)
	setGold(gold)
	setCross(0)
	hud.Text = "⛏ THE MINES  |  TẦNG 2"
	shot(V(-8, 10, 12), V(0, 8, 30), V(7, 12, 14), 9)
	fade(false)
	narrate("Bóng tối nuốt chửng ánh sáng. Rồi một tiếng 'rầm' nặng nề vang vọng khắp hầm.")
	tween(hero.root, 1.1, {CFrame = hero.root.CFrame - Vector3.new(0, 70, 0)}, Enum.EasingStyle.Quad)
	wait_(1.2)
	crossHit(hero.root.Position - Vector3.new(0, 2, 0), 18)
	smoke(hero.root.Position, C(110, 100, 90), 8)
	hero:fall()
	wait_(1.2)
	talk(hero, "Ái da... lưng tui... xương sườn tui... tui còn mấy cái xương vậy ta...")
	hero:pose(0, 0, 0, 0, .3)
	tween(hero.root, .6, {CFrame = CFrame.lookAt(V(0, hero.h, 30), V(0, hero.h, 150))})
	wait_(.8)
	hero.busy = false
	talk(hero, "Tui sống rồi. Tui còn đèn pin. Tui còn... trời ơi tui mất hết thánh giá rồi.")
	system("Chúc mừng! Bạn đã đến THE MINES (Tầng 2).\nBạn là người chơi đầu tiên vượt qua Tầng 1 bằng cách làm nổ tung nó.\nVàng của bạn: " .. gold .. ". Thánh giá: 0.", 8)
	talk(hero, "Làm nổ tung hả? Tui chỉ muốn thoát Seek thôi mà. Không ai bắt đền tui chứ?")
	talk(hero, "Đồ họa tầng này nhìn như hang động trong Minecraft. Mà đỡ hơn khách sạn kia nhiều.")
	talk(hero, "Biển ghi 'THE MINES'. Đường ray, xe goòng, đèn lồng... nhìn y như bản đồ khai thác mỏ.")
	hero:walk(0, 50, 5)
	narrate("Đâu đó ở phía xa, có tiếng cười khúc khích vọng lại từ trên trần hầm.")
	talk(hero, "Cười gì mà cười? Ai đang cười vậy?")
	narrate("Không ai trả lời. Chỉ có tiếng giọt nước nhỏ xuống từ trần đá.")
	talk(hero, "Tui không thích những chỗ mà nghe tiếng cười mà không thấy người.")
	system("Người chơi xXCrossMasterXx đã vào trận.", 4)
	local pl = upgrade(actor(otherSkin()), "xXCrossMasterXx", C(255, 235, 140))
	pl:place(0, 150, 0, 40)
	shot(V(7, 9, 86), V(0, 6, 120), V(-5, 9, 98), 7)
	talk(hero, "Ủa? Cái bóng đứng đằng kia là ai vậy?")
	pl:joint("RightShoulder", 160, 0, .4)
	talk(pl, "Bạn đúng là không nghe lời tôi chút nào.")
	talk(hero, "Bạn... bạn biết trước cái vụ nổ?!")
	talk(pl, "Tôi đã nói mà. Nhưng không sao. Tầng này mới là chỗ cần thánh giá thiệt.")
	talk(hero, "Vậy cho tui xin lại ba trăm cây được không?")
	talk(pl, "Bạn vừa cho nổ hết rồi, nhớ không? Tôi chỉ còn... hai cây.")
	talk(hero, "Hai cây? Ít vậy? Mà bạn đúng thiệt là người bí ẩn.")
	talk(pl, "Đi thôi. Tôi sẽ chỉ bạn cách sống sót ở đây.")
	talk(hero, "Vâng. Nhưng lần này tui chỉ nghe lời bạn, không cho nổ gì hết nha.")
	narrate("Và như thế, hai kẻ lạ cùng nhau bước sâu vào lòng hầm mỏ tăm tối.")
	fade(true)
	card("HẾT PHẦN 2", 3)
	card("PHẦN 3: THE MINES", 4)
end

-- =================================================
-- CHẠY PHIM
-- =================================================
local oldType = cam.CameraType
local oldTime = Lighting.ClockTime
local wasAnchored = myRoot.Anchored

local function movie()
	local order = {"a0", "a1", "a2", "a3", "a4", "a5"}
	for _, k in ipairs(order) do
		Ch[k]()
	end
end

myRoot.Anchored = true
cam.CameraType = Enum.CameraType.Scriptable
local ok, err = pcall(movie)
if not ok and not tostring(err):find("SKIP") then warn(err) end

stopped = true
G.token = G.token + 1
conn:Disconnect()
idleConn:Disconnect()
followConn:Disconnect()
set:Destroy()
gui:Destroy()
Lighting.ClockTime = oldTime
Lighting.Ambient, Lighting.Brightness = oldAmbient, oldBright
Lighting.FogEnd, Lighting.FogColor = oldFog, oldFogColor
cam.FieldOfView = oldFov
cam.CameraType = oldType
local hum = myChar:FindFirstChildOfClass("Humanoid")
if hum then cam.CameraSubject = hum end
if myRoot.Parent then myRoot.Anchored = wasAnchored end
