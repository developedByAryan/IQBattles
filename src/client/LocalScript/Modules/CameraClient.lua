local cameraModule = {}
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()

local camera = workspace.CurrentCamera

local TweenService = game:GetService("TweenService")

local originalCframe

function TweenCamera(pointTo)
	originalCframe = camera.CFrame
	camera.CameraType = Enum.CameraType.Scriptable
	print("called")
	for i = 0, 1, 0.01 do
		local cframe = camera.CFrame:Lerp(pointTo, i)
		camera.CFrame = cframe
		task.wait()
	end
end


function ReturnToNormal()
	TweenCamera(originalCframe)
	camera.CameraType = Enum.CameraType.Custom
end

function MoveCamera(pointTo, param)
	if param == "return" then
		ReturnToNormal()
	else
TweenCamera(pointTo)
		end
end

function cameraModule:Init()
	Remotes.CameraEvent.OnClientEvent:Connect(MoveCamera)
end

return cameraModule