--!strict
-- ReplicatedStorage.Shared.NeonTone: the colour a Neon part is given so it reads as the hex its data row asks for once the engine has
-- brightened it (data/NeonLook). tests/NeonTone.spec.luau checks it.

local Look = require(script.Parent.data.NeonLook)

local NeonTone = {}

-- The same rule on plain hue, saturation and value (0 to 1), so it can be checked outside the engine.
function NeonTone.Hsv(hue: number, saturation: number, value: number): (number, number, number)
	if saturation < Look.GreyBelow then
		return hue, saturation, value * Look.GreyValue
	end
	if hue > Look.WarmFrom and hue < Look.WarmTo then
		hue += Look.WarmShift
	end
	return hue, math.min(1, saturation * Look.SaturationScale + Look.SaturationAdd), value * Look.Value
end

function NeonTone.Color(color: Color3): Color3
	return Color3.fromHSV(NeonTone.Hsv(color:ToHSV()))
end

return NeonTone
