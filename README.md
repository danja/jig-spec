# Jig specification

JigDAW defines web-native audio plugins, called Jigs. The [host and plugin contract](docs/host-plugin-contract.md)
is normative. The [documentation index](docs/index.md) links to the rest of the format and the developer guides.
The vocabulary and SHACL shapes are in [vocabs/](vocabs/).

With Node.js 20.11 or later:

```sh
npm ci
npm run validate -- examples/reference-profile.ttl
npm run build:docs
```

The build writes a static site to `docs-site/`. [Jiggy](https://github.com/danja/jiggy) is the browser DAW.
[Jig Essentials](https://github.com/danja/jig-essentials) publishes the essential plugins.

Apache 2.0. See [LICENSE](LICENSE).
