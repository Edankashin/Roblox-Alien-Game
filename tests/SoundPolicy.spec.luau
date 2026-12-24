--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local SoundPolicy = require(Shared.SoundPolicy)
local SoundCues = require(Shared.data.SoundCues)
local Sounds = require(Shared.data.Sounds)

local P = SoundCues.Policy
local function cue(extra: any): SoundCues.Cue
	local base = { layers = { { sound = "Click", speed = 1, volume = 1, delay = 0 } }, priority = 30, length = 1 }
	for k, v in extra do
		(base :: any)[k] = v
	end
	return base :: any
end

describe("SoundPolicy", function()
	it("drops a repeat inside the minimum interval", function()
		local s = SoundPolicy.NewState()
		local c = cue({ minGap = 0.5 })
		expect(SoundPolicy.Request(s, "a", c, P, 0, 0.5).play).toEqual(true)
		expect(SoundPolicy.Request(s, "a", c, P, 0.2, 0.5).reason).toEqual("gap")
		expect(SoundPolicy.Request(s, "a", c, P, 0.6, 0.5).play).toEqual(true)
	end)
	it("caps simultaneous cues but lets protected ones through", function()
		local s = SoundPolicy.NewState()
		for i = 1, P.MaxOneShots do
			expect(SoundPolicy.Request(s, "k" .. i, cue({ length = 5 }), P, 0, 0.5).play).toEqual(true)
		end
		expect(SoundPolicy.Request(s, "extra", cue({ length = 5 }), P, 0.1, 0.5).reason).toEqual("cap")
		expect(SoundPolicy.Request(s, "big", cue({ priority = P.ProtectPriority }), P, 0.1, 0.5).play).toEqual(true)
		expect(SoundPolicy.ActiveCount(s, 10)).toEqual(0)
	end)
	it("varies pitch within the jitter and not at all without one", function()
		local s = SoundPolicy.NewState()
		local lo = SoundPolicy.Request(s, "j", cue({ pitchJitter = 0.1 }), P, 0, 0)
		local hi = SoundPolicy.Request(s, "j2", cue({ pitchJitter = 0.1 }), P, 0, 1)
		expect(math.abs(lo.speed - 0.9) < 1e-9).toEqual(true)
		expect(math.abs(hi.speed - 1.1) < 1e-9).toEqual(true)
		expect(SoundPolicy.Request(s, "n", cue({}), P, 0, 0.9).speed).toEqual(1)
	end)
	it("scales layers to the master ceiling", function()
		local layers = { { sound = "a", speed = 1, volume = 1, delay = 0 }, { sound = "b", speed = 1, volume = 1, delay = 0 } }
		local g = SoundPolicy.Gains(layers, 1)
		expect(math.abs(g[1] + g[2] - 1) < 1e-9).toEqual(true)
		expect(SoundPolicy.Gains(layers, 3)[1]).toEqual(1)
	end)
	it("ducks lesser cues and drops the weakest during a big moment", function()
		local s = SoundPolicy.NewState()
		local big = SoundCues.Cues.ShipComplete
		expect(SoundPolicy.Request(s, "ship", big, P, 0, 0.5).play).toEqual(true)
		local mid = SoundPolicy.Request(s, "c", cue({ priority = 30 }), P, 1, 0.5)
		expect(mid.play).toEqual(true)
		expect(mid.gain).toEqual((big.duck :: SoundCues.Duck).level)
		expect(SoundPolicy.Request(s, "tick", cue({ priority = 10 }), P, 1, 0.5).reason).toEqual("ducked")
		expect(SoundPolicy.Request(s, "later", cue({ priority = 10 }), P, 10, 0.5).play).toEqual(true)
		expect(SoundPolicy.DuckLevel(s, 10)).toEqual(1)
	end)
	it("keeps every cue layer on a real sound id and under the ceiling", function()
		for name, c in SoundCues.Cues do
			local total = 0
			for _, layer in c.layers do
				local id = SoundPolicy.ResolveId(Sounds, layer.sound)
				expect(id ~= "" and id ~= "rbxassetid://0").toEqual(true)
				total += layer.volume
			end
			local g = SoundPolicy.Gains(c.layers, P.MasterCeiling)
			local sum = 0
			for _, v in g do
				sum += v
			end
			expect(sum <= P.MasterCeiling + 1e-9).toEqual(true)
			expect(c.priority >= 0 and c.length > 0).toEqual(true)
			expect(name ~= "").toEqual(true)
		end
	end)
	it("gives each event a distinct layer signature", function()
		local seen: { [string]: string } = {}
		for name, c in SoundCues.Cues do
			local parts: { string } = {}
			for _, layer in c.layers do
				table.insert(parts, layer.sound .. "@" .. layer.speed)
			end
			local sig = table.concat(parts, "+")
			expect(seen[sig]).toEqual(nil)
			seen[sig] = name
		end
	end)
end)

return true
