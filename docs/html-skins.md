# HTML skins

**Version:** 0.1.0-draft
**Status:** normative for a host that draws HTML skins and for a plugin that ships one. Skins are
optional (contract section 9.4). This document extends [svg-skins.md](svg-skins.md), which should be
read first.

Requirement keywords (MUST, MUST NOT, SHOULD, SHOULD NOT, MAY) are used in the
[RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) sense.

An HTML skin is a plugin interface made of data, like an SVG skin, but laid out by the browser instead of drawn at
fixed coordinates: a fragment of HTML and a stylesheet, with no script. It lets a plugin author write a
responsive panel (a row of sliders that wraps on a phone, a section that collapses to one column) and have the host
draw it in its own document, with the host's accessibility and none of the code an editor needs.

It does not replace `jig:ui`. A transfer curve, an XY pad or a waveform needs code and stays an editor, built with
[the bridge](plugin-ui.md). An HTML skin is for the plugins whose interface is controls and labels, which is most of
them.

| The plugin declares | The host shows |
|---|---|
| `jig:skin` with an SVG artwork | Artwork at fixed coordinates, drawn and operated by the host |
| `jig:skin` with an HTML artwork | A laid-out panel of native controls, styled by the author's stylesheet, drawn by the host |
| no skin, or a skin that fails | The generated panel |
| `jig:ui`, as well as any of these | An editor beside the panel, in a sandboxed frame |

## Why HTML skins

SVG skins fit a phone badly. Their layout is one `viewBox`, so a dense drawing is put away below a width and replaced
by generated controls ([svg-skins.md](svg-skins.md), "A phone"). A designer cannot say "two columns above 600 pixels, one below". HTML and CSS say exactly that, and a native
`input` under every control means the platform already provides the role, the value, the keys and the focus order.

The cost is a larger attack surface. An SVG skin can draw only inside its own box. CSS can position things anywhere,
fetch resources through `url()` and `@import`, and probe the page with selectors. So the format is only as good as
its list of what is refused, and that list is the main part of this document.

## The artwork

The skin is a single HTML file. The profile points at it directly, and `jig:mediaType "text/html"` tells the host which
kind of skin it has:

```turtle
<> jig:skin <#skin> .

<#skin>
    a jig:Skin ;
    jig:location <skin.html> ;
    jig:mediaType "text/html" ;
    jig:integrity "sha384-..." .
```

There is no `skin.ttl`. SVG skins keep their bindings in a separate Turtle file so that the picture stays ordinary
artwork a drawing program can rewrite (svg-skins.md, "Why not RDFa in the SVG"). That reason does not apply here. The
HTML is written for this purpose, and in HTML the structure and the binding are the same fact: a slider inside a
labelled row is bound by the attribute on the slider. A second file would repeat the structure in Turtle. This is a
real divergence from the SVG format and is an open question below.

```html
<section class="comp">
  <h2>Compressor</h2>
  <div class="row">
    <label for="th" data-param-name="threshold"></label>
    <input id="th" type="range" data-param="threshold">
    <output data-param-text="threshold"></output>
  </div>
  <div class="row">
    <label for="ra" data-param-name="ratio"></label>
    <input id="ra" type="range" data-param="ratio">
    <output data-param-text="ratio"></output>
  </div>
</section>
<style>
  @layer skin {
    .comp { display: grid; gap: 8px; }
    .row  { display: grid; grid-template-columns: 6rem 1fr 5rem; align-items: center; }
    @media (max-width: 360px) { .row { grid-template-columns: 1fr; } }
  }
</style>
```

The attributes are the ones the bridge uses (plugin-ui.md), so a page can move between an editor and a skin by
deleting its script. Controls are native: `input type="range"` for a continuous port, `input type="checkbox"` for a
two-position port, `select` for an enumeration, whose options the host fills from the port's scale points, and
`button` for a trigger, an action such as Reset. The widget
follows the shape of the port (contract section 5.3), and a control of the wrong kind for its port is dropped and
reported, not drawn disabled.

## What the host does

The host never inserts the file, as for SVG. It parses it with `DOMParser` as `text/html`, which produces an inert
document in which no script runs, then builds new nodes from an allowlist into a shadow root. It never serialises
the markup back to a string, which is what makes mutation-based sanitiser bypasses (markup that parses differently the
second time) a non-issue: the markup is read once and copied, never re-parsed. The stylesheet is the one thing written
out as text, and only from rules the host recognised (see "Style").

The host supplies everything a person or a tool relies on, and the artwork supplies none of it:

- **Name and value.** The accessible name is the port's `lv2:name` and the value text is the value with its unit,
  taken from the port. Author text in an `aria-label` is dropped.
- **Label in name.** WCAG 2.5.3 wants the visible label to be part of the accessible name. `data-param-name` makes that
  true by construction. A hand-written `label` whose text is not contained in the port's name is reported to the
  console, since the host cannot fix it.
- **Tab order.** Document order. A `tabindex` is refused, since a positive one reorders focus (WCAG 2.4.3).
- **Focus and size.** The host's own rules give every control a visible focus indicator and a target of at least
  44 CSS pixels, and a `select` a font size of at least 16 pixels, which is what stops iOS zooming the page on focus. They sit outside the author's cascade layer, so a
  stylesheet cannot remove them (see "Style").
- **Help.** A port's `rdfs:comment` says what it does. The host makes it the control's description, said by a screen
  reader on focus, and shows it on a help line that follows the pointer and the focus, as the generated panel does
  (WCAG 1.4.13: Escape puts it away, and it stays while the pointer is over it). The author writes none of this. An
  element with `data-param-help` marks where the line goes, so a layout can place it; without one, the host draws the
  line after the skin. The line is hidden from assistive technology, since the controls carry the words already.
- **Operations.** Each gesture becomes the same operation the generated panel issues (contract section 9.3), so undo,
  automation recording and the WebMCP surface see a skin and a panel identically.
- **Echo.** A control shows the value the host applied, never the one it asked for (messaging.md section 2.3).

## What the markup may contain

| Allowed | Notes |
|---|---|
| `section`, `div`, `span`, `header`, `footer`, `p`, `h1` to `h6`, `ul`, `ol`, `li`, `fieldset`, `legend` | Structure |
| `label`, `output` | `for` must name an `id` in the same file |
| `input` of type `range` or `checkbox`, and `select` | Only with `data-param`. No `option` is accepted: the host makes them |
| `button` | Only with `data-param`, and only for a trigger port (`pprops:trigger`, contract section 5.6): a click presses it. The host makes it `type="button"`, and fills in the port's name where the button has no text. Where the host has no way to press, the button is taken out and the port is left to the generated controls |
| `svg` | Refused in this version (see "Open questions") |
| `style` | At most one, parsed as described under "Style" |
| `class`, `id`, `lang`, `title`, `aria-hidden`, `data-param`, `data-param-name`, `data-param-text`, `data-param-help` | Everything else is dropped |

Refused, and the whole skin with it: `script`, `link`, `meta`, `base`, `iframe`, `object`, `embed`, `img`, `picture`,
`video`, `audio`, `canvas`, `form`, a `button` with no `data-param`, `a`, `template`, `slot`, `noscript`, `math`, any custom element, any
`input` type other than `range` and `checkbox`, any `on*` attribute, any `href`, `src`, `srcset`, `action`, `style`
attribute with a disallowed property, `is`, `contenteditable`, `draggable`, `autofocus`, `accesskey` and
`tabindex`. A refusal names the element and its position in the tree. The host falls back to the generated panel
(contract section 10.2).

Limits, which a host may raise: 256 KiB for the file and 2000 elements.

`id`s are prefixed by the host and every same-file reference (`for`, SVG `href`) is rewritten, so two skins on one page
cannot collide. Inside a shadow root they could not reach the host's ids anyway; the prefix keeps `for` and `use`
working as written.

## Style

The stylesheet is the new surface. The host does not hand the author's text to the browser. It parses the `style` element
with its own parser, checks every rule and declaration, and writes a new sheet from what it
recognised. A rule it does not recognise refuses the skin. The characters a value or a selector may hold are limited too:
no quote, no backslash and no `!`, so there is no string to hide `url(` in, no escape to spell it with, and no
`!important` to put an author declaration above the host's own, which in a lower cascade layer it otherwise would.

**Scope.** The skin lives in a shadow root, so its selectors cannot match anything in the host. The host sets
`contain: layout paint style` and `isolation: isolate` on the root, so nothing the skin draws can overflow the box the
host gave it or sit over the host's own controls.

**Rules allowed.** Style rules, and `@container` and `@media` with width and height conditions only. Prefer
`@container`: a panel sits in a column of a rack, narrower than the window, and `@media` measures the window. The host
sets `container-type: inline-size` on the skin's root, so a skin's `@container` rules query the box it was given.
`container-type` is otherwise allowed only with the value `inline-size`. All of it must sit
inside `@layer skin`, and the host's own rules are unlayered, which makes them win over any layered declaration
regardless of selector weight. A skin cannot therefore out-specify the focus ring or the 44 pixel minimum.

**Rules refused.** `@import`, `@font-face`, `@keyframes`, `@property`, `@namespace`, `@supports` and every other at-rule.

**Selectors allowed.** Type, class and `#id` selectors, descendant and child combinators, the attribute selector
`[data-param]` family, and the pseudo-classes `:hover`, `:focus-visible`, `:checked` and `:first-child`. A selector may
have at most four compound parts. `:has`, `:not`, `:is`, `:where`, `:visited`, `:target` and every pseudo-element are
refused: `:has` and `:visited` are the two that let a stylesheet learn things about the page, and the rest are not
needed.

**Properties allowed.** Layout (`display` limited to `block`, `inline`, `inline-block`, `flex`, `grid` and `contents`;
`position` limited to `static`, `relative` and `absolute`, `z-index` a whole number from 0 to 10,
`flex-*`, `grid-*`, `gap`, `row-gap`, `column-gap`, `align-*`, `justify-*`, `order`, `width`, `height`, `min-*`, `max-*`, `margin`, `padding`,
`box-sizing`, `overflow`), paint (`color`, `background-color`, `accent-color`, `color-scheme`, `border*` except `border-image`,
`border-radius`, `box-shadow` with a blur of at most 16 pixels, `outline` with `outline-style`), and text (`font-family` from the generic families only, `font-size`,
`font-weight`, `font-style`, `line-height`, `letter-spacing`, `text-align`, `text-transform`, `white-space`).

**Properties refused.** `position: fixed` and `sticky` (`absolute` stays allowed, since the containing box clips it), `z-index` above 10, `display: none`, `visibility`, `opacity`, `clip`, `clip-path`, `pointer-events`,
`content`, `filter`, `backdrop-filter`, `transform`, `transition`, `animation`, `cursor`, `resize`, `appearance`,
`-webkit-*` and any custom property. The ones that hide a control or make it unreachable (`display: none`,
`visibility`, `opacity`, `clip`, `pointer-events`) are refused because a skin must not make a port unreachable.

**Values refused.** `url()`, `image-set()`, `attr()`, `env()`, `var()` and `expression()`. No stylesheet can then cause
a request, and no value depends on anything outside the file. Math and layout functions (`min()`, `max()`, `clamp()`,
`calc()`, `repeat()`, `minmax()`) are allowed, and one of them, `min()`, turned out to be needed (see the first step below).

After layout the host measures the skin. If a control has no size, falls outside the root, or the content is wider than
the root and would scroll horizontally, the skin is put away and the generated panel is drawn, and the skin returns when
the width allows. This is the fallback svg-skins.md describes for a cramped drawing, with the check made on the result
rather than on sizes worked out in advance.

## Ports the skin does not bind

As in svg-skins.md. A skin may bind a subset, may not make a port unreachable, and the host draws every unbound port as
the generated panel would, in a group after the skin. A binding to a port the profile does not declare is left out and
reported.

## Threats and what answers them

| Threat | Answer |
|---|---|
| Markup that runs code | Parsed inert, copied from an allowlist, never inserted or serialised |
| A control drawn over the host's own (clickjacking) | Shadow root, `contain: paint`, no `fixed` or `sticky`, `z-index` capped |
| A request out of the page (tracking, data sent in a URL) | No `url()`, `@import`, `@font-face`, `img`, `link`, `a` or `form` |
| Learning about the page or the person | No `:has`, `:visited`, `:target`, no custom fonts, generic families only |
| A control that cannot be reached | No hiding properties, host-owned focus and 44 pixel target, unbound ports always drawn |
| A skin that makes the page slow | Size and element limits, selector depth, no `filter`, bounded `box-shadow` |
| A skin that cannot be told what is wrong | Whole-skin refusal with the element or rule named |

## Validation

`vocabs/shapes.ttl` checks the profile's `jig:skin` node as before, with `jig:mediaType` allowed to be either media
type. There is no cross-file check, since there is one file. The host checks, at load, that every `data-param` names a
port the profile declares and that the control's kind fits the port's shape.

> **Informative.** A builder is best tested in a real browser, over a corpus of hostile skins with one per
> refusal above, each expected to be refused for its stated reason. A DOM without a renderer accepts markup and
> CSS a browser treats differently: the real parser moves a `div` out of a `table`, ends a stylesheet at a stray
> `</style>` and puts an `svg`'s script in the SVG namespace. The same test can mount a built panel in a real
> shadow root and check that an author who shrinks a slider to 1 pixel, sets a select's text to 3 pixels, removes
> the focus ring or throws an element 4000 pixels away is not obeyed.

## Implementation experience (informative)

The first HTML skins were written for instruments of 16, 59 and 75 controls, in Jiggy. What they showed:

- **A controls-only interface needs no code.** A 16-control instrument needed four sections, about 30 lines of
  markup and under 20 of CSS, going from one column to four. A plugin whose interface needs drawing, such as a
  compressor's transfer curve, stays an editor: a plugin is one or the other, because an editor is a frame and a
  skin is not.
- **The allowlists needed `accent-color` and `color-scheme`** (without them a dark skin on native controls looks
  wrong, and a 44 pixel checkbox is a white square on a dark card), **`row-gap`, `column-gap` and `min()`**, which
  stops a card minimum overflowing a narrow panel. They are in the lists above.
- **`@media` is the wrong query.** A panel is narrower than the window, hence `@container`.
- **A skin can overflow at some widths and not at others.** A range input keeps an intrinsic width of about 129
  pixels whatever its column, so a grid that fits at the widths first tried can spill at others. Letting the
  slider shrink (`min-width: 0` and `width: 100%`) cures it. A check that sweeps every width from 200 to 1600
  pixels and measures every drawn element against the box finds it; a check of `scrollWidth` alone did not.
- **A host that redraws its panel on every edit breaks native controls.** Detaching a slider ends the browser's
  drag, so the host has to track the drag on the document itself. And `document.activeElement` names a shadow
  root's host rather than the control inside it, so restoring focus after a redraw has to look through the
  shadow root.
- **Drafting a skin from the profile works.** A 59-control skin drafted mechanically from the port list passed
  every check as written; only the look needed tuning.

## Open questions

- **Inline `svg`.** Worth adding when a plugin wants a drawn meter beside its controls, and not before.
- **Native hosts.** A native host with no web engine ignores `jig:skin`, as the contract permits, so an HTML
  skin changes nothing there. If one embeds a web view, this is a smaller thing to host than a `jig:ui`, since it
  has no script and no messages.
- **Theming.** svg-skins.md draws a skin as authored. `prefers-color-scheme` would be a one-line addition here, and it
  leaks a preference to a stylesheet that cannot send it anywhere, so it is probably safe, but it is not in this version.
- **Whether it earns its cost.** The case is strong for a plugin with many controls in sections and weak for one with
  three, which a generated panel already serves.

Settled by building it: one file and no `skin.ttl`, since the structure and the binding are the same fact in HTML; container
queries, not media queries, since a panel is narrower than the window; and help, which the host supplies.
