# Serving the namespace

**Version:** 0.1.0-draft
**Status:** normative for what the namespace serves and how its IRIs are minted. The section
"Current deployment" is informative.

Requirement keywords (MUST, MUST NOT, SHOULD, SHOULD NOT, MAY) are used in the
[RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) sense.

The Jig format's premise is that a significant component is identified by an IRI and that the IRI
dereferences. The vocabulary is a significant component, so the same rule applies to it.
A specification that tells plugin authors to publish dereferenceable IRIs and does not
dereference its own has an argument it has not taken seriously.

## 1. The namespace

The `jig:` namespace is `http://purl.org/stuff/jigdaw/`. It is a slash namespace: each term,
such as `http://purl.org/stuff/jigdaw/module`, is a distinct IRI.

The profile format also uses the transmissions vocabulary, `trn:`, at
`http://purl.org/stuff/transmissions/`, which is published and maintained separately
([plugin-profiles.md](plugin-profiles.md), "Three layers"). This document governs only `jig:`.

## 2. What the namespace must serve

**The namespace IRI** MUST serve the vocabulary, content-negotiated:

| `Accept` | Response |
|---|---|
| `text/turtle` | `vocabs/jigdaw.ttl` |
| `application/ld+json` | the same vocabulary as JSON-LD |
| `text/html` | a page a person can read |

`text/html` is the default when no preference is expressed, so pasting the namespace into a
browser shows something useful rather than downloading a file.

**Each term** MUST resolve. Because each term is a distinct IRI, a server sees the request, and
it MUST answer `303 See Other` to the vocabulary document, following
[Best Practice Recipes for Publishing RDF Vocabularies](https://www.w3.org/TR/swbp-vocab-pub/)
recipe 3.

303 rather than 200 because the term denotes a property or a class, not a document, and
answering 200 would assert that the thing identified is the page returned. A reasoner that
conflates the two starts inferring that a property is a document.

Every response in the chain MUST carry `Access-Control-Allow-Origin`, for the same reason it is
required of a plugin profile (contract section 1.3): a browser fetching it cross-origin cannot
read a response without it.

## 3. Minting

An IRI in the `jig:` vocabulary MUST be minted under `http://purl.org/stuff/jigdaw/` and never
under whatever host currently serves the vocabulary.

The PURL is the identity and the host is an implementation detail. Minting under the serving
domain means that moving the site breaks every IRI ever published, including those written into
other people's project files, which nobody can correct afterwards.

The IRIs are minted on `http:` because that is the identifier. An identifier is not a fetch
instruction, and `http://purl.org/stuff/jigdaw/abi` and `https://purl.org/stuff/jigdaw/abi` are
different IRIs that MUST NOT be used interchangeably in data.

## 4. Dereferencing from a browser

`purl.org` does not send `Access-Control-Allow-Origin` on its plain `http:` redirect, and a CORS
request must pass the check on every response in a redirect chain, not only the last. From a
page served over `https:`, an `http:` request is also mixed content and never leaves the
browser. So a browser-based consumer MUST dereference the `https:` form,
`https://purl.org/stuff/jigdaw/`, while still writing the `http:` form in data.

An author who dereferences the `http:` IRI from a web page gets a network error and could
reasonably conclude the vocabulary is broken. It is not; the opening hop is not one this
specification controls.

## 5. Plugin IRIs are not namespace IRIs

The vocabulary and the plugins are served from different places on purpose. A vocabulary IRI is
a name that outlives any application, so it sits behind a PURL. A plugin IRI is a retrieval
address as well as a name: it has to resolve to the code, and a PURL in front of it would add a
redirect to every fetch of every resource for no gain. A plugin author therefore mints plugin
IRIs on a host they control, and mirrors keep that identity while serving the bytes from
elsewhere (contract section 1.5).

## Current deployment (informative)

Measured on 2026-09-17, following redirects as a browser does:

| Hop | Status | `Access-Control-Allow-Origin` |
|---|---|---|
| `http://purl.org/stuff/jigdaw/` | 302 | absent |
| `https://purl.org/stuff/jigdaw/` | 307 | `*` |
| `https://purl.archive.org/stuff/jigdaw/` | 302 | `*` |
| `https://hyperdata.it/xmlns/jigdaw/` | 200 | `*` |

A wildcard PURL rule maps `purl.org/stuff/<name>` to `hyperdata.it/xmlns/<name>`, so the
vocabulary is served at `https://hyperdata.it/xmlns/jigdaw/` with no PURL administration. The
`trn:` namespace has been served the same way since 2026-09-18, with a 303 from every term. The
server configuration lives with the reference implementation, not in this repository.
