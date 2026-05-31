local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local terrain = Workspace.Terrain

local leafNames = {
	["Desert Leaves"] = true,
	["Banana Leaves"] = true,
	["Normal Leaves"] = true,
    ["Fruit Leaves"] = true,
	["Jungle Leaves"] = true
}

local winterColor = Color3.fromRGB(245, 250, 255)

if not _G.WinterScriptLoaded then
	_G.WinterScriptLoaded = true
	_G.IsWinterActive = false

	_G.OriginalPartColors = {}
	_G.OriginalTerrainColors = {
		[Enum.Material.Grass] = terrain:GetMaterialColor(Enum.Material.Grass),
		[Enum.Material.Ground] = terrain:GetMaterialColor(Enum.Material.Ground),
		[Enum.Material.LeafyGrass] = terrain:GetMaterialColor(Enum.Material.LeafyGrass)
	}

	-- Быстрый сбор объектов один раз при старте
	for _, object in pairs(Workspace:GetDescendants()) do
		if object:IsA("BasePart") and leafNames[object.Name] then
			_G.OriginalPartColors[object] = object.Color
		end
	end

	-- Функция принудительного удержания зимнего цвета
	local function enforceWinter()
		if terrain:GetMaterialColor(Enum.Material.Grass) ~= winterColor then
			terrain:SetMaterialColor(Enum.Material.Grass, winterColor)
		end
		if terrain:GetMaterialColor(Enum.Material.Ground) ~= winterColor then
			terrain:SetMaterialColor(Enum.Material.Ground, winterColor)
		end
		if terrain:GetMaterialColor(Enum.Material.LeafyGrass) ~= winterColor then
			terrain:SetMaterialColor(Enum.Material.LeafyGrass, winterColor)
		end

		for part in pairs(_G.OriginalPartColors) do
			if part and part.Parent then
				if part.Color ~= winterColor then
					part.Color = winterColor
				end
			end
		end
		
		-- Дополнительно проверяем новые объекты, которые могли заспавниться
		for _, object in pairs(Workspace:GetDescendants()) do
			if object:IsA("BasePart") and leafNames[object.Name] and not _G.OriginalPartColors[object] then
				_G.OriginalPartColors[object] = object.Color
				object.Color = winterColor
			end
		end
	end

	-- Возврат к оригинальным цветам
	local function restoreOriginals()
		terrain:SetMaterialColor(Enum.Material.Grass, _G.OriginalTerrainColors[Enum.Material.Grass])
		terrain:SetMaterialColor(Enum.Material.Ground, _G.OriginalTerrainColors[Enum.Material.Ground])
		terrain:SetMaterialColor(Enum.Material.LeafyGrass, _G.OriginalTerrainColors[Enum.Material.LeafyGrass])
		
		for part, originalColor in pairs(_G.OriginalPartColors) do
			if part and part.Parent then
				part.Color = originalColor
			end
		end
	end

	-- Переключатель режима
	local function toggleSeason()
		_G.IsWinterActive = not _G.IsWinterActive
		if _G.IsWinterActive then
			enforceWinter()
		else
			restoreOriginals()
		end
	end

	-- Отслеживание нажатия F3
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.F3 then
			toggleSeason()
		end
	end)

	-- Легкий цикл проверки (работает ТОЛЬКО когда включена зима)
	task.spawn(function()
		while true do
			if _G.IsWinterActive then
				pcall(enforceWinter)
			end
			task.wait(2)
		end
	end)
end
