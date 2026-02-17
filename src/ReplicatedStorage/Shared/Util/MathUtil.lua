local MathUtil = {}

function MathUtil.ExpNeededForLevel(level, curve)
	return math.floor(curve.Base * (curve.Growth ^ (level - 1)))
end

function MathUtil.Clamp(value, minValue, maxValue)
	return math.max(minValue, math.min(maxValue, value))
end

function MathUtil.Roll(chance)
	return math.random() < chance
end

return MathUtil
