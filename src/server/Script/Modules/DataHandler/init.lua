local service = {}
local profileStore = require(script.ProfileStore)
local template = require(script.DataTemplate)
local PlayerStore = profileStore.New("PlayerStore", template)
local Players = game:GetService("Players")

local profiles = {}

function onPlayerAdded(player:Player)
	if profiles[player] then return end

	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`,{
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile~=nil then
		profile:AddUserId(player.UserId)
		profile:Reconcile()


		profile.OnSessionEnd:Connect(function()
			profiles[player] = nil
			player:Kick(`Profile session end - Please rejoin`)
		end)

		if player.Parent == Players then
			profiles[player] = profile
			print(`Profile loaded for {player.DisplayName}!`)
			profile.Data.Coins += 100
		else
			profile:EndSession()
		end

	else

		player:Kick(`Profile load fail - Please rejoin`)
	end
end

function onPlayerRemoving(player:Player)
	local profile = profiles[player]
	if profile ~= nil then
		profile:EndSession()
	end
end

function service:Init()
	Players.PlayerAdded:Connect(function(player)
		task.spawn(onPlayerAdded, player)
	end)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return service