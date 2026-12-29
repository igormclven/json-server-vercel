import { fileURLToPath } from 'node:url'

import { Hono } from 'hono'
import { mount } from 'hono/mount'
import { createApp } from 'json-server'

import type { Resources } from './db.types.ts'

const seedPath = fileURLToPath(new URL('../seed.sql', import.meta.url))
const { app: jsonServerApp, store } = createApp<Resources>(seedPath)

const app = new Hono()
const readOnlyMethods = new Set(['GET', 'HEAD', 'OPTIONS'])

app.get('/', (c) => c.redirect('/api/'))

app.get('/api/health', (c) => c.json({ status: 'ok' }))

app.get('/api', (c) =>
  c.json({
    name: 'json-server-vercel',
    version: '1.0.0',
    resources: store.resources(),
  }),
)

app.use('*', async (c, next) => {
  const isApiRoute = c.req.path === '/api' || c.req.path.startsWith('/api/')

  if (isApiRoute && !readOnlyMethods.has(c.req.method)) {
    return c.text('Method not allowed', 405, { Allow: 'GET, HEAD, OPTIONS' })
  }

  await next()
})

app.all('/api/*', mount(jsonServerApp.fetch))
app.notFound((c) => c.json({ error: 'Not found' }, 404))

export default app
