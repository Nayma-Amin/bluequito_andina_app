# Andina Mobile App: Product Requirements Document (PRD)

| | |
|---|---|
| **Client** | Andina Natural (andinanatural.com) |
| **Order** | #FO4235BBC1A06 |
| **Price** | $420 USD, app and admin panel |
| **Order started** | December 21, 2026 |
| **Delivery date** | January 5, 2027 |
| **Revisions** | Unlimited, as stated in the order |
| **Support** | 60 days after delivery |
| **Version** | 1.4, December 27, 2026 |

Items marked **(to confirm)** are working choices until the client answers. They are collected in section 9.

## 1. Overview

Andina sells vitamins, herbal supplements, oils, wellness products and coffee. This project is a Spanish-language shopping app for customers in Ecuador, plus an admin panel where Andina runs the shop.

### Goals

- A customer in Ecuador can find a product, pay for it and follow the order without help.
- Andina can manage products, orders and offers without a developer.
- Coffee has its own section next to vitamins and supplements.

## 2. User roles

| Role | Uses | Can do |
|---|---|---|
| Visitor | Mobile app, without an account | Browse, search, use the cart, contact Andina on WhatsApp |
| Customer | Mobile app | Everything a visitor can do, plus pay, follow orders and manage their account |
| Admin | Admin panel in a web browser | Manage products, categories, stock, orders, customers, banners, offers, notifications and store settings |

## 3. Mobile app

### Screen 1. Welcome, login and registration

- **Shows:** logo, "Ingresar" and "Crear cuenta" tabs, form, and an option to continue without an account.
- **Without an account:** people can browse and fill the cart. The app asks them to log in or register when they go to pay, or open orders or the profile, and keeps their cart.
- **Fields:** login uses email and password. Registration adds full name and phone.
- **Done when:** a new customer can register; an existing customer can log in; a forgotten password can be reset with a 6-digit code sent by email, on a screen that asks for the code and the new password; wrong details show a clear message in Spanish.

### Screen 2. Home

- **Shows:** greeting, search, offer banner, featured products.
- **Done when:** banners, offers and featured products come from the admin panel, where the admin marks each featured product; tapping one opens the right page; search opens the product list.

### Screen 3. Categories

- **Shows:** Vitaminas, Hierbas, Aceites, Bienestar and Café, with the number of products in each.
- **Done when:** each category opens its own product list.

### Screen 4. Product list with search and filters

- **Shows:** search box, filters, product cards with photo, name and price label.
- **Filters:** category, price, available now, on offer.
- **Done when:** search and filters work together; the number of results is correct; an empty result shows a helpful message.

### Screen 5. Product detail

- **Shows:** photos, name, presentation, product code, price, description, quantity, WhatsApp button.
- **Done when:** the customer can swipe between the photos when there are several; the chosen quantity is added to the cart; an out-of-stock product cannot be added; an offer shows the old and new price.

### Screen 6. Cart

- **Shows:** products, quantities, subtotal, delivery cost, total.
- **Done when:** quantities can be changed and products removed; totals update immediately; an empty cart leads back to the products.

### Screen 7. Checkout

- **Shows:** delivery address, payment by card, order summary.
- **Card:** it is entered for each order in the payment company's form. Cards are not saved.
- **Done when:** an address in Ecuador is required; the full total is shown before payment; a successful payment creates one order; a failed payment creates no paid order and lets the customer try again.

### Screen 8. Order confirmation and status

- **Shows:** order number, current status, products, address, total paid, WhatsApp help.
- **Statuses:** Recibido, En preparación, En camino, Entregado. A cancelled order shows "Cancelado".
- **Done when:** the status in the app matches the status set in the admin panel.

### Screen 9. Order history

- **Shows:** all of the customer's orders with date, status, products and total.
- **Done when:** each order opens its status page; a customer sees only their own orders.

### Screen 10. Profile and settings

- **Shows:** personal details, one delivery address, notification settings, WhatsApp help, terms and conditions, privacy policy, log out, delete account.
- **Done when:** the customer can edit their details and address, turn notifications on or off, log out, and delete their account.
- **Delete account:** the app asks the customer to confirm. The backend then deletes the account, which is shared with the website. Past orders are kept without the customer's contact details.

### Screen 11. Notifications

Added on December 26, 2026 as a gesture of goodwill, at no extra cost. It is not one of the 10 screens in the client's order.

- **Opens from:** the bell on Home.
- **Shows:** order updates and offers, newest first, with title, short text and date. The frontend uses sample messages for now.
- **Done when:** the backend saves each customer's notifications; a customer sees only their own; an order update opens that order; an offer opens its product; an empty list shows "No tienes avisos nuevos".

### Terms and conditions, and privacy policy

Added on December 26, 2026 as a gesture of goodwill, at no extra cost.

- **Opens from:** the profile.
- **Shows:** one page for each text, in Spanish. The frontend uses sample text for now.
- **Done when:** both pages show the final texts from Andina.

## 4. Features across the app

| Feature | Done when |
|---|---|
| Payments | A customer pays by card inside the app. The order is marked paid only after the payment provider confirms it. |
| Push notifications | Customers are notified when an order status changes. Andina can send special offers. Both also appear on the Notifications screen. |
| WhatsApp | A button opens a WhatsApp chat with Andina's business number. **(to confirm)** |
| Offers | An offer price set in the admin panel appears on Home, in the product and in the cart. |
| Language and currency | All app text is in Spanish and all prices are in US dollars. |

**Note on messaging:** the order says "WhatsApp and in-app messaging". This PRD covers messaging through WhatsApp only. The client must agree to this before the scope is final.

## 5. Admin panel

Included in the $420. In Spanish, opened in a web browser, with one admin login.

| Section | Done when the admin can |
|---|---|
| Login | Enter securely. Nobody else can. |
| Dashboard | See this week's sales, orders to prepare, orders on the way, low stock and the active banner. |
| Products | Add, edit, hide and feature products, with code, photos, description, price, offer price and stock. |
| Categories | Add, rename and order categories. |
| Orders | See products, customer, address and payment status, change the order status, and cancel an order. Cancelling returns the products to stock. Refunds are made on the payment company's page. |
| Customers | Search customers and see their contact details and orders. |
| Banners and offers | Choose what appears on the Home screen. |
| Notifications | Write and send an offer to customers. |
| Settings (Configuración) | Change the delivery cost, the WhatsApp number, and the terms and privacy texts. |

## 6. Design

- **Source:** the client's 2026 catalog (32 pages), received December 27, 2026. He asked for its cover picture and concept in the app and on the website. The admin panel uses the same style.
- **Colors:** navy `#003756`, gold `#DDB868`, white, and pale navy `#E8F0F4` for soft backgrounds. Red is kept for the logo and for deleting. Gold text is used on navy only, because it is hard to read on white.
- **Cover photo:** the mountains and lake from the catalog. The copy inside the PDF is 956 x 1350 pixels, so the original file is needed for wide screens.
- **Gold curve:** the photo ends in the hanging gold curve from the cover. On order tracking, the curve shows the progress of the order.
- **Logo ribbon:** the logo sits on a white ribbon that hangs from the top.
- **Price label:** the slanted label from the catalog, with the code in gold and the price in navy.
- **Buttons:** gold with navy text for main actions.
- **Font:** Poppins.
- **Cart and Checkout:** same layout as before, with the new colors and font.

## 7. Quality requirements

- **Platforms:** Android and iPhone. **(to confirm)**
- **Security:** card details are handled by the payment provider and never stored by Andina. Data travels over encrypted connections.
- **Reliability:** if the connection fails, the app shows a clear message and a way to try again.
- **Usability:** readable text, large buttons and clear Spanish.

## 8. Scope and costs

### Included in the $420

The 10 app screens in the order, the features in section 4, the admin panel in section 5, the backend that connects them, testing, unlimited revisions and 60 days of support.

### Added as a gesture of goodwill, at no extra cost

The Notifications screen, delete account, terms and conditions, and privacy policy.

### Not part of this order

- A new e-commerce website for Ecuador
- A chat system built into the app
- Detailed or exportable sales reports, accounting or tax invoices
- Several staff accounts with different permissions
- Languages other than Spanish
- Integration with courier companies

### Paid by Andina to other companies

Payment provider fees, server hosting, and Google Play and Apple Developer accounts.

## 9. To confirm with the client

| # | Topic | Working choice |
|---|---|---|
| 1 | Payment provider | Stripe with a US business account. Stripe does not list Ecuador as a supported business country and restricts some supplement products, so approval must be confirmed first. Alternatives in Ecuador: Payphone, Kushki, Datafast. |
| 2 | Platforms | Android and iPhone |
| 3 | App name | Andina |
| 4 | Products | The 48 products in the 2026 catalog plus coffee, with Spanish texts approved by Andina. Coffee is not in the catalog. |
| 5 | Product registration | Andina confirms that the products can be sold in Ecuador |
| 6 | Prices | 2026 catalog prices; Andina provides the coffee prices. Ten products show two prices in the catalog, so Andina must confirm them: O301, O302, H104, H230, H231, H232, H233, H234, V102 and V304. The table of contents price is used until then. |
| 7 | Delivery | Ecuador only, one fixed cost that Andina sets in the panel |
| 8 | IVA | Included in the prices shown |
| 9 | Messaging | WhatsApp, opened from the app |
| 10 | WhatsApp number | Provided by Andina, and changed in the panel |
| 11 | Order cancellation | Customers ask through WhatsApp, and Andina cancels the order in the panel. There is no cancel button in the app. |
| 12 | Terms and privacy texts | Provided by Andina, in Spanish. Sample text until then. |
| 13 | Deleted accounts | Orders are kept without contact details. Andina confirms for how long. |
| 14 | Cover photo | Original image file from his designer |

## 10. Timeline

| Dates | Work | Result |
|---|---|---|
| Dec 21 to 24 | Requirements, design and plan | Design and plan shared |
| Dec 24 to 28 | App screens | App preview shared |
| Dec 28 to 31 | Backend and admin panel | Admin panel preview shared |
| Jan 1 to 2 | Payments, notifications and WhatsApp | Complete flow working |
| Jan 3 to 4 | Testing and client changes | Final version ready |
| Jan 5 | Delivery | App, admin panel and source code |

The client's answers and product details are needed by December 30. Store publishing starts after the client approves the finished app.
