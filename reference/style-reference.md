# Style reference - adapting to a carousel the user likes

The default look is the brand's existing style. If the user hands you a screenshot of a carousel
they want to emulate ("make it look like this"), adapt the *style language*, do not copy the
source brand's assets or layout 1:1.

**When this runs:** during **Gate 0 onboarding** every new user is asked "any carousel style you
want to match?" - if they give a screenshot, do this then. It also runs any time later they say
"make it look like this." Crucially, **whatever you derive is saved into the brand pack** (below),
so a user supplies a reference ONCE and every future carousel reuses it without re-asking. Each
brand can have its own different reference (your 8x-style is just LFSA's; another user's brand will
look however their reference looks).

## Extract the style from the reference image

Look at the screenshot and name, concretely:
- **Background** - solid, gradient, grid/graph-paper, photo, texture?
- **Accent strategy** - one punchy accent, or multi-colour? Which hue?
- **Headline treatment** - weight, case, and any emphasis (highlighter marker, underline, box)?
- **Doodles / hand-drawn elements** - arrows, scribbles, circles?
- **Hero treatment** - cutout with glow, framed photo, full-bleed, none?
- **Lockup + footer** - where the handle and CTA sit.
- **Palette discipline** - monochrome + one accent, or colourful?

## Apply it

1. Map those observations onto the engine tokens in `engine/brands/<brand>.css` and, if the layout
   differs structurally, new or adjusted templates. Reuse the brand's OWN colours unless the user
   wants the reference's palette, so it reads as theirs, not a clone.
2. Honesty caveat: same look in the brand's colours is a token swap (easy). A genuinely different
   visual *layout* means new slide templates, which is real design work. Build a couple of sample
   slides and get the user's sign-off before doing all of them.
3. Never reproduce the reference brand's logo, handle, or exact composition. Borrow the language,
   not the identity.

## Save it to the brand (so the user gives a reference only once)

Persist what you derived so it sticks:
- Write the token values into `engine/brands/<brand>.css` (the brand's real palette + accent).
- Record the style decisions in `engine/brands/<brand>.brand.json` under a `"style"` key - e.g.
  `{"background":"grid","accent":"single","headline":"highlighter","doodles":true,"hero":"thumbnail"}`
  plus a one-line note. Future runs read this and reproduce the look automatically.
- If you created or tweaked templates for a different layout, keep them in `engine/templates/` named
  for the brand. From then on, every carousel for that brand uses the saved style with no re-asking.
