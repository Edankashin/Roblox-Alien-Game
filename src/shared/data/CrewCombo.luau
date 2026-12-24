--!strict
-- ReplicatedStorage.Shared.data.CrewCombo: the Crew Combo (Round 17, owner 2026-12-24). Every `Every` genuine wild catches the
-- crew pays `CrewSeconds` of its baseline production (the crew's Scrap per second with no pass, power-up or boost multiplier)
-- as bonus Scrap, never more than the world's cap. The count lives in the save (profile.stats.combo), so it never expires:
-- a miss, a flee, leaving or a week away changes nothing. Only Catching's wild catch counts (eggs, gifts, shop aliens and
-- dev grants never do), and the payout is written in the same profile update as the catch, so it cannot pay twice.
-- On only with data/Flags.EconTrial (dev and private QA places). TO REVERT: the flag, or Enabled = false here.
local Flags = require(script.Parent.Flags)

return {
	Enabled = Flags.EconTrial,
	Every = 3, -- catches per payout
	CrewSeconds = 30, -- seconds of baseline crew production per payout (the study compared 0, 15, 30 and 60)
	MinScrap = 10, -- a payout with no crew seated yet still pays this much, so the third catch is never a dud
	-- The most one payout can be, by the world the ship is on; a world not listed uses Default.
	MaxScrap = { [1] = 1500, [2] = 2500, [3] = 5000 } :: { [number]: number },
	DefaultMaxScrap = 5000,
}
