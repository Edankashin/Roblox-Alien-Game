--!strict
-- ReplicatedStorage.Shared.data.ShipProgress: numbers for the Ship panel's Round 14 changes (UI/ShipScreen, Shared/FieldPolicy).
return {
	-- A control that has asked the server ignores further presses until the answer comes back or this many seconds pass.
	RequestTimeoutSeconds = 4,
	-- The ship's progress as the player reads it, by world: the share shown after each installed module, in build order. Only
	-- worlds listed here use it (Neon Nexus, six modules: the first four total 60%, City Grid 75%, the engine 100%); others show
	-- a plain share of their modules (FieldPolicy.ShipFraction).
	Weights = {
		[3] = { 0.15, 0.30, 0.45, 0.60, 0.75, 1 },
	},
}
