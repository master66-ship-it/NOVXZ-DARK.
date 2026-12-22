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

		if distSq > 0.0625 then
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

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, -16, 1, -76)
	body.Position = UDim2.fromOffset(8, 54)
	body.BackgroundTransparency = 1
	body.ZIndex = 71
	body.Parent = win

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
		UDim2.fromOffset(10, 1, -23),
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
-- DRAGON BALL RG | OBJECT TRACKER + TP
--========================================================

local dbTrackerCleanup = nil

local function createDragonBallTrackerPopup()
	if dbTrackerCleanup then
		dbTrackerCleanup()
		dbTrackerCleanup = nil
	end

	local existingWin = gui:FindFirstChild("TrackerMenu")
	if existingWin then
		existingWin:Destroy()
	end
	local existingMini = gui:FindFirstChild("DB_MiniBtn")
	if existingMini then
		existingMini:Destroy()
	end
	local existingMarkers = gui:FindFirstChild("DB_TrackMarkers")
	if existingMarkers then
		existingMarkers:Destroy()
	end

	local BG_DARK = Color3.fromRGB(12, 6, 22)
	local CARD_PURPLE = Color3.fromRGB(24, 11, 44)
	local ACCENT_PURPLE = Color3.fromRGB(165, 55, 255)
	local SOFT_PURPLE = Color3.fromRGB(215, 150, 255)
	local BALL_YELLOW = Color3.fromRGB(255, 215, 45)
	local TEXT_WHITE = Color3.fromRGB(245, 240, 255)
	local TEXT_MUTED = Color3.fromRGB(185, 165, 220)

	local markersFolder = Instance.new("Folder")
	markersFolder.Name = "DB_TrackMarkers"
	markersFolder.Parent = gui

	local function corner(obj, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = obj
		return c
	end

	local function stroke(obj, col, thick, trans)
		local s = Instance.new("UIStroke")
		s.Color = col or ACCENT_PURPLE
		s.Thickness = thick or 1.5
		s.Transparency = trans or 0.15
		s.Parent = obj
		return s
	end

	local STUDS_PER_METER = 3.57

	local function getRootPart()
		local char = player.Character
		if not char then return nil end
		return char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("Torso")
			or char:FindFirstChild("UpperTorso")
	end

	local function getRootPos()
		local root = getRootPart()
		return root and root.Position or nil
	end

	local function isPlayerCharacterPart(inst)
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			if char and (inst == char or inst:IsDescendantOf(char)) then
				return true
			end
		end
		if inst:FindFirstAncestorOfClass("Humanoid") then
			return true
		end
		if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
			return true
		end
		return false
	end

	local function getPartWorldPos(obj)
		if not obj or not obj.Parent then return nil end
		if obj:IsA("BasePart") then
			return obj.Position
		elseif obj:IsA("Model") then
			if obj.PrimaryPart then
				return obj.PrimaryPart.Position
			end
			local part = obj:FindFirstChildWhichIsA("BasePart", true)
			return part and part.Position or nil
		end
		return nil
	end

	local function isLikelyDragonBall(inst)
		if not inst or not inst.Parent or not inst:IsDescendantOf(workspace) then
			return false
		end

		if isPlayerCharacterPart(inst) then
			return false
		end

		local part = nil
		if inst:IsA("BasePart") then
			part = inst
		elseif inst:IsA("Model") then
			part = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
		end

		if not part or not part:IsA("BasePart") then
			return false
		end

		if isPlayerCharacterPart(part) then
			return false
		end

		local sz = part.Size
		local maxDim = math.max(sz.X, sz.Y, sz.Z)
		local minDim = math.min(sz.X, sz.Y, sz.Z)
		if maxDim < 0.7 or maxDim > 9 then
			return false
		end

		if minDim <= 0 or (maxDim / minDim) > 1.65 then
			return false
		end

		local isSphereShape = part:IsA("Part") and part.Shape == Enum.PartType.Ball
		local hasMeshSphere = false
		for _, d in ipairs(part:GetChildren()) do
			if d:IsA("SpecialMesh") and d.MeshType == Enum.MeshType.Sphere then
				hasMeshSphere = true
				break
			end
		end

		if not (isSphereShape or hasMeshSphere) then
			return false
		end

		local col = part.Color
		local isGoldenOrange = (col.R > 0.55 and col.G > 0.20 and col.B < 0.42)
		local hasGlow = part.Material == Enum.Material.Neon or part:FindFirstChildWhichIsA("PointLight", true) ~= nil

		return (isGoldenOrange or hasGlow) and part.Transparency < 0.85
	end

	local trackedObjects = {}

	local function createWorldMarker(targetInst, indexLabel)
		local anchorPart = nil
		if targetInst:IsA("BasePart") then
			anchorPart = targetInst
		elseif targetInst:IsA("Model") then
			anchorPart = targetInst.PrimaryPart or targetInst:FindFirstChildWhichIsA("BasePart", true)
		end
		if not anchorPart then return nil end

		local bb = Instance.new("BillboardGui")
		bb.Name = "DB_Marker"
		bb.Adornee = anchorPart
		bb.AlwaysOnTop = true
		bb.MaxDistance = 0
		bb.Size = UDim2.fromOffset(118, 44)
		bb.StudsOffset = Vector3.new(0, 2.2, 0)
		bb.Parent = markersFolder

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.fromRGB(22, 16, 4)
		frame.BackgroundTransparency = 0.15
		frame.Parent = bb
		corner(frame, 8)
		stroke(frame, BALL_YELLOW, 2, 0.05)

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(10, 10)
		dot.Position = UDim2.fromOffset(7, 7)
		dot.BackgroundColor3 = BALL_YELLOW
		dot.Parent = frame
		corner(dot, 10)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.BackgroundTransparency = 1
		nameLbl.Position = UDim2.fromOffset(22, 3)
		nameLbl.Size = UDim2.new(1, -26, 0, 16)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 11
		nameLbl.TextColor3 = BALL_YELLOW
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.Text = indexLabel or "Esfera"
		nameLbl.Parent = frame

		local infoLbl = Instance.new("TextLabel")
		infoLbl.BackgroundTransparency = 1
		infoLbl.Position = UDim2.fromOffset(7, 20)
		infoLbl.Size = UDim2.new(1, -14, 0, 20)
		infoLbl.Font = Enum.Font.GothamMedium
		infoLbl.TextSize = 10
		infoLbl.TextColor3 = TEXT_WHITE
		infoLbl.TextXAlignment = Enum.TextXAlignment.Left
		infoLbl.Text = "0m • --"
		infoLbl.Parent = frame

		return {
			billboard = bb,
			nameLabel = nameLbl,
			infoLabel = infoLbl,
			anchor = anchorPart
		}
	end

	local function clearAllMarkers()
		for inst, entry in pairs(trackedObjects) do
			if entry.billboard and entry.billboard.Parent then
				entry.billboard:Destroy()
			end
			trackedObjects[inst] = nil
		end
	end

	local enabled = false
	local latestClosestWorldPos = nil
	local selectedBallInst = nil
	local activeBallEntries = {}

	local win = Instance.new("Frame")
	win.Name = "TrackerMenu"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.new(0.72, 0, 0.45, 0)
	win.Size = UDim2.fromOffset(224, 290)
	win.BackgroundColor3 = BG_DARK
	win.BorderSizePixel = 0
	win.ZIndex = 70
	win.Parent = gui
	corner(win, 14)
	stroke(win, ACCENT_PURPLE, 2, 0.1)

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 36)
	topBar.BackgroundColor3 = CARD_PURPLE
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 71
	topBar.Parent = win
	corner(topBar, 14)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.fromOffset(10, 0)
	titleLbl.Size = UDim2.new(1, -66, 1, 0)
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 12
	titleLbl.TextColor3 = SOFT_PURPLE
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Text = "DRAGON BALL RG"
	titleLbl.ZIndex = 72
	titleLbl.Parent = topBar

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(24, 24)
	minBtn.Position = UDim2.new(1, -54, 0, 6)
	minBtn.BackgroundColor3 = BG_DARK
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 14
	minBtn.TextColor3 = TEXT_WHITE
	minBtn.Text = "—"
	minBtn.ZIndex = 72
	minBtn.Parent = topBar
	corner(minBtn, 6)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(24, 24)
	closeBtn.Position = UDim2.new(1, -27, 0, 6)
	closeBtn.BackgroundColor3 = BG_DARK
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 15
	closeBtn.TextColor3 = TEXT_WHITE
	closeBtn.Text = "×"
	closeBtn.ZIndex = 72
	closeBtn.Parent = topBar
	corner(closeBtn, 6)

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -16, 1, -44)
	body.Position = UDim2.fromOffset(8, 40)
	body.BackgroundTransparency = 1
	body.ZIndex = 71
	body.Parent = win

	local radarBox = Instance.new("Frame")
	radarBox.Size = UDim2.fromOffset(84, 84)
	radarBox.Position = UDim2.fromOffset(0, 2)
	radarBox.BackgroundColor3 = CARD_PURPLE
	radarBox.ZIndex = 72
	radarBox.Parent = body
	corner(radarBox, 42)
	stroke(radarBox, ACCENT_PURPLE, 1.5, 0.15)

	local ringInner = Instance.new("Frame")
	ringInner.AnchorPoint = Vector2.new(0.5, 0.5)
	ringInner.Position = UDim2.fromScale(0.5, 0.5)
	ringInner.Size = UDim2.fromOffset(44, 44)
	ringInner.BackgroundTransparency = 1
	ringInner.ZIndex = 73
	ringInner.Parent = radarBox
	corner(ringInner, 22)
	stroke(ringInner, SOFT_PURPLE, 1, 0.6)

	local centerDot = Instance.new("Frame")
	centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	centerDot.Position = UDim2.fromScale(0.5, 0.5)
	centerDot.Size = UDim2.fromOffset(6, 6)
	centerDot.BackgroundColor3 = TEXT_WHITE
	centerDot.ZIndex = 73
	centerDot.Parent = radarBox
	corner(centerDot, 6)

	local arrowLbl = Instance.new("TextLabel")
	arrowLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	arrowLbl.Position = UDim2.fromScale(0.5, 0.5)
	arrowLbl.Size = UDim2.fromOffset(38, 38)
	arrowLbl.BackgroundTransparency = 1
	arrowLbl.Font = Enum.Font.GothamBold
	arrowLbl.TextSize = 24
	arrowLbl.TextColor3 = BALL_YELLOW
	arrowLbl.Text = "▲"
	arrowLbl.ZIndex = 74
	arrowLbl.Parent = radarBox

	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.new(1, -92, 0, 84)
	infoCard.Position = UDim2.fromOffset(92, 2)
	infoCard.BackgroundColor3 = CARD_PURPLE
	infoCard.ZIndex = 72
	infoCard.Parent = body
	corner(infoCard, 10)
	stroke(infoCard, ACCENT_PURPLE, 1, 0.35)

	local distTitle = Instance.new("TextLabel")
	distTitle.BackgroundTransparency = 1
	distTitle.Position = UDim2.fromOffset(8, 6)
	distTitle.Size = UDim2.new(1, -16, 0, 14)
	distTitle.Font = Enum.Font.GothamMedium
	distTitle.TextSize = 10
	distTitle.TextColor3 = TEXT_MUTED
	distTitle.TextXAlignment = Enum.TextXAlignment.Left
	distTitle.Text = "DISTANCIA"
	distTitle.ZIndex = 73
	distTitle.Parent = infoCard

	local distValueLbl = Instance.new("TextLabel")
	distValueLbl.BackgroundTransparency = 1
	distValueLbl.Position = UDim2.fromOffset(8, 20)
	distValueLbl.Size = UDim2.new(1, -16, 0, 24)
	distValueLbl.Font = Enum.Font.GothamBold
	distValueLbl.TextSize = 18
	distValueLbl.TextColor3 = BALL_YELLOW
	distValueLbl.TextXAlignment = Enum.TextXAlignment.Left
	distValueLbl.Text = "-- m"
	distValueLbl.ZIndex = 73
	distValueLbl.Parent = infoCard

	local countLbl = Instance.new("TextLabel")
	countLbl.BackgroundTransparency = 1
	countLbl.Position = UDim2.fromOffset(8, 46)
	countLbl.Size = UDim2.new(1, -16, 0, 16)
	countLbl.Font = Enum.Font.GothamMedium
	countLbl.TextSize = 10
	countLbl.TextColor3 = TEXT_WHITE
	countLbl.TextXAlignment = Enum.TextXAlignment.Left
	countLbl.TextTruncate = Enum.TextTruncate.AtEnd
	countLbl.Text = "Esferas: 0"
	countLbl.ZIndex = 73
	countLbl.Parent = infoCard

	local dirTextLbl = Instance.new("TextLabel")
	dirTextLbl.BackgroundTransparency = 1
	dirTextLbl.Position = UDim2.fromOffset(8, 62)
	dirTextLbl.Size = UDim2.new(1, -16, 0, 16)
	dirTextLbl.Font = Enum.Font.GothamMedium
	dirTextLbl.TextSize = 10
	dirTextLbl.TextColor3 = SOFT_PURPLE
	dirTextLbl.TextXAlignment = Enum.TextXAlignment.Left
	dirTextLbl.Text = "Dir: --"
	dirTextLbl.ZIndex = 73
	dirTextLbl.Parent = infoCard

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.new(1, 0, 0, 32)
	toggleBtn.Position = UDim2.fromOffset(0, 92)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(65, 22, 115)
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 11
	toggleBtn.TextColor3 = TEXT_WHITE
	toggleBtn.Text = "ACTIVAR RASTREO"
	toggleBtn.ZIndex = 72
	toggleBtn.Parent = body
	corner(toggleBtn, 10)
	stroke(toggleBtn, ACCENT_PURPLE, 1.5, 0.1)

	local tpClosestBtn = Instance.new("TextButton")
	tpClosestBtn.Size = UDim2.new(0.5, -3, 0, 32)
	tpClosestBtn.Position = UDim2.fromOffset(0, 130)
	tpClosestBtn.BackgroundColor3 = Color3.fromRGB(45, 20, 82)
	tpClosestBtn.Font = Enum.Font.GothamBold
	tpClosestBtn.TextSize = 10
	tpClosestBtn.TextColor3 = BALL_YELLOW
	tpClosestBtn.Text = "TP CERCANA"
	tpClosestBtn.ZIndex = 72
	tpClosestBtn.Parent = body
	corner(tpClosestBtn, 9)
	stroke(tpClosestBtn, BALL_YELLOW, 1.2, 0.25)

	local pickBallBtn = Instance.new("TextButton")
	pickBallBtn.Size = UDim2.new(0.5, -3, 0, 32)
	pickBallBtn.Position = UDim2.new(0.5, 3, 0, 130)
	pickBallBtn.BackgroundColor3 = Color3.fromRGB(58, 22, 102)
	pickBallBtn.Font = Enum.Font.GothamBold
	pickBallBtn.TextSize = 10
	pickBallBtn.TextColor3 = SOFT_PURPLE
	pickBallBtn.TextTruncate = Enum.TextTruncate.AtEnd
	pickBallBtn.Text = "ELEGIR ESFERA"
	pickBallBtn.ZIndex = 72
	pickBallBtn.Parent = body
	corner(pickBallBtn, 9)
	stroke(pickBallBtn, SOFT_PURPLE, 1.2, 0.2)

	local statusFooter = Instance.new("TextLabel")
	statusFooter.BackgroundTransparency = 1
	statusFooter.Position = UDim2.fromOffset(0, 168)
	statusFooter.Size = UDim2.new(1, 0, 0, 32)
	statusFooter.Font = Enum.Font.Gotham
	statusFooter.TextSize = 10
	statusFooter.TextColor3 = TEXT_MUTED
	statusFooter.TextWrapped = true
	statusFooter.ZIndex = 73
	statusFooter.Text = "Estado: Desactivado"
	statusFooter.Parent = body

	local selectorFrame = Instance.new("ScrollingFrame")
	selectorFrame.Name = "BallSelectorList"
	selectorFrame.Size = UDim2.new(1, 0, 0, 80)
	selectorFrame.Position = UDim2.fromOffset(0, 166)
	selectorFrame.BackgroundColor3 = Color3.fromRGB(17, 8, 32)
	selectorFrame.BorderSizePixel = 0
	selectorFrame.ScrollBarThickness = 3
	selectorFrame.ScrollBarImageColor3 = ACCENT_PURPLE
	selectorFrame.Active = true
	selectorFrame.Visible = false
	selectorFrame.ZIndex = 88
	selectorFrame.Parent = body
	corner(selectorFrame, 9)
	stroke(selectorFrame, ACCENT_PURPLE, 1.4, 0.1)

	local miniBtn = Instance.new("TextButton")
	miniBtn.Name = "DB_MiniBtn"
	miniBtn.Size = UDim2.fromOffset(48, 48)
	miniBtn.Position = UDim2.new(0, 18, 0.5, -24)
	miniBtn.BackgroundColor3 = CARD_PURPLE
	miniBtn.Font = Enum.Font.GothamBold
	miniBtn.TextSize = 11
	miniBtn.TextColor3 = SOFT_PURPLE
	miniBtn.Text = "DB\nTRACK"
	miniBtn.Visible = false
	miniBtn.ZIndex = 75
	miniBtn.Parent = gui
	corner(miniBtn, 12)
	stroke(miniBtn, ACCENT_PURPLE, 2, 0.1)

	minBtn.MouseButton1Click:Connect(function()
		selectorFrame.Visible = false
		win.Visible = false
		miniBtn.Visible = true
	end)

	makeDraggable(miniBtn, miniBtn, function()
		miniBtn.Visible = false
		win.Visible = true
	end)

	makeDraggable(win, topBar)

	local BATCH_SIZE = 250
	local scanQueue = {}
	local scanIndex = 1
	local scanRescanDelay = 0
	local candidates = {}
	local candidateLookup = {}

	local function resetScanQueue()
		table.clear(scanQueue)
		for _, obj in ipairs(workspace:GetDescendants()) do
			table.insert(scanQueue, obj)
		end
		scanIndex = 1
	end

	local function stepChunkedScan(dt)
		if #scanQueue == 0 or scanIndex > #scanQueue then
			scanRescanDelay += dt
			if scanRescanDelay >= 1.2 then
				scanRescanDelay = 0
				resetScanQueue()
			end
			return
		end

		local limit = math.min(#scanQueue, scanIndex + BATCH_SIZE - 1)
		for i = scanIndex, limit do
			local obj = scanQueue[i]
			if isLikelyDragonBall(obj) and not candidateLookup[obj] then
				candidateLookup[obj] = true
				table.insert(candidates, obj)
			end
		end
		scanIndex = limit + 1
	end

	local function getCompassLabel(angleDeg)
		local norm = ((angleDeg + 180) % 360) - 180
		if math.abs(norm) <= 22 then return "Frente" end
		if norm > 22 and norm <= 68 then return "Der-Frente" end
		if norm > 68 and norm <= 112 then return "Derecha" end
		if norm > 112 and norm <= 158 then return "Der-Atrás" end
		if norm < -22 and norm >= -68 then return "Izq-Frente" end
		if norm < -68 and norm >= -112 then return "Izq" end
		if norm < -112 and norm >= -158 then return "Izq-Atrás" end
		return "Atrás"
	end

	local function teleportToWorldPos(worldPos, labelText)
		if not worldPos then
			statusFooter.Text = "Sin esfera válida para TP"
			return
		end

		local root = getRootPart()
		if not root then
			statusFooter.Text = "Personaje no disponible"
			return
		end

		local dest = worldPos + Vector3.new(0, 3, 0)
		root.CFrame = CFrame.lookAt(dest, worldPos)
		statusFooter.Text = "TP -> " .. (labelText or "Esfera")
	end

	local function rebuildBallSelector()
		for _, child in ipairs(selectorFrame:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		if #activeBallEntries == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Size = UDim2.new(1, -8, 0, 28)
			emptyLbl.Position = UDim2.fromOffset(4, 4)
			emptyLbl.Font = Enum.Font.Gotham
			emptyLbl.TextSize = 10
			emptyLbl.TextColor3 = TEXT_MUTED
			emptyLbl.Text = "No hay esferas detectadas"
			emptyLbl.ZIndex = 89
			emptyLbl.Parent = selectorFrame
			selectorFrame.CanvasSize = UDim2.new(0, 0, 0, 36)
			return
		end

		local rowH = 25
		local pad = 3
		for idx, item in ipairs(activeBallEntries) do
			local targetInst = item.inst
			local itemLabel = item.label
			local isSelected = (selectedBallInst == targetInst)

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -8, 0, rowH)
			btn.Position = UDim2.fromOffset(4, pad + (idx - 1) * (rowH + pad))
			btn.BackgroundColor3 = isSelected and Color3.fromRGB(105, 38, 180) or Color3.fromRGB(34, 16, 62)
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 10
			btn.TextColor3 = isSelected and BALL_YELLOW or TEXT_WHITE
			btn.TextXAlignment = Enum.TextXAlignment.Left
			btn.TextTruncate = Enum.TextTruncate.AtEnd
			btn.AutoButtonColor = true
			btn.Active = true
			btn.Text = "  " .. itemLabel .. " (" .. tostring(item.distMeters) .. "m)"
			btn.ZIndex = 90
			btn.Parent = selectorFrame
			corner(btn, 6)

			btn.MouseButton1Click:Connect(function()
				selectedBallInst = targetInst
				pickBallBtn.Text = itemLabel
				selectorFrame.Visible = false
				local pos = getPartWorldPos(targetInst)
				if pos then
					teleportToWorldPos(pos, itemLabel)
				else
					statusFooter.Text = itemLabel .. " seleccionada"
				end
			end)
		end

		selectorFrame.CanvasSize = UDim2.new(0, 0, 0, pad + #activeBallEntries * (rowH + pad))
	end

	local function setTrackerEnabled(state)
		enabled = state
		if enabled then
			toggleBtn.Text = "DESACTIVAR RASTREO"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(120, 32, 205)
			statusFooter.Text = "Estado: Activo"
			table.clear(candidates)
			table.clear(candidateLookup)
			table.clear(activeBallEntries)
			scanRescanDelay = 0
			resetScanQueue()
			stepChunkedScan(0)
		else
			enabled = false
			latestClosestWorldPos = nil
			selectedBallInst = nil
			selectorFrame.Visible = false
			pickBallBtn.Text = "ELEGIR ESFERA"
			table.clear(scanQueue)
			table.clear(candidates)
			table.clear(candidateLookup)
			table.clear(activeBallEntries)
			scanIndex = 1
			toggleBtn.Text = "ACTIVAR RASTREO"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(65, 22, 115)
			statusFooter.Text = "Estado: Desactivado"
			distValueLbl.Text = "-- m"
			countLbl.Text = "Esferas: 0"
			dirTextLbl.Text = "Dir: --"
			arrowLbl.Rotation = 0
			clearAllMarkers()
		end
	end

	toggleBtn.MouseButton1Click:Connect(function()
		setTrackerEnabled(not enabled)
	end)

	tpClosestBtn.MouseButton1Click:Connect(function()
		if not enabled or not latestClosestWorldPos then
			statusFooter.Text = "Sin esfera cercana para TP"
			return
		end
		teleportToWorldPos(latestClosestWorldPos, "Cercana")
	end)

	pickBallBtn.MouseButton1Click:Connect(function()
		if not enabled then
			statusFooter.Text = "Activa el rastreo primero"
			return
		end

		if selectorFrame.Visible then
			selectorFrame.Visible = false
			return
		end

		rebuildBallSelector()
		selectorFrame.Visible = true
	end)

	local heartbeatConn
	heartbeatConn = RunService.Heartbeat:Connect(function(dt)
		if not gui or not gui.Parent then
			if heartbeatConn then
				heartbeatConn:Disconnect()
				heartbeatConn = nil
			end
			return
		end
		if not enabled then return end

		stepChunkedScan(dt)

		local rootPos = getRootPos()
		local cam = workspace.CurrentCamera
		if not rootPos or not cam then return end

		local stillValid = {}
		for i = #candidates, 1, -1 do
			local c = candidates[i]
			if isLikelyDragonBall(c) then
				stillValid[c] = true
			else
				candidateLookup[c] = nil
				table.remove(candidates, i)
			end
		end

		if selectedBallInst and not stillValid[selectedBallInst] then
			selectedBallInst = nil
			pickBallBtn.Text = "ELEGIR ESFERA"
		end

		for inst, entry in pairs(trackedObjects) do
			if not stillValid[inst] or not inst.Parent then
				if entry.billboard and entry.billboard.Parent then
					entry.billboard:Destroy()
				end
				trackedObjects[inst] = nil
			end
		end

		local closestDistMeters = math.huge
		local closestWorldPos = nil
		local detectedCount = 0
		table.clear(activeBallEntries)

		local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		local hasFlatLook = flatLook.Magnitude > 0.01
		local lookUnit = hasFlatLook and flatLook.Unit or nil

		for _, inst in ipairs(candidates) do
			local wPos = getPartWorldPos(inst)
			if wPos then
				detectedCount += 1
				local labelStr = "Esfera #" .. tostring(detectedCount)
				local distStuds = (wPos - rootPos).Magnitude
				local distMeters = math.max(1, math.floor((distStuds / STUDS_PER_METER) + 0.5))

				if distMeters < closestDistMeters then
					closestDistMeters = distMeters
					closestWorldPos = wPos
				end

				local dirStr = "--"
				local flatToObj = Vector3.new(wPos.X - rootPos.X, 0, wPos.Z - rootPos.Z)
				if hasFlatLook and flatToObj.Magnitude > 0.01 then
					local toUnit = flatToObj.Unit
					local crossY = lookUnit:Cross(toUnit).Y
					local dotVal = math.clamp(lookUnit:Dot(toUnit), -1, 1)
					local deg = math.deg(math.atan2(crossY, dotVal))
					dirStr = getCompassLabel(deg)
				end

				table.insert(activeBallEntries, {
					inst = inst,
					label = labelStr,
					distMeters = distMeters,
					dirStr = dirStr,
					pos = wPos
				})

				local entry = trackedObjects[inst]
				if not entry then
					entry = createWorldMarker(inst, labelStr)
					if entry then
						trackedObjects[inst] = entry
					end
				end

				if entry then
					if entry.anchor and entry.anchor.Parent then
						entry.billboard.Adornee = entry.anchor
					end
					entry.nameLabel.Text = (selectedBallInst == inst) and ("★ " .. labelStr) or labelStr
					entry.infoLabel.Text = tostring(distMeters) .. "m • " .. dirStr
				end
			end
		end

		countLbl.Text = "Esferas: " .. tostring(detectedCount)
		latestClosestWorldPos = closestWorldPos

		if closestWorldPos and closestDistMeters < math.huge then
			distValueLbl.Text = tostring(closestDistMeters) .. " m"

			local flatTarget = Vector3.new(closestWorldPos.X - rootPos.X, 0, closestWorldPos.Z - rootPos.Z)
			if hasFlatLook and flatTarget.Magnitude > 0.01 then
				local targetUnit = flatTarget.Unit
				local crossY = lookUnit:Cross(targetUnit).Y
				local dotVal = math.clamp(lookUnit:Dot(targetUnit), -1, 1)
				local angleDeg = math.deg(math.atan2(crossY, dotVal))

				arrowLbl.Rotation = angleDeg
				dirTextLbl.Text = "Dir: " .. getCompassLabel(angleDeg)
			end
		else
			distValueLbl.Text = "-- m"
			dirTextLbl.Text = "Dir: Sin señal"
			arrowLbl.Rotation = 0
		end
	end)

	local function destroyTracker()
		enabled = false
		latestClosestWorldPos = nil
		selectedBallInst = nil
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		clearAllMarkers()
		if markersFolder and markersFolder.Parent then
			markersFolder:Destroy()
		end
		if miniBtn and miniBtn.Parent then
			miniBtn:Destroy()
		end
		if win and win.Parent then
			win:Destroy()
		end
	end

	dbTrackerCleanup = destroyTracker

	closeBtn.MouseButton1Click:Connect(function()
		destroyTracker()
		dbTrackerCleanup = nil
	end)
end

--========================================================
-- MENU PRINCIPAL
--========================================================

local function createMain()

	local main = Instance.new("Frame")
	main.Name = "MainWindow"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.new(0.5, 0, 0.5, 14)
	main.Size = UDim2.fromOffset(windowWidth * 0.96, windowHeight * 0.96)
	main.BackgroundColor3 = DARK
	main.BackgroundTransparency = 1
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui

	round(main, 17)

	local mainStroke = outline(main, PURPLE, 1.5)
	mainStroke.Transparency = 1

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 52)
	top.BackgroundColor3 = PANEL
	top.BorderSizePixel = 0
	top.Parent = main

	round(top, 16)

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

	local minimize = makeButton(
		top,
		"—",
		UDim2.fromOffset(35, 38),
		UDim2.new(1, -85, 0, 7)
	)

	minimize.TextSize = 22
	minimize.BackgroundTransparency = 1

	local close = makeButton(
		top,
		"×",
		UDim2.fromOffset(35, 38),
		UDim2.new(1, -43, 0, 7)
	)

	close.TextSize = 27
	close.BackgroundTransparency = 1

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.fromOffset(0, 52)
	line.BackgroundColor3 = Color3.fromRGB(75, 35, 105)
	line.BackgroundTransparency = 0.35
	line.BorderSizePixel = 0
	line.Parent = main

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

	local dbRgOptionBtn = makeButton(
		juegosPage,
		"Dragon ball RG",
		UDim2.new(1, -20, 0, 42),
		UDim2.fromOffset(10, 92)
	)
	dbRgOptionBtn.BackgroundColor3 = Color3.fromRGB(48, 36, 78)
	dbRgOptionBtn.Font = Enum.Font.GothamMedium
	dbRgOptionBtn.TextSize = windowWidth < 480 and 12 or 14
	outline(dbRgOptionBtn, Color3.fromRGB(115, 55, 195), 1)

	dbRgOptionBtn.MouseButton1Click:Connect(function()
		createDragonBallTrackerPopup()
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
	-- APARICION FLUIDA DEL MENU
	--====================================================

	tween(main, 0.5, {
		Size = UDim2.fromOffset(windowWidth, windowHeight),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 0
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	tween(mainStroke, 0.5, {
		Transparency = 0.15
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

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

		if dbTrackerCleanup then
			dbTrackerCleanup()
			dbTrackerCleanup = nil
		end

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
