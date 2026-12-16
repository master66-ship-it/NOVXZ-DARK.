--========================================================
-- NOVXZ DARK | PURPLE COSMIC EDITION
-- Delta Android | LuaU
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera")

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then
		camera = workspace.CurrentCamera
	end
end)

--========================================================
-- CONFIGURACION
--========================================================

local PURPLE = Color3.fromRGB(155, 25, 255)
local LIGHT_PURPLE = Color3.fromRGB(205, 130, 255)
local DARK = Color3.fromRGB(7, 4, 12)
local PANEL = Color3.fromRGB(13, 9, 19)
local BUTTON = Color3.fromRGB(24, 17, 32)
local WHITE = Color3.fromRGB(245, 240, 255)

-- Topes reales de movimiento (aumentados)
local MAX_SPEED = 300
local MAX_JUMP = 350

-- Tamaño compacto estilo Delta para el botón minimizado
local FLOATING_SIZE = 48

local viewport = (camera and camera.ViewportSize) or Vector2.new(1280, 720)

local MIN_WIDTH = 280
local MIN_HEIGHT = 250

local MAX_WIDTH = math.max(MIN_WIDTH, viewport.X - 32)
local MAX_HEIGHT = math.max(MIN_HEIGHT, viewport.Y - 70)

local windowWidth = math.clamp(math.min(680, MAX_WIDTH), MIN_WIDTH, MAX_WIDTH)
local windowHeight = math.clamp(math.min(410, MAX_HEIGHT), MIN_HEIGHT, MAX_HEIGHT)

local sidebarRatio = windowWidth < 480 and 0.40 or 0.29

--========================================================
-- UBICACION DE LA GUI
--========================================================

local guiParent

pcall(function()
	if typeof(gethui) == "function" then
		local hui = gethui()
		if hui then
			guiParent = hui
		end
	end
end)

if not guiParent then
	guiParent = player:WaitForChild("PlayerGui")
end

local old = guiParent:FindFirstChild("NovXzDark")
if old then
	old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "NovXzDark"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

--========================================================
-- FUNCIONES
--========================================================

local function round(obj, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = obj
	return corner
end

local function outline(obj, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or PURPLE
	stroke.Thickness = thickness or 1
	stroke.Transparency = 0.2
	stroke.Parent = obj
	return stroke
end

local function tween(obj, duration, properties, style, direction)
	if not obj or not obj.Parent then
		return nil
	end

	local info = TweenInfo.new(
		duration,
		style or Enum.EasingStyle.Quint,
		direction or Enum.EasingDirection.Out
	)

	local animation = TweenService:Create(obj, info, properties)
	animation:Play()

	return animation
end

local function makeLabel(parent, text, size, position, fontSize)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = size
	label.Position = position
	label.Text = text
	label.TextColor3 = WHITE
	label.TextSize = fontSize or 16
	label.Font = Enum.Font.Gotham
	label.Parent = parent

	return label
end

local function makeButton(parent, text, size, position)
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = BUTTON
	button.Text = text
	button.TextColor3 = WHITE
	button.TextSize = 16
	button.Font = Enum.Font.Gotham
	button.AutoButtonColor = false
	button.Parent = parent

	round(button, 10)

	return button
end

--========================================================
-- ARRASTRAR VENTANA
--========================================================

local function makeDraggable(object, handle, onTap)
	local dragging = false
	local moved = false
	local dragStart
	local startPosition
	local activeInput

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			moved = false
			activeInput = input
			dragStart = input.Position
			startPosition = object.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging or not activeInput then
			return
		end

		local validMouse =
			activeInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement

		local validTouch =
			activeInput.UserInputType == Enum.UserInputType.Touch
			and input == activeInput

		if validMouse or validTouch then
			local delta = input.Position - dragStart

			if delta.Magnitude > 6 then
				moved = true
			end

			object.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if not dragging then
			return
		end

		if input == activeInput
		or input.UserInputType == Enum.UserInputType.MouseButton1 then

			dragging = false

			if not moved and onTap then
				onTap()
			end

			activeInput = nil
		end
	end)
end

--========================================================
-- INTRO ESPACIAL MORADA (LIGERA)
--========================================================

local function cosmicIntro()
	local introActive = true

	local intro = Instance.new("Frame")
	intro.Name = "CosmicIntro"
	intro.Size = UDim2.fromScale(1, 1)
	intro.BackgroundColor3 = Color3.fromRGB(3, 1, 8)
	intro.BorderSizePixel = 0
	intro.ZIndex = 100
	intro.Parent = gui

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(3, 1, 9)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(29, 5, 48)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 1, 10))
	})
	gradient.Rotation = 45
	gradient.Parent = intro

	-- NEBULOSA

	local nebula = Instance.new("Frame")
	nebula.Size = UDim2.fromScale(0.75, 0.55)
	nebula.Position = UDim2.fromScale(0.12, 0.18)
	nebula.BackgroundColor3 = PURPLE
	nebula.BackgroundTransparency = 0.72
	nebula.BorderSizePixel = 0
	nebula.ZIndex = 101
	nebula.Parent = intro

	round(nebula, 200)

	local nebulaGradient = Instance.new("UIGradient")
	nebulaGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 0, 100)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(160, 25, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(75, 0, 130))
	})
	nebulaGradient.Parent = nebula

	tween(nebula, 5, {
		Position = UDim2.fromScale(0.18, 0.13),
		Size = UDim2.fromScale(0.65, 0.62)
	})

	-- PLANETA

	local planet = Instance.new("Frame")
	planet.Size = UDim2.fromOffset(95, 95)
	planet.Position = UDim2.new(0.5, -47, 0.27, 0)
	planet.BackgroundColor3 = Color3.fromRGB(100, 20, 175)
	planet.BorderSizePixel = 0
	planet.ZIndex = 102
	planet.Parent = intro

	round(planet, 100)
	outline(planet, LIGHT_PURPLE, 2)

	local planetGradient = Instance.new("UIGradient")
	planetGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 130, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 20, 190)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 2, 45))
	})
	planetGradient.Rotation = 45
	planetGradient.Parent = planet

	-- ORBITAS

	for i = 1, 2 do
		local orbit = Instance.new("Frame")

		orbit.Size = UDim2.fromOffset(190 + i * 35, 42 + i * 12)
		orbit.Position = UDim2.new(
			0.5, -(190 + i * 35) / 2,
			0.27, 25
		)

		orbit.BackgroundTransparency = 1
		orbit.ZIndex = 103
		orbit.Parent = intro

		round(orbit, 100)
		outline(orbit, LIGHT_PURPLE, 1)
	end

	-- ESTRELLAS (un solo hilo ligero)

	local stars = {}

	for i = 1, 45 do
		local star = Instance.new("Frame")
		local size = math.random(2, 4)

		star.Size = UDim2.fromOffset(size, size)
		star.Position = UDim2.fromScale(math.random(), math.random())
		star.BackgroundColor3 = Color3.fromRGB(235, 205, 255)
		star.BackgroundTransparency = math.random(2, 6) / 10
		star.BorderSizePixel = 0
		star.ZIndex = 104
		star.Parent = intro

		round(star, 10)
		table.insert(stars, star)
	end

	task.spawn(function()
		local dim = true
		while introActive and intro.Parent do
			local targetTransp = dim and 0.85 or 0.25
			for i = 1, #stars, 3 do
				local s = stars[i]
				if s and s.Parent then
					tween(s, 1.4, {BackgroundTransparency = targetTransp})
				end
			end
			dim = not dim
			task.wait(1.6)
		end
	end)

	-- ESTRELLAS FUGACES

	task.spawn(function()
		while introActive and intro.Parent do
			task.wait(math.random(16, 26) / 10)
			if not introActive or not intro.Parent then break end

			local meteor = Instance.new("Frame")
			meteor.Size = UDim2.fromOffset(65, 2)
			meteor.Position = UDim2.fromScale(
				math.random(10, 80) / 100,
				math.random(10, 65) / 100
			)
			meteor.Rotation = -35
			meteor.BackgroundColor3 = LIGHT_PURPLE
			meteor.BorderSizePixel = 0
			meteor.ZIndex = 105
			meteor.Parent = intro

			tween(meteor, 0.75, {
				Position = meteor.Position + UDim2.fromOffset(-120, 100),
				BackgroundTransparency = 1
			}, Enum.EasingStyle.Linear)

			task.delay(0.85, function()
				if meteor and meteor.Parent then
					meteor:Destroy()
				end
			end)
		end
	end)

	-- TITULO

	local title = makeLabel(
		intro,
		"NOVXZ DARK",
		UDim2.new(1, 0, 0, 55),
		UDim2.new(0, 0, 0.65, 0),
		34
	)

	title.Font = Enum.Font.GothamBold
	title.TextColor3 = LIGHT_PURPLE
	title.TextTransparency = 1
	title.ZIndex = 110

	local subtitle = makeLabel(
		intro,
		"PURPLE COSMIC EDITION",
		UDim2.new(1, 0, 0, 30),
		UDim2.new(0, 0, 0.73, 0),
		13
	)

	subtitle.TextColor3 = Color3.fromRGB(205, 170, 255)
	subtitle.TextTransparency = 1
	subtitle.ZIndex = 110

	task.wait(0.5)
	if not introActive or not intro.Parent then return end

	tween(title, 1.2, {TextTransparency = 0})
	task.wait(0.4)
	if not introActive or not intro.Parent then return end

	tween(subtitle, 1.2, {TextTransparency = 0})
	task.wait(3.2)
	if not introActive or not intro.Parent then return end

	introActive = false

	tween(title, 1.0, {TextTransparency = 1})
	tween(subtitle, 1.0, {TextTransparency = 1})
	tween(planet, 1.1, {BackgroundTransparency = 1})
	tween(nebula, 1.2, {BackgroundTransparency = 1})

	for _, star in ipairs(stars) do
		if star and star.Parent then
			tween(star, 1.0, {BackgroundTransparency = 1})
		end
	end

	for _, child in ipairs(intro:GetDescendants()) do
		if child:IsA("UIStroke") then
			tween(child, 1.0, {Transparency = 1})
		end
	end

	task.wait(1.2)
	if intro and intro.Parent then
		intro:Destroy()
	end
end

--========================================================
-- AIMBOT INSTANTANEO NO BLOQUEANTE + VENTANA COMPACTA TSB
--========================================================

local aimbotTargetPlayer = nil
local aimbotLoopConnection = nil

local function getTargetAimPosition(targetPlr)
	if not targetPlr or targetPlr.Parent ~= Players then
		return nil
	end

	local char = targetPlr.Character
	if not char or not char.Parent then
		return nil
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return nil
	end

	local root = char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position + Vector3.new(0, 1.35, 0)
	end

	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.Position
	end

	return nil
end

local function startAimbotLock()
	if aimbotLoopConnection then
		aimbotLoopConnection:Disconnect()
		aimbotLoopConnection = nil
	end

	-- RenderStepped sincroniza con cada frame antes de renderizar:
	-- seguimiento instantaneo sin pausas ni bloqueos del hilo principal.
	aimbotLoopConnection = RunService.RenderStepped:Connect(function()
		if not gui or not gui.Parent then
			if aimbotLoopConnection then
				aimbotLoopConnection:Disconnect()
				aimbotLoopConnection = nil
			end
			return
		end

		local targetPlr = aimbotTargetPlayer
		if not targetPlr then
			return
		end

		local targetPos = getTargetAimPosition(targetPlr)
		if not targetPos then
			return
		end

		local activeCam = workspace.CurrentCamera
		if not activeCam then
			return
		end

		local camPos = activeCam.CFrame.Position
		local delta = targetPos - camPos
		local distSq = delta.X * delta.X + delta.Y * delta.Y + delta.Z * delta.Z

		-- Evita divisiones por cero si la camara esta pegada al punto exacto
		if distSq > 0.0625 then -- > 0.25 studs de distancia
			activeCam.CFrame = CFrame.lookAt(camPos, targetPos)
		end
	end)
end

startAimbotLock()

local function createAimbotPopup()
	local existing = gui:FindFirstChild("AimbotTSBWindow")
	if existing then
		existing:Destroy()
	end

	local popupWidth = math.min(270, math.max(220, viewport.X - 36))
	local popupHeight = 236

	local win = Instance.new("Frame")
	win.Name = "AimbotTSBWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.new(0.72, 0, 0.5, 0)
	win.Size = UDim2.fromOffset(popupWidth, popupHeight)
	win.BackgroundColor3 = Color3.fromRGB(9, 5, 16)
	win.BorderSizePixel = 0
	win.ZIndex = 70
	win.Parent = gui

	round(win, 16)
	outline(win, PURPLE, 2)

	-- Encabezado compactado estilo referencia
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = Color3.fromRGB(22, 10, 38)
	header.BorderSizePixel = 0
	header.ZIndex = 71
	header.Parent = win

	round(header, 16)

	local headerGrad = Instance.new("UIGradient")
	headerGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 12, 48)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(55, 16, 92)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 8, 35))
	})
	headerGrad.Rotation = 25
	headerGrad.Parent = header

	-- Ícono de mira a la izquierda
	local crossIcon = makeLabel(
		header,
		"⌖",
		UDim2.fromOffset(30, 30),
		UDim2.fromOffset(10, 9),
		22
	)
	crossIcon.TextColor3 = LIGHT_PURPLE
	crossIcon.Font = Enum.Font.GothamBold
	crossIcon.ZIndex = 72

	local titleLbl = makeLabel(
		header,
		"Aimbot",
		UDim2.new(1, -105, 0, 20),
		UDim2.fromOffset(44, 6),
		15
	)
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextColor3 = WHITE
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 72

	local subLbl = makeLabel(
		header,
		"NovXz Dark",
		UDim2.new(1, -105, 0, 16),
		UDim2.fromOffset(44, 25),
		11
	)
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextColor3 = LIGHT_PURPLE
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 72

	local minBtn = makeButton(
		header,
		"—",
		UDim2.fromOffset(26, 26),
		UDim2.new(1, -60, 0, 11)
	)
	minBtn.BackgroundTransparency = 1
	minBtn.TextSize = 16
	minBtn.ZIndex = 72

	local closeBtn = makeButton(
		header,
		"×",
		UDim2.fromOffset(26, 26),
		UDim2.new(1, -32, 0, 11)
	)
	closeBtn.BackgroundTransparency = 1
	closeBtn.TextSize = 20
	closeBtn.ZIndex = 72

	local sep1 = Instance.new("Frame")
	sep1.Size = UDim2.new(1, 0, 0, 1)
	sep1.Position = UDim2.fromOffset(0, 48)
	sep1.BackgroundColor3 = Color3.fromRGB(70, 28, 110)
	sep1.BorderSizePixel = 0
	sep1.ZIndex = 72
	sep1.Parent = win

	-- Cuerpo de contenido
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, -16, 1, -76)
	body.Position = UDim2.fromOffset(8, 54)
	body.BackgroundTransparency = 1
	body.ZIndex = 71
	body.Parent = win

	-- Tarjeta Seleccionar Jugador
	local selectCard = Instance.new("Frame")
	selectCard.Size = UDim2.new(1, 0, 0, 92)
	selectCard.Position = UDim2.fromOffset(0, 0)
	selectCard.BackgroundColor3 = Color3.fromRGB(16, 9, 27)
	selectCard.BorderSizePixel = 0
	selectCard.ZIndex = 72
	selectCard.Parent = body

	round(selectCard, 12)
	outline(selectCard, Color3.fromRGB(68, 28, 105), 1)

	local userIcon = makeLabel(
		selectCard,
		"👤",
		UDim2.fromOffset(24, 24),
		UDim2.fromOffset(8, 8),
		16
	)
	userIcon.TextColor3 = PURPLE
	userIcon.ZIndex = 73

	local selTitle = makeLabel(
		selectCard,
		"Seleccionar Jugador",
		UDim2.new(1, -40, 0, 18),
		UDim2.fromOffset(36, 7),
		13
	)
	selTitle.Font = Enum.Font.GothamBold
	selTitle.TextColor3 = WHITE
	selTitle.TextXAlignment = Enum.TextXAlignment.Left
	selTitle.ZIndex = 73

	local selDesc = makeLabel(
		selectCard,
		"Toca la barra para elegir un jugador",
		UDim2.new(1, -40, 0, 15),
		UDim2.fromOffset(36, 24),
		10
	)
	selDesc.TextColor3 = Color3.fromRGB(165, 145, 195)
	selDesc.TextXAlignment = Enum.TextXAlignment.Left
	selDesc.ZIndex = 73

	local dropdownBtn = Instance.new("TextButton")
	dropdownBtn.Size = UDim2.new(1, -16, 0, 34)
	dropdownBtn.Position = UDim2.fromOffset(8, 48)
	dropdownBtn.BackgroundColor3 = Color3.fromRGB(12, 6, 20)
	dropdownBtn.Text = ""
	dropdownBtn.AutoButtonColor = false
	dropdownBtn.ZIndex = 74
	dropdownBtn.Parent = selectCard

	round(dropdownBtn, 10)
	outline(dropdownBtn, PURPLE, 1.5)

	local currentTargetText = makeLabel(
		dropdownBtn,
		aimbotTargetPlayer and aimbotTargetPlayer.Name or "Ninguno",
		UDim2.new(1, -36, 1, 0),
		UDim2.fromOffset(10, 0),
		12
	)
	currentTargetText.Font = Enum.Font.GothamMedium
	currentTargetText.TextColor3 = aimbotTargetPlayer and LIGHT_PURPLE or Color3.fromRGB(210, 195, 235)
	currentTargetText.TextXAlignment = Enum.TextXAlignment.Left
	currentTargetText.TextTruncate = Enum.TextTruncate.AtEnd
	currentTargetText.ZIndex = 75

	local arrowLbl = makeLabel(
		dropdownBtn,
		"⌄",
		UDim2.new(0, 22, 1, 0),
		UDim2.new(1, -24, 0, -2),
		16
	)
	arrowLbl.Font = Enum.Font.GothamBold
	arrowLbl.TextColor3 = PURPLE
	arrowLbl.ZIndex = 75

	-- Tarjeta Actualizar Lista
	local refreshCard = Instance.new("TextButton")
	refreshCard.Size = UDim2.new(1, 0, 0, 52)
	refreshCard.Position = UDim2.fromOffset(0, 99)
	refreshCard.BackgroundColor3 = Color3.fromRGB(16, 9, 27)
	refreshCard.Text = ""
	refreshCard.AutoButtonColor = false
	refreshCard.ZIndex = 72
	refreshCard.Parent = body

	round(refreshCard, 12)
	outline(refreshCard, Color3.fromRGB(68, 28, 105), 1)

	local refreshIcon = makeLabel(
		refreshCard,
		"↻",
		UDim2.fromOffset(26, 26),
		UDim2.fromOffset(8, 13),
		18
	)
	refreshIcon.Font = Enum.Font.GothamBold
	refreshIcon.TextColor3 = PURPLE
	refreshIcon.ZIndex = 73

	local refreshTitle = makeLabel(
		refreshCard,
		"Actualizar Lista",
		UDim2.new(1, -42, 0, 18),
		UDim2.fromOffset(38, 8),
		13
	)
	refreshTitle.Font = Enum.Font.GothamBold
	refreshTitle.TextColor3 = WHITE
	refreshTitle.TextXAlignment = Enum.TextXAlignment.Left
	refreshTitle.ZIndex = 73

	local refreshDesc = makeLabel(
		refreshCard,
		"Recarga la lista de jugadores",
		UDim2.new(1, -42, 0, 15),
		UDim2.fromOffset(38, 27),
		10
	)
	refreshDesc.TextColor3 = Color3.fromRGB(165, 145, 195)
	refreshDesc.TextXAlignment = Enum.TextXAlignment.Left
	refreshDesc.ZIndex = 73

	-- Lista desplegable de jugadores
	local listFrame = Instance.new("ScrollingFrame")
	listFrame.Name = "PlayerDropdownList"
	listFrame.Size = UDim2.new(1, -16, 0, 96)
	listFrame.Position = UDim2.fromOffset(8, 138)
	listFrame.BackgroundColor3 = Color3.fromRGB(15, 8, 25)
	listFrame.BorderSizePixel = 0
	listFrame.ScrollBarThickness = 2
	listFrame.ScrollBarImageColor3 = PURPLE
	listFrame.Visible = false
	listFrame.ZIndex = 85
	listFrame.Parent = win

	round(listFrame, 10)
	outline(listFrame, LIGHT_PURPLE, 1.5)

	local function setTarget(plr)
		aimbotTargetPlayer = plr
		if plr then
			currentTargetText.Text = plr.Name
			currentTargetText.TextColor3 = LIGHT_PURPLE
		else
			currentTargetText.Text = "Ninguno"
			currentTargetText.TextColor3 = Color3.fromRGB(210, 195, 235)
		end
	end

	local function rebuildPlayerList()
		for _, child in ipairs(listFrame:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end

		local entries = {nil}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				table.insert(entries, plr)
			end
		end

		if aimbotTargetPlayer and not aimbotTargetPlayer.Parent then
			setTarget(nil)
		end

		local rowHeight = 28
		local pad = 4
		for idx, entry in ipairs(entries) do
			local labelText = entry and entry.Name or "Ninguno"
			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, -8, 0, rowHeight)
			itemBtn.Position = UDim2.fromOffset(4, pad + (idx - 1) * (rowHeight + pad))
			itemBtn.BackgroundColor3 = (aimbotTargetPlayer == entry) and Color3.fromRGB(58, 22, 95) or Color3.fromRGB(25, 14, 42)
			itemBtn.Text = labelText
			itemBtn.TextColor3 = (aimbotTargetPlayer == entry) and LIGHT_PURPLE or WHITE
			itemBtn.TextSize = 11
			itemBtn.Font = Enum.Font.GothamMedium
			itemBtn.AutoButtonColor = false
			itemBtn.ZIndex = 86
			itemBtn.Parent = listFrame

			round(itemBtn, 7)

			itemBtn.MouseButton1Click:Connect(function()
				setTarget(entry)
				listFrame.Visible = false
			end)
		end

		listFrame.CanvasSize = UDim2.new(0, 0, 0, pad + #entries * (rowHeight + pad))
	end

	rebuildPlayerList()

	dropdownBtn.MouseButton1Click:Connect(function()
		if not listFrame.Visible then
			rebuildPlayerList()
		end
		listFrame.Visible = not listFrame.Visible
	end)

	refreshCard.MouseButton1Click:Connect(function()
		rebuildPlayerList()
		tween(refreshCard, 0.12, {BackgroundColor3 = Color3.fromRGB(36, 18, 58)})
		task.delay(0.15, function()
			if refreshCard and refreshCard.Parent then
				tween(refreshCard, 0.18, {BackgroundColor3 = Color3.fromRGB(16, 9, 27)})
			end
		end)
	end)

	-- Pie inferior compacto estilo referencia
	local sep2 = Instance.new("Frame")
	sep2.Size = UDim2.new(1, 0, 0, 1)
	sep2.Position = UDim2.new(0, 0, 1, -24)
	sep2.BackgroundColor3 = Color3.fromRGB(65, 25, 102)
	sep2.BorderSizePixel = 0
	sep2.ZIndex = 72
	sep2.Parent = win

	local footerLbl = makeLabel(
		win,
		"★  Delta | NovXz Dark",
		UDim2.new(1, -16, 0, 22),
		UDim2.new(0, 10, 1, -23),
		10
	)
	footerLbl.Font = Enum.Font.GothamMedium
	footerLbl.TextColor3 = LIGHT_PURPLE
	footerLbl.TextXAlignment = Enum.TextXAlignment.Left
	footerLbl.ZIndex = 72

	local isCollapsed = false
	minBtn.MouseButton1Click:Connect(function()
		isCollapsed = not isCollapsed
		listFrame.Visible = false
		if isCollapsed then
			body.Visible = false
			sep2.Visible = false
			footerLbl.Visible = false
			tween(win, 0.2, {Size = UDim2.fromOffset(popupWidth, 48)})
		else
			tween(win, 0.2, {Size = UDim2.fromOffset(popupWidth, popupHeight)})
			task.delay(0.18, function()
				if win and win.Parent and not isCollapsed then
					body.Visible = true
					sep2.Visible = true
					footerLbl.Visible = true
				end
			end)
		end
	end)

	closeBtn.MouseButton1Click:Connect(function()
		aimbotTargetPlayer = nil
		win:Destroy()
	end)

	makeDraggable(win, header)
end

--========================================================
-- MENU PRINCIPAL
--========================================================

local function createMain()

	local main = Instance.new("Frame")
	main.Name = "MainWindow"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromOffset(windowWidth, windowHeight)
	main.BackgroundColor3 = DARK
	main.BackgroundTransparency = 1
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui

	round(main, 17)

	local mainStroke = outline(main, PURPLE, 1.5)
	mainStroke.Transparency = 1

	-- BARRA SUPERIOR

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 52)
	top.BackgroundColor3 = PANEL
	top.BorderSizePixel = 0
	top.Parent = main

	round(top, 16)

	-- TITULO

	local title = makeLabel(
		top,
		"NovXz Dark",
		UDim2.new(0, 155, 1, 0),
		UDim2.fromOffset(15, 0),
		19
	)

	title.Font = Enum.Font.GothamBold
	title.TextColor3 = PURPLE
	title.TextXAlignment = Enum.TextXAlignment.Left

	-- INFORMACION DEL JUEGO

	if windowWidth >= 570 then

		local status = makeLabel(
			top,
			"Se esta ejecutando en",
			UDim2.new(0, 185, 1, 0),
			UDim2.new(0, 175, 0, 0),
			14
		)

		status.TextXAlignment = Enum.TextXAlignment.Left

		local name = "Roblox"

		pcall(function()
			local info = MarketplaceService:GetProductInfo(game.PlaceId)
			if info and info.Name then
				name = info.Name
			end
		end)

		local gameName = makeLabel(
			top,
			name,
			UDim2.new(0, 110, 1, 0),
			UDim2.new(0, 365, 0, 0),
			15
		)

		gameName.TextColor3 = PURPLE
		gameName.TextXAlignment = Enum.TextXAlignment.Left
		gameName.TextTruncate = Enum.TextTruncate.AtEnd
	end

	-- MINIMIZAR

	local minimize = makeButton(
		top,
		"—",
		UDim2.fromOffset(35, 38),
		UDim2.new(1, -85, 0, 7)
	)

	minimize.TextSize = 22
	minimize.BackgroundTransparency = 1

	-- CERRAR

	local close = makeButton(
		top,
		"×",
		UDim2.fromOffset(35, 38),
		UDim2.new(1, -43, 0, 7)
	)

	close.TextSize = 27
	close.BackgroundTransparency = 1

	-- LINEA

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.fromOffset(0, 52)
	line.BackgroundColor3 = Color3.fromRGB(75, 35, 105)
	line.BackgroundTransparency = 0.35
	line.BorderSizePixel = 0
	line.Parent = main

	-- PANEL LATERAL

	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "SidebarTabs"
	sidebar.Size = UDim2.new(sidebarRatio, 0, 1, -53)
	sidebar.Position = UDim2.fromOffset(0, 53)
	sidebar.BackgroundColor3 = Color3.fromRGB(9, 6, 14)
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 2
	sidebar.ScrollBarImageColor3 = PURPLE
	sidebar.CanvasSize = UDim2.new(0, 0, 0, 320)
	sidebar.Parent = main

	-- CONTENIDO PRINCIPAL (CADA CATEGORIA TIENE SU PROPIA PAGINA)

	local content = Instance.new("Frame")
	content.Name = "PageContent"
	content.Size = UDim2.new(1 - sidebarRatio, 0, 1, -53)
	content.Position = UDim2.new(sidebarRatio, 0, 0, 53)
	content.BackgroundColor3 = DARK
	content.BorderSizePixel = 0
	content.ClipsDescendants = true
	content.Parent = main

	local pages = {}

	local function createPage(pageName, canvasHeight)
		local page = Instance.new("ScrollingFrame")
		page.Name = "Page_" .. pageName
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.ScrollBarImageColor3 = PURPLE
		page.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 315)
		page.Visible = false
		page.Parent = content

		pages[pageName] = page
		return page
	end

	local inicioPage = createPage("Inicio", 315)
	local scriptsPage = createPage("Scripts", 260)
	local juegosPage = createPage("Juegos", 340)
	local proteccionPage = createPage("Protección", 260)
	local ajustesPage = createPage("Ajustes", 260)

	local function showPage(pageName)
		for name, page in pairs(pages) do
			page.Visible = (name == pageName)
		end
	end

	--====================================================
	-- VALORES ORIGINALES Y PERSISTENCIA DE MOVIMIENTO
	--====================================================

	local originalSpeed = 16
	local originalJump = 50

	local selectedSpeed = 16
	local selectedJump = 50

	local isApplyingMovement = false
	local humanoidConnections = {}

	local function getHumanoid()
		local character = player.Character

		if not character then
			return nil
		end

		return character:FindFirstChildOfClass("Humanoid")
	end

	local function applySpeed(value)
		local humanoid = getHumanoid()
		if humanoid and humanoid.WalkSpeed ~= value then
			isApplyingMovement = true
			humanoid.WalkSpeed = value
			isApplyingMovement = false
		end
	end

	local function applyJump(value)
		local humanoid = getHumanoid()
		if humanoid then
			isApplyingMovement = true
			if humanoid.UseJumpPower then
				if humanoid.JumpPower ~= value then
					humanoid.JumpPower = value
				end
			else
				if humanoid.JumpHeight ~= value then
					humanoid.JumpHeight = value
				end
			end
			isApplyingMovement = false
		end
	end

	local function bindHumanoidLock(humanoid)
		for _, conn in ipairs(humanoidConnections) do
			if conn and conn.Connected then
				conn:Disconnect()
			end
		end
		table.clear(humanoidConnections)

		if not humanoid then
			return
		end

		table.insert(humanoidConnections, humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if not isApplyingMovement and humanoid.WalkSpeed ~= selectedSpeed then
				applySpeed(selectedSpeed)
			end
		end))

		table.insert(humanoidConnections, humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
			if not isApplyingMovement and humanoid.UseJumpPower and humanoid.JumpPower ~= selectedJump then
				applyJump(selectedJump)
			end
		end))

		table.insert(humanoidConnections, humanoid:GetPropertyChangedSignal("JumpHeight"):Connect(function()
			if not isApplyingMovement and not humanoid.UseJumpPower and humanoid.JumpHeight ~= selectedJump then
				applyJump(selectedJump)
			end
		end))

		table.insert(humanoidConnections, humanoid.StateChanged:Connect(function()
			if not isApplyingMovement then
				task.defer(function()
					if humanoid and humanoid.Parent and gui and gui.Parent then
						applySpeed(selectedSpeed)
						applyJump(selectedJump)
					end
				end)
			end
		end))

		applySpeed(selectedSpeed)
		applyJump(selectedJump)
	end

	local function captureOriginalValues(humanoid)
		if not humanoid then
			return
		end

		originalSpeed = humanoid.WalkSpeed

		if humanoid.UseJumpPower then
			originalJump = humanoid.JumpPower
		else
			originalJump = humanoid.JumpHeight
		end

		selectedSpeed = originalSpeed
		selectedJump = originalJump
	end

	local initialHumanoid = getHumanoid()

	if initialHumanoid then
		captureOriginalValues(initialHumanoid)
		bindHumanoidLock(initialHumanoid)
	end

	--====================================================
	-- SECCION INICIO (MOVIMIENTO)
	--====================================================

	local settingsTitle = makeLabel(
		inicioPage,
		"MOVIMIENTO",
		UDim2.new(1, -20, 0, 28),
		UDim2.fromOffset(10, 7),
		windowWidth < 480 and 13 or 16
	)

	settingsTitle.Font = Enum.Font.GothamBold
	settingsTitle.TextColor3 = LIGHT_PURPLE
	settingsTitle.TextXAlignment = Enum.TextXAlignment.Left

	local function createSlider(parent, titleText, minValue, maxValue, initialValue, yPosition, callback)

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -20, 0, 130)
		card.Position = UDim2.fromOffset(10, yPosition)
		card.BackgroundColor3 = PANEL
		card.BorderSizePixel = 0
		card.Parent = parent

		round(card, 12)
		outline(card, Color3.fromRGB(65, 35, 95), 1)

		local titleLabel = makeLabel(
			card,
			titleText,
			UDim2.new(1, -65, 0, 25),
			UDim2.fromOffset(10, 7),
			windowWidth < 480 and 11 or 15
		)

		titleLabel.Font = Enum.Font.GothamMedium
		titleLabel.TextXAlignment = Enum.TextXAlignment.Left
		titleLabel.TextColor3 = WHITE

		local numberLabel = makeLabel(
			card,
			tostring(math.floor(initialValue + 0.5)),
			UDim2.new(0, 48, 0, 25),
			UDim2.new(1, -55, 0, 7),
			windowWidth < 480 and 12 or 15
		)

		numberLabel.Font = Enum.Font.GothamBold
		numberLabel.TextColor3 = LIGHT_PURPLE
		numberLabel.TextXAlignment = Enum.TextXAlignment.Right

		local sliderBack = Instance.new("Frame")
		sliderBack.Size = UDim2.new(1, -28, 0, 12)
		sliderBack.Position = UDim2.fromOffset(14, 48)
		sliderBack.BackgroundColor3 = Color3.fromRGB(31, 24, 43)
		sliderBack.BorderSizePixel = 0
		sliderBack.Parent = card

		round(sliderBack, 20)

		local sliderFill = Instance.new("Frame")
		sliderFill.Size = UDim2.new(0, 0, 1, 0)
		sliderFill.BackgroundColor3 = PURPLE
		sliderFill.BorderSizePixel = 0
		sliderFill.Parent = sliderBack

		round(sliderFill, 20)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(19, 19)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.BackgroundColor3 = WHITE
		knob.BorderSizePixel = 0
		knob.Parent = sliderBack

		round(knob, 20)
		outline(knob, LIGHT_PURPLE, 1)

		local currentValue = math.clamp(initialValue, minValue, maxValue)
		local activeInput = nil

		local function updateVisual(value)
			currentValue = math.clamp(
				math.floor(value + 0.5),
				minValue,
				maxValue
			)

			local alpha = (currentValue - minValue) / (maxValue - minValue)

			sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
			knob.Position = UDim2.new(alpha, 0, 0.5, 0)

			numberLabel.Text = tostring(currentValue)

			callback(currentValue)
		end

		local function updateFromPosition(positionX)
			local width = sliderBack.AbsoluteSize.X

			if width <= 0 then
				return
			end

			local relative = math.clamp(
				(positionX - sliderBack.AbsolutePosition.X) / width,
				0,
				1
			)

			local value = minValue + relative * (maxValue - minValue)

			updateVisual(value)
		end

		sliderBack.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

				activeInput = input
				updateFromPosition(input.Position.X)
			end
		end)

		UIS.InputChanged:Connect(function(input)
			if not activeInput then
				return
			end

			local validMouse =
				activeInput.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement

			local validTouch =
				activeInput.UserInputType == Enum.UserInputType.Touch
				and input == activeInput

			if validMouse or validTouch then
				updateFromPosition(input.Position.X)
			end
		end)

		UIS.InputEnded:Connect(function(input)
			if not activeInput then
				return
			end

			if input == activeInput
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
				activeInput = nil
			end
		end)

		local restoreButton = makeButton(
			card,
			"Restaurar valor original",
			UDim2.new(1, -20, 0, 35),
			UDim2.fromOffset(10, 82)
		)

		restoreButton.BackgroundColor3 = Color3.fromRGB(55, 35, 91)
		restoreButton.TextSize = windowWidth < 480 and 11 or 14

		restoreButton.MouseButton1Click:Connect(function()
			updateVisual(initialValue)

			tween(restoreButton, 0.15, {
				BackgroundColor3 = Color3.fromRGB(85, 55, 130)
			})

			task.delay(0.2, function()
				if restoreButton.Parent then
					tween(restoreButton, 0.2, {
						BackgroundColor3 = Color3.fromRGB(55, 35, 91)
					})
				end
			end)
		end)

		updateVisual(currentValue)

		return {
			SetValue = updateVisual,
			GetValue = function()
				return currentValue
			end,
			SetOriginal = function(value)
				initialValue = value
				updateVisual(value)
			end,
			Button = restoreButton
		}
	end

	local speedSlider
	speedSlider = createSlider(
		inicioPage,
		"Velocidad al correr",
		0,
		MAX_SPEED,
		selectedSpeed,
		43,
		function(value)
			selectedSpeed = value
			applySpeed(value)
		end
	)

	speedSlider.Button.Text = "Restaurar velocidad original"

	speedSlider.Button.MouseButton1Click:Connect(function()
		selectedSpeed = originalSpeed
		speedSlider.SetValue(originalSpeed)
		applySpeed(originalSpeed)
	end)

	local jumpSlider
	jumpSlider = createSlider(
		inicioPage,
		"Potencia del salto",
		0,
		MAX_JUMP,
		selectedJump,
		183,
		function(value)
			selectedJump = value
			applyJump(value)
		end
	)

	jumpSlider.Button.Text = "Restaurar salto original"

	jumpSlider.Button.MouseButton1Click:Connect(function()
		selectedJump = originalJump
		jumpSlider.SetValue(originalJump)
		applyJump(originalJump)
	end)

	--====================================================
	-- SECCION SCRIPTS (SEPARADA DE INICIO)
	--====================================================

	local scriptsTitle = makeLabel(
		scriptsPage,
		"SCRIPTS",
		UDim2.new(1, -20, 0, 28),
		UDim2.fromOffset(10, 7),
		windowWidth < 480 and 13 or 16
	)
	scriptsTitle.Font = Enum.Font.GothamBold
	scriptsTitle.TextColor3 = LIGHT_PURPLE
	scriptsTitle.TextXAlignment = Enum.TextXAlignment.Left

	local scriptsInfo = makeLabel(
		scriptsPage,
		"Sección independiente para scripts. Aquí no se mezclan las opciones de Inicio.",
		UDim2.new(1, -20, 0, 42),
		UDim2.fromOffset(10, 42),
		windowWidth < 480 and 11 or 13
	)
	scriptsInfo.TextColor3 = Color3.fromRGB(190, 175, 215)
	scriptsInfo.TextXAlignment = Enum.TextXAlignment.Left
	scriptsInfo.TextWrapped = true

	--====================================================
	-- SECCION JUEGOS (DEBAJO DE SCRIPTS, SEPARADA)
	--====================================================

	local juegosTitle = makeLabel(
		juegosPage,
		"JUEGOS",
		UDim2.new(1, -20, 0, 28),
		UDim2.fromOffset(10, 7),
		windowWidth < 480 and 13 or 16
	)
	juegosTitle.Font = Enum.Font.GothamBold
	juegosTitle.TextColor3 = LIGHT_PURPLE
	juegosTitle.TextXAlignment = Enum.TextXAlignment.Left

	-- Botón alargado estilo lista llamado "AIMBOT TSB"
	local aimbotOptionBtn = makeButton(
		juegosPage,
		"AIMBOT TSB",
		UDim2.new(1, -20, 0, 42),
		UDim2.fromOffset(10, 42)
	)
	aimbotOptionBtn.BackgroundColor3 = Color3.fromRGB(48, 36, 78)
	aimbotOptionBtn.Font = Enum.Font.GothamMedium
	aimbotOptionBtn.TextSize = windowWidth < 480 and 12 or 14
	outline(aimbotOptionBtn, Color3.fromRGB(115, 55, 195), 1)

	aimbotOptionBtn.MouseButton1Click:Connect(function()
		createAimbotPopup()
	end)

	--====================================================
	-- SECCION PROTECCION (SEPARADA)
	--====================================================

	local protTitle = makeLabel(
		proteccionPage,
		"PROTECCIÓN",
		UDim2.new(1, -20, 0, 28),
		UDim2.fromOffset(10, 7),
		windowWidth < 480 and 13 or 16
	)
	protTitle.Font = Enum.Font.GothamBold
	protTitle.TextColor3 = LIGHT_PURPLE
	protTitle.TextXAlignment = Enum.TextXAlignment.Left

	local protInfo = makeLabel(
		proteccionPage,
		"Sección independiente de protección.",
		UDim2.new(1, -20, 0, 32),
		UDim2.fromOffset(10, 42),
		windowWidth < 480 and 11 or 13
	)
	protInfo.TextColor3 = Color3.fromRGB(190, 175, 215)
	protInfo.TextXAlignment = Enum.TextXAlignment.Left
	protInfo.TextWrapped = true

	--====================================================
	-- SECCION AJUSTES (SEPARADA)
	--====================================================

	local adjTitle = makeLabel(
		ajustesPage,
		"AJUSTES",
		UDim2.new(1, -20, 0, 28),
		UDim2.fromOffset(10, 7),
		windowWidth < 480 and 13 or 16
	)
	adjTitle.Font = Enum.Font.GothamBold
	adjTitle.TextColor3 = LIGHT_PURPLE
	adjTitle.TextXAlignment = Enum.TextXAlignment.Left

	local adjInfo = makeLabel(
		ajustesPage,
		"Sección independiente de ajustes del menú.",
		UDim2.new(1, -20, 0, 32),
		UDim2.fromOffset(10, 42),
		windowWidth < 480 and 11 or 13
	)
	adjInfo.TextColor3 = Color3.fromRGB(190, 175, 215)
	adjInfo.TextXAlignment = Enum.TextXAlignment.Left
	adjInfo.TextWrapped = true

	--====================================================
	-- ACTUALIZAR PERSONAJE AL REAPARECER
	--====================================================

	player.CharacterAdded:Connect(function(character)

		local humanoid = character:WaitForChild("Humanoid", 10)

		if not humanoid then
			return
		end

		captureOriginalValues(humanoid)
		bindHumanoidLock(humanoid)

		if speedSlider then
			speedSlider.SetOriginal(originalSpeed)
		end

		if jumpSlider then
			jumpSlider.SetOriginal(originalJump)
		end
	end)

	--====================================================
	-- OPCIONES E ICONOS (JUEGOS DEBAJO DE SCRIPTS)
	--====================================================

	local tabs = {
		{name = "Inicio", symbol = "⌂"},
		{name = "Scripts", symbol = "▤"},
		{name = "Juegos", symbol = "◈"},
		{name = "Protección", symbol = "♢"},
		{name = "Ajustes", symbol = "⚙"}
	}

	local tabButtons = {}
	local selected

	local function selectTab(name, selectedButton)

		if selected then
			tween(selected, 0.2, {
				BackgroundColor3 = BUTTON
			})

			local oldIndicator = selected:FindFirstChild("Indicator")

			if oldIndicator then
				tween(oldIndicator, 0.2, {
					BackgroundTransparency = 1
				})
			end
		end

		selected = selectedButton

		tween(selectedButton, 0.2, {
			BackgroundColor3 = Color3.fromRGB(35, 19, 49)
		})

		local indicator = selectedButton:FindFirstChild("Indicator")

		if indicator then
			tween(indicator, 0.2, {
				BackgroundTransparency = 0
			})
		end

		showPage(name)
	end

	for i, tab in ipairs(tabs) do

		local y = 10 + ((i - 1) * 52)

		local tabButton = makeButton(
			sidebar,
			"",
			UDim2.new(1, -16, 0, 44),
			UDim2.fromOffset(8, y)
		)

		tabButton.Text = ""

		local indicator = Instance.new("Frame")
		indicator.Name = "Indicator"
		indicator.Size = UDim2.new(0, 4, 1, -8)
		indicator.Position = UDim2.fromOffset(0, 4)
		indicator.BackgroundColor3 = PURPLE
		indicator.BackgroundTransparency = 1
		indicator.BorderSizePixel = 0
		indicator.Parent = tabButton

		round(indicator, 10)

		local icon = makeLabel(
			tabButton,
			tab.symbol,
			UDim2.new(0, 34, 1, 0),
			UDim2.fromOffset(3, 0),
			21
		)

		icon.Font = Enum.Font.GothamMedium

		local tabText = makeLabel(
			tabButton,
			tab.name,
			UDim2.new(1, -40, 1, 0),
			UDim2.fromOffset(38, 0),
			windowWidth < 480 and 11 or 14
		)

		tabText.TextXAlignment = Enum.TextXAlignment.Left
		tabText.TextTruncate = Enum.TextTruncate.AtEnd

		tabButton.MouseButton1Click:Connect(function()
			selectTab(tab.name, tabButton)
		end)

		table.insert(tabButtons, tabButton)
	end

	selectTab("Inicio", tabButtons[1])

	--====================================================
	-- LOGO MINIMIZADO (TAMAÑO COMPACTO TIPO DELTA)
	--====================================================

	local floating = Instance.new("Frame")
	floating.Name = "NovXzFloating"
	floating.Size = UDim2.fromOffset(FLOATING_SIZE, FLOATING_SIZE)
	floating.Position = UDim2.new(0, 20, 0.5, -FLOATING_SIZE / 2)
	floating.BackgroundColor3 = Color3.fromRGB(2, 1, 5)
	floating.BorderSizePixel = 0
	floating.Visible = false
	floating.ZIndex = 50
	floating.Parent = gui

	round(floating, 13)

	local floatingStroke = outline(floating, PURPLE, 2)
	floatingStroke.Transparency = 0

	local glow = Instance.new("UIStroke")
	glow.Color = PURPLE
	glow.Thickness = 3
	glow.Transparency = 0.55
	glow.Parent = floating

	local logoTitle = makeLabel(
		floating,
		"NOVXZ",
		UDim2.new(1, -2, 0, 16),
		UDim2.fromOffset(1, 8),
		10
	)

	logoTitle.Font = Enum.Font.GothamBlack
	logoTitle.TextColor3 = WHITE
	logoTitle.ZIndex = 52

	local logoSubtitle = makeLabel(
		floating,
		"DARK",
		UDim2.new(1, 0, 0, 12),
		UDim2.fromOffset(0, 24),
		8
	)

	logoSubtitle.Font = Enum.Font.GothamBold
	logoSubtitle.TextColor3 = PURPLE
	logoSubtitle.ZIndex = 52

	--====================================================
	-- ANIMACION DE ENTRADA
	--====================================================

	main.Size = UDim2.fromOffset(
		windowWidth * 0.9,
		windowHeight * 0.9
	)

	tween(main, 0.6, {
		Size = UDim2.fromOffset(windowWidth, windowHeight),
		BackgroundTransparency = 0
	})

	tween(mainStroke, 0.6, {
		Transparency = 0.15
	})

	--====================================================
	-- MINIMIZAR Y RESTAURAR
	--====================================================

	local minimized = false
	local busy = false

	local function minimizeWindow()

		if minimized or busy then
			return
		end

		busy = true
		minimized = true

		tween(main, 0.42, {
			Size = UDim2.fromOffset(45, 45),
			BackgroundTransparency = 1
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

		tween(mainStroke, 0.35, {
			Transparency = 1
		})

		task.wait(0.42)

		main.Visible = false
		floating.Visible = true
		floating.Size = UDim2.fromOffset(0, 0)

		tween(floating, 0.35, {
			Size = UDim2.fromOffset(FLOATING_SIZE, FLOATING_SIZE)
		}, Enum.EasingStyle.Back)

		busy = false
	end

	local function restoreWindow()

		if not minimized or busy then
			return
		end

		busy = true
		minimized = false

		floating.Visible = false

		main.Visible = true
		main.Size = UDim2.fromOffset(45, 45)
		main.BackgroundTransparency = 1

		mainStroke.Transparency = 1

		tween(main, 0.5, {
			Size = UDim2.fromOffset(windowWidth, windowHeight),
			BackgroundTransparency = 0
		})

		tween(mainStroke, 0.5, {
			Transparency = 0.15
		})

		task.wait(0.5)

		busy = false
	end

	minimize.MouseButton1Click:Connect(minimizeWindow)

	makeDraggable(floating, floating, restoreWindow)

	--====================================================
	-- ARRASTRAR VENTANA PRINCIPAL
	--====================================================

	makeDraggable(main, top)

	--====================================================
	-- CERRAR
	--====================================================

	close.MouseButton1Click:Connect(function()

		if busy then
			return
		end

		busy = true

		for _, conn in ipairs(humanoidConnections) do
			if conn and conn.Connected then
				conn:Disconnect()
			end
		end
		table.clear(humanoidConnections)

		if aimbotLoopConnection then
			aimbotLoopConnection:Disconnect()
			aimbotLoopConnection = nil
		end

		tween(main, 0.3, {
			Size = UDim2.fromOffset(
				windowWidth * 0.9,
				windowHeight * 0.9
			),
			BackgroundTransparency = 1
		})

		tween(mainStroke, 0.3, {
			Transparency = 1
		})

		task.wait(0.3)

		gui:Destroy()
	end)
end

--========================================================
-- INICIAR
--========================================================

task.spawn(function()

	local okIntro, errIntro = pcall(cosmicIntro)
	if not okIntro then
		warn("Error en cosmicIntro:", errIntro)
	end

	if gui and gui.Parent then
		local okMain, errMain = pcall(createMain)
		if not okMain then
			warn("Error en createMain:", errMain)
		end
	end

end)

--========================================================
-- END NOVXZ DARK
--========================================================
