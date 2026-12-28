local Players, TweenService, UIS, RunService, Stats, Workspace, CoreGui =
	game:GetService("Players"), game:GetService("TweenService"), game:GetService("UserInputService"),
	game:GetService("RunService"), game:GetService("Stats"), game:GetService("Workspace"), game:GetService("CoreGui")

local LP = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or CoreGui

local AetherLib = {}
AetherLib.__index = AetherLib

AetherLib.Themes = {
	Black = { Bg = Color3.fromRGB(7,7,9), Surf = Color3.fromRGB(13,13,17), Card = Color3.fromRGB(21,21,27), Hov = Color3.fromRGB(32,32,42), Bdr = Color3.fromRGB(48,48,62), Hi = Color3.fromRGB(138,138,162), Acc = Color3.fromRGB(246,246,250), AccT = Color3.fromRGB(8,8,10), Txt = Color3.fromRGB(252,252,255), Mut = Color3.fromRGB(154,154,174), Gh = Color3.fromRGB(255,255,255) },
	White = { Bg = Color3.fromRGB(234,237,242), Surf = Color3.fromRGB(247,248,252), Card = Color3.fromRGB(255,255,255), Hov = Color3.fromRGB(224,229,238), Bdr = Color3.fromRGB(186,193,208), Hi = Color3.fromRGB(88,98,120), Acc = Color3.fromRGB(16,18,24), AccT = Color3.fromRGB(255,255,255), Txt = Color3.fromRGB(14,15,20), Mut = Color3.fromRGB(80,86,102), Gh = Color3.fromRGB(16,18,24) },
	["Dark Blue"] = { Bg = Color3.fromRGB(6,10,19), Surf = Color3.fromRGB(11,17,32), Card = Color3.fromRGB(18,27,48), Hov = Color3.fromRGB(28,42,72), Bdr = Color3.fromRGB(42,62,102), Hi = Color3.fromRGB(98,158,255), Acc = Color3.fromRGB(80,144,255), AccT = Color3.fromRGB(255,255,255), Txt = Color3.fromRGB(244,248,255), Mut = Color3.fromRGB(146,168,210), Gh = Color3.fromRGB(80,144,255) },
	["Light Blue"] = { Bg = Color3.fromRGB(9,17,27), Surf = Color3.fromRGB(14,26,40), Card = Color3.fromRGB(22,38,56), Hov = Color3.fromRGB(33,56,82), Bdr = Color3.fromRGB(52,88,122), Hi = Color3.fromRGB(134,220,255), Acc = Color3.fromRGB(116,208,255), AccT = Color3.fromRGB(8,16,24), Txt = Color3.fromRGB(244,251,255), Mut = Color3.fromRGB(154,192,220), Gh = Color3.fromRGB(116,208,255) },
}

local E_SNAP = TweenInfo.new(0.28, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local E_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local E_POP  = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local E_RIP  = TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local E_BREATHE = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local function tw(o, i, p)
	local t = TweenService:Create(o, i, p)
	t:Play()
	return t
end

local function getViewport()
	local c = Workspace.CurrentCamera
	return (c and c.ViewportSize.X > 0) and c.ViewportSize or Vector2.new(1920, 1080)
end

-- Tab wrapper
local TabObj = {}
TabObj.__index = TabObj

function TabObj:AddSection(title)
	local win = self._win
	local row = win:_new("Frame", { Size = UDim2.new(1,0,0,22), BackgroundTransparency = 1, ZIndex = 4, Parent = self._page })
	win:_bind(win:_new("TextLabel", { Text = string.upper(title), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1,0,1,-2), ZIndex = 5, Parent = row }), "TextColor3", "Mut")
	win:_bind(win:_new("Frame", { Size = UDim2.new(1,0,0,1), Position = UDim2.new(0,0,1,-1), BorderSizePixel = 0, BackgroundTransparency = 0.45, ZIndex = 5, Parent = row }), "BackgroundColor3", "Bdr")
	return row
end

function TabObj:AddButton(label, cb, chipText)
	local win = self._win
	local b = win:_bind(win:_new("TextButton", { Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, Size = UDim2.new(1,0,0,42), BackgroundTransparency = 0.14, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 5, Parent = self._page }, 7, "Bdr"), "BackgroundColor3", "Card")
	local stroke = b:FindFirstChildOfClass("UIStroke")
	win:_bind(b, "TextColor3", "Txt")
	local padL = Instance.new("UIPadding", b) padL.PaddingLeft = UDim.new(0,15)
	local strip = win:_accentBar(b, 8) strip.BackgroundTransparency = 1
	local chip = win:_bind(win:_new("Frame", { Size = UDim2.fromOffset(50,21), Position = UDim2.new(1,-62,.5,-10), BorderSizePixel = 0, ZIndex = 6, Parent = b }, 5, "Bdr"), "BackgroundColor3", "Surf")
	local chipStroke = chip:FindFirstChildOfClass("UIStroke")
	local tag = win:_bind(win:_new("TextLabel", { Text = chipText or "RUN", Font = Enum.Font.Code, TextSize = 9, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), ZIndex = 7, Parent = chip }), "TextColor3", "Mut")
	local sc = Instance.new("UIScale", b)

	b.MouseEnter:Connect(function()
		tw(b, E_FAST, {BackgroundColor3=win.Theme.Hov, BackgroundTransparency=0.04})
		tw(stroke, E_FAST, {Color=win.Theme.Hi, Thickness=1.2})
		tw(chip, E_FAST, {BackgroundColor3=win.Theme.Card})
		tw(chipStroke, E_FAST, {Color=win.Theme.Hi})
		tw(padL, E_FAST, {PaddingLeft=UDim.new(0,20)})
		tw(strip, E_FAST, {BackgroundTransparency=0})
		tw(tag, E_FAST, {TextColor3=win.Theme.Acc})
	end)
	b.MouseLeave:Connect(function()
		tw(b, E_FAST, {BackgroundColor3=win.Theme.Card, BackgroundTransparency=0.14})
		tw(stroke, E_FAST, {Color=win.Theme.Bdr, Thickness=1})
		tw(chip, E_FAST, {BackgroundColor3=win.Theme.Surf})
		tw(chipStroke, E_FAST, {Color=win.Theme.Bdr})
		tw(padL, E_FAST, {PaddingLeft=UDim.new(0,15)})
		tw(strip, E_FAST, {BackgroundTransparency=1})
		tw(tag, E_FAST, {TextColor3=win.Theme.Mut})
	end)
	b.MouseButton1Click:Connect(function()
		local m = UIS:GetMouseLocation()
		win:_ripple(b, m.X, m.Y - 36)
		tw(sc, E_FAST, {Scale=.982}).Completed:Once(function() tw(sc, E_POP, {Scale=1}) end)
		if cb then cb() end
	end)
	return b
end

function TabObj:AddToggle(label, default, cb)
	local win = self._win
	local state = default == true
	local card = win:_bind(win:_new("Frame", { Size = UDim2.new(1,0,0,42), BackgroundTransparency = 0.14, BorderSizePixel = 0, ZIndex = 5, Parent = self._page }, 7, "Bdr"), "BackgroundColor3", "Card")
	win:_bind(win:_new("TextLabel", { Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1,-84,1,0), Position = UDim2.fromOffset(15,0), ZIndex = 6, Parent = card }), "TextColor3", "Txt")
	local trackF = win:_bind(win:_new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(44,22), Position = UDim2.new(1,-58,.5,-11), BorderSizePixel = 0, ZIndex = 6, Parent = card }, 999, "Bdr"), "BackgroundColor3", state and "Acc" or "Surf")
	local knob = win:_bind(win:_new("Frame", { Size = UDim2.fromOffset(16,16), Position = state and UDim2.new(1,-19,.5,-8) or UDim2.fromOffset(3,3), BorderSizePixel = 0, ZIndex = 7, Parent = trackF }, 999), "BackgroundColor3", state and "AccT" or "Mut")

	local function set(v, fire)
		state = v == true
		tw(trackF, E_FAST, { BackgroundColor3 = state and win.Theme.Acc or win.Theme.Surf })
		tw(knob, E_POP, { Position = state and UDim2.new(1,-19,.5,-8) or UDim2.fromOffset(3,3), BackgroundColor3 = state and win.Theme.AccT or win.Theme.Mut })
		if fire and cb then cb(state) end
	end
	trackF.MouseButton1Click:Connect(function() set(not state, true) end)
	return { Set = function(_, v) set(v, false) end, Get = function() return state end }
end

function TabObj:AddSlider(label, minV, maxV, default, cb)
	local win = self._win
	minV, maxV = minV or 0, maxV or 100
	local val = math.clamp(default or minV, minV, maxV)
	local card = win:_bind(win:_new("Frame", { Size = UDim2.new(1,0,0,52), BackgroundTransparency = 0.14, BorderSizePixel = 0, ZIndex = 5, Parent = self._page }, 7, "Bdr"), "BackgroundColor3", "Card")
	win:_bind(win:_new("TextLabel", { Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1,-90,0,22), Position = UDim2.fromOffset(15,4), ZIndex = 6, Parent = card }), "TextColor3", "Txt")
	local valLbl = win:_bind(win:_new("TextLabel", { Text = tostring(val), Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Size = UDim2.new(0,60,0,22), Position = UDim2.new(1,-75,0,4), ZIndex = 6, Parent = card }), "TextColor3", "Acc")
	local barBg = win:_bind(win:_new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1,-30,0,6), Position = UDim2.fromOffset(15,34), BorderSizePixel = 0, ZIndex = 6, Parent = card }, 999), "BackgroundColor3", "Surf")
	local pct = (maxV == minV) and 0 or (val - minV) / (maxV - minV)
	local fill = win:_bind(win:_new("Frame", { Size = UDim2.new(pct,0,1,0), BorderSizePixel = 0, ZIndex = 7, Parent = barBg }, 999), "BackgroundColor3", "Acc")

	local dragging = false
	local function updateFromX(x)
		local p = math.clamp((x - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
		val = math.round(minV + p * (maxV - minV))
		fill.Size = UDim2.new((val - minV) / math.max(1e-6, maxV - minV), 0, 1, 0)
		valLbl.Text = tostring(val)
		if cb then cb(val) end
	end
	barBg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true updateFromX(i.Position.X) end end)
	win:_track(UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then updateFromX(i.Position.X) end end))
	win:_track(UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end))
	return { Set = function(_, v) val = math.clamp(v, minV, maxV) fill.Size = UDim2.new((val - minV) / math.max(1e-6, maxV - minV), 0, 1, 0) valLbl.Text = tostring(val) end, Get = function() return val end }
end

-- Window constructor
function AetherLib.CreateWindow(opts)
	opts = opts or {}
	local uiName = opts.Name or "GhostUI_Compact"
	local title = opts.Title or "AETHER"
	local versionTag = opts.Version or "V2.8"
	local themeName = AetherLib.Themes[opts.Theme] and opts.Theme or "Dark Blue"
	local winW, winH = opts.Width or 760, opts.Height or 480
	local minW, minH = opts.MinWidth or 560, opts.MinHeight or 370
	local maxW, maxH = opts.MaxWidth or 1180, opts.MaxHeight or 790
	local pad = 8

	if ParentGui:FindFirstChild(uiName) then ParentGui[uiName]:Destroy() end

	local self = setmetatable({
		Name = uiName,
		ThemeName = themeName,
		Theme = AetherLib.Themes[themeName],
		_conns = {},
		_reg = {},
		_dead = false,
		_mini = false,
		_confirmOpen = false,
		_activeTab = nil,
		_tabCount = 0,
	}, AetherLib)

	function self:_track(c) table.insert(self._conns, c) return c end
	function self:_bind(o, p, k)
		local col = self.Theme[k] or self.Theme.Acc
		o[p] = col
		table.insert(self._reg, { o, p, k })
		return o
	end
	function self:_new(cls, props, rad, strokeKey)
		local o = Instance.new(cls)
		for k, v in pairs(props) do o[k] = v end
		if rad then Instance.new("UICorner", o).CornerRadius = (rad >= 999) and UDim.new(1,0) or UDim.new(0, rad) end
		if strokeKey then
			local s = Instance.new("UIStroke", o)
			s.Thickness, s.ApplyStrokeMode = 1, Enum.ApplyStrokeMode.Border
			self:_bind(s, "Color", strokeKey)
		end
		return o
	end
	function self:_accentBar(parent, inset)
		inset = inset or 7
		return self:_bind(self:_new("Frame", { Size = UDim2.new(0,2,1,-inset*2), Position = UDim2.fromOffset(0,inset), BorderSizePixel = 0, ZIndex = 6, Parent = parent }, 1), "BackgroundColor3", "Acc")
	end
	function self:_ripple(parent, x, y)
		local r = self:_bind(self:_new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x - parent.AbsolutePosition.X, y - parent.AbsolutePosition.Y),
			Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 4, Parent = parent,
		}, 999), "BackgroundColor3", "Acc")
		local d = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
		tw(r, E_RIP, { Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1 }).Completed:Once(function() r:Destroy() end)
	end

	local function clampPos(pos, sz)
		local v = getViewport()
		return UDim2.fromOffset(
			math.round(math.clamp(pos.X.Scale*v.X + pos.X.Offset, pad, math.max(pad, v.X - sz.X - pad))),
			math.round(math.clamp(pos.Y.Scale*v.Y + pos.Y.Offset, pad, math.max(pad, v.Y - sz.Y - pad)))
		)
	end

	local Gui = self:_new("ScreenGui", { Name = uiName, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999999, Parent = ParentGui })
	self._gui = Gui

	local prevMouseIcon = UIS.MouseIconEnabled
	local playerMouse = nil
	pcall(function() playerMouse = LP:GetMouse() end)
	local prevMouseIconImg = (playerMouse and playerMouse.Icon) or ""

	local hiddenLogoTargets = {}
	local function setRobloxLogoHidden(hide)
		if hide then
			pcall(function()
				for _, root in ipairs({ CoreGui:FindFirstChild("TopBarApp"), CoreGui:FindFirstChild("TopBar"), CoreGui:FindFirstChild("RobloxGui") }) do
					if root then
						for _, d in ipairs(root:GetDescendants()) do
							if d:IsA("GuiObject") then
								local n = string.lower(d.Name)
								if (n:find("logo") or n:find("menuicon") or n:find("unibar")) and d.Visible and hiddenLogoTargets[d] == nil then
									hiddenLogoTargets[d] = true
									d.Visible = false
								end
							end
						end
					end
				end
			end)
		else
			for obj in pairs(hiddenLogoTargets) do
				pcall(function() if obj and obj.Parent then obj.Visible = true end end)
				hiddenLogoTargets[obj] = nil
			end
		end
	end

	-- Custom Triangle Cursor (fixed operator precedence)
	local Cursor = self:_new("Frame", { Size = UDim2.fromOffset(24,24), BackgroundTransparency = 1, ZIndex = 2000, Visible = false, Parent = Gui })
	local CurSc = Instance.new("UIScale", Cursor)
	local TRI_H = 19
	local triFill = self:_new("Frame", { Size = UDim2.fromOffset(18, TRI_H), BackgroundTransparency = 1, ZIndex = 2001, Parent = Cursor })
	for y = 0, TRI_H - 1 do
		local w = math.max(1, math.round(1 + (y / (TRI_H - 1)) * 14))
		local key = (y == 0 or y == TRI_H - 1) and "Hi" or "Acc"
		self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(w,1), Position = UDim2.fromOffset(0,y), BorderSizePixel = 0, BackgroundTransparency = 0.04, ZIndex = 2001, Parent = triFill }), "BackgroundColor3", key)
	end
	for _, e in ipairs({ {0,0,14,TRI_H-1}, {0,0,0,TRI_H-1}, {0,TRI_H-1,14,TRI_H-1} }) do
		local dx, dy = e[3]-e[1], e[4]-e[2]
		self:_bind(self:_new("Frame", { AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromOffset((e[1]+e[3])*0.5,(e[2]+e[4])*0.5), Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),1.5), Rotation = math.deg(math.atan2(dy,dx)), BorderSizePixel = 0, ZIndex = 2002, Parent = Cursor }), "BackgroundColor3", "Hi")
	end

	local function setCursorActive(active)
		Cursor.Visible = active
		setRobloxLogoHidden(active)
		pcall(function()
			UIS.MouseIconEnabled = not active
			if playerMouse then playerMouse.Icon = active and "rbxassetid://0" or prevMouseIconImg end
		end)
	end

	-- Ghost wireframe
	local Ghost = self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(winW,winH), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 120, Parent = Gui }), "BackgroundColor3", "Gh")
	local function gLine(a,p,s) return self:_bind(self:_new("Frame",{AnchorPoint=a,Position=p,Size=s,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=121,Parent=Ghost}),"BackgroundColor3","Gh") end
	local GL = { gLine(Vector2.new(.5,0),UDim2.new(.5,0,0,0),UDim2.new()), gLine(Vector2.new(.5,1),UDim2.new(.5,0,1,0),UDim2.new()), gLine(Vector2.new(0,.5),UDim2.new(0,0,.5,0),UDim2.new()), gLine(Vector2.new(1,.5),UDim2.new(1,0,.5,0),UDim2.new()) }
	local function setGhost(v)
		if v then Ghost.Visible=true tw(Ghost,E_FAST,{BackgroundTransparency=.94}) for i,l in ipairs(GL) do tw(l,E_SNAP,{Size=i<=2 and UDim2.new(1,0,0,2) or UDim2.new(0,2,1,0),BackgroundTransparency=.05}) end
		else tw(Ghost,E_FAST,{BackgroundTransparency=1}) for i,l in ipairs(GL) do tw(l,E_FAST,{Size=UDim2.new(),BackgroundTransparency=1}) end task.delay(.16,function() if GL[1].BackgroundTransparency>=.99 then Ghost.Visible=false end end) end
	end

	-- Pill
	local Pill = self:_bind(self:_new("TextButton",{Text="",AutoButtonColor=false,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,10),Size=UDim2.fromOffset(424,38),BorderSizePixel=0,ClipsDescendants=true,Visible=false,ZIndex=90,Parent=Gui},8,"Hi"),"BackgroundColor3","Surf")
	self:_accentBar(Pill,6)
	local PillSc = Instance.new("UIScale",Pill) PillSc.Scale=.88
	local PAv = self:_new("ImageLabel",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(0,10,.5,-12),BackgroundTransparency=1,ZIndex=91,Parent=Pill},6)
	self:_bind(self:_new("TextLabel",{Text=LP.Name,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=0,BackgroundTransparency=1,Size=UDim2.new(0,124,1,0),Position=UDim2.fromOffset(42,0),ZIndex=91,Parent=Pill}),"TextColor3","Txt")
	local PillStats = self:_bind(self:_new("TextLabel",{Text="60 FPS · 0ms",Font=Enum.Font.Code,TextSize=10,TextXAlignment=1,BackgroundTransparency=1,Size=UDim2.new(0,130,1,0),Position=UDim2.new(1,-198,0,0),ZIndex=91,Parent=Pill}),"TextColor3","Mut")
	local OpenChip = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(50,22),Position=UDim2.new(1,-58,.5,-11),BorderSizePixel=0,ZIndex=91,Parent=Pill},5,"Bdr"),"BackgroundColor3","Card")
	self:_bind(self:_new("TextLabel",{Text="OPEN",Font=Enum.Font.Code,TextSize=10,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=92,Parent=OpenChip}),"TextColor3","Acc")

	-- Shadow + Main
	local v0 = getViewport()
	local initPos = clampPos(UDim2.fromOffset((v0.X-winW)/2,(v0.Y-winH)/2), Vector2.new(winW,winH))
	local Shadow = self:_new("Frame",{Size=UDim2.fromOffset(winW+20,winH+20),Position=initPos-UDim2.fromOffset(10,7),BackgroundColor3=Color3.new(),BackgroundTransparency=.72,BorderSizePixel=0,ZIndex=0,Parent=Gui},18)
	local Main = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(winW,winH),Position=initPos,BorderSizePixel=0,ClipsDescendants=true,ZIndex=2,Parent=Gui},12,"Bdr"),"BackgroundColor3","Bg")
	local MainSc = Instance.new("UIScale",Main) MainSc.Scale=.92 tw(MainSc,E_POP,{Scale=1})
	setCursorActive(true)

	local function syncShadow()
		Shadow.Visible = Main.Visible
		Shadow.Size = UDim2.fromOffset(Main.AbsoluteSize.X+20, Main.AbsoluteSize.Y+20)
		Shadow.Position = Main.Position - UDim2.fromOffset(10,7)
	end
	for _,p in ipairs({"Position","Size","Visible"}) do self:_track(Main:GetPropertyChangedSignal(p):Connect(syncShadow)) end

	-- Constellation BG
	local NetLayer = self:_new("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=1,Parent=Main})
	local nodes, lines = {}, {}
	for i=1,34 do
		local ang, sp = math.random()*math.pi*2, 19.1+math.random()*18
		nodes[i] = { x=math.random()*winW, y=math.random()*winH, vx=math.cos(ang)*sp, vy=math.sin(ang)*sp, f=self:_bind(self:_new("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(3,3),BackgroundTransparency=.3,BorderSizePixel=0,ZIndex=1,Parent=NetLayer},999),"BackgroundColor3","Acc") }
	end
	for i=1,120 do lines[i] = self:_bind(self:_new("Frame",{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,Visible=false,ZIndex=1,Parent=NetLayer}),"BackgroundColor3","Hi") end

	-- Topbar
	local Topbar = self:_bind(self:_new("Frame",{Size=UDim2.new(1,0,0,52),BackgroundTransparency=.14,BorderSizePixel=0,ClipsDescendants=true,ZIndex=5,Parent=Main},12),"BackgroundColor3","Surf")
	self:_accentBar(Topbar,12)
	self:_bind(self:_new("TextLabel",{Text=title,Font=Enum.Font.GothamBlack,TextSize=14,TextXAlignment=0,BackgroundTransparency=1,Size=UDim2.new(0,72,1,0),Position=UDim2.fromOffset(18,0),ZIndex=7,Parent=Topbar}),"TextColor3","Txt")
	local VerTag = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(42,18),Position=UDim2.new(0,84,.5,-9),BorderSizePixel=0,ZIndex=7,Parent=Topbar},4,"Bdr"),"BackgroundColor3","Card")
	self:_bind(self:_new("TextLabel",{Text=versionTag,Font=Enum.Font.Code,TextSize=9,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=8,Parent=VerTag}),"TextColor3","Acc")
	local Badge = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(156,24),Position=UDim2.new(0,136,.5,-12),BorderSizePixel=0,ZIndex=7,Parent=Topbar},5,"Bdr"),"BackgroundColor3","Card")
	local StatsLbl = self:_bind(self:_new("TextLabel",{Text="60 FPS  |  0ms",Font=Enum.Font.Code,TextSize=10,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=8,Parent=Badge}),"TextColor3","Txt")
	local SizeLbl = self:_bind(self:_new("TextLabel",{Text=winW.." × "..winH,Font=Enum.Font.Code,TextSize=10,TextXAlignment=1,BackgroundTransparency=1,Size=UDim2.new(0,104,1,0),Position=UDim2.new(1,-196,0,0),ZIndex=7,Parent=Topbar}),"TextColor3","Mut")
	local MinBtn = self:_bind(self:_new("TextButton",{Text="—",Font=Enum.Font.GothamMedium,TextSize=14,AutoButtonColor=false,Size=UDim2.fromOffset(30,30),Position=UDim2.new(1,-80,.5,-15),BorderSizePixel=0,ZIndex=7,Parent=Topbar},6,"Bdr"),"BackgroundColor3","Card") self:_bind(MinBtn,"TextColor3","Txt")
	local CloseBtn = self:_new("TextButton",{Text="×",Font=Enum.Font.GothamMedium,TextSize=19,AutoButtonColor=false,Size=UDim2.fromOffset(30,30),Position=UDim2.new(1,-44,.5,-15),BorderSizePixel=0,ZIndex=7,BackgroundColor3=Color3.fromRGB(58,20,25),TextColor3=Color3.fromRGB(255,118,130),Parent=Topbar},6)

	-- Sidebar
	local Side = self:_bind(self:_new("Frame",{Size=UDim2.new(0,210,1,-52),Position=UDim2.fromOffset(0,52),BackgroundTransparency=.22,BorderSizePixel=0,ZIndex=4,Parent=Main}),"BackgroundColor3","Surf")
	local Prof = self:_bind(self:_new("Frame",{Size=UDim2.new(1,-24,0,62),Position=UDim2.fromOffset(12,12),BackgroundTransparency=.12,BorderSizePixel=0,ZIndex=5,Parent=Side},8,"Hi"),"BackgroundColor3","Card")
	self:_accentBar(Prof,11)
	local Av = self:_new("ImageLabel",{Size=UDim2.fromOffset(40,40),Position=UDim2.fromOffset(12,11),BackgroundTransparency=1,ZIndex=6,Parent=Prof},7)
	local Dot = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(1,-12,0,15),BorderSizePixel=0,ZIndex=6,Parent=Prof},999),"BackgroundColor3","Acc") tw(Dot,E_BREATHE,{BackgroundTransparency=.65})
	self:_bind(self:_new("TextLabel",{Text=LP.DisplayName,Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=0,TextTruncate=1,BackgroundTransparency=1,Size=UDim2.new(1,-76,0,17),Position=UDim2.fromOffset(60,13),ZIndex=6,Parent=Prof}),"TextColor3","Txt")
	self:_bind(self:_new("TextLabel",{Text="@"..LP.Name,Font=Enum.Font.Code,TextSize=10,TextXAlignment=0,TextTruncate=1,BackgroundTransparency=1,Size=UDim2.new(1,-64,0,16),Position=UDim2.fromOffset(60,31),ZIndex=6,Parent=Prof}),"TextColor3","Mut")
	task.spawn(function() local ok,img=pcall(function() return Players:GetUserThumbnailAsync(LP.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end) if ok and img then Av.Image,PAv.Image=img,img end end)

	self._tabList = self:_new("Frame",{Size=UDim2.new(1,-24,1,-136),Position=UDim2.fromOffset(12,86),BackgroundTransparency=1,ZIndex=5,Parent=Side})
	Instance.new("UIListLayout",self._tabList).Padding = UDim.new(0,6)
	self._ind = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(3,22),Position=UDim2.fromOffset(0,93),BorderSizePixel=0,ZIndex=7,Parent=Side},1),"BackgroundColor3","Acc")
	local Foot = self:_bind(self:_new("Frame",{Size=UDim2.new(1,-24,0,28),Position=UDim2.new(0,12,1,-40),BackgroundTransparency=.14,BorderSizePixel=0,ZIndex=5,Parent=Side},6,"Bdr"),"BackgroundColor3","Card")
	self._themeLbl = self:_bind(self:_new("TextLabel",{Text=string.upper(themeName),Font=Enum.Font.Code,TextSize=10,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=6,Parent=Foot}),"TextColor3","Mut")
	self._content = self:_new("Frame",{Size=UDim2.new(1,-210,1,-52),Position=UDim2.fromOffset(210,52),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=4,Parent=Main})

	-- Confirm Modal
	local Ov = self:_new("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(),BackgroundTransparency=1,Visible=false,ZIndex=80,Parent=Main})
	local CC = self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(340,152),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BorderSizePixel=0,ZIndex=81,Parent=Ov},8,"Hi"),"BackgroundColor3","Surf")
	local CSc = Instance.new("UIScale",CC) CSc.Scale=.88
	self:_bind(self:_new("TextLabel",{Text="Are you sure u wanna close UI?",Font=Enum.Font.GothamBold,TextSize=14,TextWrapped=true,BackgroundTransparency=1,Size=UDim2.new(1,-32,0,38),Position=UDim2.fromOffset(16,18),ZIndex=82,Parent=CC}),"TextColor3","Txt")
	local CanB = self:_bind(self:_new("TextButton",{Text="Cancel",Font=Enum.Font.GothamMedium,TextSize=12,AutoButtonColor=false,Size=UDim2.fromOffset(142,35),Position=UDim2.new(0,16,1,-51),BorderSizePixel=0,ZIndex=82,Parent=CC},6,"Bdr"),"BackgroundColor3","Card") self:_bind(CanB,"TextColor3","Txt")
	local OkB = self:_new("TextButton",{Text="Close UI",Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false,Size=UDim2.fromOffset(142,35),Position=UDim2.new(1,-158,1,-51),BorderSizePixel=0,ZIndex=82,BackgroundColor3=Color3.fromRGB(218,54,68),TextColor3=Color3.new(1,1,1),Parent=CC},6)

	function self:SetConfirm(v)
		self._confirmOpen = v == true
		if self._confirmOpen then Ov.Visible=true tw(Ov,E_FAST,{BackgroundTransparency=.55}) tw(CSc,E_POP,{Scale=1})
		else tw(Ov,E_FAST,{BackgroundTransparency=1}) tw(CSc,E_FAST,{Scale=.88}).Completed:Once(function() if not self._confirmOpen then Ov.Visible=false end end) end
	end

	function self:SetMinified(v)
		self._mini = v == true
		if self._mini then self:SetConfirm(false) end
		if self._mini then
			setCursorActive(false)
			tw(MainSc,E_FAST,{Scale=.9}).Completed:Once(function() if not self._mini then return end Main.Visible,Pill.Visible,Pill.Position=false,true,UDim2.new(.5,0,0,-24) tw(Pill,E_SNAP,{Position=UDim2.new(.5,0,0,10)}) tw(PillSc,E_POP,{Scale=1}) syncShadow() end)
		else
			tw(Pill,E_FAST,{Position=UDim2.new(.5,0,0,-20)}).Completed:Once(function() if self._mini then return end Pill.Visible,Main.Visible=false,true setCursorActive(true) MainSc.Scale=.92 tw(MainSc,E_POP,{Scale=1}) syncShadow() end)
		end
	end

	function self:SetTheme(name)
		local t = AetherLib.Themes[name]
		if not t then return end
		self.ThemeName, self.Theme = name, t
		if self._themeLbl then self._themeLbl.Text = string.upper(name) end
		for _, r in ipairs(self._reg) do if r[1].Parent then tw(r[1], E_FAST, { [r[2]] = t[r[3]] or t.Acc }) end end
	end

	function self:Destroy()
		if self._dead then return end
		self._dead = true
		setCursorActive(false)
		pcall(function() UIS.MouseIconEnabled = prevMouseIcon if playerMouse then playerMouse.Icon = prevMouseIconImg end end)
		for _, c in ipairs(self._conns) do if c.Connected then c:Disconnect() end end
		table.clear(self._conns)
		Gui:Destroy()
	end

	MinBtn.MouseButton1Click:Connect(function() self:SetMinified(true) end)
	Pill.MouseButton1Click:Connect(function() self:SetMinified(false) end)
	CloseBtn.MouseButton1Click:Connect(function() self:SetConfirm(true) end)
	CanB.MouseButton1Click:Connect(function() self:SetConfirm(false) end)
	OkB.MouseButton1Click:Connect(function() self:Destroy() end)

	self:_track(UIS.InputBegan:Connect(function(i,gp)
		if i.UserInputType == Enum.UserInputType.MouseButton1 and Cursor.Visible then tw(CurSc,E_FAST,{Scale=.84}) end
		if not gp and not self._confirmOpen and i.KeyCode == Enum.KeyCode.RightShift then self:SetMinified(not self._mini) end
	end))
	self:_track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 and Cursor.Visible then tw(CurSc,E_POP,{Scale=1}) end
	end))

	-- Drag & Resize
	local Grip = self:_new("TextButton",{Text="",AutoButtonColor=false,BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-24,1,-24),ZIndex=30,Parent=Main})
	for i=1,3 do self:_bind(self:_new("Frame",{Size=UDim2.fromOffset(2,4+i*4),Position=UDim2.new(1,-(5+i*4),1,-(5+i*2)),AnchorPoint=Vector2.new(.5,.5),Rotation=45,BorderSizePixel=0,BackgroundTransparency=.3,ZIndex=31,Parent=Grip}),"BackgroundColor3","Mut") end
	local mode,m0,p0,s0,tPos,tSize
	Topbar.InputBegan:Connect(function(i) if not self._confirmOpen and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then mode,m0,p0,tPos="drag",i.Position,Main.Position,clampPos(Main.Position,Main.AbsoluteSize) Ghost.Position,Ghost.Size=tPos,Main.Size setGhost(true) end end)
	Grip.InputBegan:Connect(function(i) if not self._confirmOpen and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then mode,m0,s0,tSize="resize",i.Position,Main.AbsoluteSize,Main.AbsoluteSize Ghost.Position,Ghost.Size=Main.Position,Main.Size setGhost(true) end end)
	self:_track(UIS.InputChanged:Connect(function(i)
		if not mode or (i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch) then return end
		local d = i.Position - m0
		if mode=="drag" then tPos = clampPos(UDim2.fromOffset(p0.X.Offset+d.X,p0.Y.Offset+d.Y),Main.AbsoluteSize) Ghost.Position = tPos
		else local v=getViewport() tSize=Vector2.new(math.clamp(math.floor(s0.X+d.X),minW,math.max(minW,math.min(maxW,v.X-Main.AbsolutePosition.X-pad))),math.clamp(math.floor(s0.Y+d.Y),minH,math.max(minH,math.min(maxH,v.Y-Main.AbsolutePosition.Y-pad)))) Ghost.Size=UDim2.fromOffset(tSize.X,tSize.Y) SizeLbl.Text=tSize.X.." × "..tSize.Y end
	end))
	self:_track(UIS.InputEnded:Connect(function(i)
		if mode and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
			tw(Main,E_SNAP,mode=="drag" and {Position=tPos} or {Size=UDim2.fromOffset(tSize.X,tSize.Y)}) mode=nil setGhost(false)
		end
	end))

	-- Render loop
	local fc, acc = 0, 0
	self:_track(RunService.RenderStepped:Connect(function(dt)
		local m = UIS:GetMouseLocation()
		local show = Main.Visible and not self._mini and not self._dead
		Cursor.Visible = show
		if show then
			Cursor.Position = UDim2.fromOffset(m.X,m.Y)
			pcall(function() if UIS.MouseIconEnabled then UIS.MouseIconEnabled=false end if playerMouse and playerMouse.Icon~="rbxassetid://0" then playerMouse.Icon="rbxassetid://0" end end)
		end
		fc += 1 acc += dt
		if acc >= .35 then
			local ok,it = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"] end)
			local fps,ping = math.clamp(math.round(fc/acc),1,999), (ok and it) and math.round(it:GetValue()) or 0
			StatsLbl.Text, PillStats.Text = string.format("%d FPS  |  %dms",fps,ping), string.format("%d FPS · %dms",fps,ping)
			fc,acc = 0,0
		end
		if not Main.Visible then return end
		local w,h = NetLayer.AbsoluteSize.X, NetLayer.AbsoluteSize.Y
		if w<=10 or h<=10 then return end
		local mx,my = m.X-NetLayer.AbsolutePosition.X, m.Y-NetLayer.AbsolutePosition.Y-36
		for _,n in ipairs(nodes) do
			n.x+=n.vx*dt n.y+=n.vy*dt
			if n.x<0 or n.x>w then n.x=math.clamp(n.x,0,w) n.vx=-n.vx end
			if n.y<0 or n.y>h then n.y=math.clamp(n.y,0,h) n.vy=-n.vy end
			n.f.Position=UDim2.fromOffset(n.x,n.y)
		end
		local li=0
		local function seg(x1,y1,x2,y2,a)
			if li>=120 then return end li+=1
			local l,dx,dy=lines[li],x2-x1,y2-y1
			l.Position,l.Size,l.Rotation,l.BackgroundTransparency,l.Visible = UDim2.fromOffset((x1+x2)*.5,(y1+y2)*.5),UDim2.fromOffset(math.hypot(dx,dy),1),math.deg(math.atan2(dy,dx)),a,true
		end
		if mx>=-40 and mx<=w+40 and my>=-40 and my<=h+40 then
			for _,n in ipairs(nodes) do local d=math.hypot(mx-n.x,my-n.y) if d<168 then seg(n.x,n.y,mx,my,.24+(d/168)*.68) end end
		end
		for i=1,#nodes do for j=i+1,#nodes do local a,b=nodes[i],nodes[j] local d=math.hypot(b.x-a.x,b.y-a.y) if d<136 then seg(a.x,a.y,b.x,b.y,.48+(d/136)*.45) end end end
		for i=li+1,120 do lines[i].Visible=false end
	end))

	function self:AddTab(name)
		self._tabCount += 1
		local ord = self._tabCount
		local btn = self:_bind(self:_new("TextButton",{Text=name,Font=Enum.Font.GothamMedium,TextSize=12,TextXAlignment=0,AutoButtonColor=false,Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=ord,ClipsDescendants=true,ZIndex=5,Parent=self._tabList},6,"Bdr"),"BackgroundColor3","Card")
		local sk = btn:FindFirstChildOfClass("UIStroke") sk.Transparency=1
		self:_bind(btn,"TextColor3","Mut")
		local padL = Instance.new("UIPadding",btn) padL.PaddingLeft=UDim.new(0,12)
		local page = self:_bind(self:_new("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageTransparency=.25,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false,ZIndex=4,Parent=self._content},"ScrollBarImageColor3","Hi"))
		local pp = Instance.new("UIPadding",page) pp.PaddingTop,pp.PaddingBottom,pp.PaddingLeft,pp.PaddingRight=UDim.new(0,18),UDim.new(0,28),UDim.new(0,18),UDim.new(0,22)
		Instance.new("UIListLayout",page).Padding=UDim.new(0,9)

		local tab = setmetatable({ _win = self, _page = page }, TabObj)
		local function open()
			if self._activeTab then
				tw(self._activeTab.btn,E_FAST,{BackgroundTransparency=1,TextColor3=self.Theme.Mut})
				if self._activeTab.sk then tw(self._activeTab.sk,E_FAST,{Transparency=1}) end
				self._activeTab.page.Visible=false
			end
			self._activeTab = { btn=btn, sk=sk, page=page }
			tw(btn,E_FAST,{BackgroundTransparency=.08,TextColor3=self.Theme.Txt})
			if sk then tw(sk,E_FAST,{Transparency=0,Color=self.Theme.Hi}) end
			tw(self._ind,E_SNAP,{Position=UDim2.fromOffset(0,86+(ord-1)*42+7)})
			page.Visible,page.Position=true,UDim2.fromOffset(0,18) tw(page,E_SNAP,{Position=UDim2.new()})
		end
		btn.MouseButton1Click:Connect(function() self:_ripple(btn,UIS:GetMouseLocation().X,UIS:GetMouseLocation().Y-36) open() end)
		if ord == 1 then open() end
		return tab
	end

	return self
end

return AetherLib
