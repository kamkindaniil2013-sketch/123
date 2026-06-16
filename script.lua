-- ULTIMATE CHEAT BY FINX (2026)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(newChar)
	character = newChar
	humanoid = newChar:WaitForChild("Humanoid")
	rootPart = newChar:WaitForChild("HumanoidRootPart")
end)

-- Переменные функционала
local walkSpeed = 16
local jumpPower = 50
local strafeEnabled = true
local infJumpEnabled = false
local noclipEnabled = false
local flyEnabled = false
local flySpeed = 60
local menuOpen = true
local settingsOpen = false
local showBindsHUD = true
local isDestroyed = false

local binds = {
	ToggleMenu = Enum.KeyCode.K,
	InfJump = Enum.KeyCode.J,
	Strafes = Enum.KeyCode.H,
	Noclip = Enum.KeyCode.V,
	Fly = Enum.KeyCode.F,
}
local listeningForBind = nil
local connections = {}

-- ==========================================
-- КРАСИВОЕ ИНТРО (БУКВЫ В ЛИНИЮ)
-- ==========================================
local introGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
introGui.Name = "FinxIntro"

local introBg = Instance.new("Frame", introGui)
introBg.Size = UDim2.new(1, 0, 1, 0)
introBg.BackgroundColor3 = Color3.fromRGB(10, 8, 15)
introBg.BackgroundTransparency = 1

local textContainer = Instance.new("Frame", introBg)
textContainer.Size = UDim2.new(1, 0, 0, 150)
textContainer.Position = UDim2.new(0, 0, 0.5, -75)
textContainer.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout", textContainer)
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 15)

local introText = "BY FINX"
task.spawn(function()
	TweenService:Create(introBg, TweenInfo.new(0.4), {BackgroundTransparency = 0.2}):Play()
	task.wait(0.2)
	for i = 1, #introText do
		local char = string.sub(introText, i, i)
		local label = Instance.new("TextLabel", textContainer)
		label.Size = UDim2.new(0, char == " " and 40 or 100, 1, 0)
		label.Text = char
		label.TextColor3 = Color3.fromRGB(140, 50, 255)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 1
		label.BackgroundTransparency = 1
		label.TextTransparency = 1
		if char ~= " " then
			local stroke = Instance.new("UIStroke", label)
			stroke.Color = Color3.fromRGB(180, 100, 255)
			stroke.Thickness = 4
			stroke.Transparency = 1
			TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextSize = 110, TextTransparency = 0}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.4), {Transparency = 0}):Play()
			task.wait(0.2)
		else
			task.wait(0.1)
		end
	end
	task.wait(1)
	for _, child in pairs(textContainer:GetChildren()) do
		if child:IsA("TextLabel") then
			TweenService:Create(child, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
		end
	end
	TweenService:Create(introBg, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
	task.wait(0.4)
	introGui:Destroy()
end)

-- ==========================================
-- ОСНОВНОЙ ИНТЕРФЕЙС
-- ==========================================
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "FinxMegaMenu"
screenGui.ResetOnSpawn = false

-- Главное меню (Увеличена высота до 470, чтобы влезла настройка флая)
local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 360, 0, 470)
main.Position = UDim2.new(0.05, 0, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(16, 14, 22)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.ClipsDescendants = true
main.Visible = false

local rainContainer = Instance.new("Frame", main)
rainContainer.Size = UDim2.new(1, 0, 1, 0)
rainContainer.BackgroundTransparency = 1
rainContainer.ZIndex = 1

-- Окно настроек (Увеличена высота до 340, чтобы ничего не обрезалось снизу)
local settingsPanel = Instance.new("Frame", screenGui)
settingsPanel.Size = UDim2.new(0, 260, 0, 340)
settingsPanel.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
settingsPanel.BorderSizePixel = 0
settingsPanel.Visible = false

local hudPanel = Instance.new("Frame", screenGui)
hudPanel.Size = UDim2.new(0, 190, 0, 30)
hudPanel.Position = UDim2.new(0.8, 0, 0.6, 0)
hudPanel.BackgroundColor3 = Color3.fromRGB(12, 10, 16, 0.8)
hudPanel.BorderSizePixel = 0
hudPanel.Active = true
hudPanel.Draggable = true

local hudLayout = Instance.new("UIListLayout", hudPanel)
hudLayout.SortOrder = Enum.SortOrder.LayoutOrder
hudLayout.Padding = UDim.new(0, 5)

local function applyStyle(frame, strokeColor, radius)
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, radius or 12)
	local strk = Instance.new("UIStroke", frame)
	strk.Color = strokeColor or Color3.fromRGB(138, 43, 226)
	strk.Thickness = 2
end
applyStyle(main)
applyStyle(settingsPanel, Color3.fromRGB(110, 75, 200))
applyStyle(hudPanel, Color3.fromRGB(138, 43, 226, 0.5), 6)

local hudTitle = Instance.new("TextLabel", hudPanel)
hudTitle.Size = UDim2.new(1, 0, 0, 28)
hudTitle.Text = "  KEYBINDS HUD"
hudTitle.TextColor3 = Color3.fromRGB(180, 150, 255)
hudTitle.BackgroundColor3 = Color3.fromRGB(22, 18, 30)
hudTitle.Font = Enum.Font.GothamBold
hudTitle.TextSize = 11
hudTitle.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", hudTitle).CornerRadius = UDim.new(0, 6)

RunService.RenderStepped:Connect(function()
	if main.Visible and settingsPanel.Visible then
		settingsPanel.Position = UDim2.new(0, main.AbsolutePosition.X + main.AbsoluteSize.X + 15, 0, main.AbsolutePosition.Y)
	end
end)

task.delay(2.2, function() if not isDestroyed then main.Visible = true end end)

-- ==========================================
-- ЭФФЕКТ ДОЖДЯ
-- ==========================================
task.spawn(function()
	while task.wait(0.08) do
		if not isDestroyed and main.Visible then
			local drop = Instance.new("Frame", rainContainer)
			drop.Size = UDim2.new(0, 2, 0, math.random(10, 25))
			drop.Position = UDim2.new(math.random(0, 100) / 100, 0, 0, -30)
			drop.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
			drop.BorderSizePixel = 0
			drop.ZIndex = 1
			
			local dGlow = Instance.new("UIStroke", drop)
			dGlow.Color = Color3.fromRGB(190, 100, 255)
			dGlow.Thickness = 1
			
			local fallTime = math.random(12, 22) / 10
			TweenService:Create(drop, TweenInfo.new(fallTime, Enum.EasingStyle.Linear), {Position = UDim2.new(drop.Position.X.Scale, 0, 1, 10)}):Play()
			TweenService:Create(drop, TweenInfo.new(fallTime, Enum.EasingStyle.QuadIn), {BackgroundTransparency = 0.7}):Play()
			
			game:GetService("Debris"):AddItem(drop, fallTime)
		end
	end
end)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 50)
title.Text = "   BY FINX [PREMIUM]"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundColor3 = Color3.fromRGB(26, 22, 36)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 3
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 12)

local settingsBtn = Instance.new("TextButton", main)
settingsBtn.Size = UDim2.new(0, 40, 0, 40)
settingsBtn.Position = UDim2.new(1, -48, 0, 5)
settingsBtn.Text = "⚙️"
settingsBtn.TextColor3 = Color3.fromRGB(200, 180, 255)
settingsBtn.BackgroundTransparency = 1
settingsBtn.Font = Enum.Font.GothamBold
settingsBtn.TextSize = 20
settingsBtn.ZIndex = 4

settingsBtn.MouseButton1Click:Connect(function()
	settingsOpen = not settingsOpen
	settingsPanel.Visible = settingsOpen
end)

-- ФУНКЦИЯ ДЛЯ ДИНАМИЧЕСКОГО ОБНОВЛЕНИЯ HUD КЕЙБИНДОВ
local activeHudItems = {}
local function updateHUD()
	if not showBindsHUD then 
		hudPanel.Visible = false
		return 
	end
	hudPanel.Visible = true
	
	for _, item in pairs(activeHudItems) do item:Destroy() end
	activeHudItems = {}
	
	local function addHudRow(name, key)
		local row = Instance.new("Frame", hudPanel)
		row.Size = UDim2.new(1, 0, 0, 20)
		row.BackgroundTransparency = 1
		
		local tLabel = Instance.new("TextLabel", row)
		tLabel.Size = UDim2.new(0, 120, 1, 0)
		tLabel.Position = UDim2.new(0, 8, 0, 0)
		tLabel.Text = name
		tLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
		tLabel.Font = Enum.Font.Gotham
		tLabel.TextSize = 11
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.BackgroundTransparency = 1
		
		local kLabel = Instance.new("TextLabel", row)
		kLabel.Size = UDim2.new(0, 50, 1, 0)
		kLabel.Position = UDim2.new(1, -58, 0, 0)
		kLabel.Text = "[" .. key .. "]"
		kLabel.TextColor3 = Color3.fromRGB(160, 120, 240)
		kLabel.Font = Enum.Font.GothamBold
		kLabel.TextSize = 11
		kLabel.TextXAlignment = Enum.TextXAlignment.Right
		kLabel.BackgroundTransparency = 1
		table.insert(activeHudItems, row)
	end

	if infJumpEnabled then addHudRow("Infinity Jump", binds.InfJump.Name) end
	if strafeEnabled then addHudRow("Strafes Stop", binds.Strafes.Name) end
	if noclipEnabled then addHudRow("Noclip Walls", binds.Noclip.Name) end
	if flyEnabled then addHudRow("Fly Mode", binds.Fly.Name) end

	hudPanel.Size = UDim2.new(0, 190, 0, 30 + (#activeHudItems * 22))
end

local function createBtn(text, yPos, onClick)
	local btn = Instance.new("TextButton", main)
	btn.Size = UDim2.new(1, -30, 0, 42)
	btn.Position = UDim2.new(0, 15, 0, yPos)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.ZIndex = 3
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
	
	btn.MouseButton1Click:Connect(function()
		onClick()
		updateHUD()
	end)
	return btn
end

local jumpBtn = createBtn("INFINITY JUMP: OFF", 65, function() infJumpEnabled = not infJumpEnabled end)
local strafeBtn = createBtn("STRAFES (INSTANT STOP): ON", 115, function() strafeEnabled = not strafeEnabled end)
local noclipBtn = createBtn("NOCLIP (WALLHACK): OFF", 165, function() noclipEnabled = not noclipEnabled end)
local flyBtn = createBtn("FLY MODE: OFF", 215, function() flyEnabled = not flyEnabled end)

local function createInputRow(labelText, defaultVal, yPos, onValueChange)
	local frame = Instance.new("Frame", main)
	frame.Size = UDim2.new(1, -30, 0, 40)
	frame.Position = UDim2.new(0, 15, 0, yPos)
	frame.BackgroundColor3 = Color3.fromRGB(32, 28, 43)
	frame.ZIndex = 3
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel", frame)
	lbl.Size = UDim2.new(0, 160, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(240, 240, 240)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 4

	local input = Instance.new("TextBox", frame)
	input.Size = UDim2.new(0, 90, 1, -12)
	input.Position = UDim2.new(1, -102, 0, 6)
	input.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
	input.Text = tostring(defaultVal)
	input.TextColor3 = Color3.fromRGB(0, 255, 160)
	input.Font = Enum.Font.GothamBold
	input.TextSize = 13
	input.ClearTextOnFocus = false
	input.ZIndex = 4
	Instance.new("UICorner", input).CornerRadius = UDim.new(0, 5)
	Instance.new("UIStroke", input).Color = Color3.fromRGB(70, 55, 95)

	input.FocusLost:Connect(function()
		local num = tonumber(input.Text)
		if num then onValueChange(num) else input.Text = tostring(defaultVal) end
	end)
end

-- ТРИ ПОЛЯ НАСТРОЕК (Теперь влезла и регулировка скорости Fly!)
createInputRow("Cкорость ходьбы:", 16, 270, function(val) walkSpeed = math.clamp(val, 0, 4000) end)
createInputRow("Высота прыжка:", 50, 320, function(val) jumpPower = math.clamp(val, 0, 2000) end)
createInputRow("Скорость полета (Fly):", 60, 370, function(val) flySpeed = math.clamp(val, 0, 3000) end)

local destroyBtn = Instance.new("TextButton", main)
destroyBtn.Size = UDim2.new(1, -30, 0, 30)
destroyBtn.Position = UDim2.new(0, 15, 1, -38)
destroyBtn.BackgroundColor3 = Color3.fromRGB(140, 35, 45)
destroyBtn.Text = "УДАЛИТЬ СКРИПТ"
destroyBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
destroyBtn.Font = Enum.Font.GothamBold
destroyBtn.TextSize = 11
destroyBtn.ZIndex = 3
Instance.new("UICorner", destroyBtn).CornerRadius = UDim.new(0, 6)

-- ==========================================
-- ОКНО НАСТРОЕК КЕЙБИНДОВ
-- ==========================================
local sTitle = Instance.new("TextLabel", settingsPanel)
sTitle.Size = UDim2.new(1, 0, 0, 40)
sTitle.Text = "МЕНЮ КЕЙБИНДОВ"
sTitle.TextColor3 = Color3.fromRGB(190, 170, 255)
sTitle.BackgroundTransparency = 1
sTitle.Font = Enum.Font.GothamBold
sTitle.TextSize = 13

local function createBindRow(text, yPos, bindName)
	local frame = Instance.new("Frame", settingsPanel)
	frame.Size = UDim2.new(1, -20, 0, 32)
	frame.Position = UDim2.new(0, 10, 0, yPos)
	frame.BackgroundTransparency = 1
	
	local lbl = Instance.new("TextLabel", frame)
	lbl.Size = UDim2.new(0, 140, 1, 0)
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(0, 80, 1, -4)
	btn.Position = UDim2.new(1, -80, 0, 2)
	btn.Text = binds[bindName] and binds[bindName].Name or "NONE"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundColor3 = Color3.fromRGB(45, 38, 60)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
	
	btn.MouseButton1Click:Connect(function()
		listeningForBind = bindName
		btn.Text = "..."
		btn.TextColor3 = Color3.fromRGB(255, 255, 0)
	end)
	return btn
end

local bMenu = createBindRow("Открыть Меню:", 45, "ToggleMenu")
local bJump = createBindRow("Бесконечный прыжок:", 85, "InfJump")
local bStrafe = createBindRow("Стрейфы (Стоп):", 125, "Strafes")
local bNoclip = createBindRow("Проход сквозь стены:", 165, "Noclip")
local bFly = createBindRow("Режим Полета:", 205, "Fly")

-- Переключатель HUD (Опущен чуть ниже, теперь его идеально видно!)
local hudToggleFrame = Instance.new("Frame", settingsPanel)
hudToggleFrame.Size = UDim2.new(1, -20, 0, 35)
hudToggleFrame.Position = UDim2.new(0, 10, 0, 265)
hudToggleFrame.BackgroundTransparency = 1

local hudToggleLbl = Instance.new("TextLabel", hudToggleFrame)
hudToggleLbl.Size = UDim2.new(0, 140, 1, 0)
hudToggleLbl.Text = "Показывать HUD биндов:"
hudToggleLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
hudToggleLbl.Font = Enum.Font.GothamSemibold
hudToggleLbl.TextSize = 11
hudToggleLbl.BackgroundTransparency = 1
hudToggleLbl.TextXAlignment = Enum.TextXAlignment.Left

local hudToggleBtn = Instance.new("TextButton", hudToggleFrame)
hudToggleBtn.Size = UDim2.new(0, 70, 1, -6)
hudToggleBtn.Position = UDim2.new(1, -70, 0, 3)
hudToggleBtn.Text = "ВКЛ"
hudToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hudToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 117, 89)
hudToggleBtn.Font = Enum.Font.GothamBold
hudToggleBtn.TextSize = 11
Instance.new("UICorner", hudToggleBtn).CornerRadius = UDim.new(0, 4)

hudToggleBtn.MouseButton1Click:Connect(function()
	showBindsHUD = not showBindsHUD
	hudToggleBtn.Text = showBindsHUD and "ВКЛ" or "ВЫКЛ"
	hudToggleBtn.BackgroundColor3 = showBindsHUD and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(130, 35, 45)
	updateHUD()
end)

-- ==========================================
-- ОБРАБОТКА НАЖАТИЙ НА КЛАВИАТУРЕ
-- ==========================================
connections.Input = UserInputService.InputBegan:Connect(function(input, processed)
	if listeningForBind and input.UserInputType == Enum.UserInputType.Keyboard then
		binds[listeningForBind] = input.KeyCode
		bMenu.Text = binds.ToggleMenu.Name
		bJump.Text = binds.InfJump.Name
		bStrafe.Text = binds.Strafes.Name
		bNoclip.Text = binds.Noclip.Name
		bFly.Text = binds.Fly.Name
		listeningForBind = nil
		updateHUD()
		return
	end

	if processed then return end

	if input.KeyCode == binds.ToggleMenu then
		menuOpen = not menuOpen
		main.Visible = menuOpen
		if not menuOpen then settingsPanel.Visible = false settingsOpen = false end
	elseif input.KeyCode == binds.InfJump then
		infJumpEnabled = not infJumpEnabled
		updateHUD()
	elseif input.KeyCode == binds.Strafes then
		strafeEnabled = not strafeEnabled
		updateHUD()
	elseif input.KeyCode == binds.Noclip then
		noclipEnabled = not noclipEnabled
		updateHUD()
	elseif input.KeyCode == binds.Fly then
		flyEnabled = not flyEnabled
		updateHUD()
	end
end)

connections.Jump = UserInputService.JumpRequest:Connect(function()
	if infJumpEnabled and humanoid and rootPart then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

local function tweenColor(obj, color)
	TweenService:Create(obj, TweenInfo.new(0.2), {BackgroundColor3 = color}):Play()
end

-- ==========================================
-- ПОСТОЯННЫЙ ЦИКЛ ФИЗИКИ И ХАКОВ
-- ==========================================
connections.Heartbeat = RunService.Heartbeat:Connect(function()
	if isDestroyed then return end
	
	-- Визуальный апдейт цветов кнопок
	tweenColor(jumpBtn, infJumpEnabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(35, 32, 47))
	jumpBtn.Text = infJumpEnabled and "INFINITY JUMP: ON" or "INFINITY JUMP: OFF"

	tweenColor(strafeBtn, strafeEnabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(35, 32, 47))
	strafeBtn.Text = strafeEnabled and "STRAFES (INSTANT STOP): ON" or "STRAFES (INSTANT STOP): OFF"

	tweenColor(noclipBtn, noclipEnabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(35, 32, 47))
	noclipBtn.Text = noclipEnabled and "NOCLIP (WALLHACK): ON" or "NOCLIP (WALLHACK): OFF"

	tweenColor(flyBtn, flyEnabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(35, 32, 47))
	flyBtn.Text = flyEnabled and "FLY MODE: ON" or "FLY MODE: OFF"

	-- Логика хаков
	if humanoid and humanoid.Parent and rootPart and rootPart.Parent then
		humanoid.WalkSpeed = walkSpeed
		humanoid.JumpPower = jumpPower
		
		-- Логика стрейфов (Мгновенный Стоп)
		if strafeEnabled and not flyEnabled and humanoid.MoveDirection.Magnitude == 0 then
			rootPart.Velocity = Vector3.new(0, rootPart.Velocity.Y, 0)
		end
		
		-- Логика Noclip
		if noclipEnabled then
			for _, part in pairs(character:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end
		
		-- ИСПРАВЛЕННАЯ ЛОГИКА ПОЛЕТА (FLY) — Теперь летит ровно по камере без инверсий!
		if flyEnabled then
			local camera = workspace.CurrentCamera
			local flyVec = Vector3.new(0, 0, 0)
			
			-- Проверяем, куда двигается персонаж кнопками WASD
			local lookVec = camera.CFrame.LookVector
			local rightVec = camera.CFrame.RightVector
			
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				flyVec = flyVec + lookVec
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				flyVec = flyVec - lookVec
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				flyVec = flyVec + rightVec
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				flyVec = flyVec - rightVec
			end
			
			-- Кнопки подъема вверх и спуска (Space / LeftShift)
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				flyVec = flyVec + Vector3.new(0, 1, 0)
			elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
				flyVec = flyVec - Vector3.new(0, 1, 0)
			end
			
			-- Применяем итоговую скорость полета
			if flyVec.Magnitude > 0 then
				rootPart.Velocity = flyVec.Unit * flySpeed
			else
				rootPart.Velocity = Vector3.new(0, 0, 0) -- Зависание на месте, если ничего не зажато
			end
			humanoid.PlatformStand = true
		else
			if humanoid.PlatformStand then humanoid.PlatformStand = false end
		end
	end
end)

destroyBtn.MouseButton1Click:Connect(function()
	isDestroyed = true
	for _, conn in pairs(connections) do if conn then conn:Disconnect() end end
	if humanoid and humanoid.Parent then 
		humanoid.WalkSpeed = 16 
		humanoid.JumpPower = 50
		humanoid.PlatformStand = false
	end
	screenGui:Destroy()
end)

-- Самый первый запуск интерфейса HUD
updateHUD()
