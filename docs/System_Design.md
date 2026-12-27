# Andina: System Design

| | |
|---|---|
| **Covers** | The mobile app, the admin panel and the backend. The website will use the same backend later. |
| **Based on** | `PRD.md` version 1.4 and `User_journey.md` version 1.1 |
| **Version** | 1.1, December 27, 2026 |

**Cost rule:** everything runs on free tools until the client provides his own server, domain and accounts. This whole setup is for testing. Section 9 shows what changes later.

## 1. Architecture

### Options compared

| Option | Good | Bad |
|---|---|---|
| **A. One API for everything (chosen)** | Already set up. One place for prices, stock and payments. The website can reuse it. | We look after the server |
| B. Firebase | No server to look after | Server code needs its paid plan. The backend would start again from zero. |
| C. API inside the admin panel | One project less | App customers would depend on the panel being online |

### How the parts connect

```
Flutter app ------------------------> API (Express, port 5001) ---> MongoDB Atlas (free)
                                        ^        |
Admin panel in the browser              |        +--> photos: uploads folder
   |                                    |        +--> emails: printed in the terminal
   +--> panel server (Next.js, 3002) ---+        +--> payments: test mode
```

- The app calls the API directly.
- The panel's browser only talks to the panel's own server, which forwards `/api` and `/uploads` to the API. The login stays in a cookie that scripts can't read.
- Only the API reads or writes the database.

### Free tools for now

| Need | During testing | Later, with the client's accounts |
|---|---|---|
| Server | Docker on this Mac | His VPS |
| Database | MongoDB Atlas free plan. It has no backups, so test data only. | His Atlas account, with backups |
| Photos | `uploads` folder of the API | A folder on his VPS, or DigitalOcean Spaces |
| Email | Printed in the API's terminal | His email service |
| Payments | Test payments, no real money | The company he chooses |
| Notices on the phone | List in the app first. Firebase (free) on Android. | iPhone too, with his Apple account |
| Address | `localhost` | His domain with HTTPS |

## 2. Tech stack

| Part | Tools |
|---|---|
| App | Flutter, Riverpod, go_router. To add: an HTTP client and secure storage for the login. |
| Admin panel | Next.js, React, TypeScript, Tailwind |
| Backend | Node 22, Express 5, TypeScript, Prisma 6, Zod |
| Database | MongoDB |
| Tests | Vitest and Supertest in the backend, `flutter test` in the app |

Node runs only inside Docker, never installed on the Mac.

## 3. Theme and colors

Taken from the client's 2026 catalog. Full rules are in `PRD.md` section 6.

| Use | Color |
|---|---|
| Main navy | `#003756` |
| Gold, for main buttons and for text on navy only | `#DDB868` |
| Soft background | `#E8F0F4` |
| Borders | `#CFDCE4` |
| Secondary text | `#44627A` |
| Links | `#0A5B86` |
| Delete and errors | `#B3261E` |

The font is Poppins.

## 4. Database

Prices are stored in cents as whole numbers, so totals never have rounding errors. The API converts them and always sends dollars, such as `33.5`.

```prisma
enum Role {
  customer
  admin
}

enum Channel {
  app
  web
}

enum OrderStatus {
  received
  preparing
  onTheWay
  delivered
}

enum PaymentStatus {
  pending
  paid
  released
}

enum NoticeType {
  order
  offer
}

model User {
  id           String          @id @default(auto()) @map("_id") @db.ObjectId
  role         Role            @default(customer)
  name         String
  email        String          @unique // lowercase
  phone        String          @default("")
  passwordHash String
  street       String          @default("")
  city         String          @default("") // city and province
  notifyOrders Boolean         @default(true)
  notifyOffers Boolean         @default(true)
  createdAt    DateTime        @default(now())
  updatedAt    DateTime        @updatedAt
  sessions     Session[]
  resets       PasswordReset[]
  pushTokens   PushToken[]
  notices      Notice[]
  payments     Payment[]
  orders       Order[]
  cart         Cart?

  @@index([role, createdAt])
  @@map("users")
}

model Session {
  id        String   @id @default(auto()) @map("_id") @db.ObjectId
  userId    String   @db.ObjectId
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  expiresAt DateTime
  createdAt DateTime @default(now())

  @@index([userId])
  @@map("sessions")
}

// The app's 6-digit code, or the panel's link
model PasswordReset {
  id        String   @id @default(auto()) @map("_id") @db.ObjectId
  userId    String   @db.ObjectId
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  hash      String
  attempts  Int      @default(0)
  expiresAt DateTime
  createdAt DateTime @default(now())

  @@index([userId, createdAt])
  @@index([hash])
  @@map("password_resets")
}

model PushToken {
  id       String @id @default(auto()) @map("_id") @db.ObjectId
  userId   String @db.ObjectId
  user     User   @relation(fields: [userId], references: [id], onDelete: Cascade)
  token    String @unique
  platform String

  @@index([userId])
  @@map("push_tokens")
}

model Category {
  id       String    @id @default(auto()) @map("_id") @db.ObjectId
  name     String    @unique
  position Int
  products Product[]

  @@map("categories")
}

model Product {
  id           String   @id @default(auto()) @map("_id") @db.ObjectId
  name         String
  code         String   @default("")
  presentation String
  categoryId   String   @db.ObjectId
  category     Category @relation(fields: [categoryId], references: [id], onDelete: Restrict)
  priceCents   Int
  offerCents   Int?
  finalCents   Int
  stock        Int
  images       String[] // the first is the main one
  description  String   @default("")
  usage        String   @default("")
  ingredients  String   @default("")
  visibleApp   Boolean  @default(true)
  visibleWeb   Boolean  @default(true)
  featured     Boolean  @default(false)
  searchText   String
  createdAt    DateTime @default(now())
  updatedAt    DateTime @updatedAt
  banners      Banner[]

  @@index([categoryId])
  @@index([code])
  @@map("products")
}

model Banner {
  id         String  @id @default(auto()) @map("_id") @db.ObjectId
  title      String
  subtitle   String  @default("")
  productId  String  @db.ObjectId
  product    Product @relation(fields: [productId], references: [id], onDelete: Restrict)
  visibleApp Boolean @default(true)
  visibleWeb Boolean @default(true)
  position   Int

  @@map("banners")
}

type CartItem {
  productId String @db.ObjectId
  quantity  Int
}

model Cart {
  id        String     @id @default(auto()) @map("_id") @db.ObjectId
  userId    String     @unique @db.ObjectId
  user      User       @relation(fields: [userId], references: [id], onDelete: Cascade)
  items     CartItem[]
  updatedAt DateTime   @updatedAt

  @@map("carts")
}

// Copies from the day of purchase
type OrderItem {
  productId    String @db.ObjectId
  name         String
  presentation String
  quantity     Int
  unitCents    Int
}

type Contact {
  name   String
  email  String
  phone  String
  street String
  city   String
}

model Payment {
  id            String        @id @default(auto()) @map("_id") @db.ObjectId
  userId        String?       @db.ObjectId
  user          User?         @relation(fields: [userId], references: [id], onDelete: SetNull)
  status        PaymentStatus @default(pending)
  provider      String
  providerRef   String?
  channel       Channel
  items         OrderItem[]
  contact       Contact?
  deliveryCents Int
  totalCents    Int
  cardLast4     String?
  expiresAt     DateTime
  createdAt     DateTime      @default(now())
  order         Order?

  @@index([status, expiresAt])
  @@index([userId])
  @@index([providerRef])
  @@map("payments")
}

model Order {
  id            String      @id @default(auto()) @map("_id") @db.ObjectId
  number        Int         @unique
  paymentId     String      @unique @db.ObjectId
  payment       Payment     @relation(fields: [paymentId], references: [id], onDelete: Restrict)
  userId        String?     @db.ObjectId // empty after the account is deleted
  user          User?       @relation(fields: [userId], references: [id], onDelete: SetNull)
  channel       Channel
  status        OrderStatus @default(received)
  items         OrderItem[]
  contact       Contact? // removed when the account is deleted
  deliveryCents Int
  totalCents    Int
  receivedAt    DateTime    @default(now())
  preparingAt   DateTime?
  onTheWayAt    DateTime?
  deliveredAt   DateTime?
  cancelledAt   DateTime?

  @@index([userId, receivedAt])
  @@index([status, receivedAt])
  @@index([receivedAt])
  @@map("orders")
}

// One row for each customer, shown behind the bell
model Notice {
  id          String     @id @default(auto()) @map("_id") @db.ObjectId
  userId      String     @db.ObjectId
  user        User       @relation(fields: [userId], references: [id], onDelete: Cascade)
  type        NoticeType
  title       String
  body        String
  orderNumber Int?
  productId   String?    @db.ObjectId
  createdAt   DateTime   @default(now())

  @@index([userId, createdAt])
  @@map("notices")
}

// Offers the admin sent
model OfferNotice {
  id        String   @id @default(auto()) @map("_id") @db.ObjectId
  title     String
  body      String
  productId String?  @db.ObjectId
  createdAt DateTime @default(now())

  @@map("offer_notices")
}

// Only one row, with key "store"
model Settings {
  id            String @id @default(auto()) @map("_id") @db.ObjectId
  key           String @unique @default("store")
  deliveryCents Int
  whatsapp      String @default("")
  terms         String @default("")
  privacy       String @default("")

  @@map("settings")
}

model Counter {
  id    String @id @map("_id") // "order"
  value Int

  @@map("counters")
}
```

### Rules

- **Products are never deleted, only hidden.** Old orders still need them.
- **Orders keep a copy** of the name, price, delivery cost and address from the day of purchase.
- **`finalCents`** is the offer price, or the normal price without an offer. Filters use it.
- **`searchText`** is the name and code in lowercase without accents, so "estres" finds "Estrés".
- **Product code:** may be empty, so the API checks that it isn't repeated. MongoDB's unique rule would allow only one empty code.
- **Empty dates:** in MongoDB, a field that was never set is not the same as `null`. Queries for "not cancelled" must cover both.
- **Order numbers** come from `Counter` and start at 1001.

## 5. API contract

Base address: `/api/v1`. Dates are sent in UTC (ISO 8601) and shown in Ecuador time.

### Format

```json
{ "success": true, "message": "Products retrieved", "meta": { "page": 1, "limit": 20, "total": 48, "totalPages": 3 }, "data": [] }
```

```json
{ "success": false, "code": "OUT_OF_STOCK", "message": "Not enough stock", "errorMessages": [{ "path": "items", "message": "Not enough stock" }] }
```

`meta` is only sent with lists. The app and the panel read `code` and show their own Spanish text.

| Status | Code | When |
|---|---|---|
| 400 | `VALIDATION` | A field is missing or wrong. `errorMessages` says which. |
| 400 | `CODE_INVALID` | The reset code or link is wrong, expired or used |
| 401 | `LOGIN_FAILED` | Wrong email or password, the same answer for both |
| 401 | `SESSION_ENDED` | No login, or it ended |
| 403 | `FORBIDDEN` | A customer calls an admin address |
| 404 | `NOT_FOUND` | It doesn't exist, is hidden, or belongs to someone else |
| 409 | `EMAIL_TAKEN`, `NAME_TAKEN`, `CODE_TAKEN` | Already in use |
| 409 | `OUT_OF_STOCK`, `PRICE_CHANGED`, `CART_EMPTY`, `ADDRESS_MISSING` | The checkout can't start |
| 409 | `ORDER_CLOSED` | The order is cancelled, or delivered and can't be cancelled |
| 429 | `TOO_MANY_REQUESTS` | They must wait |
| 500 | `SERVER_ERROR` | Anything else, without technical details |

### Open to everyone

| Method and address | Send | Get | Journey |
|---|---|---|---|
| POST `/auth/register` | name, phone, email, password | token, user | C1 |
| POST `/auth/login` | email, password | token, user | C2, A1 |
| POST `/auth/forgot-password` | email | The same answer always | C3, A1 |
| POST `/auth/reset-password` | email and code, or link token; new password | Confirmation | C3, A1 |
| GET `/home?channel=app` | | First active banner, featured products | C4 |
| GET `/categories?channel=app` | | Name, number of products, photo of its first product | C4 |
| GET `/products?channel=app` | search, category, maxPrice, available, onOffer, ids, page | List | C4 |
| GET `/products/:id?channel=app` | | One product | C4 |
| GET `/settings` | | Delivery cost, WhatsApp, terms, privacy | C5, C8, C10 |

A product is sent like this:

```json
{ "id": "…", "name": "Corazón Saludable", "code": "P129", "presentation": "90 cápsulas", "category": { "id": "…", "name": "Vitaminas" }, "price": 35, "offerPrice": 28, "stock": 18, "images": ["/uploads/products/….webp"], "description": "…", "usage": "…", "ingredients": "…", "featured": true }
```

`offerPrice` is `null` without an offer. A photo that starts with `/` needs the API's address in front.

### Customer

| Method and address | Send | Get | Journey |
|---|---|---|---|
| POST `/auth/logout` | | Ends this session | C11 |
| GET, PATCH `/me` | name, phone, street, city, notifyOrders, notifyOffers | The user | C10 |
| DELETE `/me` | | Deletes the account. The app asks to confirm first. | C11 |
| GET `/cart` | | Products with today's price and stock, totals | C5 |
| PUT `/cart` | All products and quantities | The cart | C5 |
| POST `/cart/merge` | The visitor's cart | The joined cart | C0 |
| POST `/checkout` | channel, expectedTotal | Payment id, amount, time limit | C6 |
| GET `/checkout/:id` | | pending, paid (with the order), or released | C6 |
| POST `/checkout/:id/test-payment` | approved: true or false | Result. Test mode only. | C6 |
| GET `/orders`, `/orders/:number` | | Only their own | C7 |
| GET `/notifications` | page | Only their own | C9 |
| POST `/push-tokens` | token, platform | Confirmation | C9 |

### Admin

All start with `/admin` and need the admin login.

| Method and address | What it does | Journey |
|---|---|---|
| GET `/dashboard` | Sales by day, orders to prepare, on the way, low stock, latest orders, active banner | A2 |
| GET `/orders`, `/orders/:number` | Filters: search, status or cancelled, channel, page | A3 |
| PATCH `/orders/:number/status` | Changes the status | A3 |
| POST `/orders/:number/cancel` | Cancels and returns the stock | A3b |
| GET, POST `/products`; GET, PATCH `/products/:id` | Includes hidden products and the offer price | A4, A5 |
| POST `/uploads` | One photo: JPG, PNG or WEBP | A4 |
| GET, POST `/categories`; PATCH `/categories/:id` | Adds and renames | A6 |
| PUT `/categories/order`, PUT `/banners/order` | List of ids in the new order | A6, A7 |
| GET, POST `/banners`; GET, PATCH, DELETE `/banners/:id` | Banners | A7 |
| GET, POST `/offers` | Sent notices, and sends a new one | A8 |
| GET `/customers`, `/customers/:id` | With their orders | A9 |
| GET, PUT `/settings` | Store settings | A10 |

### Payment companies

`POST /payments/webhook` will receive the payment company's confirmation, and its signature is checked. It is built once the client chooses the company.

## 6. How the important parts work

### Paying

1. `POST /checkout` checks the address, prices and stock. If `expectedTotal` is no longer right, it answers `PRICE_CHANGED`.
2. In one database transaction it reserves the products and creates a `Payment` that lasts 15 minutes.
3. The customer pays. A rejected card can be tried again until the time ends.
4. When the payment is confirmed, one transaction creates the order, marks the payment as paid and empties the cart. `paymentId` is unique, so a repeated confirmation never creates a second order.
5. If the time ends, the payment is first closed with the payment company, and then the products return to the stock.

If the connection fails, the app asks `GET /checkout/:id` before allowing another try. A new checkout first closes that customer's earlier pending one.

The stock goes down at step 2, slightly before the payment. That is how the last unit is never charged to two people.

**Test payments:** the app sends only "approved" or "rejected", never a card number. The API refuses to start in production with test payments on. Never type a real card in the test app.

### Order status

- Moving forward fills in the dates of the steps in between. Moving back clears the later ones and sends no notice.
- A cancelled order can't change. The stock is returned only once, even if the button is pressed twice.

### Joining carts

If a product is in both carts, the larger quantity is kept, up to the stock. Joining twice gives the same result.

### Notices

- An order change saves a notice for its customer, if they have order notices on.
- An offer saves one for each customer with offers on. Without a product, it opens Home.
- The notice is saved first and then sent to the phone, so a failed send never loses it.

### Deleting an account

Deletes the user, sessions, cart, notices and phone tokens. Name, email, phone and address are removed from past orders. An order still on its way keeps them until it is delivered or cancelled, because andina needs them to deliver it.

### Dashboard week

Monday to Sunday, in Ecuador time. Cancelled orders don't count.

## 7. Authentication and security

- **Login:** one signed token (JWT) linked to a `Session` in the database. Every request checks the session, so logging out or changing the password works immediately.
- **Length:** 90 days for customers, 7 days for the admin.
- **Where it is kept:** the phone's secure storage in the app, and an `httpOnly`, `SameSite=Strict` cookie in the panel.
- **Passwords:** at least 8 characters, stored with bcrypt. A new password ends all sessions.
- **Codes:** 6 digits, 10 minutes, 5 attempts, one new code per minute. The panel's link lasts 30 minutes. Only a hash is stored.
- **Limits:** 300 requests per 15 minutes for each address, and 10 for login and password addresses.
- **Roles:** checked in the API for every admin address, not only hidden in the panel. There is one admin, created from `.env`.
- **Photos:** 5 MB at most. The file content is checked, not only its name.
- **Cards:** never reach our API.

## 8. Environment variables

Real values go only in `.env`, which git ignores.

### Backend

| Variable | Now | Notes |
|---|---|---|
| `NODE_ENV` | `development` | |
| `PORT` | `5001` | |
| `DATABASE_URL` | Atlas free | |
| `CORS_ORIGINS` | Ports 3001 and 3002 | |
| `APP_BASE_URL` | `http://localhost:5001` | |
| `BCRYPT_SALT_ROUNDS` | `10` | |
| `JWT_ACCESS_SECRET` | Random | |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Set | |
| `SMTP_*`, `EMAIL_FROM` | Empty | Empty prints emails in the terminal |
| `DO_SPACES_*` | Empty | Empty saves photos in the folder |
| `CUSTOMER_SESSION_DAYS`, `ADMIN_SESSION_DAYS` | `90`, `7` | **New.** They replace `JWT_ACCESS_EXPIRES_IN`. |
| `ADMIN_PANEL_URL` | `http://localhost:3002` | **New.** Used in the password link. |
| `PAYMENT_PROVIDER` | `test` | **New** |
| `FIREBASE_SERVICE_ACCOUNT` | Empty | **New.** Empty turns off notices on the phone. |

### Admin panel

| Variable | Now |
|---|---|
| `API_URL` | `http://host.docker.internal:5001` |

### App

The API address is given when running it, with `--dart-define=API_URL=…`:

| Device | Address |
|---|---|
| iPhone simulator | `http://localhost:5001` |
| Android emulator | `http://10.0.2.2:5001` |
| Android phone with a cable | `http://localhost:5001`, after `adb reverse tcp:5001 tcp:5001` |

Plain `http` is allowed only in test builds.

## 9. Deployment

### Now

Docker on this Mac, with one command for the backend and one for the panel. Only this computer can open them.

### When the client provides his accounts

1. **Server:** Docker Compose on his VPS with the API and the panel, behind a web server that handles HTTPS.
2. **Domain:** one address for the API and one for the panel.
3. **Database:** his own Atlas account with backups, and access only from his server.
4. **Photos:** a folder on his VPS with backups, or Spaces. The API now requires Spaces in production, so choosing the folder means changing that rule.
5. **Email, payments and Firebase:** his accounts, set in `.env`.
6. **New secrets:** nothing from testing is reused. The test database is not copied.

## 10. Changes needed in the existing code

| Where | Change |
|---|---|
| Backend | Add `code` to errors. Change the admin seed to this schema. Add the new variables. Add a sample product import. |
| App | Notices can be an offer without a product. Categories come from the API instead of a fixed list. Delivery cost comes from the settings. |
| Panel | Replace the sample store with API calls. Protect the pages with the login. |
