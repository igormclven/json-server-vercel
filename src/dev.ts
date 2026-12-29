import { serve } from '@hono/node-server'

import app from '../api/server.ts'

const port = Number(process.env.PORT ?? 3000)

serve({ fetch: app.fetch, port }, (info) => {
  console.log(`JSON Server template running at http://localhost:${info.port}`)
})
