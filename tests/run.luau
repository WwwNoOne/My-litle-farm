--!strict
-- Runner headless para pruebas unitarias en Lune: `lune run tests/run`

local process = require("@lune/process")

local suites: { { name: string, cases: { [string]: () -> () } } } = {
	{ name = "CropMath", cases = require("./CropMath.spec") },
	{ name = "ResourceMath", cases = require("./ResourceMath.spec") },
	{ name = "InteractionRules", cases = require("./InteractionRules.spec") },
	{ name = "GridMath", cases = require("./GridMath.spec") },
	{ name = "UIPagination", cases = require("./UIPagination.spec") },
	{ name = "RepairMath", cases = require("./RepairMath.spec") },
	{ name = "BuildMath", cases = require("./BuildMath.spec") },
	{ name = "LogisticsMath", cases = require("./LogisticsMath.spec") },
	{ name = "SaveSchema", cases = require("./SaveSchema.spec") },
	{ name = "HouseMath", cases = require("./HouseMath.spec") },
	{ name = "MeasureConfig", cases = require("./MeasureConfig.spec") },
	{ name = "PlacementGrid", cases = require("./PlacementGrid.spec") },
	{ name = "HouseLayout", cases = require("./HouseLayout.spec") },
	{ name = "HouseCabin", cases = require("./HouseCabin.spec") },
	{ name = "RoofMath", cases = require("./RoofMath.spec") },
	{ name = "LayoutMigration", cases = require("./LayoutMigration.spec") },
	{ name = "MagicTreeMath", cases = require("./MagicTreeMath.spec") },
	{ name = "MagicForestMath", cases = require("./MagicForestMath.spec") },
	{ name = "WorldClock", cases = require("./WorldClock.spec") },
	{ name = "DayLight", cases = require("./DayLight.spec") },
	{ name = "WorldArea", cases = require("./WorldArea.spec") },
	{ name = "NPCRoutine", cases = require("./NPCRoutine.spec") },
	{ name = "DialogueMath", cases = require("./DialogueMath.spec") },
	{ name = "NPCConfig", cases = require("./NPCConfig.spec") },
	{ name = "QuestMath", cases = require("./QuestMath.spec") },
	{ name = "StoryCalendar", cases = require("./StoryCalendar.spec") },
}

local passed = 0
local failed = 0

for _, suite in ipairs(suites) do
	for caseName, fn in pairs(suite.cases) do
		local ok, err = pcall(fn)
		if ok then
			passed += 1
			print(`[PASS] {suite.name}: {caseName}`)
		else
			failed += 1
			print(`[FAIL] {suite.name}: {caseName} -> {tostring(err)}`)
		end
	end
end

print(`\nResumen: {passed} pasaron, {failed} fallaron`)
if failed > 0 then
	process.exit(1)
end
