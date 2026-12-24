--!strict
-- Reloj del valle, usado por rutinas y diálogos. Todavía no cambia la luz del mapa.

local WorldClockConfig = {
	DayMinutes = 24, -- minutos reales por día del valle (1 minuto = 1 hora)
}

return table.freeze(WorldClockConfig)
