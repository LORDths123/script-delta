--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

local COLOR_PRESETS: { { name: string, color: Color3 } } = {
	{ name = "Verde", color = Color3.fromRGB(85, 235, 165) },
	{ name = "Ciano", color = Color3.fromRGB(95, 215, 255) },
	{ name = "Vermelho", color = Color3.fromRGB(255, 95, 105) },
	{ name = "Amarelo", color = Color3.fromRGB(255, 215, 85) },
	{ name = "Roxo", color = Color3.fromRGB(190, 125, 255) },
	{ name = "Branco", color = Color3.fromRGB(240, 245, 255) },
}

local function getUiParent(): Instance
	local ok, res = pcall(function()
		local fn = (type(gethui) == "function" and gethui) or nil
		return fn and fn() or CoreGui
	end)
	if ok and res then
		return res
	end
	return localPlayer:WaitForChild("PlayerGui")
end

local state = {
	silentEnabled = false,
	fovEnabled = false,
	espEnabled = false,
	wallCheck = true,
	ignoreTeam = false,
	fovRadius = 260,
	fovMin = 80,
	fovMax = 520,
	fovStep = 40,
	prediction = 0.16,
	maxRange = 1200,
	targetPart = "Head",
	colorIndex = 1,
	panelOpen = false,
}

local function currentColor(): Color3
	local preset = COLOR_PRESETS[state.colorIndex] or COLOR_PRESETS[1]
	return preset.color
end

local function currentColorName(): string
	local preset = COLOR_PRESETS[state.colorIndex] or COLOR_PRESETS[1]
	return preset.name
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SilentHKStudio"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = getUiParent()

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 170, 0, 40)
toggleBtn.Position = UDim2.new(0.5, -176, 0, 20)
toggleBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
toggleBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 11
toggleBtn.Text = "FOV + HK: OFF"
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

local cfgBtn = Instance.new("TextButton")
cfgBtn.Size = UDim2.new(0, 110, 0, 40)
cfgBtn.Position = UDim2.new(0.5, 2, 0, 20)
cfgBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
cfgBtn.TextColor3 = Color3.fromRGB(220, 230, 248)
cfgBtn.Font = Enum.Font.GothamBold
cfgBtn.TextSize = 11
cfgBtn.Text = "AJUSTES"
cfgBtn.Parent = screenGui

local cfgCorner = Instance.new("UICorner")
cfgCorner.CornerRadius = UDim.new(0, 8)
cfgCorner.Parent = cfgBtn

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 286, 0, 266)
panel.Position = UDim2.new(0.5, -176, 0, 66)
panel.BackgroundColor3 = Color3.fromRGB(20, 24, 33)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(58, 68, 88)
panelStroke.Thickness = 1
panelStroke.Parent = panel

local panelLayout = Instance.new("UIListLayout")
panelLayout.Padding = UDim.new(0, 6)
panelLayout.Parent = panel

local panelPad = Instance.new("UIPadding")
panelPad.PaddingTop = UDim.new(0, 8)
panelPad.PaddingBottom = UDim.new(0, 8)
panelPad.PaddingLeft = UDim.new(0, 8)
panelPad.PaddingRight = UDim.new(0, 8)
panelPad.Parent = panel

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = screenGui

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = currentColor()
fovStroke.Thickness = 1.6
fovStroke.Parent = fovCircle

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle

local espFolder = Instance.new("Folder")
espFolder.Name = "HK_ESP_Highlights"
espFolder.Parent = CoreGui

local espMap: { [Player]: Highlight } = {}

local function syncEspPlayer(plr: Player)
	if plr == localPlayer then
		return
	end
	local existing = espMap[plr]
	if existing then
		existing:Destroy()
		espMap[plr] = nil
	end
	if not state.espEnabled then
		return
	end
	if state.ignoreTeam and localPlayer.Team and plr.Team == localPlayer.Team then
		return
	end
	local char = plr.Character
	if not char then
		return
	end
	local hl = Instance.new("Highlight")
	hl.Name = "ESP_" .. plr.Name
	hl.Adornee = char
	hl.FillColor = currentColor()
	hl.OutlineColor = currentColor()
	hl.FillTransparency = 0.72
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = espFolder
	espMap[plr] = hl
end

local function refreshAllEsp()
	for plr, hl in pairs(espMap) do
		if not state.espEnabled or plr.Parent == nil then
			hl:Destroy()
			espMap[plr] = nil
		elseif state.ignoreTeam and localPlayer.Team and plr.Team == localPlayer.Team then
			hl:Destroy()
			espMap[plr] = nil
		else
			hl.FillColor = currentColor()
			hl.OutlineColor = currentColor()
			hl.Adornee = plr.Character
		end
	end
	if state.espEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= localPlayer and not espMap[plr] then
				syncEspPlayer(plr)
			end
		end
	end
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local hookInstalled = false
local inHook = false
local oldNamecall: ((...any) -> ...any)? = nil
local cachedPos: Vector3? = nil
local lastScan = 0

local function isClearShot(camPos: Vector3, targetPos: Vector3, targetChar: Model): boolean
	if not state.wallCheck then
		return true
	end
	local exclude: { Instance } = {}
	if localPlayer.Character then
		table.insert(exclude, localPlayer.Character)
	end
	rayParams.FilterDescendantsInstances = exclude
	local hit = Workspace:Raycast(camPos, targetPos - camPos, rayParams)
	if not hit then
		return true
	end
	return hit.Instance:IsDescendantOf(targetChar)
end

local function scanTarget()
	if not state.silentEnabled then
		cachedPos = nil
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		cachedPos = nil
		return
	end

	local myChar = localPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local origin = (myRoot and myRoot:IsA("BasePart") and myRoot.Position) or cam.CFrame.Position
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local radiusPx = state.fovRadius * (cam.ViewportSize.Y / 720)

	local bestScore = math.huge
	local bestPos: Vector3? = nil

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			if state.ignoreTeam and localPlayer.Team and plr.Team == localPlayer.Team then
				continue
			end
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local part = char and (char:FindFirstChild(state.targetPart) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			if char and hum and hum.Health > 0 and part and part:IsA("BasePart") then
				local dist3D = (part.Position - origin).Magnitude
				if dist3D <= state.maxRange then
					local pred = part.Position + (part.AssemblyLinearVelocity * state.prediction)
					local screenPt, onScreen = cam:WorldToViewportPoint(pred)
					if onScreen and screenPt.Z > 0 then
						local pxDist = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
						local insideFov = (not state.fovEnabled) or (pxDist <= radiusPx)
						if insideFov and isClearShot(cam.CFrame.Position, pred, char) then
							local score = pxDist + (dist3D * 0.04)
							if score < bestScore then
								bestScore = score
								bestPos = pred
							end
						end
					end
				end
			end
		end
	end

	cachedPos = bestPos
end

local function installHKHook()
	if hookInstalled then
		return
	end
	local env = (type(getgenv) == "function" and getgenv()) or nil
	local hookFn = (env and type(env.hookmetamethod) == "function" and env.hookmetamethod)
		or (type(hookmetamethod) == "function" and hookmetamethod)
	local getNamecall = (env and type(env.getnamecallmethod) == "function" and env.getnamecallmethod)
		or (type(getnamecallmethod) == "function" and getnamecallmethod)
	local checkCallerFn = (env and type(env.checkcaller) == "function" and env.checkcaller)
		or (type(checkcaller) == "function" and checkcaller)

	if not hookFn or not getNamecall then
		warn("[SilentHK] hookmetamethod ou getnamecallmethod indisponivel.")
		return
	end

	hookInstalled = true
	oldNamecall = hookFn(game, "__namecall", function(self: Instance, ...: any)
		if inHook or not state.silentEnabled or not cachedPos or self ~= Workspace then
			return oldNamecall(self, ...)
		end
		if checkCallerFn and checkCallerFn() then
			return oldNamecall(self, ...)
		end

		inHook = true
		local method = getNamecall()
		local aimPos = cachedPos

		if method == "Raycast" then
			local args = { ... }
			if aimPos and typeof(args[1]) == "Vector3" then
				local orig: Vector3 = args[1]
				local mag = if typeof(args[2]) == "Vector3" then (args[2] :: Vector3).Magnitude else state.maxRange
				args[2] = (aimPos - orig).Unit * mag
				inHook = false
				return oldNamecall(self, table.unpack(args))
			end
		elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
			local args = { ... }
			if aimPos and typeof(args[1]) == "Ray" then
				local oldRay: Ray = args[1]
				args[1] = Ray.new(oldRay.Origin, (aimPos - oldRay.Origin).Unit * oldRay.Direction.Magnitude)
				inHook = false
				return oldNamecall(self, table.unpack(args))
			end
		end

		inHook = false
		return oldNamecall(self, ...)
	end)
end

local function makeRowButton(text: string, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
	b.TextColor3 = Color3.fromRGB(238, 242, 252)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Text = text
	b.Parent = panel
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = b
	b.MouseButton1Click:Connect(onClick)
	return b
end

local function makeStepRow(labelText: string, onMinus: () -> (), onPlus: () -> ()): TextLabel
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
	row.BorderSizePixel = 0
	row.Parent = panel
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 6)
	rc.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -76, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(238, 242, 252)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = labelText
	lbl.Parent = row

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.new(0, 30, 0, 22)
	minusBtn.Position = UDim2.new(1, -68, 0.5, -11)
	minusBtn.BackgroundColor3 = Color3.fromRGB(54, 60, 76)
	minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 13
	minusBtn.Text = "-"
	minusBtn.Parent = row
	local mc = Instance.new("UICorner")
	mc.CornerRadius = UDim.new(0, 5)
	mc.Parent = minusBtn
	minusBtn.MouseButton1Click:Connect(onMinus)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.new(0, 30, 0, 22)
	plusBtn.Position = UDim2.new(1, -34, 0.5, -11)
	plusBtn.BackgroundColor3 = Color3.fromRGB(42, 118, 86)
	plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 13
	plusBtn.Text = "+"
	plusBtn.Parent = row
	local pc = Instance.new("UICorner")
	pc.CornerRadius = UDim.new(0, 5)
	pc.Parent = plusBtn
	plusBtn.MouseButton1Click:Connect(onPlus)

	return lbl
end

local espRowBtn: TextButton
local wallRowBtn: TextButton
local teamRowBtn: TextButton
local fovLabel: TextLabel
local predRowBtn: TextButton
local partRowBtn: TextButton
local colorRowBtn: TextButton

local function syncLabels()
	local active = state.silentEnabled and state.fovEnabled
	toggleBtn.Text = if active then "FOV + HK: ATIVO" else "FOV + HK: OFF"
	toggleBtn.BackgroundColor3 = if active then Color3.fromRGB(36, 152, 96) else Color3.fromRGB(48, 54, 70)
	fovCircle.Visible = active
	fovStroke.Color = currentColor()

	espRowBtn.Text = "ESP: " .. (if state.espEnabled then "ON" else "OFF")
	wallRowBtn.Text = "WallCheck: " .. (if state.wallCheck then "ON" else "OFF")
	teamRowBtn.Text = "Ignorar Time: " .. (if state.ignoreTeam then "ON" else "OFF")
	fovLabel.Text = "FOV Raio: " .. tostring(state.fovRadius)
	predRowBtn.Text = "Prediction: " .. tostring(state.prediction) .. " (Toque +)"
	partRowBtn.Text = "Alvo: " .. state.targetPart
	colorRowBtn.Text = "Cor FOV/ESP: " .. currentColorName()
	colorRowBtn.BackgroundColor3 = currentColor():Lerp(Color3.fromRGB(22, 26, 36), 0.65)
end

espRowBtn = makeRowButton("ESP: OFF", function()
	state.espEnabled = not state.espEnabled
	refreshAllEsp()
	syncLabels()
end)

wallRowBtn = makeRowButton("WallCheck: ON", function()
	state.wallCheck = not state.wallCheck
	syncLabels()
end)

teamRowBtn = makeRowButton("Ignorar Time: OFF", function()
	state.ignoreTeam = not state.ignoreTeam
	refreshAllEsp()
	syncLabels()
end)

fovLabel = makeStepRow("FOV Raio: 260", function()
	state.fovRadius = math.max(state.fovMin, state.fovRadius - state.fovStep)
	syncLabels()
end, function()
	state.fovRadius = math.min(state.fovMax, state.fovRadius + state.fovStep)
	syncLabels()
end)

predRowBtn = makeRowButton("Prediction: 0.16", function()
	state.prediction = math.round((state.prediction + 0.04) * 100) / 100
	if state.prediction > 0.36 then
		state.prediction = 0.0
	end
	syncLabels()
end)

partRowBtn = makeRowButton("Alvo: Head", function()
	state.targetPart = if state.targetPart == "Head" then "HumanoidRootPart" else "Head"
	syncLabels()
end)

colorRowBtn = makeRowButton("Cor FOV/ESP: Verde", function()
	state.colorIndex = (state.colorIndex % #COLOR_PRESETS) + 1
	refreshAllEsp()
	syncLabels()
end)

local conns: { RBXScriptConnection } = {}
local clickLock = 0

table.insert(conns, toggleBtn.MouseButton1Click:Connect(function()
	local now = os.clock()
	if now - clickLock < 0.12 then
		return
	end
	clickLock = now
	local nextState = not (state.silentEnabled and state.fovEnabled)
	state.silentEnabled = nextState
	state.fovEnabled = nextState
	if not nextState then
		cachedPos = nil
	else
		installHKHook()
		scanTarget()
	end
	syncLabels()
end))

table.insert(conns, cfgBtn.MouseButton1Click:Connect(function()
	state.panelOpen = not state.panelOpen
	panel.Visible = state.panelOpen
end))

table.insert(conns, Players.PlayerAdded:Connect(function(plr: Player)
	table.insert(conns, plr.CharacterAdded:Connect(function()
		if state.espEnabled then
			task.delay(0.2, function()
				syncEspPlayer(plr)
			end)
		end
	end))
end))

for _, plr in ipairs(Players:GetPlayers()) do
	if plr ~= localPlayer then
		table.insert(conns, plr.CharacterAdded:Connect(function()
			if state.espEnabled then
				task.delay(0.2, function()
					syncEspPlayer(plr)
				end)
			end
		end))
	end
end

table.insert(conns, Players.PlayerRemoving:Connect(function(plr: Player)
	local hl = espMap[plr]
	if hl then
		hl:Destroy()
		espMap[plr] = nil
	end
end))

local dragging = false
local dragStart = Vector3.zero
local startPos = UDim2.new()

table.insert(conns, toggleBtn.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = toggleBtn.Position
	end
end))

table.insert(conns, UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end))

table.insert(conns, UserInputService.InputChanged:Connect(function(input: InputObject)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		toggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end))

table.insert(conns, RunService.RenderStepped:Connect(function()
	if state.silentEnabled then
		local now = os.clock()
		if now - lastScan >= 0.05 then
			lastScan = now
			scanTarget()
		end
	end
	if not fovCircle.Visible then
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local scale = cam.ViewportSize.Y / 720
	local diam = state.fovRadius * scale * 2
	fovCircle.Size = UDim2.fromOffset(diam, diam)
	fovCircle.Position = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
end))

syncLabels()
