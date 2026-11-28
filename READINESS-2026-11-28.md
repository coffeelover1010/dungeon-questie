# Inside-dungeon chain readiness review — 28 November 2026

Reviewed the catalogue prerequisite links and existing inside-hand-in metadata. Added explicit inside-step classifications for 1198 (In Search of Thaelrid), 2398 (The Lost Dwarves), 3523 (Scourge of the Downs), 7044 (Legends of Maraudon), 4282 (A Shred of Hope), and 5122 (The Medallion of Faith). The first two preserve earlier fixes; the latter four repair missing inside hand-ins and active prerequisite readiness. Classification applies to accepted steps and their parent chains, not uncollected remote prerequisites. Required supplies still block readiness.

Sources:
- https://www.wowhead.com/classic/quest=4282/a-shred-of-hope — objective and hand-in in Blackrock Depths.
- https://utils.im/en/wowforever/quests/7044 — Maraudon components and Celebras hand-in.
- https://www.warcrafttavern.com/wow-classic/guides/razorfen-downs — Belnistrasz inside Razorfen Downs.
- https://www.warcrafttavern.com/wow-classic/guides/stratholme-living/ — Medallion hand-in to Aurius inside Stratholme.

A Shred of Hope is walkthrough-only in DQ, so it cannot rely on the old main-catalogue membership check. The explicit classification also records the owning dungeon to prevent readiness transferring between unrelated dungeons. Unknown Forever quest destinations remain unchanged. Offline checks do not establish live server availability.

## Second audit

Additional accepted objectives/inside hand-ins: Searching for the Lost Satchel (5722), Marshal Windsor (4241), A Crumpled Up Note (4264), Commander Gor'shak (3981), the defend-Gor'shak version of What Is Going On? (3982), the Ironfel/monument version of Dark Iron Legacy (3802), The Scepter of Celebras (7046), and Aurius' Reckoning (5125).

Outside objectives at the BRD entrance: Overmaster Pyron (4262) and Disharmony of Flame (3906). Remote hand-ins still block subsequent steps. Dark Iron Legacy's ghost conversation (3801) is deliberately unchanged: it has a special ghost-state pickup requirement. Abandoned Hope (4242), Returning the Lost Satchel (5724), and What Is Going On? (4001) remain remote returns.

Sources:
- https://www.wowhead.com/classic/guide/classic-wow-ragefire-chasm-dungeon-quests
- https://www.wowhead.com/classic/quest=4241/marshal-windsor
- https://www.wowhead.com/forever/quest=4264/a-crumpled-up-note
- https://www.wowhead.com/classic/quest=3981/commander-gorshak
- https://database.stonetavern.app/quest/3982-what-is-going-on
- https://www.wowhead.com/forever/guide/blackrock-depths-dungeon-overview-location-rewards
- https://utils.im/en/wowforever/quests/7046
- https://www.belorath.lt/atlas/quest/5125-aurius-reckoning
- https://www.playermanual.com/games/world-of-warcraft/forever/dungeons-raids/pyron-incendius-tablet-of-kurniya-and-the-last-element/

Also corrected direct quest cards to retain Ready for dungeon when completed objectives still require an inside/site hand-in, matching the chain readiness logic.

## Item-start pickup audit

Added phase-specific dungeon-site pickup readiness for 2198 The Shattered Necklace,
7761 Blackhand's Command, 6522 An Unholy Alliance, 6922 Baron Aquanis, and
5089 General Drakkisath's Command. The first two show Outside only before
acceptance. Necklace tooltip explains that drops also occur inside Uldaman.
Cards explain looting and right-clicking the item rather than listing every mob.
Accepted delivery quests remain preparation; restrictions and resolver gates remain intact.

Reviewed Classic references (Forever live drops not independently tested):
- https://www.warcrafttavern.com/wow-classic/guides/uldaman/
- https://www.warcrafttavern.com/wow-classic/guides/bwl-attunement/
- https://www.warcrafttavern.com/forever/guides/lower-blackrock-spire-quests
- https://keldurn.com/en/classic/db/quest/6522-an-unholy-alliance
- https://keldurn.com/en/classic/db/quest/6922-baron-aquanis

Did not classify Horde Necklace Recovery (2283) as an item-start pickup: it
starts with Dran Droffers. Did not bypass Damp Note's prerequisite/drop gates.
Existing inside pickup annotations already cover Unsent Letter, Glowing Shard,
Grime-Encrusted Ring and several curated Forever item starters.
Validation: tools/check_drop_pickups.py covers real resolver pickup, text, warnings,
accepted/complete remote hand-ins, completion, minimum level and faction.
