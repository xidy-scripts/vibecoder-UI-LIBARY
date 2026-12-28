-- exmple

local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/xidy-scripts/vibecoder-UI-LIBARY/main/LIBARY.LUA"))()

local win = Lib.CreateWindow({
	Name = "VibeCoderDemo",
	Title = "VIBE // UI",
	Theme = "Dark Blue",
	OnTerminate = function()
		print("Terminated UI and features.")
	end,
})

local mainTab = win:AddTab("Main")
mainTab:AddSection("Controls")
mainTab:AddToggle("Example Toggle", true, function(v)
	print("Toggle:", v)
end)
mainTab:AddSlider("WalkSpeed", 16, 100, 16, function(v)
	local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v end
end)
mainTab:AddButton("Minify to Top Pill", function()
	win:SetMinimized(true)
end)

local themeTab = win:AddTab("Themes")
for _, themeName in ipairs({ "Black", "White", "Dark Blue", "Light Blue" }) do
	themeTab:AddButton(themeName, function()
		win:SetTheme(themeName)
	end)
end
