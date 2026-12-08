local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = localPlayer:WaitForChild("PlayerGui")

local env = (typeof(getgenv) == "function" and getgenv()) or _G
if env.__THS_SEMI_ADMIN_STOP then
	pcall(env.__THS_SEMI_ADMIN_STOP)
end

local hasDrawing = (type(Drawing) == "table" and type(Drawing.new) == "function")

local function safeDrawingNew(drawType, props)
	if not hasDrawing then
		return nil
	end
	local ok, obj = pcall(function()
		local inst = Drawing.new(drawType)
		if props then
			for k, v in pairs(props) do
				inst[k] = v
			end
		end
		return inst
	end)
	return ok and obj or nil
end

local function safeDrawingHide(obj)
	if obj then
		pcall(function()
			obj.Visible = false
		end)
	end
end

local function safeDrawingRemove(obj)
	if obj then
		pcall(function()
			obj.Visible = false
			obj:Remove()
		end)
	end
end

-- 1. Carregamento Velvet UI com fallback garantido
local Velvet = nil
do
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/DexCodeSX/Velvet/main/Library.lua"))()
	end)
	if ok and type(lib) == "table" and type(lib.CreateWindow) == "function" then
		Velvet = lib
	end
end

if not Velvet then
	Velvet = {
		CreateWindow = function(_, opts)
			local gui = Instance.new("ScreenGui")
			gui.Name = "VelvetFallbackUI"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 20
			gui.Parent = playerGui

			local main = Instance.new("Frame")
			main.Size = UDim2.fromOffset(310, 360)
			main.Position = UDim2.fromOffset(20, 90)
			main.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
			main.BorderSizePixel = 0
			main.Active = true
			main.Draggable = true
			main.Parent = gui
			Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -16, 0, 28)
			titleLbl.Position = UDim2.fromOffset(8, 4)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = (opts and opts.Title) or "Semi-Admin"
			titleLbl.TextColor3 = Color3.fromRGB(245, 247, 255)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 14
			titleLbl.Parent = main

			local tabBar = Instance.new("Frame")
			tabBar.Size = UDim2.new(1, -16, 0, 26)
			tabBar.Position = UDim2.fromOffset(8, 34)
			tabBar.BackgroundTransparency = 1
			tabBar.Parent = main

			local tabLayout = Instance.new("UIListLayout")
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.Padding = UDim.new(0, 4)
			tabLayout.Parent = tabBar

			local pagesFolder = Instance.new("Frame")
			pagesFolder.Size = UDim2.new(1, -16, 1, -68)
			pagesFolder.Position = UDim2.fromOffset(8, 64)
			pagesFolder.BackgroundTransparency = 1
			pagesFolder.Parent = main

			local tabs = {}

			local function makeSection(parentScroll)
				local sec = Instance.new("Frame")
				sec.AutomaticSize = Enum.AutomaticSize.Y
				sec.Size = UDim2.new(1, -6, 0, 0)
				sec.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
				sec.BorderSizePixel = 0
				sec.Parent = parentScroll
				Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 6)

				local lay = Instance.new("UIListLayout")
				lay.Padding = UDim.new(0, 4)
				lay.Parent = sec

				local pad = Instance.new("UIPadding")
				pad.PaddingTop = UDim.new(0, 6)
				pad.PaddingBottom = UDim.new(0, 6)
				pad.PaddingLeft = UDim.new(0, 6)
				pad.PaddingRight = UDim.new(0, 6)
				pad.Parent = sec

				return {
					AddToggle = function(_, _, cfg)
						local stateVal = cfg.Default == true
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = stateVal and Color3.fromRGB(65, 95, 175) or Color3.fromRGB(38, 42, 54)
						btn.Text = (cfg.Text or "Toggle") .. ": " .. (stateVal and "ON" or "OFF")
						btn.TextColor3 = Color3.fromRGB(245, 247, 255)
						btn.Font = Enum.Font.GothamBold
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							stateVal = not stateVal
							btn.BackgroundColor3 = stateVal and Color3.fromRGB(65, 95, 175) or Color3.fromRGB(38, 42, 54)
							btn.Text = (cfg.Text or "Toggle") .. ": " .. (stateVal and "ON" or "OFF")
							if cfg.Callback then
								cfg.Callback(stateVal)
							end
						end)
					end,
					AddSlider = function(_, _, cfg)
						local cur = cfg.Default or cfg.Min or 20
						local minV = cfg.Min or 10
						local maxV = cfg.Max or 100
						local stepV = cfg.Step or 8
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
						btn.Text = (cfg.Text or "Valor") .. ": " .. tostring(cur) .. " (Toque p/ +" .. tostring(stepV) .. ")"
						btn.TextColor3 = Color3.fromRGB(220, 230, 255)
						btn.Font = Enum.Font.Gotham
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							cur += stepV
							if cur > maxV then
								cur = minV
							end
							btn.Text = (cfg.Text or "Valor") .. ": " .. tostring(cur) .. " (Toque p/ +" .. tostring(stepV) .. ")"
							if cfg.Callback then
								cfg.Callback(cur)
							end
						end)
					end,
					AddButton = function(_, cfg)
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = Color3.fromRGB(52, 58, 76)
						btn.Text = cfg.Text or "Botao"
						btn.TextColor3 = Color3.fromRGB(255, 255, 255)
						btn.Font = Enum.Font.GothamBold
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							if cfg.Callback then
								cfg.Callback()
							end
						end)
					end,
				}
			end

			return {
				AddTab = function(_, tabName)
					local scroll = Instance.new("ScrollingFrame")
					scroll.Size = UDim2.fromScale(1, 1)
					scroll.CanvasSize = UDim2.fromOffset(0, 520)
					scroll.ScrollBarThickness = 3
					scroll.BackgroundTransparency = 1
					scroll.Visible = (#tabs == 0)
					scroll.Parent = pagesFolder

					local sLay = Instance.new("UIListLayout")
					sLay.Padding = UDim.new(0, 6)
					sLay.Parent = scroll

					local tabBtn = Instance.new("TextButton")
					tabBtn.Size = UDim2.fromOffset(72, 24)
					tabBtn.BackgroundColor3 = (#tabs == 0) and Color3.fromRGB(75, 100, 180) or Color3.fromRGB(35, 39, 50)
					tabBtn.Text = tabName
					tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
					tabBtn.Font = Enum.Font.GothamBold
					tabBtn.TextSize = 11
					tabBtn.BorderSizePixel = 0
					tabBtn.Parent = tabBar

					table.insert(tabs, { btn = tabBtn, page = scroll })

					tabBtn.MouseButton1Click:Connect(function()
						for _, t in ipairs(tabs) do
							t.page.Visible = (t.page == scroll)
							t.btn.BackgroundColor3 = (t.btn == tabBtn) and Color3.fromRGB(75, 100, 180) or Color3.fromRGB(35, 39, 50)
						end
					end)

					return {
						AddSection = function()
							return makeSection(scroll)
						end,
					}
				end,
			}
		end,
	}
end

local function safeAddToggle(section, id, cfg)
	if not section or type(section.AddToggle) ~= "function" then
		return
	end
	pcall(function()
		section:AddToggle(id, cfg)
	end)
end

local function safeAddSlider(section, id, cfg)
	if not section or type(section.AddSlider) ~= "function" then
		return
	end
	pcall(function()
		section:AddSlider(id, cfg)
	end)
end

local function safeAddButton(section, cfg)
	if not section or type(section.AddButton) ~= "function" then
		return
	end
	pcall(function()
		section:AddButton(cfg)
	end)
end

-- 2. Configuracoes e estado geral
local TRAIL_STYLES = {
	"Passos MM2",
	"Linha Solida",
	"Pontilhado",
}

local LINE_ORIGINS = {
	"Baixo",
	"Meio",
	"Cima",
}

local BOX_STYLES = {
	"Cantos",
	"Cheia",
}

local LOCAL_TRAIL_COLOR = Color3.fromRGB(235, 165, 255)
local EXPOSED_GREEN_COLOR = Color3.fromRGB(45, 255, 110)
local DEFAULT_BOX_COLOR = Color3.fromRGB(225, 210, 255)
local DEFAULT_LINE_COLOR = Color3.fromRGB(165, 130, 255)
local BASE_GRAVITY = workspace.Gravity
local LOW_GRAVITY = 45

local DISTINCT_NEON_COLORS = {
	Color3.fromRGB(255, 45, 85),
	Color3.fromRGB(0, 255, 220),
	Color3.fromRGB(255, 230, 0),
	Color3.fromRGB(145, 75, 255),
	Color3.fromRGB(45, 255, 95),
	Color3.fromRGB(255, 125, 20),
	Color3.fromRGB(30, 145, 255),
	Color3.fromRGB(255, 55, 185),
	Color3.fromRGB(165, 255, 30),
	Color3.fromRGB(0, 205, 255),
	Color3.fromRGB(255, 80, 140),
	Color3.fromRGB(115, 255, 195),
	Color3.fromRGB(255, 185, 45),
	Color3.fromRGB(110, 95, 255),
	Color3.fromRGB(235, 255, 110),
	Color3.fromRGB(255, 55, 45),
	Color3.fromRGB(55, 255, 155),
	Color3.fromRGB(205, 85, 255),
	Color3.fromRGB(255, 150, 75),
	Color3.fromRGB(65, 195, 255),
	Color3.fromRGB(255, 105, 220),
	Color3.fromRGB(195, 255, 65),
	Color3.fromRGB(255, 95, 95),
	Color3.fromRGB(40, 235, 255),
	Color3.fromRGB(175, 125, 255),
	Color3.fromRGB(255, 210, 85),
	Color3.fromRGB(80, 255, 120),
	Color3.fromRGB(255, 70, 175),
	Color3.fromRGB(95, 165, 255),
	Color3.fromRGB(220, 255, 145),
	Color3.fromRGB(255, 105, 55),
	Color3.fromRGB(60, 255, 235),
	Color3.fromRGB(155, 80, 255),
	Color3.fromRGB(255, 240, 125),
}

local state = {
	flyArmed = false,
	flyActive = false,
	glideActive = false,
	hoverLockActive = false,
	hoverTargetY = nil,
	keepFlyingOnGround = false,

	powerButtonsFloatVisible = false,
	powerDialOpen = false,
	powerDialMode = "SPEED", -- "SPEED" ou "JUMP"
	speedPowerEnabled = false,
	speedPowerValue = 36,
	jumpPowerValue = 75,
	baseWalkSpeed = nil,
	baseJumpPower = nil,

	shiftLockEnabled = false,
	shiftLockFloatVisible = false,
	flySpeed = 32,
	glideFallSpeed = 1.6,
	flyVerticalAxis = 0, -- -1 (descer) ate +1 (subir) apenas no Fly

	noclipEnabled = false,
	invisibleEnabled = false,
	lowGravityEnabled = false,
	hitboxExpandEnabled = false,
	hitboxSize = 7,
	camFov = 70,

	trailEnabled = false,
	onlyLocalPlayer = false,
	styleIndex = 1,
	stepStride = 1.85,
	lineMinDist = 0.35,
	dotMinDist = 0.75,
	airStepMinDist = 0.35,
	footSideOffset = 0.42,
	tickInterval = 0.02,
	floorRayDist = 42.0,
	yOffset = -2.05,

	espEnabled = false,
	espBox2D = true,
	boxStyleIndex = 1,
	espLine = true,
	lineOriginIndex = 1,
	espName = true,
	espDistance = true,
	espExposedGreen = true,
	espAura = true,
	espMaxDistance = math.huge,
	espInterval = 0.02,

	spectateEnabled = false,
	spectateTarget = nil,
	spectateWindowOpen = false,
	spectateEnforceUntil = 0,
	searchFilter = "",

	freeCamEnabled = false,
	freeCamJoystickEnabled = true,
	freeCamJoyVector = Vector2.zero, -- X: direita/esquerda, Y: frente/tras
	freeCamVertHold = 0, -- -1 descer, +1 subir
	freeCamSpeed = 52,
	freeCamSensitivity = 0.0038,
	freeCamYaw = 0,
	freeCamPitch = 0,
	freeCamPos = nil,
	savedFreeCamWalkSpeed = nil,
	savedFreeCamJumpPower = nil,

	fpsMsWindowOpen = true,
}

local playerStates = {} -- [Player] = trailState
local espEntries = {} -- [Player] = drawing + highlight entry
local usedColorKeys = {} -- [string] = Player/string
local savedRootSizes = {} -- [BasePart] = Vector3
local connections = {}
local charHookConns = {}
local savedTransparency = {}
local thumbnailCache = {}
local rootTrailFolder = nil
local espAuraFolder = nil
local rayFilterDirty = true

local trailRayParams = RaycastParams.new()
trailRayParams.FilterType = Enum.RaycastFilterType.Exclude
trailRayParams.IgnoreWater = true

local visRayParams = RaycastParams.new()
visRayParams.FilterType = Enum.RaycastFilterType.Exclude
visRayParams.IgnoreWater = true

local lastTrailTick = 0
local lastEspTick = 0
local lastStatsTick = 0
local fpsFrames = 0
local fpsLastSample = os.clock()
local currentFps = 60
local smoothedMs = 16

local setFreeCamEnabled = nil
local refreshFreeCamVisual = nil
local freeCamMenuBtn = nil
local freeCamSpecBtn = nil

local function getTargetAnchorPos(target)
	if not target or target.Parent ~= Players then
		return nil
	end
	local char = target.Character
	if not char then
		return nil
	end
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	local okPivot, pivotCf = pcall(function()
		return char:GetPivot()
	end)
	if okPivot and typeof(pivotCf) == "CFrame" then
		return pivotCf.Position
	end
	return nil
end

local function applyFreeCamCharacterPause(active)
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if active then
		if hum then
			if state.savedFreeCamWalkSpeed == nil then
				state.savedFreeCamWalkSpeed = hum.WalkSpeed
			end
			if state.savedFreeCamJumpPower == nil then
				state.savedFreeCamJumpPower = hum.JumpPower
			end
			hum.WalkSpeed = 0
			hum.JumpPower = 0
		end
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	else
		if hum then
			if state.savedFreeCamWalkSpeed ~= nil then
				hum.WalkSpeed = state.savedFreeCamWalkSpeed
			elseif state.speedPowerEnabled then
				hum.WalkSpeed = state.speedPowerValue
			end
			if state.savedFreeCamJumpPower ~= nil then
				hum.JumpPower = state.savedFreeCamJumpPower
			end
		end
		state.savedFreeCamWalkSpeed = nil
		state.savedFreeCamJumpPower = nil
	end
end

local function setCharacterPhysicsLock(char, locked)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hum.Parent then
		return
	end
	if locked then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end)
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	else
		pcall(function()
			if hum:GetState() == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
		end)
	end
end

local function captureAndApplySpeedPower()
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if state.baseWalkSpeed == nil then
		state.baseWalkSpeed = hum.WalkSpeed
	end
	if state.speedPowerEnabled then
		hum.WalkSpeed = state.speedPowerValue
	elseif state.baseWalkSpeed ~= nil then
		hum.WalkSpeed = state.baseWalkSpeed
	end
end

local function applyJumpPowerToHumanoid(hum, boostImpulse)
	if not hum then
		return
	end
	if state.baseJumpPower == nil then
		state.baseJumpPower = hum.JumpPower
	end
	hum.UseJumpPower = true
	hum.JumpPower = state.jumpPowerValue
	if boostImpulse then
		local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
		if root then
			setCharacterPhysicsLock(hum.Parent, false)
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, state.jumpPowerValue, root.AssemblyLinearVelocity.Z)
		end
	end
end

local function applyGravityState()
	workspace.Gravity = if state.lowGravityEnabled then LOW_GRAVITY else BASE_GRAVITY
end

local function applyCameraFov()
	if camera then
		camera.FieldOfView = state.camFov
	end
end

local function restoreHitboxSizes()
	for part, origSize in pairs(savedRootSizes) do
		if part and part.Parent then
			pcall(function()
				part.Size = origSize
				part.CanCollide = false
			end)
		end
		savedRootSizes[part] = nil
	end
end

local function syncHitboxSizes()
	if not state.hitboxExpandEnabled then
		restoreHitboxSizes()
		return
	end

	local targetVec = Vector3.new(state.hitboxSize, state.hitboxSize, state.hitboxSize)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and plr.Character then
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				if savedRootSizes[root] == nil then
					savedRootSizes[root] = root.Size
				end
				pcall(function()
					root.Size = targetVec
					root.CanCollide = false
				end)
			end
		end
	end
end

local function triggerFastRespawn()
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum.Health = 0
			hum:ChangeState(Enum.HumanoidStateType.Dead)
		end)
	end
end

local function triggerServerRejoin()
	pcall(function()
		if game.JobId and game.JobId ~= "" then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
		else
			TeleportService:Teleport(game.PlaceId, localPlayer)
		end
	end)
end

-- 3. Botoes flutuantes FLY, PLANAR, PARADO, CHAO e Alavanca exclusiva do Fly
local flyFloatGui = Instance.new("ScreenGui")
flyFloatGui.Name = "SemiAdminFlyFloatGui"
flyFloatGui.ResetOnSpawn = false
flyFloatGui.DisplayOrder = 25
flyFloatGui.Enabled = false
flyFloatGui.Parent = playerGui

local flyFloatContainer = Instance.new("Frame")
flyFloatContainer.Size = UDim2.fromOffset(112, 184)
flyFloatContainer.Position = UDim2.new(0.79, -56, 0.26, -92)
flyFloatContainer.BackgroundTransparency = 1
flyFloatContainer.Active = true
flyFloatContainer.Draggable = true
flyFloatContainer.Parent = flyFloatGui

local flyFloatBtn = Instance.new("TextButton")
flyFloatBtn.Size = UDim2.fromOffset(112, 40)
flyFloatBtn.Position = UDim2.fromOffset(0, 0)
flyFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
flyFloatBtn.Text = "FLY"
flyFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyFloatBtn.Font = Enum.Font.GothamBlack
flyFloatBtn.TextSize = 13
flyFloatBtn.BorderSizePixel = 0
flyFloatBtn.AutoButtonColor = true
flyFloatBtn.Parent = flyFloatContainer
Instance.new("UICorner", flyFloatBtn).CornerRadius = UDim.new(0, 10)

local flyFloatStroke = Instance.new("UIStroke")
flyFloatStroke.Color = Color3.fromRGB(165, 215, 255)
flyFloatStroke.Thickness = 1.6
flyFloatStroke.Parent = flyFloatBtn

local glideFloatBtn = Instance.new("TextButton")
glideFloatBtn.Size = UDim2.fromOffset(112, 40)
glideFloatBtn.Position = UDim2.fromOffset(0, 46)
glideFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
glideFloatBtn.Text = "PLANAR"
glideFloatBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
glideFloatBtn.Font = Enum.Font.GothamBlack
glideFloatBtn.TextSize = 13
glideFloatBtn.BorderSizePixel = 0
glideFloatBtn.AutoButtonColor = true
glideFloatBtn.Parent = flyFloatContainer
Instance.new("UICorner", glideFloatBtn).CornerRadius = UDim.new(0, 10)

local glideFloatStroke = Instance.new("UIStroke")
glideFloatStroke.Color = Color3.fromRGB(115, 135, 175)
glideFloatStroke.Thickness = 1.4
glideFloatStroke.Parent = glideFloatBtn

local hoverFloatBtn = Instance.new("TextButton")
hoverFloatBtn.Size = UDim2.fromOffset(112, 40)
hoverFloatBtn.Position = UDim2.fromOffset(0, 92)
hoverFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
hoverFloatBtn.Text = "PARADO"
hoverFloatBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
hoverFloatBtn.Font = Enum.Font.GothamBlack
hoverFloatBtn.TextSize = 13
hoverFloatBtn.BorderSizePixel = 0
hoverFloatBtn.AutoButtonColor = true
hoverFloatBtn.Parent = flyFloatContainer
Instance.new("UICorner", hoverFloatBtn).CornerRadius = UDim.new(0, 10)

local hoverFloatStroke = Instance.new("UIStroke")
hoverFloatStroke.Color = Color3.fromRGB(115, 135, 175)
hoverFloatStroke.Thickness = 1.4
hoverFloatStroke.Parent = hoverFloatBtn

local keepGroundFloatBtn = Instance.new("TextButton")
keepGroundFloatBtn.Size = UDim2.fromOffset(112, 40)
keepGroundFloatBtn.Position = UDim2.fromOffset(0, 138)
keepGroundFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
keepGroundFloatBtn.Text = "CHAO: PARA"
keepGroundFloatBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
keepGroundFloatBtn.Font = Enum.Font.GothamBlack
keepGroundFloatBtn.TextSize = 11
keepGroundFloatBtn.BorderSizePixel = 0
keepGroundFloatBtn.AutoButtonColor = true
keepGroundFloatBtn.Parent = flyFloatContainer
Instance.new("UICorner", keepGroundFloatBtn).CornerRadius = UDim.new(0, 10)

local keepGroundFloatStroke = Instance.new("UIStroke")
keepGroundFloatStroke.Color = Color3.fromRGB(115, 135, 175)
keepGroundFloatStroke.Thickness = 1.4
keepGroundFloatStroke.Parent = keepGroundFloatBtn

-- Alavanca lateral exclusiva do Fly
local verticalStickPad = Instance.new("Frame")
verticalStickPad.Name = "VerticalFlyAnalogPad"
verticalStickPad.Size = UDim2.fromOffset(72, 134)
verticalStickPad.Position = UDim2.fromOffset(-82, 12)
verticalStickPad.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
verticalStickPad.BackgroundTransparency = 0.22
verticalStickPad.BorderSizePixel = 0
verticalStickPad.Active = true
verticalStickPad.Parent = flyFloatContainer
Instance.new("UICorner", verticalStickPad).CornerRadius = UDim.new(0, 16)

local verticalStickStroke = Instance.new("UIStroke")
verticalStickStroke.Color = Color3.fromRGB(95, 145, 235)
verticalStickStroke.Thickness = 1.5
verticalStickStroke.Parent = verticalStickPad

local upHintLbl = Instance.new("TextLabel")
upHintLbl.Size = UDim2.new(1, 0, 0, 16)
upHintLbl.Position = UDim2.fromOffset(0, 4)
upHintLbl.BackgroundTransparency = 1
upHintLbl.Text = "SUBIR"
upHintLbl.TextColor3 = Color3.fromRGB(165, 215, 255)
upHintLbl.Font = Enum.Font.GothamBold
upHintLbl.TextSize = 9
upHintLbl.Parent = verticalStickPad

local downHintLbl = Instance.new("TextLabel")
downHintLbl.Size = UDim2.new(1, 0, 0, 16)
downHintLbl.Position = UDim2.new(0, 0, 1, -20)
downHintLbl.BackgroundTransparency = 1
downHintLbl.Text = "DESCER"
downHintLbl.TextColor3 = Color3.fromRGB(165, 215, 255)
downHintLbl.Font = Enum.Font.GothamBold
downHintLbl.TextSize = 9
downHintLbl.Parent = verticalStickPad

local verticalThumb = Instance.new("TextButton")
verticalThumb.Name = "VerticalFlyThumb"
verticalThumb.Size = UDim2.fromOffset(42, 42)
verticalThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
verticalThumb.BackgroundColor3 = Color3.fromRGB(55, 130, 230)
verticalThumb.Text = "↕"
verticalThumb.TextColor3 = Color3.fromRGB(255, 255, 255)
verticalThumb.Font = Enum.Font.GothamBlack
verticalThumb.TextSize = 18
verticalThumb.BorderSizePixel = 0
verticalThumb.AutoButtonColor = false
verticalThumb.Parent = verticalStickPad
Instance.new("UICorner", verticalThumb).CornerRadius = UDim.new(1, 0)

-- Botao flutuante sempre disponivel para ligar/desligar Camera Livre + controles quando ativa
local freeCamMasterGui = Instance.new("ScreenGui")
freeCamMasterGui.Name = "SemiAdminFreeCamMasterGui"
freeCamMasterGui.ResetOnSpawn = false
freeCamMasterGui.DisplayOrder = 27
freeCamMasterGui.Enabled = true
freeCamMasterGui.Parent = playerGui

local freeCamToggleFloatBtn = Instance.new("TextButton")
freeCamToggleFloatBtn.Name = "FreeCamMasterToggleBtn"
freeCamToggleFloatBtn.Size = UDim2.fromOffset(124, 38)
freeCamToggleFloatBtn.Position = UDim2.new(0.79, -62, 0.14, -19)
freeCamToggleFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
freeCamToggleFloatBtn.Text = "CAM LIVRE: OFF"
freeCamToggleFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamToggleFloatBtn.Font = Enum.Font.GothamBlack
freeCamToggleFloatBtn.TextSize = 11
freeCamToggleFloatBtn.BorderSizePixel = 0
freeCamToggleFloatBtn.Active = true
freeCamToggleFloatBtn.Draggable = true
freeCamToggleFloatBtn.Parent = freeCamMasterGui
Instance.new("UICorner", freeCamToggleFloatBtn).CornerRadius = UDim.new(0, 10)

local freeCamToggleFloatStroke = Instance.new("UIStroke")
freeCamToggleFloatStroke.Color = Color3.fromRGB(150, 190, 255)
freeCamToggleFloatStroke.Thickness = 1.5
freeCamToggleFloatStroke.Parent = freeCamToggleFloatBtn

local freeCamJoyToggleBtn = Instance.new("TextButton")
freeCamJoyToggleBtn.Name = "FreeCamJoystickToggleBtn"
freeCamJoyToggleBtn.Size = UDim2.fromOffset(124, 36)
freeCamJoyToggleBtn.Position = UDim2.new(0.22, -62, 0.50, -18)
freeCamJoyToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
freeCamJoyToggleBtn.Text = "FC JOY: ON"
freeCamJoyToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamJoyToggleBtn.Font = Enum.Font.GothamBlack
freeCamJoyToggleBtn.TextSize = 11
freeCamJoyToggleBtn.BorderSizePixel = 0
freeCamJoyToggleBtn.Active = true
freeCamJoyToggleBtn.Draggable = true
freeCamJoyToggleBtn.Visible = false
freeCamJoyToggleBtn.Parent = freeCamMasterGui
Instance.new("UICorner", freeCamJoyToggleBtn).CornerRadius = UDim.new(0, 10)

local freeCamJoyToggleStroke = Instance.new("UIStroke")
freeCamJoyToggleStroke.Color = Color3.fromRGB(165, 255, 225)
freeCamJoyToggleStroke.Thickness = 1.5
freeCamJoyToggleStroke.Parent = freeCamJoyToggleBtn

local freeCamJoyPad = Instance.new("Frame")
freeCamJoyPad.Name = "FreeCamVirtualJoystickPad"
freeCamJoyPad.Size = UDim2.fromOffset(108, 108)
freeCamJoyPad.Position = UDim2.new(0.22, -54, 0.67, -54)
freeCamJoyPad.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
freeCamJoyPad.BackgroundTransparency = 0.22
freeCamJoyPad.BorderSizePixel = 0
freeCamJoyPad.Active = true
freeCamJoyPad.Visible = false
freeCamJoyPad.Parent = freeCamMasterGui
Instance.new("UICorner", freeCamJoyPad).CornerRadius = UDim.new(1, 0)

local freeCamJoyPadStroke = Instance.new("UIStroke")
freeCamJoyPadStroke.Color = Color3.fromRGB(70, 215, 165)
freeCamJoyPadStroke.Thickness = 1.6
freeCamJoyPadStroke.Parent = freeCamJoyPad

local freeCamJoyThumb = Instance.new("TextButton")
freeCamJoyThumb.Name = "FreeCamVirtualJoystickThumb"
freeCamJoyThumb.Size = UDim2.fromOffset(42, 42)
freeCamJoyThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
freeCamJoyThumb.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
freeCamJoyThumb.Text = "CAM"
freeCamJoyThumb.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamJoyThumb.Font = Enum.Font.GothamBlack
freeCamJoyThumb.TextSize = 10
freeCamJoyThumb.BorderSizePixel = 0
freeCamJoyThumb.AutoButtonColor = false
freeCamJoyThumb.Parent = freeCamJoyPad
Instance.new("UICorner", freeCamJoyThumb).CornerRadius = UDim.new(1, 0)

local freeCamUpBtn = Instance.new("TextButton")
freeCamUpBtn.Size = UDim2.fromOffset(44, 34)
freeCamUpBtn.Position = UDim2.new(0.22, 62, 0.63, -17)
freeCamUpBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
freeCamUpBtn.Text = "+Y"
freeCamUpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamUpBtn.Font = Enum.Font.GothamBlack
freeCamUpBtn.TextSize = 12
freeCamUpBtn.BorderSizePixel = 0
freeCamUpBtn.Visible = false
freeCamUpBtn.Parent = freeCamMasterGui
Instance.new("UICorner", freeCamUpBtn).CornerRadius = UDim.new(0, 8)

local freeCamDownBtn = Instance.new("TextButton")
freeCamDownBtn.Size = UDim2.fromOffset(44, 34)
freeCamDownBtn.Position = UDim2.new(0.22, 62, 0.72, -17)
freeCamDownBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
freeCamDownBtn.Text = "-Y"
freeCamDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamDownBtn.Font = Enum.Font.GothamBlack
freeCamDownBtn.TextSize = 12
freeCamDownBtn.BorderSizePixel = 0
freeCamDownBtn.Visible = false
freeCamDownBtn.Parent = freeCamMasterGui
Instance.new("UICorner", freeCamDownBtn).CornerRadius = UDim.new(0, 8)

-- Botoes flutuantes proprios de SPEED, PULAR e Botao Redondo proprio (ciclo: SPEED -> JUMP -> SOME -> SPEED -> JUMP -> SOME)
local powerButtonsGui = Instance.new("ScreenGui")
powerButtonsGui.Name = "SemiAdminPowerButtonsGui"
powerButtonsGui.ResetOnSpawn = false
powerButtonsGui.DisplayOrder = 26
powerButtonsGui.Enabled = false
powerButtonsGui.Parent = playerGui

local speedFloatBtn = Instance.new("TextButton")
speedFloatBtn.Name = "SpeedFloatButton"
speedFloatBtn.Size = UDim2.fromOffset(124, 38)
speedFloatBtn.Position = UDim2.new(0.79, -62, 0.56, -19)
speedFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
speedFloatBtn.Text = "ATIVAR SPEED"
speedFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedFloatBtn.Font = Enum.Font.GothamBlack
speedFloatBtn.TextSize = 11
speedFloatBtn.BorderSizePixel = 0
speedFloatBtn.Active = true
speedFloatBtn.Draggable = true
speedFloatBtn.Parent = powerButtonsGui
Instance.new("UICorner", speedFloatBtn).CornerRadius = UDim.new(0, 10)

local speedFloatStroke = Instance.new("UIStroke")
speedFloatStroke.Color = Color3.fromRGB(155, 255, 215)
speedFloatStroke.Thickness = 1.5
speedFloatStroke.Parent = speedFloatBtn

local jumpFloatBtn = Instance.new("TextButton")
jumpFloatBtn.Name = "JumpFloatButton"
jumpFloatBtn.Size = UDim2.fromOffset(124, 38)
jumpFloatBtn.Position = UDim2.new(0.79, -62, 0.65, -19)
jumpFloatBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
jumpFloatBtn.Text = "PULAR"
jumpFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpFloatBtn.Font = Enum.Font.GothamBlack
jumpFloatBtn.TextSize = 12
jumpFloatBtn.BorderSizePixel = 0
jumpFloatBtn.Active = true
jumpFloatBtn.Draggable = true
jumpFloatBtn.Parent = powerButtonsGui
Instance.new("UICorner", jumpFloatBtn).CornerRadius = UDim.new(0, 10)

local jumpFloatStroke = Instance.new("UIStroke")
jumpFloatStroke.Color = Color3.fromRGB(215, 190, 255)
jumpFloatStroke.Thickness = 1.5
jumpFloatStroke.Parent = jumpFloatBtn

local powerRoundBtn = Instance.new("TextButton")
powerRoundBtn.Name = "SpeedJumpRoundButton"
powerRoundBtn.Size = UDim2.fromOffset(48, 48)
powerRoundBtn.Position = UDim2.new(0.79, -116, 0.60, -24)
powerRoundBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
powerRoundBtn.Text = "SPD"
powerRoundBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
powerRoundBtn.Font = Enum.Font.GothamBlack
powerRoundBtn.TextSize = 11
powerRoundBtn.BorderSizePixel = 0
powerRoundBtn.Active = true
powerRoundBtn.Draggable = true
powerRoundBtn.Parent = powerButtonsGui
Instance.new("UICorner", powerRoundBtn).CornerRadius = UDim.new(1, 0)

local powerRoundStroke = Instance.new("UIStroke")
powerRoundStroke.Color = Color3.fromRGB(185, 255, 230)
powerRoundStroke.Thickness = 2
powerRoundStroke.Parent = powerRoundBtn

-- Alavanca propria de Speed e Jump (independente do Fly)
local powerStickPad = Instance.new("Frame")
powerStickPad.Name = "SpeedJumpOwnAnalogPad"
powerStickPad.Size = UDim2.fromOffset(72, 134)
powerStickPad.Position = UDim2.new(0.79, -196, 0.60, -67)
powerStickPad.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
powerStickPad.BackgroundTransparency = 0.22
powerStickPad.BorderSizePixel = 0
powerStickPad.Active = true
powerStickPad.Draggable = true
powerStickPad.Visible = false
powerStickPad.Parent = powerButtonsGui
Instance.new("UICorner", powerStickPad).CornerRadius = UDim.new(0, 16)

local powerStickStroke = Instance.new("UIStroke")
powerStickStroke.Color = Color3.fromRGB(70, 215, 165)
powerStickStroke.Thickness = 1.6
powerStickStroke.Parent = powerStickPad

local powerUpHintLbl = Instance.new("TextLabel")
powerUpHintLbl.Size = UDim2.new(1, 0, 0, 16)
powerUpHintLbl.Position = UDim2.fromOffset(0, 4)
powerUpHintLbl.BackgroundTransparency = 1
powerUpHintLbl.Text = "MAIS SPD"
powerUpHintLbl.TextColor3 = Color3.fromRGB(165, 255, 225)
powerUpHintLbl.Font = Enum.Font.GothamBold
powerUpHintLbl.TextSize = 9
powerUpHintLbl.Parent = powerStickPad

local powerDownHintLbl = Instance.new("TextLabel")
powerDownHintLbl.Size = UDim2.new(1, 0, 0, 16)
powerDownHintLbl.Position = UDim2.new(0, 0, 1, -20)
powerDownHintLbl.BackgroundTransparency = 1
powerDownHintLbl.Text = "MENOS SPD"
powerDownHintLbl.TextColor3 = Color3.fromRGB(165, 255, 225)
powerDownHintLbl.Font = Enum.Font.GothamBold
powerDownHintLbl.TextSize = 9
powerDownHintLbl.Parent = powerStickPad

local powerThumb = Instance.new("TextButton")
powerThumb.Name = "SpeedJumpOwnThumb"
powerThumb.Size = UDim2.fromOffset(42, 42)
powerThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
powerThumb.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
powerThumb.Text = tostring(state.speedPowerValue)
powerThumb.TextColor3 = Color3.fromRGB(255, 255, 255)
powerThumb.Font = Enum.Font.GothamBlack
powerThumb.TextSize = 12
powerThumb.BorderSizePixel = 0
powerThumb.AutoButtonColor = false
powerThumb.Parent = powerStickPad
Instance.new("UICorner", powerThumb).CornerRadius = UDim.new(1, 0)

-- Botao flutuante separado do Shift Lock
local shiftLockFloatGui = Instance.new("ScreenGui")
shiftLockFloatGui.Name = "SemiAdminShiftLockFloatGui"
shiftLockFloatGui.ResetOnSpawn = false
shiftLockFloatGui.DisplayOrder = 26
shiftLockFloatGui.Enabled = false
shiftLockFloatGui.Parent = playerGui

local shiftLockFloatBtn = Instance.new("TextButton")
shiftLockFloatBtn.Name = "ShiftLockFloatButton"
shiftLockFloatBtn.Size = UDim2.fromOffset(112, 38)
shiftLockFloatBtn.Position = UDim2.new(0.79, -56, 0.47, -19)
shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
shiftLockFloatBtn.Text = "SHIFT LOCK: OFF"
shiftLockFloatBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
shiftLockFloatBtn.Font = Enum.Font.GothamBlack
shiftLockFloatBtn.TextSize = 11
shiftLockFloatBtn.BorderSizePixel = 0
shiftLockFloatBtn.Active = true
shiftLockFloatBtn.Draggable = true
shiftLockFloatBtn.Parent = shiftLockFloatGui
Instance.new("UICorner", shiftLockFloatBtn).CornerRadius = UDim.new(0, 10)

local shiftLockFloatStroke = Instance.new("UIStroke")
shiftLockFloatStroke.Color = Color3.fromRGB(115, 135, 175)
shiftLockFloatStroke.Thickness = 1.5
shiftLockFloatStroke.Parent = shiftLockFloatBtn

local function refreshShiftLockFloatVisual()
	shiftLockFloatGui.Enabled = state.shiftLockFloatVisible
	if state.shiftLockEnabled then
		shiftLockFloatBtn.Text = "SHIFT LOCK: ON"
		shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(55, 145, 235)
		shiftLockFloatStroke.Color = Color3.fromRGB(175, 220, 255)
	else
		shiftLockFloatBtn.Text = "SHIFT LOCK: OFF"
		shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		shiftLockFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end
end

shiftLockFloatBtn.MouseButton1Click:Connect(function()
	state.shiftLockEnabled = not state.shiftLockEnabled
	refreshShiftLockFloatVisual()
end)

local activeFlyVerticalInput = nil
local activePowerInput = nil
local activeFreeCamJoyInput = nil
local activeFreeCamLookInput = nil
local maxVerticalOffset = 38
local maxFreeCamJoyOffset = 33

local function resetFreeCamJoystick()
	activeFreeCamJoyInput = nil
	state.freeCamJoyVector = Vector2.zero
	freeCamJoyThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
end

local function updateFreeCamJoystickFromScreenPos(screenPos)
	local padPos = freeCamJoyPad.AbsolutePosition
	local padSize = freeCamJoyPad.AbsoluteSize
	if padSize.X <= 1 or padSize.Y <= 1 then
		return
	end
	local center = padPos + (padSize * 0.5)
	local rawDelta = Vector2.new(screenPos.X - center.X, screenPos.Y - center.Y)
	local dist = rawDelta.Magnitude
	local clampedDelta = if dist > maxFreeCamJoyOffset and dist > 0.001 then (rawDelta.Unit * maxFreeCamJoyOffset) else rawDelta

	freeCamJoyThumb.Position = UDim2.new(0.5, clampedDelta.X - 21, 0.5, clampedDelta.Y - 21)
	state.freeCamJoyVector = Vector2.new(
		clampedDelta.X / maxFreeCamJoyOffset,
		-clampedDelta.Y / maxFreeCamJoyOffset
	)
end

freeCamToggleFloatBtn.MouseButton1Click:Connect(function()
	if setFreeCamEnabled then
		setFreeCamEnabled(not state.freeCamEnabled)
	end
end)

freeCamJoyToggleBtn.MouseButton1Click:Connect(function()
	state.freeCamJoystickEnabled = not state.freeCamJoystickEnabled
	if not state.freeCamJoystickEnabled then
		resetFreeCamJoystick()
	end
	if refreshFreeCamVisual then
		refreshFreeCamVisual()
	end
end)

freeCamJoyThumb.InputBegan:Connect(function(input)
	if not state.freeCamEnabled or not state.freeCamJoystickEnabled then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		activeFreeCamJoyInput = input
		updateFreeCamJoystickFromScreenPos(input.Position)
	end
end)

freeCamJoyPad.InputBegan:Connect(function(input)
	if not state.freeCamEnabled or not state.freeCamJoystickEnabled then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		activeFreeCamJoyInput = input
		updateFreeCamJoystickFromScreenPos(input.Position)
	end
end)

freeCamUpBtn.MouseButton1Down:Connect(function()
	state.freeCamVertHold = 1
end)
freeCamUpBtn.MouseButton1Up:Connect(function()
	if state.freeCamVertHold == 1 then
		state.freeCamVertHold = 0
	end
end)
freeCamUpBtn.MouseLeave:Connect(function()
	if state.freeCamVertHold == 1 then
		state.freeCamVertHold = 0
	end
end)

freeCamDownBtn.MouseButton1Down:Connect(function()
	state.freeCamVertHold = -1
end)
freeCamDownBtn.MouseButton1Up:Connect(function()
	if state.freeCamVertHold == -1 then
		state.freeCamVertHold = 0
	end
end)
freeCamDownBtn.MouseLeave:Connect(function()
	if state.freeCamVertHold == -1 then
		state.freeCamVertHold = 0
	end
end)

local function resetFlyVerticalAnalog()
	activeFlyVerticalInput = nil
	state.flyVerticalAxis = 0
	verticalThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
end

local function resetPowerAnalogThumb()
	activePowerInput = nil
	powerThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
end

local function refreshPowerRoundVisual()
	powerStickPad.Visible = state.powerButtonsFloatVisible and state.powerDialOpen

	if not state.powerDialOpen then
		powerRoundBtn.Text = "OFF"
		powerRoundBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 74)
		powerRoundStroke.Color = Color3.fromRGB(150, 165, 195)
		return
	end

	if state.powerDialMode == "SPEED" then
		powerUpHintLbl.Text = "MAIS SPD"
		powerDownHintLbl.Text = "MENOS SPD"
		powerThumb.Text = tostring(state.speedPowerValue)
		powerThumb.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		powerStickStroke.Color = Color3.fromRGB(70, 215, 165)

		powerRoundBtn.Text = "SPD"
		powerRoundBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		powerRoundStroke.Color = Color3.fromRGB(185, 255, 230)
	else
		powerUpHintLbl.Text = "MAIS JUMP"
		powerDownHintLbl.Text = "MENOS JUMP"
		powerThumb.Text = tostring(state.jumpPowerValue)
		powerThumb.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		powerStickStroke.Color = Color3.fromRGB(175, 135, 255)

		powerRoundBtn.Text = "JMP"
		powerRoundBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		powerRoundStroke.Color = Color3.fromRGB(225, 200, 255)
	end
end

local function refreshFlyFloatVisual()
	flyFloatGui.Enabled = state.flyArmed
	powerButtonsGui.Enabled = state.powerButtonsFloatVisible

	if state.flyActive then
		flyFloatBtn.Text = "UNFLY"
		flyFloatBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 75)
		flyFloatStroke.Color = Color3.fromRGB(255, 175, 180)
	else
		flyFloatBtn.Text = "FLY"
		flyFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
		flyFloatStroke.Color = Color3.fromRGB(165, 215, 255)
	end

	if state.glideActive then
		glideFloatBtn.Text = "PLANANDO"
		glideFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		glideFloatStroke.Color = Color3.fromRGB(155, 255, 215)
	else
		glideFloatBtn.Text = "PLANAR"
		glideFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		glideFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	if state.hoverLockActive then
		hoverFloatBtn.Text = "PARADO: ON"
		hoverFloatBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		hoverFloatStroke.Color = Color3.fromRGB(215, 190, 255)
	else
		hoverFloatBtn.Text = "PARADO"
		hoverFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		hoverFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	if state.keepFlyingOnGround then
		keepGroundFloatBtn.Text = "CHAO: VOANDO"
		keepGroundFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
		keepGroundFloatStroke.Color = Color3.fromRGB(165, 215, 255)
	else
		keepGroundFloatBtn.Text = "CHAO: PARA"
		keepGroundFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		keepGroundFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	verticalStickPad.Visible = state.flyArmed and state.flyActive and (not state.glideActive)

	if state.speedPowerEnabled then
		speedFloatBtn.Text = "DESATIVAR SPEED (" .. tostring(state.speedPowerValue) .. ")"
		speedFloatBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 75)
		speedFloatStroke.Color = Color3.fromRGB(255, 175, 180)
	else
		speedFloatBtn.Text = "ATIVAR SPEED (" .. tostring(state.speedPowerValue) .. ")"
		speedFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		speedFloatStroke.Color = Color3.fromRGB(155, 255, 215)
	end

	jumpFloatBtn.Text = "PULAR (" .. tostring(state.jumpPowerValue) .. ")"

	refreshPowerRoundVisual()
end

-- Ciclo exato: SPEED -> JUMP -> SOME -> SPEED -> JUMP -> SOME
local lastPowerRoundClick = 0
local function onPowerRoundButtonPressed()
	local now = os.clock()
	if (now - lastPowerRoundClick) < 0.14 then
		return
	end
	lastPowerRoundClick = now
	resetPowerAnalogThumb()

	if not state.powerDialOpen then
		state.powerDialMode = "SPEED"
		state.powerDialOpen = true
	elseif state.powerDialMode == "SPEED" then
		state.powerDialMode = "JUMP"
		state.powerDialOpen = true
	else
		state.powerDialOpen = false
		state.powerDialMode = "SPEED"
	end

	refreshFlyFloatVisual()
end

powerRoundBtn.MouseButton1Click:Connect(onPowerRoundButtonPressed)
powerRoundBtn.Activated:Connect(onPowerRoundButtonPressed)

local lastSpeedBtnClick = 0
local function onSpeedFloatButtonPressed()
	local now = os.clock()
	if (now - lastSpeedBtnClick) < 0.14 then
		return
	end
	lastSpeedBtnClick = now
	state.speedPowerEnabled = not state.speedPowerEnabled
	captureAndApplySpeedPower()
	refreshFlyFloatVisual()
end

local lastJumpBtnClick = 0
local function onJumpFloatButtonPressed()
	local now = os.clock()
	if (now - lastJumpBtnClick) < 0.14 then
		return
	end
	lastJumpBtnClick = now
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		applyJumpPowerToHumanoid(hum, true)
	end
	refreshFlyFloatVisual()
end

speedFloatBtn.MouseButton1Click:Connect(onSpeedFloatButtonPressed)
speedFloatBtn.Activated:Connect(onSpeedFloatButtonPressed)
jumpFloatBtn.MouseButton1Click:Connect(onJumpFloatButtonPressed)
jumpFloatBtn.Activated:Connect(onJumpFloatButtonPressed)

local function updateFlyVerticalAnalogFromY(screenY)
	local padTop = verticalStickPad.AbsolutePosition.Y
	local padHeight = verticalStickPad.AbsoluteSize.Y
	if padHeight <= 1 then
		return
	end
	local centerY = padTop + (padHeight * 0.5)
	local deltaY = math.clamp(screenY - centerY, -maxVerticalOffset, maxVerticalOffset)
	state.flyVerticalAxis = -deltaY / maxVerticalOffset
	verticalThumb.Position = UDim2.new(0.5, -21, 0.5, deltaY - 21)
end

local function beginFlyVerticalDrag(input)
	if not state.flyArmed then
		return
	end
	if not state.flyActive then
		state.flyActive = true
	end
	if state.glideActive then
		state.glideActive = false
	end
	local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and state.hoverLockActive and state.hoverTargetY == nil then
		state.hoverTargetY = root.Position.Y
	end
	activeFlyVerticalInput = input
	updateFlyVerticalAnalogFromY(input.Position.Y)
	refreshFlyFloatVisual()
end

verticalThumb.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginFlyVerticalDrag(input)
	end
end)

verticalStickPad.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginFlyVerticalDrag(input)
	end
end)

local function updatePowerAnalogFromY(screenY)
	local padTop = powerStickPad.AbsolutePosition.Y
	local padHeight = powerStickPad.AbsoluteSize.Y
	if padHeight <= 1 then
		return
	end
	local centerY = padTop + (padHeight * 0.5)
	local deltaY = math.clamp(screenY - centerY, -maxVerticalOffset, maxVerticalOffset)
	local norm = -deltaY / maxVerticalOffset
	powerThumb.Position = UDim2.new(0.5, -21, 0.5, deltaY - 21)

	if state.powerDialMode == "SPEED" then
		state.speedPowerValue = math.clamp(math.round(45 + norm * 45), 16, 120)
		if state.speedPowerEnabled then
			captureAndApplySpeedPower()
		end
	else
		state.jumpPowerValue = math.clamp(math.round(80 + norm * 80), 35, 220)
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			applyJumpPowerToHumanoid(hum, false)
		end
	end
	refreshFlyFloatVisual()
end

local function beginPowerDrag(input)
	if not state.powerDialOpen then
		return
	end
	activePowerInput = input
	updatePowerAnalogFromY(input.Position.Y)
end

powerThumb.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginPowerDrag(input)
	end
end)

powerStickPad.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		beginPowerDrag(input)
	end
end)

table.insert(connections, UserInputService.InputBegan:Connect(function(input)
	if state.freeCamEnabled and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		if activeFreeCamJoyInput == nil and activeFreeCamLookInput == nil then
			activeFreeCamLookInput = input
		end
	end
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		if activeFlyVerticalInput and input == activeFlyVerticalInput then
			updateFlyVerticalAnalogFromY(input.Position.Y)
		end
		if activePowerInput and input == activePowerInput then
			updatePowerAnalogFromY(input.Position.Y)
		end
		if activeFreeCamJoyInput and input == activeFreeCamJoyInput then
			updateFreeCamJoystickFromScreenPos(input.Position)
		elseif state.freeCamEnabled and (not activeFreeCamJoyInput or input ~= activeFreeCamJoyInput) then
			if activeFreeCamLookInput == nil then
				activeFreeCamLookInput = input
			end
			if input == activeFreeCamLookInput then
				local delta = input.Delta
				state.freeCamYaw -= delta.X * state.freeCamSensitivity
				state.freeCamPitch = math.clamp(state.freeCamPitch - delta.Y * state.freeCamSensitivity, math.rad(-85), math.rad(85))
			end
		end
	end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if activeFlyVerticalInput and input == activeFlyVerticalInput then
		resetFlyVerticalAnalog()
	end
	if activePowerInput and input == activePowerInput then
		resetPowerAnalogThumb()
	end
	if activeFreeCamJoyInput and input == activeFreeCamJoyInput then
		resetFreeCamJoystick()
	end
	if activeFreeCamLookInput and input == activeFreeCamLookInput then
		activeFreeCamLookInput = nil
	end
end))

local function setFlyFlightState(active)
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not state.flyArmed then
		state.flyActive = false
		state.glideActive = false
		state.hoverLockActive = false
		state.hoverTargetY = nil
		resetFlyVerticalAnalog()
		setCharacterPhysicsLock(char, false)
		refreshFlyFloatVisual()
		return
	end

	state.flyActive = active
	if not active then
		state.glideActive = false
		state.hoverLockActive = false
		state.hoverTargetY = nil
		resetFlyVerticalAnalog()
		setCharacterPhysicsLock(char, false)
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	else
		if root and state.hoverLockActive then
			state.hoverTargetY = root.Position.Y
		end
		if not state.glideActive then
			setCharacterPhysicsLock(char, true)
		end
	end
	refreshFlyFloatVisual()
end

local function setGlideState(enabled)
	local char = localPlayer.Character
	if not state.flyArmed then
		state.glideActive = false
		refreshFlyFloatVisual()
		return
	end
	state.glideActive = enabled
	if enabled then
		state.flyActive = true
		state.hoverLockActive = false
		state.hoverTargetY = nil
		resetFlyVerticalAnalog()
		setCharacterPhysicsLock(char, false)
	elseif state.flyActive then
		setCharacterPhysicsLock(char, true)
	end
	refreshFlyFloatVisual()
end

local function setHoverLockState(enabled)
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not state.flyArmed then
		state.hoverLockActive = false
		state.hoverTargetY = nil
		refreshFlyFloatVisual()
		return
	end

	state.hoverLockActive = enabled
	if enabled then
		state.flyActive = true
		state.glideActive = false
		state.hoverTargetY = if root then root.Position.Y else state.hoverTargetY
		setCharacterPhysicsLock(char, true)
	else
		state.hoverTargetY = nil
	end
	refreshFlyFloatVisual()
end

local function disarmFly()
	local char = localPlayer.Character
	state.flyArmed = false
	state.flyActive = false
	state.glideActive = false
	state.hoverLockActive = false
	state.hoverTargetY = nil
	resetFlyVerticalAnalog()
	setCharacterPhysicsLock(char, false)
	refreshFlyFloatVisual()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local lastFlyBtnClick = 0
local function onFlyFloatButtonPressed()
	if not state.flyArmed then
		return
	end
	local now = os.clock()
	if (now - lastFlyBtnClick) < 0.14 then
		return
	end
	lastFlyBtnClick = now
	setFlyFlightState(not state.flyActive)
end

local lastGlideBtnClick = 0
local function onGlideFloatButtonPressed()
	if not state.flyArmed then
		return
	end
	local now = os.clock()
	if (now - lastGlideBtnClick) < 0.14 then
		return
	end
	lastGlideBtnClick = now
	setGlideState(not state.glideActive)
end

local lastHoverBtnClick = 0
local function onHoverFloatButtonPressed()
	if not state.flyArmed then
		return
	end
	local now = os.clock()
	if (now - lastHoverBtnClick) < 0.14 then
		return
	end
	lastHoverBtnClick = now
	setHoverLockState(not state.hoverLockActive)
end

local lastKeepGroundBtnClick = 0
local function onKeepGroundFloatButtonPressed()
	if not state.flyArmed then
		return
	end
	local now = os.clock()
	if (now - lastKeepGroundBtnClick) < 0.14 then
		return
	end
	lastKeepGroundBtnClick = now
	state.keepFlyingOnGround = not state.keepFlyingOnGround
	refreshFlyFloatVisual()
end

flyFloatBtn.MouseButton1Click:Connect(onFlyFloatButtonPressed)
flyFloatBtn.Activated:Connect(onFlyFloatButtonPressed)
glideFloatBtn.MouseButton1Click:Connect(onGlideFloatButtonPressed)
glideFloatBtn.Activated:Connect(onGlideFloatButtonPressed)
hoverFloatBtn.MouseButton1Click:Connect(onHoverFloatButtonPressed)
hoverFloatBtn.Activated:Connect(onHoverFloatButtonPressed)
keepGroundFloatBtn.MouseButton1Click:Connect(onKeepGroundFloatButtonPressed)
keepGroundFloatBtn.Activated:Connect(onKeepGroundFloatButtonPressed)

local function bindLocalCharacterFly(char)
	for _, c in ipairs(charHookConns) do
		c:Disconnect()
	end
	table.clear(charHookConns)

	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 6)
	if hum and hum:IsA("Humanoid") then
		state.baseWalkSpeed = hum.WalkSpeed
		state.baseJumpPower = hum.JumpPower
		if state.speedPowerEnabled then
			hum.WalkSpeed = state.speedPowerValue
		end
		if not state.freeCamEnabled then
			hum.AutoRotate = true
		end
		table.insert(charHookConns, hum.Died:Connect(function()
			state.flyActive = false
			state.glideActive = false
			state.hoverLockActive = false
			state.hoverTargetY = nil
			resetFlyVerticalAnalog()
			refreshFlyFloatVisual()
		end))
	end
end

local function alignCharacterToCameraYaw(root, hum)
	if not root or not root.Parent then
		return
	end
	if hum and not hum.AutoRotate then
		hum.AutoRotate = true
	end
	local look = camera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude > 0.001 then
		local pos = root.Position
		root.CFrame = CFrame.lookAt(pos, pos + flatLook.Unit)
	end
end

-- 4. Cores e filtros de Raycast
local function colorToKey(c)
	local r = math.floor(c.R * 255 + 0.5)
	local g = math.floor(c.G * 255 + 0.5)
	local b = math.floor(c.B * 255 + 0.5)
	return tostring(r) .. "," .. tostring(g) .. "," .. tostring(b)
end

usedColorKeys[colorToKey(LOCAL_TRAIL_COLOR)] = "LOCAL_RESERVED"

local function acquireUniqueNeonColor(plr)
	if plr == localPlayer then
		return LOCAL_TRAIL_COLOR, colorToKey(LOCAL_TRAIL_COLOR)
	end
	if playerStates[plr] and playerStates[plr].color then
		return playerStates[plr].color, playerStates[plr].colorKey
	end

	local startIdx = (math.abs(tonumber(plr.UserId) or 1) % #DISTINCT_NEON_COLORS) + 1
	for offset = 0, #DISTINCT_NEON_COLORS - 1 do
		local idx = ((startIdx - 1 + offset) % #DISTINCT_NEON_COLORS) + 1
		local cand = DISTINCT_NEON_COLORS[idx]
		local key = colorToKey(cand)
		if not usedColorKeys[key] then
			usedColorKeys[key] = plr
			return cand, key
		end
	end

	local step = 0
	while step < 2048 do
		local hue = ((step * 0.61803398875) + 0.23) % 1
		local cand = Color3.fromHSV(hue, 1.0, 1.0)
		local key = colorToKey(cand)
		if not usedColorKeys[key] then
			usedColorKeys[key] = plr
			return cand, key
		end
		step += 1
	end

	local fallback = Color3.fromHSV((step * 0.05) % 1, 1.0, 1.0)
	local fKey = colorToKey(fallback) .. "#" .. tostring(plr.UserId)
	usedColorKeys[fKey] = plr
	return fallback, fKey
end

local function releasePlayerColor(tState)
	if tState and tState.player ~= localPlayer and tState.colorKey and usedColorKeys[tState.colorKey] == tState.player then
		usedColorKeys[tState.colorKey] = nil
	end
end

local function ensureRootTrailFolder()
	if rootTrailFolder and rootTrailFolder.Parent then
		return rootTrailFolder
	end
	local old = workspace:FindFirstChild("THS_LiveJumpArc_Trails")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "THS_LiveJumpArc_Trails"
	f.Parent = workspace
	rootTrailFolder = f
	rayFilterDirty = true
	return f
end

local function ensureEspAuraFolder()
	if espAuraFolder and espAuraFolder.Parent then
		return espAuraFolder
	end
	local old = workspace:FindFirstChild("THS_DrawingEsp_Auras")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "THS_DrawingEsp_Auras"
	f.Parent = workspace
	espAuraFolder = f
	return f
end

local function syncRayFilterIfNeeded()
	if not rayFilterDirty then
		return
	end
	local list = {}
	for plr, tState in pairs(playerStates) do
		if tState.char and tState.char.Parent then
			table.insert(list, tState.char)
		elseif plr.Character then
			table.insert(list, plr.Character)
		end
	end
	if rootTrailFolder and rootTrailFolder.Parent then
		table.insert(list, rootTrailFolder)
	end
	if espAuraFolder and espAuraFolder.Parent then
		table.insert(list, espAuraFolder)
	end
	trailRayParams.FilterDescendantsInstances = list
	rayFilterDirty = false
end

local function rayHitsSolidObstacle(origin, targetPos, targetChar)
	local delta = targetPos - origin
	local dist = delta.Magnitude
	if dist <= 1 then
		return false
	end

	local dirUnit = delta.Unit
	local currentOrigin = origin
	local remaining = dist

	local excludeList = {}
	if localPlayer.Character then
		table.insert(excludeList, localPlayer.Character)
	end
	if rootTrailFolder and rootTrailFolder.Parent then
		table.insert(excludeList, rootTrailFolder)
	end
	if espAuraFolder and espAuraFolder.Parent then
		table.insert(excludeList, espAuraFolder)
	end
	visRayParams.FilterDescendantsInstances = excludeList

	for _ = 1, 6 do
		local result = workspace:Raycast(currentOrigin, dirUnit * remaining, visRayParams)
		if not result or not result.Instance then
			return false
		end

		local hitInst = result.Instance
		if hitInst:IsDescendantOf(targetChar) then
			return false
		end

		local isTransparentPart = hitInst:IsA("BasePart") and (hitInst.Transparency >= 0.9 or not hitInst.CanCollide)
		if isTransparentPart then
			table.insert(excludeList, hitInst)
			visRayParams.FilterDescendantsInstances = excludeList
			local stepDist = (result.Position - currentOrigin).Magnitude + 0.1
			currentOrigin = result.Position + dirUnit * 0.1
			remaining -= stepDist
			if remaining <= 0.5 then
				return false
			end
		else
			return true
		end
	end

	return true
end

local function isTargetExposed(targetChar, targetRoot)
	if not targetChar or not targetRoot then
		return false
	end
	local camPos = camera.CFrame.Position
	local head = targetChar:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		if not rayHitsSolidObstacle(camPos, head.Position, targetChar) then
			return true
		end
	end

	if not rayHitsSolidObstacle(camPos, targetRoot.Position, targetChar) then
		return true
	end

	local upperPoint = targetRoot.Position + Vector3.new(0, 1.4, 0)
	if not rayHitsSolidObstacle(camPos, upperPoint, targetChar) then
		return true
	end

	return false
end

-- 5. Trilha 3D leve no Workspace
local function clearPlayerTrails(tState)
	if not tState then
		return
	end
	if tState.folder then
		tState.folder:Destroy()
		tState.folder = nil
	end
	tState.lastGroundAnchor = nil
	tState.lastAirPoint = nil
	tState.inJumpCycle = false
	tState.isLeftFoot = true
end

local function disconnectPlayerCharConns(tState)
	if not tState or not tState.charConns then
		return
	end
	for _, c in ipairs(tState.charConns) do
		c:Disconnect()
	end
	table.clear(tState.charConns)
end

local function styleNeonPart(part, color)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0
end

local function ensurePlayerFolder(tState)
	local rootFolder = ensureRootTrailFolder()
	if not rootFolder then
		return nil
	end
	if not tState.folder or not tState.folder.Parent then
		local f = Instance.new("Folder")
		f.Name = "Trail_" .. tostring(tState.player.UserId)
		f.Parent = rootFolder
		tState.folder = f
	end
	return tState.folder
end

local function probeFloorBelow(worldPos)
	syncRayFilterIfNeeded()
	local origin = worldPos + Vector3.new(0, 1.5, 0)
	local hit = workspace:Raycast(origin, Vector3.new(0, -state.floorRayDist, 0), trailRayParams)
	if hit and hit.Position then
		return hit.Position, hit.Normal, true
	end
	return nil, Vector3.yAxis, false
end

local function spawnFootprintAtPoint(tState, root, worldPos, moveDir, floorNormal)
	local folder = ensurePlayerFolder(tState)
	if not folder then
		return
	end

	local isLeft = tState.isLeftFoot
	tState.isLeftFoot = not tState.isLeftFoot

	local up = floorNormal.Unit
	local forward = moveDir - up * moveDir:Dot(up)
	if forward.Magnitude < 0.01 then
		local look = root.CFrame.LookVector
		forward = look - up * look:Dot(up)
		if forward.Magnitude < 0.01 then
			forward = Vector3.zAxis
		else
			forward = forward.Unit
		end
	else
		forward = forward.Unit
	end

	local right = forward:Cross(up)
	if right.Magnitude < 0.01 then
		right = Vector3.xAxis
	else
		right = right.Unit
	end

	local pos = worldPos + (up * 0.035) + (right * (state.footSideOffset * (if isLeft then -1 else 1)))
	local baseCf = CFrame.fromMatrix(pos, right, up, -forward)

	local sole = Instance.new("Part")
	sole.Name = "MM2_Sole"
	sole.Shape = Enum.PartType.Cylinder
	styleNeonPart(sole, tState.color)
	sole.Size = Vector3.new(0.05, 0.44, 0.64)
	sole.CFrame = baseCf * CFrame.new(0, 0, -0.16) * CFrame.Angles(0, 0, math.rad(90))
	sole.Parent = folder

	local heel = Instance.new("Part")
	heel.Name = "MM2_Heel"
	heel.Shape = Enum.PartType.Cylinder
	styleNeonPart(heel, tState.color)
	heel.Size = Vector3.new(0.05, 0.34, 0.34)
	heel.CFrame = baseCf * CFrame.new(0, 0, 0.32) * CFrame.Angles(0, 0, math.rad(90))
	heel.Parent = folder
end

local function spawnSolidSegment(tState, posA, posB, thickness)
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end
	local folder = ensurePlayerFolder(tState)
	if not folder then
		return
	end
	local seg = Instance.new("Part")
	seg.Name = "Trail_LineSeg"
	styleNeonPart(seg, tState.color)
	local t = thickness or 0.24
	seg.Size = Vector3.new(t, t * 0.75, dist + 0.03)
	local mid = (posA + posB) * 0.5
	seg.CFrame = CFrame.lookAt(mid, mid + delta.Unit)
	seg.Parent = folder
end

local function spawnDotAt(tState, pos)
	local folder = ensurePlayerFolder(tState)
	if not folder then
		return
	end
	local dot = Instance.new("Part")
	dot.Name = "Trail_Dot"
	dot.Shape = Enum.PartType.Ball
	styleNeonPart(dot, tState.color)
	dot.Size = Vector3.new(0.42, 0.42, 0.42)
	dot.CFrame = CFrame.new(pos)
	dot.Parent = folder
end

local function emitGroundSpan(tState, root, posA, posB, floorPosB, floorNormalB)
	local styleName = TRAIL_STYLES[state.styleIndex] or "Passos MM2"
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end
	local dirUnit = delta.Unit

	if styleName == "Passos MM2" then
		local fPos = floorPosB or (posB + Vector3.new(0, state.yOffset, 0))
		local fNorm = floorNormalB or Vector3.yAxis
		spawnFootprintAtPoint(tState, root, fPos, dirUnit, fNorm)
		return
	end

	if styleName == "Pontilhado" then
		local steps = math.max(1, math.floor(dist / state.dotMinDist))
		for i = 1, steps do
			local alpha = i / steps
			spawnDotAt(tState, posA:Lerp(posB, alpha))
		end
		return
	end

	spawnSolidSegment(tState, posA, posB, 0.28)
end

local function emitLiveAirSpan(tState, posA, posB)
	local styleName = TRAIL_STYLES[state.styleIndex] or "Passos MM2"
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end

	if styleName == "Pontilhado" then
		local steps = math.max(1, math.floor(dist / state.dotMinDist))
		for i = 1, steps do
			local alpha = i / steps
			spawnDotAt(tState, posA:Lerp(posB, alpha))
		end
		return
	end

	spawnSolidSegment(tState, posA, posB, if styleName == "Passos MM2" then 0.20 else 0.28)
end

local function isGroundedNow(root, hum)
	local st = hum:GetState()
	local floorPos, floorNormal, foundFloor = probeFloorBelow(root.Position)
	if not foundFloor or not floorPos then
		return false, nil, Vector3.yAxis
	end
	local heightAboveFloor = root.Position.Y - floorPos.Y
	local onGroundByState = (hum.FloorMaterial ~= Enum.Material.Air)
		and (st ~= Enum.HumanoidStateType.Freefall)
		and (st ~= Enum.HumanoidStateType.Jumping)
	local closeToFloor = (heightAboveFloor <= ((hum.HipHeight > 0 and hum.HipHeight + 1.35) or 3.35))
		and (math.abs(root.AssemblyLinearVelocity.Y) <= 4.0)

	if onGroundByState or closeToFloor then
		return true, floorPos, floorNormal
	end
	return false, floorPos, floorNormal
end

local function resetAllTrailsKeepAlive()
	for plr, tState in pairs(playerStates) do
		clearPlayerTrails(tState)
		if plr.Parent == Players and tState.alive and tState.root and tState.root.Parent then
			tState.lastGroundAnchor = tState.root.Position
		end
	end
end

local function clearAllWorldTrails()
	for _, tState in pairs(playerStates) do
		clearPlayerTrails(tState)
	end
	if rootTrailFolder then
		rootTrailFolder:Destroy()
		rootTrailFolder = nil
	end
	rayFilterDirty = true
end

local function setTrailEnabled(val)
	state.trailEnabled = if val then true else false
	if not state.trailEnabled then
		clearAllWorldTrails()
	else
		rayFilterDirty = true
		for plr, tState in pairs(playerStates) do
			if plr.Character and tState.root and tState.root.Parent and tState.alive then
				tState.lastGroundAnchor = tState.root.Position
			end
		end
	end
end

local function bindTrailCharacter(tState, char)
	disconnectPlayerCharConns(tState)
	clearPlayerTrails(tState)
	tState.alive = false
	tState.char = nil
	tState.root = nil
	rayFilterDirty = true

	if not char then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 6)
	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 6)

	if not hum or not hum:IsA("Humanoid") or not root or not root:IsA("BasePart") then
		return
	end
	if hum.Health <= 0 then
		clearPlayerTrails(tState)
		return
	end

	tState.char = char
	tState.root = root
	tState.alive = true
	tState.lastGroundAnchor = root.Position
	tState.lastAirPoint = nil
	tState.inJumpCycle = false
	tState.isLeftFoot = true
	rayFilterDirty = true

	table.insert(tState.charConns, hum.Died:Connect(function()
		tState.alive = false
		tState.char = nil
		tState.root = nil
		rayFilterDirty = true
		clearPlayerTrails(tState)
	end))

	table.insert(tState.charConns, char.AncestryChanged:Connect(function(_, parent)
		if not parent then
			tState.alive = false
			tState.char = nil
			tState.root = nil
			rayFilterDirty = true
			clearPlayerTrails(tState)
		end
	end))
end

local function trackPlayerTrail(plr)
	if not plr or playerStates[plr] then
		return
	end

	local uniqueColor, colorKey = acquireUniqueNeonColor(plr)
	local tState = {
		player = plr,
		color = uniqueColor,
		colorKey = colorKey,
		folder = nil,
		charConns = {},
		playerConns = {},
		char = nil,
		root = nil,
		alive = false,
		lastGroundAnchor = nil,
		lastAirPoint = nil,
		inJumpCycle = false,
		isLeftFoot = true,
	}
	playerStates[plr] = tState
	rayFilterDirty = true

	if plr.Character then
		task.spawn(bindTrailCharacter, tState, plr.Character)
	end

	table.insert(tState.playerConns, plr.CharacterAdded:Connect(function(char)
		clearPlayerTrails(tState)
		rayFilterDirty = true
		task.spawn(bindTrailCharacter, tState, char)
	end))

	table.insert(tState.playerConns, plr.CharacterRemoving:Connect(function()
		tState.alive = false
		tState.char = nil
		tState.root = nil
		rayFilterDirty = true
		clearPlayerTrails(tState)
	end))
end

local function untrackPlayerTrail(plr)
	local tState = playerStates[plr]
	if not tState then
		return
	end
	playerStates[plr] = nil
	rayFilterDirty = true
	disconnectPlayerCharConns(tState)
	for _, c in ipairs(tState.playerConns) do
		c:Disconnect()
	end
	table.clear(tState.playerConns)
	clearPlayerTrails(tState)
	releasePlayerColor(tState)
end

-- 6. ESP Drawing Completo + ESP Aura propria do ESP
local function createCornerLines()
	local corners = {}
	for i = 1, 8 do
		corners[i] = safeDrawingNew("Line", {
			Visible = false,
			Color = DEFAULT_BOX_COLOR,
			Thickness = 1.8,
			Transparency = 1,
		})
	end
	return corners
end

local function hideCornerLines(corners)
	if not corners then
		return
	end
	for i = 1, 8 do
		safeDrawingHide(corners[i])
	end
end

local function removeCornerLines(corners)
	if not corners then
		return
	end
	for i = 1, 8 do
		safeDrawingRemove(corners[i])
		corners[i] = nil
	end
end

local function getOrCreateEspEntry(plr)
	local existing = espEntries[plr]
	if existing then
		return existing
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "EspOwnAura_" .. tostring(plr.UserId)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = DEFAULT_BOX_COLOR
	highlight.FillTransparency = 0.85
	highlight.OutlineColor = DEFAULT_BOX_COLOR
	highlight.OutlineTransparency = 0.1
	highlight.Enabled = false
	highlight.Parent = ensureEspAuraFolder()

	local entry = {
		fullBox = safeDrawingNew("Square", {
			Visible = false,
			Color = DEFAULT_BOX_COLOR,
			Thickness = 1.6,
			Filled = false,
			Transparency = 1,
		}),
		corners = createCornerLines(),
		tracer = safeDrawingNew("Line", {
			Visible = false,
			Color = DEFAULT_LINE_COLOR,
			Thickness = 1.5,
			Transparency = 0.9,
		}),
		nameText = safeDrawingNew("Text", {
			Visible = false,
			Color = Color3.fromRGB(255, 255, 255),
			Size = 15,
			Center = true,
			Outline = true,
			Text = plr.Name,
		}),
		distText = safeDrawingNew("Text", {
			Visible = false,
			Color = Color3.fromRGB(130, 225, 255),
			Size = 16,
			Center = true,
			Outline = true,
			Text = "",
		}),
		aura = highlight,
	}

	espEntries[plr] = entry
	return entry
end

local function hideEspEntry(entry)
	if not entry then
		return
	end
	safeDrawingHide(entry.fullBox)
	hideCornerLines(entry.corners)
	safeDrawingHide(entry.tracer)
	safeDrawingHide(entry.nameText)
	safeDrawingHide(entry.distText)
	if entry.aura then
		entry.aura.Enabled = false
	end
end

local function clearEspEntry(entry)
	if not entry then
		return
	end
	safeDrawingRemove(entry.fullBox)
	removeCornerLines(entry.corners)
	safeDrawingRemove(entry.tracer)
	safeDrawingRemove(entry.nameText)
	safeDrawingRemove(entry.distText)
	if entry.aura then
		entry.aura:Destroy()
		entry.aura = nil
	end
end

local function clearAllEsp()
	for plr, entry in pairs(espEntries) do
		clearEspEntry(entry)
		espEntries[plr] = nil
	end
	if espAuraFolder then
		espAuraFolder:Destroy()
		espAuraFolder = nil
	end
end

local function updateCornerBox(corners, x, y, w, h, color)
	if not corners or #corners < 8 then
		return
	end
	local seg = math.clamp(math.min(w, h) * 0.24, 5, 18)

	local p1 = Vector2.new(x, y)
	local p2 = Vector2.new(x + w, y)
	local p3 = Vector2.new(x, y + h)
	local p4 = Vector2.new(x + w, y + h)

	corners[1].From = p1
	corners[1].To = Vector2.new(x + seg, y)
	corners[2].From = p1
	corners[2].To = Vector2.new(x, y + seg)

	corners[3].From = p2
	corners[3].To = Vector2.new(x + w - seg, y)
	corners[4].From = p2
	corners[4].To = Vector2.new(x + w, y + seg)

	corners[5].From = p3
	corners[5].To = Vector2.new(x + seg, y + h)
	corners[6].From = p3
	corners[6].To = Vector2.new(x, y + h - seg)

	corners[7].From = p4
	corners[7].To = Vector2.new(x + w - seg, y + h)
	corners[8].From = p4
	corners[8].To = Vector2.new(x + w, y + h - seg)

	for i = 1, 8 do
		local cLine = corners[i]
		if cLine then
			cLine.Color = color
			cLine.Visible = true
		end
	end
end

local function getLineOrigin(vp)
	local mode = LINE_ORIGINS[state.lineOriginIndex] or "Baixo"
	if mode == "Cima" then
		return Vector2.new(vp.X * 0.5, vp.Y * 0.08)
	elseif mode == "Meio" then
		return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.92)
end

local function updateDrawingEsp()
	if not state.espEnabled then
		for _, entry in pairs(espEntries) do
			hideEspEntry(entry)
		end
		return
	end

	for plr, entry in pairs(espEntries) do
		if plr.Parent ~= Players then
			clearEspEntry(entry)
			espEntries[plr] = nil
		end
	end

	local myRoot = localPlayer.Character and (localPlayer.Character:FindFirstChild("HumanoidRootPart") or localPlayer.Character:FindFirstChild("Head"))
	local refPos = if myRoot then myRoot.Position else camera.CFrame.Position
	local vp = camera.ViewportSize
	local boxStyle = BOX_STYLES[state.boxStyleIndex] or "Cantos"

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			local entry = getOrCreateEspEntry(plr)
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))

			local distStuds = if root then (root.Position - refPos).Magnitude else math.huge
			local withinRange = (root ~= nil) and (distStuds <= state.espMaxDistance)

			if char and hum and hum.Health > 0 and withinRange then
				local exposed = state.espExposedGreen and isTargetExposed(char, root)
				local activeColor = if exposed then EXPOSED_GREEN_COLOR else DEFAULT_BOX_COLOR

				if entry.aura then
					if state.espAura then
						entry.aura.Parent = ensureEspAuraFolder()
						entry.aura.Adornee = char
						entry.aura.FillColor = activeColor
						entry.aura.OutlineColor = activeColor
						entry.aura.Enabled = true
					else
						entry.aura.Enabled = false
					end
				end

				local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
				if onScreen and screenPos.Z > 2 then
					local depthScale = math.clamp(1250 / math.max(screenPos.Z, 4), 16, 105)
					local boxW = depthScale * 0.72
					local boxH = depthScale * 1.18
					local topLeftX = screenPos.X - boxW * 0.5
					local topLeftY = screenPos.Y - boxH * 0.5

					if state.espBox2D then
						if boxStyle == "Cantos" then
							safeDrawingHide(entry.fullBox)
							updateCornerBox(entry.corners, topLeftX, topLeftY, boxW, boxH, activeColor)
						else
							hideCornerLines(entry.corners)
							if entry.fullBox then
								entry.fullBox.Size = Vector2.new(boxW, boxH)
								entry.fullBox.Position = Vector2.new(topLeftX, topLeftY)
								entry.fullBox.Color = activeColor
								entry.fullBox.Visible = true
							end
						end
					else
						safeDrawingHide(entry.fullBox)
						hideCornerLines(entry.corners)
					end

					if state.espLine and entry.tracer then
						entry.tracer.From = getLineOrigin(vp)
						entry.tracer.To = Vector2.new(screenPos.X, topLeftY + boxH * 0.5)
						entry.tracer.Color = if exposed then EXPOSED_GREEN_COLOR else DEFAULT_LINE_COLOR
						entry.tracer.Visible = true
					else
						safeDrawingHide(entry.tracer)
					end

					if entry.nameText then
						if state.espName then
							entry.nameText.Text = plr.DisplayName
							entry.nameText.Position = Vector2.new(screenPos.X, topLeftY - 18)
							entry.nameText.Color = if exposed then EXPOSED_GREEN_COLOR else Color3.fromRGB(255, 255, 255)
							entry.nameText.Visible = true
						else
							safeDrawingHide(entry.nameText)
						end
					end

					if entry.distText then
						if state.espDistance then
							entry.distText.Text = tostring(math.floor(distStuds)) .. "m"
							entry.distText.Position = Vector2.new(screenPos.X, topLeftY + boxH + 4)
							entry.distText.Color = if exposed then EXPOSED_GREEN_COLOR else Color3.fromRGB(130, 225, 255)
							entry.distText.Visible = true
						else
							safeDrawingHide(entry.distText)
						end
					end
				else
					safeDrawingHide(entry.fullBox)
					hideCornerLines(entry.corners)
					safeDrawingHide(entry.tracer)
					safeDrawingHide(entry.nameText)
					safeDrawingHide(entry.distText)
				end
			else
				hideEspEntry(entry)
			end
		end
	end
end

-- 7. Contador de FPS e MS separado (livre e arrastavel)
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "SemiAdminFPSMS"
statsGui.ResetOnSpawn = false
statsGui.DisplayOrder = 20
statsGui.Parent = playerGui

local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.fromOffset(152, 34)
statsFrame.Position = UDim2.new(0.5, -76, 0.04, 0)
statsFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
statsFrame.BackgroundTransparency = 0.12
statsFrame.BorderSizePixel = 0
statsFrame.Active = true
statsFrame.Draggable = true
statsFrame.Parent = statsGui
Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 7)

local statsStroke = Instance.new("UIStroke")
statsStroke.Color = Color3.fromRGB(85, 115, 210)
statsStroke.Thickness = 1.2
statsStroke.Parent = statsFrame

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.fromScale(1, 1)
statsLabel.BackgroundTransparency = 1
statsLabel.Text = "FPS: 60 | MS: 16"
statsLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
statsLabel.Font = Enum.Font.GothamBold
statsLabel.TextSize = 13
statsLabel.Parent = statsFrame

-- 8. Janela principal (Velvet UI)
local Window = Velvet:CreateWindow({
	Title = "Semi-Admin",
	SubTitle = "Fly • Speed Power • Jump Power • Shift Lock",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleText = "Semi-ADM",
	Theme = "Midnight",
})

local MainTab = Window:AddTab("Geral", "shield")
local EspTab = Window:AddTab("ESP", "eye")
local TrailTab = Window:AddTab("Trilha", "sparkles")
local SpecTab = Window:AddTab("Espec", "user")

local MoveSection = MainTab:AddSection("Movimentacao & Estado")
local AdmSection = MainTab:AddSection("Funcoes ADM")
local EspToggleSection = EspTab:AddSection("ESP Drawing & Aura")
local EspStyleSection = EspTab:AddSection("Estilo Caixa, Linha & Alcance")
local TrailSection = TrailTab:AddSection("Trilha 3D (Mundo)")
local SpecControlSection = SpecTab:AddSection("Espectador, Camera Livre & FPS/MS")

-- 9. Janela separada de Espec
local specGui = Instance.new("ScreenGui")
specGui.Name = "SemiAdminSpecSeparate"
specGui.ResetOnSpawn = false
specGui.DisplayOrder = 20
specGui.Enabled = false
specGui.Parent = playerGui

local specFrame = Instance.new("Frame")
specFrame.Size = UDim2.fromOffset(280, 298)
specFrame.Position = UDim2.new(0.5, -140, 0.16, 0)
specFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
specFrame.BorderSizePixel = 0
specFrame.Active = true
specFrame.Draggable = true
specFrame.Parent = specGui
Instance.new("UICorner", specFrame).CornerRadius = UDim.new(0, 8)

local specTitle = Instance.new("TextLabel")
specTitle.Size = UDim2.new(1, -38, 0, 26)
specTitle.Position = UDim2.fromOffset(10, 4)
specTitle.BackgroundTransparency = 1
specTitle.Text = "Espec"
specTitle.TextColor3 = Color3.fromRGB(245, 247, 255)
specTitle.TextXAlignment = Enum.TextXAlignment.Left
specTitle.Font = Enum.Font.GothamBold
specTitle.TextSize = 14
specTitle.Parent = specFrame

local closeSpecBtn = Instance.new("TextButton")
closeSpecBtn.Size = UDim2.fromOffset(24, 24)
closeSpecBtn.Position = UDim2.new(1, -30, 0, 5)
closeSpecBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 55)
closeSpecBtn.Text = "X"
closeSpecBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeSpecBtn.Font = Enum.Font.GothamBold
closeSpecBtn.TextSize = 12
closeSpecBtn.BorderSizePixel = 0
closeSpecBtn.Parent = specFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -86, 0, 26)
searchBox.Position = UDim2.fromOffset(10, 34)
searchBox.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
searchBox.TextColor3 = Color3.fromRGB(245, 247, 255)
searchBox.PlaceholderText = "Digite parte do nome ou conta..."
searchBox.PlaceholderColor3 = Color3.fromRGB(135, 145, 168)
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.BorderSizePixel = 0
searchBox.Parent = specFrame

local searchBtn = Instance.new("TextButton")
searchBtn.Size = UDim2.fromOffset(62, 26)
searchBtn.Position = UDim2.new(1, -72, 0, 34)
searchBtn.BackgroundColor3 = Color3.fromRGB(65, 95, 175)
searchBtn.Text = "Especar"
searchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBtn.Font = Enum.Font.GothamBold
searchBtn.TextSize = 12
searchBtn.BorderSizePixel = 0
searchBtn.Parent = specFrame

local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.fromOffset(72, 72)
avatarImg.Position = UDim2.fromOffset(10, 68)
avatarImg.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
avatarImg.BorderSizePixel = 0
avatarImg.Image = ""
avatarImg.Parent = specFrame
Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(0, 8)

local infoNameLabel = Instance.new("TextLabel")
infoNameLabel.Size = UDim2.new(1, -94, 0, 22)
infoNameLabel.Position = UDim2.fromOffset(88, 68)
infoNameLabel.BackgroundTransparency = 1
infoNameLabel.Text = "Jogador: Nenhum"
infoNameLabel.TextColor3 = Color3.fromRGB(245, 247, 255)
infoNameLabel.TextXAlignment = Enum.TextXAlignment.Left
infoNameLabel.Font = Enum.Font.GothamBold
infoNameLabel.TextSize = 13
infoNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
infoNameLabel.Parent = specFrame

local infoHpLabel = Instance.new("TextLabel")
infoHpLabel.Size = UDim2.new(1, -94, 0, 22)
infoHpLabel.Position = UDim2.fromOffset(88, 92)
infoHpLabel.BackgroundTransparency = 1
infoHpLabel.Text = "Vida: -"
infoHpLabel.TextColor3 = Color3.fromRGB(120, 230, 150)
infoHpLabel.TextXAlignment = Enum.TextXAlignment.Left
infoNameLabel.Font = Enum.Font.GothamBold
infoHpLabel.TextSize = 13
infoHpLabel.Parent = specFrame

local infoDistLabel = Instance.new("TextLabel")
infoDistLabel.Size = UDim2.new(1, -94, 0, 24)
infoDistLabel.Position = UDim2.fromOffset(88, 116)
infoDistLabel.BackgroundTransparency = 1
infoDistLabel.Text = "Distancia: -"
infoDistLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
infoDistLabel.TextXAlignment = Enum.TextXAlignment.Left
infoDistLabel.Font = Enum.Font.GothamBold
infoDistLabel.TextSize = 13
infoDistLabel.Parent = specFrame

local prevBtn = Instance.new("TextButton")
prevBtn.Size = UDim2.fromOffset(84, 28)
prevBtn.Position = UDim2.fromOffset(10, 148)
prevBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 56)
prevBtn.Text = "< Anterior"
prevBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
prevBtn.Font = Enum.Font.GothamBold
prevBtn.TextSize = 11
prevBtn.BorderSizePixel = 0
prevBtn.Parent = specFrame

local nextBtn = Instance.new("TextButton")
nextBtn.Size = UDim2.fromOffset(84, 28)
nextBtn.Position = UDim2.fromOffset(99, 148)
nextBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 56)
nextBtn.Text = "Proximo >"
nextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nextBtn.Font = Enum.Font.GothamBold
nextBtn.TextSize = 11
nextBtn.BorderSizePixel = 0
nextBtn.Parent = specFrame

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.fromOffset(82, 28)
stopBtn.Position = UDim2.fromOffset(188, 148)
stopBtn.BackgroundColor3 = Color3.fromRGB(130, 45, 55)
stopBtn.Text = "Parar"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.Font = Enum.Font.GothamBold
stopBtn.TextSize = 11
stopBtn.BorderSizePixel = 0
stopBtn.Parent = specFrame

freeCamSpecBtn = Instance.new("TextButton")
freeCamSpecBtn.Size = UDim2.new(1, -20, 0, 28)
freeCamSpecBtn.Position = UDim2.fromOffset(10, 182)
freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
freeCamSpecBtn.Text = "CAMERA LIVRE: OFF"
freeCamSpecBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freeCamSpecBtn.Font = Enum.Font.GothamBlack
freeCamSpecBtn.TextSize = 11
freeCamSpecBtn.BorderSizePixel = 0
freeCamSpecBtn.Parent = specFrame
Instance.new("UICorner", freeCamSpecBtn).CornerRadius = UDim.new(0, 6)

local playerListScroll = Instance.new("ScrollingFrame")
playerListScroll.Size = UDim2.new(1, -20, 0, 72)
playerListScroll.Position = UDim2.fromOffset(10, 216)
playerListScroll.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
playerListScroll.BorderSizePixel = 0
playerListScroll.ScrollBarThickness = 3
playerListScroll.CanvasSize = UDim2.fromOffset(0, 0)
playerListScroll.Parent = specFrame

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding = UDim.new(0, 3)
playerListLayout.Parent = playerListScroll

-- 10. Funcoes de Espec, Camera Livre e Invisibilidade
refreshFreeCamVisual = function()
	freeCamMasterGui.Enabled = true
	freeCamJoyPad.Visible = state.freeCamEnabled and state.freeCamJoystickEnabled
	freeCamJoyToggleBtn.Visible = state.freeCamEnabled
	freeCamUpBtn.Visible = state.freeCamEnabled
	freeCamDownBtn.Visible = state.freeCamEnabled

	if state.freeCamJoystickEnabled then
		freeCamJoyToggleBtn.Text = "FC JOY: ON"
		freeCamJoyToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		freeCamJoyToggleStroke.Color = Color3.fromRGB(165, 255, 225)
	else
		freeCamJoyToggleBtn.Text = "FC JOY: OFF"
		freeCamJoyToggleBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
		freeCamJoyToggleStroke.Color = Color3.fromRGB(130, 145, 175)
	end

	if state.freeCamEnabled then
		freeCamToggleFloatBtn.Text = "CAM LIVRE: ON"
		freeCamToggleFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		freeCamToggleFloatStroke.Color = Color3.fromRGB(165, 255, 225)
		if freeCamSpecBtn then
			freeCamSpecBtn.Text = "CAMERA LIVRE: ON (JOYSTICK)"
			freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		end
		if freeCamMenuBtn then
			pcall(function()
				freeCamMenuBtn.Text = "Camera Livre: ON (Joystick)"
			end)
		end
	else
		freeCamToggleFloatBtn.Text = "CAM LIVRE: OFF"
		freeCamToggleFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
		freeCamToggleFloatStroke.Color = Color3.fromRGB(150, 190, 255)
		if freeCamSpecBtn then
			freeCamSpecBtn.Text = "CAMERA LIVRE: OFF"
			freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
		end
		if freeCamMenuBtn then
			pcall(function()
				freeCamMenuBtn.Text = "Alternar Camera Livre"
			end)
		end
	end
end

local function restoreNormalCamera()
	camera.CameraType = Enum.CameraType.Custom
	if state.spectateEnabled and state.spectateTarget and state.spectateTarget.Parent == Players then
		local tHum = state.spectateTarget.Character and state.spectateTarget.Character:FindFirstChildOfClass("Humanoid")
		local tRoot = state.spectateTarget.Character and (state.spectateTarget.Character:FindFirstChild("HumanoidRootPart") or state.spectateTarget.Character:FindFirstChild("Head"))
		if tHum then
			camera.CameraSubject = tHum
		elseif tRoot then
			camera.CameraSubject = tRoot
		end
	else
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			camera.CameraSubject = hum
		end
	end
end

local function updateSpectateStats()
	local target = state.spectateTarget
	if not target or target.Parent ~= Players then
		infoNameLabel.Text = "Jogador: Nenhum"
		infoHpLabel.Text = "Vida: -"
		infoDistLabel.Text = "Distancia: -"
		avatarImg.Image = ""
		return
	end

	infoNameLabel.Text = string.format("%s (@%s)", target.DisplayName, target.Name)

	local char = target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		infoHpLabel.Text = string.format("Vida: %d / %d", math.max(0, math.floor(hum.Health)), math.floor(hum.MaxHealth))
	else
		infoHpLabel.Text = "Vida: Sem char"
	end

	local myPos = getTargetAnchorPos(localPlayer) or camera.CFrame.Position
	local targetPos = getTargetAnchorPos(target)
	if myPos and targetPos then
		local dist = math.floor((targetPos - myPos).Magnitude)
		infoDistLabel.Text = string.format("Distancia: %d studs (Livre)", dist)
	else
		infoDistLabel.Text = "Distancia: Sem char"
	end
end

setFreeCamEnabled = function(enabled)
	local nextState = if enabled then true else false
	if state.freeCamEnabled == nextState then
		refreshFreeCamVisual()
		return
	end
	state.freeCamEnabled = nextState
	resetFreeCamJoystick()
	activeFreeCamLookInput = nil
	state.freeCamVertHold = 0

	if state.freeCamEnabled then
		state.spectateEnabled = false
		state.spectateTarget = nil
		state.spectateEnforceUntil = 0
		updateSpectateStats()

		applyFreeCamCharacterPause(true)

		local startPos = camera.CFrame.Position
		state.freeCamPos = startPos
		local lookVec = camera.CFrame.LookVector
		state.freeCamYaw = math.atan2(-lookVec.X, -lookVec.Z)
		state.freeCamPitch = math.asin(math.clamp(lookVec.Y, -0.99, 0.99))

		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.new(startPos) * CFrame.fromOrientation(state.freeCamPitch, state.freeCamYaw, 0)
	else
		state.freeCamPos = nil
		applyFreeCamCharacterPause(false)
		restoreNormalCamera()
	end
	refreshFreeCamVisual()
end

freeCamSpecBtn.MouseButton1Click:Connect(function()
	setFreeCamEnabled(not state.freeCamEnabled)
end)

local function getOtherPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			table.insert(list, p)
		end
	end
	return list
end

local function matchesQuery(player, qLower)
	if qLower == "" then
		return true
	end
	local realName = string.lower(player.Name)
	local dispName = string.lower(player.DisplayName)
	return string.find(realName, qLower, 1, true) ~= nil or string.find(dispName, qLower, 1, true) ~= nil
end

local function getFilteredPlayers()
	local qLower = string.lower(state.searchFilter:match("^%s*(.-)%s*$") or "")
	local matched = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and matchesQuery(p, qLower) then
			table.insert(matched, p)
		end
	end
	return matched
end

local function loadThumbnailAsync(player)
	local cached = thumbnailCache[player.UserId]
	if cached then
		avatarImg.Image = cached
		return
	end

	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if ok and type(img) == "string" then
			thumbnailCache[player.UserId] = img
			if state.spectateTarget == player then
				avatarImg.Image = img
			end
		end
	end)
end

local function forceCameraToTarget(target)
	if not target or target.Parent ~= Players then
		return
	end
	local char = target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))

	camera.CameraType = Enum.CameraType.Custom
	if hum then
		camera.CameraSubject = hum
	elseif root then
		camera.CameraSubject = root
	end
end

local function stopSpectate()
	state.spectateEnabled = false
	state.spectateTarget = nil
	state.spectateEnforceUntil = 0
	if not state.freeCamEnabled then
		restoreNormalCamera()
	end
	updateSpectateStats()
end

local function selectTargetInstant(target)
	if not target or target == localPlayer or target.Parent ~= Players then
		stopSpectate()
		return
	end

	if state.freeCamEnabled then
		setFreeCamEnabled(false)
	end

	state.spectateTarget = target
	state.spectateEnabled = true
	state.spectateEnforceUntil = os.clock() + 1.5

	forceCameraToTarget(target)
	updateSpectateStats()
	loadThumbnailAsync(target)
end

local function cycleTarget(delta)
	local pool = getFilteredPlayers()
	if #pool == 0 then
		pool = getOtherPlayers()
	end
	if #pool == 0 then
		stopSpectate()
		return
	end

	local idx = 0
	for i, p in ipairs(pool) do
		if p == state.spectateTarget then
			idx = i
			break
		end
	end

	local nextIdx = idx + delta
	if nextIdx < 1 then
		nextIdx = #pool
	elseif nextIdx > #pool then
		nextIdx = 1
	end

	selectTargetInstant(pool[nextIdx])
end

local function refreshPlayerRecommendations()
	for _, child in ipairs(playerListScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local list = getFilteredPlayers()
	local h = 0
	for _, p in ipairs(list) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -6, 0, 21)
		btn.BackgroundColor3 = (p == state.spectateTarget) and Color3.fromRGB(70, 100, 180) or Color3.fromRGB(38, 42, 54)
		btn.Text = string.format("%s (@%s)", p.DisplayName, p.Name)
		btn.TextColor3 = Color3.fromRGB(240, 244, 255)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 11
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.BorderSizePixel = 0
		btn.Parent = playerListScroll

		btn.MouseButton1Click:Connect(function()
			selectTargetInstant(p)
			refreshPlayerRecommendations()
		end)

		h += 24
	end
	playerListScroll.CanvasSize = UDim2.fromOffset(0, h)
end

local function setInvisible(enabled)
	state.invisibleEnabled = enabled
	local char = localPlayer.Character
	if not char then
		return
	end

	if enabled then
		table.clear(savedTransparency)
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") or desc:IsA("Decal") or desc:IsA("Texture") then
				savedTransparency[desc] = desc.Transparency
				desc.Transparency = 1
			end
		end
	else
		for inst, oldVal in pairs(savedTransparency) do
			if inst and inst.Parent then
				inst.Transparency = oldVal
			end
		end
		table.clear(savedTransparency)
	end
end

-- 11. Controles na Velvet UI
safeAddToggle(MoveSection, "FlyArmToggle", {
	Text = "Modo Fly",
	Default = false,
	Callback = function(v)
		if v then
			state.flyArmed = true
			state.flyActive = false
			state.glideActive = false
			state.hoverLockActive = false
			state.hoverTargetY = nil
			resetFlyVerticalAnalog()
			refreshFlyFloatVisual()
		else
			disarmFly()
		end
	end,
})

safeAddButton(MoveSection, {
	Text = "Botoes Flutuantes (Speed / Pular / Alavanca)",
	Callback = function()
		state.powerButtonsFloatVisible = not state.powerButtonsFloatVisible
		refreshFlyFloatVisual()
	end,
})

safeAddToggle(MoveSection, "KeepFlyingOnGroundToggle", {
	Text = "Nao Parar ao Encostar no Chao",
	Default = false,
	Callback = function(v)
		state.keepFlyingOnGround = if v then true else false
		refreshFlyFloatVisual()
	end,
})

safeAddToggle(MoveSection, "ShiftLockToggle", {
	Text = "Shift Lock",
	Default = false,
	Callback = function(v)
		state.shiftLockEnabled = if v then true else false
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not state.freeCamEnabled then
			hum.AutoRotate = true
		end
		refreshShiftLockFloatVisual()
	end,
})

safeAddButton(MoveSection, {
	Text = "Botao Flutuante Shift Lock",
	Callback = function()
		state.shiftLockFloatVisible = not state.shiftLockFloatVisible
		refreshShiftLockFloatVisual()
	end,
})

safeAddSlider(MoveSection, "FlySpeed", {
	Text = "Velocidade do Voo",
	Min = 12,
	Max = 90,
	Default = 32,
	Rounding = 0,
	Step = 8,
	Callback = function(v)
		state.flySpeed = v
	end,
})

safeAddSlider(MoveSection, "GlideFallSpeed", {
	Text = "Velocidade Planagem",
	Min = 1,
	Max = 10,
	Default = 2,
	Rounding = 0,
	Step = 1,
	Callback = function(v)
		state.glideFallSpeed = v
	end,
})

safeAddToggle(MoveSection, "NoclipToggle", {
	Text = "Noclip",
	Default = false,
	Callback = function(v)
		state.noclipEnabled = v
	end,
})

safeAddToggle(MoveSection, "InvisToggle", {
	Text = "Invisibilidade",
	Default = false,
	Callback = function(v)
		setInvisible(v)
	end,
})

safeAddToggle(AdmSection, "LowGravityToggle", {
	Text = "Gravidade Baixa",
	Default = false,
	Callback = function(v)
		state.lowGravityEnabled = if v then true else false
		applyGravityState()
	end,
})

safeAddToggle(AdmSection, "HitboxExpandToggle", {
	Text = "Expandir Hitbox Alvos",
	Default = false,
	Callback = function(v)
		state.hitboxExpandEnabled = if v then true else false
		syncHitboxSizes()
	end,
})

safeAddSlider(AdmSection, "HitboxSizeSlider", {
	Text = "Tamanho Hitbox",
	Min = 4,
	Max = 16,
	Default = 7,
	Rounding = 0,
	Step = 2,
	Callback = function(v)
		state.hitboxSize = v
		if state.hitboxExpandEnabled then
			syncHitboxSizes()
		end
	end,
})

safeAddSlider(AdmSection, "CamFovSlider", {
	Text = "Campo de Visao (FOV)",
	Min = 70,
	Max = 110,
	Default = 70,
	Rounding = 0,
	Step = 10,
	Callback = function(v)
		state.camFov = v
		applyCameraFov()
	end,
})

safeAddButton(AdmSection, {
	Text = "Respawn Rapido",
	Callback = function()
		triggerFastRespawn()
	end,
})

safeAddButton(AdmSection, {
	Text = "Reconectar Servidor",
	Callback = function()
		triggerServerRejoin()
	end,
})

safeAddToggle(EspToggleSection, "EspEnable", {
	Text = "Ativar ESP Drawing",
	Default = false,
	Callback = function(v)
		state.espEnabled = v
		if not v then
			clearAllEsp()
		end
	end,
})

safeAddToggle(EspToggleSection, "EspBox2D", {
	Text = "ESP Caixa 2D",
	Default = true,
	Callback = function(v)
		state.espBox2D = v
	end,
})

safeAddToggle(EspToggleSection, "EspAuraOwn", {
	Text = "ESP Aura",
	Default = true,
	Callback = function(v)
		state.espAura = v
	end,
})

safeAddToggle(EspToggleSection, "EspLine", {
	Text = "ESP Linha",
	Default = true,
	Callback = function(v)
		state.espLine = v
	end,
})

safeAddToggle(EspToggleSection, "EspName", {
	Text = "ESP Nome",
	Default = true,
	Callback = function(v)
		state.espName = v
	end,
})

safeAddToggle(EspToggleSection, "EspDistance", {
	Text = "ESP Distancia",
	Default = true,
	Callback = function(v)
		state.espDistance = v
	end,
})

safeAddToggle(EspStyleSection, "EspExposedGreen", {
	Text = "Verde Quando Exposto",
	Default = true,
	Callback = function(v)
		state.espExposedGreen = v
	end,
})

safeAddSlider(EspStyleSection, "EspMaxDist", {
	Text = "Distancia Maxima ESP",
	Min = 100,
	Max = 5000,
	Default = 5000,
	Rounding = 0,
	Step = 500,
	Callback = function(v)
		state.espMaxDistance = v
	end,
})

safeAddButton(EspStyleSection, {
	Text = "Borda Caixa: " .. BOX_STYLES[state.boxStyleIndex],
	Callback = function()
		state.boxStyleIndex += 1
		if state.boxStyleIndex > #BOX_STYLES then
			state.boxStyleIndex = 1
		end
	end,
})

safeAddButton(EspStyleSection, {
	Text = "Linha: " .. LINE_ORIGINS[state.lineOriginIndex],
	Callback = function()
		state.lineOriginIndex += 1
		if state.lineOriginIndex > #LINE_ORIGINS then
			state.lineOriginIndex = 1
		end
	end,
})

safeAddToggle(TrailSection, "TrailEnable", {
	Text = "Trilha 3D (Mundo)",
	Default = false,
	Callback = function(v)
		setTrailEnabled(v)
	end,
})

safeAddToggle(TrailSection, "OnlyLocalToggle", {
	Text = "Trilha So Meu Personagem",
	Default = false,
	Callback = function(v)
		state.onlyLocalPlayer = v
		for _, tState in pairs(playerStates) do
			if state.onlyLocalPlayer and tState.player ~= localPlayer then
				clearPlayerTrails(tState)
			end
		end
	end,
})

safeAddButton(TrailSection, {
	Text = "Estilo Trilha: " .. TRAIL_STYLES[state.styleIndex],
	Callback = function()
		state.styleIndex += 1
		if state.styleIndex > #TRAIL_STYLES then
			state.styleIndex = 1
		end
		resetAllTrailsKeepAlive()
	end,
})

safeAddButton(TrailSection, {
	Text = "Limpar Trilhas",
	Callback = function()
		resetAllTrailsKeepAlive()
	end,
})

safeAddButton(SpecControlSection, {
	Text = "Abrir / Fechar Janela Espec",
	Callback = function()
		state.spectateWindowOpen = not state.spectateWindowOpen
		specGui.Enabled = state.spectateWindowOpen
		refreshPlayerRecommendations()
		updateSpectateStats()
		refreshFreeCamVisual()
	end,
})

freeCamMenuBtn = safeAddButton(SpecControlSection, {
	Text = "Alternar Camera Livre",
	Callback = function()
		setFreeCamEnabled(not state.freeCamEnabled)
	end,
})

safeAddSlider(SpecControlSection, "FreeCamSpeedSlider", {
	Text = "Velocidade Camera Livre",
	Min = 15,
	Max = 160,
	Default = 52,
	Rounding = 0,
	Step = 12,
	Callback = function(v)
		state.freeCamSpeed = v
	end,
})

safeAddToggle(SpecControlSection, "FpsMsToggle", {
	Text = "Contador FPS e MS",
	Default = true,
	Callback = function(v)
		state.fpsMsWindowOpen = v
		statsGui.Enabled = v
	end,
})

-- Eventos da janela Espec
closeSpecBtn.MouseButton1Click:Connect(function()
	state.spectateWindowOpen = false
	specGui.Enabled = false
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	state.searchFilter = searchBox.Text
	refreshPlayerRecommendations()

	local filtered = getFilteredPlayers()
	if state.searchFilter ~= "" and #filtered > 0 then
		selectTargetInstant(filtered[1])
	end
end)

local function triggerSpecSearch()
	local filtered = getFilteredPlayers()
	if #filtered > 0 then
		selectTargetInstant(filtered[1])
		refreshPlayerRecommendations()
	end
end

searchBtn.MouseButton1Click:Connect(triggerSpecSearch)
searchBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		triggerSpecSearch()
	end
end)

prevBtn.MouseButton1Click:Connect(function()
	cycleTarget(-1)
	refreshPlayerRecommendations()
end)

nextBtn.MouseButton1Click:Connect(function()
	cycleTarget(1)
	refreshPlayerRecommendations()
end)

stopBtn.MouseButton1Click:Connect(function()
	stopSpectate()
	refreshPlayerRecommendations()
end)

-- 12. Inicializacao, eventos e loops
refreshFreeCamVisual()

for _, plr in ipairs(Players:GetPlayers()) do
	trackPlayerTrail(plr)
end

if localPlayer.Character then
	task.spawn(bindLocalCharacterFly, localPlayer.Character)
end

table.insert(connections, Players.PlayerAdded:Connect(function(p)
	trackPlayerTrail(p)
	if state.spectateWindowOpen then
		refreshPlayerRecommendations()
	end
	if state.hitboxExpandEnabled then
		task.delay(0.5, syncHitboxSizes)
	end
end))

table.insert(connections, Players.PlayerRemoving:Connect(function(removed)
	untrackPlayerTrail(removed)
	if espEntries[removed] then
		clearEspEntry(espEntries[removed])
		espEntries[removed] = nil
	end
	if state.spectateTarget == removed then
		cycleTarget(1)
	end
	if state.spectateWindowOpen then
		refreshPlayerRecommendations()
	end
end))

table.insert(connections, localPlayer.CharacterAdded:Connect(function(char)
	state.flyActive = false
	state.glideActive = false
	state.hoverLockActive = false
	state.hoverTargetY = nil
	state.savedFreeCamWalkSpeed = nil
	state.savedFreeCamJumpPower = nil
	resetFlyVerticalAnalog()
	refreshFlyFloatVisual()
	applyCameraFov()
	task.spawn(bindLocalCharacterFly, char)
	if state.invisibleEnabled then
		task.wait(0.15)
		setInvisible(true)
	end
	if not state.spectateEnabled and not state.freeCamEnabled then
		stopSpectate()
	end
end))

table.insert(connections, RunService.Stepped:Connect(function()
	if state.noclipEnabled and localPlayer.Character then
		for _, part in ipairs(localPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
	if state.hitboxExpandEnabled then
		syncHitboxSizes()
	end
end))

table.insert(connections, RunService.RenderStepped:Connect(function(dt)
	fpsFrames += 1
	local now = os.clock()

	local frameMs = math.clamp(dt * 1000, 1, 500)
	smoothedMs = smoothedMs + (frameMs - smoothedMs) * 0.25

	if (now - fpsLastSample) >= 0.15 then
		currentFps = math.max(1, math.round(fpsFrames / (now - fpsLastSample)))
		fpsFrames = 0
		fpsLastSample = now
	end

	if state.fpsMsWindowOpen and (now - lastStatsTick) >= 0.15 then
		lastStatsTick = now
		statsLabel.Text = string.format("FPS: %d | MS: %d", currentFps, math.round(smoothedMs))
	end

	if camera and camera.FieldOfView ~= state.camFov then
		camera.FieldOfView = state.camFov
	end

	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	local stepDt = math.min(dt, 0.05)

	if state.freeCamEnabled then
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		if state.freeCamPos == nil then
			state.freeCamPos = camera.CFrame.Position
		end
		if hum and hum.WalkSpeed ~= 0 then
			hum.WalkSpeed = 0
		end

		local rotCf = CFrame.fromOrientation(state.freeCamPitch, state.freeCamYaw, 0)
		local forward = rotCf.LookVector
		local right = rotCf.RightVector

		local moveForward = 0
		local moveRight = 0
		local moveUp = state.freeCamVertHold

		if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
			moveForward += 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
			moveForward -= 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
			moveRight += 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
			moveRight -= 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
			moveUp = 1
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
			moveUp = -1
		end

		if state.freeCamJoystickEnabled and state.freeCamJoyVector.Magnitude > 0.02 then
			moveRight = state.freeCamJoyVector.X
			moveForward = state.freeCamJoyVector.Y
		elseif moveForward == 0 and moveRight == 0 and hum and hum.MoveDirection.Magnitude > 0.01 then
			local flatFwd = Vector3.new(forward.X, 0, forward.Z)
			local flatRight = Vector3.new(right.X, 0, right.Z)
			if flatFwd.Magnitude > 0.001 then
				flatFwd = flatFwd.Unit
			end
			if flatRight.Magnitude > 0.001 then
				flatRight = flatRight.Unit
			end
			local md = hum.MoveDirection
			moveForward = md:Dot(flatFwd)
			moveRight = md:Dot(flatRight)
		end

		local disp = (forward * moveForward) + (right * moveRight) + (Vector3.yAxis * moveUp)
		if disp.Magnitude > 1 then
			disp = disp.Unit
		end

		state.freeCamPos += disp * state.freeCamSpeed * stepDt
		camera.CFrame = CFrame.new(state.freeCamPos) * rotCf
	else
		if state.speedPowerEnabled and hum and hum.WalkSpeed ~= state.speedPowerValue then
			hum.WalkSpeed = state.speedPowerValue
		end

		if state.flyArmed and state.flyActive then
			if root and hum then
				if not state.keepFlyingOnGround and state.flyVerticalAxis <= 0.03 then
					local floorPos, _, foundFloor = probeFloorBelow(root.Position)
					if foundFloor and floorPos then
						local minGroundDist = ((hum.HipHeight > 0 and hum.HipHeight + 1.15) or 3.15)
						if (root.Position.Y - floorPos.Y) <= minGroundDist then
							setFlyFlightState(false)
							return
						end
					end
				end

				if not state.glideActive and hum:GetState() ~= Enum.HumanoidStateType.Physics then
					pcall(function()
						hum:ChangeState(Enum.HumanoidStateType.Physics)
					end)
				end

				local rawMove = hum.MoveDirection
				local horizDir = Vector3.new(rawMove.X, 0, rawMove.Z)
				if horizDir.Magnitude > 1 then
					horizDir = horizDir.Unit
				end

				local vertInput = state.flyVerticalAxis
				if not state.glideActive then
					if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
						vertInput = 1
					elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
						vertInput = -1
					end
				end

				local nextX = root.Position.X + (horizDir.X * state.flySpeed * stepDt)
				local nextZ = root.Position.Z + (horizDir.Z * state.flySpeed * stepDt)
				local nextY = root.Position.Y

				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero

				if state.glideActive then
					local speedRatio = math.clamp(horizDir.Magnitude, 0, 1)
					local vy = -(state.glideFallSpeed * math.max(0.25, 1 - 0.55 * speedRatio))
					nextY = root.Position.Y + (vy * stepDt)
				elseif state.hoverLockActive then
					if state.hoverTargetY == nil then
						state.hoverTargetY = root.Position.Y
					end
					if math.abs(vertInput) > 0.03 then
						state.hoverTargetY += vertInput * state.flySpeed * stepDt
					end
					nextY = state.hoverTargetY
				else
					state.hoverTargetY = nil
					if math.abs(vertInput) > 0.03 then
						nextY = root.Position.Y + (vertInput * state.flySpeed * stepDt)
					end
				end

				local nextPos = Vector3.new(nextX, nextY, nextZ)

				if state.shiftLockEnabled then
					local camLook = camera.CFrame.LookVector
					local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
					if flatLook.Magnitude > 0.001 then
						root.CFrame = CFrame.lookAt(nextPos, nextPos + flatLook.Unit)
					else
						root.CFrame = CFrame.new(nextPos)
					end
				elseif horizDir.Magnitude > 0.01 then
					root.CFrame = CFrame.lookAt(nextPos, nextPos + horizDir)
				else
					local curLook = root.CFrame.LookVector
					local flatCurLook = Vector3.new(curLook.X, 0, curLook.Z)
					if flatCurLook.Magnitude > 0.001 then
						root.CFrame = CFrame.lookAt(nextPos, nextPos + flatCurLook.Unit)
					else
						root.CFrame = CFrame.new(nextPos)
					end
				end
			end
		elseif state.shiftLockEnabled and root and hum and hum.Health > 0 then
			alignCharacterToCameraYaw(root, hum)
		end

		if state.spectateEnabled then
			local target = state.spectateTarget
			if not target or target.Parent ~= Players then
				cycleTarget(1)
				refreshPlayerRecommendations()
			else
				if now <= state.spectateEnforceUntil then
					forceCameraToTarget(target)
				else
					local targetHum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
					if targetHum and camera.CameraSubject ~= targetHum then
						camera.CameraType = Enum.CameraType.Custom
						camera.CameraSubject = targetHum
					end
				end
				if state.spectateWindowOpen then
					updateSpectateStats()
				end
			end
		end
	end

	if (now - lastEspTick) >= state.espInterval then
		lastEspTick = now
		updateDrawingEsp()
	end
end))

table.insert(connections, RunService.Heartbeat:Connect(function()
	if not state.trailEnabled then
		return
	end
	local now = os.clock()
	if (now - lastTrailTick) < state.tickInterval then
		return
	end
	lastTrailTick = now

	for plr, tState in pairs(playerStates) do
		if state.onlyLocalPlayer and plr ~= localPlayer then
			clearPlayerTrails(tState)
			continue
		end

		if plr.Parent == Players and tState.alive and tState.char and tState.char.Parent and tState.root and tState.root.Parent then
			local hum = tState.char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local pos = tState.root.Position
				if not tState.lastGroundAnchor then
					tState.lastGroundAnchor = pos
				end

				local grounded, floorPos, floorNormal = isGroundedNow(tState.root, hum)
				if not grounded then
					if not tState.inJumpCycle then
						tState.inJumpCycle = true
						local startFloor, _, okFloor = probeFloorBelow(tState.lastGroundAnchor)
						local startPos = if okFloor and startFloor then (startFloor + Vector3.new(0, 0.12, 0)) else tState.lastGroundAnchor
						emitLiveAirSpan(tState, startPos, pos)
						tState.lastAirPoint = pos
					else
						local prevAir = tState.lastAirPoint or pos
						if (pos - prevAir).Magnitude >= state.airStepMinDist then
							emitLiveAirSpan(tState, prevAir, pos)
							tState.lastAirPoint = pos
						end
					end
				else
					if tState.inJumpCycle then
						local prevAir = tState.lastAirPoint
						local landPos = if floorPos then (floorPos + Vector3.new(0, 0.12, 0)) else pos
						if prevAir then
							emitLiveAirSpan(tState, prevAir, landPos)
						end
						tState.inJumpCycle = false
						tState.lastAirPoint = nil
						tState.lastGroundAnchor = pos
					else
						local delta = pos - tState.lastGroundAnchor
						local threshold = if TRAIL_STYLES[state.styleIndex] == "Passos MM2" then state.stepStride else state.lineMinDist
						if delta.Magnitude >= threshold then
							emitGroundSpan(tState, tState.root, tState.lastGroundAnchor, pos, floorPos, floorNormal)
							tState.lastGroundAnchor = pos
						end
					end
				end
			end
		end
	end
end))

local function cleanupAll()
	state.freeCamEnabled = false
	state.freeCamPos = nil
	resetFreeCamJoystick()
	activeFreeCamLookInput = nil
	state.freeCamVertHold = 0
	applyFreeCamCharacterPause(false)
	disarmFly()
	state.speedPowerEnabled = false
	state.shiftLockEnabled = false
	state.shiftLockFloatVisible = false
	state.powerButtonsFloatVisible = false
	state.powerDialOpen = false
	state.powerDialMode = "SPEED"
	state.keepFlyingOnGround = false
	state.lowGravityEnabled = false
	state.hitboxExpandEnabled = false
	state.camFov = 70
	state.trailEnabled = false
	state.espEnabled = false

	workspace.Gravity = BASE_GRAVITY
	restoreHitboxSizes()

	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
		if state.baseWalkSpeed ~= nil then
			hum.WalkSpeed = state.baseWalkSpeed
		end
		if state.baseJumpPower ~= nil then
			hum.JumpPower = state.baseJumpPower
		end
	end

	for _, c in ipairs(charHookConns) do
		c:Disconnect()
	end
	table.clear(charHookConns)

	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	table.clear(connections)

	local toRemove = {}
	for plr in pairs(playerStates) do
		table.insert(toRemove, plr)
	end
	for _, plr in ipairs(toRemove) do
		untrackPlayerTrail(plr)
	end

	table.clear(usedColorKeys)
	usedColorKeys[colorToKey(LOCAL_TRAIL_COLOR)] = "LOCAL_RESERVED"
	clearAllWorldTrails()
	clearAllEsp()

	if freeCamMasterGui then
		freeCamMasterGui:Destroy()
	end
	if flyFloatGui then
		flyFloatGui:Destroy()
	end
	if powerButtonsGui then
		powerButtonsGui:Destroy()
	end
	if shiftLockFloatGui then
		shiftLockFloatGui:Destroy()
	end
	if statsGui then
		statsGui:Destroy()
	end
	if specGui then
		specGui:Destroy()
	end
end

env.__THS_SEMI_ADMIN_STOP = cleanupAll
