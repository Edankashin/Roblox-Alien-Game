--!strict
-- Three jobs at launch, named to feel like play. Tinker arrives with World 3 (unlockWorld 3: its station stands, and its workers
-- seat, only once the ship has reached World 3). It is in Order so it pays Scrap, assembles ship parts and grows its workers like the
-- others; data/Tinker holds what is special about it.
return {
	Order = { "Gather", "Build", "Spark", "Tinker" },
	Jobs = {
		Gather = { name = "Gather", station = "Picnic Table", verb = "gathering", commonsOnly = true, unlockWorld = 1 },
		Build = { name = "Build", station = "Treehouse Bench", verb = "building", commonsOnly = false, unlockWorld = 1 },
		Spark = { name = "Spark", station = "Glow Flower", verb = "sparking", commonsOnly = false, unlockWorld = 1 },
		Tinker = { name = "Tinker", station = "Gadget Nook", verb = "tinkering", commonsOnly = false, unlockWorld = 3 },
	},
}
