local TeamHandler = {}
TeamHandler.__index = TeamHandler

local Players = game:GetService("Players")

local Modules = script.Parent

function TeamHandler.new(model:Model)
	local self = setmetatable({},TeamHandler)
	self.teamModel = model
	
	self.Vacant = true
	self.Occupancy  = 0
	self.MaxNumber = model:GetAttribute("MAX") or 2
	self.TeamPlayers = {}
	
	self.GameRunning = false
	self.MatchHandler = require(Modules.MatchHandler)
	
	self.Gui = self.teamModel.Table.Top.GUI
	
	return self
end

function TeamHandler:addPlayerToTeam(Player:Player)
	print("Triggered")
	if not self.Vacant then return end
	
	if Player.Parent~= Players then return end
	local char = Player.Character or Player.CharacterAdded:Wait()
	local humanoid:Humanoid = char:FindFirstChild("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	--find empty seatttt ... (works kinda)
	for _, seatModel in self.teamModel.Seats:GetChildren() do
		local seat:Seat = seatModel:FindFirstChild("Seat")
		if seat.Occupant then continue end
		seat:Sit(humanoid)
		self.TeamPlayers[Player.UserId] = true
		self.Occupancy += 1
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
		self:updateCount()
		break
	end
	
	if self.Occupancy == self.MaxNumber then
		print(self.MatchHandler)
		self.MatchHandler.new(self.TeamPlayers, self.MaxNumber, self.teamModel):Start()
		self:HandleGameOver()
	end
end

function TeamHandler:updateInfo(txt:string)
	local Info:TextLabel = self.Gui.Info
	Info.Text = txt
end

function TeamHandler:updateCount()
	self:updateInfo(self.Occupancy.."/"..self.MaxNumber.." players")
end

function TeamHandler:HandleGameOver()
	for userId, _ in self.TeamPlayers do
		local player = Players:GetPlayerByUserId(userId)
		self:handlePlayerRemoving(player)
	end
end
function TeamHandler:handlePlayerRemoving(player:Player)
	if self.GameRunning then self.GameRunning = false end
	self.TeamPlayers[player.UserId] = nil
	self.Occupancy -= 1
	self:SetUpProximityPrompt()
	if player.Parent == Players then
		local char = player.Character
		if char then
			local humanoid:Humanoid = char:WaitForChild("Humanoid")
			if humanoid then
				humanoid.JumpHeight = 7.2
				humanoid.JumpPower=50
				humanoid.Jump = true
			end
		end
	end
	self:updateCount()
end

function TeamHandler:RemovePlayer(player:Player)
	if self.TeamPlayers[player.UserId] then
		self:handlePlayerRemoving(player)
		
	end
end

function TeamHandler:SetUpProximityPrompt()
	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.ActionText = "Join"
	proximityPrompt.KeyboardKeyCode = Enum.KeyCode.E
	proximityPrompt.HoldDuration = 1
	proximityPrompt.MaxActivationDistance = 5 
	proximityPrompt.Parent = self.teamModel.Table.Top
	
	self.ProximityPrompt = proximityPrompt

	proximityPrompt.Triggered:Connect(function(player)
		self:addPlayerToTeam(player)
	end)
end

function TeamHandler:SetUp()
	self:SetUpProximityPrompt()
	self:updateCount()
	
	Players.PlayerRemoving:Connect(function(player)
		self:RemovePlayer(player)
	end)
end

return TeamHandler