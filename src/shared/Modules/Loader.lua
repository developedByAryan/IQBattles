local loader = {}

local cachedModules = {}

function loader.LoadAll(toLoad : {ModuleScript})
	for _, module in toLoad do
		if module:IsA("ModuleScript") then
			cachedModules[module.Name] = require(module)
		end
	end
	
	for _, module in cachedModules do
		if module.Init then
			module:Init()
		end
	end
end

return loader