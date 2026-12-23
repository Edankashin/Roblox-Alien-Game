--!strict
-- The active-play bonus (owner request 2026-12-23: "continue testing the active-play bonus, but do not finalize the production
-- economy"). Round 12's "combo" option (docs/production/reviews/2026-12-23_economy_round12.md, tools/economy_r12.py ACTIVE['combo']):
-- a wild catch pays CatchPaysCrewSeconds of the crew's passive income as bonus Scrap, and the crew earns BoostMultiplier x
-- for BoostSeconds after a catch (online income only; offline income and its cap are never boosted). The boost end time is
-- session state on the server: it is not saved.
-- TO REVERT: set Enabled = false. Behaviour is then exactly what it was before this table existed.
return {
	Enabled = true, -- DEVELOPMENT SETTING for testing. false = off, today's economy.
	CatchPaysCrewSeconds = 8, -- bonus Scrap per wild catch = this many seconds of the crew's current Scrap per second
	BoostMultiplier = 1.25, -- online crew income factor while the boost is on
	BoostSeconds = 90, -- a catch sets the boost to this long; a catch during a boost refreshes it, it never stacks
	AttributeName = "CrewBoostUntil", -- player attribute (server time, workspace:GetServerTimeNow) the server sets and the HUD reads
}
