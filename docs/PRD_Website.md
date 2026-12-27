# Andina Website: Product Requirements Document (PRD)

| | |
|---|---|
| **Client** | Andina Natural (Fiverr: bluequito) |
| **Order** | Second order, accepted December 25, 2026 |
| **Price** | $580 USD, website and its integration with the app and admin panel |
| **Delivery** | 25 days, about January 19, 2027 **(to confirm on the order page)** |
| **Revisions and support** | **(to confirm in the full offer text)** |
| **Related order** | #FO4235BBC1A06, app and admin panel, $420, due January 5, 2027 |
| **Version** | 1.3, December 27, 2026 |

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
| 3 | Producto | Photos, name, code, size, price, description, directions, ingredients, quantity | The chosen quantity goes to the cart; an out-of-stock product cannot be added; an offer shows the old and new price |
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
| Statuses | Recibido, En preparación, En camino, Entregado, and Cancelado |
| Payments | Same payment company. An order is paid only after the provider confirms it. |

## 5. Changes to the admin panel

| Section | Addition |
|---|---|
| Orders | "App" or "Web" on each order, and a filter for it |
| Products | Show or hide each product in the app and on the website separately |
| Banners and offers | Choose whether a banner appears in the app, on the website or both |
| Customers | List of customers from both |

## 6. Products received

The 2026 catalog has 48 products with photo, code, use and price. It replaces the six products sent before. These are used in the design:

| Code | Product | Size | Price |
|---|---|---|---|
| P101 | Diabetes | 60 capsules | $30.00 |
| P032 | Estrés y Ansiedad | 60 capsules | $30.00 |
| P129 | Corazón Saludable | 90 capsules | $35.00 |
| C501 | Set Cebolla, Biotina y Romero | Shampoo 450 ml and conditioner 450 ml | $35.00 |
| P139 | Ligamentos Fuertes | 90 tablets on the box, 90 capsules in the table **(to confirm)** | $30.00 |
| H158 | Prosta Sana | 90 capsules | $30.00 |
| V159 | Super Energy | 90 tablets | $35.00 |
| V535 | Triple Magnesio | 120 capsules | $30.00 |
| V103 | Coral Calcium | 60 capsules | $30.00 |

Ten products show two prices in the catalog **(to confirm)**:

| Code | Product | Table of contents | Product page |
|---|---|---|---|
| O301 | Aceite de Orégano 4000 mg | $30.00 | $25.00 |
| O302 | Aceite de Orégano 2.03 oz | $35.00 | $25.00 |
| H104 | Garlic & Parsley | $30.00 | $25.00 |
| H230 | Bedtime Weight Loss | $30.00 | $25.00 |
| H231 | Graviola Leaf | $30.00 | $25.00 |
| H232 | Thyroid Support | $30.00 | $19.00 |
| H233 | Moringa Complex | $30.00 | $25.00 |
| H234 | Circulation Support | $30.00 | $19.00 |
| V102 | E-400 | $30.00 | $25.00 |
| V304 | C-1000 Complex | $30.00 | $25.00 |

- H233 and H234 also appear on other pages at $30.00.
- **Coffee is not in the catalog.** The three products in the design are samples.
- **Health wording:** to be discussed when we prepare publishing.

## 7. Design

- **Source:** the client's 2026 catalog (32 pages), received December 27, 2026. He asked for its cover picture and concept in the app and on the website. The admin panel uses the same style.
- **Colors:** navy `#003756`, gold `#DDB868`, white, and pale navy `#E8F0F4` for soft backgrounds. Red is kept for the logo and for deleting. Gold text is used on navy only, because it is hard to read on white.
- **Cover photo:** the mountains and lake from the catalog. The copy inside the PDF is 956 x 1350 pixels, so the original file is needed for wide screens.
- **Gold curve:** the photo ends in the hanging gold curve from the cover. On order tracking, the curve shows the progress of the order.
- **Logo ribbon:** the logo sits on a white ribbon that hangs from the top.
- **Price label:** the slanted label from the catalog, with the code in gold and the price in navy.
- **Buttons:** gold with navy text for main actions.
- **Font:** Poppins.
- **Coffee photo:** by Michal Jarmoluk, CC0, Wikimedia Commons.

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
| 13 | Prices | The correct price for the 10 products in section 6 |
| 14 | Cover photo | Original image file from his designer, for wide screens |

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
