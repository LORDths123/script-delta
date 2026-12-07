--!strict
-- ==========================================================
-- AIMBOT LITE V55 + SILENT AIM HK (RAYFIELD PRESERVADO)
-- Mantem a UI Rayfield e funcoes originais + SilentAim HK.
-- ==========================================================

local success, err = pcall(function()
	local StarterGui = game:GetService("StarterGui")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")

	local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

	local Rayfield: any = nil
	local ok, result = pcall(function()
		return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
	end)
	if ok and result then
		Rayfield = result
	else
		ok, result = pcall(function()
			return loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source"))()
		end)
		if ok and result then
			Rayfield = result
		end
	end

	if not Rayfield then
		StarterGui:SetCore("SendNotification", {
			Title = "Erro",
			Text = "Nao foi possivel carregar o painel.",
			Duration = 5,
		})
		return
	end

	local Window = Rayfield:CreateWindow({
		Name = "AIMDEX V9",
		LoadingTitle = "AIMDEX V9",
		LoadingSubtitle = "Bernardo Pereira Carvalho",
		TouchCompatible = true,
	})

	-- Variaveis originais + SilentAim HK
	local aimbot = false
	local aimassist = false
	local silentaimhk = false
	local showfov = false
	local spin = false
	local fov = 150
	local spinspeed = 10
	local esp = false
	local tracer = false
	local espcolor = Color3.fromRGB(255, 255, 255)
	local noclip = false
	local aimPartName = "Head"
	local speedValue = 16
	local silentTarget: BasePart? = nil

	local ESP_Folder = Instance.new("Folder")
	ESP_Folder.Name = "AIMDEX_ESP_System"
	pcall(function()
		ESP_Folder.Parent = game:GetService("CoreGui")
	end)
	if not ESP_Folder.Parent then
		ESP_Folder.Parent = localPlayer:WaitForChild("PlayerGui")
	end

	local TracerGui = Instance.new("ScreenGui")
	TracerGui.Name = "Tracers"
	TracerGui.Parent = ESP_Folder
	TracerGui.IgnoreGuiInset = true

	local BAR_WORLD_HEIGHT = 5

	type EspEntry = {
		highlight: Highlight,
		billboardInfo: BillboardGui,
		billboardHealth: BillboardGui,
		tracerLine: Frame,
		connection: RBXScriptConnection,
	}

	local espObjects: { [Player]: EspEntry } = {}

	local function limparEspJogador(plr: Player)
		local obj = espObjects[plr]
		if obj then
			if obj.connection and obj.connection.Connected then
				obj.connection:Disconnect()
			end
			if obj.highlight then
				obj.highlight:Destroy()
			end
			if obj.billboardInfo then
				obj.billboardInfo:Destroy()
			end
			if obj.billboardHealth then
				obj.billboardHealth:Destroy()
			end
			if obj.tracerLine then
				obj.tracerLine:Destroy()
			end
			espObjects[plr] = nil
		end
	end

	local function criarESP(plr: Player)
		if plr == localPlayer then
			return
		end
		limparEspJogador(plr)

		local highlight = Instance.new("Highlight")
		highlight.Name = plr.Name .. "_Highlight"
		highlight.FillTransparency = 1
		highlight.OutlineColor = espcolor
		highlight.OutlineTransparency = 0
		highlight.Enabled = esp
		highlight.Parent = ESP_Folder

		local billboardInfo = Instance.new("BillboardGui")
		billboardInfo.Name = plr.Name .. "_Info"
		billboardInfo.Size = UDim2.new(0, 200, 0, 48)
		billboardInfo.StudsOffset = Vector3.new(0, 2.5, 0)
		billboardInfo.AlwaysOnTop = true
		billboardInfo.MaxDistance = 2000
		billboardInfo.Enabled = false
		billboardInfo.Parent = ESP_Folder

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
		nameLabel.Position = UDim2.new(0, 0, 0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = plr.Name
		nameLabel.TextColor3 = espcolor
		nameLabel.Font = Enum.Font.Code
		nameLabel.TextSize = 14
		nameLabel.TextScaled = false
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.Parent = billboardInfo

		local distLabel = Instance.new("TextLabel")
		distLabel.Size = UDim2.new(1, 0, 0.5, 0)
		distLabel.Position = UDim2.new(0, 0, 0.5, 0)
		distLabel.BackgroundTransparency = 1
		distLabel.Text = ""
		distLabel.TextColor3 = espcolor
		distLabel.Font = Enum.Font.Code
		distLabel.TextSize = 14
		distLabel.TextScaled = false
		distLabel.TextXAlignment = Enum.TextXAlignment.Center
		distLabel.Parent = billboardInfo

		local billboardHealth = Instance.new("BillboardGui")
		billboardHealth.Name = plr.Name .. "_HealthBar"
		billboardHealth.AlwaysOnTop = true
		billboardHealth.MaxDistance = 2000
		billboardHealth.Enabled = false
		billboardHealth.Parent = ESP_Folder

		local healthBg = Instance.new("Frame")
		healthBg.Name = "HealthBg"
		healthBg.Size = UDim2.new(1, 0, 1, 0)
		healthBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
		healthBg.BorderSizePixel = 0
		healthBg.Parent = billboardHealth

		local healthBar = Instance.new("Frame")
		healthBar.Name = "HealthBar"
		healthBar.Size = UDim2.new(1, 0, 1, 0)
		healthBar.Position = UDim2.new(0, 0, 1, 0)
		healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		healthBar.BorderSizePixel = 0
		healthBar.AnchorPoint = Vector2.new(0, 1)
		healthBar.Parent = healthBg

		local tracerLine = Instance.new("Frame")
		tracerLine.Name = "TracerLine"
		tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
		tracerLine.BackgroundColor3 = espcolor
		tracerLine.BorderSizePixel = 0
		tracerLine.Visible = false
		tracerLine.Parent = TracerGui

		local connection = RunService.RenderStepped:Connect(function()
			local cam = Workspace.CurrentCamera
			local character = plr.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			local hrp = character and character:FindFirstChild("HumanoidRootPart")

			if cam and character and hum and hrp and hrp:IsA("BasePart") and hum.Health > 0 then
				local headInst = character:FindFirstChild("Head")
				local anchorPart: BasePart = if headInst and headInst:IsA("BasePart") then headInst else hrp

				billboardInfo.Adornee = anchorPart
				billboardHealth.Adornee = anchorPart
				highlight.Parent = character

				local barBottom = anchorPart.Position
				local barTop = anchorPart.Position + Vector3.new(0, BAR_WORLD_HEIGHT, 0)
				local screenBottom, onBottom = cam:WorldToViewportPoint(barBottom)
				local screenTop, onTop = cam:WorldToViewportPoint(barTop)
				if onBottom and onTop then
					local barPixelHeight = math.abs(screenTop.Y - screenBottom.Y)
					billboardHealth.Size = UDim2.new(0, 4, 0, math.max(barPixelHeight, 1))
					billboardHealth.StudsOffset = Vector3.new(1.5, -BAR_WORLD_HEIGHT / 2, 0)
				end

				local maxH = math.max(hum.MaxHealth, 1)
				local healthPct = math.clamp(hum.Health / maxH, 0, 1)
				healthBar.Size = UDim2.new(1, 0, healthPct, 0)
				healthBar.BackgroundColor3 = Color3.new(1 - healthPct, healthPct, 0)

				local myChar = localPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if myRoot and myRoot:IsA("BasePart") then
					local dist = math.floor((myRoot.Position - hrp.Position).Magnitude)
					distLabel.Text = tostring(dist) .. " studs"
				else
					distLabel.Text = ""
				end

				highlight.Enabled = esp
				billboardInfo.Enabled = esp
				billboardHealth.Enabled = esp
				highlight.OutlineColor = espcolor
				nameLabel.TextColor3 = espcolor
				distLabel.TextColor3 = espcolor

				if tracer and esp then
					local vector, onScreen = cam:WorldToViewportPoint(hrp.Position)
					if onScreen and vector.Z > 0 then
						tracerLine.Visible = true
						local bottomCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
						local targetPos = Vector2.new(vector.X, vector.Y)
						local distance = (bottomCenter - targetPos).Magnitude
						tracerLine.Size = UDim2.new(0, 2, 0, distance)
						local center = (bottomCenter + targetPos) / 2
						tracerLine.Position = UDim2.new(0, center.X, 0, center.Y)
						local angle = math.atan2(targetPos.Y - bottomCenter.Y, targetPos.X - bottomCenter.X)
						tracerLine.Rotation = math.deg(angle) + 90
					else
						tracerLine.Visible = false
					end
				else
					tracerLine.Visible = false
				end
			else
				billboardInfo.Adornee = nil
				billboardHealth.Adornee = nil
				highlight.Parent = ESP_Folder
				tracerLine.Visible = false
			end
		end)

		espObjects[plr] = {
			highlight = highlight,
			billboardInfo = billboardInfo,
			billboardHealth = billboardHealth,
			tracerLine = tracerLine,
			connection = connection,
		}
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		criarESP(plr)
	end
	Players.PlayerAdded:Connect(criarESP)
	Players.PlayerRemoving:Connect(limparEspJogador)

	-- Circulo de FOV no centro exato
	local fovGui = Instance.new("ScreenGui")
	fovGui.Name = "AIMDEX_FOV_Gui"
	fovGui.IgnoreGuiInset = true
	pcall(function()
		fovGui.Parent = game:GetService("CoreGui")
	end)
	if not fovGui.Parent then
		fovGui.Parent = localPlayer:WaitForChild("PlayerGui")
	end

	local fovCircle = Instance.new("Frame")
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
	fovCircle.BackgroundTransparency = 1
	fovCircle.Visible = false
	fovCircle.Parent = fovGui

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = fovCircle

	local fovStroke = Instance.new("UIStroke")
	fovStroke.Color = Color3.new(1, 1, 1)
	fovStroke.Thickness = 1
	fovStroke.Transparency = 0.3
	fovStroke.Parent = fovCircle

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true

	local function toScreen(cam: Camera, pos: Vector3): (Vector2, boolean)
		local v, on = cam:WorldToViewportPoint(pos)
		return Vector2.new(v.X, v.Y), on and v.Z > 0
	end

	local function isTargetVisible(cam: Camera, part: BasePart): boolean
		local filter: { Instance } = {}
		if localPlayer.Character then
			table.insert(filter, localPlayer.Character)
		end
		if part.Parent then
			table.insert(filter, part.Parent)
		end
		rayParams.FilterDescendantsInstances = filter

		local camPos = cam.CFrame.Position
		local delta = part.Position - camPos
		local dist = delta.Magnitude
		if dist <= 0.1 then
			return true
		end
		local hit = Workspace:Raycast(camPos, delta.Unit * dist, rayParams)
		return hit == nil
	end

	local function encontrarAlvoNoFov(cam: Camera): BasePart?
		local closest: BasePart? = nil
		local minDist = fov
		local center = cam.ViewportSize * 0.5

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer and p.Character then
				local pHum = p.Character:FindFirstChildOfClass("Humanoid")
				if not pHum or pHum.Health <= 0 then
					continue
				end
				local targetPart = p.Character:FindFirstChild(aimPartName) or p.Character:FindFirstChild("Head")
				if targetPart and targetPart:IsA("BasePart") then
					local pos, on = toScreen(cam, targetPart.Position)
					if on then
						local d = (pos - center).Magnitude
						if d < minDist and isTargetVisible(cam, targetPart) then
							minDist = d
							closest = targetPart
						end
					end
				end
			end
		end
		return closest
	end

	-- Hook do SilentAim HK via __namecall quando o executor suporta
	pcall(function()
		local g = getgenv and getgenv() or _G
		local hookFn = g.hookmetamethod
		local getNamecall = g.getnamecallmethod
		if type(hookFn) == "function" and type(getNamecall) == "function" then
			local oldNamecall: any
			oldNamecall = hookFn(game, "__namecall", function(self: Instance, ...: any)
				if silentaimhk and silentTarget and silentTarget.Parent then
					local method = getNamecall()
					if method == "Raycast" and self == Workspace then
						local args = { ... }
						if typeof(args[1]) == "Vector3" then
							args[2] = (silentTarget.Position - args[1]).Unit * 1000
							return oldNamecall(self, table.unpack(args))
						end
					elseif method == "FindPartOnRayWithIgnoreList" and self == Workspace then
						local args = { ... }
						if typeof(args[1]) == "Ray" then
							local r: Ray = args[1]
							args[1] = Ray.new(r.Origin, (silentTarget.Position - r.Origin).Unit * 1000)
							return oldNamecall(self, table.unpack(args))
						end
					end
				end
				return oldNamecall(self, ...)
			end)
		end
	end)

	-- Loop principal
	RunService.RenderStepped:Connect(function(delta: number)
		local cam = Workspace.CurrentCamera
		local char = localPlayer.Character

		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.WalkSpeed ~= speedValue then
				hum.WalkSpeed = speedValue
			end
		end

		if cam then
			if silentaimhk then
				silentTarget = encontrarAlvoNoFov(cam)
			else
				silentTarget = nil
			end

			if aimbot or aimassist then
				local closest = silentTarget or encontrarAlvoNoFov(cam)
				if closest then
					local targetPos = closest.Position
					if aimbot then
						cam.CFrame = CFrame.new(cam.CFrame.Position, targetPos)
					elseif aimassist then
						cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, targetPos), 0.3)
					end
				end
			end
		end

		if spin and char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hrp:IsA("BasePart") then
				if hum.AutoRotate then
					hum.AutoRotate = false
				end
				hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinspeed * 60 * delta), 0)
			end
		elseif char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and not hum.AutoRotate then
				hum.AutoRotate = true
			end
		end

		if showfov then
			local diameter = fov * 2
			fovCircle.Size = UDim2.new(0, diameter, 0, diameter)
			fovCircle.Visible = true
		else
			fovCircle.Visible = false
		end
	end)

	RunService.Stepped:Connect(function()
		if noclip and localPlayer.Character then
			for _, v in ipairs(localPlayer.Character:GetDescendants()) do
				if v:IsA("BasePart") and v.CanCollide then
					v.CanCollide = false
				end
			end
		end
	end)

	-- Interface Rayfield (abas, toggles, sliders e botoes preservados + SilentAim HK)
	local t1 = Window:CreateTab("Combate")
	t1:CreateToggle({
		Name = "SilentAim HK",
		CurrentValue = false,
		Callback = function(v: boolean)
			silentaimhk = v
		end,
	})
	t1:CreateToggle({
		Name = "AIMBOT Principal",
		CurrentValue = false,
		Callback = function(v: boolean)
			aimbot = v
		end,
	})
	t1:CreateToggle({
		Name = "Assistencia de Mira (Aim)",
		CurrentValue = false,
		Callback = function(v: boolean)
			aimassist = v
		end,
	})
	t1:CreateSlider({
		Name = "FOV do Aimbot / Silent HK",
		Range = { 0, 300 },
		Increment = 1,
		Suffix = " px",
		CurrentValue = 150,
		Callback = function(v: number)
			fov = v
		end,
	})
	t1:CreateToggle({
		Name = "Mostrar FOV",
		CurrentValue = false,
		Callback = function(v: boolean)
			showfov = v
		end,
	})
	t1:CreateToggle({
		Name = "Spin Bot (Giro)",
		CurrentValue = false,
		Callback = function(v: boolean)
			spin = v
		end,
	})
	t1:CreateSlider({
		Name = "Velocidade do Spin",
		Range = { 1, 50 },
		Increment = 1,
		Suffix = "x",
		CurrentValue = 10,
		Callback = function(v: number)
			spinspeed = v
		end,
	})

	t1:CreateButton({
		Name = "Cabeca",
		Callback = function()
			aimPartName = "Head"
			Rayfield:Notify({ Title = "Aimbot / Silent HK", Content = "Alvo direcionado para Cabeca", Duration = 2 })
		end,
	})
	t1:CreateButton({
		Name = "Peito",
		Callback = function()
			aimPartName = "UpperTorso"
			Rayfield:Notify({ Title = "Aimbot / Silent HK", Content = "Alvo direcionado para Peito", Duration = 2 })
		end,
	})
	t1:CreateButton({
		Name = "Perna",
		Callback = function()
			aimPartName = "LeftLowerLeg"
			Rayfield:Notify({ Title = "Aimbot / Silent HK", Content = "Alvo direcionado para Perna", Duration = 2 })
		end,
	})

	local t2 = Window:CreateTab("Visuais")
	t2:CreateToggle({
		Name = "Master ESP",
		CurrentValue = false,
		Callback = function(v: boolean)
			esp = v
		end,
	})
	t2:CreateToggle({
		Name = "ESP Tracer (Linhas)",
		CurrentValue = false,
		Callback = function(v: boolean)
			tracer = v
		end,
	})
	t2:CreateColorPicker({
		Name = "Cor do ESP",
		Color = espcolor,
		Callback = function(v: Color3)
			espcolor = v
			for _, obj in ipairs(ESP_Folder:GetDescendants()) do
				if obj:IsA("Highlight") then
					obj.OutlineColor = v
				elseif obj:IsA("TextLabel") then
					obj.TextColor3 = v
				end
			end
			for _, line in ipairs(TracerGui:GetDescendants()) do
				if line:IsA("Frame") and line.Name == "TracerLine" then
					line.BackgroundColor3 = v
				end
			end
		end,
	})

	local t3 = Window:CreateTab("Movimentacao")
	t3:CreateToggle({
		Name = "Noclip",
		CurrentValue = false,
		Callback = function(v: boolean)
			noclip = v
			if not v and localPlayer.Character then
				for _, p in ipairs(localPlayer.Character:GetDescendants()) do
					if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
						p.CanCollide = true
					end
				end
			end
		end,
	})
	t3:CreateButton({
		Name = "Ajustar Colisao",
		Callback = function()
			if not noclip then
				Rayfield:Notify({ Title = "Aviso", Content = "Ative o Noclip primeiro.", Duration = 3 })
				return
			end
			if localPlayer.Character then
				for _, p in ipairs(localPlayer.Character:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then
						p.CanCollide = false
					end
				end
			end
			Rayfield:Notify({ Title = "OK", Content = "Colisao ajustada.", Duration = 2 })
		end,
	})
	t3:CreateSlider({
		Name = "Velocidade",
		Range = { 0, 300 },
		Increment = 1,
		Suffix = " studs/s",
		CurrentValue = 16,
		Callback = function(v: number)
			speedValue = v
		end,
	})

	local t4 = Window:CreateTab("Sistema & IA")
	t4:CreateButton({
		Name = "Modo Rapido (Fast Mode)",
		Callback = function()
			pcall(function()
				local l = game:GetService("Lighting")
				l.GlobalShadows = false
				l.Brightness = 2
				for _, v in ipairs(l:GetChildren()) do
					if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") then
						(v :: any).Enabled = false
					end
				end
				for _, v in ipairs(Workspace:GetDescendants()) do
					if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") then
						v.Enabled = false
					end
					if v:IsA("BasePart") and v.Material ~= Enum.Material.SmoothPlastic then
						v.Material = Enum.Material.SmoothPlastic
					end
				end
			end)
			Rayfield:Notify({ Title = "Fast Mode", Content = "Otimizacao aplicada.", Duration = 3 })
		end,
	})
	t4:CreateButton({
		Name = "MODO AIM LITE",
		Callback = function()
			pcall(function()
				local l = game:GetService("Lighting")
				l.GlobalShadows = false
				l.Brightness = 2
				l.FogEnd = 10000
				l.ClockTime = 14
				l.Ambient = Color3.new(1, 1, 1)
				l.OutdoorAmbient = Color3.new(1, 1, 1)
				for _, v in ipairs(l:GetChildren()) do
					if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") then
						(v :: any).Enabled = false
					end
				end
				for _, v in ipairs(Workspace:GetDescendants()) do
					if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
						v.Enabled = false
					end
					if v:IsA("BasePart") then
						v.Material = Enum.Material.SmoothPlastic
					end
					if v:IsA("Decal") or v:IsA("Texture") then
						v.Transparency = 1
					end
				end
			end)
			Rayfield:Notify({ Title = " AIMBOT LITE ATIVADO", Content = "Otimizacao maxima estabelecida, senhor.", Duration = 4 })
		end,
	})

	local fpsGui = Instance.new("ScreenGui")
	fpsGui.Name = "AIMDEX_FPS_Gui"
	pcall(function()
		fpsGui.Parent = game:GetService("CoreGui")
	end)
	if not fpsGui.Parent then
		fpsGui.Parent = localPlayer:WaitForChild("PlayerGui")
	end

	local fpsFrame = Instance.new("Frame")
	fpsFrame.Size = UDim2.new(0, 140, 0, 24)
	fpsFrame.Position = UDim2.new(1, -150, 0, 10)
	fpsFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	fpsFrame.BackgroundTransparency = 0.4
	fpsFrame.BorderSizePixel = 0
	fpsFrame.Visible = false
	fpsFrame.Parent = fpsGui

	local fpsStroke = Instance.new("UIStroke")
	fpsStroke.Color = Color3.fromRGB(255, 255, 255)
	fpsStroke.Thickness = 1
	fpsStroke.Transparency = 0.7
	fpsStroke.Parent = fpsFrame

	local fpsLabel = Instance.new("TextLabel")
	fpsLabel.Size = UDim2.new(1, -4, 1, 0)
	fpsLabel.Position = UDim2.new(0, 2, 0, 0)
	fpsLabel.BackgroundTransparency = 1
	fpsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	fpsLabel.Font = Enum.Font.Code
	fpsLabel.TextSize = 11
	fpsLabel.TextXAlignment = Enum.TextXAlignment.Center
	fpsLabel.Text = "FPS: -- | Ping: --"
	fpsLabel.Parent = fpsFrame

	t4:CreateToggle({
		Name = "Monitor de FPS",
		CurrentValue = false,
		Callback = function(v: boolean)
			fpsFrame.Visible = v
		end,
	})

	local fc, tt = 0, 0
	RunService.Heartbeat:Connect(function(delta: number)
		fc += 1
		tt += delta
		if tt >= 0.5 then
			local fps = math.floor(fc / tt)
			local ping = math.floor(localPlayer:GetNetworkPing() * 1000)
			fpsLabel.Text = string.format("FPS: %d | Ping: %d ms", fps, ping)
			fc = 0
			tt = 0
		end
	end)

	Rayfield:Notify({
		Title = "AIMBOT LITE V55",
		Content = "AIMBOT LITE V55 CRIADO POR @thalisson.ths.",
		Duration = 5,
	})
end)

if not success then
	warn("Erro: " .. tostring(err))
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Erro AIMBOT",
			Text = tostring(err),
			Duration = 10,
		})
	end)
end
