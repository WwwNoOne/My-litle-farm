--!strict
-- Lógica pura de regeneración de vegetación y daño de tala (sin Instances, testeable en Lune).

local ResourceMath = {}

export type TreeStage = "Stump" | "Sprout" | "Young" | "Adult"

function ResourceMath.GetRegrowthProgress(
	harvestedAt: number?,
	now: number,
	respawnSeconds: number
): number
	if not harvestedAt then
		return 1
	end
	if respawnSeconds <= 0 then
		return 1
	end
	local elapsed = now - harvestedAt
	if elapsed <= 0 then
		return 0
	end
	return math.min(1, elapsed / respawnSeconds)
end

function ResourceMath.GetTreeStage(
	harvestedAt: number?,
	now: number,
	respawnSeconds: number
): TreeStage
	local progress = ResourceMath.GetRegrowthProgress(harvestedAt, now, respawnSeconds)
	if progress >= 1 then
		return "Adult"
	elseif progress >= 2 / 3 then
		return "Young"
	elseif progress >= 1 / 3 then
		return "Sprout"
	else
		return "Stump"
	end
end

function ResourceMath.IsReady(harvestedAt: number?, now: number, respawnSeconds: number): boolean
	return ResourceMath.GetRegrowthProgress(harvestedAt, now, respawnSeconds) >= 1
end

function ResourceMath.ApplyHit(currentHp: number, damage: number): (number, boolean)
	if currentHp <= 0 then
		return 0, true
	end
	local dmg = math.max(1, math.floor(damage))
	local remaining = math.max(0, currentHp - dmg)
	return remaining, remaining == 0
end

return ResourceMath
