

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")


local playerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
local controllersFolder = playerScripts:WaitForChild("Controllers")
local weaponController = require(controllersFolder:WaitForChild("WeaponController") :: ModuleScript)

local localPlayer = Players.LocalPlayer
local camera = Workspace.CurrentCamera


if not UserInputService.TouchEnabled then
	return {}
end

local AUTO_FIRE_INTERVAL = 0.05
local DELAY_BEFORE_SHOOT = 0.12
local MAX_AIM_DISTANCE = 300
local SENSITIVITY_REDUCTION_FACTOR = 0.45

local isTargetLocked = false
local aimTargetTime = 0
local originalCameraSensitivity = UserInputService.MouseDeltaSensitivity


local function checkTargetInCenter(): (boolean, Model?)
	local centerScreenPosition = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local centerRay = camera:ViewportPointToRay(centerScreenPosition.X, centerScreenPosition.Y)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = RaycastFilterType.Exclude
	if localPlayer.Character then
		raycastParams.FilterDescendantsInstances = { localPlayer.Character }
	end

	local rayResult = Workspace:Raycast(centerRay.Origin, centerRay.Direction * MAX_AIM_DISTANCE, raycastParams)

	if rayResult and rayResult.Instance then
		local hitModel = rayResult.Instance:FindFirstAncestorOfClass("Model")
		if hitModel and hitModel:FindFirstChildOfClass("Humanoid") then
      
			if hitModel:GetAttribute("SpawnProtected") ~= true then
				local targetHumanoid = hitModel:FindFirstChildOfClass("Humanoid") :: Humanoid
				if targetHumanoid.Health > 0 then
					return true, hitModel
				end
			end
		end
	end

	return false, nil
end


task.spawn(function()
	while true do
		task.wait(AUTO_FIRE_INTERVAL)

		local hasTarget, targetModel = checkTargetInCenter()

		if hasTarget then
			if not isTargetLocked then
				isTargetLocked = true
				aimTargetTime = os.clock()
			elseif (os.clock() - aimTargetTime) >= DELAY_BEFORE_SHOOT then
				
				weaponController.TriggerFire()
			end
		else
			isTargetLocked = false
		end
	end
end)

RunService.RenderStepped:Connect(function()
	local hasTarget, _ = checkTargetInCenter()

	if hasTarget then
		UserInputService.MouseDeltaSensitivity = originalCameraSensitivity * SENSITIVITY_REDUCTION_FACTOR
	else
		UserInputService.MouseDeltaSensitivity = originalCameraSensitivity
	end
end)

return {
	IsSupported = true
}
