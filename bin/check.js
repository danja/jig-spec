// bin/check.js
//
// The repository's own consistency checks, run in CI:
//
//   npm run check
//
// 1. Every examples/reference-*.ttl, and examples/session-project.ttl,
//    validates against vocabs/shapes.ttl.
// 2. Every examples/counterexample-*.ttl fails it, so each shape is known to
//    fire. counterexample-composite-wiring.ttl is the exception: it breaks
//    rules SHACL cannot state (nested-plugins.md section 4), so it must pass
//    the shapes.
// 3. Every relative link in docs/*.md and README.md names a file that exists.
import { readdir, readFile, access } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { dirname, resolve, join } from 'node:path'
import { shapeValidatorFromFile, validateFile } from '../src/validate/files.js'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const PASSES_SHAPES_ON_PURPOSE = new Set(['counterexample-composite-wiring.ttl'])

const failures = []

const validator = await shapeValidatorFromFile(join(root, 'vocabs/shapes.ttl'))
const examples = (await readdir(join(root, 'examples'))).filter(f => f.endsWith('.ttl')).sort()
for (const name of examples) {
  const report = await validateFile(validator, join(root, 'examples', name))
  const counter = name.startsWith('counterexample-') && !PASSES_SHAPES_ON_PURPOSE.has(name)
  if (counter && report.conforms) failures.push(`examples/${name}: validates, but every counterexample must be refused`)
  if (!counter && !report.conforms) failures.push(`examples/${name}: ${report.violations.length} violation(s), but it must validate`)
}

const exists = path => access(path).then(() => true, () => false)
const linkPattern = /\]\(([^)\s]+)\)/g
const documents = [
  ...(await readdir(join(root, 'docs'))).filter(f => f.endsWith('.md')).map(f => join('docs', f)),
  'README.md'
]
for (const doc of documents) {
  const text = await readFile(join(root, doc), 'utf8')
  for (const [, target] of text.matchAll(linkPattern)) {
    if (/^[a-z][a-z0-9+.-]*:/i.test(target) || target.startsWith('#')) continue
    const path = target.split('#')[0]
    if (!(await exists(resolve(root, dirname(doc), path)))) failures.push(`${doc}: link to ${target}, which does not exist`)
  }
}

for (const failure of failures) console.log(failure)
console.log(failures.length ? `${failures.length} problem(s)` : `ok: ${examples.length} examples, ${documents.length} documents`)
process.exit(failures.length ? 1 : 0)
