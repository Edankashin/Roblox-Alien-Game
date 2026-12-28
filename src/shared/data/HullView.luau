--!strict
-- ReplicatedStorage.Shared.data.HullView: the numbers of the follow camera's hull rule (World/HullView).
return {
	Pad = 0.9, -- studs the camera keeps outside the hull box (its near plane and the panels that stand proud of the box)
	MinDistance = 2.5, -- studs from the head the camera never comes closer than
	FindSeconds = 1, -- how often the ship is looked for while it is not there (it is built after the camp streams in)
}
