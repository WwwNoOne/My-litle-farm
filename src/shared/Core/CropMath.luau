--!strict
-- Lógica pura de cultivos: crecimiento por tiempo + bono opcional de riego + rebrote perenne.

local CropMath = {}

function CropMath.GetProgress(elapsedSeconds: number, totalGrowthSeconds: number): number
	if totalGrowthSeconds <= 0 then
		return 1
	end
	if elapsedSeconds <= 0 then
		return 0
	end
	return math.min(1, elapsedSeconds / totalGrowthSeconds)
end

-- Calcula progreso efectivo acumulando bono opcional de riego (+50% mientras estuvo regado).
function CropMath.GetEffectiveElapsed(
	startTime: number,
	now: number,
	wateredUntil: number?,
	wateredMultiplier: number?
): number
	local raw = math.max(0, now - startTime)
	if not wateredUntil or wateredUntil <= startTime then
		return raw
	end
	local mult = if wateredMultiplier and wateredMultiplier > 1 then wateredMultiplier else 1
	local wateredEnd = math.min(now, wateredUntil)
	local boostedSpan = math.max(0, wateredEnd - startTime)
	local normalSpan = math.max(0, raw - boostedSpan)
	return boostedSpan * mult + normalSpan
end

function CropMath.GetStage(
	elapsedSeconds: number,
	totalGrowthSeconds: number,
	totalStages: number
): number
	local stages = math.max(1, math.floor(totalStages))
	if stages == 1 then
		return 1
	end

	local progress = CropMath.GetProgress(elapsedSeconds, totalGrowthSeconds)
	if progress >= 1 then
		return stages
	end

	return math.min(stages - 1, math.floor(progress * (stages - 1)) + 1)
end

function CropMath.IsReadyToHarvest(elapsedSeconds: number, totalGrowthSeconds: number): boolean
	return CropMath.GetProgress(elapsedSeconds, totalGrowthSeconds) >= 1
end

-- Tras cosechar un cultivo perenne (Regrows = true), calcula su etapa visual durante el rebrote.
-- Nunca baja a semilla/brote (se queda en etapa madura sin frutos: Stages - 1 hasta completar RegrowSeconds).
function CropMath.GetRegrowStage(
	elapsedSinceHarvest: number,
	regrowSeconds: number,
	totalStages: number
): number
	local stages = math.max(2, math.floor(totalStages))
	if CropMath.IsReadyToHarvest(elapsedSinceHarvest, regrowSeconds) then
		return stages
	end
	return stages - 1
end

function CropMath.CalculateSellValue(
	basePrice: number,
	quantity: number,
	multiplier: number?
): number
	if basePrice <= 0 or quantity <= 0 then
		return 0
	end
	local mult = if multiplier and multiplier > 0 then multiplier else 1
	return math.floor(basePrice * math.floor(quantity) * mult + 0.5)
end

return CropMath
