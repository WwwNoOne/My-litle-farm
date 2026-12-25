--!strict
-- Rampas provisionales (cajas) hacia las dos alturas del pueblo, que no tenían subida.
-- From y To son el centro del camino en el suelo de abajo y de arriba.

export type Ramp = { Id: string, From: { number }, To: { number }, Width: number }

return table.freeze({
	Thickness = 1,
	Color = { 168, 118, 72 },
	Ramps = {
		{ Id = "RampaColina_1", From = { -636, 22, 284 }, To = { -636, 42, 237 }, Width = 10 },
		{ Id = "RampaMirador_1", From = { -836, 22, 154 }, To = { -884, 42, 154 }, Width = 10 },
		{ Id = "RampaMirador_2", From = { -884, 42, 168 }, To = { -930, 62, 168 }, Width = 10 },
	} :: { Ramp },
})
