# Prompt rules (Flux.2 Dev, Nocturne wallpapers)

Learned from the sketches of 2026-12-06 (seed 20261206, 1920x1088, 24 steps).

- **Subject**: countryside at night, one small house far away, and a single impossible thing shown as calmly as an
  ordinary fact (the kept sketch: a river flowing out of the open front door). No people. Fear is allowed when asked
  (a haunted house), carried by stillness, not by gore.
- **Manner (2026-12-13)**: smooth flat oil, no visible brushstroke, crisp outlines, frontal and still, even cold
  light. Impasto, gouache and 35 mm film gave atmospheric landscapes, not this manner; a scene with no impossible
  thing is not part of the series.
- **Rights**: the painter is protected until 2038 and this repository is public. His name may go in local prompts
  only, kept outside the repository; never in a committed file or a published image. No motif of his: bowler hat,
  apple, pipe, sky-filled object, leaf-tree, house at night under a daylight sky. Check every render for them.
- **Negations do not remove a default behaviour**: "the smoke does not rise" still drew rising smoke, twice.
  Show the impossible thing doing what it does, or fix the leftover by inpainting, not with a third prompt.
- **Watercolour brings a fake signature** in a corner: always add "no signature".
- **Thick impasto oil** held the first idea (2026-12-06), before the manner above was set.
- Keep the lower right third calm for the desktop widgets.
- **"A painting by <name>" gives that painter's canvas format** (near square): in 16:9 the model paints a square
  picture and fills the rest with a flat panel. Add "wide panoramic painting, the scene fills the whole frame edge to
  edge", and never ask for an "empty" zone: give it calm content ("a quiet stretch of meadow").
- **A named painter brings his signature**, even with "no signature": every render must be checked corner by corner
  and the signature removed before use. On a regular texture (parquet), clone along the measured direction of the
  pattern, never an eyeballed one.
