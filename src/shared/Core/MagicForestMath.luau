--!strict
-- Lógica pura (testeable en Lune) del ambiente del claro mágico.

local MagicForestMath = {}

-- 1 dentro del radio interior, 0 fuera del exterior, con transición suave.
function MagicForestMath.Weight(distance: number, inner: number, outer: number): number
	if outer <= inner then
		return if distance <= inner then 1 else 0
	end
	local t = math.clamp((outer - distance) / (outer - inner), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Acerca el valor actual al objetivo sin pasarse.
function MagicForestMath.Approach(current: number, goal: number, step: number): number
	if math.abs(goal - current) <= step then
		return goal
	end
	return current + (if goal > current then step else -step)
end

return MagicForestMath
