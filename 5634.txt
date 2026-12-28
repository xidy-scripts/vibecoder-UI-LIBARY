local Players, TweenService, UIS, RunService, Stats, Workspace =
	game:GetService("Players"), game:GetService("TweenService"), game:GetService("UserInputService"),
	game:GetService("RunService"), game:GetService("Stats"), game:GetService("Workspace")

local LP = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or game:GetService("CoreGui")

local Lib = {}
Lib.__index = Lib

local Themes = {
	Black = { Bg = Color3.fromRGB(8,8,10), Surf = Color3.fromRGB(13,13,16), Card = Color3.fromRGB(18,18,22), Hov = Color3.fromRGB(27,27,33), Bdr = Color3.fromRGB(40,40,48), Hi = Color3.fromRGB(85,85,102), Acc = Color3.fromRGB(244,244,248), AccT = Color3.fromRGB(8,8,10), Txt = Color3.fromRGB(248,248,252), Mut = Color3.fromRGB(132,132,148), Gh = Color3.fromRGB(255,255,255) },
	White = { Bg = Color3.fromRGB(242,243,247), Surf = Color3.fromRGB(252,252,255), Card = Color3.fromRGB(255,255,255), Hov = Color3.fromRGB(230,232,238), Bdr = Color3.fromRGB(204,208,218), Hi = Color3.fromRGB(120,126,142), Acc = Color3.fromRGB(14,14,18), AccT = Color3.fromRGB(255,255,255), Txt = Color3.fromRGB(14,14,18), Mut = Color3.fromRGB(98,102,116), Gh = Color3.fromRGB(14,14,18) },
	["Dark Blue"] = { Bg = Color3.fromRGB(6,10,20), Surf = Color3.fromRGB(10,16,31), Card = Color3.fromRGB(15,24,44), Hov = Color3.fromRGB(22,35,62), Bdr = Color3.fromRGB(34,52,88), Hi = Color3.fromRGB(78,138,255), Acc = Color3.fromRGB(72,136,255), AccT = Color3.fromRGB(255,255,255), Txt = Color3.fromRGB(238,244,255), Mut = Color3.fromRGB(122,146,192), Gh = Color3.fromRGB(72,136,255) },
	["Light Blue"] = { Bg = Color3.fromRGB(10,18,27), Surf = Color3.fromRGB(15,27,39), Card = Color3.fromRGB(21,37,52), Hov = Color3.fromRGB(30,52,72), Bdr = Color3.fromRGB(46,82,110), Hi = Color3.fromRGB(122,212,255), Acc = Color3.fromRGB(118,208,255), AccT = Color3.fromRGB(8,16,24), Txt = Color3.fromRGB(240,249,255), Mut = Color3.fromRGB(138,178,206), Gh = Color3.fromRGB(118,208,255) },
}

local E_SNAP = TweenInfo.new(0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local E_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local E_POP  = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local function tw(o, i, p) local t = TweenService:Create(o, i, p) t:Play() return t end

local function vp()
	local c = Workspace.CurrentCamera
	return (c and c.ViewportSize.X > 0) and c.ViewportSize or Vector2.new(1920, 1080)
end

local function clampPos(pos, sz, pad)
	local v = vp()
	return UDim2.fromOffset(
		math.round(math.clamp(pos.X.Scale * v.X + pos.X.Offset, pad, math.max(pad, v.X - sz.X - pad))),
		math.round(math.clamp(pos.Y.Scale * v.Y + pos.Y.Offset, pad, math.max(pad, v.Y - sz.Y - pad)))
	)
end

local TabMethods = {}
TabMethods.__index = TabMethods

function TabMethods:AddSection(text)
	local lbl = self._win:_new("TextLabel", {
		Text = string.upper(text), Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -6, 0, 20), Parent = self._page,
	})
	self._win:_bind(lbl, "TextColor3", "Mut")
	return lbl
end

function TabMethods:AddLabel(text)
	local lbl = self._win:_new("TextLabel", {
		Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -6, 0, 22), Parent = self._page,
	})
	self._win:_bind(lbl, "TextColor3", "Mut")
	return lbl
end

function TabMethods:AddButton(label, cb)
	local w = self._win
	local b = w:_bind(w:_new("TextButton", {
		Text = label, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false,
		Size = UDim2.new(1, -6, 0, 42), BorderSizePixel = 0, Parent = self._page,
	}, 8, "Bdr"), "BackgroundColor3", "Card")
	w:_bind(b, "TextColor3", "Txt")
	local sc = Instance.new("UIScale", b)
	b.MouseEnter:Connect(function() tw(b, E_FAST, { BackgroundColor3 = w._cur.Hov }) end)
	b.MouseLeave:Connect(function() tw(b, E_FAST, { BackgroundColor3 = w._cur.Card }) end)
	b.MouseButton1Click:Connect(function()
		tw(sc, E_FAST, { Scale = 0.97 }).Completed:Once(function() tw(sc, E_POP, { Scale = 1 }) end)
		if cb then cb() end
	end)
	return b
end

function TabMethods:AddToggle(label, default, cb)
	local w = self._win
	local state = default == true
	local card = w:_bind(w:_new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.new(1, -6, 0, 44),
		BorderSizePixel = 0, Parent = self._page,
	}, 8, "Bdr"), "BackgroundColor3", "Card")
	w:_bind(w:_new("TextLabel", {
		Text = label, Font = Enum.Font.GothamMedium, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(14, 0), Parent = card,
	}), "TextColor3", "Txt")
	local track = w:_new("Frame", {
		Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11),
		BorderSizePixel = 0, BackgroundColor3 = state and w._cur.Acc or w._cur.Bdr, Parent = card,
	}, 999)
	local knob = w:_new("Frame", {
		Size = UDim2.fromOffset(16, 16), Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		BorderSizePixel = 0, BackgroundColor3 = state and w._cur.AccT or w._cur.Txt, Parent = track,
	}, 999)

	card.MouseEnter:Connect(function() tw(card, E_FAST, { BackgroundColor3 = w._cur.Hov }) end)
	card.MouseLeave:Connect(function() tw(card, E_FAST, { BackgroundColor3 = w._cur.Card }) end)
	card.MouseButton1Click:Connect(function()
		state = not state
		tw(track, E_FAST, { BackgroundColor3 = state and w._cur.Acc or w._cur.Bdr })
		tw(knob, E_POP, {
			Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = state and w._cur.AccT or w._cur.Txt,
		})
		if cb then cb(state) end
	end)
	return { Set = function(_, v) state = not v card:Activate() end, Get = function() return state end }
end

function TabMethods:AddSlider(label, minV, maxV, default, cb)
	local w = self._win
	local val = math.clamp(default or minV, minV, maxV)
	local card = w:_bind(w:_new("Frame", {
		Size = UDim2.new(1, -6, 0, 54), BorderSizePixel = 0, Parent = self._page,
	}, 8, "Bdr"), "BackgroundColor3", "Card")
	w:_bind(w:_new("TextLabel", {
		Text = label, Font = Enum.Font.GothamMedium, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -90, 0, 22), Position = UDim2.fromOffset(14, 6), Parent = card,
	}), "TextColor3", "Txt")
	local read = w:_bind(w:_new("TextLabel", {
		Text = tostring(val), Font = Enum.Font.Code, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
		Size = UDim2.new(0, 64, 0, 22), Position = UDim2.new(1, -78, 0, 6), Parent = card,
	}), "TextColor3", "Mut")
	local bar = w:_bind(w:_new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.new(1, -28, 0, 6),
		Position = UDim2.fromOffset(14, 36), BorderSizePixel = 0, Parent = card,
	}, 999), "BackgroundColor3", "Bdr")
	local fill = w:_bind(w:_new("Frame", {
		Size = UDim2.fromScale((val - minV) / math.max(1e-6, maxV - minV), 1),
		BorderSizePixel = 0, Parent = bar,
	}, 999), "BackgroundColor3", "Acc")

	local sliding = false
	local function setFromX(x)
		local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		val = math.round(minV + pct * (maxV - minV))
		fill.Size = UDim2.fromScale((val - minV) / math.max(1e-6, maxV - minV), 1)
		read.Text = tostring(val)
		if cb then cb(val) end
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = true setFromX(i.Position.X)
		end
	end)
	w:_track(UIS.InputChanged:Connect(function(i)
		if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end))
	w:_track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))
	return { Get = function() return val end }
end

function Lib.CreateWindow(opts)
	opts = opts or {}
	local name = opts.Name or "AetherUI"
	local titleText = opts.Title or "AETHER"
	local winW, winH = opts.Width or 740, opts.Height or 470
	local minW, minH = opts.MinWidth or 540, opts.MinHeight or 360
	local maxW, maxH = opts.MaxWidth or 1160, opts.MaxHeight or 780
	local pad = opts.EdgePadding or 8
	local themeName = Themes[opts.Theme] and opts.Theme or "Dark Blue"

	if ParentGui:FindFirstChild(name) then ParentGui[name]:Destroy() end

	local self = setmetatable({
		_conns = {}, _reg = {}, _cur = Themes[themeName], _dead = false, _onClose = opts.OnTerminate,
	}, Lib)

	function self:_track(c) table.insert(self._conns, c) return c end
	function self:_bind(o, p, k) o[p] = self._cur[k] table.insert(self._reg, { o, p, k }) return o end
	function self:_new(cls, props, rad, strokeKey)
		local o = Instance.new(cls)
		for k, v in pairs(props) do o[k] = v end
		if rad then Instance.new("UICorner", o).CornerRadius = (rad >= 999) and UDim.new(1, 0) or UDim.new(0, rad) end
		if strokeKey then
			local s = Instance.new("UIStroke", o)
			s.Thickness, s.ApplyStrokeMode = 1, Enum.ApplyStrokeMode.Border
			self:_bind(s, "Color", strokeKey)
		end
		return o
	end

	local Gui = self:_new("ScreenGui", {
		Name = name, ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = ParentGui,
	})
	self._gui = Gui

	local Ghost = self:_bind(self:_new("Frame", {
		Size = UDim2.fromOffset(winW, winH), BackgroundTransparency = 1,
		BorderSizePixel = 0, Visible = false, ZIndex = 120, Parent = Gui,
	}), "BackgroundColor3", "Gh")
	local function gLine(a, p, s)
		return self:_bind(self:_new("Frame", {
			AnchorPoint = a, Position = p, Size = s, BackgroundTransparency = 1,
			BorderSizePixel = 0, ZIndex = 121, Parent = Ghost,
		}), "BackgroundColor3", "Gh")
	end
	local GL = {
		gLine(Vector2.new(.5,0), UDim2.new(.5,0,0,0), UDim2.new(0,0,0,2)),
		gLine(Vector2.new(.5,1), UDim2.new(.5,0,1,0), UDim2.new(0,0,0,2)),
		gLine(Vector2.new(0,.5), UDim2.new(0,0,.5,0), UDim2.new(0,2,0,0)),
		gLine(Vector2.new(1,.5), UDim2.new(1,0,.5,0), UDim2.new(0,2,0,0)),
	}
	local function setGhost(v)
		if v then
			Ghost.Visible = true tw(Ghost, E_FAST, { BackgroundTransparency = 0.94 })
			for i, l in ipairs(GL) do tw(l, E_SNAP, { Size = i <= 2 and UDim2.new(1,0,0,2) or UDim2.new(0,2,1,0), BackgroundTransparency = 0.05 }) end
		else
			tw(Ghost, E_FAST, { BackgroundTransparency = 1 })
			for i, l in ipairs(GL) do tw(l, E_FAST, { Size = i <= 2 and UDim2.new(0,0,0,2) or UDim2.new(0,2,0,0), BackgroundTransparency = 1 }) end
			task.delay(0.16, function() if GL[1].BackgroundTransparency >= 0.99 then Ghost.Visible = false end end)
		end
	end

	local Pill = self:_bind(self:_new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(396, 42),
		BorderSizePixel = 0, Visible = false, ZIndex = 90, Parent = Gui,
	}, 999, "Hi"), "BackgroundColor3", "Surf")
	local PillSc = Instance.new("UIScale", Pill) PillSc.Scale = 0.85
	local PAv = self:_new("ImageLabel", { Size = UDim2.fromOffset(26,26), Position = UDim2.new(0,8,.5,-13), BackgroundTransparency = 1, ZIndex = 91, Parent = Pill }, 999)
	self:_bind(self:_new("TextLabel", { Text = LP.Name, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(0,128,1,0), Position = UDim2.fromOffset(42,0), ZIndex = 91, Parent = Pill }), "TextColor3", "Txt")
	local PillStats = self:_bind(self:_new("TextLabel", { Text = "60 FPS · 0ms", Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Size = UDim2.new(0,136,1,0), Position = UDim2.new(1,-182,0,0), ZIndex = 91, Parent = Pill }), "TextColor3", "Mut")
	self:_bind(self:_new("TextLabel", { Text = "OPEN", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundTransparency = 1, Size = UDim2.fromOffset(36,22), Position = UDim2.new(1,-42,.5,-11), ZIndex = 91, Parent = Pill }), "TextColor3", "Acc")

	local v0 = vp()
	local Main = self:_bind(self:_new("Frame", {
		Size = UDim2.fromOffset(winW, winH),
		Position = clampPos(UDim2.fromOffset((v0.X - winW) / 2, (v0.Y - winH) / 2), Vector2.new(winW, winH), pad),
		BorderSizePixel = 0, ClipsDescendants = true, Parent = Gui,
	}, 12, "Bdr"), "BackgroundColor3", "Bg")
	local MainSc = Instance.new("UIScale", Main) MainSc.Scale = 0.92 tw(MainSc, E_POP, { Scale = 1 })

	local Topbar = self:_bind(self:_new("Frame", { Size = UDim2.new(1,0,0,52), BorderSizePixel = 0, ClipsDescendants = true, Parent = Main }, 12), "BackgroundColor3", "Surf")
	self:_bind(self:_new("Frame", { Size = UDim2.new(1,0,0,12), Position = UDim2.new(0,0,1,-12), BorderSizePixel = 0, Parent = Topbar }), "BackgroundColor3", "Surf")
	self:_bind(self:_new("Frame", { Size = UDim2.new(1,0,0,1), Position = UDim2.new(0,0,1,-1), BorderSizePixel = 0, ZIndex = 2, Parent = Topbar }), "BackgroundColor3", "Bdr")
	self:_bind(self:_new("TextLabel", { Text = titleText, Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(0,100,1,0), Position = UDim2.fromOffset(18,0), ZIndex = 3, Parent = Topbar }), "TextColor3", "Txt")
	local Badge = self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(156,26), Position = UDim2.new(0,102,.5,-13), BorderSizePixel = 0, ZIndex = 3, Parent = Topbar }, 999, "Bdr"), "BackgroundColor3", "Card")
	local StatsLbl = self:_bind(self:_new("TextLabel", { Text = "60 FPS  |  0ms", Font = Enum.Font.Code, TextSize = 11, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), Parent = Badge }), "TextColor3", "Txt")
	local SizeLbl = self:_bind(self:_new("TextLabel", { Text = winW .. " × " .. winH, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Size = UDim2.new(0,110,1,0), Position = UDim2.new(1,-206,0,0), ZIndex = 3, Parent = Topbar }), "TextColor3", "Mut")
	local MinBtn = self:_bind(self:_new("TextButton", { Text = "—", Font = Enum.Font.GothamMedium, TextSize = 15, AutoButtonColor = false, Size = UDim2.fromOffset(32,32), Position = UDim2.new(1,-84,.5,-16), BorderSizePixel = 0, ZIndex = 3, Parent = Topbar }, 7), "BackgroundColor3", "Card")
	self:_bind(MinBtn, "TextColor3", "Txt")
	local CloseBtn = self:_new("TextButton", { Text = "×", Font = Enum.Font.GothamMedium, TextSize = 20, AutoButtonColor = false, Size = UDim2.fromOffset(32,32), Position = UDim2.new(1,-46,.5,-16), BorderSizePixel = 0, ZIndex = 3, BackgroundColor3 = Color3.fromRGB(48,18,22), TextColor3 = Color3.fromRGB(255,110,122), Parent = Topbar }, 7)

	local Side = self:_bind(self:_new("Frame", { Size = UDim2.new(0,206,1,-52), Position = UDim2.fromOffset(0,52), BorderSizePixel = 0, Parent = Main }), "BackgroundColor3", "Surf")
	self:_bind(self:_new("Frame", { Size = UDim2.new(0,1,1,0), Position = UDim2.new(1,-1,0,0), BorderSizePixel = 0, Parent = Side }), "BackgroundColor3", "Bdr")
	local Prof = self:_bind(self:_new("Frame", { Size = UDim2.new(1,-24,0,62), Position = UDim2.fromOffset(12,12), BorderSizePixel = 0, Parent = Side }, 9, "Bdr"), "BackgroundColor3", "Card")
	local Av = self:_new("ImageLabel", { Size = UDim2.fromOffset(42,42), Position = UDim2.fromOffset(10,10), BackgroundTransparency = 1, Parent = Prof }, 999)
	self:_bind(self:_new("TextLabel", { Text = LP.DisplayName, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Size = UDim2.new(1,-64,0,18), Position = UDim2.fromOffset(60,12), Parent = Prof }), "TextColor3", "Txt")
	self:_bind(self:_new("TextLabel", { Text = "@" .. LP.Name, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Size = UDim2.new(1,-64,0,16), Position = UDim2.fromOffset(60,31), Parent = Prof }), "TextColor3", "Mut")
	task.spawn(function()
		local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
		if ok and img then Av.Image, PAv.Image = img, img end
	end)

	local TabList = self:_new("Frame", { Size = UDim2.new(1,-24,1,-92), Position = UDim2.fromOffset(12,84), BackgroundTransparency = 1, Parent = Side })
	Instance.new("UIListLayout", TabList).Padding = UDim.new(0, 6)
	local Ind = self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(3,24), Position = UDim2.fromOffset(0,91), BorderSizePixel = 0, ZIndex = 6, Parent = Side }, 2), "BackgroundColor3", "Acc")
	local Content = self:_new("Frame", { Size = UDim2.new(1,-206,1,-52), Position = UDim2.fromOffset(206,52), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Main })

	local Overlay = self:_new("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, Visible = false, ZIndex = 80, Parent = Main })
	local CCard = self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(340,156), AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5), BorderSizePixel = 0, ZIndex = 81, Parent = Overlay }, 10, "Hi"), "BackgroundColor3", "Surf")
	local CSc = Instance.new("UIScale", CCard) CSc.Scale = 0.88
	self:_bind(self:_new("TextLabel", { Text = "Are you sure u wanna close UI?", Font = Enum.Font.GothamBold, TextSize = 15, TextWrapped = true, BackgroundTransparency = 1, Size = UDim2.new(1,-32,0,38), Position = UDim2.fromOffset(16,20), ZIndex = 82, Parent = CCard }), "TextColor3", "Txt")
	local CancelB = self:_bind(self:_new("TextButton", { Text = "Cancel", Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, Size = UDim2.fromOffset(142,36), Position = UDim2.new(0,16,1,-52), BorderSizePixel = 0, ZIndex = 82, Parent = CCard }, 7, "Bdr"), "BackgroundColor3", "Card")
	self:_bind(CancelB, "TextColor3", "Txt")
	local CloseConfirmB = self:_new("TextButton", { Text = "Close UI", Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, Size = UDim2.fromOffset(142,36), Position = UDim2.new(1,-158,1,-52), BorderSizePixel = 0, ZIndex = 82, BackgroundColor3 = Color3.fromRGB(218,54,68), TextColor3 = Color3.new(1,1,1), Parent = CCard }, 7)

	local confirmOpen, mini = false, false
	local function setConfirm(v)
		confirmOpen = v
		if v then Overlay.Visible = true tw(Overlay, E_FAST, { BackgroundTransparency = 0.55 }) tw(CSc, E_POP, { Scale = 1 })
		else tw(Overlay, E_FAST, { BackgroundTransparency = 1 }) tw(CSc, E_FAST, { Scale = 0.88 }).Completed:Once(function() if not confirmOpen then Overlay.Visible = false end end) end
	end
	function self:SetMinimized(v)
		mini = v if v then setConfirm(false) end
		if mini then tw(MainSc, E_FAST, { Scale = 0.9 }).Completed:Once(function() if not mini then return end Main.Visible, Pill.Visible, Pill.Position = false, true, UDim2.new(.5,0,0,-24) tw(Pill, E_SNAP, { Position = UDim2.new(.5,0,0,12) }) tw(PillSc, E_POP, { Scale = 1 }) end)
		else tw(Pill, E_FAST, { Position = UDim2.new(.5,0,0,-20) }).Completed:Once(function() if mini then return end Pill.Visible, Main.Visible = false, true tw(MainSc, E_POP, { Scale = 1 }) end) end
	end
	function self:SetTheme(tName)
		local t = Themes[tName] if not t then return end
		self._cur = t
		for _, r in ipairs(self._reg) do if r[1].Parent then tw(r[1], E_FAST, { [r[2]] = t[r[3]] }) end end
	end
	function self:Terminate()
		if self._dead then return end self._dead = true
		for _, c in ipairs(self._conns) do if c.Connected then c:Disconnect() end end
		table.clear(self._conns)
		if self._onClose then pcall(self._onClose) end
		Gui:Destroy()
	end

	MinBtn.MouseButton1Click:Connect(function() self:SetMinimized(true) end)
	Pill.MouseButton1Click:Connect(function() self:SetMinimized(false) end)
	CloseBtn.MouseButton1Click:Connect(function() setConfirm(true) end)
	CancelB.MouseButton1Click:Connect(function() setConfirm(false) end)
	CloseConfirmB.MouseButton1Click:Connect(function() self:Terminate() end)

	local Grip = self:_new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(24,24), Position = UDim2.new(1,-24,1,-24), ZIndex = 30, Parent = Main })
	for i = 1, 3 do self:_bind(self:_new("Frame", { Size = UDim2.fromOffset(2,4+i*4), Position = UDim2.new(1,-(5+i*4),1,-(5+i*2)), AnchorPoint = Vector2.new(.5,.5), Rotation = 45, BorderSizePixel = 0, BackgroundTransparency = 0.3, ZIndex = 31, Parent = Grip }), "BackgroundColor3", "Mut") end

	local mode, m0, p0, s0, tPos, tSize = nil, Vector2.zero, UDim2.new(), Vector2.zero, Main.Position, Vector2.new(winW, winH)
	Topbar.InputBegan:Connect(function(i) if not confirmOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then mode, m0, p0, tPos = "drag", i.Position, Main.Position, clampPos(Main.Position, Main.AbsoluteSize, pad) Ghost.Position, Ghost.Size = tPos, Main.Size setGhost(true) end end)
	Grip.InputBegan:Connect(function(i) if not confirmOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then mode, m0, s0, tSize = "resize", i.Position, Main.AbsoluteSize, Main.AbsoluteSize Ghost.Position, Ghost.Size = Main.Position, Main.Size setGhost(true) end end)
	self:_track(UIS.InputChanged:Connect(function(i)
		if not mode or (i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch) then return end
		local d = i.Position - m0
		if mode == "drag" then tPos = clampPos(UDim2.fromOffset(p0.X.Offset + d.X, p0.Y.Offset + d.Y), Main.AbsoluteSize, pad) Ghost.Position = tPos
		else local v = vp() local mw, mh = math.max(minW, math.min(maxW, v.X - Main.AbsolutePosition.X - pad)), math.max(minH, math.min(maxH, v.Y - Main.AbsolutePosition.Y - pad))
			tSize = Vector2.new(math.clamp(math.floor(s0.X + d.X), minW, mw), math.clamp(math.floor(s0.Y + d.Y), minH, mh)) Ghost.Size = UDim2.fromOffset(tSize.X, tSize.Y) SizeLbl.Text = tSize.X .. " × " .. tSize.Y end
	end))
	self:_track(UIS.InputEnded:Connect(function(i)
		if mode and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			if mode == "drag" then tw(Main, E_SNAP, { Position = tPos }) else tw(Main, E_SNAP, { Size = UDim2.fromOffset(tSize.X, tSize.Y) }) end
			mode = nil setGhost(false)
		end
	end))
	if Workspace.CurrentCamera then
		self:_track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			Main.Position = clampPos(Main.Position, Main.AbsoluteSize, pad)
		end))
	end

	local fc, acc = 0, 0
	self:_track(RunService.RenderStepped:Connect(function(dt)
		fc += 1 acc += dt
		if acc >= 0.35 then
			local ok, item = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"] end)
			local fps, ping = math.clamp(math.round(fc / acc), 1, 999), (ok and item) and math.round(item:GetValue()) or 0
			StatsLbl.Text, PillStats.Text = string.format("%d FPS  |  %dms", fps, ping), string.format("%d FPS · %dms", fps, ping)
			fc, acc = 0, 0
		end
	end))

	local activeTab, tabCount = nil, 0
	function self:AddTab(tabName)
		tabCount += 1 local ord = tabCount
		local btn = self:_bind(self:_new("TextButton", {
			Text = tabName, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false, Size = UDim2.new(1,0,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = ord, Parent = TabList,
		}, 8), "BackgroundColor3", "Card")
		self:_bind(btn, "TextColor3", "Mut")
		Instance.new("UIPadding", btn).PaddingLeft = UDim.new(0, 14)
		local page = self:_bind(self:_new("ScrollingFrame", {
			Size = UDim2.new(1,-36,1,-32), Position = UDim2.fromOffset(18,16), BackgroundTransparency = 1,
			BorderSizePixel = 0, ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = Content,
		}, nil, nil), "ScrollBarImageColor3", "Hi")
		Instance.new("UIListLayout", page).Padding = UDim.new(0, 10)

		local tab = setmetatable({ _win = self, _page = page }, TabMethods)
		local function open()
			if activeTab then tw(activeTab[1], E_FAST, { BackgroundTransparency = 1, TextColor3 = self._cur.Mut }) activeTab[2].Visible = false end
			activeTab = { btn, page } tw(btn, E_FAST, { BackgroundTransparency = 0, TextColor3 = self._cur.Txt })
			tw(Ind, E_SNAP, { Position = UDim2.fromOffset(0, 84 + (ord - 1) * 44 + 7) })
			page.Visible, page.Position = true, UDim2.fromOffset(18, 30) tw(page, E_SNAP, { Position = UDim2.fromOffset(18, 16) })
		end
		btn.MouseButton1Click:Connect(open)
		if ord == 1 then open() end
		return tab
	end

	return self
end

return Lib