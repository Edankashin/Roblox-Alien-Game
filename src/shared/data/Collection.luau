--!strict
-- ReplicatedStorage.Shared.data.Collection: layout and limits of the Index's animated detail view (Flags.AlienDetail) and the collection
-- gallery (Flags.CollectionGallery). Every rectangle is a fraction of its parent; nothing here touches saves, rewards or odds.
return {
	-- The detail view: one panel over the Index, the model at left (drag turns it), the facts and buttons at right.
	Detail = {
		Panel = { W = 0.86, H = 0.86 },
		View = { X = 0.03, Y = 0.05, W = 0.55, H = 0.9 },
		Close = { X = 0.89, Y = 0.03, W = 0.08, H = 0.12 },
		Name = { X = 0.62, Y = 0.15, W = 0.35, H = 0.1 },
		Tag = { X = 0.62, Y = 0.26, W = 0.35, H = 0.08 },
		Flavour = { X = 0.62, Y = 0.35, W = 0.35, H = 0.16 },
		Facts = { X = 0.62, Y = 0.52, W = 0.35, H = 0.2 },
		Signature = { X = 0.62, Y = 0.74, W = 0.35, H = 0.11 },
		Step = { Y = 0.87, H = 0.11, W = 0.17, Gap = 0.01 }, -- previous and next share the right column's foot
		SpinSpeed = 0.7, -- radians a second while it turns by itself
		SignatureHoldSeconds = 2.5, -- it faces the player this long while its signature move plays
		DragRadiansPerPx = 0.012,
		Cheer = { Hops = 2, HopSeconds = 0.42, HopShare = 0.16 }, -- a species with no signature move hops instead: HopShare of its own height
	},
	-- The gallery: the player's favourites as a page of tiles. PerPage is the display's slot count (4 to 6 in the approved scope).
	Gallery = {
		PerPage = 6,
		Tile19C = { PictureH = 0.56, NameY = 0.74, NameH = 0.2, PipsY = 0.92, PipsH = 0.1 }, -- Round 19C: a tile's rows, of the tile (the name box is 14 px tall at 568x320)
		Aspect19C = 1.55, -- Round 19C: the panel keeps this width over height so the header band fits it
		Columns = 3,
		Panel = { W = 0.86, H = 0.8 },
		Grid = { X = 0.05, Y = 0.2, W = 0.9, H = 0.62 }, -- inside the panel's border (Studio, iPhone SE, 2026-12-14: at 0.03 the tiles stood on it)
		Pager = { Y = 0.86, H = 0.11, W = 0.2 },
		Close = { X = 0.89, Y = 0.03, W = 0.08, H = 0.12 },
		Title = { X = 0.06, Y = 0.04, W = 0.77, H = 0.12 }, -- X clears the panel's border on a phone (it began on it at 0.03)
		Gap = 0.02,
	},
}
