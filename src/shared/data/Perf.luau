--!strict
-- ReplicatedStorage.Shared.data.Perf: numbers for the Studio /perf dev command (client frame-time sampling, World.PerfProbe).
return {
	DefaultSeconds = 10,
	MaxSeconds = 60,
	SlowFrameMs = 33, -- a frame over this many milliseconds counts as slow
}
