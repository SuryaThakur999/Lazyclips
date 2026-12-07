# Hooks and captions playbook

For short GTA clips. Every rule here is tagged by how much we know:

- **[Source]** a published study or platform page. Link in SOURCES.md.
- **[Fleet]** observed in our own runs (GTA Shorts fleet, Dec 3 to Dec 7, 2026). Small sample, no retention data. Treat as a working rule, not a law.
- **[Taste]** the channel owner's stated preference. Not a performance claim.

If a rule has no tag, delete it.

## 1. What we know about the first seconds

- Most people leave early. In a public play log of 2.2M plays from Kuaishou (China, 2022), 67.9% of recommended plays were still running at 3 s and 46.0% at 10 s. For videos randomly inserted in front of strangers, only 37.2% reached 3 s. The most common swipe came at 1.2 to 1.3 s. [Source: ReelsBot analysis] Caveat: Kuaishou is not YouTube. Use it for the shape of the curve, not the numbers.
- In the same data, videos that held strangers past 3 s got more reach, but the link is a correlation (rho 0.28), not proof a better hook causes reach. The 7 s hold tracked reach better (rho 0.37). [Source: ReelsBot analysis] So the hook buys the first seconds, the payoff has to buy the rest.
- YouTube publishes no "good" number for its Stayed to Watch metric. The only public benchmark is a 2023 study of 5,400 Shorts from 33 channels: top Shorts mostly had 70% to 90% of viewers choose to watch, and Shorts under 60% rarely did well. The study predates the March 31, 2025 change in how Shorts views are counted, so use the bands as direction only. [Source: Shortimize summary of the Galloway study; YouTube Help]
- That same study found longer Shorts (50 to 60 s) got the most views on average. Our own scraped winners ran 11 to 30 s. These do not conflict. The study mixes niches and creators with built audiences. Ours is GTA outlier clips on TikTok and Instagram. Test length on your own channel. [Source + Fleet]

## 2. What separated winners from flops in our GTA research

Our 10-agent research round (Dec 5) compared viral and flop clips from the same accounts. Same account, same format, up to roughly 1,000x apart in views (27.2M vs 2,468; 14.0M vs 3,799). [Fleet]

Winners tended to:

1. Show the event or payoff in the first second. [Fleet]
2. Use one uncut gameplay take. No zooms, no karaoke captions. [Fleet]
3. Carry one static caption of 3 to 8 words that states the premise as a verdict. [Fleet]
4. Run 11 to 30 s and end 2 to 8 s after the payoff. [Fleet]
5. Skip hashtags in the YouTube title. [Fleet]

The strongest pair: "Gta6 cars after any minor accident" (1.43M) against "My average day in gta6" (2,468). The first names a specific, shared experience. The second is generic. [Fleet]

What did not separate winners from flops: facecam, length, format. [Fleet]

What failed as a rule: "pick the most absurd moment." It lost in 3 of 14 usable pairs. A hit is not a repeatable one-factor recipe. Expect most clips to be normal and a few to hit. [Fleet]

Limit: this is agent-reported, no impressions or retention data, and the causes are inference.

## 3. Why the winning hooks work

One idea, used carefully.

**Curiosity comes from a gap you can feel.** Loewenstein's information-gap account says curiosity shows up when a person notices a gap between what they know and what they want to know. [Source: Loewenstein 1994] In a clip, that means the caption names a situation and the footage withholds the outcome for about a second. "The pillar didn't move" works because you want to see the pillar.

Two corollaries, both [Taste/Fleet], not proven psychology:

- **Specific beats generic.** "Gta6 cars after any minor accident" puts a viewer in a memory. "My average day" gives them nothing to compare against.
- **Say it like a verdict, not a description.** A description repeats what the picture shows. A verdict tells the viewer what to think, and gives them something to agree or argue with.

Do not use claims like "people share what makes them look good" or "loss aversion drives retention" in copy or docs unless you add a source. We did not verify them for Shorts.

## 4. Caption rules

All of these come from the channel owner. [Taste]

- No literal scene descriptions. "Man with a gun" reads as machine-written.
- The caption has to match what the clip shows. Do not promise a payoff the clip lacks.
- If the source already has on-screen text, add none.
- Screen text and post title must differ.
- Titles: no hashtags. Hat-tip the original creator in the description for any trend or creator clip.
- Facecams stay visible and unblurred. Source subtitles stay.
- Mix caption styles: white pill on 2 to 3 of every 10 clips, plain text styled like the top clips on the rest.

Rewrites the owner approved, as a model (descriptive version first, hook second):

| Descriptive (rejected) | Hook (approved) |
|---|---|
| "This GTA 6 police car flips on the beach" | "how not to park a police car" |
| (original wording not recorded) | "the pillar didn't move" |

Source: owner messages of Dec 6, 2026, 01:49. [Taste]

## 5. Writing test (the no-slop check)

Before a line ships, it must pass all of these:

1. Could it be the caption of a different clip? If yes, it is generic. Rewrite.
2. Does it describe the picture? If yes, delete it.
3. Is it 3 to 8 words? If longer, cut.
4. Does it contain a stock phrase ("you won't believe", "wait for it", "insane", "crazy")? Delete the phrase.
5. Is every claim in it true of the clip, in second one?
6. Read it aloud. If you would not say it to a friend, rewrite.

## 6. Ship-or-kill gates (what actually killed clips)

Our fleet kills about 4 in 5 scanned passes. [Fleet] Reasons recorded on Dec 7, 2026:

- Source is not 4K. Checked by reading the player's quality levels for 2160. One source maxed at 480p, one at 1080p. Check this before anyone spends time scanning.
- Baked overlays on every frame (name labels, button prompts) that cannot be cropped without breaking the framing rule.
- No payoff in the first second, nothing happens (vehicle idling on a runway).
- Highlight edit with cuts, not one take.
- Two-camera takes, or overlap with a clip already scheduled.
- Origin of the footage not verifiable as the real game (possible mod).

Rule that follows: verify resolution first, content second.

## 7. Open items, not yet in the evidence

- **Money-popups ending** and **NPC comedy** as hook patterns: we found NPC clips in the sample (NPCs race, immortal NPC, police-car NPC lead) but have no recorded retention or view data that ranks them against other formats, and we found no fleet record of a "money popups" ending. Do not present either as proven. They are hypotheses to test.
- **Our own channel results:** as of Dec 5, eight Shorts had 46 views in total. The likely cause (YouTube's reused-content rules) is an inference. Add real numbers here after the first 100 posts.
- **Best posting hour:** scraped TikTok and Instagram data could not prove one. Post on a grid, then read your own analytics.
