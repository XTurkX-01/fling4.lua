--[[  RIP X  |  by rip  |  client side  |  LifeTogether  ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local OLD = PG:FindFirstChild("RIPX_MENU")
if OLD then OLD:Destroy() end

local COL = {
	bg = Color3.fromRGB(6,6,9), panel2 = Color3.fromRGB(20,20,26),
	red = Color3.fromRGB(255,38,56), dim = Color3.fromRGB(132,132,148),
	white = Color3.fromRGB(238,238,244), green = Color3.fromRGB(70,220,140),
}

local conns, cleaned = {}, false
local function track(c) table.insert(conns, c) return c end

local function mk(cls, props)
	local o = Instance.new(cls)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r), Parent = o }) end
local function stroke(o, c, t, tr)
	return mk("UIStroke", { Color = c, Thickness = t or 1, Transparency = tr or 0, Parent = o })
end

local A, F = {}, {}
local antiCount, flingCount = 0, 0
local selectedPlayer = nil
local menuOpen = false

local function recalcCounts()
	local an, fn = 0, 0
	for _ in pairs(A) do an += 1 end
	for _ in pairs(F) do fn += 1 end
	antiCount, flingCount = an, fn
	if _G.__ripFooter then
		_G.__ripFooter.Text = ("ANTI: %d  |  FLING: %d"):format(antiCount, flingCount)
	end
end

local function onAnti(name, state)
	A[name] = state and true or nil
	antiCount = math.max(0, antiCount + (state and 1 or -1))
	recalcCounts()
end

local function onFling(name, state)
	F[name] = state and true or nil
	flingCount = math.max(0, flingCount + (state and 1 or -1))
	recalcCounts()
end

local gui = mk("ScreenGui", {
	Name = "RIPX_MENU", IgnoreGuiInset = true, ResetOnSpawn = false,
	DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = PG,
})

local spins = {}
local function blackHole(parent, scale, pos, coreScale)
	local holder = mk("Frame", { Parent = parent, BackgroundTransparency = 1, Size = UDim2.fromScale(scale, scale),
		Position = pos or UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5) })
	for i = 1, 7 do
		local s = 1 - (i - 1) * 0.085
		local ring = mk("Frame", { Parent = holder, BorderSizePixel = 0, Size = UDim2.fromScale(s, s),
			Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 1 })
		corner(ring, 500)
		local g = mk("UIGradient", { Parent = ring,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 40, 65)),
				ColorSequenceKeypoint.new(0.35, Color3.fromRGB(150, 60, 255)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(60, 140, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 40, 65)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = i * 41 })
		table.insert(spins, { g = g, dir = (i % 2 == 0) and 1 or -1, spd = 5 + i * 3 })
	end
	local core = mk("Frame", { Parent = holder, Size = UDim2.fromScale(coreScale or 0.4, coreScale or 0.4),
		Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 })
	corner(core, 500)
	stroke(core, COL.red, 1, 0.55)
	return holder
end

track(RunService.RenderStepped:Connect(function(dt)
	for i = #spins, 1, -1 do
		local s = spins[i]
		if s.g.Parent then
			s.g.Rotation = (s.g.Rotation + s.dir * s.spd * dt) % 360
		else
			table.remove(spins, i)
		end
	end
end))

local function chain(parent, cx, cy, len, ang, count)
	local holder = mk("Frame", { Parent = parent, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 61 })
	local rad = math.rad(ang)
	for i = 1, count do
		local t = (i - 1) / (count - 1) - 0.5
		local link = mk("Frame", { Parent = holder, Size = UDim2.fromOffset(26, 11), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(cx + math.cos(rad) * t * len, 0, cy + math.sin(rad) * t * len, 0),
			BackgroundColor3 = Color3.fromRGB(198, 198, 210), BorderSizePixel = 0,
			Rotation = (i % 2 == 0) and ang + 90 or ang, ZIndex = 61 })
		corner(link, 6)
		local hole = mk("Frame", { Parent = link, Size = UDim2.new(1, -5, 1, -5), Position = UDim2.fromOffset(2.5, 2.5),
			BackgroundColor3 = Color3.fromRGB(4, 4, 6), BorderSizePixel = 0, ZIndex = 62 })
		corner(hole, 4)
	end
end

local splash = mk("CanvasGroup", { Parent = gui, Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.06,
	BorderSizePixel = 0, ZIndex = 60, GroupTransparency = 0 })

blackHole(splash, 1.9, UDim2.fromScale(0.5, 0.5), 0.24)
chain(splash, 0.5, 0.5, 1.5, 32, 22)
chain(splash, 0.5, 0.5, 1.5, 148, 22)

local glowX = mk("TextLabel", { Parent = splash, Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true,
	Size = UDim2.fromOffset(178, 178), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
	BackgroundTransparency = 1, TextColor3 = COL.red, TextTransparency = 0.55, ZIndex = 62 })
stroke(glowX, COL.red, 9, 0.35)

local bigX = mk("TextLabel", { Parent = splash, Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true,
	Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
	BackgroundTransparency = 1, TextColor3 = COL.red, ZIndex = 63 })
stroke(bigX, COL.red, 2, 0.15)

local byRip = mk("TextLabel", { Parent = splash, Text = "by rip", Font = Enum.Font.GothamMedium, TextSize = 17,
	Size = UDim2.new(0, 260, 0, 22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.615),
	BackgroundTransparency = 1, TextColor3 = COL.dim, TextTransparency = 1, ZIndex = 63 })

local function sideText(txt, pos, size)
	local l = mk("TextLabel", { Parent = splash, Text = txt, Font = Enum.Font.GothamBold, TextSize = 15,
		Size = size, AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, BackgroundTransparency = 1,
		TextColor3 = COL.white, TextTransparency = 1, ZIndex = 63 })
	stroke(l, COL.red, 1, 0.7)
	return l
end

local tTop   = sideText("POWER",  UDim2.fromScale(0.5, 0.13), UDim2.fromOffset(220, 22))
local tLeft  = sideText("X",      UDim2.fromScale(0.12, 0.5), UDim2.fromOffset(120, 60))
local tRight = sideText("STRONG", UDim2.fromScale(0.88, 0.5), UDim2.fromOffset(200, 22))
local tBot   = sideText("GOOD",   UDim2.fromScale(0.5, 0.87), UDim2.fromOffset(220, 22))
tLeft.TextSize = 42

TS:Create(bigX, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(178, 178) }):Play()
task.delay(0.35, function()
	TS:Create(byRip, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
	for _, l in ipairs({ tTop, tLeft, tRight, tBot }) do
		TS:Create(l, TweenInfo.new(0.45), { TextTransparency = 0.3 }):Play()
	end
end)
TS:Create(bigX, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { TextTransparency = 0.25 }):Play()

--------------------------------------------------------------------------------
local main = mk("Frame", { Parent = gui, Visible = false, ZIndex = 20,
	Size = UDim2.fromOffset(560, 420), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = COL.bg, BorderSizePixel = 0 })
corner(main, 14)
stroke(main, COL.red, 1.5, 0.45)

local scaleObj = mk("UIScale", { Parent = main, Scale = 1 })

local function fitScreen()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local s = math.clamp(math.min(vp.X / 620, vp.Y / 470), 0.45, 1)
	scaleObj.Scale = s
	local halfW, halfH = 280 * s, 210 * s
	local cx = math.clamp(main.AbsolutePosition.X + main.AbsoluteSize.X / 2, halfW + 4, vp.X - halfW - 4)
	local cy = math.clamp(main.AbsolutePosition.Y + main.AbsoluteSize.Y / 2, halfH + 4, vp.Y - halfH - 4)
	main.Position = UDim2.fromOffset(cx, cy)
end

task.spawn(function()
	while gui.Parent do
		fitScreen()
		task.wait(0.4)
	end
end)

local bhHolder = mk("Frame", { Parent = main, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true })
corner(bhHolder, 14)
blackHole(bhHolder, 1.5, UDim2.fromScale(0.5, 0.5), 0.3)
local shade = mk("Frame", { Parent = main, Size = UDim2.fromScale(1, 1), BackgroundColor3 = COL.bg,
	BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 2 })
corner(shade, 14)

local function plane(pos, rot, s)
	local h = mk("Frame", { Parent = main, Size = UDim2.fromOffset(230 * s, 230 * s), Position = pos,
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Rotation = rot, ZIndex = 3 })
	local function part(sz, p, r, c)
		local f = mk("Frame", { Parent = h, Size = sz, Position = p, AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = COL.white, BackgroundTransparency = 0.88, BorderSizePixel = 0, Rotation = r, ZIndex = 3 })
		corner(f, c)
	end
	part(UDim2.fromOffset(190, 11), UDim2.fromScale(0.5, 0.5), 0, 6)
	part(UDim2.fromOffset(26, 11), UDim2.fromScale(0.93, 0.5), 0, 6)
	part(UDim2.fromOffset(86, 9), UDim2.fromScale(0.52, 0.42), -26, 5)
	part(UDim2.fromOffset(86, 9), UDim2.fromScale(0.52, 0.58), 26, 5)
	part(UDim2.fromOffset(40, 8), UDim2.fromScale(0.13, 0.42), -34, 4)
	part(UDim2.fromOffset(34, 8), UDim2.fromScale(0.13, 0.5), 74, 4)
end
plane(UDim2.fromScale(0.28, 0.36), -14, 1)
plane(UDim2.fromScale(0.74, 0.72), 16, 0.85)

local header = mk("Frame", { Parent = main, Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, ZIndex = 10, Active = true })
local logo = mk("TextLabel", { Parent = header, Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true,
	Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(16, 14), BackgroundTransparency = 1,
	TextColor3 = COL.red, ZIndex = 10 })
stroke(logo, COL.red, 1.5, 0.2)

mk("TextLabel", { Parent = header, Text = "RIP X", Font = Enum.Font.GothamBlack, TextSize = 19,
	Size = UDim2.new(0, 200, 0, 20), Position = UDim2.fromOffset(58, 13), BackgroundTransparency = 1,
	TextColor3 = COL.white, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
mk("TextLabel", { Parent = header, Text = "by rip  •  LifeTogether", Font = Enum.Font.GothamMedium, TextSize = 11,
	Size = UDim2.new(0, 240, 0, 14), Position = UDim2.fromOffset(59, 34), BackgroundTransparency = 1,
	TextColor3 = COL.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })

local closeBtn = mk("TextButton", { Parent = header, Text = "X", Font = Enum.Font.GothamBold, TextSize = 14,
	Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -46, 0, 16), BackgroundColor3 = COL.panel2,
	BackgroundTransparency = 0.2, TextColor3 = COL.white, BorderSizePixel = 0, ZIndex = 10, AutoButtonColor = false })
corner(closeBtn, 8)
stroke(closeBtn, COL.red, 1, 0.5)

mk("Frame", { Parent = main, Size = UDim2.new(1, -32, 0, 1), Position = UDim2.fromOffset(16, 62),
	BackgroundColor3 = COL.red, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 10 })

local tabBar = mk("Frame", { Parent = main, Size = UDim2.new(1, -32, 0, 28), Position = UDim2.fromOffset(16, 72),
	BackgroundTransparency = 1, ZIndex = 10 })
mk("UIListLayout", { Parent = tabBar, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5) })

local pages, tabButtons = {}, {}

local function makeTab(label, index)
	local b = mk("TextButton", { Parent = tabBar, Text = label, Font = Enum.Font.GothamBold, TextSize = 10,
		Size = UDim2.new(0.25, -4, 1, 0), BackgroundColor3 = COL.panel2, TextColor3 = COL.dim,
		BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = index, ZIndex = 10 })
	corner(b, 7)
	local s = stroke(b, COL.red, 1, 0.7)
	local page = mk("Frame", { Parent = main, Size = UDim2.new(1, -24, 1, -248), Position = UDim2.fromOffset(12, 108),
		BackgroundTransparency = 1, Visible = false, ZIndex = 9 })
	pages[index] = page
	tabButtons[index] = { btn = b, stroke = s }
	b.MouseButton1Click:Connect(function()
		for i, t in pairs(tabButtons) do
			pages[i].Visible = (i == index)
			TS:Create(t.btn, TweenInfo.new(0.15), {
				TextColor3 = (i == index) and COL.white or COL.dim,
				BackgroundColor3 = (i == index) and COL.red or COL.panel2 }):Play()
			t.stroke.Transparency = (i == index) and 0.2 or 0.7
		end
		if index == 3 then refreshTargets() end
		if index == 4 then refreshCarStatus() end
	end)
	return page
end

local antiPage   = makeTab("ANTI", 1)
local flingPage  = makeTab("FLING", 2)
local targetPage = makeTab("TARGET", 3)
local carPage    = makeTab("CAR", 4)

local function makeScroll(parent)
	local sf = mk("ScrollingFrame", { Parent = parent, Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 8, 11), BackgroundTransparency = 0.45, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = COL.red, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 9 })
	corner(sf, 10)
	mk("UIPadding", { Parent = sf, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
	mk("UIListLayout", { Parent = sf, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
	return sf
end

local antiScroll, flingScroll, carScroll = makeScroll(antiPage), makeScroll(flingPage), makeScroll(carPage)
local allRows = { anti = {}, fling = {} }

local function makeRow(parent, name, order, group, cb)
	local row = mk("Frame", { Parent = parent, Size = UDim2.new(1, -4, 0, 32), LayoutOrder = order,
		BackgroundColor3 = COL.panel2, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 9 })
	corner(row, 7)
	mk("TextLabel", { Parent = row, Text = name, Font = Enum.Font.GothamMedium, TextSize = 11,
		Size = UDim2.new(1, -58, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
		TextColor3 = COL.white, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	local sw = mk("Frame", { Parent = row, Size = UDim2.fromOffset(34, 17), Position = UDim2.new(1, -44, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(38, 38, 46), BorderSizePixel = 0, ZIndex = 9 })
	corner(sw, 9)
	local knob = mk("Frame", { Parent = sw, Size = UDim2.fromOffset(13, 13), Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = Color3.fromRGB(170, 170, 182), BorderSizePixel = 0, ZIndex = 10 })
	corner(knob, 6)
	local btn = mk("TextButton", { Parent = row, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 11 })
	local state = false
	local function set(v)
		if state == v then return end
		state = v
		TS:Create(sw, TweenInfo.new(0.15), { BackgroundColor3 = state and COL.red or Color3.fromRGB(38, 38, 46) }):Play()
		TS:Create(knob, TweenInfo.new(0.15), { Position = state and UDim2.fromOffset(19, 2) or UDim2.fromOffset(2, 2),
			BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(170, 170, 182) }):Play()
		cb(name, state)
	end
	btn.MouseButton1Click:Connect(function() set(not state) end)
	table.insert(allRows[group], set)
end

local ANTI = {
	"Anti Fling","Anti Player Fling","Anti Car Fling","Anti Vehicle Fling","Anti Loop Fling",
	"Anti Click Fling","Anti Touch Fling","Anti Teleport Fling","Anti Velocity Fling","Anti Angular Velocity",
	"Anti CFrame Fling","Anti Physics Fling","Anti Collision Fling","Anti Ragdoll","Anti Knockback",
	"Anti Launch","Anti Spin","Anti Orbit","Anti Bounce","Anti Push",
	"Anti Pull","Anti Magnetic Fling","Anti Proximity Fling","Anti Target Fling","Anti Follow Fling",
	"Anti Chase Fling","Anti Random Fling","Anti Directional Fling","Anti Mass Fling","Anti Part Fling",
	"Anti Accessory Fling","Anti Seat Fling","Anti Unseat Fling","Anti Ground Fling","Anti Air Fling",
	"Anti Sky Fling","Anti Multi-Target Fling","Anti Continuous Fling","Anti Repeated Fling","Anti Vehicle Ram",
	"Anti Car Ram","Anti Car Spin","Anti Car Orbit","Anti Car Launch","Anti Car Teleport",
	"Anti Car Velocity","Anti Car Collision","Anti Network Ownership Abuse","Anti Character Displacement","Anti Physics Exploit",
}

local FLING = {
	"Player Fling","Car Fling","Vehicle Fling","Loop Fling","Click Fling",
	"Touch Fling","Tool Fling","Teleport Fling","Target Fling","Orbit Fling",
	"Spin Fling","Velocity Fling","Angular Velocity Fling","CFrame Fling","BodyVelocity Fling",
	"Constraint Fling","Seat Fling","Unseat Fling","Collision Fling","Wall Fling",
	"Ground Fling","Sky Fling","Air Fling","Jump Fling","Bounce Fling",
	"Launch Fling","Rocket Fling","Slingshot Fling","Magnetic Fling","Attraction Fling",
	"Repulsion Fling","Proximity Fling","Radius Fling","Area Fling","Mass Fling",
	"Part Fling","Accessory Fling","Ragdoll Fling","Spinbot Fling","Follow Fling",
	"Chase Fling","Predictive Fling","Random Fling","Directional Fling","Circular Fling",
	"Spiral Fling","Multi-Target Fling","Sequential Fling","Nearest Player Fling","Selected Player Fling",
	"All Players Fling","Team Fling","Vehicle Loop Fling","Car Spin Fling","Car Orbit Fling",
	"Car Teleport Fling","Car Launch Fling","Car Ram Fling","Car Chase Fling","Car Follow Fling",
	"Car Click Fling","Car Target Fling","Car Predictive Fling","Car Multi-Target Fling","Car Rotation Fling",
	"Car Velocity Fling","Car Bounce Fling","Car Drift Fling","Car Slingshot Fling","Car Return Fling",
	"Car Reposition Fling","Continuous Fling","Burst Fling","Delayed Fling","Repeated Fling",
	"Smart Fling","Adaptive Fling","Physics-Based Fling","Network Ownership Fling","Hybrid Fling",
}

for i, n in ipairs(ANTI) do makeRow(antiScroll, n, i, "anti", onAnti) end
for i, n in ipairs(FLING) do makeRow(flingScroll, n, i, "fling", onFling) end

--------------------------------------------------------------------------------
local toast = mk("TextLabel", { Parent = main, Text = "", Font = Enum.Font.GothamBold, TextSize = 12,
	Size = UDim2.new(1, -40, 0, 22), Position = UDim2.new(0, 20, 1, -136), BackgroundTransparency = 1,
	TextColor3 = COL.green, TextTransparency = 1, ZIndex = 30, TextXAlignment = Enum.TextXAlignment.Center })

local toastToken = 0
local function notify(msg, bad)
	toastToken += 1
	local my = toastToken
	toast.Text = msg
	toast.TextColor3 = bad and COL.red or COL.green
	TS:Create(toast, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
	task.delay(1.6, function()
		if toastToken == my then
			TS:Create(toast, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		end
	end)
end

--------------------------------------------------------------------------------
local function root()
	local c = LP.Character
	return c, c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end

-- tek ortak oyuncu toplama
local function collect()
	local out = {}
	local _, r0 = root()
	if not r0 then return out end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health > 0 then
				table.insert(out, { plr = p, root = r, hum = h, dist = (r.Position - r0.Position).Magnitude })
			end
		end
	end
	table.sort(out, function(a, b) return a.dist < b.dist end)
	return out
end

local function validTargets() return collect() end

local function isAlive(e)
	return e and e.root and e.root.Parent and e.hum and e.hum.Health > 0
end

-- seçili hedef geçerliyse onu, değilse (fallback açıksa) en yakını döndürür
local function resolveTarget(fallback, quiet)
	local list = collect()
	if #list == 0 then
		if not quiet then notify("Oyuncu yok", true) end
		return nil
	end
	if selectedPlayer then
		for _, e in ipairs(list) do
			if e.plr == selectedPlayer then return e end
		end
		if not quiet then notify("Hedef kayboldu, en yakın kullanılıyor") end
	end
	if not fallback then return nil end
	selectedPlayer = list[1].plr
	refreshTargetLabel()
	return list[1]
end

local targetLabel
local function refreshTargetLabel()
	if not targetLabel then return end
	if selectedPlayer and selectedPlayer.Parent then
		targetLabel.Text = "HEDEF: " .. selectedPlayer.Name
		targetLabel.TextColor3 = COL.red
	else
		selectedPlayer = nil
		targetLabel.Text = "HEDEF: YOK"
		targetLabel.TextColor3 = COL.dim
	end
end

local function cycleTarget(step)
	local list = collect()
	if #list == 0 then
		selectedPlayer = nil
		refreshTargetLabel()
		notify("Oyuncu yok", true)
		return
	end
	local idx = 0
	for i, e in ipairs(list) do
		if e.plr == selectedPlayer then idx = i break end
	end
	idx = ((idx - 1 + step) % #list) + 1
	selectedPlayer = list[idx].plr
	refreshTargetLabel()
	refreshTargets()
end

--------------------------------------------------------------------------------
local targetScroll = makeScroll(targetPage)
local rowPool = {}

local function makeTargetRow()
	local row = mk("TextButton", { Parent = targetScroll, Size = UDim2.new(1, -4, 0, 34),
		BackgroundColor3 = COL.panel2, BackgroundTransparency = 0.25, BorderSizePixel = 0,
		Text = "", AutoButtonColor = false, ZIndex = 9, Visible = false })
	corner(row, 7)
	local lab = mk("TextLabel", { Parent = row, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12,
		Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
		TextColor3 = COL.white, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	row.Value = nil
	row.MouseButton1Click:Connect(function()
		selectedPlayer = row.Value
		refreshTargets()
		refreshTargetLabel()
	end)
	return row, lab
end

local function refreshTargets()
	local list = collect()
	local need = #list + 1
	while #rowPool < need do
		local row, lab = makeTargetRow()
		table.insert(rowPool, { row = row, lab = lab })
	end
	for i = 1, need do
		local entry = rowPool[i]
		local row, lab = entry.row, entry.lab
		row.Visible = true
		row.LayoutOrder = i
		local name, value
		if i == 1 then
			name, value = "-- HEDEF YOK --", nil
		else
			local e = list[i - 1]
			name, value = ("%s   (%dm)"):format(e.plr.Name, math.floor(e.dist)), e.plr
		end
		lab.Text = name
		row.Value = value
		local sel = (selectedPlayer == value)
		row.BackgroundColor3 = sel and COL.red or COL.panel2
		row.BackgroundTransparency = sel and 0.15 or 0.25
	end
	for i = need + 1, #rowPool do rowPool[i].row.Visible = false end
end

track(Players.PlayerAdded:Connect(function() refreshTargets() end))
track(Players.PlayerRemoving:Connect(function(p)
	if selectedPlayer == p then selectedPlayer = nil end
	refreshTargets()
	refreshTargetLabel()
end))

-- geçerlilik döngüsü (rebuild yok)
task.spawn(function()
	while gui.Parent do
		task.wait(2)
		if selectedPlayer and not selectedPlayer.Parent then
			selectedPlayer = nil
			refreshTargetLabel()
			refreshTargets()
		end
	end
end)

--------------------------------------------------------------------------------
-- ARABA
--------------------------------------------------------------------------------
local function ownerMatches(inst)
	for _, key in ipairs({ "Owner", "owner", "OwnerName", "Player", "Plr", "UserId", "OwnerId" }) do
		local okA, attr = pcall(function() return inst:GetAttribute(key) end)
		if okA and attr ~= nil then
			if type(attr) == "string" then
				local low = attr:lower()
				if low == LP.Name:lower() or low == LP.DisplayName:lower() then return true end
			elseif type(attr) == "number" and attr == LP.UserId then
				return true
			end
		end
		local child = inst:FindFirstChild(key)
		if child and child:IsA("ValueBase") then
			local v = child.Value
			if type(v) == "string" and (v:lower() == LP.Name:lower() or v:lower() == LP.DisplayName:lower()) then return true end
			if type(v) == "number" and v == LP.UserId then return true end
			if child:IsA("ObjectValue") and v == LP then return true end
		end
	end
	return false
end

local function carOf(model)
	if not model or not model:IsA("Model") then return nil end
	return model:FindFirstChildWhichIsA("VehicleSeat", true)
		or model:FindFirstChildWhichIsA("Seat", true)
		or model.PrimaryPart
end

local carCache, carCacheAt = nil, 0

local function getCar(force)
	local now = os.clock()
	if not force and carCache and carCache.Parent and now - carCacheAt < 0.5 then
		return carCache
	end
	carCache = nil
	carCacheAt = now
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart then
		local m = hum.SeatPart:FindFirstAncestorOfClass("Model")
		if m and carOf(m) then
			carCache = m
			return m
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Model") and d:FindFirstChildWhichIsA("VehicleSeat", true) then
			if ownerMatches(d) then carCache = d return d end
			if d.Name:lower():find(LP.Name:lower(), 1, true) then carCache = d return d end
		end
	end
	return nil
end

local carStatus
local function refreshCarStatus()
	if not carStatus then return end
	local car = getCar(true)
	if car then
		carStatus.Text = "ARABA: " .. car.Name
		carStatus.TextColor3 = COL.green
	else
		carStatus.Text = "ARABA: YOK (araba çağır)"
		carStatus.TextColor3 = COL.dim
	end
end

local function summonCar()
	local car = getCar(true)
	if not car then return notify("Araba bulunamadı", true) end
	local _, r = root()
	if not r then return notify("Karakter yok", true) end
	car:PivotTo(CFrame.new(r.Position + r.CFrame.LookVector * 8 + Vector3.new(0, 3, 0)))
	notify("Araba yanına alındı")
end

local function sitCar()
	local car = getCar(true)
	if not car then return notify("Araba bulunamadı", true) end
	local seat = car:FindFirstChildWhichIsA("VehicleSeat", true) or car:FindFirstChildWhichIsA("Seat", true)
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if not seat or not hum then return notify("Koltuk yok", true) end
	if hum.SeatPart then hum.Sit = false else seat:Sit(hum) end
	notify("Koltuk değiştirildi")
end

local function carApply(kind, t, power)
	local car = getCar(true)
	if not car or not isAlive(t) then
		local _, r = root()
		if not r or not isAlive(t) then return end
		local d = t.root.Position - r.Position
		if d.Magnitude < 0.5 then d = Vector3.new(1, 0, 0) end
		t.root.AssemblyLinearVelocity = d.Unit * power + Vector3.new(0, power * 0.4, 0)
		return
	end
	local seat = carOf(car)
	if not seat then return end
	local base = t.root.Position

	if kind == "orbit" then
		local ang = tick() * 4
		car:PivotTo(CFrame.new(base + Vector3.new(math.cos(ang) * 9, 3, math.sin(ang) * 9)))
		return
	elseif kind == "teleport" then
		car:PivotTo(CFrame.new(base + Vector3.new(0, 30, 0)))
		return
	elseif kind == "bounce" then
		car:PivotTo(CFrame.new(base + Vector3.new(0, 2, 0)))
		seat.AssemblyLinearVelocity = Vector3.new(0, power, 0)
		return
	end

	car:PivotTo(CFrame.new(base + Vector3.new(0, 3, 0)))
	task.wait(0.05)
	local d = t.root.Position - seat.Position
	if d.Magnitude < 0.6 then d = Vector3.new(1, 0, 0) end
	d = d.Unit

	if kind == "spin" then
		seat.AssemblyAngularVelocity = Vector3.new(0, power * 8, 0)
	elseif kind == "launch" then
		seat.AssemblyLinearVelocity = Vector3.new(d.X * power * 0.4, power * 1.5, d.Z * power * 0.4)
	elseif kind == "drift" then
		seat.AssemblyLinearVelocity = Vector3.new(d.X * power * 0.4, 0, d.Z * power)
		seat.AssemblyAngularVelocity = Vector3.new(0, power * 4, 0)
	elseif kind == "chase" then
		seat.AssemblyLinearVelocity = d * power * 1.2
	elseif kind == "predict" then
		seat.AssemblyLinearVelocity = (d + Vector3.new(0, 0.6, 0)) * power * 1.3
	else
		seat.AssemblyLinearVelocity = d * power + Vector3.new(0, power * 0.4, 0)
		seat.AssemblyAngularVelocity = Vector3.new(power, power, power)
	end
end

local function carFling(target, power)
	if not isAlive(target) then return notify("Hedef yok", true) end
	carApply("ram", target, power)
	notify("Araba fırlatıldı → " .. target.plr.Name)
end

carStatus = mk("TextLabel", { Parent = carScroll, Text = "ARABA: ...", Font = Enum.Font.Code, TextSize = 11,
	Size = UDim2.new(1, -4, 0, 22), BackgroundTransparency = 1, TextColor3 = COL.dim,
	TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 10 })

local function carBtn(label, color, cb)
	local b = mk("TextButton", { Parent = carScroll, Text = label, Font = Enum.Font.GothamBold, TextSize = 11,
		Size = UDim2.new(1, -4, 0, 34), BackgroundColor3 = color, TextColor3 = COL.white,
		BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 10 })
	b.LayoutOrder = 2 + #carScroll:GetChildren()
	corner(b, 7)
	b.MouseButton1Click:Connect(cb)
	return b
end

carBtn("ARABA ÇAĞIR", COL.panel2, summonCar)
carBtn("ARABAYA OTUR / KALK", COL.panel2, sitCar)
carBtn("ARABAYI HEDEFE IŞINLA", COL.panel2, function()
	local t = resolveTarget(true)
	if not t then return end
	local car = getCar(true)
	if not car then return notify("Araba bulunamadı", true) end
	car:PivotTo(CFrame.new(t.root.Position + Vector3.new(0, 4, 0)))
	notify("Araba hedefe taşındı")
end)
carBtn("ARABA İLE FLING (güçlü)", COL.red, function()
	local t = resolveTarget(true)
	if not t then return end
	task.spawn(carFling, t, 320)
end)
carBtn("ARABA İLE FLING (hafif)", COL.panel2, function()
	local t = resolveTarget(true)
	if not t then return end
	task.spawn(carFling, t, 140)
end)
carBtn("ARABA DURUMUNU YENİLE", COL.panel2, function()
	refreshCarStatus()
	notify("Yenilendi")
end)

refreshCarStatus()

--------------------------------------------------------------------------------
local targetBar = mk("Frame", { Parent = main, Size = UDim2.new(1, -24, 0, 26), Position = UDim2.new(0, 12, 1, -110),
	BackgroundColor3 = COL.panel2, BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 12 })
corner(targetBar, 8)

local function barBtn(txt, x, w, right, cb)
	local b = mk("TextButton", { Parent = targetBar, Text = txt, Font = Enum.Font.GothamBold, TextSize = 12,
		Size = UDim2.fromOffset(w, 20),
		Position = right and UDim2.new(1, x, 0.5, -10) or UDim2.new(0, x, 0.5, -10),
		BackgroundColor3 = COL.panel2, TextColor3 = COL.white, BorderSizePixel = 0,
		AutoButtonColor = false, ZIndex = 13 })
	corner(b, 6)
	b.MouseButton1Click:Connect(cb)
	return b
end

barBtn("<", 4, 26, false, function() cycleTarget(-1) end)
barBtn(">", 32, 26, false, function() cycleTarget(1) end)

targetLabel = mk("TextLabel", { Parent = targetBar, Text = "HEDEF: YOK", Font = Enum.Font.GothamBold, TextSize = 11,
	Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(64, 0), BackgroundTransparency = 1,
	TextColor3 = COL.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })

barBtn("EN YAKIN", -84, 78, true, function()
	local list = collect()
	if #list == 0 then return notify("Oyuncu yok", true) end
	selectedPlayer = list[1].plr
	refreshTargetLabel()
	refreshTargets()
	notify("En yakın: " .. list[1].plr.Name)
end)

local actionRow = mk("Frame", { Parent = main, Size = UDim2.new(1, -24, 0, 34), Position = UDim2.new(0, 12, 1, -80),
	BackgroundTransparency = 1, ZIndex = 12 })

local function actBtn(txt, x, w, color, cb)
	local b = mk("TextButton", { Parent = actionRow, Text = txt, Font = Enum.Font.GothamBlack, TextSize = 12,
		Size = UDim2.new(w / 536, -4, 1, 0), Position = UDim2.new(x / 536, 0, 0, 0),
		BackgroundColor3 = color, TextColor3 = COL.white, BorderSizePixel = 0,
		AutoButtonColor = false, ZIndex = 13 })
	corner(b, 8)
	b.MouseButton1Click:Connect(cb)
	return b
end

actBtn("FLING", 0, 150, COL.red, function()
	local t = resolveTarget(true)
	if not t then return end
	local _, r = root()
	local d = t.root.Position - (r and r.Position or Vector3.zero)
	if d.Magnitude < 1 then d = Vector3.new(1, 0, 0) end
	t.root.AssemblyLinearVelocity = d.Unit * 260 + Vector3.new(0, 110, 0)
	t.root.AssemblyAngularVelocity = Vector3.new(400, 400, 400)
	notify("Fling → " .. t.plr.Name)
end)

actBtn("CAR FLING", 156, 190, COL.red, function()
	local t = resolveTarget(true)
	if not t then return end
	task.spawn(carFling, t, 320)
end)

actBtn("ARABA", 352, 100, COL.panel2, summonCar)
actBtn("OTUR", 458, 78, COL.panel2, sitCar)

--------------------------------------------------------------------------------
local footer = mk("Frame", { Parent = main, Size = UDim2.new(1, -24, 0, 22), Position = UDim2.new(0, 12, 1, -42),
	BackgroundTransparency = 1, ZIndex = 10 })

_G.__ripFooter = mk("TextLabel", { Parent = footer, Text = "ANTI: 0  |  FLING: 0", Font = Enum.Font.Code, TextSize = 11,
	Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1, TextColor3 = COL.dim,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })

local function bulkBtn(txt, x, isOn, cb)
	local b = mk("TextButton", { Parent = footer, Text = txt, Font = Enum.Font.GothamBold, TextSize = 10,
		Size = UDim2.fromOffset(62, 18), Position = UDim2.new(1, -128 + x, 0.5, -9),
		BackgroundColor3 = isOn and COL.red or COL.panel2, TextColor3 = COL.white,
		BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 10 })
	corner(b, 5)
	b.MouseButton1Click:Connect(cb)
	return b
end

bulkBtn("ALL ON", 0, false, function()
	for _, set in ipairs(allRows.anti) do set(true) end
	for _, set in ipairs(allRows.fling) do set(true) end
	recalcCounts()
end)

bulkBtn("ALL OFF", 66, false, function()
	for _, set in ipairs(allRows.anti) do set(false) end
	for _, set in ipairs(allRows.fling) do set(false) end
	recalcCounts()
end)

pages[1].Visible = true
tabButtons[1].btn.TextColor3 = COL.white
tabButtons[1].btn.BackgroundColor3 = COL.red
tabButtons[1].stroke.Transparency = 0.2
refreshTargetLabel()

--------------------------------------------------------------------------------
local function drag(frame, handle)
	local dragging, startPos, startMouse = false, nil, nil
	track(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startPos, startMouse = true, frame.Position, i.Position
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local k = 1 / math.max(scaleObj.Scale, 0.05)
			local d = (i.Position - startMouse) * k
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end
drag(main, header)

local orbHolder = mk("Frame", { Parent = gui, Size = UDim2.fromOffset(58, 58), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.07, 0.85), BackgroundTransparency = 1, ZIndex = 40, Visible = false })

local orb = mk("Frame", { Parent = orbHolder, Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 40 })
corner(orb, 500)
stroke(orb, Color3.fromRGB(10, 10, 14), 2, 0.15)

local orbGrad = mk("UIGradient", { Parent = orb, Rotation = 0,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.48, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(10, 10, 14)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 14)),
	}) })

mk("TextLabel", { Parent = orb, Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true,
	Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1, TextColor3 = COL.red, ZIndex = 41 })

local orbHit = mk("TextButton", { Parent = orbHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	Text = "", ZIndex = 42, AutoButtonColor = false })

track(RunService.RenderStepped:Connect(function(dt)
	orbGrad.Rotation = (orbGrad.Rotation + 70 * dt) % 360
end))

local function setMenu(open)
	if menuOpen == open then return end
	menuOpen = open
	if open then
		main.Visible = true
		main.Size = UDim2.fromOffset(510, 370)
		TS:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(560, 420) }):Play()
		TS:Create(orbHolder, TweenInfo.new(0.25), { Size = UDim2.fromOffset(44, 44) }):Play()
		refreshTargetLabel()
		refreshTargets()
	else
		TS:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromOffset(490, 350) }):Play()
		TS:Create(orbHolder, TweenInfo.new(0.25), { Size = UDim2.fromOffset(58, 58) }):Play()
		task.delay(0.2, function()
			if not menuOpen then main.Visible = false end
		end)
	end
end

closeBtn.MouseButton1Click:Connect(function() setMenu(false) end)

do
	local down, moved, downPos = false, false, nil
	track(orbHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			down, moved, downPos = true, false, i.Position
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if down and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			if (i.Position - downPos).Magnitude > 6 then
				moved = true
				orbHolder.Position = UDim2.new(0, i.Position.X, 0, i.Position.Y)
			end
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if down and not moved then setMenu(not menuOpen) end
			down = false
		end
	end))
end

--------------------------------------------------------------------------------
-- ANTI MOTORU
--------------------------------------------------------------------------------
local lastCF, lastPos = nil, nil
local massRec = {}
local H = {}

track(LP.CharacterAdded:Connect(function()
	lastCF, lastPos = nil, nil
end))

local function nearPlayers(radius)
	local out = {}
	local _, r0 = root()
	if not r0 then return out end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - r0.Position).Magnitude <= radius then table.insert(out, r) end
		end
	end
	return out
end

local function hardClamp(r, lim)
	local v = r.AssemblyLinearVelocity
	if v.Magnitude > lim then r.AssemblyLinearVelocity = v.Unit * lim end
end

local function dampNear(r, radius, factor)
	if #nearPlayers(radius) > 0 then r.AssemblyLinearVelocity = r.AssemblyLinearVelocity * factor end
end

local function massless(char)
	if not char then return end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			if massRec[d] == nil then massRec[d] = d.Massless end
			if not d.Massless then d.Massless = true end
		end
	end
end

local function restoreMass()
	for p, v in pairs(massRec) do
		if p.Parent then pcall(function() p.Massless = v end) end
	end
	massRec = {}
end

local function restoreCF(r)
	if lastCF and (r.Position - lastCF.Position).Magnitude > 12 then r.CFrame = lastCF end
end

H["Anti Fling"] = function(r) hardClamp(r, 45) end
H["Anti Player Fling"] = function(r) dampNear(r, 18, 0.4) end
H["Anti Car Fling"] = function(r, hum)
	local car = getCar()
	if car and hum and hum.SeatPart then hardClamp(r, 30) end
	if r.AssemblyLinearVelocity.Magnitude > 60 then hardClamp(r, 40) end
end
H["Anti Vehicle Fling"] = function(r) dampNear(r, 22, 0.5) end
H["Anti Loop Fling"] = function(r) hardClamp(r, 38) end
H["Anti Click Fling"] = function() end
H["Anti Touch Fling"] = function() end
H["Anti Teleport Fling"] = restoreCF
H["Anti Velocity Fling"] = function(r) hardClamp(r, 30) end
H["Anti Angular Velocity"] = function(r) r.AssemblyAngularVelocity = Vector3.zero end
H["Anti CFrame Fling"] = restoreCF
H["Anti Physics Fling"] = function(r, hum)
	if hum:GetState() == Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
	hardClamp(r, 40)
end
H["Anti Collision Fling"] = function(r) if not r.CanCollide then r.CanCollide = true end end
H["Anti Ragdoll"] = function(_, hum)
	if hum.PlatformStand then hum.PlatformStand = false end
	if hum:GetState() == Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
end
H["Anti Knockback"] = function(r) if r.AssemblyLinearVelocity.Magnitude > 55 then dampNear(r, 16, 0.35) end end
H["Anti Launch"] = function(r)
	local v = r.AssemblyLinearVelocity
	if v.Y > 60 then r.AssemblyLinearVelocity = Vector3.new(v.X, 60, v.Z) end
end
H["Anti Spin"] = function(r) r.AssemblyAngularVelocity = Vector3.zero end
H["Anti Orbit"] = function(r) if lastPos and (r.Position - lastPos).Magnitude > 10 then r.CFrame = lastCF or r.CFrame end end
H["Anti Bounce"] = function(r)
	local v = r.AssemblyLinearVelocity
	if v.Y < -85 then r.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z) end
end
H["Anti Push"] = function(r)
	local v = r.AssemblyLinearVelocity
	r.AssemblyLinearVelocity = Vector3.new(v.X * 0.5, v.Y, v.Z * 0.5)
end
H["Anti Pull"] = function(r)
	if lastPos and (r.Position - lastPos).Magnitude > 8 then
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(v.X * 0.3, v.Y, v.Z * 0.3)
	end
end
H["Anti Magnetic Fling"] = function(r) dampNear(r, 20, 0.35) end
H["Anti Proximity Fling"] = function(r) dampNear(r, 25, 0.4) end
H["Anti Target Fling"] = function(r) dampNear(r, 12, 0.3) end
H["Anti Follow Fling"] = function(r)
	if #nearPlayers(10) > 0 then
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(v.X * 0.25, v.Y, v.Z * 0.25)
	end
end
H["Anti Chase Fling"] = function(r) dampNear(r, 15, 0.35) end
H["Anti Random Fling"] = function(r) if math.random() > 0.5 then hardClamp(r, 42) end end
H["Anti Directional Fling"] = function(r)
	local v = r.AssemblyLinearVelocity
	if v.Magnitude > 50 then r.AssemblyLinearVelocity = v.Unit * 50 end
end
H["Anti Mass Fling"] = function(_, _, c) massless(c) end
H["Anti Part Fling"] = function(_, _, c) massless(c) end
H["Anti Accessory Fling"] = function(_, _, c) massless(c) end
H["Anti Seat Fling"] = function(_, hum)
	if A["Anti Unseat Fling"] then return end
	if hum.Sit then hum.Sit = false end
end
H["Anti Unseat Fling"] = function(_, hum)
	if A["Anti Seat Fling"] then return end
	if hum.SeatPart and not hum.Sit then hum.Sit = true end
end
H["Anti Ground Fling"] = function(r)
	local v = r.AssemblyLinearVelocity
	if math.abs(v.Y) > 80 then r.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z) end
end
H["Anti Air Fling"] = function(r)
	if lastPos and math.abs(r.Position.Y - lastPos.Y) < 20 then
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(v.X * 0.5, v.Y, v.Z * 0.5)
	end
end
H["Anti Sky Fling"] = function(r)
	if lastPos and (r.Position.Y - lastPos.Y) > 45 then
		r.CFrame = CFrame.new(lastPos.X, lastPos.Y, lastPos.Z)
	end
end
H["Anti Multi-Target Fling"] = function(r) dampNear(r, 20, 0.3) end
H["Anti Continuous Fling"] = function(r) hardClamp(r, 35) end
H["Anti Repeated Fling"] = function(r) hardClamp(r, 40) end
H["Anti Vehicle Ram"] = function(r) dampNear(r, 24, 0.45) end
H["Anti Car Ram"] = function(r) dampNear(r, 20, 0.4) end
H["Anti Car Spin"] = function(r) r.AssemblyAngularVelocity = Vector3.zero end
H["Anti Car Orbit"] = restoreCF
H["Anti Car Launch"] = function(r)
	local v = r.AssemblyLinearVelocity
	if v.Y > 55 then r.AssemblyLinearVelocity = Vector3.new(v.X, 55, v.Z) end
end
H["Anti Car Teleport"] = restoreCF
H["Anti Car Velocity"] = function(r) hardClamp(r, 42) end
H["Anti Car Collision"] = function(r) if not r.CanCollide then r.CanCollide = true end end
H["Anti Car Collision"] = H["Anti Car Collision"]
H["Anti Network Ownership Abuse"] = function() end
H["Anti Character Displacement"] = function(r)
	if lastCF and (r.Position - lastCF.Position).Magnitude > 9 then r.CFrame = lastCF end
end
H["Anti Physics Exploit"] = function(r, hum, c)
	massless(c)
	r.AssemblyAngularVelocity = Vector3.zero
	hardClamp(r, 35)
	if hum.PlatformStand then hum.PlatformStand = false end
end

local errCount = {}
local function safeCall(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		local key = tostring(err)
		errCount[key] = (errCount[key] or 0) + 1
		if errCount[key] == 1 then warn("[RIPX] " .. key) end
	end
end

local netAcc = 0

track(RunService.Heartbeat:Connect(function(dt)
	if antiCount == 0 then return end
	local char, r, hum = root()
	if not char or not r or not hum then return end

	local raw = r.AssemblyLinearVelocity.Magnitude
	if raw > 70 then r.AssemblyLinearVelocity = r.AssemblyLinearVelocity.Unit * 70 end

	for name in pairs(A) do
		local fn = H[name]
		if fn then safeCall(fn, r, hum, char) end
	end

	-- massless geri alma
	local massOn = A["Anti Mass Fling"] or A["Anti Part Fling"] or A["Anti Accessory Fling"] or A["Anti Physics Exploit"]
	if not massOn and next(massRec) then restoreMass() end

	-- network ownership 0.5 sn'de bir
	netAcc += dt
	if netAcc >= 0.5 then
		netAcc = 0
		if A["Anti Network Ownership Abuse"] then
			pcall(function() r:SetNetworkOwner(nil) end)
		end
	end

	if raw <= 70 then
		lastCF = r.CFrame
		lastPos = r.Position
	end
end))

track(UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	local touch = i.UserInputType == Enum.UserInputType.Touch
	local mouse = i.UserInputType == Enum.UserInputType.MouseButton1
	if not (touch or mouse) then return end
	if not (A["Anti Click Fling"] or F["Click Fling"] or F["Car Click Fling"]) then return end
	local _, r = root()
	if not r then return end
	local s = r.CFrame
	task.delay(0.15, function()
		if A["Anti Click Fling"] and r.Parent and (r.Position - s.Position).Magnitude > 8 then r.CFrame = s end
	end)
end))

local touchConn
local function bindTouch(char)
	if touchConn then
		touchConn:Disconnect()
		touchConn = nil
	end
	local r = char:WaitForChild("HumanoidRootPart", 10)
	if not r then return end
	touchConn = r.Touched:Connect(function()
		if not A["Anti Touch Fling"] then return end
		local p = r.Position
		task.delay(0.12, function()
			if r.Parent and (r.Position - p).Magnitude > 10 then r.CFrame = CFrame.new(p) end
		end)
	end)
end

if LP.Character then bindTouch(LP.Character) end
track(LP.CharacterAdded:Connect(bindTouch))

--------------------------------------------------------------------------------
-- FLING MOTORU
--------------------------------------------------------------------------------
local function fxFor(name)
	local n = name:lower()
	local isCar = n:find("car") or n:find("vehicle")
	if isCar then
		if n:find("spin") or n:find("rotation") then return "car:spin" end
		if n:find("orbit") or n:find("circular") then return "car:orbit" end
		if n:find("teleport") or n:find("reposition") or n:find("return") then return "car:teleport" end
		if n:find("launch") or n:find("rocket") then return "car:launch" end
		if n:find("bounce") or n:find("slingshot") then return "car:bounce" end
		if n:find("drift") then return "car:drift" end
		if n:find("ram") then return "car:ram" end
		if n:find("chase") or n:find("follow") then return "car:chase" end
		if n:find("predictive") then return "car:predict" end
		if n:find("loop") then return "car:chase" end
		return "car:ram"
	end
	if n:find("orbit") or n:find("circular") or n:find("spiral") then return "orbit" end
	if n:find("spin") then return "spin" end
	if n:find("teleport") then return "teleport" end
	if n:find("launch") or n:find("rocket") or n:find("sky") or n:find("jump") then return "launch" end
	if n:find("bounce") or n:find("slingshot") then return "bounce" end
	if n:find("ragdoll") then return "ragdoll" end
	if n:find("cframe") or n:find("predictive") then return "cframe" end
	if n:find("mass") or n:find("part") or n:find("accessory") or n:find("tool") then return "mass" end
	if n:find("constraint") or n:find("bod") then return "constraint" end
	if n:find("seat") then return "seat" end
	if n:find("collision") or n:find("wall") then return "collision" end
	if n:find("pull") or n:find("attract") or n:find("magnetic") then return "pull" end
	if n:find("repuls") or n:find("push") or n:find("burst") then return "push" end
	if n:find("network") then return "network" end
	if n:find("drift") then return "drift" end
	return "velocity"
end

local function modeFor(name)
	local n = name:lower()
	if n:find("all players") then return "all" end
	if n:find("multi") then return "multi" end
	if n:find("random") then return "random" end
	if n:find("team") then return "team" end
	if n:find("selected") then return "selected" end
	if n:find("radius") or n:find("area") or n:find("proximity") then return "radius" end
	if n:find("sequential") then return "sequence" end
	return "nearest"
end

local DEFS, nextAt, seqIndex = {}, {}, {}
for i, n in ipairs(FLING) do
	local low = n:lower()
	local interval = 0.12
	if low:find("delayed") then interval = 0.6 end
	if low:find("burst") then interval = 0.05 end
	if low:find("continuous") or low:find("loop") or low:find("repeated") then interval = 0.08 end
	if low:find("smart") or low:find("adaptive") or low:find("hybrid") then interval = 0.1 end
	if low:find("physics") then interval = 0.14 end
	if low:find("car") or low:find("vehicle") then interval = 0.35 end
	DEFS[n] = { fx = fxFor(n), mode = modeFor(n), power = 50 + (i % 10) * 12, interval = interval }
	nextAt[n] = 0
	seqIndex[n] = 0
end

local function gather(mode, name)
	local list = collect()
	if #list == 0 then return list end

	if mode == "all" then return list end
	if mode == "multi" then
		local t = {}
		for i = 1, math.min(3, #list) do t[i] = list[i] end
		return t
	end
	if mode == "sequence" then
		seqIndex[name] = (seqIndex[name] % #list) + 1
		return { list[seqIndex[name]] }
	end
	if mode == "random" then return { list[math.random(1, #list)] } end
	if mode == "team" then
		local me = LP.Team
		if not me then return list end
		local t = {}
		for _, e in ipairs(list) do if e.plr.Team ~= me then table.insert(t, e) end end
		return t
	end
	if mode == "selected" then
		if not selectedPlayer then return {} end
		for _, e in ipairs(list) do if e.plr == selectedPlayer then return { e } end end
		return {}
	end
	if mode == "radius" then
		local t = {}
		for _, e in ipairs(list) do if e.dist <= 30 then table.insert(t, e) end end
		return t
	end
	return { list[1] }
end

local function applyFx(fx, r, hum, power)
	local _, myR = root()
	local origin = myR and myR.Position or Vector3.zero
	local dir = r.Position - origin
	if dir.Magnitude < 0.5 then dir = Vector3.new(0, 1, 0) end
	dir = dir.Unit

	if fx:sub(1, 4) == "car:" then
		carApply(fx:sub(5), { root = r, hum = hum }, power)
		return
	elseif fx == "velocity" then r.AssemblyLinearVelocity = dir * power
	elseif fx == "push" then r.AssemblyLinearVelocity = dir * power * 1.4
	elseif fx == "pull" then r.AssemblyLinearVelocity = -dir * power
	elseif fx == "launch" then r.AssemblyLinearVelocity = Vector3.new(dir.X * power * 0.5, power, dir.Z * power * 0.5)
	elseif fx == "spin" then r.AssemblyAngularVelocity = Vector3.new(power, power, power) * 4
	elseif fx == "orbit" then
		local ang = tick() * 3.5
		r.CFrame = CFrame.new(origin + Vector3.new(math.cos(ang) * 9, 5, math.sin(ang) * 9))
	elseif fx == "teleport" then r.CFrame = r.CFrame + Vector3.new(0, 35, 0)
	elseif fx == "bounce" then r.AssemblyLinearVelocity = Vector3.new(dir.X * power, power * 1.2, dir.Z * power)
	elseif fx == "ragdoll" then hum.PlatformStand = true
	elseif fx == "cframe" then r.CFrame = r.CFrame * CFrame.Angles(0.7, 0.7, 0.7) + Vector3.new(0, 3, 0)
	elseif fx == "mass" then
		for _, d in ipairs(r.Parent:GetDescendants()) do
			if d:IsA("BasePart") then d.Massless = true end
		end
	elseif fx == "constraint" then
		local bv = r:FindFirstChild("RipBV") or mk("BodyVelocity", { Parent = r, Name = "RipBV", MaxForce = Vector3.one * 1e6 })
		bv.Velocity = dir * power
	elseif fx == "seat" then hum.Sit = not hum.Sit
	elseif fx == "collision" then r.CanCollide = not r.CanCollide
	elseif fx == "network" then
		pcall(function() r:SetNetworkOwner(LP) end)
		r.AssemblyLinearVelocity = dir * power
	elseif fx == "drift" then
		r.AssemblyLinearVelocity = Vector3.new(dir.X * power * 0.4, 0, dir.Z * power)
		r.AssemblyAngularVelocity = Vector3.new(0, power * 3, 0)
	else
		r.AssemblyLinearVelocity = dir * power
	end
end

local flingAcc = 0
track(RunService.Heartbeat:Connect(function(dt)
	if flingCount == 0 then return end
	flingAcc += dt
	if flingAcc < 0.05 then return end
	flingAcc = 0
	local now = os.clock()
	for name in pairs(F) do
		local d = DEFS[name]
		if d and now >= nextAt[name] then
			nextAt[name] = now + d.interval
			for _, t in ipairs(gather(d.mode, name)) do
				if isAlive(t) then safeCall(applyFx, d.fx, t.root, t.hum, d.power) end
			end
		end
	end
end))

--------------------------------------------------------------------------------
local function cleanup()
	if cleaned then return end
	cleaned = true
	if touchConn then touchConn:Disconnect() end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	table.clear(conns)
	restoreMass()
	_G.__ripFooter = nil
end

gui.AncestryChanged:Connect(function()
	if not gui.Parent then cleanup() end
end)
_G.RIPX_Unload = function()
	cleanup()
	if gui.Parent then gui:Destroy() end
end

task.delay(2.9, function()
	TS:Create(splash, TweenInfo.new(0.7), { GroupTransparency = 1 }):Play()
	orbHolder.Visible = true
	orbHolder.Size = UDim2.fromOffset(20, 20)
	TS:Create(orbHolder, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(58, 58) }):Play()
	task.delay(0.75, function() splash:Destroy() end)
end)
