# Jig specification

A Jig is a web-native audio plugin identified by a URL. Dereferencing the URL returns the
plugin's profile, an RDF description of its ports, resources and host requirements. A host
reads the profile, checks what the plugin needs, verifies its code against the digests the
profile states, and runs it in an `AudioWorklet`. There is no registry and no install step.

To try Jigs, open [Jiggy](https://strandz.it/jiggy/), a testbed DAW that runs in the browser, or browse
[Jig Essentials](https://strandz.it/jig-essentials/), a collection of plugins.

This specification is version **0.1.0-draft**. It is a working draft and may change.

## Why use Jigs (informative)

- **Code can be verified.** A profile states a digest for each code file, and a host checks the
  files against those digests before running them. An altered file is refused.
- **Publishers can sign their work.** A signature covers the profile, and through its digests every
  file the plugin needs. It shows which key signed the plugin and that nothing has changed since,
  which helps people avoid malicious code. Signing is optional, and a signature does not prove that
  the code is safe: whether to trust the signer remains the user's decision.
- **Plugins are easier to find.** The profile is machine-readable metadata, stating what the plugin
  does, its audio and event ports, its parameters and what it needs from a host. Search tools and
  catalogues can use it without downloading or running the plugin.
- **Operations can be automated.** Software, including AI agents, can read the same metadata to
  select plugins, check that they are compatible, connect them and set their parameters.

Profiles and URLs can also be associated with existing plugins in other formats, as
[Plugin Universe](https://plugin-universe.com) does. In a web-based system the plugin is already
served from a URL, so a Jig makes the profile an integral part of the plugin.

## How to read it

The documents are of two kinds, and each one says which it is in its **Status** line.

- **Normative** documents define conformance. They use MUST, SHOULD and MAY in the
  [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) sense, and an implementation that
  claims conformance follows them.
- **Informative** documents explain, give examples and point at tools. They never add a
  requirement. Where one disagrees with a normative document, the normative document governs.

Inside a normative document, rationale, examples, sections headed "(informative)" and block
quotes that open **Informative** add no requirement either. They may describe what a particular
implementation does; no implementation is part of the specification.

The [host and plugin contract](host-plugin-contract.md) is the root document. Where it and
another document disagree, the contract governs. Where it and the vocabulary disagree, the
vocabulary is the defect.

## Start here

| You are | Read | Then check your work with |
|---|---|---|
| Writing a plugin | [Building and publishing a plugin](for-plugin-authors.md), then [Jig profiles](plugin-profiles.md) | `npm run validate -- profile.ttl` |
| Writing a host | [Loading plugins in your own host](for-hosts.md), then the [contract](host-plugin-contract.md), [messaging](messaging.md) and [latency](latency.md) | `examples/reference-*.ttl` loads, each `examples/counterexample-*.ttl` is refused |
| Porting a JUCE plugin | [Publishing a JUCE plugin's DSP as a Jig](for-juce-developers.md) | as for a plugin |
| Writing a native (non-browser) host | the host reading, then [the portable module ABI](module-abi.md) | plugins that declare `jig:abi` |
| Using Jigs | [Open Jiggy](https://strandz.it/jiggy/), a browser DAW, or [browse Jig Essentials](https://strandz.it/jig-essentials/) | |

## Core specification (normative)

Every conforming host and plugin implements these.

| Document | Defines |
|---|---|
| [Host and plugin contract](host-plugin-contract.md) | Identity, capability negotiation, loading, the real-time rules, parameters, events, transport, state, user interface, errors, security and conformance |
| [Jig profiles](plugin-profiles.md) | The profile format: its three vocabularies, resources, digests and port declarations |
| [Message protocol](messaging.md) | The messages between host and processor, and between host and a plugin's user interface |
| [Latency and feedback](latency.md) | Declaring and reporting latency, compensation, feedback cycles and tails |
| [Serving the namespace](namespace.md) | How the `jig:` vocabulary IRIs dereference |

## Optional modules (normative where implemented)

A host or plugin that does not implement one of these still conforms. One that does follows it.

| Document | Defines |
|---|---|
| [The portable module ABI](module-abi.md) | WebAssembly exports that let a host with no JavaScript engine run a plugin |
| [Plugin bundles](plugin-bundles.md) | A plugin as a single file, its provenance record and signatures |
| [Plugin collections](plugin-collections.md) | A published list of plugins, and how a host opens one |
| [Nested plugins](nested-plugins.md) | Composite plugins made of other plugins |
| [SVG skins](svg-skins.md) | A plugin panel drawn from SVG artwork, with no code |
| [HTML skins](html-skins.md) | A plugin panel laid out by HTML and CSS, with no code |

Foreign plugins, such as Web Audio Modules loaded through an adapter, are defined in contract
section 12 and are also optional.

## Host application formats

These describe a digital audio workstation built on Jigs rather than the plugin format itself.
A plugin never needs them, and a host that only loads plugins need not implement them. The
project format is normative for a host that reads or writes sessions in it. The agent surface is
informative: it describes one host's tools, and the rules for any such surface are in contract
section 9.3.

| Document | Defines |
|---|---|
| [Project format](project-format.md) | A saved session as RDF: tracks, nodes, connections, clips and automation |
| [The agent surface](webmcp.md) | The operations a host exposes to an agent through WebMCP |

## Guides (informative)

| Document | For |
|---|---|
| [Building and publishing a plugin](for-plugin-authors.md) | Plugin authors |
| [Loading plugins in your own host](for-hosts.md) | Host developers |
| [Publishing a JUCE plugin's DSP as a Jig](for-juce-developers.md) | JUCE developers |
| [Building a plugin editor with the bridge](plugin-ui.md) | Authors of a `jig:ui` page |
| [Web Audio Modules](wam.md) | Anyone bridging to or from WAM 2.0 (background) |

## Machine-readable parts

| File | What it is |
|---|---|
| [`vocabs/jigdaw.ttl`](https://github.com/danja/jig-spec/blob/main/vocabs/jigdaw.ttl) | The `jig:` vocabulary, `http://purl.org/stuff/jigdaw/` |
| [`vocabs/shapes.ttl`](https://github.com/danja/jig-spec/blob/main/vocabs/shapes.ttl) | SHACL shapes for profiles, collections, composites, provenance and projects |
| [`examples/`](https://github.com/danja/jig-spec/tree/main/examples) | `reference-*.ttl` files that conform, and `counterexample-*.ttl` files that each break every constraint once |

## Implementations

- [Jiggy](https://github.com/danja/jiggy) is a browser DAW and the format's testbed. It is a separate
  project: where a document mentions it, the passage is informative.
- [Jig Essentials](https://github.com/danja/jig-essentials) is a collection of plugins.
