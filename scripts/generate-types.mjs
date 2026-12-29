import { spawnSync } from 'node:child_process'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = fileURLToPath(new URL('..', import.meta.url))
const cli = join(root, 'node_modules', 'json-server', 'dist', 'bin.js')
const output = join(root, 'src', 'db.types.ts')
const check = process.argv.includes('--check')

const result = spawnSync(process.execPath, [cli, 'types', 'seed.sql'], {
  cwd: root,
  encoding: 'utf8',
})

if (result.error) throw result.error
if (result.status !== 0) {
  process.stderr.write(result.stderr)
  process.exit(result.status ?? 1)
}

if (check) {
  const current = readFileSync(output, 'utf8')
  if (current !== result.stdout) {
    console.error('src/db.types.ts is out of date. Run pnpm types:generate.')
    process.exit(1)
  }
  console.log('Types are up to date.')
} else {
  mkdirSync(dirname(output), { recursive: true })
  writeFileSync(output, result.stdout)
  console.log('Generated src/db.types.ts.')
}
