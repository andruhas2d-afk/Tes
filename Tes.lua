-- Fly Script (работает на большинстве экзекуторов)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local mouse = plr:GetMouse()

local flying = false
local deb = true
local ctrl = {f = 0, b = 0, l = 0, r = 0}
local lastctrl = {f = 0, b = 0, l = 0, r = 0}
local maxspeed = 50          -- <<< Скорость полёта (меняй тут)
local speed = 0

local bg, bv

local function getRoot()
	local char = plr.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
end

local function Fly()
	local root = getRoot()
	if not root then return end

	bg = Instance.new("BodyGyro")
	bg.P = 9e4
	bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	bg.CFrame = root.CFrame
	bg.Parent = root

	bv = Instance.new("BodyVelocity")
	bv.Velocity = Vector3.new(0, 0.1, 0)
	bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	bv.Parent = root

	local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true
	end

	while flying and root and root.Parent do
		RunService.Heartbeat:Wait()

		if ctrl.l + ctrl.r \~= 0 or ctrl.f + ctrl.b \~= 0 then
			speed = speed + 0.5 + (speed / maxspeed)
			if speed > maxspeed then
				speed = maxspeed
			end
		elseif speed \~= 0 then
			speed = speed - 1
			if speed < 0 then
				speed = 0
			end
		end

		local cam = workspace.CurrentCamera
		if (ctrl.l + ctrl.r) \~= 0 or (ctrl.f + ctrl.b) \~= 0 then
			bv.Velocity = ((cam.CFrame.LookVector * (ctrl.f + ctrl.b)) + 
				((cam.CFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0)).Position - cam.CFrame.Position)) * speed
			lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
		elseif speed \~= 0 then
			bv.Velocity = ((cam.CFrame.LookVector * (lastctrl.f + lastctrl.b)) + 
				((cam.CFrame * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0)).Position - cam.CFrame.Position)) * speed
		else
			bv.Velocity = Vector3.new(0, 0.1, 0)
		end

		bg.CFrame = cam.CFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / maxspeed), 0, 0)
	end

	-- Выключение
	if bg then bg:Destroy() end
	if bv then bv:Destroy() end
	if humanoid then
		humanoid.PlatformStand = false
	end
	speed = 0
	ctrl = {f = 0, b = 0, l = 0, r = 0}
	lastctrl = {f = 0, b = 0, l = 0, r = 0}
end

-- Управление клавишами
mouse.KeyDown:Connect(function(key)
	key = key:lower()
	if key == "e" then
		flying = not flying
		if flying then
			Fly()
		end
	elseif key == "w" then
		ctrl.f = 1
	elseif key == "s" then
		ctrl.b
