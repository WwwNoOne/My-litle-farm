-- lune run assets/blender/recipes
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local recipes = require("../../src/shared/Config/PieceRecipes")
local data = {}
for _, category in { "BuildConfig", "HouseCatalogConfig" } do
	local catalog = if category == "BuildConfig"
		then require("../../src/shared/Config/BuildConfig")
		else require("../../src/shared/Config/HouseCatalogConfig")
	for _, item in catalog.Items do
		data[item.ModelName] = {
			spec = assert(recipes.Recipes[item.Id], item.Id),
			folder = if category == "BuildConfig" then "Buildings" else "House",
		}
	end
end
for name, recipe in recipes.Recipes do
	if name:match("^Muro_") or name:match("^Baranda_") then
		data[name] = { spec = recipe, folder = "House" }
	end
end
fs.writeFile("build/recipes.json", serde.encode("json", data))
