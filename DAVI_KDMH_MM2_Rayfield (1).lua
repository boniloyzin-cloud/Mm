-- DAVI_KDMH // Murder Mystery 2 (Rayfield Edition)
-- Branded & Maintained by DAVI

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local PhysicsService = game:GetService("PhysicsService")

local localPlayer = Players.LocalPlayer
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Window = Rayfield:CreateWindow({
   Name = "DAVI_KDMH",
   Icon = 0,
   LoadingTitle = "DAVI_KDMH // MM2",
   LoadingSubtitle = "by DAVI",
   Theme = "Default",
   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "DAVI_KDMH_Configs",
      FileName = "MM2_Config"
   },
   KeySystem = false
})

-- ==========================================
-- SHARED STATE & HELPERS
-- ==========================================
local fovEnabled = false
local fovValue = 100
local walkSpeedEnabled = false
local walkSpeedValue = 30
local jumpPowerEnabled = false
local jumpPowerValue = 100
local noclipEnabled = false
local infJumpEnabled = false
local flyEnabled = false
local flySpeed = 80

local noclipKey = nil
local flyKey = nil
local shootKey = nil
local camlockKey = nil
local grabGunKey = nil

local comboBtnRefs = {}

-- Screen Buttons Container
local oldBtns = game.CoreGui:FindFirstChild("DAVI_KDMH_ScreenBtns")
if oldBtns then oldBtns:Destroy() end
local btnGui = Instance.new("ScreenGui")
btnGui.Name = "DAVI_KDMH_ScreenBtns"
btnGui.ResetOnSpawn = false
btnGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
btnGui.DisplayOrder = 99
btnGui.IgnoreGuiInset = true
btnGui.Parent = game.CoreGui

local btnSound = Instance.new("Sound")
btnSound.SoundId = "rbxassetid://86169980872189"
btnSound.Volume = 0.7
btnSound.Parent = SoundService

local function makeDraggableButton(key, pos, size, text, onClick)
	if comboBtnRefs[key] then
		comboBtnRefs[key].btn:Destroy()
		comboBtnRefs[key] = nil
	end

	local btn = Instance.new("TextButton", btnGui)
	btn.Name = "DAVIBtn_" .. key
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = Color3.fromRGB(15, 5, 5)
	btn.BackgroundTransparency = 0.45
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 2.5
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local grad = Instance.new("UIGradient", stroke)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
	})

	local lbl = Instance.new("TextLabel", btn)
	lbl.Name = "Lbl"
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = math.max(10, size.Y.Offset * 0.14)
	lbl.TextYAlignment = Enum.TextYAlignment.Center
	lbl.TextXAlignment = Enum.TextXAlignment.Center
	lbl.TextStrokeTransparency = 0.5
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)

	local lblGrad = Instance.new("UIGradient", lbl)
	lblGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 30, 30)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 0, 0))
	})
	lblGrad.Rotation = 90

	local ref = { btn = btn, key = key, stroke = stroke, strokeGrad = grad, lbl = lbl, img = nil, onClick = onClick }
	comboBtnRefs[key] = ref

	local dragInput, dragStart, startPos
	local dragged = false
	btn.InputBegan:Connect(function(input)
		if dragInput then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = btn.AbsolutePosition
			dragged = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input ~= dragInput then return end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		if not dragged and delta.Magnitude < 10 then return end
		dragged = true
		local vp = Workspace.CurrentCamera.ViewportSize
		local sz = btn.AbsoluteSize
		btn.Position = UDim2.fromOffset(
			math.clamp(startPos.X + delta.X, 0, vp.X - sz.X),
			math.clamp(startPos.Y + delta.Y, 0, vp.Y - sz.Y)
		)
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input ~= dragInput then return end
		local wasDragged = dragged
		dragInput = nil
		dragged = false
		if not wasDragged then
			btnSound:Play()
			if onClick then onClick() end
		end
	end)

	return ref
end

local function attachBtnIcon(ref, assetId)
	local img = Instance.new("ImageLabel", ref.btn)
	img.Name = "SpinImg"
	img.Size = UDim2.new(0, 56, 0, 56)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.new(0.5, 0, 0.42, 0)
	img.BackgroundTransparency = 1
	img.Image = "rbxassetid://" .. tostring(assetId)
	img.ScaleType = Enum.ScaleType.Fit
	img.ImageColor3 = Color3.fromRGB(180, 0, 0)
	ref.img = img
	ref.lbl.Size = UDim2.new(1, 0, 0, 20)
	ref.lbl.Position = UDim2.new(0, 0, 1, -20)
	ref.lbl.TextSize = 12
end

RunService.RenderStepped:Connect(function()
	local rot = (tick() * 90) % 360
	for _, ref in pairs(comboBtnRefs) do
		if ref.strokeGrad and ref.strokeGrad.Parent then
			ref.strokeGrad.Rotation = rot
		end
	end
end)

-- ==========================================
-- TAB 1: PLAYER
-- ==========================================
local PlayerTab = Window:CreateTab("Player", 4483362458)

PlayerTab:CreateSection("Walk Speed")
local wsConn = nil
local function updateWS()
	if not walkSpeedEnabled then return end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed ~= walkSpeedValue then
		hum.WalkSpeed = walkSpeedValue
	end
end

PlayerTab:CreateToggle({
	Name = "Walk Speed Enabled",
	CurrentValue = false,
	Flag = "WalkSpeedToggle",
	Callback = function(val)
		walkSpeedEnabled = val
		if val then
			if wsConn then wsConn:Disconnect() end
			wsConn = RunService.RenderStepped:Connect(updateWS)
		else
			if wsConn then wsConn:Disconnect(); wsConn = nil end
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = 16 end
		end
	end
})

PlayerTab:CreateSlider({
	Name = "Walk Speed",
	Range = {16, 200},
	Increment = 1,
	Suffix = " stud/s",
	CurrentValue = 30,
	Flag = "WalkSpeedSlider",
	Callback = function(val)
		walkSpeedValue = val
	end
})

PlayerTab:CreateSection("Jump Power")
local jpConn = nil
local function updateJP()
	if not jumpPowerEnabled then return end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.JumpPower ~= jumpPowerValue then
		hum.JumpPower = jumpPowerValue
	end
end

PlayerTab:CreateToggle({
	Name = "Jump Power Enabled",
	CurrentValue = false,
	Flag = "JumpPowerToggle",
	Callback = function(val)
		jumpPowerEnabled = val
		if val then
			if jpConn then jpConn:Disconnect() end
			jpConn = RunService.RenderStepped:Connect(updateJP)
		else
			if jpConn then jpConn:Disconnect(); jpConn = nil end
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.JumpPower = 50 end
		end
	end
})

PlayerTab:CreateSlider({
	Name = "Jump Power",
	Range = {10, 500},
	Increment = 5,
	Suffix = " pow",
	CurrentValue = 100,
	Flag = "JumpPowerSlider",
	Callback = function(val)
		jumpPowerValue = val
	end
})

PlayerTab:CreateSection("NoClip & Infinite Jump")
local noclipConn = nil
local ignoreParts = { FakeDual = true, FakeDualGun = true, HitboxVisual = true, VisualGoldDrop = true }
local function isAccessoryPart(part)
	local p = part.Parent
	while p do
		if p:IsA("Accessory") then return true end
		p = p.Parent
	end
	return false
end

local function startNoclip()
	if noclipConn then noclipConn:Disconnect() end
	noclipConn = RunService.Stepped:Connect(function()
		if not noclipEnabled then return end
		local char = localPlayer.Character
		if not char then return end
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") and not ignoreParts[desc.Name] and not isAccessoryPart(desc) then
				desc.CanCollide = false
			end
		end
	end)
end

local function stopNoclip()
	noclipEnabled = false
	if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
	task.defer(function()
		local char = localPlayer.Character
		if not char then return end
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") and not ignoreParts[desc.Name] and not isAccessoryPart(desc) then
				desc.CanCollide = desc.Name ~= "HumanoidRootPart"
			end
		end
	end)
end

local noclipToggleObj
noclipToggleObj = PlayerTab:CreateToggle({
	Name = "NoClip Enabled",
	CurrentValue = false,
	Flag = "NoClipToggle",
	Callback = function(val)
		noclipEnabled = val
		if val then startNoclip() else stopNoclip() end
		if comboBtnRefs.Noclip then
			comboBtnRefs.Noclip.lbl.Text = val and "NoClip\nON" or "NoClip\nOFF"
		end
	end
})

PlayerTab:CreateToggle({
	Name = "Load NoClip Screen Button",
	CurrentValue = false,
	Flag = "NoClipBtnToggle",
	Callback = function(val)
		if not val then
			if comboBtnRefs.Noclip then comboBtnRefs.Noclip.btn:Destroy(); comboBtnRefs.Noclip = nil end
			return
		end
		makeDraggableButton("Noclip", UDim2.new(0, 20, 0.5, -62), UDim2.new(0, 56, 0, 56), noclipEnabled and "NoClip\nON" or "NoClip\nOFF", function()
			noclipEnabled = not noclipEnabled
			noclipToggleObj:Set(noclipEnabled)
		end)
	end
})

PlayerTab:CreateKeybind({
	Name = "NoClip Keybind",
	CurrentKeybind = "None",
	HoldToInteract = false,
	Flag = "NoClipKeybind",
	Callback = function()
		noclipEnabled = not noclipEnabled
		noclipToggleObj:Set(noclipEnabled)
	end
})

local infJumpConn = nil
PlayerTab:CreateToggle({
	Name = "Infinite Jump Enabled",
	CurrentValue = false,
	Flag = "InfJumpToggle",
	Callback = function(val)
		infJumpEnabled = val
		if val then
			if infJumpConn then infJumpConn:Disconnect() end
			infJumpConn = UserInputService.JumpRequest:Connect(function()
				local char = localPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end)
		else
			if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
		end
	end
})

PlayerTab:CreateSection("Fly")
local flyConn, bodyVel, bodyGyro = nil, nil, nil
local function getMoveVec()
	local ok, res = pcall(function()
		local pm = localPlayer.PlayerScripts:FindFirstChild("PlayerModule")
		if pm and pm:FindFirstChild("ControlModule") then
			return require(pm.ControlModule):GetMoveVector()
		end
		return Vector3.zero
	end)
	return ok and res or Vector3.zero
end

local function startFly()
	if bodyVel then bodyVel:Destroy() end
	if bodyGyro then bodyGyro:Destroy() end
	if flyConn then flyConn:Disconnect(); flyConn = nil end

	local char = localPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	hum.PlatformStand = true
	bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(99999, 99999, 99999)
	bodyVel.Velocity = Vector3.zero
	bodyVel.Parent = hrp

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(99999, 99999, 99999)
	bodyGyro.P = 12500
	bodyGyro.Parent = hrp

	flyConn = RunService.RenderStepped:Connect(function()
		if not flyEnabled or not bodyVel then return end
		local cam = Workspace.CurrentCamera
		local vec = getMoveVec()
		local up = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then up = 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then up = -1 end

		if vec.Magnitude == 0 then
			local f, r = 0, 0
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then f = 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then f = -1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then r = 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then r = -1 end
			vec = Vector3.new(r, 0, -f)
		end

		local moveDir = Vector3.new(vec.X, up, vec.Z)
		if moveDir.Magnitude > 0 then
			bodyVel.Velocity = cam.CFrame:VectorToWorldSpace(moveDir.Unit) * flySpeed
		else
			bodyVel.Velocity = Vector3.zero
		end
		if bodyGyro then bodyGyro.CFrame = cam.CFrame end
	end)
end

local function stopFly()
	flyEnabled = false
	if flyConn then flyConn:Disconnect(); flyConn = nil end
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
	if bodyVel then bodyVel:Destroy(); bodyVel = nil end
	if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
end

local flyToggleObj
flyToggleObj = PlayerTab:CreateToggle({
	Name = "Fly Enabled",
	CurrentValue = false,
	Flag = "FlyToggle",
	Callback = function(val)
		flyEnabled = val
		if val then startFly() else stopFly() end
		if comboBtnRefs.Fly then
			comboBtnRefs.Fly.lbl.Text = val and "Fly\nON" or "Fly\nOFF"
		end
	end
})

PlayerTab:CreateSlider({
	Name = "Fly Speed",
	Range = {10, 300},
	Increment = 5,
	Suffix = " stud/s",
	CurrentValue = 80,
	Flag = "FlySpeedSlider",
	Callback = function(val)
		flySpeed = val
	end
})

PlayerTab:CreateToggle({
	Name = "Load Fly Screen Button",
	CurrentValue = false,
	Flag = "FlyBtnToggle",
	Callback = function(val)
		if not val then
			if comboBtnRefs.Fly then comboBtnRefs.Fly.btn:Destroy(); comboBtnRefs.Fly = nil end
			return
		end
		makeDraggableButton("Fly", UDim2.new(0, 20, 0.5, -4), UDim2.new(0, 56, 0, 56), flyEnabled and "Fly\nON" or "Fly\nOFF", function()
			flyEnabled = not flyEnabled
			flyToggleObj:Set(flyEnabled)
		end)
	end
})

PlayerTab:CreateKeybind({
	Name = "Fly Keybind",
	CurrentKeybind = "None",
	HoldToInteract = false,
	Flag = "FlyKeybind",
	Callback = function()
		flyEnabled = not flyEnabled
		flyToggleObj:Set(flyEnabled)
	end
})

PlayerTab:CreateSection("Camera")
PlayerTab:CreateToggle({
	Name = "FOV Enabled",
	CurrentValue = false,
	Flag = "FOVToggle",
	Callback = function(val)
		fovEnabled = val
		Workspace.CurrentCamera.FieldOfView = val and fovValue or 70
	end
})

PlayerTab:CreateSlider({
	Name = "Field of View",
	Range = {30, 120},
	Increment = 1,
	Suffix = "°",
	CurrentValue = 100,
	Flag = "FOVSlider",
	Callback = function(val)
		fovValue = val
		if fovEnabled then
			Workspace.CurrentCamera.FieldOfView = val
		end
	end
})

localPlayer.CharacterAdded:Connect(function()
	if walkSpeedEnabled then updateWS() end
	if jumpPowerEnabled then updateJP() end
end)

-- ==========================================
-- TAB 2: VISUAL
-- ==========================================
local VisualTab = Window:CreateTab("Visual", 4483362458)

VisualTab:CreateSection("Custom Crosshair")
local crosshairPresets = {
	["Red Crosshair"] = "5341007131",
	["Red Crosshair 2"] = "118814636385112",
	["Red Dot"] = "11770691141",
	["Blue Dot"] = "10891594349",
	["Sanrio Crosshair"] = "11720475063",
	["Triple T"] = "104359094015436",
	["Hollow Circle"] = "98322941706613",
	["Angel Triple T"] = "128878142732909",
	["Naruto Thingy 2"] = "11770890197",
	["Heart Pink Glow"] = "11767039725",
	["White Crosshair"] = "17200988910",
	["White Wings"] = "12902947168",
	["Purple Crosshair"] = "9214055123",
	["Purple Crosshair 2"] = "13318660422",
	["Heart Crosshair 2"] = "13318885193",
	["Purple Dabi"] = "101366086866631",
	["Arrow Crosshair"] = "83387422212665",
	["Arrows 2"] = "76324162026923",
	["Pixel Heart"] = "10878218308",
	["White Cross IDK"] = "10831379335",
	["White Dot Line"] = "8375241602",
}
local crosshairNames = {}
for name in pairs(crosshairPresets) do table.insert(crosshairNames, name) end
table.sort(crosshairNames)

local chEnabled = false
local chSpin = false
local chSpinSpeed = 1
local chSize = 30
local chId = "5341007131"
local chImg, chSpinConn = nil, nil

local function updateCrosshairSpin()
	if chSpinConn then chSpinConn:Disconnect(); chSpinConn = nil end
	if chSpin then
		chSpinConn = RunService.RenderStepped:Connect(function()
			if chImg and chImg.Parent and chImg.Visible then
				chImg.Rotation = (chImg.Rotation + 4 * chSpinSpeed) % 360
			end
		end)
	elseif chImg then
		chImg.Rotation = 0
	end
end

local function setupCrosshair()
	local old = game.CoreGui:FindFirstChild("DAVI_CrosshairDisplay")
	if old then old:Destroy() end
	local sg = Instance.new("ScreenGui", game.CoreGui)
	sg.Name = "DAVI_CrosshairDisplay"
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 25
	sg.IgnoreGuiInset = true

	chImg = Instance.new("ImageLabel", sg)
	chImg.AnchorPoint = Vector2.new(0.5, 0.5)
	chImg.Position = UDim2.new(0.5, 0, 0.5, 0)
	chImg.Size = UDim2.new(0, chSize, 0, chSize)
	chImg.BackgroundTransparency = 1
	chImg.Image = "rbxassetid://" .. chId
	chImg.ZIndex = 10
	chImg.Visible = false

	RunService.RenderStepped:Connect(function()
		if not chEnabled or not chImg or not chImg.Parent then return end
		chImg.Visible = (UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
	end)
	updateCrosshairSpin()
end

VisualTab:CreateToggle({
	Name = "Custom Crosshair (ShiftLock)",
	CurrentValue = false,
	Flag = "CrosshairToggle",
	Callback = function(val)
		chEnabled = val
		if val then
			setupCrosshair()
		else
			local old = game.CoreGui:FindFirstChild("DAVI_CrosshairDisplay")
			if old then old:Destroy() end
			if chSpinConn then chSpinConn:Disconnect(); chSpinConn = nil end
			chImg = nil
		end
	end
})

VisualTab:CreateDropdown({
	Name = "Select Crosshair Preset",
	Options = crosshairNames,
	CurrentOption = {"Red Crosshair"},
	MultipleOptions = false,
	Flag = "CrosshairPresetDropdown",
	Callback = function(opt)
		local choice = type(opt) == "table" and opt[1] or opt
		chId = crosshairPresets[choice] or "5341007131"
		if chImg and chImg.Parent then
			chImg.Image = "rbxassetid://" .. chId
		end
	end
})

VisualTab:CreateInput({
	Name = "Custom Crosshair Texture ID",
	CurrentValue = "",
	PlaceholderText = "Enter Decal/Texture ID...",
	RemoveTextAfterFocusLost = true,
	Flag = "CustomCrosshairInput",
	Callback = function(text)
		local id = text:match("%d+")
		if id then
			chId = id
			if chImg and chImg.Parent then
				chImg.Image = "rbxassetid://" .. chId
			end
		end
	end
})

VisualTab:CreateSlider({
	Name = "Crosshair Size",
	Range = {10, 150},
	Increment = 2,
	Suffix = " px",
	CurrentValue = 30,
	Flag = "CrosshairSizeSlider",
	Callback = function(val)
		chSize = val
		if chImg and chImg.Parent then
			chImg.Size = UDim2.new(0, chSize, 0, chSize)
		end
	end
})

VisualTab:CreateToggle({
	Name = "Crosshair Spin",
	CurrentValue = false,
	Flag = "CrosshairSpinToggle",
	Callback = function(val)
		chSpin = val
		updateCrosshairSpin()
	end
})

VisualTab:CreateSlider({
	Name = "Crosshair Spin Speed",
	Range = {1, 10},
	Increment = 1,
	Suffix = "x",
	CurrentValue = 1,
	Flag = "CrosshairSpinSpeedSlider",
	Callback = function(val)
		chSpinSpeed = val
	end
})

VisualTab:CreateSection("Custom Skybox")
local skyboxes = {
	["Red Skybox"] = "10318000595",
	["Black Breath"] = "129826851998944",
	["Skything"] = "90246620946502",
	["SON goku"] = "76338167951386",
	["pink 1"] = "95000769820905",
	["pink 2"] = "79734717339224",
	["Aurora"] = "11915636055",
	["white blue aura men"] = "18899181786",
	["Green"] = "5036205687",
	["Creepy"] = "6986847642",
	["midnight blue"] = "109118817560710",
	["purple sky"] = "136428068532091",
	["purple sky 2"] = "10206626164",
	["yellow peak"] = "5694322014",
	["turkiye peak"] = "12373010210",
}
local skyNames = {}
for name in pairs(skyboxes) do table.insert(skyNames, name) end
table.sort(skyNames)

local skyEnabled = false
local selectedSky = "10318000595"
local currentSkyObj = nil

local function applySky(id)
	if currentSkyObj then pcall(function() currentSkyObj:Destroy() end); currentSkyObj = nil end
	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA("Sky") then pcall(function() c:Destroy() end) end
	end
	local ok, sky = pcall(function()
		local s = Instance.new("Sky")
		local url = "rbxassetid://" .. tostring(id)
		s.SkyboxBk, s.SkyboxDn, s.SkyboxFt, s.SkyboxLf, s.SkyboxRt, s.SkyboxUp = url, url, url, url, url, url
		s.Parent = Lighting
		return s
	end)
	if ok then currentSkyObj = sky end
end

local function clearSky()
	if currentSkyObj then pcall(function() currentSkyObj:Destroy() end); currentSkyObj = nil end
	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA("Sky") then pcall(function() c:Destroy() end) end
	end
end

VisualTab:CreateToggle({
	Name = "Custom Skybox Enabled",
	CurrentValue = false,
	Flag = "SkyboxToggle",
	Callback = function(val)
		skyEnabled = val
		if val then applySky(selectedSky) else clearSky() end
	end
})

VisualTab:CreateDropdown({
	Name = "Select Skybox",
	Options = skyNames,
	CurrentOption = {"Red Skybox"},
	MultipleOptions = false,
	Flag = "SkyboxDropdown",
	Callback = function(opt)
		local choice = type(opt) == "table" and opt[1] or opt
		selectedSky = skyboxes[choice] or "10318000595"
		if skyEnabled then applySky(selectedSky) end
	end
})

VisualTab:CreateSection("VFX Aura")
local auraAssets = {
	["Angel Wings"] = "rbxassetid://97658130917593",
	["Starlight"] = "rbxassetid://134645216613107",
	["Heavenly"] = "rbxassetid://139300897520961",
	["Ribbon"] = "rbxassetid://132069507632161",
	["Sakura"] = "rbxassetid://81755778619404",
	["Wind"] = "rbxassetid://80694081850877",
	["Flow"] = "rbxassetid://119913533725648",
	["Star"] = "rbxassetid://73754563740680",
}
local auraOptions = {"None", "Angel Wings", "Starlight", "Heavenly", "Ribbon", "Sakura", "Wind", "Flow", "Star"}
local auraEnabled = false
local auraChoice = "None"
local auraColor = Color3.fromRGB(133, 220, 255)
local activeAuras = {}
local cachedAuraModels = {}
local auraRespawnConn = nil

local function colorizeAura(obj, col)
	if not obj or not col then return end
	local seq = ColorSequence.new(col)
	local function setC(inst)
		if inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") then
			pcall(function() inst.Color = seq end)
		elseif inst:IsA("PointLight") then
			pcall(function() inst.Color = col end)
		end
	end
	setC(obj)
	for _, d in ipairs(obj:GetDescendants()) do setC(d) end
end

local function clearAuras()
	for _, a in ipairs(activeAuras) do
		if a and a.Parent then pcall(function() a:Destroy() end) end
	end
	table.clear(activeAuras)
	if auraRespawnConn then auraRespawnConn:Disconnect(); auraRespawnConn = nil end
end

local function buildAura()
	clearAuras()
	if not auraEnabled or auraChoice == "None" then return end
	local assetId = auraAssets[auraChoice]
	local char = localPlayer.Character
	if not assetId or not char then return end

	local model = cachedAuraModels[auraChoice]
	if not model then
		local ok, res = pcall(function() return game:GetObjects(assetId)[1] end)
		if not (ok and res) then return end
		cachedAuraModels[auraChoice] = res
		model = res
	end

	local parts = {}
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("BasePart") then parts[c.Name] = c end
	end

	local clone = model:Clone()
	for _, c in ipairs(clone:GetChildren()) do
		local targetPart = parts[c.Name]
		if targetPart then
			for _, p in ipairs(c:GetChildren()) do
				local item = p:Clone()
				item.Name = "DAVIAuraParticle"
				item.Parent = targetPart
				colorizeAura(item, auraColor)
				if item:IsA("ParticleEmitter") then item.Enabled = true end
				for _, d in ipairs(item:GetDescendants()) do
					if d:IsA("ParticleEmitter") then d.Enabled = true end
				end
				table.insert(activeAuras, item)
			end
		end
	end
	clone:Destroy()

	auraRespawnConn = localPlayer.CharacterAdded:Connect(function()
		task.delay(0.8, buildAura)
	end)
end

VisualTab:CreateToggle({
	Name = "VFX Aura Enabled",
	CurrentValue = false,
	Flag = "AuraToggle",
	Callback = function(val)
		auraEnabled = val
		if val then buildAura() else clearAuras() end
	end
})

VisualTab:CreateDropdown({
	Name = "Aura Type",
	Options = auraOptions,
	CurrentOption = {"None"},
	MultipleOptions = false,
	Flag = "AuraTypeDropdown",
	Callback = function(opt)
		auraChoice = type(opt) == "table" and opt[1] or opt
		if auraEnabled then buildAura() end
	end
})

VisualTab:CreateColorPicker({
	Name = "Aura Color",
	Color = Color3.fromRGB(133, 220, 255),
	Flag = "AuraColorPicker",
	Callback = function(col)
		auraColor = col
		for _, a in ipairs(activeAuras) do
			if a and a.Parent then colorizeAura(a, auraColor) end
		end
	end
})

VisualTab:CreateSection("Weapon Visuals & Audio")
local shootSounds = {
	["None"] = nil,
	["Raygun"] = "rbxassetid://131340586597360",
	["Magical"] = "rbxassetid://136881806991431",
	["GingerScope"] = "rbxassetid://83408763987668",
}
local shootSoundEnabled = false
local shootSoundChoice = "None"
local savedSounds = {}
local soundConns = {}

local function restoreSounds()
	for s, orig in pairs(savedSounds) do
		if s and s.Parent then
			pcall(function()
				s.SoundId = orig.id
				s.Volume = orig.vol
				s.PlaybackSpeed = orig.pitch
			end)
		end
	end
	table.clear(savedSounds)
	for _, c in ipairs(soundConns) do pcall(function() c:Disconnect() end) end
	table.clear(soundConns)
end

local function applyShootSounds()
	restoreSounds()
	local targetId = shootSounds[shootSoundChoice]
	if not shootSoundEnabled or not targetId then return end

	local function checkSound(s)
		if not s:IsA("Sound") or savedSounds[s] then return end
		local n = s.Name:lower()
		local sid = (s.SoundId or ""):lower()
		if n:find("reload") or n:find("mag") then return end
		for _, kw in ipairs({"shoot", "shot", "gunshot", "fire", "gun", "muzzle"}) do
			if n:find(kw) or sid:find(kw) then
				savedSounds[s] = { id = s.SoundId, vol = s.Volume, pitch = s.PlaybackSpeed }
				pcall(function()
					s.SoundId = targetId
					s.Volume = 1
					s.PlaybackSpeed = 1
				end)
				break
			end
		end
	end

	for _, root in ipairs({Workspace, localPlayer.Character, localPlayer.PlayerGui, SoundService}) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do checkSound(d) end
		end
	end

	table.insert(soundConns, Workspace.DescendantAdded:Connect(function(d)
		if shootSoundEnabled and d:IsA("Sound") then
			task.defer(function() checkSound(d) end)
		end
	end))
end

VisualTab:CreateToggle({
	Name = "Custom Shoot Sound",
	CurrentValue = false,
	Flag = "ShootSoundToggle",
	Callback = function(val)
		shootSoundEnabled = val
		if val then applyShootSounds() else restoreSounds() end
	end
})

VisualTab:CreateDropdown({
	Name = "Shoot Sound Preset",
	Options = {"None", "Raygun", "Magical", "GingerScope"},
	CurrentOption = {"None"},
	MultipleOptions = false,
	Flag = "ShootSoundDropdown",
	Callback = function(opt)
		shootSoundChoice = type(opt) == "table" and opt[1] or opt
		if shootSoundEnabled then applyShootSounds() end
	end
})

local noReloadEnabled = false
local noReloadConn, noReloadCharConn = nil, nil
local function hookNoReload(char)
	if noReloadConn then noReloadConn:Disconnect(); noReloadConn = nil end
	if not noReloadEnabled then return end
	local hum = char:WaitForChild("Humanoid", 5)
	local anim = hum and hum:WaitForChild("Animator", 5)
	if not anim then return end
	noReloadConn = anim.AnimationPlayed:Connect(function(track)
		if not noReloadEnabled then return end
		if track.Priority == Enum.AnimationPriority.Action or track.Priority == Enum.AnimationPriority.Action2 or track.Priority == Enum.AnimationPriority.Action3 or track.Priority == Enum.AnimationPriority.Action4 then
			task.defer(function() if track and track.IsPlaying then track:Stop(0) end end)
		end
	end)
end

VisualTab:CreateToggle({
	Name = "No Reload / Equip Animation",
	CurrentValue = false,
	Flag = "NoReloadToggle",
	Callback = function(val)
		noReloadEnabled = val
		if val then
			if localPlayer.Character then hookNoReload(localPlayer.Character) end
			noReloadCharConn = localPlayer.CharacterAdded:Connect(function(c) task.wait(0.5); hookNoReload(c) end)
		else
			if noReloadConn then noReloadConn:Disconnect(); noReloadConn = nil end
			if noReloadCharConn then noReloadCharConn:Disconnect(); noReloadCharConn = nil end
		end
	end
})

VisualTab:CreateSection("Environment")
local stretchConn = nil
local stretchRatio = 0.65
local baseFov = nil
VisualTab:CreateToggle({
	Name = "Stretch Screen",
	CurrentValue = false,
	Flag = "StretchToggle",
	Callback = function(val)
		if val then
			baseFov = Workspace.CurrentCamera.FieldOfView
			if stretchConn then stretchConn:Disconnect() end
			stretchConn = RunService.RenderStepped:Connect(function()
				Workspace.CurrentCamera.FieldOfView = math.clamp((baseFov or 70) / stretchRatio, 10, 120)
			end)
		else
			if stretchConn then stretchConn:Disconnect(); stretchConn = nil end
			if baseFov then Workspace.CurrentCamera.FieldOfView = baseFov end
		end
	end
})

VisualTab:CreateSlider({
	Name = "Stretch Amount",
	Range = {50, 130},
	Increment = 5,
	Suffix = "%",
	CurrentValue = 65,
	Flag = "StretchSlider",
	Callback = function(val)
		stretchRatio = val / 100
	end
})

-- ==========================================
-- TAB 3: ESP
-- ==========================================
local ESPTab = Window:CreateTab("ESP", 4483362458)

local espMaster = false
local espMurd = true
local espSher = true
local espInno = true
local espSelf = false
local espHighlight = true
local espBox = false
local espSkeleton = false
local espGunDrop = true

local roleColors = {
	murderer = { Color3.fromRGB(220, 30, 30), Color3.fromRGB(80, 0, 0) },
	sheriff  = { Color3.fromRGB(30, 80, 220), Color3.fromRGB(0, 0, 80) },
	hero     = { Color3.fromRGB(255, 220, 0), Color3.fromRGB(120, 80, 0) },
	innocent = { Color3.fromRGB(30, 200, 30), Color3.fromRGB(0, 70, 0) },
	self     = { Color3.fromRGB(220, 220, 220), Color3.fromRGB(80, 80, 80) },
}

local roleDataCache = {}
local lastRoleCheck = 0
local roleRemote = nil

local function getRoleRemote()
	for _, name in ipairs({"GetCurrentPlayerData", "GetPlayerData", "PlayerData", "GetRoles", "RoleData"}) do
		local r = ReplicatedStorage:FindFirstChild(name, true)
		if r and r:IsA("RemoteFunction") then return r end
	end
	return nil
end

local function detectPlayerRole(plr)
	local entry = roleDataCache[plr.Name]
	if entry then
		local r = tostring(entry.Role or entry.role or entry.Team or ""):lower()
		if r:find("murd") or r:find("killer") then return "Murderer" end
		if r:find("sheriff") or r:find("gun") then return "Sheriff" end
		if r:find("hero") then return "Hero" end
	end
	local attr = plr:GetAttribute("Role") or plr:GetAttribute("Team")
	if attr then
		local r = tostring(attr):lower()
		if r:find("murd") or r:find("killer") then return "Murderer" end
		if r:find("sheriff") or r:find("gun") then return "Sheriff" end
		if r:find("hero") then return "Hero" end
	end
	local char = plr.Character
	local bp = plr:FindFirstChild("Backpack")
	if (char and (char:FindFirstChild("Knife") or char:FindFirstChild("Blade"))) or (bp and (bp:FindFirstChild("Knife") or bp:FindFirstChild("Blade"))) then
		return "Murderer"
	end
	if (char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver"))) or (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver"))) then
		return "Sheriff"
	end
	return "Innocent"
end

local skelData = {}
local r15Bones = {
	{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
	{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
	{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"},
	{"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
}
local r6Bones = {
	{"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function clearCharESP(char)
	if not char then return end
	local hl = char:FindFirstChild("DAVI_HL")
	if hl then hl:Destroy() end
	local cb = localPlayer.PlayerGui:FindFirstChild("DAVI_CB_" .. char.Name)
	if cb then cb:Destroy() end
	if skelData[char] then
		for _, ln in ipairs(skelData[char].lines) do ln:Remove() end
		skelData[char] = nil
	end
end

local function updateCharESP(char, colPair)
	-- Highlight
	if espHighlight then
		local hl = char:FindFirstChild("DAVI_HL")
		if not hl then
			hl = Instance.new("Highlight")
			hl.Name = "DAVI_HL"
			hl.Adornee = char
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillTransparency = 0.5
			hl.OutlineTransparency = 0
			hl.Parent = char
		end
		hl.FillColor = colPair[1]
		hl.OutlineColor = colPair[1]
	else
		local hl = char:FindFirstChild("DAVI_HL")
		if hl then hl:Destroy() end
	end

	-- Corner Box
	if espBox then
		local root = char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
		if root then
			local bb = localPlayer.PlayerGui:FindFirstChild("DAVI_CB_" .. char.Name)
			if not bb then
				bb = Instance.new("BillboardGui")
				bb.Name = "DAVI_CB_" .. char.Name
				bb.Adornee = root
				bb.Size = UDim2.new(6, 0, 9, 0)
				bb.AlwaysOnTop = true
				bb.Parent = localPlayer.PlayerGui
				local corners = {{0,0,0,0}, {1,0,1,0}, {0,1,0,1}, {1,1,1,1}}
				for _, c in ipairs(corners) do
					local holder = Instance.new("Frame", bb)
					holder.Size = UDim2.new(0.25, 0, 0.25, 0)
					holder.AnchorPoint = Vector2.new(c[1], c[2])
					holder.Position = UDim2.new(c[3], 0, c[4], 0)
					holder.BackgroundTransparency = 1
					local v = Instance.new("Frame", holder)
					v.Size = UDim2.new(0.1, 0, 1, 0)
					v.Position = UDim2.new(c[1] == 0 and 0 or 0.9, 0, 0, 0)
					v.BackgroundColor3 = colPair[1]
					local h = Instance.new("Frame", holder)
					h.Size = UDim2.new(1, 0, 0.1, 0)
					h.Position = UDim2.new(0, 0, c[2] == 0 and 0 or 0.9, 0)
					h.BackgroundColor3 = colPair[1]
				end
			else
				for _, holder in ipairs(bb:GetChildren()) do
					for _, bar in ipairs(holder:GetChildren()) do
						if bar:IsA("Frame") then bar.BackgroundColor3 = colPair[1] end
					end
				end
			end
		end
	else
		local bb = localPlayer.PlayerGui:FindFirstChild("DAVI_CB_" .. char.Name)
		if bb then bb:Destroy() end
	end

	-- Skeleton
	if espSkeleton then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			local bones = hum.RigType == Enum.HumanoidRigType.R6 and r6Bones or r15Bones
			if not skelData[char] then
				local lns = {}
				for i = 1, #bones do
					local ln = Drawing.new("Line")
					ln.Thickness = 2
					ln.Transparency = 1
					ln.Visible = false
					lns[i] = ln
				end
				skelData[char] = { lines = lns }
			end
			local cam = Workspace.CurrentCamera
			for i, pair in ipairs(bones) do
				local p1, p2 = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
				local ln = skelData[char].lines[i]
				if p1 and p2 and ln then
					local v1, on1 = cam:WorldToViewportPoint(p1.Position)
					local v2, on2 = cam:WorldToViewportPoint(p2.Position)
					if on1 and on2 then
						ln.Color = colPair[1]
						ln.From = Vector2.new(v1.X, v1.Y)
						ln.To = Vector2.new(v2.X, v2.Y)
						ln.Visible = true
					else
						ln.Visible = false
					end
				elseif ln then
					ln.Visible = false
				end
			end
		end
	elseif skelData[char] then
		for _, ln in ipairs(skelData[char].lines) do ln:Remove() end
		skelData[char] = nil
	end
end

-- Dropped Gun ESP
local gunHL, gunBB, gunMarker = nil, nil, nil
local function clearGunESP()
	if gunHL then gunHL:Destroy(); gunHL = nil end
	if gunBB then gunBB:Destroy(); gunBB = nil end
	if gunMarker then gunMarker:Destroy(); gunMarker = nil end
end

local function updateGunESP()
	if not espMaster or not espGunDrop then clearGunESP(); return end
	local drop = Workspace:FindFirstChild("GunDrop", true)
	if not drop then clearGunESP(); return end
	local part = drop:IsA("BasePart") and drop or drop:FindFirstChild("Handle") or drop:FindFirstChildWhichIsA("BasePart", true)
	if not part then return end
	if gunHL and gunHL.Adornee == part then return end
	clearGunESP()

	local gold = Color3.fromRGB(255, 215, 0)
	gunHL = Instance.new("Highlight")
	gunHL.Adornee = part
	gunHL.FillColor = gold
	gunHL.OutlineColor = Color3.new(1, 1, 1)
	gunHL.FillTransparency = 0.35
	gunHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	gunHL.Parent = part

	gunBB = Instance.new("BillboardGui")
	gunBB.Adornee = part
	gunBB.Size = UDim2.new(0, 130, 0, 34)
	gunBB.StudsOffset = Vector3.new(0, 3.5, 0)
	gunBB.AlwaysOnTop = true
	gunBB.Parent = part

	local bg = Instance.new("Frame", gunBB)
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.new(0, 0, 0)
	bg.BackgroundTransparency = 0.4
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke", bg)
	st.Color = gold
	st.Thickness = 1.5
	local txt = Instance.new("TextLabel", bg)
	txt.Size = UDim2.new(1, 0, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = "DROPPED GUN"
	txt.TextColor3 = gold
	txt.Font = Enum.Font.GothamBlack
	txt.TextSize = 13
end

local espConn = nil
local function startESP()
	if espConn then espConn:Disconnect() end
	local acc = 0
	espConn = RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.08 then return end
		acc = 0

		if not espMaster then
			for _, p in ipairs(Players:GetPlayers()) do clearCharESP(p.Character) end
			clearGunESP()
			return
		end

		if tick() - lastRoleCheck > 1 then
			lastRoleCheck = tick()
			if not roleRemote then roleRemote = getRoleRemote() end
			if roleRemote then
				local ok, res = pcall(function() return roleRemote:InvokeServer() end)
				if ok and type(res) == "table" then roleDataCache = res end
			end
		end

		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not char or not hum or hum.Health <= 0 then
				clearCharESP(char)
			else
				local isSelf = (plr == localPlayer)
				local role = detectPlayerRole(plr)
				local show = false
				local col = roleColors.innocent

				if isSelf and espSelf then
					show = true; col = roleColors.self
				elseif not isSelf then
					if role == "Murderer" and espMurd then show = true; col = roleColors.murderer
					elseif role == "Sheriff" and espSher then show = true; col = roleColors.sheriff
					elseif role == "Hero" and espSher then show = true; col = roleColors.hero
					elseif role == "Innocent" and espInno then show = true; col = roleColors.innocent end
				end

				if show then
					updateCharESP(char, col)
				else
					clearCharESP(char)
				end
			end
		end
		updateGunESP()
	end)
end

ESPTab:CreateSection("Master Control")
ESPTab:CreateToggle({
	Name = "ESP Enabled",
	CurrentValue = false,
	Flag = "ESPMasterToggle",
	Callback = function(val)
		espMaster = val
		if val then
			startESP()
		else
			if espConn then espConn:Disconnect(); espConn = nil end
			for _, p in ipairs(Players:GetPlayers()) do clearCharESP(p.Character) end
			clearGunESP()
		end
	end
})

ESPTab:CreateSection("Roles")
ESPTab:CreateToggle({ Name = "Murderer ESP", CurrentValue = true, Flag = "ESPMurd", Callback = function(v) espMurd = v end })
ESPTab:CreateToggle({ Name = "Sheriff / Hero ESP", CurrentValue = true, Flag = "ESPSher", Callback = function(v) espSher = v end })
ESPTab:CreateToggle({ Name = "Innocent ESP", CurrentValue = true, Flag = "ESPInno", Callback = function(v) espInno = v end })
ESPTab:CreateToggle({ Name = "Self ESP", CurrentValue = false, Flag = "ESPSelf", Callback = function(v) espSelf = v end })

ESPTab:CreateSection("ESP Style & Items")
ESPTab:CreateToggle({ Name = "Body Highlight", CurrentValue = true, Flag = "ESPHighlight", Callback = function(v) espHighlight = v end })
ESPTab:CreateToggle({ Name = "Corner Box", CurrentValue = false, Flag = "ESPBox", Callback = function(v) espBox = v end })
ESPTab:CreateToggle({ Name = "Skeleton", CurrentValue = false, Flag = "ESPSkeleton", Callback = function(v) espSkeleton = v end })
ESPTab:CreateToggle({ Name = "Dropped Gun ESP", CurrentValue = true, Flag = "ESPGunDrop", Callback = function(v) espGunDrop = v end })

-- ==========================================
-- TAB 4: COMBAT
-- ==========================================
local CombatTab = Window:CreateTab("Combat", 4483362458)

CombatTab:CreateSection("Silent Aim")
local silentAimEnabled = false
local silentAimMethod = "Normal"
local fovRingConfig = { Visible = false, Radius = 90, Color = Color3.fromRGB(255, 255, 255) }

local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Thickness = 1
fovCircle.NumSides = 100
fovCircle.Filled = false
fovCircle.Color = fovRingConfig.Color
fovCircle.Radius = fovRingConfig.Radius

RunService.RenderStepped:Connect(function()
	local vp = Workspace.CurrentCamera.ViewportSize
	fovCircle.Position = Vector2.new(vp.X / 2, vp.Y / 2)
	fovCircle.Radius = fovRingConfig.Radius
	fovCircle.Visible = fovRingConfig.Visible
end)

local function predictTarget(plr, mult)
	local char = plr.Character
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart"))
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if torso and hum then
		return torso.Position + torso.AssemblyLinearVelocity * Vector3.new(0.75, 0.5, 0.75) * (mult / 15) + hum.MoveDirection * mult
	end
	return Vector3.zero
end

local function getBestCombatTarget()
	local murd, sher, nearest = nil, nil, nil
	local minDist = math.huge
	local myHrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local role = detectPlayerRole(plr)
			if role == "Murderer" then murd = plr end
			if role == "Sheriff" or role == "Hero" then sher = plr end
			if myHrp then
				local d = (myHrp.Position - plr.Character.HumanoidRootPart.Position).Magnitude
				if d < minDist then minDist = d; nearest = plr end
			end
		end
	end
	return murd or sher or nearest
end

local function isInFov(plr)
	if not fovRingConfig.Visible then return true end
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	local cam = Workspace.CurrentCamera
	local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
	if not onScreen then return false end
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	return (center - Vector2.new(pos.X, pos.Y)).Magnitude <= fovRingConfig.Radius
end

local function fireGunAt(targetPlr, wallbang)
	local char = localPlayer.Character
	if not char then return end
	local gun = char:FindFirstChild("Gun")
	if not gun then
		local bpGun = localPlayer.Backpack:FindFirstChild("Gun")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if bpGun and hum then
			hum:EquipTool(bpGun)
			task.wait(0.1)
			gun = char:FindFirstChild("Gun")
		end
	end
	if not gun then return end
	local shootRemote = gun:FindFirstChild("Shoot")
	local targetHrp = targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
	local rightHand = char:FindFirstChild("RightHand")
	if not shootRemote or not targetHrp or not rightHand then return end

	local aimPos = predictTarget(targetPlr, 2.8)
	local originPos = wallbang and targetHrp.Position or rightHand.Position
	pcall(function()
		shootRemote:FireServer(CFrame.new(originPos), CFrame.new(aimPos))
	end)
end

local function smartShootAction()
	local char = localPlayer.Character
	if not char then return end
	local knife = localPlayer.Backpack:FindFirstChild("Knife") or char:FindFirstChild("Knife")
	if knife then
		if knife.Parent ~= char then
			char.Humanoid:EquipTool(knife)
			task.wait()
		end
		local target = getBestCombatTarget()
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local tHrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if hrp and tHrp then
			local throwOrigin = hrp.Position + hrp.CFrame.LookVector * 1.5
			pcall(function()
				knife:WaitForChild("Events"):WaitForChild("KnifeThrown"):FireServer(CFrame.new(throwOrigin, tHrp.Position), CFrame.new(tHrp.Position))
			end)
		end
		return
	end

	local target = getBestCombatTarget()
	if target then
		fireGunAt(target, silentAimMethod == "Wallbang")
	end
end

if hookmetamethod and getnamecallmethod and checkcaller then
	local oldNamecall
	pcall(function()
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if not silentAimEnabled or checkcaller() or method ~= "FireServer" or self.Name ~= "Shoot" then
				return oldNamecall(self, ...)
			end
			local target = getBestCombatTarget()
			if not target or not isInFov(target) then
				return oldNamecall(self, ...)
			end
			local targetHrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			local rightHand = localPlayer.Character and localPlayer.Character:FindFirstChild("RightHand")
			if not targetHrp or not rightHand then
				return oldNamecall(self, ...)
			end
			local aimPos = predictTarget(target, 2.8)
			local origin = (silentAimMethod == "Wallbang") and targetHrp.Position or rightHand.Position
			return oldNamecall(self, CFrame.new(origin), CFrame.new(aimPos))
		end)
	end)
end

CombatTab:CreateToggle({
	Name = "Silent Aim Enabled",
	CurrentValue = false,
	Flag = "SilentAimToggle",
	Callback = function(val) silentAimEnabled = val end
})

CombatTab:CreateDropdown({
	Name = "Silent Aim Method",
	Options = {"Normal", "Wallbang"},
	CurrentOption = {"Normal"},
	MultipleOptions = false,
	Flag = "SilentAimMethodDropdown",
	Callback = function(opt)
		silentAimMethod = type(opt) == "table" and opt[1] or opt
	end
})

CombatTab:CreateToggle({
	Name = "Show FOV Circle",
	CurrentValue = false,
	Flag = "FOVCircleToggle",
	Callback = function(val) fovRingConfig.Visible = val end
})

CombatTab:CreateSlider({
	Name = "FOV Circle Radius",
	Range = {30, 250},
	Increment = 5,
	Suffix = " px",
	CurrentValue = 90,
	Flag = "FOVRadiusSlider",
	Callback = function(val) fovRingConfig.Radius = val end
})

CombatTab:CreateColorPicker({
	Name = "FOV Circle Color",
	Color = Color3.fromRGB(255, 255, 255),
	Flag = "FOVColorPicker",
	Callback = function(col)
		fovRingConfig.Color = col
		fovCircle.Color = col
	end
})

CombatTab:CreateSection("Quick Action Buttons & Camlock")
CombatTab:CreateToggle({
	Name = "Load Shoot / Throw Screen Button",
	CurrentValue = false,
	Flag = "ShootBtnToggle",
	Callback = function(val)
		if not val then
			if comboBtnRefs.Shoot then comboBtnRefs.Shoot.btn:Destroy(); comboBtnRefs.Shoot = nil end
			return
		end
		local ref = makeDraggableButton("Shoot", UDim2.new(0.85, 0, 0.75, 0), UDim2.new(0, 84, 0, 84), "SHOOT", smartShootAction)
		attachBtnIcon(ref, 139650104834071)
	end
})

CombatTab:CreateKeybind({
	Name = "Shoot / Throw Keybind",
	CurrentKeybind = "None",
	HoldToInteract = false,
	Flag = "ShootKeybind",
	Callback = smartShootAction
})

local camlockEnabled = false
local camlockTarget = nil
local camlockConn = nil

local function getClosestToCenter()
	local cam = Workspace.CurrentCamera
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local best, minDist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and plr.Character then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
				if onScreen then
					local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
					if d < minDist then minDist = d; best = plr end
				end
			end
		end
	end
	return best
end

local function toggleCamlock()
	camlockEnabled = not camlockEnabled
	camlockTarget = nil
	if camlockEnabled then
		if camlockConn then camlockConn:Disconnect() end
		camlockConn = RunService.RenderStepped:Connect(function()
			if not camlockEnabled then return end
			if not camlockTarget or not camlockTarget.Character or not camlockTarget.Character:FindFirstChild("HumanoidRootPart") then
				camlockTarget = getClosestToCenter()
			end
			if camlockTarget and camlockTarget.Character then
				local pos = predictTarget(camlockTarget, 1.5)
				local cam = Workspace.CurrentCamera
				cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos)
			end
		end)
	else
		if camlockConn then camlockConn:Disconnect(); camlockConn = nil end
	end
end

CombatTab:CreateToggle({
	Name = "Load Camlock Screen Button",
	CurrentValue = false,
	Flag = "CamlockBtnToggle",
	Callback = function(val)
		if not val then
			camlockEnabled = false
			if camlockConn then camlockConn:Disconnect(); camlockConn = nil end
			if comboBtnRefs.Camlock then comboBtnRefs.Camlock.btn:Destroy(); comboBtnRefs.Camlock = nil end
			return
		end
		local ref = makeDraggableButton("Camlock", UDim2.new(0.85, 0, 0.58, 0), UDim2.new(0, 84, 0, 84), "CAMLOCK", toggleCamlock)
		attachBtnIcon(ref, 114084146151777)
	end
})

CombatTab:CreateKeybind({
	Name = "Camlock Keybind",
	CurrentKeybind = "None",
	HoldToInteract = false,
	Flag = "CamlockKeybind",
	Callback = toggleCamlock
})

CombatTab:CreateSection("Murderer Tools")
local hostageEnabled = false
local hostageConn = nil
local hostageTracked = {}

local function clearHostages()
	for char in pairs(hostageTracked) do
		if char and char.Parent then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = true end
			end
		end
	end
	table.clear(hostageTracked)
end

CombatTab:CreateToggle({
	Name = "Hold Everyone As Hostage (Murderer)",
	CurrentValue = false,
	Flag = "HostageToggle",
	Callback = function(val)
		hostageEnabled = val
		if val then
			if hostageConn then hostageConn:Disconnect() end
			hostageConn = RunService.Heartbeat:Connect(function()
				if not hostageEnabled then return end
				local char = localPlayer.Character
				local hasKnife = char and (char:FindFirstChild("Knife") or localPlayer.Backpack:FindFirstChild("Knife"))
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not hasKnife or not hrp then clearHostages(); return end

				local holdPos = (hrp.CFrame * CFrame.new(0, 0, -5)).Position
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= localPlayer and plr.Character then
						local tHrp = plr.Character:FindFirstChild("HumanoidRootPart")
						local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
						if tHrp and tHum and tHum.Health > 0 then
							if not hostageTracked[plr.Character] then
								hostageTracked[plr.Character] = true
								for _, d in ipairs(plr.Character:GetDescendants()) do
									if d:IsA("BasePart") then d.CanCollide = false end
								end
							end
							tHrp.CFrame = CFrame.new(holdPos, Vector3.new(hrp.Position.X, holdPos.Y, hrp.Position.Z))
							tHrp.AssemblyLinearVelocity = Vector3.zero
							tHrp.AssemblyAngularVelocity = Vector3.zero
						end
					end
				end
			end)
		else
			if hostageConn then hostageConn:Disconnect(); hostageConn = nil end
			clearHostages()
		end
	end
})

local hitboxState = { enabled = false, size = 12, conn = nil, orig = {}, visuals = {} }
local function resetHitboxes()
	for char, data in pairs(hitboxState.orig) do
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			pcall(function()
				hrp.Size = data.size
				hrp.Transparency = data.trans
				hrp.CanCollide = data.collide
			end)
		end
	end
	table.clear(hitboxState.orig)
	for _, v in pairs(hitboxState.visuals) do if v then v:Destroy() end end
	table.clear(hitboxState.visuals)
end

CombatTab:CreateSlider({
	Name = "Hitbox Expander Size",
	Range = {5, 40},
	Increment = 1,
	Suffix = " stud",
	CurrentValue = 12,
	Flag = "HitboxSizeSlider",
	Callback = function(val) hitboxState.size = val end
})

CombatTab:CreateToggle({
	Name = "Hitbox Expander (Murderer Stab)",
	CurrentValue = false,
	Flag = "HitboxToggle",
	Callback = function(val)
		hitboxState.enabled = val
		if val then
			if hitboxState.conn then hitboxState.conn:Disconnect() end
			hitboxState.conn = RunService.RenderStepped:Connect(function()
				if not hitboxState.enabled then return end
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= localPlayer and plr.Character then
						local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
						local hum = plr.Character:FindFirstChildOfClass("Humanoid")
						if hrp and hum and hum.Health > 0 then
							if not hitboxState.orig[plr.Character] then
								hitboxState.orig[plr.Character] = { size = hrp.Size, trans = hrp.Transparency, collide = hrp.CanCollide }
							end
							pcall(function()
								hrp.Size = Vector3.new(hitboxState.size, hitboxState.size, hitboxState.size)
								hrp.Transparency = 0.7
								hrp.CanCollide = false
							end)
						end
					end
				end
			end)
		else
			if hitboxState.conn then hitboxState.conn:Disconnect(); hitboxState.conn = nil end
			resetHitboxes()
		end
	end
})

-- ==========================================
-- TAB 5: SKILLS
-- ==========================================
local SkillsTab = Window:CreateTab("Skills", 4483362458)

SkillsTab:CreateSection("Bomb & Movement Skills")
local bombJumpEnabled = false
local bombJumpConn = nil

local function updateBombJump()
	if bombJumpConn then bombJumpConn:Disconnect(); bombJumpConn = nil end
	if not bombJumpEnabled then return end
	bombJumpConn = Workspace.ChildAdded:Connect(function(child)
		if not bombJumpEnabled then return end
		if child.Name ~= "Handle" or not child:IsA("BasePart") then return end
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local tool = char and char:FindFirstChildOfClass("Tool")
		if not hrp or not hum or not tool or not tool.Name:lower():find("bomb") then return end
		if (child.Position - hrp.Position).Magnitude > 20 then return end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
			hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
			hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 60, hrp.AssemblyLinearVelocity.Z)
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			task.delay(0.15, function()
				if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true) end
			end)
		end
	end)
end

SkillsTab:CreateToggle({
	Name = "Bomb Jump / Gold Bomb Jump",
	CurrentValue = false,
	Flag = "BombJumpToggle",
	Callback = function(val)
		bombJumpEnabled = val
		updateBombJump()
	end
})

local fireflyEnabled = false
local fireflyConn = nil
SkillsTab:CreateToggle({
	Name = "Fireflies Jump Helper",
	CurrentValue = false,
	Flag = "FireflyToggle",
	Callback = function(val)
		fireflyEnabled = val
		if val then
			local function freezeHandle2(h)
				if not h or not h:IsA("BasePart") or h:GetAttribute("DAVI_FF") then return end
				h:SetAttribute("DAVI_FF", true)
				h.Anchored = true
			end
			freezeHandle2(Workspace:FindFirstChild("Handle2"))
			fireflyConn = Workspace.ChildAdded:Connect(function(c)
				if fireflyEnabled and c.Name == "Handle2" then
					task.wait()
					freezeHandle2(c)
				end
			end)
		else
			if fireflyConn then fireflyConn:Disconnect(); fireflyConn = nil end
			local h = Workspace:FindFirstChild("Handle2")
			if h and h:IsA("BasePart") then h.Anchored = false; h:SetAttribute("DAVI_FF", nil) end
		end
	end
})

-- ==========================================
-- TAB 6: UTILITIES
-- ==========================================
local UtilitiesTab = Window:CreateTab("Utilities", 4483362458)

UtilitiesTab:CreateSection("Gun & Sheriff Utilities")
local function hasGunAlready(plr)
	local char = plr.Character
	local bp = plr:FindFirstChild("Backpack")
	return (char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver"))) or (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver")))
end

local function grabDroppedGun()
	if hasGunAlready(localPlayer) then return end
	local drop = Workspace:FindFirstChild("GunDrop", true)
	local part = drop and (drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true))
	local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not part or not hrp then return end

	local ti = part:FindFirstChild("TouchInterest")
	if firetouchinterest and ti then
		firetouchinterest(hrp, part, 0)
		firetouchinterest(hrp, part, 1)
	else
		local origCollide = part.CanCollide
		part.CanCollide = false
		local t0 = tick()
		local c
		c = RunService.Heartbeat:Connect(function()
			if part and part.Parent and not hasGunAlready(localPlayer) and (tick() - t0 < 0.6) then
				part.CFrame = hrp.CFrame
			else
				if part and part.Parent then part.CanCollide = origCollide end
				c:Disconnect()
			end
		end)
	end
end

UtilitiesTab:CreateButton({
	Name = "Grab Dropped Gun",
	Callback = grabDroppedGun
})

UtilitiesTab:CreateKeybind({
	Name = "Grab Gun Keybind",
	CurrentKeybind = "None",
	HoldToInteract = false,
	Flag = "GrabGunKeybind",
	Callback = grabDroppedGun
})

local autoGrabGun = false
local grabWatcher = nil
UtilitiesTab:CreateToggle({
	Name = "Auto Grab Dropped Gun",
	CurrentValue = false,
	Flag = "AutoGrabGunToggle",
	Callback = function(val)
		autoGrabGun = val
		if val then
			grabDroppedGun()
			if grabWatcher then grabWatcher:Disconnect() end
			grabWatcher = Workspace.DescendantAdded:Connect(function(d)
				if autoGrabGun and (d.Name == "GunDrop" or (d.Parent and d.Parent.Name == "GunDrop")) then
					task.defer(grabDroppedGun)
				end
			end)
		else
			if grabWatcher then grabWatcher:Disconnect(); grabWatcher = nil end
		end
	end
})

UtilitiesTab:CreateSection("Fling & Protection")
local isFlinging = false
local function flingTargetPlayer(targetPlr)
	if isFlinging or not targetPlr or not targetPlr.Character then return end
	local myChar = localPlayer.Character
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	local myRoot = myHum and myHum.RootPart
	local tHum = targetPlr.Character:FindFirstChildOfClass("Humanoid")
	local tRoot = tHum and tHum.RootPart
	if not myRoot or not tRoot then return end

	isFlinging = true
	local savedPos = myRoot.CFrame
	local bv = Instance.new("BodyVelocity", myRoot)
	bv.Velocity = Vector3.zero
	bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	myHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

	local endTime = tick() + 2.2
	local angle = 0
	while tick() < endTime and myRoot and tRoot and tHum.Health > 0 do
		angle += 100
		myRoot.CFrame = CFrame.new(tRoot.Position) * CFrame.Angles(math.rad(angle), 0, 0)
		myRoot.Velocity = Vector3.new(9e7, 9e8, 9e7)
		myRoot.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
		task.wait()
	end

	bv:Destroy()
	myHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	myRoot.CFrame = savedPos
	myRoot.Velocity = Vector3.zero
	myRoot.RotVelocity = Vector3.zero
	isFlinging = false
end

UtilitiesTab:CreateButton({
	Name = "Fling Murderer (1 Time)",
	Callback = function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= localPlayer and detectPlayerRole(plr) == "Murderer" then
				task.spawn(flingTargetPlayer, plr)
				return
			end
		end
	end
})

UtilitiesTab:CreateButton({
	Name = "Fling Sheriff (1 Time)",
	Callback = function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= localPlayer and (detectPlayerRole(plr) == "Sheriff" or detectPlayerRole(plr) == "Hero") then
				task.spawn(flingTargetPlayer, plr)
				return
			end
		end
	end
})

local antiFlingEnabled = false
local antiFlingConn = nil
local function setAntiFling(state)
	local char = localPlayer.Character
	if not char then return end
	pcall(function()
		if not PhysicsService:CollisionGroupExists("DAVI_AntiFling") then
			PhysicsService:RegisterCollisionGroup("DAVI_AntiFling")
		end
		PhysicsService:CollisionGroupSetCollidable("DAVI_AntiFling", "Default", false)
		PhysicsService:CollisionGroupSetCollidable("DAVI_AntiFling", "DAVI_AntiFling", false)
	end)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			pcall(function() d.CollisionGroup = state and "DAVI_AntiFling" or "Default" end)
		end
	end
end

UtilitiesTab:CreateToggle({
	Name = "Anti Fling",
	CurrentValue = false,
	Flag = "AntiFlingToggle",
	Callback = function(val)
		antiFlingEnabled = val
		setAntiFling(val)
		if val then
			if antiFlingConn then antiFlingConn:Disconnect() end
			antiFlingConn = localPlayer.CharacterAdded:Connect(function()
				task.wait(0.5)
				if antiFlingEnabled then setAntiFling(true) end
			end)
		else
			if antiFlingConn then antiFlingConn:Disconnect(); antiFlingConn = nil end
		end
	end
})

local wallhopEnabled = false
local wallhopConn = nil
local lastWallhop = 0
local lastWallInst = nil
UtilitiesTab:CreateToggle({
	Name = "Auto Wallhop",
	CurrentValue = false,
	Flag = "WallhopToggle",
	Callback = function(val)
		wallhopEnabled = val
		if val then
			if wallhopConn then wallhopConn:Disconnect() end
			wallhopConn = RunService.Heartbeat:Connect(function()
				local char = localPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not hrp or not hum then return end
				local cam = Workspace.CurrentCamera
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = { char }
				params.FilterType = Enum.RaycastFilterType.Exclude
				local hit = Workspace:Raycast(hrp.Position, cam.CFrame.LookVector * 3, params)
				if hit and hit.Instance and hit.Instance.CanCollide then
					if lastWallInst and lastWallInst ~= hit.Instance and (tick() - lastWallhop > 0.08) then
						lastWallhop = tick()
						hum:ChangeState(Enum.HumanoidStateType.Jumping)
						hrp.Velocity = Vector3.new(hrp.Velocity.X, 50, hrp.Velocity.Z)
					end
					lastWallInst = hit.Instance
				else
					lastWallInst = nil
				end
			end)
		else
			if wallhopConn then wallhopConn:Disconnect(); wallhopConn = nil end
			lastWallInst = nil
		end
	end
})

-- ==========================================
-- TAB 7: CONFIG & INFO
-- ==========================================
local ConfigTab = Window:CreateTab("Config", 4483362458)

ConfigTab:CreateSection("DAVI_KDMH Settings")
ConfigTab:CreateButton({
	Name = "Save Configuration",
	Callback = function()
		Rayfield:SaveConfiguration()
		Rayfield:Notify({
			Title = "DAVI_KDMH",
			Content = "Configuration saved successfully!",
			Duration = 3,
			Image = 4483362458
		})
	end
})

ConfigTab:CreateButton({
	Name = "Destroy UI",
	Callback = function()
		if btnGui then btnGui:Destroy() end
		Rayfield:Destroy()
	end
})

Rayfield:LoadConfiguration()
Rayfield:Notify({
	Title = "DAVI_KDMH Loaded",
	Content = "Murder Mystery 2 script updated to Rayfield UI.",
	Duration = 4,
	Image = 4483362458
})
