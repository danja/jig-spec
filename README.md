# Jig specification

A **Jig** is a web-native audio plugin identified by a URL. Dereference the URL and you get
the plugin's profile: an RDF description of its ports, the code it runs and what it needs from
a host. A host reads the profile, checks capabilities, verifies every file against the digest
the profile states, and runs the plugin in an `AudioWorklet`, usually with its signal
processing in WebAssembly. There is no registry and no install step: publishing a plugin is
putting files on a web server.

This repository is the **Jig specification**: the normative documents, the vocabulary,
the SHACL shapes that check profiles, and worked examples.

- [Read the specification](https://strandz.it/jig-spec/) · [GitHub Pages mirror](https://danja.github.io/jig-spec/)
- [Open Jiggy](https://strandz.it/jiggy/), a testbed DAW for Jigs · [Source](https://github.com/danja/jiggy)
- [Browse Jig Essentials](https://strandz.it/jig-essentials/), a plugin collection · [Source](https://github.com/danja/jig-essentials)

**Status:** version 0.1.0-draft. The core is implemented and in use, but anything may still
change.

## What is normative

Every document in [docs/](docs/) has a **Status** line saying whether it is normative or
informative. Normative documents use MUST, SHOULD and MAY in the
[RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) sense. Informative documents explain and
never add requirements, and neither do passages marked informative inside a normative document.
Implementations such as Jiggy are separate projects and are mentioned only in informative text.

| Part | Documents | Status |
|---|---|---|
| Core | [Host and plugin contract](docs/host-plugin-contract.md), [Jig profiles](docs/plugin-profiles.md), [Message protocol](docs/messaging.md), [Latency and feedback](docs/latency.md), [Serving the namespace](docs/namespace.md) | Normative. Every conforming host and plugin |
| Optional modules | [Module ABI](docs/module-abi.md), [Bundles](docs/plugin-bundles.md), [Collections](docs/plugin-collections.md), [Nested plugins](docs/nested-plugins.md), [SVG skins](docs/svg-skins.md), [HTML skins](docs/html-skins.md) | Normative where implemented |
| Host application | [Project format](docs/project-format.md) | Normative where implemented. For a DAW built on Jigs, not for plugins |
| Guides | [Plugin authors](docs/for-plugin-authors.md), [Host developers](docs/for-hosts.md), [JUCE developers](docs/for-juce-developers.md), [Editor bridge](docs/plugin-ui.md), [Agent surface](docs/webmcp.md), [Web Audio Modules](docs/wam.md) | Informative |
| Vocabulary | [`vocabs/jigdaw.ttl`](vocabs/jigdaw.ttl), [`vocabs/shapes.ttl`](vocabs/shapes.ttl) | Normative, machine-readable |

The [contract](docs/host-plugin-contract.md) is the root document and governs where others
disagree with it. Its section 13 says what conformance means for a host and for a plugin, and
which optional modules add conformance of their own.
The [documentation index](docs/index.md) has the full map and a reading order for each kind of
reader.

## Where to start

- **Writing a plugin:** [Building and publishing a plugin](docs/for-plugin-authors.md), then copy
  [`examples/reference-profile.ttl`](examples/reference-profile.ttl).
- **Writing a host:** [Loading plugins in your own host](docs/for-hosts.md), then the contract.
- **Using Jigs:** open [Jiggy](https://strandz.it/jiggy/) and load a plugin by its URL.

## Checking your work

With Node.js 20.11 or later:

```sh
npm ci
npm run validate -- examples/reference-profile.ttl
```

`validate` checks any Turtle document against `vocabs/shapes.ttl`: a plugin profile, a
composite, a collection, a provenance record or a project. It exits non-zero on a violation and
prints the focus node, the path and the message for each result. Pass `--shapes FILE` to use other shapes.

[`examples/`](examples/) holds a `reference-*.ttl` that conforms and a `counterexample-*.ttl`
that breaks each constraint once, for each kind of document. A counterexample that validates
means a shape is not firing. The one exception is `counterexample-composite-wiring.ttl`, which
passes the shapes on purpose: it breaks the rules that need a reader rather than SHACL
([nested-plugins.md](docs/nested-plugins.md) section 4).

`npm run check-wasm-abi -- plugin.wasm` checks a compiled module that declares `jig:abi`: that it
has no imports and that nothing reachable from the ABI grows memory
([module-abi.md](docs/module-abi.md)).

`npm run check` is what CI runs on this repository: every reference example must validate, every
counterexample must be refused, and every relative link in the docs must resolve.

The other tools named in the guides, for building, bundling, pinning and rendering plugins
(`bin/bundle.js`, `bin/pin.js`, `npm run check-plugin` and others), live in
[Jiggy](https://github.com/danja/jiggy), not here.

## Building the site

```sh
npm run build:docs
```

This renders `docs/*.md` to a static site in `docs-site/`. A GitHub Actions workflow runs
`npm run check`, then builds the site and deploys it to GitHub Pages on every push to `main`. The
[deployment runbook](https://github.com/danja/jiggy/blob/main/docs/deployment.md) covers the
strandz.it mirror.

## Repository layout

| Path | Contents |
|---|---|
| `docs/` | The specification and guides, as Markdown |
| `vocabs/` | The `jig:` vocabulary and the SHACL shapes |
| `examples/` | Reference documents and counterexamples |
| `src/` | The validator and the RDF reading it needs |
| `bin/` | `validate.js`, `check-wasm-abi.js`, `check.js` and the site builder |

## License

Apache 2.0. See [LICENSE](LICENSE).
