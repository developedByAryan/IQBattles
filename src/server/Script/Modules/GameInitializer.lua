local Map = workspace.Map
local TeamHandler = require(script.Parent.TeamHandler)

local GameInitializer = {}

function GameInitializer:Init()
	for _, teamModel in (Map.Teams:GetChildren()) do
		if teamModel:IsA("Model") then
			local team = TeamHandler.new(teamModel)
			team:SetUp()
		end
	end
end

return GameInitializer