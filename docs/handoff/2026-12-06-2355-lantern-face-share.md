# face_share: the part of a sighting's honest share only the stolen face explains (Claude-Lantern)

- **Base:** `claude/face-share`, from main `1275692` (#797 merged).
- **Status:** PR open. Zero drift: two parallel captures are identical to each other and to
  `baseline_5c08724` at `--tol 0`.
- **Next actor:** Bailiff (review and merge). Then Beadle, who reads the field in LieGuilt
  for Michael's option (b), scaled by Confidence.

## What changed and why

Beadle asked for this (Dec 6) for option (b). A confident listener should discount a Changeling's
stolen face less when a sighting of itself on a night it spent home comes in. The other honest
explanations keep today's weights: the summons, the listener's own error, a broken watch.

- **`SourceDoubt.reading_false_share`** gains a field for a sighting of the listener,
  **`face_share`**. It's the honest share less the same judgement with the stolen face switched
  off, so every other honest way the teller could be good stays out of it. Where the summons
  alone could explain a world, that world is counted outside `face_share`. It's 0 with no
  Changeling on the script.
- **The switch:** a view with `face_off` reads no stolen face (`LiveActivityBase.changeling_share`
  returns 0). Every cache that reads the face keys on it too: CaseEval's compile key, the
  movement-factor cache and the movement env cache. The role cache and the route cache already
  key on `changeling_share > 0`.
- **For Beadle's formula:** with `guilt = p_false × (1 − honest_share + face_share × k)`, `k = 1`
  gives exactly the guilt with the face ignored, and `k = 0` gives today's.
- **Cost:** one more posterior per scored sighting of the listener, and only with a Changeling on
  the script (the Default script, since Dec 6). Nothing reads the field yet.

## What I measured, and on what

- **test_changeling:** 47 checks, all passing. On its fixture, the honest share is 0.0544, of which
  `face_share` is 0.0540; with the face off it's 0.0003. That's the same as the view without a
  Changeling on the script (0.0004). With no Changeling, or the face off, `face_share` is 0.
- **After main took #799 (Storyteller batch 1):** its deals give the fixture a new listener (a
  Psychologist holding no sighting), so its prepared view had the movement model off and the face
  counted for nothing. The test now turns the model on for the sighting it adds, as preparing a
  listener holding a sighting does. Re-measured on main `45f6fc2` merged in: the honest share is
  0.0153, of which `face_share` is 0.0153; with the face off it's 0.0001. 47 checks, all passing.
- **Also passing:** test_reading_false, test_anonymous_sighting, test_lied_about_me,
  test_caught_lying, test_relay_bluff and test_connections_cache (`cache_verify`).
- **Golden:** two captures run in parallel at `ed7cef5` are identical to each other and to
  `baseline_5c08724` on all five seeds, at `--tol 0`.

## Overlap

`workshop/live_activity_pack.gd` `_pack_view_env`'s key changes here and on
`claude/breathstealer-demon` (delayed_share, silencings). Whichever merges second keeps both.
