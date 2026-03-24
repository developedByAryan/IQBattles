local MatchHandler = {}
MatchHandler.__index = MatchHandler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage.Remotes
local Players = game:GetService("Players")

function MatchHandler.new(teamPlayers: { Player }, count: number, model: Model)
	print("Created")
	local self = setmetatable({}, MatchHandler)

	self.Model = model
	self.teamPlayers = teamPlayers
	self.chosenMode = nil
	self.optionModes = {}
	self.VoteConnection = nil
	self.VoteDuration = 5
	self.PlayerVotes = {}
	self.ModeVotes = {}
	self.CurrentPlater = nil
	self.PlayerHealth = {}
	self.AvailableModes = require(script.Modes)
	self.CameraHandler = require(script.Parent.CameraHandler)

	return self
end

function MatchHandler.chooseRandomModes(self, count)
	local chosenModes = {}
	for i = 1, count do
		local random = self.AvailableModes[math.random(1, #self.AvailableModes)]
		print(random)
		while table.find(chosenModes, random) do
			random = self.AvailableModes[math.random(1, #self.AvailableModes)]
			task.wait()
		end
		table.insert(chosenModes, random)
	end
	return chosenModes
end

function MatchHandler.updateVoteCount(self)
	for _, mode in self.optionModes do
		self.ModeVotes[mode] = {}
	end
	for player, mode in self.PlayerVotes do
		table.insert(self.ModeVotes[mode], player)
	end
end

function MatchHandler.HandleVote(self, player, mode) -- might be wrong
	self.PlayerVotes[player] = mode
	self.updateVoteCount(self)
end

function MatchHandler:BeginGameplayLoop()
	print(self.PlayerHealth)
	task.wait(2)

	self.CameraHandler:PointCameraToCenter(self.teamPlayers, self.Model)
	task.wait(3)
	self.CameraHandler:Return(self.teamPlayers)
	task.wait(3)
	self.CameraHandler:PointCameraToPlayer(self.teamPlayers, self.CurrentPlayer)
	task.wait(3)
	self.CameraHandler:Return(self.teamPlayers)
end

function MatchHandler:Start()
	print("Match Started")
	local chosenModes = MatchHandler.chooseRandomModes(self, 3)
	self.optionModes = chosenModes
	print(self.optionModes)
	for playerId, _ in self.teamPlayers do
		local player = Players:GetPlayerByUserId(playerId)
		if not player then
			--not found player ko logic rakhnu parxa
			-- so lost
		end
		self.CurrentPlayer = player --temporaryy
		Remotes.VoteEvent:FireClient(player, chosenModes)
		self.PlayerHealth[player] = 3
	end

	self:BeginGameplayLoop()

	self.VoteConnection = Remotes.VoteEvent.OnServerEvent:Connect(function(player, mode)
		MatchHandler.HandleVote(self, player, mode)
	end)
	task.delay(self.VoteDuration, function()
		self.VoteConnection:Disconnect()
		self.VoteConnection = nil
	end)
	task.wait(self.VoteDuration)
	print("MatchEnded")
end

return MatchHandler
