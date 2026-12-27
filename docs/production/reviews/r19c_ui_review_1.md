# R19C UI art review 1

Scope: 12 in-game screenshots in `r19c_media/ui` and `r19c_media/play`. Read-only review. No scores.

## Gifts and spin wheel (ui/wheel_pass2.jpg)

- **Wheel title and pointer.** The amber pointer diamond sits on top of the "Spin Wheel" heading and covers the "W". Move the pointer down so it touches the wheel rim, or move the heading up by one line height.
- **Wheel segments are uneven.** The tiles are different sizes and overlap each other: "Scan" (mint tile) covers the edge of "200", and "Shift" and "2000" collide. Only "Scan" is mint, which reads as "selected" and not as "rare". Give every segment the same tile size and spacing, and colour them by rarity using the standard rarity colours. A child cannot tell what the wheel contains, because the labels are bare words ("Pal", "Shift", "Fast", "Luck", "Lure"). Add an icon above each label.
- **Segment text is too small.** The percentages (28%, 2%) are about 16 px high and in a thin weight. Raise them, or move them out of the wheel into the odds panel. The "See every prize's odds" button already carries that job.
- **Spin! button is tiny.** It is the primary action, but the green button in the hub is about a quarter the size of the "Group and friends" bar. Enlarge the hub button so it fills the inner circle, with the full mint treatment.
- **Free: 1 / Banked: 0 labels float.** They sit on the cream with no chip behind them and the spacing is unbalanced. Put them in two small pills, or on one line under the wheel.
- **Bottom buttons compete.** "See every prize's odds" is a white pill and "Group and friends" is a big amber bar. The amber one is louder than "Spin!", and it is secondary. Make it a normal-weight button, or move it out of the panel. The bottom of the amber bar is cut off by the panel edge, so its lower rim is missing. Add bottom padding.
- **Day tiles.** The padlock icons are crude, pixel-style and tiny, and they overlap the gift icons. Day 1 shows a plain orange square for the Scrap gift, which looks like a placeholder, not a reward. Day 7 "Egg" has a magenta border that no other tile has, and the egg icon is a thin white outline that is hard to see on the beige tile. Day 2 and Day 3 both use the same lightning icon, so "Boost" and "Speed" are not visually distinct. Fix: a proper Scrap-coin icon, one tile style, one lock overlay in a corner at a larger size, and distinct icons per gift.
- **Day labels.** "Boost", "Speed", "Scrap", "Spins", "Lure" are large and heavy, but the "Day N" pills above them are a different, smaller style and are cramped. Pick one label size.
- **Empty and awkward area.** "A gift each day you play. No streak to lose." sits beside Day 7 in a floating position with no alignment to the grid. Put it under the heading or centre it in the Day 7 row.
- **Left column headings.** "Welcome Week", "Days played: 1", "Tomorrow: Two Boosts" are three centred lines with unclear hierarchy. Make "Welcome Week" the heading and put the other two on a single status line.
- **Header chips.** "Day 1" (dark) and "Spins 1" (purple) are two chips with no icon. They duplicate the "Days played" and "Free" figures below. Remove one set.

## Ship panel (ui/ship_unpaid.jpg, ship_paid.jpg, ship_assembling.jpg, ship_completed.jpg)

- **Intro line is flush with the panel edge.** "Pay Scrap, add the parts you found..." starts at the very left edge with no margin, and in the unpaid shot it nearly touches the right edge. Add a 3 to 4 percent inset to match the module rows.
- **Active module card is cramped.** The "Hull Frame" row crams the title, the Pay button, the count, the Add button, the progress bar and the hint into 3 lines of about 20 px type. The hint ("Pay, then add your 3") sits at the right of the bar and is cut at the card's bottom edge in the unpaid state. Give the card 20 percent more height and put the hint on its own line.
- **Progress bar text.** "0%" is in white on a very dark bar with no fill, so it looks like an empty slot with a stray label. Show "0 / 3" or hide the label until progress begins. In the assembling shot "17%" sits across the fill boundary, where the text crosses amber and plum and is hard to read. Put the label outside the bar, or centre it on a light track.
- **Button state colours are inconsistent.** In the unpaid shot "Pay 60 Scrap" is mint and "Add Wreck Plate" is white. After paying, "Paid" turns cyan, which is not in the palette, and "Add Wreck Plate" turns mint. In the assembling shot "Add Glowroot" is beige/disabled-looking with dark text, but the plain white of the unpaid shot is a third look for the same state. Use one rule: the next available action is mint, finished is a muted mint check, unavailable is greyed with a lock. Change "Paid" cyan to the muted mint.
- **"Paid" is a button that does nothing.** It has the same chunky outline as a pressable button. Make it a flat badge with a check mark, not a button.
- **Locked rows are dull and wasteful.** Four locked rows repeat "Locked" and use grey-beige gradients that look disabled and unfinished, and the padlock is the same crude icon. The empty band beneath them (about 120 px) is wasted. Either grow the rows or give the panel a smaller height. Show cost or part names on locked rows ("Life Pod, 5,000 Scrap") so they inform instead of just saying "Locked". "Finish the module above first" is long and repeated; keep it on the next row only.
- **Completed row.** "Hull Frame / 100% / Installed" uses a green outline but a yellow progress bar at 100%. Completed should be mint, not amber. The "100%" overlaps the bar ends. Replace the bar with a check mark and "Installed".
- **Header chips.** "Modules 0 / 5" is dark plum and "Crew x1.0" is purple with no icons, nearly the same weight. They are readable but flat. Add small icons. "Crew speed x1.0" is repeated in every active card, which is noise. Show it once in the header.
- **Panel bottom.** The "Frostbyte" banner has a tiny 40 px thumbnail, a blue outline that does not appear anywhere else in the UI, and a yellow "Next" pill that looks like an unrelated button. The cyan outline and the cyan "Paid" use a colour outside the palette. Put the destination thumbnail at 2x, use the plum outline, and make "Next" read as a status (locked until all five are done). "Star Chart" is a white button of the same weight as the amber/yellow "Next"; it is unclear which is the call to action.
- **Header spacing.** The close button's cream circle sits off the panel's top-right corner and clips against the frame at the bottom. The header band is a gradient that does not match the flat cream body.

## Codex (ui/codex_caught.jpg, ui/codex_uncaught.jpg)

- **Silhouettes are crude.** Uncaught entries are flat dark-purple blobs with a faint "?" mark. Several (Clod, Pip, Gus, Bix) look the same, so the "?" does nothing and a child cannot recognise the silhouette. Use a clean one-colour silhouette per species at higher contrast against the tile, or a bigger "?" badge, and keep one style. In the caught shot Gloop, Sticks, Lumi show only a "?" with no silhouette, while others have silhouettes. In the uncaught shot all have silhouettes, so the grid changes between screenshots. Pick one rule.
- **Tile content is crowded.** Under each name there are seven tiny dots (about 8 px), which are unreadable and unexplained. Replace them with a single "n / 7" or reduce to three star-like marks of a readable size. On the Moop tile there are three circles (amber, white, white) overlapping the creature's body, and an "x2" pill that overlaps the top right. These two overlays plus the dot row make three separate indicator systems on one tile.
- **Detail strip.** In the uncaught state, "Pip" with the "Common" pill spans a very wide white bar and the pill is stretched to about 390 px width. Use a fixed-width pill. The description in the caught strip ("A fuzzy moss ball that hums when it is happy.") is about 16 px type and wraps onto two lines clipped by the strip bottom. Raise the strip height or reduce the text. The strip thumbnail has a faint dotted line under it that is unexplained.
- **Buttons in the caught strip.** "Favourite" (white) and "See in Aliens" (green) are fine in colour, but "See in Aliens" is oversized next to the name, and "Favourite" has no icon. Use a heart icon.
- **Filter row.** "All / Verdant / Any rarity / By order / Gallery" are five identical white pills, so "Gallery" (a destination) and "By order" (a sort) look the same as filters. "All" has no selected state. Give the active filter a mint fill and put a small caret on dropdown ones.
- **Header chips.** "Species caught 1 / 34" is long and dark, "Verdant 1 / 18" amber. Fine, but the amber one reads as a warning. Use plum or mint.
- **Bottom edge.** The last row is cut off with the tile tops peeking above the panel border and no scroll fade. The scrollbar is a thin line that a child will not see. Add a bottom fade and a thicker scrollbar.
- **Selection ring.** The amber ring on Moop in one shot and on Pip in the other is the only selection signal; it is fine, but it is a different amber than the "Verdant" chip.

## Menu and reward toast (ui/menu_and_toast_fault.jpg)

- **Toast overlaps the menu.** The "+10 alien storage" toast sits at the same height as the menu drop and its right end is cut by the menu panel, which draws over it. This is the fault in the filename and it is a real fault. Move toasts to a lane that no panel can use (top centre under the quest card, or above the Build button), and give toasts a higher z-order than the menu, or hide the toast while the menu is open.
- **Toast icon is a placeholder.** It is a flat yellow circle with a plum outline and no symbol. Use the real Scrap-coin or storage icon. The toast text is about 26 px and fine, but the strip is 800 px wide for six words; shrink it to the content width.
- **Menu panel.** It touches the quest card at its top edge with no gap, and the right edge of the quest card and menu panel are not aligned (menu is 20 px inside). There is a vertical scrollbar fragment on the far right. The panel is an off-white box with a thick plum border, but the rows inside are white pills with the same border, so there are two frames nested. Drop the outer frame.
- **Row inconsistency.** "Ride" has a big "R" key icon and larger text than every other row. "Invite friends" wraps to two lines while the others are one line. Icons are different sizes and styles (some pixel art, some glossy). "Playtime" has a red "1" badge that overlaps the border. Normalise: same icon size, same label size, abbreviate "Invite friends" to "Friends", and put "Ride" in the row style or move it out of the menu to a dedicated button.
- **Icons look crude.** The Starter, Gifts, Quests and Mail icons are pixel art at 20 px with heavy outlines, so the detail is lost. Redraw at a larger size with one outline weight.
- **Text size.** Labels are about 20 px against a 1920 px wide screenshot. On a phone this will be below the readable size. Raise to at least 26 px equivalent.
- **Build button and Menu button.** The "Build" button has a different type colour and sits half behind the toast and menu; the menu drop does not dim or block it. Dim the world, not the HUD, while the menu is open.
- **Currency chip.** "449" and "+60/min": the "+60/min" is green text with a dark outline directly on the world, with no chip, and is hard to read over foliage (also in the other play shots). Put it in the Scrap pill.

## Moop prompt (play/moop_prompt.jpg)

- **Quest card text is too small and too crowded.** "Repair your ship" has three text lines in three sizes and colours, plus a 0/5 chip with a small ship icon. The purple line ("Every Catch earns Scrap for repairs.") is purple on cream, with lower contrast than the plum lines above it. Merge into two lines. The card covers about 35 percent of the top width and sits over the ship, hiding the main landmark.
- **World label.** "Moop / Common" is white outlined text with a very heavy dark outline on the busy ground; "Common" is thin and faint. Put the name and rarity on a small cream pill with a plum outline, consistent with the rest of the UI.
- **Catch Moop button.** The mint button is good, but the text "Catch Moop" is plum on mint with moderate contrast, and the "E" key chip is a different, grey style. On touch devices an "E" chip means nothing. Replace with a tap icon on mobile.
- **Scrap pill.** The "0" in an oversized pill leaves two thirds of it empty. Shrink the pill to its content.
- **Menu button.** The stacked-lines icon is purple-on-white and fine, but it sits at the very corner with no safe margin and is lower than the Build button baseline. Align the bottoms of Menu and the main action button.

## Catch bar (play/catch_bar.jpg)

- **Instruction text.** "Space: stop in green. Gold is perfect!" is small (about 22 px) and mentions "Space", which a phone player does not have. Show "Tap" on touch. The best-case sentence is too long to read while the marker is moving. Use an icon and 3 words.
- **Bar.** Purple, mint and amber are readable, and the amber diamond is clear. But the purple end zones look like the same hue as the "Common" pill, so colour has two meanings. The marker (plum stem with a flat cap) is thin, about 10 px; thicken it so it can be seen on the bar.
- **Three green dots.** Top right, they have no label. A child cannot tell they are attempts or lives. Add an icon or "3 tries" caption. They are also solid mint with no outline, which does not match the outlined style.
- **Leave button.** White, with a "Q" key chip. It sits flush against the panel bottom, nearly touching it. Add a gap. Leave is an escape and is the same visual weight as the primary action; make it smaller or a text button.
- **Panel.** It covers the bottom third of the screen including the alien it is about; the alien sits at the panel's upper-left edge and is partly hidden. Move the capture panel lower and thinner, or move the camera.
- **Missing prompt.** The panel has no alien portrait. A small portrait next to the name would help.

## After first catch (play/after_first_catch.jpg)

- **Reward feedback is weak.** The Scrap pill reads "78" with no animation cue in the still, and "Moop earned 1 Scrap" while the counter reads 78 is confusing: how is 1 Scrap worth that jump? Make the number in the toast match the counter change, or explain the offline bonus.
- **Magenta guide dots.** The path to the ship is drawn as large flat magenta ellipses that are bright, unoutlined, and do not match the palette (mint/amber/plum). They also vary in size without clear perspective. Use soft mint or amber chevrons with a plum outline, or a smaller dotted line.
- **Quest card.** It shrinks and moves left versus the previous shot (its width changes with text length), so it jumps between screens. Fix its width and anchor.
- **"+60/min" text** again floats on the world without a chip.
- **Text hierarchy.** Three lines in the card, with the third in purple on cream, are of similar weight. The second line should be the main one. Make line three smaller or remove it. The card is the same size as in other shots, but it still holds a 0/5 counter that did not change after a catch, which is correct, but then the card gives no sign of the progress.

## Wreck build prompt (play/wreck_build_prompt.jpg)

- **Quest card.** "Wreck Plates 3/3. Hull Frame costs 60 Scrap." is in purple at about 22 px and is the most important line but the lowest contrast. Make it plum and bold, or move the cost into the Build button ("Build, 60 Scrap"). The progress chip still says "0/5" with nothing to indicate that the next step is only a button press away.
- **Build button.** The label is just "Build"; it does not show cost or what is built. Use "Build Hull Frame, 60".
- **Scrap pill.** "425" with an empty right side again. "+60/min" is unreadable over the green ground.
- **Card covers the sky only**, and does not block the ship. That is acceptable. But the card changes width in each screenshot. Fix it.
- **Alien/character** is not the issue, but the player avatar is cropped at the bottom of the ship ramp, and the Build button obscures the entry ramp. Raise the button or shift the camera.

## Accept or not

- **Accept as they are:** play/catch_bar.jpg is the closest, and only needs the small items above; but I would not sign it off as it stands because of the "Space" wording and the unlabelled dots. Strictly, I would accept none of the 12 screens without change. The nearest to acceptable are play/wreck_build_prompt.jpg and play/moop_prompt.jpg, both with low-effort fixes (quest card contrast, button text, +60/min chip).
- **Do not accept:** Gifts and spin wheel (overlapping segments, pointer over title, crude icons); menu_and_toast_fault (toast overlap and placeholder icon); Codex (silhouette and indicator clutter, inconsistent uncaught states); all four Ship panel states (button colour logic, cyan, cramped active card, wasted space); after_first_catch (magenta dots, toast arithmetic).

## Ranked top 12 corrections

1. Menu and toast: put toasts in their own lane above all panels, or suppress them while the menu is open.
2. Spin wheel: equal-size, non-overlapping, rarity-coloured segments with icons; enlarge the percent text or move it out.
3. Spin wheel: move the pointer off the "Spin Wheel" title and enlarge the "Spin!" hub button; demote the amber "Group and friends" bar.
4. Ship panel: one button-state colour rule (mint next, muted mint done, grey locked); remove the off-palette cyan "Paid" and cyan Frostbyte outline; make "Paid" a flat badge.
5. Ship panel: give the active card more height, put the hint on its own line, fix the progress label so it does not straddle the fill, and inset the intro text.
6. Replace placeholder icons: yellow toast circle, orange-square Scrap gift, crude padlocks, pixel menu icons.
7. Codex: one consistent silhouette style for uncaught species; replace seven micro-dots with a readable count; resolve the stacked x2 / circles / dots overlays.
8. Raise minimum text size across menu rows, quest card, Codex strip and wheel percentages for phone use; use "Tap" not "Space/E/Q" on touch.
9. Quest card: two lines, plum on cream for all text, fixed width and anchor; put the key line (cost) in the Build button.
10. Put "+60/min" and the world name/rarity labels on cream pills; shrink the oversized Scrap pill.
11. Replace the magenta guide dots with palette-matched outlined chevrons.
12. Menu panel: remove the double frame, normalise icon and label sizes (Ride, Invite friends), fix the badge overlap and the gap against the quest card.
