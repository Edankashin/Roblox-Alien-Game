# Round 19C UI inventory

Gate: `Flags.Round19C` via `Builder.console19C()` (needs 19B). False = 19B exactly. "Before" is read from source (greps), not seen on screen.
**Nothing here has been opened in Studio.** Menu rows: HowTo, Shop, StarterPack, Quests, Gifts, Mail, Aliens, Codex, Ship, Ride, Wardrobe, Friends, Ranks, Playtime, Settings (`data/FieldHud RowOrder`). Dev chat commands: `src/server/Services/Dev.luau` (`/scrap /mats /step /complete /celebrate /dupes /token /spawn /days /spins /mail /visit /afk /playtime /lb /dq /world /outpost /buy /pass /habitat`).

## Source-level changes (every screen)
- `Builder.frame` (19C): legacy cream, white, navy, Trough, blue grounds become console cream/plum (`skinSurface`). `Builder.label`: navy text becomes plum (`skinInk`).
- `ConsoleSweep.guardClip` (19C): text under 14 px raised to 14, scaled text gets a 14 px minimum, one-line unscaled labels end in an ellipsis.
- New Builder pieces: `console19C`, `wheelDisc`, `wheelPlaque`, `wheelSpoke`, `wheelPointer`. New shared: `WheelMath`, `ShipPartView`. `Panels.Focus.Prefer` gains "Spin".

## Panels
| screen | file | open path | nested states | before | after | open in Studio |
|---|---|---|---|---|---|---|
| Ship | UI/ShipScreen | Menu Ship | locked, unpaid, waiting for parts, ready, assembling, queued, cancel armed, cancelled note, installed, complete strip, home | header, consoleInk | + ShipPartView statuses, cancelled note | `/scrap`, `/mats`, `/step`, `/complete` |
| Aliens (+Fuse, storage) | UI/AliensScreen | Menu Aliens | empty, grid, featured card, station strip, Fuse, Optimize | header, consoleOn | + source mapping | `/dupes N`, `/spawn` |
| Codex | UI/CodexScreen | Menu Codex | grid by tier, selected card, rarity filter, silhouettes, stamp pill, Gallery | header, consoleInk, consolePlain | same + mapping | Menu Codex, tap a tile |
| Alien detail | UI/AlienDetail | featured card (flag AlienDetail) | Signature, Prev, Next | none | source mapping only | Codex featured card |
| Gallery | UI/GalleryScreen | Codex Gallery (flag) | empty, page | none | mapping only | Codex, favourite a species |
| Release | UI/ReleasePanel | hold an Aliens tile | alien, bulk menu, confirm | none | mapping only | hold a tile |
| Shop | UI/ShopScreen | Menu Shop | five shelves, starter pack, odds | header | mapping only (ground/backdrop) | `/buy`, `/pass` |
| Mail | UI/MailScreen | Menu Mail | empty, letters, Visitor Book | header, consoleOn | same | `/mail` |
| Ranks | UI/LeaderboardScreen | Menu Ranks | list, own row | header, consoleInk | same | `/lb` |
| Star Chart / WorldCard | UI/StarChartScreen | Ship panel | cards: HERE, TRAVEL, locked, outpost | header | mapping only | `/world`, `/outpost` |
| Wardrobe | UI/WardrobeScreen | Menu Wardrobe | slot strips, Buy/Equip | header, consoleOn | same | `/complete` |
| Playtime | UI/PlaytimeScreen | Menu Playtime | locked, Claim, Claimed | header | mapping only | `/playtime N` |
| Visit | UI/VisitScreen | Star Chart Home | list, empty | header, consoleOn | same | `/visit` |
| Quests | UI/QuestsScreen | Menu Quests | tabs, lead row | consoleOn | same | `/dq` |
| Gifts | UI/GiftsScreen | Menu Gifts | Welcome Week, wheel, odds table, social card | header, consoleInk, navy octagon | circular wheel | `/days N`, `/spins N` |
| Settings | UI/SettingsScreen | Menu Settings | sections, promo | header, consoleOn | same | Menu |
| Build | UI/BuildScreen | Home | cards | none | mapping only | `/habitat` |
| Peddler | UI/PeddlerScreen | Peddler visit | offers, Sold | header, consoleOn | same | Studio visit |

## Overlays, cards, toasts
Discovery card (UI/DiscoveryCard, already cream/plum, first catch, `/spawn`), Reveal (UI/Reveal, egg or catch, `/token`; pixel style, mapping only), Featured card (inside Aliens/Codex), Afk (UI/AfkScreen, `/afk`), NotifyCard (needs CanPromptOptIn, cannot show in Studio), Toast/Banner (consoleOn), ScrapGap (unaffordable Pay), FieldNotice, ShipCelebration (`/celebrate`). Starter pack, Ride, Friends are Hud.luau rows (untouched, at local ceiling).

## Spin wheel
Cream round disc (`wheelDisc`: full-round corner, plum round rim) turns; 9 plum spokes (`WheelMath.Spoke`); a rounded plaque per prize (word and odds %, plum, no outline, tints CreamLight/Cream/MintLight, never equal across the seam), counter-rotated upright; round hub with the mint Spin button; fixed amber diamond pointer at the top. Server `Spin` still decides; the disc turns to the returned index (`WheelMath.FinalRotation`). Reduced Motion: no turn, the winner fades in. Odds table unchanged and sums to 100. These are plaques and spokes, not true pie wedges (no image assets).

## Ship states: server vs absent
Produced: locked, unpaid, waiting for parts (derived), ready, assembling, queued, installed. `ShipPartView.Of` plus one spec case each. Cancelled is NOT a stored state: the server refunds at once and returns no amount; the client holds a 6 s note computed from `ModuleQueue.RefundPreview` before the call. Completed ship is the strip's Launch line and the celebration. Reach: unpaid = fresh world; ready = Pay then `/mats` Add; assembling = both gates paid; queued = pay the next part while one assembles; cancelled = Cancel twice on a queued part; complete = `/complete`.

## Not done
- Rarity shape/pip count not drawn anywhere (word only).
- "Mapping only" screens had no layout review; raw Instance.new frames outside Builder are covered by the sweep only.
- Small-screen specs extended only for the wheel (overlap, 14 px line at 568x320 and 667x375).

## 19C pass 2 (layout work, still not seen on screen; every change behind `Builder.console19C()`)
New pieces in `UI/Builder`: `rarityPips` (word + plum pips, 1 Common to 7 Secret, faint ghosts for the rungs not reached; numbers in `data/ConsoleSkin.Pips`), `consoleCard` (cream card, plum edge, rounded), `emptyState` (picture + keyed title + keyed hint on a console card), `plain19C` (plum outline-free type, 19C only). Spec: `tests/RarityPips.spec.luau` (counts per tier, pip at least 4 px in each place at 568x320).

| screen | "19C pass 2" - exactly what changed | one element to check |
|---|---|---|
| Aliens | empty state card over the grid ("Catch an alien to start your crew" + what to do); tile of a RESTING alien gets rarity pips (word too when the tile is wide enough); crew card (Auto-assign / Fuse) is a rounded console card with plum ink on every row (no mint/orange text on cream); perks line plum instead of grey | `PlayerGui.AliensScreen.Panel.EmptyState`; `...Panel.Grid.<uid>.RarityPips`; `...Panel.CrewCard` |
| Featured card (Aliens + Codex) | tier tag is cream with plum word, no outline; pips on the plinth | `...Featured.<view>.RarityPips` (child of the plinth `view`) |
| Codex | tile name row shortened, tier pips at the tile foot (hidden for an uncaught Secret); silhouettes and stamp pill unchanged | `PlayerGui.CodexScreen.Panel.Grid.Cell1.Card.RarityPips` |
| Discovery card | rarity pill is cream with plum edge, word + pips, no white outlined type; name row larger; one flavour line (species line, else the tier line); primary reads "Nice!" when no worker cue | `PlayerGui.DiscoveryCard...Plate.RarityPill.Rarity`, `...Plate.Flavour` |
| Reveal | name and tier word plum without outline; pixel rarity icon replaced by pips under the tier word | `PlayerGui.Reveal.Card.TierPips` |
| Alien detail | cream tag + plum word, pips on the plinth, Signature is the mint primary, Close is the cream secondary | `PlayerGui.AlienDetail.Panel.Plinth.RarityPips` |
| Gallery | empty state card with its own keyed title and hint; tile pips; Close cream | `PlayerGui.GalleryScreen.Panel.Empty` |
| Release | consequence line always shown ("<Name> leaves your crew for good. You get +N Scrap."), pips beside the tier word, cream "Keep", red Release (not mint, not gold), bulk confirm "...leave your crew for good and cannot come back" | `PlayerGui.AliensScreen.ReleaseCard` (the card is a child of the Aliens ScreenGui) |
| Mail, Ranks | empty state card (picture, title, what to do) | `...MailScreen.Panel.Empty`, `...LeaderboardScreen.Panel.Empty` |
| Mail, Shop | grey text on cream (letter "From", shelf card "Below") now plum ink | `...MailScreen...From`, `...ShopScreen...Below` |

Not given layout work in pass 2: Shop (beyond the grey line), StarChart/WorldCard, Playtime, Build, Wardrobe, Visit, Afk, Peddler, StarterPack, Ride, Toast/Banner/ScrapGap (already wording "Need N more Scrap"), NotifyCard, FieldNotice, ShipCelebration. Aliens tile of a WORKING alien shows its station line, not pips (no room at the 14 px floor); the featured card carries its rarity.

## 19C pass 3
- Aliens tile of a WORKING alien: station line stays at the foot, pips ride on a small cream chip over the picture (`...Grid.<uid>.RarityPips`, no word).
- Gallery: header band (`Panels.Headers.Gallery`, panel aspect `Collection.Gallery.Aspect19C`), the old title and Close button are gone under 19C; tile rows in `Collection.Gallery.Tile19C` (name box 14 px at 568x320). Check: `PlayerGui.GalleryScreen.Panel.Header`.
- Shop: an unaffordable gear card says "Need N more Scrap" under its price pill; a lure's "Held" line is plum (was white on cream). Prices already read "N Scrap".
- Reveal: the chance line is a cream chip with plum type, the quick card's name, size chip and hint are plum (were white outlined on cream). Place It is mint, Keep going cream (unchanged). The NEW ribbon, the storage-full ribbon and the sky, rays and gold frame are still the pixel style.
- Scrap labelling audit: every Scrap amount in screens and toasts already carries the word except the Hud's per-minute rate ("+N/min"), the floating gain ("+N") and the Aliens station rate. Under 19C they read "+N Scrap/min" and "+N Scrap" (`HUD_SCRAP_PER_MIN_WORD`, `GAIN_FLY_WORD`; inside existing Hud functions, no new top-level local). Not changed: the objective plate's reward ("+N", TutorialHint, not mine).
- Toast and Banner: already cream plum no outline (19B). ScrapGap: its line reads "Need N more Scrap". Afk, NotifyCard, FieldNotice, ShipCelebration: already cream/plum by 19B/19C mapping; read, no layout change.
- Spec: `tests/UiSmallScreens19C.spec.luau` (Gallery tile rows, header title, discovery plate, release card at 568x320 and 667x375). `PanelHeaderMath.spec` counts 15 headers and fits Gallery.
- NOT done: layout work on StarChart/WorldCard, Playtime, Build, Wardrobe, Visit, Peddler, StarterPack, Ride; the NEW ribbon and sky of Reveal; no screen has been seen.

## 19C pass 4 (from the fresh-save play)
- Ship panel top line: read live under 19C ("Next fitting: Thrusters. Needs 2,000 Scrap and 4 Glowroot." plus the destination), so it never names an installed module (the stored subtitle only refreshed on the profile topic). Check `PlayerGui.ShipScreen.Panel...Help` text. TutorialHint.ShipPanelLines (not mine) still holds the stale rule.
- Toast: no more flat coloured square; a toast without a pack icon takes the UI/Art picture of the first matching word (`ConsoleSkin.ToastArt.ByWord`: storage/alien -> Alien, Scrap, crew, ship, repair, launch) or no icon. The stack starts under an open `MenuDrop` when it stands in the toasts' column. Not seen: whether the drop's real position needed more than that.
- Menu: "Ride" label was re-fitted larger when `Hud.SetSideButtonLabel` changed its text; under 19C every shown row is brought back to the smallest fitted size 0.15 s later (inside the existing function).
- Gifts: day tiles use `Builder.consolePadlock` (plum) and Art pictures for Scrap, eggs (Alien) and spins (Fuse) (`ConsoleSkin.RewardArt`); other reward icons (lures, power-ups) still pixel, no Art picture exists.
- Reveal: no pixel sky and no pixel gold frame under 19C; NEW and storage-full ribbons are the gold stamp colour with plum type.
- Still NOT done: StarChart/WorldCard, Playtime, Wardrobe, StarterPack, Peddler, Visit, Ride button art, Build get no pass 4 changes.
