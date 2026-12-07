--!strict
-- Shared.GalleryMath: the pure rules of the collection gallery and the detail view's stepping (behind data/Flags.CollectionGallery and
-- Flags.AlienDetail). The gallery is a view of the saved favourites (profile.favorites) and the codex; it stores and grants nothing.
-- A species is eligible only when the player owns it (codex count above 0) and it is a real species; an unowned favourite, a stale id
-- or a Secret not yet caught never appears, so nothing here can name what the Index hides.
local GalleryMath = {}

-- The favourites the player owns, in registry order (`order` is every species id in registry order), each once.
function GalleryMath.Eligible(order: { string }, owned: { [string]: number }, favorites: { [string]: boolean }): { string }
	local out: { string } = {}
	local seen: { [string]: boolean } = {}
	for _, id in ipairs(order) do
		if seen[id] then
			continue
		end
		seen[id] = true
		local count = owned[id]
		if favorites[id] == true and count ~= nil and count > 0 then
			table.insert(out, id)
		end
	end
	return out
end

-- Whether the detail view may open `id`: owned at least once and known to the registry.
function GalleryMath.CanInspect(owned: { [string]: number }, known: { [string]: boolean }, id: string): boolean
	local count = owned[id]
	return known[id] == true and count ~= nil and count > 0
end

function GalleryMath.PageCount(total: number, perPage: number): number
	if total <= 0 or perPage <= 0 then
		return 1
	end
	return math.ceil(total / perPage)
end

-- One page of `list`: the slice, the page clamped into range and the page count.
function GalleryMath.Page(list: { string }, page: number, perPage: number): ({ string }, number, number)
	local pages = GalleryMath.PageCount(#list, perPage)
	local clamped = math.clamp(math.floor(page), 1, pages)
	local slice: { string } = {}
	for index = (clamped - 1) * perPage + 1, math.min(#list, clamped * perPage) do
		table.insert(slice, list[index])
	end
	return slice, clamped, pages
end

-- The id `delta` places from `id` in `list`, wrapping; nil for an empty list. An id not in the list steps from before the first.
function GalleryMath.Step(list: { string }, id: string, delta: number): string?
	local count = #list
	if count == 0 then
		return nil
	end
	local at = 0
	for index, value in ipairs(list) do
		if value == id then
			at = index
			break
		end
	end
	return list[(at - 1 + delta) % count + 1]
end

return GalleryMath
