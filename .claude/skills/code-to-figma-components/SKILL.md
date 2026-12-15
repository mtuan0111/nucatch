---
name: code-to-figma-components
description: Convert a Nu* Dart widget (or a whole screen's worth of them) into a real, maximally reusable Component Registry asset in the Teal Glow baseline Figma file — true COMPONENT_SETs with Variant and Instance-Swap/Boolean properties, not static side-by-side frames — plus shared Figma Text Styles and Color/Effect Styles bound 1:1 to NuTheme/NuMotion tokens. Use when the user asks to "make this a component", "add states/variants", "expose a parameter", "turn this into a reusable Figma component", or "build out the font-size/style system" for the Figma baseline.
---

# Code → Figma: reusable components + style system

Distilled from the Button Shared Components build (`design/figma.md`'s eleventh and twelfth
passes) — turning Home's static button frames into real `COMPONENT_SET`s with a `State` variant
axis, then promoting a formal `Icon` instance-swap property onto them (and the hand-built vector
icons into their own local components, so there was something real for the property to swap to).
This skill generalizes that recipe to any `Nu*` widget and adds the still-largely-missing piece:
real Figma Text/Paint/Effect Styles bound to the same `NuTheme`/`NuMotion` tokens, so the registry
becomes an actual, query-able design system — not just a visually-accurate static mockup.

## Stage 0 — orient before touching anything

- Check `design/figma.md`'s "Status" section for the baseline file key/URL and the session UUID
  convention; reuse it, never create a second baseline file.
- Read `design/HANDOFF_teal_glow.md` + `design/nucatch-design-consistency-rules.md` (R1–R19) —
  R13 (tokens only, no hardcoded literals), R15 (shared button/chip width when stacked), R16
  (never replace the `NuLogo` asset), R17 (`NuPressable` mixin defines the real press states),
  R18 (legibility-critical content gets a computed foreground), R19 (seasonal decorations are
  assets, not `CustomPainter` redraws) all constrain what a "correct" component mirrors.
- `ui-ux-agent` never writes Dart/BLoC code and never reads a BLoC — this skill only ever
  produces Figma-side artifacts plus a `design/figma.md` log entry.

## Stage 1 — read the real Dart source of truth, not the registry's current look

For whichever widget the user wants componentized, read its actual Teal Glow build method
(`_buildTealGlow` in `lib/design/widgets/<widget>.dart`) end to end: every color/radius/shadow/
font-size/duration it reads from `theme`/`motion`/`sizes`, and every constructor parameter it
exposes (icon, label, tone, size, disabled/selected flags). If it's a button-family widget, also
read `NuPressable` (`lib/design/widgets/nu_pressable.dart`) to know exactly which press states
exist — don't invent a state the widget doesn't implement (e.g. `NuSecondaryButton`'s real
`_buildTealGlow` only translates the pill 3px on press, no color/shadow change at all — represent
that state as what it actually is, not a guessed color delta).

If the widget composes other `Nu*` widgets internally (e.g. `NuKeypad` composing `NuKey`), read
the child widget's own enum(s) too and compare their cardinality against what the parent's own
constructor actually exposes — they can differ (`NuKey`'s `Kind` axis has 5 values; `NuKeypad`'s
`NuKeypadFn`/`NuKeypadAction` params only ever select 2–3 of them). That mismatch drives the
`INSTANCE_SWAP`-vs-nested-`VARIANT` decision in Stage 3.

## Stage 2 — build the State/Variant axis for real, not a static side-by-side row

1. Build one frame per state the widget's code actually branches on — Default always;
   Pressed/Disabled/Focused/Selected only if `_buildTealGlow` has a real code path for it.
2. Convert each clone into a true `ComponentNode` — the Plugin API has no direct "turn this frame
   into a component" call:
   ```js
   const comp = figma.createComponent();
   comp.resizeWithoutConstraints(clone.width, clone.height);
   comp.fills = clone.fills; comp.effects = clone.effects;
   comp.cornerRadius = clone.cornerRadius; comp.layoutMode = clone.layoutMode;
   for (const child of [...clone.children]) comp.appendChild(child);
   const stillThere = await figma.getNodeByIdAsync(clone.id);
   if (stillThere) stillThere.remove(); // a cloned GROUP auto-deletes once emptied — check first
   ```
   **Gotcha:** `figma.createComponent()` bakes in a default **opaque white fill**. Clear it
   (`comp.fills = []`) immediately if the source frame's real fill should show through, or it
   silently hides every child underneath (this exact bug shipped once before being caught by a
   screenshot of a single swapped instance, not the full-frame overview shot).
3. Rename each component `"State=Default"` / `"State=Pressed"` / … **before** combining —
   `figma.combineAsVariants([...components], parent)` names the variant property straight off
   each component's own `name`.
4. Reset stray `x`/`y` on every variant child after combining — `combineAsVariants` does not
   reliably zero them relative to the new parent; leftover prior-session coordinates are common.
5. **If a component built this way (or an instance of it) needs to be proportionally shrunk/grown
   and contains nested `INSTANCE` children** (a component composed of other components, e.g.
   `NuKeypad`'s `NuKey` grid), use `node.rescale(scaleFactor)`, never
   `resizeWithoutConstraints(w, h)`. `resizeWithoutConstraints` only changes the outer node's own
   reported bounding box — nested instance children stay at native size and visually
   overflow/overlap outside the new bounds. `rescale()` is Figma's dedicated proportional-resize
   method (equivalent to a UI Shift-drag corner resize) and correctly scales the whole subtree
   together. Hit firsthand shrinking a `NuKeypad` instance to fit a narrower Local Duel half —
   first attempt via `resizeWithoutConstraints` left every digit key oversized and spilling out of
   the shrunk frame; `rescale(0.68)` on a fresh instance fixed it.

## Stage 3 — promote every customizable value to a real component property

This is the "maximum reusable" half — a component with the right look but no exposed property is
still just a fancier static frame a designer has to manually hack on every use.

- **Text overrides** — any `TEXT` child inside a variant is already instance-overridable by
  default; no extra property needed, just don't lock the layer.
- **Icon/asset swap → `INSTANCE_SWAP` property** (maps to an `IconData`/image constructor param):
  ```js
  const propKey = componentSet.addComponentProperty(
    'Icon', 'INSTANCE_SWAP', defaultMaster.id,
    { preferredValues: candidateMasters.map(m => ({ type: 'COMPONENT', key: m.key })) }
  );
  for (const variant of componentSet.children) {
    const iconInst = variant.children.find(c => c.type === 'INSTANCE');
    iconInst.componentPropertyReferences = {
      ...(iconInst.componentPropertyReferences || {}), mainComponent: propKey,
    };
  }
  ```
  **Two gotchas, both hit firsthand:** `preferredValues[].type` must be the literal string
  `'COMPONENT'` (`'COMPONENTS'` fails Plugin API validation). When later *setting* the property on
  an instance — `instance.setProperties({ [propKey]: value })` — `value` must be the target
  master's `.id`, not its `.key`, even though `key` is what `preferredValues` itself wants; `key`
  throws "Property value is incompatible with component property type". Both local and
  remote/library masters accept `.id` here.
  - If a candidate icon has no existing Figma component (confirmed via `search_design_system`
    against the attached library first — don't assume), promote its hand-built vector group into
    its own local `COMPONENT` first (same clone-to-component technique as Stage 2), store it as a
    hidden (`visible: false`) utility node inside the same registry section, labeled as a utility
    rather than left looking like a stray usage example, then reference it in `preferredValues`.
  - **Gotcha — restrict `INSTANCE_SWAP` candidates to the real enum's cardinality, don't expose a
    wider nested `VARIANT` axis instead.** When the swappable child is itself a multi-axis
    `COMPONENT_SET` with more values than the outer widget's real constructor enum (e.g. `NuKey`'s
    `Kind` axis has 5 values, but `NuKeypad`'s `NuKeypadFn{shuffle,menu}` param only ever selects 2
    of them), do **not** bind `componentPropertyReferences` directly to that nested `VARIANT`
    property — doing so offers every one of its values through the outer component, overstating
    the real, narrower Dart enum. Instead add a dedicated `INSTANCE_SWAP` property on the outer
    set with `preferredValues` restricted to exactly the specific state-masters the real enum maps
    to (e.g. `[Shuffle-Default, Menu-Default]`, not all 5 `Kind` values) — a whole-instance swap
    between named masters, not a nested-variant exposure.
- **Optional slot (badge, subtitle row, etc.) → `BOOLEAN` property** on a layer's `visible`:
  `addComponentProperty('ShowBadge', 'BOOLEAN', true)` + `layer.componentPropertyReferences =
  { visible: propKey }`.
- **Any other widget-exposed enum** (a tone/variant param like `NuChipTone`) is a second
  **`VARIANT`** axis on the same `COMPONENT_SET`, not a separate set — e.g. `NuChip` should end up
  `State=Default,Tone=Success` combinatorial variants, not one component set per tone.
- **A real numeric constructor param (e.g. a pixel-size override) has no faithful Figma property
  type** — component properties are limited to `BOOLEAN | TEXT | INSTANCE_SWAP | VARIANT`, there is
  no `NUMBER` type. Leave it as a fixed baked-in value matching the widget's real default rather
  than fabricating a `TEXT` property that merely *looks* numeric; don't invent a property the type
  system can't actually represent.
- **A property bound only on some variants, deliberately not others, is fine and expected** — e.g.
  an instance-swap meant to pick the *enabled* look for a key role should not be bound on a
  `Disabled`/`Dimmed=True` variant whose children are already swapped to disabled-kind masters;
  binding it there would fight the disabled swap by offering to swap back toward an enabled master.
  State this scoping explicitly in the log entry rather than leaving it to be rediscovered.

## Stage 4 — build the shared style system (the usually-skipped half)

Copying a literal hex/px value onto a node, even correctly, is not yet a real design system —
Figma's actual reusable primitives for that are Text Styles and Paint/Effect Styles. Every
registry pass so far has copied literal token values directly onto nodes; this stage promotes the
ones worth sharing into real named Styles, so a new component (or a human working directly in
Figma) can pick `Teal Glow/Color/primary` instead of re-typing a hex every time.

1. **Text styles** — one per `NuTheme` type-scale role actually in use (`h1`, `h2`, `display`,
   `body`, `label`, `caption`). Read the real family/weight/size off
   `lib/design/theme/nu_theme.dart`'s base defaults plus `themes/teal_glow.dart`'s overrides —
   **not** off an existing registry node (several have already drifted in past passes; the Dart
   source is the only ground truth). Create and bind:
   ```js
   const style = figma.createTextStyle();
   style.name = 'Teal Glow/Type/H1';
   await figma.loadFontAsync({ family: 'Baloo 2', style: 'Bold' }); // match the real weight
   style.fontName = { family: 'Baloo 2', style: 'Bold' };
   style.fontSize = 28; // NuTheme.h1's real size
   // then, per matching TEXT node (after loading *that* node's current font first):
   textNode.textStyleId = style.id;
   ```
2. **Paint (color) styles** — one per `NuTheme`/`NuMotion` color-role field read by more than one
   widget (`primary`, `onPrimary`, `edgePrimary`, `edgeSecondary`, `glowPrimary`, `onSurface`,
   `onSurfaceVariant`, `outlineVariant`, `surfaceBright`), plus the named gradients as
   `GRADIENT_LINEAR`/`GRADIENT_RADIAL` paint styles (`gradPrimary`, `gradPrimaryPressed`,
   `gradSecondary`, the `background` radial gradient). Name every style `Teal Glow/Color/<field
   name>` exactly matching the Dart field, so a future pass can grep one name and find both the
   source and the style. **Explicitly skip** any value documented as a one-off `nu.css` literal
   that is *not* a `NuTheme` field (e.g. `NuIconButton`'s radial-gradient fill) — promoting those
   to a shared style would misrepresent them as reusable tokens when the code says they aren't.
3. **Effect styles** — the two-shadow button recipes (a solid `edge` shadow + a blurred `glow`
   shadow) as one combined effect style per state that's reused 2+ places, instead of copy-pasting
   the same `effects` array onto every new instance.
4. Re-point every node this pass touches (and, time permitting, the rest of the registry) from a
   literal fill/text-size to the matching style (`node.fillStyleId` / `node.textStyleId` /
   `node.effectStyleId`). Do this **last**, after Stage 2/3's components are already
   screenshot-verified correct, so a style-binding mistake doesn't get masked by an
   already-correct literal value sitting underneath it.

## Stage 5 — verify and log

1. Screenshot both the changed registry section and at least one real screen frame that now
   instances it — component/style changes can silently ripple to every existing instance in the
   file, not just the one being edited.
2. Append a dated, numbered-pass entry to `design/figma.md` under the relevant page bullet,
   following the file's existing format exactly: what was built, the real Dart file(s) it was
   reconciled against, every node ID created/changed, and every API gotcha hit (so the next pass
   doesn't rediscover the same quirk from scratch — this file's whole value is cumulative).
3. Flag, don't silently fix, any genuine design-source-vs-shipped-code gap this surfaces (a state
   the old mockup showed that the real `_buildTealGlow` never implements, or vice versa) — same
   standing rule as every other Figma pass.

## What not to do

- Don't invent a variant/property the widget's real Dart code doesn't branch on — verify against
  `_buildTealGlow`/`NuPressable` directly, never against the registry's prior static look.
- Don't promote a documented one-off literal (explicitly-not-a-`NuTheme`-field value) to a shared
  Paint/Effect style — that misrepresents it as a reusable token.
- Don't leave a formal `INSTANCE_SWAP`/`BOOLEAN` property unused once it exists — re-point every
  existing instance at it (`setProperties`) instead of leaving some on the old per-instance
  `swapComponent()` mechanism and others on the new property; one file should have one consistent
  customization mechanism per component.
- Don't expose a nested child component's full `VARIANT` axis through `componentPropertyReferences`
  when the outer widget's real constructor enum only allows a subset of those values — use a
  restricted-candidate `INSTANCE_SWAP` property instead (see Stage 3's gotcha); the nested axis
  having more values than the real enum is common when the child is itself a shared component.
- Don't use `resizeWithoutConstraints()` to shrink/grow an instance that has nested instance
  children — use `rescale()` (see Stage 2) or the nested children will overflow/overlap outside the
  new bounds while the outer node's bounding box silently reports the new size anyway.
- Don't skip the `design/figma.md` log entry — every prior pass's gotchas (unloaded fonts,
  mutating a read-only effect property post-assignment, an auto-deleted empty `GROUP`, the
  default-white-fill `createComponent()` trap, instance-swap value needing `.id` not `.key`, the
  `rescale()`-vs-`resizeWithoutConstraints()` nested-instance trap, the
  `INSTANCE_SWAP`-vs-nested-`VARIANT` overstating trap) were only avoidable on repeat because they
  were written down there first.
- Don't write Dart/BLoC code or read a BLoC to accomplish any of this — if a requirement seems to
  need that, it's a `frontend-agent` concern, not this skill's.
