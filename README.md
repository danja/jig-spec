# Jig specification

JigDAW defines web-native audio plugins, called Jigs. The [host and plugin contract](docs/host-plugin-contract.md)
is normative. The [documentation index](docs/index.md) links to the rest of the format and the developer guides.
The vocabulary and SHACL shapes are in [vocabs/](vocabs/).

- [Read the specification](https://strandz.it/jig-spec/) · [GitHub Pages](https://danja.github.io/jig-spec/)
- [Open Jiggy](https://strandz.it/jiggy/) · [Source](https://github.com/danja/jiggy)
- [Browse Jig Essentials](https://strandz.it/jig-essentials/) · [Source](https://github.com/danja/jig-essentials)

With Node.js 20.11 or later:

```sh
npm ci
npm run validate -- examples/reference-profile.ttl
npm run build:docs
```

The build writes a static site to `docs-site/`. See the [deployment runbook](https://github.com/danja/jiggy/blob/main/docs/deployment.md)
for the strandz.it mirror.

Apache 2.0. See [LICENSE](LICENSE).
