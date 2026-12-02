# Breathstealer Promotion and Silence Rework

Dec 1, 2026 - Michael

## The Problem
- The Breathstealer has long been a weak point for evil and a boon for good. Silence just doesn't do much by itself, even when it's not tied to the Breathstealer's day movement, which was leading town to ID and execute the Breathstealer quickly every time it appeared. The Breathstealer was also loud, which closed off other minion worlds.

## The Pitch
Rather than try to push the silence effect into relevence, we'll take a weak ability and put it somewhere that needs a buff - and more identity - the Demon itself. Currently, we only have our one basic Demon, which is strictly worse than it's BotC analogue the Imp, as it has no actual ability, just it's kill. Giving it the ability to silence gives it an identity and a little boost without overpowering it (hopefully).

## The Plan
1. We keep our existing Demon as a baseline and "early game" Demon.
2. We promote and rework the Breathstealer to a Demon that can live as the solo Demon on a script, or co-exist with other Demons.
3. If that works, we can potentially expand the silence mechanic in a few other directions.

## Reworking the Breathstealer
The Breathstealer will be remade in the mold of the Pukka from BotC - one of the only Demons that acts on the first night.

New rules text:
Breathstealer
Each night, walks to walks to a person's home. That person is silenced the next day and dies the next night.

Rules notes:
- Protection effects can only block the Breathstealer on the night when it targets someone. Protecting them on the night where they would die does nothing.
- Traces are still dropped when the Demon visits, so searching the victim's cottage provides a standard Demon trace.

## Initial Solver Impacts
On Breathstealer solo scripts:
- Being sighted on a Night 0 walk no longer has a clearing effect on someone being the Demon
- Being sighted on a murder block the night *of* a kill is less incriminating
- Being sighted on a murder block the night *prior* to a kill is more incriminating
- Silence remains a strong clear for good

## Silence Source Expansion
The Breathstealer is still "loud" as a Demon. If it's not the only Demon on the script, then it quickly becomes the only viable candidate on multi-Demon scripts as soon as silence is witnessed (which is almost always Day 1).

Additional sources of silence could muddy the waters and create uncertainty and interesting puzzles for the player. Two ideas in support of that:
1. Burden: Hush-Fever: Hidden(?). The holder of this Burden is silenced. Each night, it moves to someone new.
alt names: Bitten Tongue, Dumbstruck

2. Minion: Anathema: Each night, up to 3(?) people who spoke their name aloud is silenced until the next night. (Will need to test how many times a given person's name is said on a given day. May need to add some further restriction, like saying the name multiple times.)
alt names: Muzzler, Nameless, Unspoken

3. Town: Anchorite: Each night, chooses someone. That person learns (something), but is silenced the next day.
and/or
4. Mechanic change: Confessor: Rather than "forgetting" who they saw the night before, the Confessor is silenced the next day.

5. "Mentalist": Each night, chooses a person and has their ability until the next night. If evil is chosen, may learn arbitrary information. Can only choose each player once per game.
(This one serves dual roles: it can duplicate people's abilities so if they are silenced, it can still report. On non-silence scripts, it can act as a confirmer against poison/delusion/evil: if it's information disagrees, then there may be something amiss with the other person.)

## Too much silence?
If the additional silence feels too oppressive, a tweak: NPCs afflicted with silence lose their voice progressively through the day. It manifests as small coughs and wheezes in the morning, plus halting speech in the afternoon, then full silence by evening and during the meeting. This way NPCs have a chance to seed their info to the player or through gossip to other NPCs before the silence kicks in.

## Evil Silence
It may be useful to give evil NPCs the ability to mimic silence, or be affected by for example the Anchorite or Anathema's abilities. It will still lean largely good but not entirely, giving some room for doubt.

## The Full Picture
With some or all of these options in place, we can create some devious multi-Demon scripts with interesting puzzles to solve.

- Other Demon types can target silenced NPCs (I think they might already do this anyway), simulating a Breathstealer and throwing off night-walking tracking.
- Evil can bluff Anchorite and indicate they were responsible for the silence to hide the actual evil source.
- Silence can become a source of tension - sometimes it'll be an inconvenience that is over by the next day, and sometimes it'll be a literal death sentence.

## Full Picture Solver Concerns
Above, I marked the Hush-Fever Burden idea with a (?) after Hidden because I'm not sure how the solver would interpret it. If it was truly hidden, then there'd be scenarios that would all-but confirm it anyway. If it was claimable, then it could maybe too easily short-circuit a Breathstealer's cover? Then again, evil could also claim it to hide a Breathstealer, so I'm not sure.

In any case, between the lot of these potential additions, there'd be a lot of scenarios to game out.