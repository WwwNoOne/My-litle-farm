-- Edit. Ejecutar al final. Las piezas bajas dejan de proyectar sombra: cada sombra
-- vuelve a dibujar la malla completa. Edificios, árboles y puentes la conservan.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local LOW = 4.6
local hist = game:GetService("ChangeHistoryService")
hist:SetWaypoint("Antes de optimizar")
local report = { sombras = 0 }
for _, area in
	{
		workspace.Pueblo_Central,
		workspace.Parcela_Capa2_Estructuras,
		workspace.Parcela_Capa3_Vegetacion,
		workspace.Parcela_Capa4_Escombros,
		workspace.AguaValle,
		game.ReplicatedStorage.Assets.Crops,
	}
do
	for _, p in area:GetDescendants() do
		if p:IsA("BasePart") and p.CastShadow then
			local wide = math.max(p.Size.X, p.Size.Z) > 12 and math.min(p.Size.X, p.Size.Z) > 6
			if p.Transparency >= 1 or (p.Size.Y < LOW and not wide) then
				p.CastShadow = false
				report.sombras += 1
			end
		end
	end
end
-- La plaza del pueblo y la casa distan unos 900 studs. Con 704 no se cargan a la vez
-- y la cordillera sigue visible desde la casa.
workspace.StreamingTargetRadius = 704
hist:SetWaypoint("Sombras y carga optimizadas")
return report
