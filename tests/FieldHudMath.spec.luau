--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local FieldHudMath = require(Shared.FieldHudMath)
local ShipProgress = require(Shared.data.ShipProgress)
local Modules = require(Shared.data.Modules)

describe("FieldHudMath.IsCompact", function()
	it("is compact under 800 wide or 425 tall", function()
		expect(FieldHudMath.IsCompact(568, 320, 800, 425)).toEqual(true)
		expect(FieldHudMath.IsCompact(1280, 400, 800, 425)).toEqual(true)
		expect(FieldHudMath.IsCompact(790, 900, 800, 425)).toEqual(true)
		expect(FieldHudMath.IsCompact(1280, 720, 800, 425)).toEqual(false)
	end)
end)

describe("FieldHudMath.RailFits", function()
	it("fits three slots while they end above the limit on a tall enough screen", function()
		expect(FieldHudMath.RailFits(0.19, 0.13, 3, 0.66, 720, 300)).toEqual(true)
		expect(FieldHudMath.RailFits(0.30, 0.13, 3, 0.66, 720, 300)).toEqual(false)
		expect(FieldHudMath.RailFits(0.19, 0.13, 3, 0.66, 280, 300)).toEqual(false)
	end)
end)

describe("FieldHudMath.SegmentsDone", function()
	local marks = { 0.1, 0.22, 0.4, 0.6, 0.75, 1 }
	it("counts the installed modules from the percent", function()
		local done, total = FieldHudMath.SegmentsDone(0, marks)
		expect(done).toEqual(0)
		expect(total).toEqual(6)
		expect((FieldHudMath.SegmentsDone(0.6, marks))).toEqual(4)
		expect((FieldHudMath.SegmentsDone(0.59, marks))).toEqual(3)
		expect((FieldHudMath.SegmentsDone(0.75, marks))).toEqual(5)
		expect((FieldHudMath.SegmentsDone(1, marks))).toEqual(6)
	end)
	it("treats a list without its final mark as one module short", function()
		local done, total = FieldHudMath.SegmentsDone(0.5, { 0.25, 0.5 })
		expect(done).toEqual(2)
		expect(total).toEqual(3)
	end)
	it("agrees at the last three marks with the real Neon Nexus module weights", function()
		local acc, real = 0, {}
		for _, def in ipairs(Modules.Worlds[3]) do
			acc += def.weight
			table.insert(real, acc)
		end
		expect(#real).toEqual(#ShipProgress.Weights[3])
		expect(math.abs(real[4] - ShipProgress.Weights[3][4]) < 1e-6).toEqual(true)
		expect(math.abs(real[5] - ShipProgress.Weights[3][5]) < 1e-6).toEqual(true)
		expect(math.abs(real[6] - 1) < 1e-6).toEqual(true)
	end)
end)

describe("FieldHudMath.FitScale", function()
	it("leaves a stack that fits alone and shrinks one that does not", function()
		expect(FieldHudMath.FitScale({ 0.06, 0.05 }, { true, true }, 0.025, 0.008, 0.228, 0.6)).toEqual(1)
		local scale = FieldHudMath.FitScale({ 0.075, 0.048, 0.055, 0.055 }, { true, true, true, true }, 0.025, 0.008, 0.228, 0.6)
		expect(scale < 1 and scale >= 0.6).toEqual(true)
		expect(FieldHudMath.FitScale({ 0.5 }, { true }, 0.025, 0.008, 0.228, 0.6)).toEqual(0.6)
		expect(FieldHudMath.FitScale({ 0.5 }, { false }, 0.025, 0.008, 0.228, 0.6)).toEqual(1)
	end)
end)


describe("FieldHudMath.ChipLayout", function()
	local radarLeft = 0.985 - 0.055 * 1.05
	-- the stack in pixel-floored heights at the given screen, as fractions of its height
	local function stack(h: number): { number }
		return { 40 / h, 34 / h, 28 / h, 28 / h }
	end
	it("keeps the right edge where the stack ends above the tracker", function()
		local heights = { 0.06, 0.048 }
		local scale, right = FieldHudMath.ChipLayout(heights, { true, true }, 0.025, 0.008, 0.228, 0.85, 0.985, radarLeft, 0.008)
		expect(scale).toEqual(1)
		expect(right).toEqual(0.985)
	end)
	it("moves left of the tracker at phone sizes so the rectangles never overlap", function()
		for _, size in ipairs({ { 568, 320 }, { 667, 375 }, { 844, 390 }, { 1024, 768 } }) do
			local h = size[2]
			local heights = stack(h)
			local shown = { true, true, true, true }
			local scale, right = FieldHudMath.ChipLayout(heights, shown, 0.025, 0.008, 0.228, 0.85, 0.985, radarLeft, 0.008)
			local sum = 0
			for _, v in ipairs(heights) do
				sum += v * scale
			end
			local bottom = 0.025 + sum + 0.008 * 3
			expect(bottom <= 0.228 + 1e-6 or right <= radarLeft - 0.008 + 1e-9).toEqual(true)
		end
	end)
end)

describe("FieldHudMath score and hint rules", function()
	it("shows a score only once someone has one", function()
		expect(FieldHudMath.ScoreVisible(0, 0)).toEqual(false)
		expect(FieldHudMath.ScoreVisible(1, 0)).toEqual(true)
		expect(FieldHudMath.ScoreVisible(0, 4)).toEqual(true)
	end)
	it("reads the chip's score text", function()
		local a, b = FieldHudMath.ScoreFromChip("0 / 0")
		expect(a).toEqual(0)
		expect(b).toEqual(0)
		expect(FieldHudMath.ScoreFromChip("x2.0")).toEqual(nil)
	end)
	it("maps input to the action hint", function()
		local hints = { KeyboardAndMouse = "E", Gamepad = "X" }
		expect(FieldHudMath.ActionHint(FieldHudMath.InputKind("Keyboard"), hints)).toEqual("E")
		expect(FieldHudMath.ActionHint(FieldHudMath.InputKind("Gamepad1"), hints)).toEqual("X")
		expect(FieldHudMath.ActionHint(FieldHudMath.InputKind("Touch"), hints)).toEqual(nil)
	end)
end)

return true
