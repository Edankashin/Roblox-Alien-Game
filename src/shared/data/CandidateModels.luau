--!strict
-- ReplicatedStorage.Shared.data.CandidateModels: DEVELOPMENT ONLY (Round 13, owner directive 2026-12-23). The supplied Round 11
-- Otis and Frostfang, uploaded as NEW private assets (media/models-v3/candidate_asset_ids.json; nothing live was replaced), shown in
-- place of the live model IN STUDIO ONLY: Services/Models loads them and Shared/RigSource picks their rig rows. Outside Studio, or
-- with Enabled = false, nothing here is read and every species keeps its live model (rollback: Enabled = false).
-- Variant: "art" = the grouped articulated import (the supplied parts' own origins as pivots), "two" = the game's two-part rig.
-- Pivots are studs from the bottom centre at height 3, from media/models-v3/<Alien>/r13_candidate/<Alien>_<variant>.json.
local Types = require(script.Parent.Parent.types.Types)

type Variant = "two" | "art"

local otisArt: Types.RigRow = {
	height = 3,
	parts = {
		{ name = "head", pivot = { 0, 1.1286, -0.6561 }, clips = { { kind = "sway", amp = 6, period = 5.2, phase = 0, axis = "z" }, { kind = "sway", amp = 7, period = 8.4, phase = 0.25, axis = "y" } } }, -- curious tilt and a slow look round
		{ name = "dish", pivot = { -0.7727, 2.5976, 0.5872 }, clips = { { kind = "sway", amp = 28, period = 6.4, phase = 0, axis = "y" } } }, -- the dish scans
		{ name = "lamp", pivot = { 0, 2.6815, -0.1848 }, clips = { { kind = "pulse", amp = 0.07, period = 1.8, phase = 0, axis = "y" } } },
		-- the eight arms: front and back pairs swing about x, the side pairs about z, each a little out of step (gentle tentacle movement)
		{ name = "arm1", pivot = { -0.3314, 0.7442, -0.6456 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.0, axis = "x" } } },
		{ name = "arm2", pivot = { -0.7322, 0.7442, -0.2553 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.125, axis = "z" } } },
		{ name = "arm3", pivot = { -0.7322, 0.7442, 0.2553 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.25, axis = "z" } } },
		{ name = "arm4", pivot = { -0.3314, 0.7442, 0.6456 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.375, axis = "x" } } },
		{ name = "arm5", pivot = { 0.3314, 0.7442, 0.6456 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.5, axis = "x" } } },
		{ name = "arm6", pivot = { 0.7322, 0.7442, 0.2553 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.625, axis = "z" } } },
		{ name = "arm7", pivot = { 0.7322, 0.7442, -0.2553 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.75, axis = "z" } } },
		{ name = "arm8", pivot = { 0.3314, 0.7442, -0.6456 }, clips = { { kind = "sway", amp = 4, period = 3.2, phase = 0.875, axis = "x" } } },
	},
	root = { { kind = "bob", amp = 0.04, period = 2.4, phase = 0, axis = "y" } },
	flourish = {
		every = 10, length = 2,
		moves = {
			{ part = "root", kind = "hop", amp = 0.22, axis = "y", at = 0, length = 0.5 },
			{ part = "dish", kind = "swish", amp = 40, axis = "y", at = 0.3, length = 1.2 },
			{ part = "head", kind = "flare", amp = 12, axis = "z", at = 0.4, length = 1.1 },
		},
	},
}

local otisTwo: Types.RigRow = {
	height = 3,
	parts = { { name = "antenna", pivot = { -0.8767, 1.8187, 0.5357 }, clips = { { kind = "sway", amp = 6, period = 2.8, phase = 0, axis = "z" } } } },
	root = { { kind = "bob", amp = 0.04, period = 2.4, phase = 0, axis = "y" } },
	flourish = {
		every = 10, length = 2,
		moves = {
			{ part = "root", kind = "hop", amp = 0.22, axis = "y", at = 0, length = 0.5 },
			{ part = "antenna", kind = "swish", amp = 18, axis = "z", at = 0.3, length = 1.2 },
		},
	},
}

local breathing: Types.RigClip = { kind = "squash", amp = 0.022, period = 3.4, phase = 0, axis = "y" } -- slow, heavy

local frostArt: Types.RigRow = {
	height = 3,
	parts = {
		{ name = "head", pivot = { 0, 1.4841, -1.2465 }, clips = { { kind = "sway", amp = 2.5, period = 3.4, phase = 0.3, axis = "x" }, { kind = "sway", amp = 3, period = 9, phase = 0, axis = "y" } } }, -- the head rides the breath and surveys
		{ name = "earL", pivot = { -0.6101, 1.8156, -1.2465 }, clips = { { kind = "wag", amp = 14, period = 4.6, phase = 0, axis = "z" }, { kind = "sway", amp = 2.5, period = 3.4, phase = 0.3, axis = "x" } } },
		{ name = "earR", pivot = { 0.6101, 1.8156, -1.2465 }, clips = { { kind = "wag", amp = -14, period = 5.8, phase = 0.4, axis = "z" }, { kind = "sway", amp = 2.5, period = 3.4, phase = 0.3, axis = "x" } } },
		{ name = "tail", pivot = { 0, 0.9861, 0.772 }, clips = { { kind = "sway", amp = 12, period = 3.8, phase = 0, axis = "y" }, { kind = "sway", amp = 4, period = 3.4, phase = 0.5, axis = "x" } } },
		{ name = "legFL", pivot = { -0.5, 0.9483, -0.6948 }, clips = { { kind = "sway", amp = 1.5, period = 3.4, phase = 0, axis = "x" } } },
		{ name = "legFR", pivot = { 0.5, 0.9483, -0.6948 }, clips = { { kind = "sway", amp = 1.5, period = 3.4, phase = 0.5, axis = "x" } } },
		{ name = "legBL", pivot = { -0.4934, 0.9483, 0.5824 }, clips = { { kind = "sway", amp = 1.5, period = 3.4, phase = 0.5, axis = "x" } } },
		{ name = "legBR", pivot = { 0.4934, 0.9483, 0.5824 }, clips = { { kind = "sway", amp = 1.5, period = 3.4, phase = 0, axis = "x" } } },
	},
	root = { breathing },
	flourish = {
		every = 11, length = 2.2,
		moves = {
			{ part = "root", kind = "squash", amp = 0.1, axis = "y", at = 0, length = 0.6 }, -- a stomp, not a spin: weight
			{ part = "head", kind = "flare", amp = -9, axis = "x", at = 0.5, length = 1.2 }, -- chin up
			{ part = "tail", kind = "swish", amp = 28, axis = "y", at = 0.6, length = 1.4 },
			{ part = "earL", kind = "flare", amp = 18, axis = "z", at = 0.5, length = 0.5 },
			{ part = "earR", kind = "flare", amp = -18, axis = "z", at = 0.5, length = 0.5 },
		},
	},
}

local frostTwo: Types.RigRow = {
	height = 3,
	parts = { { name = "head", pivot = { 0, 1.4841, -1.2465 }, clips = { { kind = "sway", amp = 2.5, period = 3.4, phase = 0.3, axis = "x" }, { kind = "sway", amp = 3, period = 9, phase = 0, axis = "y" } } } },
	root = { breathing },
	flourish = {
		every = 11, length = 2.2,
		moves = {
			{ part = "root", kind = "squash", amp = 0.1, axis = "y", at = 0, length = 0.6 },
			{ part = "head", kind = "flare", amp = -9, axis = "x", at = 0.5, length = 1.2 },
		},
	},
}

local variant: Variant = "art"

return {
	Enabled = true, -- Studio only either way; false = every species keeps its live model
	Variant = variant,
	AssetIds = {
		Otis = { two = 119099557051782, art = 101154926848954 },
		Frostfang = { two = 70589382031793, art = 84887939224965 },
	} :: { [string]: { [string]: number } },
	Scale = { Otis = 1, Frostfang = 1.1323 } :: { [string]: number }, -- built at height 3; Frostfang as its live cube model
	-- the palette image Roblox made from each upload (private, same owner as the meshes); the installer puts it on the mesh itself
	TextureIds = {
		Otis = 116133289421176,
		Frostfang = 131774076880685,
	} :: { [string]: number },
	-- the supplied canopy's three glass materials (the import drops their colour and alpha): colour and Transparency by part name
	Glass = {
		glass1 = { color = "A3C0FF", transparency = 0.68 },
		glass2 = { color = "AAD8FF", transparency = 0.87 },
		glass3 = { color = "B8D6FF", transparency = 0.93 },
	} :: { [string]: { color: string, transparency: number } },
	-- T-R14-ANIM-GLOW: the glow the import lost, rebuilt client-side by World/CandidateGlow (Studio only, with Enabled). First guesses; tune in Studio.
	-- Offsets and sizes are model-local studs at height 3 (RefHeight), x right, y up, -z the front, from the model's pivot (bottom centre); they scale
	-- with the clone. The Neon screen is one thin Part; the light is a PointLight (none in a ViewportFrame thumbnail).
	Glow = {
		RefHeight = 3,
		MaxUpdateDistance = 140, -- studs from the camera: beyond this the accent is not moved (nothing sees it)
		LightDistance = 60, -- a light only shines within this many studs of the camera
		MaxLights = 8, -- at most this many glow lights on at once (the nearest)
		Species = {
			Otis = {
				ScreenOffset = { 0, 1.03, -1.235 }, -- just proud of the chest screen: rays in Studio hit the body at z -1.217 for y 0.9 to 1.1 (at -1.08 the part was buried)
				ScreenSize = { 0.55, 0.28, 0.03 },
				ScreenColor = "3FE6F5",
				ScreenTransparency = 0.4, -- seen in Studio: at 0.1 the plate hid the screen's own drawn lines
				LampPart = "lamp", -- the articulated variant lights from this part
				LampNeon = true, -- Round 16: that part is drawn Neon in LampColor, a warm point on the helmet (seen at 40 studs in daylight: a small gain; Otis still reads mainly by colour)
				LampOffset = { -0.77, 2.6, 0.59 }, -- the two-part variant (no lamp part): the antenna's tip
				LampColor = "FFC878",
				LampBrightness = 0.8,
				LampRange = 7,
			},
		} :: { [string]: { [string]: any } },
	},
	Rigs = {
		two = { Otis = otisTwo, Frostfang = frostTwo },
		art = { Otis = otisArt, Frostfang = frostArt },
	} :: { [string]: { [string]: Types.RigRow } },
}
