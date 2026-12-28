import { build } from 'esbuild'
import { resolve, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')

const d = new Date()
const p = (n) => String(n).padStart(2, '0')
const STAMP = `${p(d.getDate())}.${p(d.getMonth() + 1)}.${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())} dev`

await build({
  entryPoints: [resolve(root, 'server/index.ts')],
  bundle: true,
  platform: 'node',
  format: 'esm',
  target: 'node20',
  outfile: resolve(root, 'deploy/server.mjs'),
  minify: false,
  sourcemap: false,
  legalComments: 'none',
  logLevel: 'info',
  // pg опционально требует нативный pg-native — его нет, помечаем внешним
  external: ['pg-native'],
  define: { 'process.env.NODE_ENV': '"production"', __BUILD_ID__: JSON.stringify(STAMP) },
  // в ESM-выходе нет нативного require — даём его для CJS-зависимостей (pg)
  banner: {
    js: 'import { createRequire as __pulseCr } from "node:module"; import { fileURLToPath as __pulseF } from "node:url"; import { dirname as __pulseD } from "node:path"; const require = __pulseCr(import.meta.url); const __filename = __pulseF(import.meta.url); const __dirname = __pulseD(__filename);',
  },
})

console.log(`[build-server] готово: deploy/server.mjs (отметка сборки: ${STAMP})`)
