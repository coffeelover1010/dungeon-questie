## 0.2.9 - 28 November 2026

- Added nearest quest pickups and ready hand-ins, including prerequisite steps and persistent picked-up status.
- Added optional per-character dungeon quest auto-accept and party auto-share, with Shift pauses.
- Improved compact destination maps, zoom, player and pickup markers, and travel hints.
- Corrected dungeon readiness for inside objectives, hand-ins and item-start pickups, with further Uldaman and Alcaz quest guidance.
- Updated player discovery and recruitment, including short private role offers and discovery independent of quest readiness.
- Added optional debug logging integration and refined journal controls.

Requires QuestieDB. Forever Button Controls, Shortest Path and TomTom remain optional. Offline checks do not verify live server behavior or rendering.

# 0.2.8 — 24 November 2026

- Improve pickup instructions with recorded zones, item starters and drop sources, clearer requirements, and dungeon-entrance approaches where exact inside locations are unavailable.
- Correct quest variant visibility and preparation routing, including approximate Krol'dok approach guidance.
- Improve compact quest pages, acceptance navigation, destination previews and window controls.
- Add ready-player discovery, recruitment settings, matching-player lists and optional automatic invitations. Discovery is enabled by default; automatic invitations are off by default.
- Use short dungeon names in recruitment and quest-share drafts, with public posts and quest shares requiring clicks.
- Keep experimental automatic Group Browser listing disabled following a live-client restricted-action error. Use the native Group Browser to list yourself.

Requires QuestieDB. Forever Button Controls, Shortest Path Forever and TomTom are optional. Offline checks cover logic and mocked UI; live rendering, discovery transport and recruitment behavior still need in-game verification.
# 0.2.7 � 19 November 2026

- Show the green dungeon-ready tick independently of pickup (!) and turn-in (?) icons, so ready quests can show both indicators.
- Give each indicator its own tooltip and reserve title space for both.
- Remove the map-pin toggle, /dungeons pins command, and automatic quest-pin overlay.
- Keep quest map previews and navigation to the selected destination; close the gap in the header controls.

Requires QuestieDB. Forever Button Controls is optional. Offline readiness, map, navigation, routing, window and walkthrough checks passed. Live-client appearance remains unverified.

## 0.2.6 — 17 November 2026

- Add compact quest pages with a flat back button and a collapsible detail panel.
- Show original quest-log text for accepted quests and database objective text for unaccepted quests.
- Add direct current-destination navigation and move quest actions beneath the map.
- Restyle navigation with parchment cards, icons, shorter labels and flat controls.
- Add optional Shortest Path Forever routing with TomTom and map fallbacks.
- Replace the manual marker popup with automatic personal quest nameplate indicators.
- Keep the journal visible during combat, with protected updates deferred until combat ends.
- Add gold pickup icons and preparation-item tracking; correct A Dynamite Plan to 10 Rough Dynamite.

Requires QuestieDB. Forever Button Controls is optional. Nameplate indicators require visible nameplates and available client quest information. Full descriptions for unaccepted quests are not supplied by QuestieDB. Offline regression checks cover logic and mocked UI; live rendering and navigation retain client-dependent limits.

## 0.2.5 — 15 November 2026

- Add minimize and restore controls with a movable compact title bar.
- Add proportional window resizing with size and positions saved per character.
- Minimize the journal after clicking Target NPC, including when the NPC is out of targeting range.
- Extend `/dungeons resetpos` to reset window size and both window positions.

Offline window lifecycle, resize and secure-targeting regression checks cover these changes. Live-client behavior remains unverified.

## 0.2.4 — 15 November 2026

- Simplify quest cards around the current chain step, with clearer preparation and dungeon-ready states.
- Split Scarlet Monastery into Graveyard, Library, Armory and Cathedral with wing-specific quests and Group Finder searches.
- Add copyable quest-progress exports and clickable quest links in chat drafts.
- Improve current-destination map previews, source-link copying and missed breadcrumb guidance.
- Exclude the disputed Heart of the Void variants from the active catalogue and preserve explicit exclusions across rebuilds.

The supplied in-game screenshot shows the current journal layout. Offline checks cover progression, routing, provider integration and packaging; they do not establish every live quest offer or server drop.

## 0.2.3

- Resolve map destinations from the current quest phase: pickup, objective or hand-in. Missing preparation locations no longer fall back to dungeon entrances.
- Add Get the Scoop objective directions and approximate Plucky Johnson location; switch to Magus Tirth after completion.
- Re-resolve selected markers and clear stale waypoints when the current destination changes.
- Audit all 230 non-catalogue preparation nodes; see ROUTING-REVIEW-2026-11-13.md for remaining coverage gaps.

## 0.2.2

- Show dungeon preparation separately from finished dungeon objectives and quest turn-ins.
- Replace chain-length labels with the action needed before entering.
- Do not show outdoor prerequisite quests as dungeon-ready.
- Order all dungeon groups by recommended entry level.

# 0.2.1 — 13 November 2026

- Added 54 quest records, including two Drowned City reward handoffs, using current
  individual Icy Veins Forever records and the Wowhead Forever dungeon guide.
- Populated Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold and Shaper's Terrace;
  expanded Drowned City, reviewed all other new dungeon categories, corrected
  Ruins of Lordaeron prerequisites, and recorded Unending Torment continuations.
- Preserved independent minimum-level and faction/class facts when provider values
  are defaults. Missing eligibility and temporary gates no longer hide quests.
- Incomplete quest data is explicitly labelled and never establishes readiness.
- See RESEARCH-2026-11-13.md for quest IDs, source conflicts, remaining gaps and tests.

# Dungeon Questie 0.2.0 - 2026-11-12

- Require the separate Forever QuestieDB addon for quest details, requirements and map locations; Questie remains optional.
- Show compact quest cards, expandable chains and current-step dungeon readiness.
- Improve City of Dalaran quest details and pickup guidance.
- Use recorded character requirements and quest progress for pickup guidance across the catalogue and prerequisite chains, without requiring a live NPC offer.
- Remove blanket not-yet-confirmed messages; retain specific missing-data, conflicting-chain and observed-unavailable states.

# Dungeon Questie 0.1.9 - 2026-11-11

- Group prerequisite chains into expandable quest rows and prioritize current steps.
- Improve dungeon readiness counts and icons, including inside pickups and hand-ins while excluding outside deliveries.
- Correct reviewed prerequisite links, pickup locations and recipient details.
- Add optional QuestieDB location support and map destinations for every quest state.
- Preserve useful directions and requirement context when availability is uncertain.
- Simplify source-warning presentation and clarify quest status.

Offline Lua, quest progression, readiness, location, group controls and data reproducibility checks passed. Live rendering and server quest availability remain subject to in-game verification.
# Dungeon Questie 0.1.8

- Show ready counts and green ticks for confirmed quest offers and ready-to-turn-in steps, including prerequisites.
- Distinguish active quests, unknown availability, unavailable offers and skipped optional breadcrumbs.
- Add a manual target button for the current step's recorded quest giver or turn-in NPC, with combat guards.
- Prevent pickup navigation from pointing at a quest that is no longer the current pickup step.
- Simplify the window header, use Blizzard's dungeon minimap icon, and fix dungeon artwork layering.
- Refresh the README with a current in-game screenshot.

Stable release for WoW Forever. Offline Lua, tracking, walkthrough, data reproducibility, group controls and packaging checks passed. The supplied screenshot confirms the updated header and dungeon artwork in game; quest offers, targeting and combat behavior are covered by mocks and still need live verification.

# Dungeon Questie 0.1.7

- Improve walkthrough progression through prerequisite quests and completed steps.
- Correct both Glowing Shard entries with Mutanus, the Fanglord/Disciple event and item-start directions.
- Show recorded pickup directions in dungeon quest rows.

Stable release for WoW Forever. Offline tracking, walkthrough, catalogue and packaging checks passed. Community and Classic-reference data retain their source labels; live quest offers and rendering are not established by these checks.

## 0.1.6 — 7 November 2026

Reviewed against QuestieDB 1.0.11 and fresh quest-cache pages. Resolved 52 faction eligibility gaps, added three Drowned City quests, named Magus Olvek, refreshed pickup coordinates, and replaced blanket confidence labels with source details. Catalogue: 266 quests in 25 populated groups. See RESEARCH-2026-11-07.md for scope and remaining gaps.

# Dungeon Questie 0.1.5 - beta

- Replaced repeated uncertainty wording with a small warning icon beside quest titles. Hover for a short explanation.
- Kept pickup directions visible for incomplete routes.
- Updated Highland Hides to follow Young Crocolisk Skins, with its pickup and objectives.

256 goals and 456 walkthrough records. The icon changes presentation; quest eligibility and readiness rules still apply.

# Dungeon Questie 0.1.4 - beta

- Added the Horde Dalaran sewer-key preparation route and corrected Heart of Disruption's pickup and turn-in.
- Identified Elemental Aid as Shaman-only and added the Alliance Call of Air lead-in.
- Improved Dalaran and Wetlands pickup directions.
- Removed a mandatory Seeking Caitlin detour and flagged conflicting Highland Hides requirements.

256 quest goals and 455 walkthrough records. These are sourced data corrections; disputed requirements remain labelled and still need in-game checks.

# Dungeon Questie 0.1.3 - beta

- Added eight City of Dalaran quests following its beta opening.
- Added Heart of the Void, Elemental Aid, Return of the Ring and Past Due records.
- Refreshed beta quest objectives, rewards and pickup locations.
- Fixed quest-starting items appearing as rewards.
- Includes the existing Scarlet Monastery group search and tank/healer recruitment filters.

256 quest records. Unverified eligibility and chains stay labelled; Drowned City records remain deferred. Elemental Aid eligibility is not yet verified and stays hidden unless your quest history establishes it.

# Dungeon Questie 0.1.2 — beta

- Added clearer Ready for dungeon and Completed statuses, with separate totals.
- Updated Wetlands quest directions and the Greenwarden prerequisite chain.
- Added Rethiel's map pin and refreshed quest data from current sources.
- Fixed accepted quests being missed under collapsed quest-log headings.
- Fixed text overflowing quest rows.
- Reduced work when clicking quests to avoid selection lag.

241 quest goals, including 14 Wetlands records. Classic reference and community-reported data remain labelled. Further in-game checks are welcome during the Forever beta.
