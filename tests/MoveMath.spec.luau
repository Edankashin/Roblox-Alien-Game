--!strict
-- Shared/MoveMath with the real data: legitimate movement never flags (walk, mount sprint, hover train, glide, fall, respawn, lag
-- spikes) and the exploits do (a 300 stud teleport in one sample, repeated hops above top speed).
local Shared = game:GetService("ReplicatedStorage").Shared
local MoveMath = require(Shared.MoveMath)
local Data = require(Shared.data.MoveGuard)
local Gear = require(Shared.data.Gear)
local Mounts = require(Shared.data.Mounts)
local HoverTrain = require(Shared.data.HoverTrain)

local walk = Gear.BaseWalkSpeed
local top = MoveMath.MaxHorizontal({
	baseWalk = walk,
	gearMultipliers = { Gear.Boots.speedMultiplier, Gear.Hoverboard.speedMultiplier },
	mountMultipliers = { Mounts.SpeedByTier.Cosmic * Mounts.Traversals.Sprint.speedScale, Mounts.Slot.Starter.speed },
	buffMultiplier = 1.5,
	trainSpeed = HoverTrain.SpeedStudsPerSecond,
	glideSpeed = Data.GlideStudsPerSecond,
	headroom = Data.SpeedHeadroom,
})
local limits: MoveMath.Limits = {
	maxHorizontal = top,
	maxRise = Data.MaxRiseStudsPerSecond,
	maxFall = Data.MaxFallStudsPerSecond,
	slackSeconds = Data.SlackSeconds,
	fixedSlackStuds = Data.FixedSlackStuds,
}
local DT = Data.SampleSeconds

-- Walks the state along +X at `speed` studs/s for `seconds`; returns how many samples flagged.
local function run(state: MoveMath.State, speed: number, seconds: number, dy: number?): number
	local flags = 0
	local steps = math.floor(seconds / DT)
	for _ = 1, steps do
		local jumped = MoveMath.Step(state, state.x + speed * DT, state.y + (dy or 0) * DT, state.z, state.t + DT, limits)
		if jumped then
			flags += 1
		end
	end
	return flags
end

describe("MoveMath.MaxHorizontal", function()
	it("is the best walk (Cosmic mount x speed burst x train deck) with headroom, 16 x 2.24 x 1.5 + 24, x1.1", function()
		expect(math.abs(top - (walk * 2.24 * 1.5 + HoverTrain.SpeedStudsPerSecond) * Data.SpeedHeadroom) < 1e-6).toEqual(true)
	end)
	it("is at least the glide speed", function()
		expect(top >= Data.GlideStudsPerSecond).toEqual(true)
	end)
end)

describe("legitimate movement", function()
	it("plain walking never flags", function()
		expect(run(MoveMath.NewState(0, 0, 0, 0, limits), walk, 30)).toEqual(0)
	end)
	it("the fastest mount sprint with a speed burst never flags", function()
		expect(run(MoveMath.NewState(0, 0, 0, 0, limits), walk * 2.24 * 1.5, 30)).toEqual(0)
	end)
	it("a glide at the glide speed never flags", function()
		expect(run(MoveMath.NewState(0, 0, 0, 0, limits), Data.GlideStudsPerSecond, 20)).toEqual(0)
	end)
	it("a fall at terminal speed never flags", function()
		expect(run(MoveMath.NewState(0, 500, 0, 0, limits), 0, 1.5, -200)).toEqual(0)
	end)
	it("a jump launch never flags", function()
		expect(run(MoveMath.NewState(0, 0, 0, 0, limits), walk, 0.5, 80)).toEqual(0)
	end)
	it("a 300 ms lag spike that delivers 300 ms of top-speed walking at once does not flag", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		run(s, walk, 5)
		local jumped = MoveMath.Step(s, s.x + walk * 0.3 + walk * DT, s.y, s.z, s.t + DT, limits)
		expect(jumped).toEqual(false)
	end)
	it("a server hitch (a 3 s gap between samples) allows 3 s of walking", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		local jumped = MoveMath.Step(s, walk * 3, 0, 0, 3, limits)
		expect(jumped).toEqual(false)
	end)
	it("a respawn far from the death spot flags nothing inside the Allow window", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		MoveMath.Allow(s, 0, Data.RespawnAllowSeconds)
		local jumped = MoveMath.Step(s, 400, 20, -300, DT, limits)
		expect(jumped).toEqual(false)
		-- afterwards tracking continues from the respawn point: ordinary walking is clean
		s.t = s.t
		expect(run(s, walk, 10)).toEqual(0)
	end)
end)

describe("exploits", function()
	it("a 300 stud teleport in one sample flags, once", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		run(s, 0, 2)
		local jumped, excess = MoveMath.Step(s, 300, 0, 0, s.t + DT, limits)
		expect(jumped).toEqual(true)
		expect(excess > 100).toEqual(true)
		-- the bucket restarts at the new position: standing still there is clean
		expect(run(s, 0, 5)).toEqual(0)
	end)
	it("a vertical teleport of 200 studs up flags", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		local jumped = MoveMath.Step(s, 0, 200, 0, DT, limits)
		expect(jumped).toEqual(true)
	end)
	it("repeated 30 stud hops every sample (120 studs/s) flag within a few samples", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		local flags = run(s, 30 / DT, 3)
		expect(flags > 0).toEqual(true)
	end)
	it("a sustained speed hack of 1.5x top speed flags", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		expect(run(s, top * 1.5, 10) > 0).toEqual(true)
	end)
	it("the Allow window ends: a teleport after it flags again", function()
		local s = MoveMath.NewState(0, 0, 0, 0, limits)
		MoveMath.Allow(s, 0, 1)
		expect(run(s, 0, 2)).toEqual(0)
		local jumped = MoveMath.Step(s, 300, 0, 0, s.t + DT, limits)
		expect(jumped).toEqual(true)
	end)
end)

return {}
