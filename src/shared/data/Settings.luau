--!strict
-- Player preferences: every key the Settings screen shows, in display order, with the values the
-- server accepts. A "level" key picks one of `levels` (0-based index stored on the profile; the value
-- at that index is the multiplier the client applies, or the stored value itself when the row names its levels
-- through `levelKeys`); a "toggle" key stores 0 or 1. Defaults are the index (or 0/1) a fresh profile starts
-- with. Strings: SETTINGS_<key> for the label, SETTINGS_LEVEL_<n> for level names (or the row's `levelKeys`, one
-- string key per level, when it has them), SETTINGS_ON / SETTINGS_OFF for toggles.
export type SettingDef = { key: string, kind: "level" | "toggle", levels: { number }?, levelKeys: { string }?, default: number }

local Order: { SettingDef } = {
	{ key = "Ambience", kind = "level", levels = { 0, 0.33, 0.66, 1 }, default = 2 }, -- multiplies Sounds.Volume.Ambience
	{ key = "Music", kind = "level", levels = { 0, 0.33, 0.66, 1 }, default = 3 }, -- the music group's volume (data/Music rows are the mix under it)
	{ key = "Sounds", kind = "level", levels = { 0, 0.33, 0.66, 1 }, default = 3 }, -- multiplies Sounds.Volume.UI
	{ key = "ReducedMotion", kind = "toggle", default = 0 }, -- shortens tweens and skips shakes (on top of the system setting)
	{ key = "Silhouettes", kind = "toggle", default = 1 }, -- uncaught species render as shadows until approached
	-- which of the other players' catches announce to this player (data/Notify OthersCatch): Off, Big only (a Rare in chat, an Epic as a toast,
	-- a Legendary and up as a banner) or All (a Rare as a quiet line too). The Rush, Shower, Warden, Peddler and Server Luck always banner.
	{ key = "Announcements", kind = "level", levels = { 0, 1, 2 }, levelKeys = { "SETTINGS_Announce_0", "SETTINGS_Announce_1", "SETTINGS_Announce_2" }, default = 1 },
	-- Comfort settings (docs/TESTING.md "Comfort settings"). Particles: the stored index picks the multiplier every client particle count and rate is
	-- scaled by (Full, Reduced, Minimal; ComfortMath keeps one particle for an effect that carries meaning). Flashes off: full-screen flashes become a
	-- faint slow fade (Comfort below), the zone and light flashes are dropped. ScreenShake off: no camera shake. SkipCinematics on: the ship
	-- celebration and other already-skippable sequences skip themselves (the result is still shown).
	{ key = "Particles", kind = "level", levels = { 1, 0.5, 0.2 }, levelKeys = { "SETTINGS_Particles_0", "SETTINGS_Particles_1", "SETTINGS_Particles_2" }, default = 0 },
	{ key = "Flashes", kind = "toggle", default = 1 },
	{ key = "ScreenShake", kind = "toggle", default = 1 },
	{ key = "SkipCinematics", kind = "toggle", default = 0 },
	-- who may visit the home planet (data/Visiting LockOwnerOnly, LockFriends, LockAnyone): the stored index is the value
	{ key = "HomeLock", kind = "level", levels = { 0, 1, 2 }, levelKeys = { "SETTINGS_HomeLock_0", "SETTINGS_HomeLock_1", "SETTINGS_HomeLock_2" }, default = 1 },
}

local ById: { [string]: SettingDef } = {}
for _, def in ipairs(Order) do
	ById[def.key] = def
end

-- Numbers of the comfort settings. MeaningfulMinParticles: the fewest particles an effect that carries meaning (a catch result) may
-- scale down to. Soft*: what a full-screen flash becomes with Flashes off (a faint wash that fades over several seconds: a
-- transparency, seconds), SoftZoneFlashPeriod the one slow fade of the capture bar's zone flash.
local Comfort = {
	MeaningfulMinParticles = 1,
	SoftFlashStart = 0.9,
	SoftFlashSeconds = 1.6,
	SoftWashPeakMin = 0.92,
	SoftWashRiseSeconds = 0.5,
	SoftWashSeconds = 1.6,
	SoftZoneFlashPeriod = 1.2,
}

return { Order = Order, ById = ById, Comfort = Comfort }
