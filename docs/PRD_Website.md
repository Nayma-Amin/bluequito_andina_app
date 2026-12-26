# Andina Website: Product Requirements Document (PRD)

| | |
|---|---|
| **Client** | Andina Natural (Fiverr: bluequito) |
| **Order** | Second order, accepted December 25, 2026 |
| **Price** | $580 USD, website and its integration with the app and admin panel |
| **Delivery** | 25 days, about January 19, 2027 **(to confirm on the order page)** |
| **Revisions and support** | **(to confirm in the full offer text)** |
| **Related order** | #FO4235BBC1A06, app and admin panel, $420, due January 5, 2027 |
| **Version** | 1.1, December 26, 2026 |

Items marked **(to confirm)** are working choices until the client or team lead answers. They are collected in section 10.

## 1. Overview

A new Spanish-language online store for customers in Ecuador. It shares one backend and one admin panel with the Andina app, so products, stock, customers and orders are managed once.

### Goals

- A customer can find a product, pay and follow the order from a computer or phone.
- The same account works on the website and in the app.
- Andina manages both from one place.
- Coffee has its own section.

## 2. User roles

| Role | Uses | Can do |
|---|---|---|
| Visitor | Website | Browse, search, use the cart, contact Andina on WhatsApp |
| Customer | Website and app | Everything above, plus pay, follow orders and manage their account |
| Admin | Shared admin panel | Manage products, categories, stock, orders, customers, banners, offers and notifications |

## 3. Pages

| # | Page | Shows | Done when |
|---|---|---|---|
| 1 | Inicio | Main banner, featured products, coffee, payment and delivery information | Banners and featured products come from the admin panel |
| 2 | Tienda | Search, filters, sorting, products | Category, price, availability and offer filters work together; no results shows a helpful message |
| 3 | Producto | Photos, name, size, price, description, directions, ingredients, quantity | The chosen quantity goes to the cart; an out-of-stock product cannot be added; an offer shows the old and new price |
| 4 | Café | Coffee products, ground or whole bean | Only coffee products appear, and the ground and whole bean options filter them |
| 5 | Ofertas | Products with an active offer | Products appear and disappear with the offer set in the panel |
| 6 | Carrito | Products, quantities, delivery, total | Totals update immediately; the cart stays after the page is closed |
| 7 | Pago | Contact, address in Ecuador, card, order summary | A successful payment creates one paid order; a failed payment lets the customer try again |
| 8 | Seguimiento | Status, products, address, total paid | The status matches the admin panel and the app |
| 9 | Mi cuenta | Login, registration, password recovery, orders, details, addresses | An app customer can log in with the same email and see the same orders |
| 10 | Ayuda | Delivery, returns, WhatsApp | The texts are approved by Andina |

### Added as a gesture of goodwill, at no extra cost

| Addition | Shows | Done when |
|---|---|---|
| Eliminar mi cuenta | Option in Mi cuenta, with a confirmation message | The customer confirms and the shared account is deleted, on the website and in the app. What must be kept for past orders is **(to confirm)**. |
| Términos y condiciones | Its own page, linked at the bottom of every page | It shows the final text from Andina |
| Política de privacidad | Its own page, linked at the bottom of every page | It shows the final text from Andina |

## 4. Shared with the app

| Data | Rule |
|---|---|
| Products and prices | One record each. A change in the panel appears in both. |
| Stock | One number. A sale in either place reduces it, and the last unit cannot be sold twice. |
| Customers | One account, same email and password |
| Orders | One list, with the place of purchase: App or Web |
| Statuses | Recibido, En preparación, En camino, Entregado |
| Payments | Same payment company. An order is paid only after the provider confirms it. |

## 5. Changes to the admin panel

| Section | Addition |
|---|---|
| Orders | "App" or "Web" on each order, and a filter for it |
| Products | Show or hide each product in the app and on the website separately |
| Banners and offers | Choose whether a banner appears in the app, on the website or both |
| Customers | List of customers from both |

## 6. Products received

| Client's name | Name on the box | Size | Price |
|---|---|---|---|
| Diabetes | Blood Sugar Support | 60 capsules | $29.99 |
| Sin Estrés | Sin Stress | 60 capsules on the box, 60 tablets on his website **(to confirm)** | $30.00 |
| Corazón Saludable | Heart Support | 90 capsules | $39.99 |
| Cabello | Cebolla, Biotina & Romero | Shampoo 450 ml and treatment 450 ml | $35.00 |
| Huesos | Joint Support | 90 tablets on the box, 90 capsules on his website **(to confirm)** | $35.00 |
| Próstata | Prosta-Sana | 90 capsules | $29.99 |

- Prices are from his current website and must be confirmed for Ecuador.
- **Coffee products are missing.** The three in the design are samples.
- **Health wording:** "Diabetes" and "Próstata" name medical conditions, and his current descriptions mention preventing or treating illness. Payment companies and app stores can reject this. The safer choice is to use the names on the boxes and neutral descriptions that Andina approves.

## 7. Design

- Clear white background, as the client asked.
- Real mountains: "Iliniza von Quilotoa", public domain, Wikimedia Commons. The coffee photo is by Michal Jarmoluk, CC0, Wikimedia Commons.
- Logo with a deeper red `#D61018` and a stronger green `#2E9B34`, close to the logo on his boxes. The client approves the final colors.
- Teal `#18B4C7`, navy `#0C2D69`, pale aqua `#DDF4F7` and yellow `#FEEE00`. Yellow is for main actions only.
- Fonts: Bricolage Grotesque for headings, Work Sans for text.
- Order tracking follows a trail along the mountain ridge, as in the app.
- The app and admin panel need the same logo, white background and mountain photo.

## 8. Quality requirements

- **Devices:** computers, tablets and phones, in current versions of Chrome, Safari, Edge and Firefox.
- **Security:** HTTPS on every page. Card details stay with the payment provider.
- **Speed:** main content visible within about 2.5 seconds on a normal mobile connection.
- **Search engines:** Spanish titles and descriptions, readable addresses and a sitemap.
- **Accessibility:** readable text, labeled fields and full keyboard use.

## 9. Scope

### Included

The 10 pages, the goodwill additions in section 3, the shared data in section 4, the admin panel changes in section 5, testing and installation on the client's server.

### Not in the offer

- Moving customers or past orders from his current store
- Sales in countries other than Ecuador
- Order emails and marketing emails
- Tax invoices, courier integrations and languages other than Spanish

## 10. To confirm

| # | Topic | Working choice |
|---|---|---|
| 1 | Due date, revisions and support | About January 19. Read the full text of the $580 offer. |
| 2 | Messaging | WhatsApp only. The offer discussion mentioned "WhatsApp and customer messaging", so the client should agree in writing. |
| 3 | USA and Ecuador | Ecuador only. The client asked on December 25 whether one app can serve both. It would need separate prices, stock, delivery and payments, and is extra work. |
| 4 | Payment company | Same as the app: Stripe with a US business account if approved, or Payphone, Kushki or Datafast. |
| 5 | Web address | New address or subdomain. His current store stays at andinanatural.com until he decides. |
| 6 | Hosting | ZenexCloud ZenVM 3, bought by the client |
| 7 | Delivery and IVA | One fixed delivery cost ($3.50 is a sample), prices include IVA |
| 8 | Guest checkout | No. Customers log in before paying, as in the app. |
| 9 | Coffee | Products, photos, prices and stock |
| 10 | Technology for the website | Team lead decides, using the app's backend |
| 11 | Terms and privacy texts | Provided by Andina, in Spanish. Sample text until then. |
| 12 | Deleted accounts | Order data that must be kept, and for how long |

## 11. Timeline

| Dates | Work | Result |
|---|---|---|
| Dec 26 to 29 | Plan and design | Shared with the client |
| Dec 30 to Jan 6 | Website pages | Website preview. The app delivery on January 5 falls in this period. |
| Jan 7 to 11 | Connection with the backend and panel | Shared products and orders |
| Jan 12 to 14 | Payments and WhatsApp | Complete purchase flow |
| Jan 15 to 18 | Testing and client changes | Final version |
| Jan 19 | Delivery | Website live or ready to go live |

The client's details are needed by January 4.
