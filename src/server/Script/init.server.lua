local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Loader = require(ReplicatedStorage.Modules.Loader)

Loader.LoadAll(script.Modules:GetChildren())
