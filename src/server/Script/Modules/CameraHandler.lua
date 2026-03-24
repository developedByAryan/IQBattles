local cameraHandler = {}

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

function cameraHandler:PointCameraToCenter(teamPlayers, teamModel)
		local top:Part = teamModel.Table.Top
		local CameraCFrame = CFrame.new(top.Position + Vector3.new(0,0,10))*CFrame.fromEulerAnglesXYZ(0,0,0)
		for userId, _ in teamPlayers do
			print(userId)
			if game:GetService("Players"):GetPlayerByUserId(userId) then
				local player = game:GetService("Players"):GetPlayerByUserId(userId)
				Remotes.CameraEvent:FireClient(player, CameraCFrame)
			end
		end
end


function cameraHandler:PointCameraToPlayer(teamPlayers, player)
	local character = player.Character or player.CharacterAdded:Wait()
	if not character then return end
	local hrp = character:WaitForChild("HumanoidRootPart")
	local CameraCFrame = CFrame.new(hrp.Position + Vector3.new(10,0,10))*CFrame.fromEulerAnglesXYZ(0,math.rad(45),0)
	for userId, _ in teamPlayers do
		print(userId)
		if game:GetService("Players"):GetPlayerByUserId(userId) then
			local player = game:GetService("Players"):GetPlayerByUserId(userId)
			Remotes.CameraEvent:FireClient(player, CameraCFrame)
		end
	end
end

function cameraHandler:Return(teamPlayers, player)
	for userId, _ in teamPlayers do
		print(userId)
		if game:GetService("Players"):GetPlayerByUserId(userId) then
			local player = game:GetService("Players"):GetPlayerByUserId(userId)
			Remotes.CameraEvent:FireClient(player, nil, "return")
		end
	end
end

return cameraHandler