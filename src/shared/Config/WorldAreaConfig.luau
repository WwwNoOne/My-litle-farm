--!strict
-- Límite entre la granja y el pueblo. El camino que los une corre de este a oeste.

return table.freeze({
	TownEdgeX = -486, -- al oeste de esta línea empieza el pueblo
	BorderMargin = 8, -- hay que adentrarse esto para cambiar de zona, así no parpadea en el borde
})
