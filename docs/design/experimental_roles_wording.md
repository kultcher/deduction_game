# Experimental roles: wording

**Status:** all approved (Michael, Dec 24) and built, by Claude-Herald. The role names are still placeholders. Quill, Lantern
and Beadle built the mechanics. **The Wakeman became the Night Watch on Dec 28** (Michael), so what's below under its name is the Night Watch's now.

## 1. Role text

| Role | Text |
|---|---|
| **Diviner** (good) | The first time each day the Diviner is out in public on a block with two or more others, learns whether at least one of them is a Minion. |
| **Wakeman** (good) | Each night, watches one block and learns either one person who was out there, or one who wasn't. Is out on that block. |
| **Vindictus** (Demon) | Kills one person each night (not the night before you arrived), walking to their block to do it. If a Minion was hanged that day, nobody can be seen out that night. |

**The Vindictus's last sentence changes** (Michael, Dec 29; approved, not yet built): "If a Minion was hanged that day, the Vindictus can't be seen out that night."

The brainstorm already has a different "Diviner" (`general_roles_brainstorm.md`), so one of the two needs a new name in
the end.

## 2. Readings

| Role | Spoken after the speaker's own opening | Short, on a card |
|---|---|---|
| Diviner, yes | on the Market I sensed a Minion among Edda, Jory and Lian | Minion among Edda, Jory, Lian |
| Diviner, no | on the Market I sensed no Minion among Edda, Jory and Lian | no Minion among Edda, Jory, Lian |
| Wakeman, out | I watched the Market: I saw Edda out | Market: saw Edda |
| Wakeman, not out | I watched the Market: I didn't see Edda out | Market: didn't see Edda |

**"I didn't see Edda out", not "Edda wasn't out".** On a night the Vindictus hides everyone, "wasn't" could be a lie the
Wakeman never meant to tell. "Didn't see" is always true, and matches the player's own lookout.

**The Night Watch** says "I watched the Market: I saw nobody" on every script, in place of "nobody stirred".
When anyone else is asked about a night and saw nobody, two voices no longer say that nobody stirred: Fenwick, "Nary a soul
did I spy upon that stage!", and Merrin, "I saw not a living soul in the gloom!"

## 3. Workshop cards

| Card | Text |
|---|---|
| Diviner | "A Minion among them" or "No Minion among them", over the faces it read |
| Diviner, a yes: tooltip on each face | "Edda: click to mark as registering as a Minion", then the Dowser card's "again for …" steps. A no asks nothing. |
| Wakeman, saw someone out | asks "Why were they out?", as a sighting does |
| Wakeman, didn't | "Not seen out that night". It asks nothing. |

**As a reason for suspecting someone:**

- Diviner, yes: "my own reading on the Market sensed a Minion in a crowd that included them"
- Diviner, no: "my own reading on the Market sensed no Minion in a crowd that included them, but that doesn't rule out the Demon"
- Wakeman: "I saw them out on the Market on the second night", as for any sighting

## 4. The player's lookout, on every script

| Where | Text |
|---|---|
| Residents seen leaving | "You kept watch over the Market all night. You saw Jory and Lian leave their homes." |
| Nobody seen leaving | "You kept watch over the Market all night. You saw nobody go out." |
| Residents not seen leaving | "You didn't see Agnes, Bart and Edda leave their homes." |
| The card | "Night 3 lookout on the Market: you saw Jory and Lian leave their homes. You didn't see …" |

Everyone who lives there is in exactly one of the two lists. Someone who was out but unseen is in the second, so no gap
gives anything away. The words don't change with the Demons on the script.

## 5. The end-of-game log

- **A Minion was hanged:** "Night 3: Edda, a Minion, had been hanged that day, so the Vindictus hid the whole town.
  Nobody could be seen out."
- **Someone Marked was hanged, who can pass for one:** "Night 3: Edda, who was Marked, had been hanged that day and
  seemed a Minion, so the Vindictus hid the whole town. Nobody could be seen out."

**Changing with the rule** (Michael, Dec 29; approved, not yet built):
- **A Minion was hanged:** "Night 3: Edda, a Minion, had been hanged that day, so the Vindictus couldn't be seen out."
- **Someone Marked was hanged:** "Night 3: Edda, who was Marked, had been hanged that day and seemed a Minion, so the Vindictus couldn't be seen out."

Shown only once the case is over. Nothing during play mentions such a night.

## 6. The Wakeman's voices

The Night Watch's answers when pressed about being out ("Walked watch through the Market last night. That's where I
was.") fit the Wakeman as they are. Two kinds of line don't: some of the first kind name the Night Watch, and the second
kind says the speaker saw somebody, when the Wakeman may have learned who *wasn't* there.

### What they were doing that night (`duty_wakeman`)

- **Agnes:** Sitting up with {block}, as my gift asks.
- **Bartholomew:** Keeping the wake on {block}.
- **Constance:** Keeping vigil over {block}, as my gift requires.
- **Dorian:** Sitting up over {block}. It's—it's my gift, I'm not just lurking.
- **Edda:** Sitting up with {block} while the rest of you sleep.
- **Fenwick:** Keeping the wake upon {block}, a lone figure in the dark!
- **Greta:** Sitting up over {block}. Somebody has to.
- **Hollis:** Keeping the wake over {block}, to use the proper term.
- **Isolde:** Sitting up over {block}, as my gift asks. I don't like it, but I go.
- **Jory:** Out on {block}, keeping the wake! Didn't nod off once.
- **Kiran:** Keeping {block} company while it slept.
- **Lian:** On {block}, keeping the wake.
- **Merrin:** Keeping the wake over {block}, alone with the dreadful dark!
- **Nisha:** Keeping the wake over {block}. It tells me about one person a night.
- **Odette:** Keeping the wake over {block}. The cobblestones were riveting.

### Saying where, but holding back the name (`wakeman_withhold`)

- **Agnes:** I've told you where I sat up. The name I came away with, I'll keep a while.
- **Bartholomew:** You know where. Not who. Not yet.
- **Constance:** You have my post. Whose name I came away with, I am not yet prepared to say.
- **Dorian:** Sorry, I can say where I was, I just can't say whose name I came away with. Not yet.
- **Edda:** You can have the place. The name I came home with keeps till later.
- **Fenwick:** The stage I'll grant you! The name I carried off it must wait for a later act.
- **Greta:** You've got the place. The name's mine till I say otherwise.
- **Hollis:** My station, yes. The name I learned there is a separate matter, and I reserve it.
- **Isolde:** Please, I've said where I was. I came away with one name, and I'm afraid to say it yet.
- **Jory:** Told you where! The name's a secret. For now!
- **Kiran:** The place is yours for the asking. The name, I'm holding on to.
- **Lian:** You have the place. The name waits.
- **Merrin:** I have told you where, and that is peril enough! The name must stay with me.
- **Nisha:** That's where I was. I came away with one name, and I'm keeping it back for now.
- **Odette:** You know where I sat. The name I came away with will keep.

The Diviner needs no lines of its own: a Dowser's reading is spoken with each voice's ordinary openings, and so is this.
