--!strict
-- ReplicatedStorage.Shared.SkyMath: the plain arithmetic of the blocky sky (World.SkyDome, data/Skies): the colour at a height of a list
-- of hex colours, and how much of the night there is at a clock time. tests/SkyMath.spec.luau checks it.

local SkyMath = {}

-- The colour at `share` (0 the first, 1 the last) along evenly spaced hex colours.
function SkyMath.Gradient(colors: { string }, share: number): Color3
	local count = #colors
	if count == 1 then
		return Color3.fromHex(colors[1])
	end
	local place = math.clamp(share, 0, 1) * (count - 1)
	local index = math.min(count - 2, math.floor(place))
	return Color3.fromHex(colors[index + 1]):Lerp(Color3.fromHex(colors[index + 2]), place - index)
end

-- 1 in the night, 0 in the day, easing over the dawn and dusk hours ({ from, to } in ClockTime).
function SkyMath.Night(clockTime: number, dawn: { number }, dusk: { number }): number
	if clockTime <= dawn[1] or clockTime >= dusk[2] then
		return 1
	elseif clockTime < dawn[2] then
		return 1 - (clockTime - dawn[1]) / (dawn[2] - dawn[1])
	elseif clockTime <= dusk[1] then
		return 0
	end
	return (clockTime - dusk[1]) / (dusk[2] - dusk[1])
end

return SkyMath
