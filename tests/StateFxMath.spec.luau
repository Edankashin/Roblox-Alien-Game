--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.StateFxMath)
local Data = require(Shared.data.StateFx)
local States = require(Shared.data.AlienStates)

describe("StateFxMath sockets", function()
	it("puts work at the front, capture at the centre, root at the feet", function()
		local _, wy, wz = Math.Offset("FX_Work", 2, 4, 6)
		expect(wz).toEqual(-3)
		expect(wy < 0).toEqual(true)
		local cx, cy, cz = Math.Offset("FX_Capture", 2, 4, 6)
		expect(cx + cy + cz).toEqual(0)
		local _, ry = Math.Offset("FX_Root", 2, 4, 6)
		expect(ry).toEqual(-2)
		local ux, uy, uz = Math.Offset("Nope", 2, 4, 6)
		expect(ux + uy + uz).toEqual(0)
	end)
end)

describe("StateFxMath count", function()
	it("scales, keeps one when on, and honours the cap", function()
		expect(Math.Count(4, 1, 6)).toEqual(4)
		expect(Math.Count(4, 0.5, 6)).toEqual(2)
		expect(Math.Count(4, 0.2, 6)).toEqual(1)
		expect(Math.Count(4, 0, 6)).toEqual(0)
		expect(Math.Count(9, 1, 5)).toEqual(5)
	end)
end)

describe("StateFxMath gate", function()
	it("limits per frame and per second", function()
		local g = Math.NewGate(2, 3)
		expect(g.Try(0, 1)).toEqual(true)
		expect(g.Try(0.01, 1)).toEqual(true)
		expect(g.Try(0.02, 1)).toEqual(false)
		expect(g.Try(0.03, 2)).toEqual(true)
		expect(g.Try(0.04, 3)).toEqual(false) -- the third in the second window is spent
		expect(g.Try(1.1, 4)).toEqual(true)
	end)
end)

describe("data/StateFx", function()
	it("names real families, recipes and bounded counts", function()
		local fam = {}
		for _, f in ipairs(States.Families) do
			fam[f] = true
		end
		for marker, row in pairs(Data.Markers) do
			expect(table.find(States.Markers, marker) ~= nil).toEqual(true)
			for family, name in pairs(row.families) do
				expect(fam[family]).toEqual(true)
				expect(Data.Recipes[name] ~= nil).toEqual(true)
			end
		end
		for _, marker in ipairs(States.Markers) do
			expect(Data.Markers[marker] ~= nil).toEqual(true)
		end
		for _, r in pairs(Data.Recipes) do
			expect(r.count >= 1 and r.count <= Data.MaxCount).toEqual(true)
			expect(r.cap >= r.count and r.cap <= Data.MaxCount).toEqual(true)
			expect(r.lifetime[2] <= 1).toEqual(true)
			expect(table.find(Data.SocketOrder, r.socket) ~= nil).toEqual(true)
		end
	end)
	it("plays nothing for flyers and anomalies on Footstep, and reuses the flourish for Signature", function()
		expect(Data.Markers.Footstep.families.flyer).toEqual(nil)
		expect(Data.Markers.Footstep.families.anomaly).toEqual(nil)
		expect(Data.Markers.Signature.reuseFlourish).toEqual(true)
	end)
	it("keeps the phone budget under the desktop one", function()
		local p, d = Data.Budget.Phone, Data.Budget.Desktop
		expect(p.PerFrame <= d.PerFrame and p.PerSecond < d.PerSecond and p.Pool < d.Pool and p.Distance < d.Distance).toEqual(true)
	end)
end)
return true
