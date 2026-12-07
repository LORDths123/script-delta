
--!strict

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

export type SavedPoint = {
	id: number,
	name: string,
	cframe: CFrame,
}

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

local LOOP_DELAY_SECONDS = 1.0
local MIN_LOOP_DELAY = 0.15
local VERTICAL_CLEARANCE = Vector3.new(0, 2.0, 0)

-- Paleta Obsidian Vertical Translúcido
local THEME = {
	bgPrimary = Color3.fromRGB(10, 10, 14),
	bgTransparency = 0.22,
	bgHeader = Color3.fromRGB(16, 16, 22),
	headerTransparency = 0.18,
	cardBg = Color3.fromRGB(20, 20, 28),
	cardTransparency = 0.28,
	strokeColor = Color3.fromRGB(125, 105, 190),
	strokeTransparency = 0.62,
	accentPrimary = Color3.fromRGB(138, 108, 225),
	accentSuccess = Color3.fromRGB(52, 199, 128),
	accentDanger = Color3.fromRGB(220, 76, 86),
	accentAction = Color3.fromRGB(72, 142, 230),
	textPrimary = Color3.fromRGB(242, 242, 248),
	textSecondary = Color3.fromRGB(165, 165, 182),
}

local savedPoints: { SavedPoint } = {}
local nextPointId = 1
local isLooping = false
local loopDelay = LOOP_DELAY_SECONDS
local loopGeneration = 0
local isMinimized = false
local isDestroyed = false

local connections: { RBXScriptConnection } = {}
local activeTweens: { Tween } = {}
local rowFrames: { Frame } = {}

local function trackConnection(conn: RBXScriptConnection): ()
	table.insert(connections, conn)
end

local function playTween(instance: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(instance, info, goal)
	table.insert(activeTweens, tween)
	tween:Play()
	return tween
end

local function applyStroke(parent: GuiObject, color: Color3, transparency: number, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function applyCorner(parent: GuiObject, radius: number): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function getCharacterParts(): (Model?, BasePart?, Humanoid?)
	local character = LocalPlayer.Character
	if not character or not character.Parent then
		return nil, nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local root: BasePart? = nil

	if hrp and hrp:IsA("BasePart") then
		root = hrp
	elseif character.PrimaryPart then
		root = character.PrimaryPart
	end

	return character, root, humanoid
end

local function zeroVelocity(root: BasePart): ()
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

local function teleportTo(targetCFrame: CFrame): boolean
	if isDestroyed then
		return false
	end

	local character, root, humanoid = getCharacterParts()
	if not character or not root or not root.Parent then
		return false
	end

	local destination = targetCFrame + VERTICAL_CLEARANCE

	if humanoid then
		if humanoid.Sit then
			humanoid.Sit = false
		end
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	zeroVelocity(root)
	character:PivotTo(destination)
	zeroVelocity(root)

	task.spawn(function()
		task.wait(0.05)
		if isDestroyed or not root.Parent then
			return
		end
		zeroVelocity(root)
		if humanoid and humanoid.Parent then
			local state = humanoid:GetState()
			if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
				humanoid:ChangeState(Enum.HumanoidStateType.Running)
			end
		end
	end)

	return true
end

local function makeDraggable(handle: GuiObject, target: GuiObject): ()
	local dragging = false
	local dragStartPos = Vector2.zero
	local targetStartPos = UDim2.new()

	trackConnection(handle.InputBegan:Connect(function(input: InputObject)
		if isDestroyed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
			targetStartPos = target.Position

			local endedConn: RBXScriptConnection
			endedConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					endedConn:Disconnect()
				end
			end)
			trackConnection(endedConn)
		end
	end))

	trackConnection(UserInputService.InputChanged:Connect(function(input: InputObject)
		if isDestroyed or not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartPos
			target.Position = UDim2.new(
				targetStartPos.X.Scale,
				targetStartPos.X.Offset + delta.X,
				targetStartPos.Y.Scale,
				targetStartPos.Y.Offset + delta.Y
			)
		end
	end))
end

-- ScreenGui principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ObsidianTeleportVerticalUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

-- Container Vertical Translúcido (Obsidian)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(230, 420)
mainFrame.Position = UDim2.new(1, -250, 0.5, -210)
mainFrame.BackgroundColor3 = THEME.bgPrimary
mainFrame.BackgroundTransparency = THEME.bgTransparency
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

applyCorner(mainFrame, 14)
applyStroke(mainFrame, THEME.strokeColor, THEME.strokeTransparency, 1.2)

local bgGradient = Instance.new("UIGradient")
bgGradient.Rotation = 90
bgGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 20, 32)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 14)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 6, 9)),
})
bgGradient.Parent = mainFrame

-- Barra Superior Minimalista
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = THEME.bgHeader
topBar.BackgroundTransparency = THEME.headerTransparency
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

applyCorner(topBar, 14)

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.fromOffset(7, 7)
accentDot.Position = UDim2.new(0, 12, 0.5, -3)
accentDot.BackgroundColor3 = THEME.accentPrimary
accentDot.BorderSizePixel = 0
accentDot.Parent = topBar
applyCorner(accentDot, 4)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -56, 1, 0)
titleLabel.Position = UDim2.fromOffset(25, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "OBSIDIAN TP"
titleLabel.TextColor3 = THEME.textPrimary
titleLabel.TextSize = 12
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(26, 26)
minimizeBtn.Position = UDim2.new(1, -32, 0.5, -13)
minimizeBtn.BackgroundColor3 = THEME.cardBg
minimizeBtn.BackgroundTransparency = 0.35
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = THEME.textSecondary
minimizeBtn.TextSize = 15
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = topBar
applyCorner(minimizeBtn, 7)

-- Pílula Flutuante quando Minimizado
local openBtn = Instance.new("TextButton")
openBtn.Name = "OpenBtn"
openBtn.Size = UDim2.fromOffset(112, 32)
openBtn.Position = UDim2.new(1, -132, 0.08, 0)
openBtn.BackgroundColor3 = THEME.bgPrimary
openBtn.BackgroundTransparency = 0.2
openBtn.Text = "OBSIDIAN TP"
openBtn.TextColor3 = THEME.textPrimary
openBtn.TextSize = 11
openBtn.Font = Enum.Font.GothamBold
openBtn.Visible = false
openBtn.Parent = screenGui

applyCorner(openBtn, 10)
applyStroke(openBtn, THEME.strokeColor, 0.45, 1.1)

-- Área de Conteúdo Vertical
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -18, 1, -46)
contentFrame.Position = UDim2.fromOffset(9, 42)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Botão Salvar Posição
local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(1, 0, 0, 32)
saveBtn.Position = UDim2.fromOffset(0, 0)
saveBtn.BackgroundColor3 = THEME.accentPrimary
saveBtn.BackgroundTransparency = 0.18
saveBtn.Text = "+ Salvar Ponto"
saveBtn.TextColor3 = THEME.textPrimary
saveBtn.TextSize = 12
saveBtn.Font = Enum.Font.GothamBold
saveBtn.Parent = contentFrame

applyCorner(saveBtn, 8)
applyStroke(saveBtn, Color3.fromRGB(185, 165, 255), 0.65, 1)

-- Botão Looping
local loopBtn = Instance.new("TextButton")
loopBtn.Size = UDim2.new(1, 0, 0, 32)
loopBtn.Position = UDim2.fromOffset(0, 38)
loopBtn.BackgroundColor3 = THEME.cardBg
loopBtn.BackgroundTransparency = 0.2
loopBtn.Text = "Loop: OFF"
loopBtn.TextColor3 = THEME.textSecondary
loopBtn.TextSize = 12
loopBtn.Font = Enum.Font.GothamBold
loopBtn.Parent = contentFrame

applyCorner(loopBtn, 8)
applyStroke(loopBtn, THEME.strokeColor, 0.65, 1)

-- Lista Vertical de Pontos
local scrollList = Instance.new("ScrollingFrame")
scrollList.Size = UDim2.new(1, 0, 1, -78)
scrollList.Position = UDim2.fromOffset(0, 76)
scrollList.BackgroundTransparency = 1
scrollList.BorderSizePixel = 0
scrollList.ScrollBarThickness = 3
scrollList.ScrollBarImageColor3 = THEME.accentPrimary
scrollList.ScrollBarImageTransparency = 0.35
scrollList.Parent = contentFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Parent = scrollList
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 5)

trackConnection(listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrollList.CanvasSize = UDim2.fromOffset(0, listLayout.AbsoluteContentSize.Y + 4)
end))

local function clearRows(): ()
	for _, row in ipairs(rowFrames) do
		row:Destroy()
	end
	table.clear(rowFrames)
end

local function removePointById(targetId: number): ()
	for idx, item in ipairs(savedPoints) do
		if item.id == targetId then
			table.remove(savedPoints, idx)
			break
		end
	end
end

local function setLoopState(enabled: boolean): ()
	if isLooping == enabled then
		return
	end
	isLooping = enabled
	loopGeneration += 1

	if isLooping then
		loopBtn.Text = "Loop: ON"
		loopBtn.TextColor3 = THEME.textPrimary
		playTween(loopBtn, TweenInfo.new(0.16), {
			BackgroundColor3 = THEME.accentSuccess,
			BackgroundTransparency = 0.22,
		})
		local currentGen = loopGeneration
		task.spawn(function()
			while not isDestroyed and isLooping and currentGen == loopGeneration do
				local snapshot = table.clone(savedPoints)
				if #snapshot == 0 then
					task.wait(0.25)
					continue
				end

				for _, point in ipairs(snapshot) do
					if isDestroyed or not isLooping or currentGen ~= loopGeneration then
						return
					end
					teleportTo(point.cframe)

					local deadline = os.clock() + math.max(loopDelay, MIN_LOOP_DELAY)
					while os.clock() < deadline do
						if isDestroyed or not isLooping or currentGen ~= loopGeneration then
							return
						end
						task.wait(0.05)
					end
				end
			end
		end)
	else
		loopBtn.Text = "Loop: OFF"
		loopBtn.TextColor3 = THEME.textSecondary
		playTween(loopBtn, TweenInfo.new(0.16), {
			BackgroundColor3 = THEME.cardBg,
			BackgroundTransparency = 0.2,
		})
	end
end

local function refreshList(): ()
	clearRows()

	for orderIndex, data in ipairs(savedPoints) do
		local itemFrame = Instance.new("Frame")
		itemFrame.Name = "PointRow_" .. tostring(data.id)
		itemFrame.LayoutOrder = orderIndex
		itemFrame.Size = UDim2.new(1, -4, 0, 32)
		itemFrame.BackgroundColor3 = THEME.cardBg
		itemFrame.BackgroundTransparency = THEME.cardTransparency
		itemFrame.BorderSizePixel = 0
		itemFrame.Parent = scrollList

		applyCorner(itemFrame, 7)
		applyStroke(itemFrame, THEME.strokeColor, 0.78, 1)

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, -74, 1, 0)
		nameLabel.Position = UDim2.fromOffset(9, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = data.name
		nameLabel.TextColor3 = THEME.textPrimary
		nameLabel.TextSize = 11
		nameLabel.Font = Enum.Font.GothamMedium
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = itemFrame

		local tpBtn = Instance.new("TextButton")
		tpBtn.Size = UDim2.fromOffset(36, 22)
		tpBtn.Position = UDim2.new(1, -66, 0.5, -11)
		tpBtn.BackgroundColor3 = THEME.accentAction
		tpBtn.BackgroundTransparency = 0.2
		tpBtn.Text = "TP"
		tpBtn.TextColor3 = THEME.textPrimary
		tpBtn.TextSize = 10
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.Parent = itemFrame
		applyCorner(tpBtn, 5)

		local delBtn = Instance.new("TextButton")
		delBtn.Size = UDim2.fromOffset(22, 22)
		delBtn.Position = UDim2.new(1, -26, 0.5, -11)
		delBtn.BackgroundColor3 = THEME.accentDanger
		delBtn.BackgroundTransparency = 0.25
		delBtn.Text = "X"
		delBtn.TextColor3 = THEME.textPrimary
		delBtn.TextSize = 10
		delBtn.Font = Enum.Font.GothamBold
		delBtn.Parent = itemFrame
		applyCorner(delBtn, 5)

		local pointCFrame = data.cframe
		local pointId = data.id

		trackConnection(tpBtn.MouseButton1Click:Connect(function()
			setLoopState(false)
			teleportTo(pointCFrame)
		end))

		trackConnection(delBtn.MouseButton1Click:Connect(function()
			removePointById(pointId)
			refreshList()
		end))

		table.insert(rowFrames, itemFrame)
	end
end

local function setMinimized(minimized: boolean): ()
	isMinimized = minimized
	mainFrame.Visible = not isMinimized
	openBtn.Visible = isMinimized
end

local function destroySystem(): ()
	if isDestroyed then
		return
	end
	isDestroyed = true
	isLooping = false
	loopGeneration += 1

	for _, tween in ipairs(activeTweens) do
		tween:Cancel()
		tween:Destroy()
	end
	table.clear(activeTweens)

	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	table.clear(connections)

	clearRows()
	table.clear(savedPoints)

	if screenGui then
		screenGui:Destroy()
	end
end

makeDraggable(topBar, mainFrame)
makeDraggable(openBtn, openBtn)

trackConnection(saveBtn.MouseButton1Click:Connect(function()
	if isDestroyed then
		return
	end
	local _, root = getCharacterParts()
	if not root then
		return
	end
	local pointIndex = #savedPoints + 1
	table.insert(savedPoints, {
		id = nextPointId,
		name = "Ponto " .. tostring(pointIndex),
		cframe = root.CFrame,
	})
	nextPointId += 1
	refreshList()
end))

trackConnection(loopBtn.MouseButton1Click:Connect(function()
	if isDestroyed then
		return
	end
	setLoopState(not isLooping)
end))

trackConnection(minimizeBtn.MouseButton1Click:Connect(function()
	if isDestroyed then
		return
	end
	setMinimized(true)
end))

trackConnection(openBtn.MouseButton1Click:Connect(function()
	if isDestroyed then
		return
	end
	setMinimized(false)
end))

trackConnection(LocalPlayer.AncestryChanged:Connect(function(_, parent: Instance?)
	if parent == nil then
		destroySystem()
	end
end))
