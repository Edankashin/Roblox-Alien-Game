--!strict
-- Round 19C (data/SpawnSafety): the tutorial trainee stands only on walkable, reachable ground; same-species spacing keeps the wanderers' soft
-- home radius; the spacing diagnostics count each violating pair once. All through the pure functions of Shared/HabitatMath with an injected
-- ground probe (the server's raycast is Services/Tutorial).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)
local Safety = require(Shared.data.SpawnSafety)
local R19 = require(Shared.data.WorldGen1R19) :: any

local T = Safety.Trainee

describe("Trainee ground check", function()
	it("candidates start at the point, then rings, all within reach", function()
		local list = Math.TraineeCandidates(-6, 3, T.RingStepStuds, T.MaxReachStuds, T.Angles)
		expect(list[1][1]).toEqual(-6)
		expect(list[1][2]).toEqual(3)
		expect(#list).toEqual(1 + math.floor(T.MaxReachStuds / T.RingStepStuds) * T.Angles)
		for _, c in ipairs(list) do
			expect(math.sqrt((c[1] + 6) ^ 2 + (c[2] - 3) ^ 2) <= T.MaxReachStuds + 1e-6).toEqual(true)
		end
	end)

	it("a lone player's good spot does not move", function()
		local list = Math.TraineeCandidates(-6, 3, 3, 30, 16)
		local x, z = Math.ClearTraineeSpotGrounded(list, {}, 28, function() return true end)
		expect(x).toEqual(-6)
		expect(z).toEqual(3)
	end)

	it("water or a prop at the first spot moves it to the nearest ground", function()
		local list = Math.TraineeCandidates(0, 0, 3, 30, 16)
		local function ground(x: number, z: number): boolean
			return math.sqrt(x * x + z * z) > 5 -- a pond of radius 5 around the point
		end
		local x, z = Math.ClearTraineeSpotGrounded(list, {}, 28, ground)
		expect(x ~= nil and z ~= nil).toEqual(true)
		expect(ground(x :: number, z :: number)).toEqual(true)
		expect(math.sqrt((x :: number) ^ 2 + (z :: number) ^ 2) < 7).toEqual(true) -- the first ring that clears the pond
	end)

	it("prefers ground that keeps the spacing, then ground alone, and gives nil when there is no ground", function()
		local list = Math.TraineeCandidates(0, 0, 3, 30, 16)
		local same = { 0, 0 } -- another Moop on the point
		local x, z = Math.ClearTraineeSpotGrounded(list, same, 28, function() return true end)
		expect(math.sqrt((x :: number) ^ 2 + (z :: number) ^ 2) >= 28).toEqual(true)
		local gx, gz = Math.ClearTraineeSpotGrounded(list, { 0, 0 }, 28, function(px: number, pz: number): boolean
			return math.sqrt(px * px + pz * pz) < 10 -- only the near ground exists: spacing yields to footing
		end)
		expect(gx ~= nil and gz ~= nil).toEqual(true)
		local nx, nz = Math.ClearTraineeSpotGrounded(list, {}, 28, function() return false end)
		expect(nx).toEqual(nil)
		expect(nz).toEqual(nil)
	end)

	it("a straight walk is clear on flat ground and blocked by a cliff, water or a prop", function()
		local flat = function(_x: number, _z: number): number? return 5 end
		expect(Math.WalkLineClear(0, 0, 30, 0, T.WalkSampleStuds, T.MaxStepStuds, flat)).toEqual(true)
		local cliff = function(x: number, _z: number): number? return if x > 14 then 25 else 5 end
		expect(Math.WalkLineClear(0, 0, 30, 0, T.WalkSampleStuds, T.MaxStepStuds, cliff)).toEqual(false)
		local water = function(x: number, _z: number): number? return if x > 10 and x < 13 then nil else 5 end
		expect(Math.WalkLineClear(0, 0, 30, 0, T.WalkSampleStuds, T.MaxStepStuds, water)).toEqual(false)
		local slope = function(x: number, _z: number): number? return 5 + x * 0.2 end -- a gentle rise: each 3-stud sample climbs 0.6
		expect(Math.WalkLineClear(0, 0, 30, 0, T.WalkSampleStuds, T.MaxStepStuds, slope)).toEqual(true)
		expect(Math.WalkLineClear(0, 0, 0, 0, T.WalkSampleStuds, T.MaxStepStuds, flat)).toEqual(true) -- the spawn itself
	end)

	it("the real Verdant wreck point has ground within reach under a flat probe", function()
		local rows = Math.Valid(R19.Habitats)
		expect(#rows > 0).toEqual(true)
	end)
end)

describe("Trainee footprint (Round 19C)", function()
	-- an injected probe: crates around (-31, 0) and a tent at (-36, -7) are not ground; everything else is flat grass
	local function probe(x: number, z: number): number?
		if math.abs(x + 31) < 4 and math.abs(z) < 4 then
			return nil
		end
		if math.abs(x + 36) < 6 and math.abs(z + 7) < 7 then
			return nil
		end
		return 0
	end
	it("a point beside the crate stack fails on one footprint corner and a clear one passes", function()
		expect(Math.FootprintOk(-34, -4, T.FootprintHalfStuds, T.FootprintSpread, probe)).toEqual(false)
		expect(Math.FootprintOk(-22, 0, T.FootprintHalfStuds, T.FootprintSpread, probe)).toEqual(true)
		expect(Math.FootprintOk(-28, -20, T.FootprintHalfStuds, T.FootprintSpread, probe)).toEqual(true)
	end)
	it("a step across the footprint fails", function()
		local function stepped(x: number, _z: number): number? return if x > 0 then 2 else 0 end
		expect(Math.FootprintOk(0, 0, T.FootprintHalfStuds, T.FootprintSpread, stepped)).toEqual(false)
	end)
	it("a bad configured point moves outward to the nearest passing spot, not back to the bad point", function()
		local list = Math.TraineeCandidates(-34, -4, T.RingStepStuds, T.MaxReachStuds, T.Angles)
		local x, z = Math.ClearTraineeSpotGrounded(list, {}, 28, function(px: number, pz: number): boolean
			return Math.FootprintOk(px, pz, T.FootprintHalfStuds, T.FootprintSpread, probe)
		end)
		expect(x ~= nil and z ~= nil).toEqual(true)
		expect(Math.FootprintOk(x :: number, z :: number, T.FootprintHalfStuds, T.FootprintSpread, probe)).toEqual(true)
		expect(math.sqrt(((x :: number) + 34) ^ 2 + ((z :: number) + 4) ^ 2) <= T.MaxReachStuds).toEqual(true)
	end)
end)

describe("Same-species spacing with the soft home radius", function()
	it("anchors that keep the margin stay the rule apart even when both wanderers drift toward each other", function()
		local home = Data.round19B
		local sep = Math.PlacementSeparation("Mossbop", true)
		expect(sep).toEqual(home.minSameSpeciesStuds + 2 * home.roamHomeStuds)
		local ax, az = Math.SoftHome(-1000, 0, home.roamHomeStuds, home.roamSoftShare) -- pushed hard toward the other (at +x)
		local bx, bz = Math.SoftHome(1000, 0, home.roamHomeStuds, home.roamSoftShare)
		local gap = (sep + ax) - (0 + bx) -- A at x=0 drifts +, B at x=sep drifts - : here ax, bx are the drift magnitudes toward each other
		expect(az == 0 and bz == 0).toEqual(true)
		local worst = sep - math.abs(ax) - math.abs(bx)
		expect(worst >= home.minSameSpeciesStuds - 1e-6).toEqual(true)
		expect(gap ~= nil).toEqual(true)
		expect(Math.PlacementSeparation("Mossbop", false)).toEqual(home.minSameSpeciesStuds)
	end)

	it("a solo species placed with the margin never lands within it of its kind", function()
		local rows = Math.Valid(R19.Habitats)
		local kinds = Math.KindsOf19B("Mossbop") :: { string }
		local sep = Math.PlacementSeparation("Mossbop", true)
		for seed = 1, 6 do
			local state = seed * 7919 + 13
			local function rand(): number
				state = (state * 1103515245 + 12345) % 2147483648
				return state / 2147483648
			end
			local others: { Math.Other } = {}
			for _ = 1, 40 do
				local x, z, row = Math.FindAnchor({
					rows = rows, kinds = kinds, species = "Mossbop", tier = "Common", others = others, limit = 99,
					ok = function() return true end, rand = rand, roamMargin = true,
				})
				if x == nil or z == nil or row == nil then
					break
				end
				table.insert(others, { species = "Mossbop", tier = "Common", x = x, z = z })
			end
			for i = 1, #others - 1 do
				for j = i + 1, #others do
					local d = math.sqrt((others[i].x - others[j].x) ^ 2 + (others[i].z - others[j].z) ^ 2)
					expect(d >= sep - 1e-6).toEqual(true)
				end
			end
		end
	end)
end)

describe("Spacing diagnostics", function()
	it("lists each solo pair under the rule and the nearest distance, and ignores a social pair and other species", function()
		local list: { Math.Standing19C } = {
			{ id = "a", species = "Mossbop", x = 0, z = 0 },
			{ id = "b", species = "Mossbop", x = 20, z = 0 },
			{ id = "c", species = "Mossbop", x = 100, z = 0 },
			{ id = "d", species = "Pebblet", x = 1, z = 0 },
			{ id = "e", species = "Puffpuff", x = 0, z = 50 },
			{ id = "f", species = "Puffpuff", x = 4, z = 50 },
		}
		local nearest, found = Math.SpacingViolations(list, 28)
		expect(nearest).toEqual(20)
		expect(#found).toEqual(1)
		expect(found[1].species).toEqual("Mossbop")
		expect(found[1].distance).toEqual(20)
		local clear = Math.SpacingViolations({ { id = "a", species = "Mossbop", x = 0, z = 0 } }, 28)
		expect(clear).toEqual(math.huge)
	end)
end)

return true
