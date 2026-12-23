--!strict
-- ReplicatedStorage.Shared.CatchCue: the pure maths of the capture bar's Field UI cues (Flags.FieldHud). Presentation only: which
-- instruction line an input kind gets, which cue a server verdict shows, and how many hatch lines fit a zone piece.
local CatchCue = {}

export type Cue = "miss" | "good" | "perfect"

-- The strings key of the instruction line for the player's last input: "Gamepad", "Keyboard", anything else is a tap or click.
function CatchCue.InstructionKey(inputKind: string): string
	if inputKind == "Gamepad" then
		return "CATCH_FIELD_PAD"
	elseif inputKind == "Keyboard" then
		return "CATCH_FIELD_KEY"
	end
	return "CATCH_FIELD_TAP"
end

-- The cue for the server's hit field ("Perfect", "Good", or anything else, a miss).
function CatchCue.CueFor(hit: string?): Cue
	if hit == "Perfect" then
		return "perfect"
	elseif hit == "Good" then
		return "good"
	end
	return "miss"
end

-- Hatch lines for a piece `width` wide (of the bar), one per `step`, never more than `maxCount`.
function CatchCue.StripeCount(width: number, step: number, maxCount: number): number
	if width <= 0 or step <= 0 then
		return 0
	end
	return math.clamp(math.floor(width / step), 0, maxCount)
end

return CatchCue
