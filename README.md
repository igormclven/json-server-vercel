# JSON Server Vercel

A read-only, type-safe [JSON Server](https://github.com/typicode/json-server) v2 template for [Vercel](https://vercel.com). It uses Hono, SQLite in memory, Node.js 26, pnpm, and TypeScript.

> JSON Server 2 is currently a release candidate. The dependency is pinned to `2.0.0-rc.3` so the template remains reproducible.

## Features

- API served under `/api`, with `/` redirecting to the visual home at `/api/`.
- Blog and commerce sample data with relationships and constraints.
- Generated TypeScript resource types.
- Filtering, sorting, pagination, and CORS provided by JSON Server.
- Write methods blocked with `405 Method Not Allowed`.
- Local development server and automated tests.

## Requirements

- Node.js `26.15.1` (see `.nvmrc`).
- pnpm `12.31.0` (see `packageManager` in `package.json`).

## Local development

```bash
pnpm install
pnpm dev
```

The visual home runs at `http://localhost:3000/` and redirects to `http://localhost:3000/api/`. The API index is available at `http://localhost:3000/api`.

```bash
curl http://localhost:3000/api/health
curl http://localhost:3000/api/posts
curl 'http://localhost:3000/api/products?orderBy.price=desc&limit=2&offset=0'
```

## Scripts

| Command | Purpose |
| --- | --- |
| `pnpm dev` | Start the local API with watch mode. |
| `pnpm start` | Start the local API. |
| `pnpm lint` | Lint TypeScript and scripts. |
| `pnpm types:generate` | Regenerate `src/db.types.ts` from `seed.sql`. |
| `pnpm types:check` | Fail if generated types are out of date. |
| `pnpm typecheck` | Run TypeScript without emitting files. |
| `pnpm test` | Run the Node.js test suite. |
| `pnpm check` | Run lint, type checks, tests, and dependency audit. |

## API

### Service endpoints

```http
GET /api
GET /api/health
```

`GET /api` returns the template name, version, and available resources. `GET /api/health` returns `{ "status": "ok" }`.

`GET /` redirects to `/api/`, where JSON Server renders its visual resource homepage.

### Resources

```http
GET /api/:resource
GET /api/:resource/:id
```

Resources: `users`, `categories`, `posts`, `comments`, `products`, `orders`, and `order_items`.

### Queries

JSON Server v2 uses `where`, `orderBy`, `limit`, and `offset`:

```http
GET /api/posts?where.published.eq=true
GET /api/products?where.price.gte=20&orderBy.price=desc&limit=4&offset=0
GET /api/orders?where.status.eq=paid
```

Paginated list responses include `X-Total-Count` with the total number of matching rows.

### Read-only policy

Only `GET`, `HEAD`, and `OPTIONS` are exposed. `POST`, `PUT`, `PATCH`, and `DELETE` return `405` with `Allow: GET, HEAD, OPTIONS`.

The SQL seed is loaded into memory, so each server instance starts from the same deterministic data. This template does not provide authentication or persistent writes.

## Sample data

Edit [`seed.sql`](./seed.sql) to change the schema or seed rows, then regenerate the TypeScript types:

```bash
pnpm types:generate
pnpm types:check
```

The seed includes:

- 4 users and 4 categories.
- 6 posts and 8 comments.
- 8 products with JSON array tags.
- 4 orders and 8 order items.

All names, email addresses, and content are fictional.

## Deploy to Vercel

1. Import this repository into Vercel.
2. Select the repository root as the project root.
3. Keep the framework preset set to **Other**.
4. Deploy.

Vercel detects pnpm from `pnpm-lock.yaml`, uses Node.js 26 from `engines.node`, and includes `seed.sql` in the function through `vercel.json`.

After deployment:

```bash
curl https://<your-project>.vercel.app/api/health
curl https://<your-project>.vercel.app/api/posts
```

## Migration from the previous template

- `db.json` was replaced by `seed.sql`.
- API resources are available only under `/api`; `/` redirects to `/api/`, and legacy root resource routes plus `/blog/.../show` aliases were removed.
- Query parameters now follow JSON Server v2 syntax: `where.<field>.<operator>`, `orderBy`, `limit`, and `offset`.
- Write operations are intentionally disabled for public deployments.

## Credits

- Based on [kitloong/json-server-vercel](https://github.com/kitloong/json-server-vercel).
- Powered by [typicode/json-server](https://github.com/typicode/json-server) and [Vercel](https://vercel.com).

## License

MIT. See [`LICENSE`](./LICENSE) and [`NOTICE`](./NOTICE).
