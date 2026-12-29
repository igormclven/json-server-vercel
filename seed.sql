PRAGMA foreign_keys = ON;

CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'editor', 'member')),
  createdAt TEXT NOT NULL
);

CREATE TABLE categories (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE
);

CREATE TABLE posts (
  id INTEGER PRIMARY KEY,
  userId INTEGER NOT NULL REFERENCES users(id),
  categoryId INTEGER NOT NULL REFERENCES categories(id),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  body TEXT NOT NULL,
  published BOOLEAN NOT NULL DEFAULT 0 CHECK (published IN (0, 1)),
  views INTEGER NOT NULL DEFAULT 0 CHECK (views >= 0),
  createdAt TEXT NOT NULL
);

CREATE TABLE comments (
  id INTEGER PRIMARY KEY,
  postId INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  userId INTEGER NOT NULL REFERENCES users(id),
  body TEXT NOT NULL,
  createdAt TEXT NOT NULL
);

CREATE TABLE products (
  id INTEGER PRIMARY KEY,
  categoryId INTEGER NOT NULL REFERENCES categories(id),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price REAL NOT NULL CHECK (price >= 0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  rating REAL NOT NULL DEFAULT 0 CHECK (rating BETWEEN 0 AND 5),
  tags ARRAY NOT NULL,
  createdAt TEXT NOT NULL
);

CREATE TABLE orders (
  id INTEGER PRIMARY KEY,
  userId INTEGER NOT NULL REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'shipped', 'cancelled')),
  total REAL NOT NULL CHECK (total >= 0),
  createdAt TEXT NOT NULL
);

CREATE TABLE order_items (
  id INTEGER PRIMARY KEY,
  orderId INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  productId INTEGER NOT NULL REFERENCES products(id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unitPrice REAL NOT NULL CHECK (unitPrice >= 0)
);

CREATE INDEX idx_posts_user_id ON posts(userId);
CREATE INDEX idx_posts_category_id ON posts(categoryId);
CREATE INDEX idx_comments_post_id ON comments(postId);
CREATE INDEX idx_products_category_id ON products(categoryId);
CREATE INDEX idx_orders_user_id ON orders(userId);
CREATE INDEX idx_order_items_order_id ON order_items(orderId);

INSERT INTO users (id, name, email, role, createdAt) VALUES
  (1, 'Ada Lovelace', 'ada@example.com', 'admin', '2026-01-05T09:00:00Z'),
  (2, 'Grace Hopper', 'grace@example.com', 'editor', '2026-01-06T10:30:00Z'),
  (3, 'Alan Turing', 'alan@example.com', 'member', '2026-01-07T14:15:00Z'),
  (4, 'Katherine Johnson', 'katherine@example.com', 'member', '2026-01-08T16:45:00Z');

INSERT INTO categories (id, name, slug) VALUES
  (1, 'Engineering', 'engineering'),
  (2, 'Design', 'design'),
  (3, 'Productivity', 'productivity'),
  (4, 'Science', 'science');

INSERT INTO posts (id, userId, categoryId, title, slug, body, published, views, createdAt) VALUES
  (1, 1, 1, 'Getting started with JSON Server v2', 'getting-started-with-json-server-v2', 'JSON Server v2 turns a SQL seed into a typed REST API with Hono and SQLite.', 1, 342, '2026-02-01T08:00:00Z'),
  (2, 2, 2, 'Designing readable mock APIs', 'designing-readable-mock-apis', 'Predictable routes and coherent sample data make frontend work faster.', 1, 218, '2026-02-03T11:30:00Z'),
  (3, 1, 3, 'A practical guide to pagination', 'a-practical-guide-to-pagination', 'Use limit and offset for pages, and X-Total-Count for the full result size.', 1, 167, '2026-02-05T09:20:00Z'),
  (4, 3, 4, 'Why constraints make better demos', 'why-constraints-make-better-demos', 'Foreign keys and checks keep sample data realistic and catch mistakes early.', 1, 143, '2026-02-07T15:10:00Z'),
  (5, 2, 1, 'Type-safe APIs with generated types', 'type-safe-apis-with-generated-types', 'Generate TypeScript resources from the SQL schema and keep them in sync.', 1, 98, '2026-02-09T12:00:00Z'),
  (6, 4, 3, 'Building a tiny commerce backend', 'building-a-tiny-commerce-backend', 'A draft post about products, orders, and relational mock data.', 0, 0, '2026-02-11T17:40:00Z');

INSERT INTO comments (id, postId, userId, body, createdAt) VALUES
  (1, 1, 2, 'The SQL seed workflow is refreshingly simple.', '2026-02-01T09:10:00Z'),
  (2, 1, 3, 'I appreciate the explicit Node version requirement.', '2026-02-01T10:05:00Z'),
  (3, 2, 1, 'Readable routes are a huge win for mock APIs.', '2026-02-03T12:15:00Z'),
  (4, 2, 4, 'The design category is a nice addition.', '2026-02-03T13:20:00Z'),
  (5, 3, 2, 'X-Total-Count makes pagination much easier to reason about.', '2026-02-05T10:30:00Z'),
  (6, 4, 1, 'Constraints turn the seed into living documentation.', '2026-02-07T16:00:00Z'),
  (7, 5, 3, 'Generated types keep the example maintainable.', '2026-02-09T13:45:00Z'),
  (8, 1, 4, 'Looking forward to the commerce example.', '2026-02-10T08:25:00Z');

INSERT INTO products (id, categoryId, name, description, price, stock, rating, tags, createdAt) VALUES
  (1, 1, 'Mechanical Keyboard', 'A compact mechanical keyboard for focused development.', 89.99, 24, 4.8, '["hardware","desk"]', '2026-03-01T09:00:00Z'),
  (2, 1, 'USB-C Hub', 'A seven-port USB-C hub for laptops and desktops.', 49.50, 40, 4.6, '["hardware","accessories"]', '2026-03-02T09:00:00Z'),
  (3, 2, 'Icon Pack', 'A consistent set of outline icons for product interfaces.', 19.99, 100, 4.9, '["assets","icons"]', '2026-03-03T09:00:00Z'),
  (4, 2, 'Notebook', 'A dotted notebook for sketches, notes, and API diagrams.', 12.50, 75, 4.4, '["stationery","design"]', '2026-03-04T09:00:00Z'),
  (5, 3, 'Desk Lamp', 'An adjustable lamp with warm and cool light modes.', 39.00, 18, 4.7, '["home","lighting"]', '2026-03-05T09:00:00Z'),
  (6, 3, 'Task Cards', 'A reusable deck of cards for planning and retrospectives.', 9.99, 120, 4.5, '["planning","team"]', '2026-03-06T09:00:00Z'),
  (7, 4, 'Telescope Kit', 'A beginner telescope kit with a guide to the night sky.', 129.00, 8, 4.8, '["outdoors","astronomy"]', '2026-03-07T09:00:00Z'),
  (8, 4, 'Molecular Model', 'A buildable model of common organic molecules.', 24.75, 30, 4.3, '["education","chemistry"]', '2026-03-08T09:00:00Z');

INSERT INTO orders (id, userId, status, total, createdAt) VALUES
  (1, 1, 'paid', 112.48, '2026-04-01T10:00:00Z'),
  (2, 2, 'shipped', 58.99, '2026-04-02T11:30:00Z'),
  (3, 3, 'pending', 178.50, '2026-04-03T14:15:00Z'),
  (4, 4, 'cancelled', 49.50, '2026-04-04T16:45:00Z');

INSERT INTO order_items (id, orderId, productId, quantity, unitPrice) VALUES
  (1, 1, 1, 1, 89.99),
  (2, 1, 4, 1, 12.50),
  (3, 1, 6, 1, 9.99),
  (4, 2, 3, 1, 19.99),
  (5, 2, 5, 1, 39.00),
  (6, 3, 7, 1, 129.00),
  (7, 3, 8, 2, 24.75),
  (8, 4, 2, 1, 49.50);
