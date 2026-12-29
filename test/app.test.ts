import assert from 'node:assert/strict'
import test from 'node:test'

import app from '../src/app.ts'

type ApiIndex = {
  name: string
  resources: string[]
}

type Post = {
  title: string
  published: boolean
}

type Product = {
  name: string
}

test('GET / redirects to the visual API home', async () => {
  const response = await app.request('/')

  assert.equal(response.status, 302)
  assert.equal(response.headers.get('Location'), '/api/')
})

test('GET /api/health reports status', async () => {
  const response = await app.request('/api/health')

  assert.equal(response.status, 200)
  assert.deepEqual(await response.json(), { status: 'ok' })
})

test('GET /api lists the available resources', async () => {
  const response = await app.request('/api')
  const body = (await response.json()) as ApiIndex

  assert.equal(response.status, 200)
  assert.equal(body.name, 'json-server-vercel')
  assert.deepEqual(body.resources, [
    'categories',
    'comments',
    'order_items',
    'orders',
    'posts',
    'products',
    'users',
  ])
})

test('GET /api/posts returns the seeded posts', async () => {
  const response = await app.request('/api/posts')
  const posts = (await response.json()) as Post[]

  assert.equal(response.status, 200)
  assert.equal(posts.length, 6)
  assert.equal(posts[0].title, 'Getting started with JSON Server v2')
})

test('filters, sorts, and paginates products', async () => {
  const response = await app.request('/api/products?orderBy.price=desc&limit=2&offset=0')
  const products = (await response.json()) as Product[]

  assert.equal(response.status, 200)
  assert.equal(response.headers.get('X-Total-Count'), '8')
  assert.equal(products.length, 2)
  assert.equal(products[0].name, 'Telescope Kit')
  assert.equal(products[1].name, 'Mechanical Keyboard')
})

test('filters posts with a where clause', async () => {
  const response = await app.request('/api/posts?where.published.eq=true')
  const posts = (await response.json()) as Post[]

  assert.equal(response.status, 200)
  assert.equal(posts.length, 5)
  assert.ok(posts.every((post) => post.published))
})

test('returns 404 for an unknown resource', async () => {
  const response = await app.request('/api/unknown')

  assert.equal(response.status, 404)
})

test('returns 404 for an invalid resource id', async () => {
  const response = await app.request('/api/posts/not-a-number')

  assert.equal(response.status, 404)
})

test('rejects write methods with 405', async () => {
  for (const method of ['POST', 'PUT', 'PATCH', 'DELETE']) {
    const response = await app.request('/api/posts/1', { method })

    assert.equal(response.status, 405, method)
    assert.equal(response.headers.get('Allow'), 'GET, HEAD, OPTIONS')
  }
})

test('does not expose legacy routes outside /api', async () => {
  for (const path of ['/posts', '/blog/posts/1/show']) {
    const response = await app.request(path)

    assert.equal(response.status, 404, path)
  }
})

test('answers CORS preflight requests', async () => {
  const response = await app.request('/api/posts', {
    method: 'OPTIONS',
    headers: {
      Origin: 'https://example.com',
      'Access-Control-Request-Method': 'GET',
    },
  })

  assert.equal(response.status, 204)
  assert.match(response.headers.get('Access-Control-Allow-Methods') ?? '', /GET/)
})
