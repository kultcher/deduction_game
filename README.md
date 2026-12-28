# Demonologist

A single-player social deduction game inspired by Blood on the Clocktower. You are a
Demonologist summoned to a small town where a demon has taken a host. Minions serve it (one
of the Changeling, Poisoner, Revenant and Scion in a 7-person town, two in a 10-person
town), and one innocent townsperson carries a Burden (Delusional, Marked, Unrequited or
Ill-Omened) that muddies the case: a gift that misleads, a false look of guilt, a night out,
or bad luck for the town if they hang. Over six days (seven
townsfolk) or eight (ten) you question townsfolk, search crime scenes, listen to gossip and
sway the town's votes, until the demon's host hangs or the town falls.

It's built in Godot 4 (GDScript, with the case judge's numerical kernel in C#), with a
painted town screen and case board over a deterministic simulation that also runs headless.
The core loop is settled; this is the foundation the game is being built on toward release.
[DESIGN.md](DESIGN.md) describes how every system works and why; [BACKLOG.md](BACKLOG.md)
is the to-do list; [TUNING_NARRATIVE.md](TUNING_NARRATIVE.md) explains in plain language
how the social and evidence systems interact, and `sim/tuning.gd` holds every number.
[docs/belief_model.md](docs/belief_model.md) is how NPCs form beliefs (the connections
model), and [docs/handoff/](docs/handoff/) is the running record between the agents
working on the code, one file per entry: read the newest few before starting work
(entries before Nov 17 are in the frozen [docs/handoff_log.md](docs/handoff_log.md)).
This README covers running and playing.

## Running it

Requires Godot 4.7.2 .NET (the version the project and tests use) and the .NET 8 SDK.
After pulling, build the C# solver once (`dotnet build Demonologist.csproj -c Debug`) and
run Godot with `--headless --path . --import` so new art is imported.

**In the editor:** open the project and press Play. The **New Case** screen asks for a
script (Lesser Evils, The Usual Sinners, Dynamic, or a custom one you make or load), then the case number,
town population (7 or 10) and Storyteller, then Start. **More ▸ New case** brings it back. Everything can be done
with the mouse; the typed prompt still works as a fallback.

- **Title bar:** day and phase, **Town** / **Case board** / **Notes** / **Roles** /
  **Help**, the case seed, **New case**, **More ▾** (card sidebar, dev log), **Debug** and **Rolls** (the live decision inspector, see
  [docs/DECISION_INSPECTOR.md](docs/DECISION_INSPECTOR.md)).
- **The town screen:** the painted map (top left), the townsfolk list (portrait, colour,
  claim icon, your pencilled guess, where they are when you can see them; the dead greyed),
  and the profile of whoever you click or talk to. Below, the actions for the current
  moment sit beside the log.
- **The map:** click a block to zoom in; click a place to spend the phase there, a home to
  call on whoever's in, or a crime scene (a crossed-out cottage) to search it. Clicking a
  person walks you to them and starts a conversation. At night, click a block or person to
  pick your vigil or ward. People at work or in conversation are shown wherever they are;
  everyone else only once you're on their block.
- **Actions:** buttons for what you can do now: talk, search, gossip (the tavern, in the
  evening), the Town Hall records (mornings and afternoons, three times a case), wait; in
  conversation, the ask menus, **Offer…** and **Present a card…**; at the meeting,
  **Nominate…** (on a filed case or on your word), present, wait, close; on a vote, accuse
  or defend (optionally citing a card), clemency, vote; at night, vigil, ward, sleep.
- **Conversations** open in a visual-novel view: the speaker's portrait changes
  expression as they talk. An NPC approaching you plays there too: a passage over the
  phase change, **Continue**, then their opening lines with your choices.
- **The meeting circle:** at the town meeting the map gives way to a ring of standees on
  the Square, with the nominee in the centre and a hand that sweeps round counting votes.
  Speakers come forward on the courtroom stage, and each line waits for **Continue** (an
  **Auto-advance** toggle under the stage moves on by itself). The log follows the stage.
- **The log** colours every name and speech line in the speaker's ink; card numbers open
  the card on the board.
- **The profile** shows occupation, claim, trait bars and **Your guesses** (a role and a
  secret, each with a confidence), with tabs for what they've claimed and what's been said
  about them.
- **The case board** is a full screen of its own: three views (**Places & sightings**,
  **Statements**, **Process**), pan and zoom, day navigation, filter chips, and red strings
  between related cards. Overlays from the bottom-left dock (**Card List**, **Profile**,
  **Notes**, **Roles**) can be moved and resized. Right-click a card to add it to the Case
  Workshop or hide it. Filed cases wait in a tray under the grid and pin to the board
  where you drop them.
- **The Case Workshop** slides out from the case board's right edge (drag or click its
  handle; **More > Case Workshop** opens it). Double-click or drag board cards onto it;
  drag them back out to remove them. Build a case there: a premise (click its fields to
  choose who and what), linked evidence cards with their answers clicked on the card,
  challenges (mistaken, lying), and a test-juror strength label (with a "No new
  info" note when the town already has what the case says), then **File case** to get a
  presentable card. Shift+left-drag on empty canvas to box-select cards, left-drag or right-drag to pan. See [Building a case](#how-to-play) below.
- **Debug** shows what NPCs privately make of things (each card's influence on those who've
  heard it; how the town credits and suspects each person). Turning it on mid-case leaves
  your identification unscored.

**Dialogue preview:** `godot --headless --path . --script res://tools/dialogue_preview.gd`
prints the cast's voices on the same situations. All fifteen characters speak in their own
voice in normal play. Votes are silent (vote talk returns with the meeting-flow work). The voice bible is
[docs/DIALOGUE_DESIGN.md](docs/DIALOGUE_DESIGN.md).

**In a terminal:**

```sh
godot --headless --path . --script res://tools/cli.gd -- --seed 42
godot --headless --path . --script res://tools/cli.gd -- --seed 42 --npcs 10
```

Options: `--seed N`, `--npcs 7|10` (town size, default 7), `--log-dir DIR` (default
`logs/`), `--debug` (unlocks `grimoire` mid-game), `--echo-log` (prints every dev-log
entry as it happens). Headless runs use the Default script.

**Autoplay bot** (for testing and balance; NPCs use the connections model, the only belief
model since purge phase 3):

```sh
godot --headless --path . --script res://tools/autoplay.gd -- --seed 1 --games 50
godot --headless --path . --script res://tools/autoplay.gd -- --seed 1000 --games 150 --npcs 10
godot --headless --path . --script res://tools/autoplay.gd -- --seed 7 --transcript
godot --headless --path . --script res://tools/autoplay.gd -- --seed 1000 --games 150 --passive
godot --headless --path . --script res://tools/autoplay.gd -- --seed 2000 --games 12 --no-trace
```

The bot plays through the same command interface a human uses, sees only what a player
sees, and prints one line per case plus a summary. `--transcript` prints everything the
player would have seen. `--passive` is the control: a player who does nothing at all
(waits every phase, declines approaches, never nominates, votes no). Without it the
player is the **analyst bot** (`tools/analyst.gd`): a neutral juror reads your board
through the shared model, and the bot ranks, nominates, votes and builds Workshop cases
from its verdicts. `--insight 0.6` makes it miss 40% of cards. Compare it with the
passive control on the same seeds to see how much the player's actions matter. Each game
prints per-day suspicion against the truth and every good vote's score against its need.
`--no-trace` skips the detailed state sidecar. Chunks of seeds can run in parallel.
Measurements are in DESIGN's [History and measurements](DESIGN.md#history-and-measurements)
and `docs/handoff_log.md`.

To compare the same starting towns and keep machine-readable results:

```sh
godot --headless --path . --script res://tools/autoplay.gd -- --seed 1000 --games 150 --log-dir logs --results logs/active.json
godot --headless --path . --script res://tools/autoplay.gd -- --seed 1000 --games 150 --passive --log-dir logs --results logs/passive.json
python3 tools/compare_runs.py logs/active.json logs/passive.json
```

Case logs are separated into `active/` and `passive/` beneath the chosen log directory.
The comparison reports paired wins and reversals, wrongful executions per execution,
player backing/opposition, identification, innocent survivors in victories, `loss_hint`
and night stats. Only completed cases enter outcome rates. Same seeds match the starting
setup; player actions change later random draws, so a reversal alone doesn't prove an
intervention caused a loss.

**Tests:** the runner runs every `tools/test_*.gd` suite headless and checks the failure
text too (some suites print failures but exit 0):

```sh
python3 tools/run_gd_tests.py --godot <path to Godot 4.7.2 .NET>
python3 tools/run_gd_tests.py --godot <exe> test_beliefs test_case_eval
```

`tools/ci_fast_suites.txt` lists the suites CI runs on every PR. The **golden capture**
(`tools/golden_capture.gd`, diffed with `tools/golden_diff.py`) replays fixed seeds and must
match the CI baseline exactly unless a change is meant to alter behaviour: see
[docs/golden_baseline.md](docs/golden_baseline.md). **Speed:** `tools/replay_54875.gd` replays a playtest opening with
timings and a profile; `tools/profile_c0.gd` times the solver stages.

## How to play

Each day has three phases (morning, afternoon, evening), then a town meeting, then night.
You get one action per phase. `help` lists every command in the current build.

| When | Commands |
|---|---|
| Any time | `look`, `map`, `profile <name>`, `board [filter]`, `theory`, `roles` (or `script`), `tools`, `help`, `log`, `fallbacks` (dev: anything the shared model couldn't read) |
| Day phase | `go <place / block / person>`, optionally one more `go` within the same block, then one action: `talk <name>`, `search`, `gossip` (the tavern, evening only), `records` (the Town Hall, morning or afternoon, 3 a case), `wait` |
| Talking (3 questions) | `ask gift`, `ask are <gift>`, `ask night`, `ask seen <today / morning / afternoon / evening / yesterday [phase]>` (not the phase you're in: you can see that yourself), `ask about <name or gift>`, `ask why`, `ask check / guard / watch / register <name or block>` (ask a gift-holder who told you their gift to use it tonight), `present <card#> [for/against <name>]`, `offer ward` / `offer vigil` (free), `apologise`, `bye` |
| Approached | `accept` (talk now; uses the phase) or `decline`; for a protection request, `yes` or `no`. Nothing else moves on until you answer |
| Town meeting | `present <case#>` (once: everyone hears it), `nominate <name> [#case / raw]` (once; rests on your latest filed case against them unless you pick another or go `raw`), `declare walker` / `declare hexer` (scripts with both kinds of Demon: tells the town which it faces, once a day; changing it costs credibility), `wait` (let the town nominate), `done` (close the meeting, once a `wait` finds no more nominations) |
| On a nomination | `press role`, `press night [N]`, `press card <#>` or `press skip` (one public question, before the town speaks), `hear` (let the town speak), then `accuse [card#]` or `defend [card#]` (one statement), `clemency` (once per case), `vote yes` / `vote no` (the town speaks first if it hasn't) |
| Night | `vigil <block>`, `ward <name>` (once per case), `sleep` |
| Case work (any time) | cases are built in the Case Workshop (mouse only); `hide <#>`, `unhide <#>`, `showhidden`, `delete <#>` (filed cases only), `note <name> <text>`, `guess <name> <role / evil / good> [1-4]` |
| After the case | `grimoire`, `grimoire lies` |

Names and places accept prefixes (`talk bart`, `go tav`). Crime scenes appear as
locations (`go scene_greta`, or `go greta`).

**Win:** the demon's host is executed. **Lose:** only two townsfolk remain, or the last day
(day 6 with seven townsfolk, day 8 with ten) ends.

**The roles.** `roles` (or the **Roles** window) lists every gift on the case's script,
its icon and who has claimed it. The Default script draws from fifteen good gifts
(Archivist, Clerk, Dowser, Gravedigger, Lamplighter, Martyr, Medium, Night Watch,
Psychologist, Rumormonger, Seer, Sexton, Surveyor, Veteran, Warden); custom scripts can
add the Chronicler, Magistrate, Monitor and Registrar, and the experimental Augur, Confessor,
Coroner, Diviner, Gainsayer and Wakeman. The minions:

- **Poisoner:** each night one person's gift fails or lies until the next night.
- **Changeling:** each night walks every block wearing one person's face; anyone who glimpses
  it sees that person.
- **Revenant:** hides a totem somewhere. Hanged with a totem hidden, it turns a good
  yes-voter evil. `search` at the totem's location burns it.
- **Scion:** becomes the demon if the demon is executed while five or more are alive.
- **Maniac** (experimental, not dealt automatically, never on a script with the Scion): hunts and kills in the demon's place
  while alive; the demon stays home.

Four kinds of Demon, all but the first experimental (custom scripts, or a Dynamic script that
allows experimental Demons):

- **Demon:** walks to its victim's block each night and kills one person.
- **Breathstealer:** each night walks to someone's home; that person is silenced the next day
  and dies the following night.
- **Vindictus:** kills as the Demon does. If a Minion was hanged that day, nobody can be seen
  out that night.
- **Hexer:** never walks, but hexes a public place by day; one of the good people who work or
  idle there dies that night.

On a script with the Hexer and a walking kind, `declare walker` /
`declare hexer` at a meeting tells the town which to look for.

Evil knows each other and bluffs good gifts not in play. Full rules: DESIGN
[Roles: the script](DESIGN.md#roles-the-script).

**The town.** Four blocks (the Square, the Market, the Docks, Chapel Hill), each with
two places and a home material (straw, soot, mud, chalk), plus the Town Hall on the
Square for you alone. Where everyone lives is known from the start, and so is everyone's
work shift: workers can always be found at work. What you learn about people (where they
live, work and idle, their traits and bonds) goes into their profile, from where it can
join a case. People at work or deep in conversation are visible from anywhere; anyone else only
once you pick their block. `go <person>` takes you to them if you know where they are,
otherwise to their block; people at home can be visited. People in conversation can't be
talked to. Asking someone about a person may reveal that person's haunts. So can searching one of
the eight town places (it names one of its regulars, once per place per game), and seeing someone idle
at one of their haunts on two different days (three for the tavern).

**Talking.** A conversation has three questions. `ask gift` answers at one of four levels
depending on the NPC's Privacy, their trust in you, pressure and the day: deny or refuse, a
flavoured hint at the kind of gift (night sight, shelter, the dead...), the gift itself,
or the gift and its readings. `ask are <gift>` guesses; a wrong guess costs a little
trust. Daytime questions are answered truthfully; night accounts may be lies. A gift-holder
who tells you their night's errand (a Confessor's visit, the lamp route, a Medium's hearth)
also says what the gift showed them that night (if they'd tell you their readings today,
the same willingness as `ask gift`), says they're keeping it back for now, or says it
showed nothing.
`ask about <gift>` asks who claims it. `offer ward` / `offer vigil` promise to protect
or watch over them tonight: keeping the promise builds trust, breaking it costs more.

**The case board.** Everything you learn becomes a numbered card with an evidence class
(speech, circumstantial, concrete), when it happened and when you learned it. The same
fact heard twice is one card; the same fact from two witnesses is two cards that know
about each other.

**Presenting a card.** `present <card#>` is the one verb for using your board on someone
(it uses a question). The game works out what you mean: a card or case about the person
you're talking to **presses** them (raises the pressure and makes them answer it: account
for that night, reconsider revealing their gift, maybe confess a secret; nerves may
show); a filed case about someone else argues it; a plain card about someone else makes
a case for or against them, with the direction read from the card (a Seer "yes" accuses,
a Seer "no" clears). A card naming several people applies to all of them, split. A card
with no direction of its own falls flat ("I'm not sure what you're trying to prove"),
which costs no question. `for <name>` / `against <name>` override the reading. `press`,
`convince`, `tell` and `defend` remain as shortcuts. Using someone's confessed secret
against them costs their trust; making your case to an evil NPC warns the demon.

**Building a case.** The main way is the **Case Workshop**: pin a premise ("Greta is the
Demon", "Constance's readings can't be trusted"), link the evidence cards, answer their
questions on the card, challenge a card you think is wrong, and watch the strength label
(doesn't support / weakly / moderately / strongly). File it, then `present` it privately or
at the meeting. Every listener judges it with the same model, through their own trust,
suspicion and private knowledge; a case containing evidence the model can't read is
refused with the reason. DESIGN
[Cases and how the town judges them](DESIGN.md#cases-and-how-the-town-judges-them).

The Workshop also has a **Profile Info** node (what you know of someone's haunts, work and
home, the premises traces are read against) and a **Circumstantial Evidence** hub for soft
patterns that can tip a close case but never carry one. Tavern rumours can't be used.

**Night.** Most people stay home. Evil goes out to act, and so does anyone whose gift
chooses a place (Night Watch, the Warden at the door it guards, the Medium, the
Lamplighter) or whose Burden takes them out (the Unrequited's visit; night secrets are abandoned, Michael, Dec 21). Every block is joined to
every other, so a walker is seen only on their own block (leaving home) or where they went;
the Lamplighter walks every block. A vigil shows you who leaves home on its block, and no one
else (not walkers arriving, nor the Lamplighter or Sexton on their tour). The town
weighs a night sighting by how well it fits the killer's likely route: seen near the
murder counts heavily, seen elsewhere argues strongly (not absolutely) against being the
killer, and scattered sightings can back up a walking gift. **Searching** a place finds
the Revenant's totem if it's hidden there, and turns up one of its regulars; a
crime scene gives one or two traces (a token or a scent) pointing at places the killer
frequents, to match against what you know of people's haunts and workplaces.

**The town talks.** NPCs who pair off exchange readings, sightings, opinions, the cases you
made to them, and secrets; friends tell each other about their gifts. Gossips relay what
they've heard; busybodies may approach you with it, and in the evening the tavern
overhears the day's talk. Evil knows only what it could know and coordinates when its
members meet. Paranoia rises with every death.

**Meetings** follow Blood on the Clocktower: testimony (people react when a statement
concerns them), then your chance to present one case to everyone, then nominations one at
a time. Each person nominates and is
nominated at most once a day. The nominator states their case, the nominee defends
themselves, you may present a filed case about the nominee (or spend clemency), and the town votes in seat order,
silently. Reaching half the voters puts the nominee on the block; a later nomination needs
more votes to replace them, and a tie clears the block. Whoever is on the block when the
meeting closes is executed, after their last words.

**Your private theory.** Record guesses on a profile's **Your guesses**, or with
`guess <name> demon [1-4]` / `guess <name> <minion gift> [1-4]` (Flimsy / Maybe / Likely /
Confirmed). `theory` shows your current candidates. Guesses are private and free, and
snapshots before votes, executions and nights preserve what you believed before the
outcome. The ending reports town survival, demon and minion identification and innocent
lives preserved, lists evidence that pointed at the demon, and writes a machine-readable
`case_summary` to the dev log (see DESIGN
[Outcome tracking and scoring](DESIGN.md#outcome-tracking-and-scoring)).

## Code layout

```
sim/content.gd    static data: map, places, occupations and shifts, cast pool with trait
                  baselines, secrets, hint packages, trace vocabulary
sim/tuning.gd     every tuning number, in one place (see tuning_catalogue.md)
sim/role_def.gd, role_registry.gd, roles/*.gd
                  one definition per role: readings, bluffs, disclosure and claim terms
                  (roles/changeling.gd also carries the Changeling's night hooks)
sim/script_def.gd, script_builder.gd
                  case scripts (which roles may be in play), checks and the builder
sim/gifts.gd      what each reading says in general terms (who it points at, clears, names)
sim/deduction.gd  the conclusion vocabulary, assertions and filing checks for cases
sim/npc.gd        one NPC's state (receipts, suspicion, rapport, credibility, claims)
sim/storyteller_deal.gd  the deal: every case is dealt here (soft-scored legal deals)
game/card_picks.gd  the player's picks on a case's cards, scored against the truth
sim/ability_log.gd  the hidden record of which abilities chose whom, for the Coroner
sim/storyteller.gd  the Storyteller's nightly lean, which role code asks when it has a choice
sim/world.gd      case setup, schedules and the day phases; World's state and
                  helpers are in world_base.gd, the meeting, votes and executions in
                  world_meeting.gd, and the night (kills, sightings, traces, gifts) in
                  world_night.gd: one inheritance chain, so World's methods are unchanged
sim/mind.gd, mind_dialogue.gd, mind_meeting.gd
                  NPC reasoning: claims, conversation answers, testimony, accusations,
                  choosing nominations
sim/mind_shadow.gd, mind_cases.gd, mind_ledger.gd
                  evil's shadow self, case and card evaluation, and the evidence ledger;
                  one inheritance chain under mind.gd over sim/mind_base.gd
sim/mind_nomination.gd, mind_defence.gd, mind_vote.gd
                  the nominator's case, the nominee's defence, and each NPC's vote; the four
                  meeting modules share sim/mind_meeting_base.gd
sim/mind_press.gd, mind_answers.gd
                  pressing and the caught-out ladder, and answers about a gift, a night and
                  the day; with mind_dialogue.gd they share sim/mind_dialogue_base.gd
sim/social.gd     NPC-to-NPC exchanges, peer gift talk, agreement trust, confirming readings;
                  approaches and role questions are in social_approaches.gd and the evening
                  tavern (gossip, the town's mood) in social_tavern.gd: one inheritance chain
                  over sim/social_base.gd, so Social's functions are unchanged
sim/evil.gd       evil team AI: plan, bluffs, scapegoat, kill/poison choice, fabrications
sim/evil_frames.gd  evil's two frames (who its story names as the Demon and as a Minion) and
                  which frame each kind of lie goes to; the one place callers ask
sim/borrowed_face.gd  a witness saying aloud that the Changeling may have worn someone's face
sim/confront.gd   how someone answers when the player confronts them with a secret
sim/fabrication_check.gd  whether a fabricated reading would point the town at its teller
sim/lie_guilt.gd  how sure an NPC is that a claim about itself was a lie, not an honest slip
sim/evil_teamwork.gd  the Poisoner and the Demon planning together: evening meetings, shared targets
sim/lamp_bluff.gd, caught_out.gd, denied_excuse.gd
                  evil's bluffs meeting the facts: dropping a Lamplighter bluff beside a Night
                  Watch, a bluff that explains a night it was seen out, excuses already ruled out
sim/relay_contest.gd, own_face.gd, stayed_in.gd, gainsayer_callout.gd
                  things said before the town: "That isn't what they told me", "I saw my own
                  face", "You never left your house", a Gainsayer calling out a burden claim
sim/safety_lie.gd, take_back.gd
                  good people lying to stay safe, and taking a claim back; only with "Good
                  townsfolk may lie" on
sim/presentation_reply.gd  replies to speech the Workshop doesn't judge; evil's mask
sim/npc_questions.gd, answer_disclosure.gd, player_words.gd
                  the town asks back: who asks the player what, what the player's answer draws
                  out of the asker, and the player's words remembered, passed on and cited
sim/taking_stock.gd  what an NPC makes of the town's hangings, said in private
sim/fake_truth.gd, value_tally.gd
                  log-only sweep counters (an evil soul's made-up reading that came out true;
                  where rapport, credibility and trust come from); nothing reads them back
sim/dialogue.gd, dialogue_voices.gd, dialogue_decisions.gd, dialogue_presentations.gd
                  dialogue composer: words decided statements in a character's voice
sim/voices/       one file per character: that voice's lines (dialogue_voices.gd assembles them)
sim/devlog.gd     developer trace (JSONL + text, and the .trace.jsonl sidecar)
workshop/case_eval_base.gd, case_eval_content.gd, case_eval_classes.gd
                  CaseEval's shared constants, chance of content and premise masks, and
                  compile() with the class and fit machinery; one inheritance chain under
                  case_eval.gd, which keeps evaluate(), category() and strength()
workshop/         the shared case judge: case_eval.gd (possible worlds), connections.gd
                  (how each NPC combines what it holds), jury.gd and
                  shared_ledger.gd (per-listener runs), role_constraints.gd,
                  live_activity.gd (night movement), day_presence.gd (who was where
                  by day: the Hexer, the Breathstealer), live_assessment.gd (card adapters),
                  source_doubt.gd, reason_attribution.gd (reasons NPCs cite),
                  reading_confirm.gd (does a reading confirm what the listener knows),
                  circumstantial.gd (the hub; its panel is
                  ui/circumstantial_panel.gd over game/circumstantial_set.gd), chronology.gd (curse epochs),
                  canvas_model.gd (the board's case model), solver_backend.gd
workshop/jury_base.gd, jury_target.gd, jury_consequences.gd
workshop/reason_attribution_base.gd, _whys.gd, _loo.gd, _scoring.gd
workshop/shared_ledger_facts.gd, shared_ledger_evaluate.gd
workshop/live_assessment_validity.gd, live_assessment_cards.gd
workshop/reasoner_search.gd
                  the parts of Jury, ReasonAttribution, SharedLedger, LiveAssessment and
                  Reasoner (#995): each is one inheritance chain under the file that keeps
                  the class's name, so its functions are unchanged
workshop/watch_reports.gd, lamp_answer.gd, coroner_list.gd, withdrawn_claims.gd
                  how the judge reads a watch's list, a Lamplighter answered by role, a
                  Coroner's list, and a claim taken back
workshop/maniac.gd, dark_nights.gd
                  the Maniac's hunting nights, and nights nobody could be seen on (Vindictus)
workshop/burden_case.gd, reply_reason.gd
                  the "X holds a Burden" premise, and why a case moved the listener who heard it
workshop/case_assumptions.gd, canvas_tabs.gd
                  what a case takes for granted, and one canvas split into one premise a tab
workshop/live_activity_base.gd, live_activity_profiles.gd, live_activity_pack.gd,
   live_activity_factors.gd
                  LiveActivity's constants, movement inputs and per-person profiles, the C#
                  packing and routes, and the joint factor machinery; one inheritance chain
                  under live_activity.gd, which keeps factors(), score() and _likelihood()
workshop/cs/      the C# solver kernel (built by Demonologist.csproj); never hardcodes copies
                  of sim/tuning.gd constants — GDScript injects them via SolverBackend.sync_tuning()
                  or per call (guarded by tools/test_cs_tuning_parity.gd)
game/game.gd      command interpreter and state container; emits structured events
game/game_conversation.gd, game_meeting.gd, game_day_night.gd, game_screens.gd,
   game_board.gd, game_presentation.gd
                  the interpreter's domain logic, behind one-line forwarders on Game
game/demon_declaration.gd  the walker / Hexer declaration
game/workshop_*.gd, credibility.gd
                  bridge between the game and the judge: presentations, belief
                  ownership, the filed canvas; your credibility with each NPC
game/card_model.gd     card times, views, rows and markers
game/board_model.gd    case board layout as data
game/case_metrics.gd   post-case outcome and identification analysis
game/score.gd          the score at the end of a case: every objective and its points, in one table
game/reveal_frames.gd  what the end-of-game reveal says about evil's frames and the Changeling's faces
game/game_questions.gd  puts the town's questions to the player and records the answers
game/case_lift.gd      the badge behind a stored case's lift (the Test juror's grade)
game/case_choices.gd, case_words.gd
                  the card choices that can matter (the gold outline), and why a case can't be
                  judged, in the player's words
game/case_pulls.gd, case_news.gd
                  the cards that pull a case's grade hardest, and how much of it is old news
game/why_lost.gd       "Why you lost": what your own board pointed to (shown after a loss)
game/influence_record.gd, influence_evidence.gd, influence_attribution.gd
                  post-case observations of who swayed whom, never read by a decision, for
                  the reveal's influence report (ui/reveal/influence_*.gd)
game/release_smoke.gd  `-- --smoke-test`: an exported build plays one case and quits (autoload)
sim/build_info.gd, addons/build_stamp/
                  version and commit: git in a checkout, the export's stamp in a build
                  (docs/release/windows_export.md)
ui/main.gd        town screen (ui/main.tscn): its state, the command flow and the log
ui/main_layout.gd, main_actions.gd, main_pickers.gd, main_roles.gd
                  the screen's layout, the action pane, its menus, the script sheet
ui/script_select.gd, script_card.gd, new_case_screen.gd, script_editor.gd
                  a new case: the scripts as cards, their setup pages, the script editor
ui/map_view.gd    painted map, with map_layout/ (placed markers and lamps), map_air.gd
                  (weather, smoke) and map_mourning.gd (the town after each death)
ui/meeting_view.gd  meeting circle, with meeting_green.gd (the hanging green), vote_hands.gd
                  (raised hands) and block_panel.gd (who's on the block)
ui/trace_solver_maniac.gd  the Trace Solver's extra pieces for a script with the Maniac
ui/day_conversation_view.gd  conversations with VN portraits
ui/firelight.gd   firelight in the bakery, forge and tavern
ui/paper_puppet.gd, puppet_portrait.gd, puppets/
                  paper-puppet portraits (a rig per character) in the conversation view
ui/main_toolkit.gd  the player's own abilities window (the Ward, Clemency, the Lookout)
ui/deliberating_overlay.gd  the progress card shown while a slow command runs
ui/worker_guard.gd  keeps the screen off the game while a slow command runs on its own thread
ui/case_notes_store.gd  the player's free-form notes, saved per case (number, town size, script)
ui/player_profile.gd    whose saved things these are: one default profile until profiles arrive
ui/archive/             Past Cases (archive_screen.gd), its figures (case_record.gd), old logs read in (log_import.gd), finished cases kept as files (case_archive.gd) and the plain data in them (case_snapshot.gd)
ui/tutorial_steps.gd, tutorial_text.gd
                  the guided first case's steps, and the narrator's words (sim/tutorial_case.gd
                  is the case itself)
ui/first_case.gd, note_frame.gd  a new player's one-time notes, and the note window both use
ui/soundtrack.gd  background music (autoload `Soundtrack`; silent in headless runs)
ui/sfx.gd         interface sounds        ui/pacing/cutscene_sounds.gd  execution and reveal sounds
ui/fx/            effects: paper_tear.gd (deaths), cloud_veil.gd (headline clouds),
                  card_filing.gd (a conversation's card filed to the board), kill_wheel.gd,
                  execution_mark.gd, lift_card.gd (a card lifting under the pointer)
ui/credits_panel.gd  the credits and every licence the build carries
ui/option_badge.gd, free_tag.gd, hint_caption.gd
                  marks on dialogue options (new, free) and the caption under a role hint
ui/option_fit.gd, name_colours.gd, taken_back.gd, stand_in.gd
                  options that wrap to fit, names in colour in menus, marks on cards whose claim
                  was taken back, and what stands in for pictures in a build without the AI art
ui/reveal/score_view.gd  the score sheet in the reveal
ui/murder_tag.gd  the "near the murder" tag on a sighting   ui/log_jump.gd  the log's "Scroll to bottom"
ui/live_case_workshop.gd, workshop_drawer.gd  the Case Workshop board, with workshop_tabs.gd,
                  workshop_undo.gd, workshop_string.gd (the twine), workshop_assumptions.gd
                  (assumption cards) and workshop_grade_tip.gd (the grade's tooltip)
ui/case_view.gd   full-screen case board, with board_view.gd, case_state.gd,
                  deduction_tray.gd, card_list.gd, board_panel.gd, board_icons.gd
ui/profile_panel.gd, cast_list.gd, trait_bars.gd, portrait_badge.gd
                  profiles and the townsfolk list
ui/text_terms.gd, text_formatter.gd, rich_text_renderer.gd, formatted_text_label.gd,
   inline_icons.gd, log_text.gd
                  shared text system (coloured names and roles, inline icons)
ui/term_defs.gd   the mechanics terms and control tooltips (learning resources)
ui/tooltip_wrap.gd  wraps long tooltips
ui/headline_overlay.gd  headline notices   ui/decision_window.gd  the decision inspector
ui/theme.gd       papercraft theme      tools/dialogue_preview.gd  voice comparison
tools/cli.gd      terminal frontend      tools/autoplay.gd, analyst.gd  bot player
tools/compare_runs.py  paired active/passive comparison
tools/golden_capture.gd, golden_diff.py  the behaviour-drift guard
tools/trace.py    dev-log filter         tools/slice_sheets.py  art sheet slicer
tools/test_*.gd   headless tests     tools/run_gd_tests.py  the test runner
tools/replay_54875.gd, profile_c0.gd  speed replay and solver profile
tools/replay_log.gd, explain_case.gd  replay a dev log (--why, --time, --profile)
tools/fixture_seeds.gd   seed search for test fixtures
tools/case_slate.gd     the case benchmark slate (docs/case_slate/), run on demand
tools/measure_*.gd      one-off measurements (not suites)
```

The simulation is deterministic for a given seed and never touches presentation, so it
can run headless for thousands of cases.

## Dev log

Every case writes `case_<seed>.jsonl` and a readable `case_<seed>.txt` (to `logs/` from the
CLI and bot, or `user://logs` from the editor; the path is printed). Each entry has
`seq, day, phase, type, actor, target, data, reason`.

Main entry types:

| type | what it records |
|---|---|
| `grimoire`, `case_script` | hidden setup: roles, alignments, homes, work shifts, lane order, relationships, rolled traits and baselines, secrets, bluffs, evil plan; a non-default script |
| `secret_assigned` | a good NPC's personal reason to be out at night (and lie) |
| `positions`, `night_movement` | where everyone is each phase (working / busy); who walked at night and why |
| `npc_conversation` | NPC pairs (visible pre-paired or hidden post-choice; evil meetings flagged) |
| `npc_share` | what one NPC told another, the original source, whether it was relayed, and whether it was a lie |
| `evil_intel`, `evil_share` | what an evil member learned and how (own sighting, told by someone, the player's case); when members pool knowledge (first-night conference, meeting, tavern whisper) |
| `approach`, `approach_declined` | an NPC seeking out the player, with their agenda (news / frame / gossip) |
| `deduction`, `deduction_refused`, `deduction_deleted`, `workshop_canvas_filed` | a case the player filed (conclusion, supports, class), one refused and why, one deleted. `workshop_canvas_filed` has `revises`: the case it replaces (0 for a new case) |
| `argument`, `argument_stance` | an NPC hearing a presented case, and the stance they took |
| `workshop_presentation`, `workshop_delivery`, `workshop_ownership` | (in the `.trace.jsonl` sidecar) the shared model at work: per listener, the reasoning, the reply and the suspicion vector it applied |
| `workshop_why` | (only with "Record why each listener moved" on, or `g.workshop_why`) why a listener moved as far as they did on a presented case: per listener, each part of the chance before and after (the case's own part and weight, the case's cards alone, the core), suspicion before and after, and the premise chain (`docs/DECISION_INSPECTOR.md`) |
| `unprepared_refresh`, `present_fallback`, `social_presentation` | a refresh or presentation the shared model couldn't prepare (and why; the mind kept its last good beliefs); a card with no direction; a bare belief taken as social speech |
| `player_present` | the player taking the meeting floor |
| `night_sighting` | who glimpsed whom at night |
| `poison`, `protect`, `protect_failed`, `kill`, `kill_failed`, `warden_save_belief`, `warden_tells_save` | night actions and outcomes; a Warden crediting itself with a save |
| `info` | every ability result, with `true:false` and a `why` when it's wrong |
| `fake_info` | evil fabrications and the reasoning behind each |
| `think` | NPC reasoning, tagged by `data.topic`: `claim`, `lie`, `disclosure` (tier and inputs), `deny_or_refuse`, `confess`, `lie_or_stonewall`, `stonewall`, `withhold`, `omit`, `cue`, `share_sightings`, `vote`, `reconsider`, `nominate`, `accuse`, `opinion`, `persuaded`, `gossip`, `approach`, `about_role`, `paranoia`, `poison_belief`, `seer_pick`, `watch_pick`, `warden_pick`, `grief`, `kill_choice` (with every candidate's score breakdown), `poison_choice`, `scapegoat`, `evil_plan`, `evil_learns`. Weighted rolls log every score part and the probability |
| `suspicion` | every change ≥ 0.05 in one NPC's suspicion of another, with the cause |
| `trust`, `trust_cap`, `credibility` | changes in an NPC's rapport with the player, permanent caps, and dawn credibility updates, with the cause |
| `npc_trust` | changes in one NPC's trust in another |
| `trait_reveal` | which trait the player learned about whom |
| `nomination`, `player_statement`, `clemency`, `vote_tally`, `execution`, `no_execution`, `game_over` | meeting events (vote tallies include threshold and block state) |
| `snapshot` | per-phase table of every living NPC's location, poison, trust, claim and suspicion |
| `player_command` | each command the player typed and the full text they saw |
| `state_digest` | after each command and Workshop filing: a full-precision hash of every mind's suspicion, trust, credibility, NPC trust and Workshop state (real and shadow), and the world's random-stream state. `tools/replay_log.gd` compares them and prints the first command where the replay's state differs, and whose. |
| `tavern_evening_gossip`, `town_hall` | what the tavern let you overhear; a Town Hall consultation |
| `card_hidden`, `card_unhidden` | the player hid a board card, or showed it again: its number, kind and text |
| `player_guess`, `prediction_snapshot`, `prediction_spoiled` | private theory revisions; frozen copies before votes, executions and nights; debug-reveal exclusion |
| `player_execution_context`, `case_summary` | known card IDs and theory before execution; final identity credit, survival, wrongful-execution fraction and player stance |

Every lie has a `think` entry with `topic: "lie"` explaining why (evil cover, a personal
secret, caution about revealing a gift). Filter examples:

```sh
python3 tools/trace.py logs/case_42.jsonl --lies
python3 tools/trace.py logs/case_42.jsonl --npc edda
python3 tools/trace.py logs/case_42.jsonl --suspicion edda
python3 tools/trace.py logs/case_42.jsonl --topic kill_choice --full
python3 tools/trace.py logs/case_42.jsonl --player
```

## Next steps

The to-do list (bugs, deferred and open items, by effort) is [BACKLOG.md](BACKLOG.md);
the agreed direction is in DESIGN's [Roadmap](DESIGN.md#roadmap).
