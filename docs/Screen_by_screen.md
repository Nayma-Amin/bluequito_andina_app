# Andina: Screen by Screen

| | |
|---|---|
| **Covers** | Every screen of the mobile app and the admin panel |
| **Based on** | `PRD.md` 1.4, `User_journey.md` 1.1 and `System_Design.md` 1.1 |
| **Version** | 1.0, December 27, 2026 |

All screens are already built with sample data. This document says what each one must do once it is connected to the backend.

- **Screen IDs:** S1 to S14 are the app, P1 to P15 are the panel. S1 to S11 follow the numbers in the PRD.
- **Journeys:** C and A numbers come from `User_journey.md`.
- **APIs:** addresses start with `/api/v1`. Panel addresses start with `/api/v1/admin`, except login and password.
- **Still to add:** what the finished screen doesn't have yet. The design and layout don't change.

## 1. Rules for every screen

These aren't repeated below.

| State | App | Panel |
|---|---|---|
| Loading | Gray shapes where the content goes | The same |
| Sending | The button shows progress and can't be tapped twice | The same |
| No connection or server error | "No pudimos conectar" and "Intentar otra vez". What the person wrote stays. | "No pudimos abrir esta sección" and "Intentar otra vez" |
| Wrong field | A message under that field | The same |
| Too many attempts | "Espera unos minutos e inténtalo otra vez" | The same |
| Session ended | Continues as a visitor and asks to log in when needed | P1, and then back to the same page |

Lists load 20 at a time in the app, and more when scrolling. The panel shows 10 on each page.

Prices are in dollars with two decimals. Dates are in Spanish and Ecuador time.

# Part 1: Mobile app

**Bottom bar:** Inicio, Categorías, Carrito, Pedidos and Perfil. The cart shows the number of units.

**When the app opens:** a customer who is logged in goes straight to Home. Anyone else sees Welcome.

## S1. Welcome, login and registration

| | |
|---|---|
| **Purpose** | Enter the app with or without an account |
| **Roles** | Visitor |
| **Journeys** | C0, C1, C2, C3, C11 |
| **Shows** | Logo, "Ingresar" and "Crear cuenta" tabs. Login: email and password. Registration: also name and phone. |
| **Actions** | Log in, create an account, "¿Olvidaste tu contraseña?" (S12), "Continuar sin cuenta" (S2). It has a back button when it was opened from another screen. |
| **APIs** | POST `/auth/login`, POST `/auth/register`, POST `/cart/merge` |
| **Errors** | Wrong details: "Correo o contraseña incorrectos". Email in use: "Este correo ya tiene una cuenta" and a way to log in. |
| **Still to add** | Field checks, error messages, keeping the login |

**Done when**
- A new customer can register, and an existing one can log in.
- They return to where they were: the payment, the orders or the profile.
- The products added before logging in are still in the cart.
- They stay logged in after closing the app.

## S2. Home

| | |
|---|---|
| **Purpose** | Show offers and lead to the products |
| **Roles** | Visitor, customer |
| **Journeys** | C0, C1, C2, C4, C9 |
| **Shows** | Greeting with the name, bell, search box, offer banner, "Destacados" |
| **Actions** | Bell (S11), search or "Ver todos" (S4), banner or product (S5), plus button to add one unit |
| **APIs** | GET `/home` |
| **Empty** | No active banner: only the featured products |
| **Still to add** | Banner text, photo and product from the panel. Now they are fixed. |

**Done when**
- The first active banner of the panel is shown and opens its product.
- Only products marked "Destacado" and visible in the app appear.

## S3. Categories

| | |
|---|---|
| **Purpose** | Find products by section |
| **Roles** | Visitor, customer |
| **Journeys** | C4 |
| **Shows** | Each category with its name, photo and number of products |
| **Actions** | Open a category (S4) |
| **APIs** | GET `/categories` |
| **Empty** | A category without visible products shows 0 |
| **Still to add** | Categories from the panel. Now they are a fixed list. |

**Done when**
- The names and the order match the panel.
- The number counts only products visible in the app.

## S4. Product list

| | |
|---|---|
| **Purpose** | Search and filter products |
| **Roles** | Visitor, customer |
| **Journeys** | C4, C5 |
| **Shows** | Search box, filters "Hasta $30", "Disponible", "Ofertas" and categories, number of results, product cards |
| **Actions** | Search, filter, open a product (S5), plus button to add one unit |
| **APIs** | GET `/products`, GET `/categories` |
| **Empty** | "No encontramos productos" and "Ver todos" |
| **Still to add** | Search in the backend, and more results when scrolling |

**Done when**
- Search and filters work together, with or without accents.
- The number of results is the real total, not only those on screen.
- A product without stock shows "Agotado" and can't be added.

## S5. Product

| | |
|---|---|
| **Purpose** | Show one product and add it to the cart |
| **Roles** | Visitor, customer |
| **Journeys** | C4, C5, C8, C9 |
| **Shows** | Photos to swipe, name, category and size, code, price (old and new with an offer), description, quantity |
| **Actions** | Swipe, change the quantity, "Agregar al carrito", "Preguntar por WhatsApp", cart button (S6) |
| **APIs** | GET `/products/:id`, GET `/settings`, PUT `/cart` |
| **Errors** | Hidden product: "Este producto ya no está disponible". More units than the stock: the highest quantity is kept and the app says so. |
| **Still to add** | WhatsApp with the product's name in the message. If WhatsApp isn't installed, the app shows the number. |

**Done when**
- The chosen quantity is added to the cart.
- An out-of-stock product can't be added.

The "Modo de uso" and "Ingredientes" texts of the panel aren't on this screen, because the PRD doesn't list them here. They are kept for the website.

## S6. Cart

| | |
|---|---|
| **Purpose** | Check the products before paying |
| **Roles** | Visitor, customer |
| **Journeys** | C0, C5, C6 |
| **Shows** | Products, quantities, subtotal, delivery, total |
| **Actions** | Change quantities, remove, "Continuar" (S7). A visitor sees "Ingresa para pagar" first. |
| **APIs** | GET `/cart`, PUT `/cart`, GET `/products` for a visitor's cart, GET `/settings` |
| **Empty** | "Tu carrito está vacío" and "Ver productos" |
| **Still to add** | Saving the cart. A message on a product that ran out, was hidden or changed price. |

**Done when**
- Totals change immediately.
- The cart is still there after closing the app. A customer's cart is the same on the website.
- The delivery cost comes from the panel.
- They can't continue with a product that isn't available.

## S7. Checkout

| | |
|---|---|
| **Purpose** | Pay for the order |
| **Roles** | Customer |
| **Journeys** | C6 |
| **Shows** | Address, card form, "No guardamos tu tarjeta", subtotal, delivery and total |
| **Actions** | Add or change the address (S10), enter the card, "Pagar" with the exact amount |
| **APIs** | GET `/cart`, GET and PATCH `/me`, POST `/checkout`, GET `/checkout/:id`, POST `/checkout/:id/test-payment` |
| **Errors** | No address: the button asks for it. Card rejected: they can try again. Price changed or stock ran out: they return to the cart, without a charge. Connection lost: the app checks the payment before allowing another try. |
| **Still to add** | Real payment steps and the errors above |

**Done when**
- One payment creates one order, even if the button is tapped twice or the connection fails.
- A rejected payment creates no order and keeps the cart.
- After paying, S8 opens and the cart is empty.
- During testing, the form shows a sample card and "Pago de prueba". The card number is never sent to our API.

## S8. Order status

| | |
|---|---|
| **Purpose** | Confirm an order and follow it |
| **Roles** | Customer |
| **Journeys** | C6, C7, C8, C9 |
| **Shows** | Progress on the gold curve with dates, order number, products, address, total paid. A cancelled order shows "Tu pedido fue cancelado" and the date instead. |
| **Actions** | "Ayuda por WhatsApp", back |
| **APIs** | GET `/orders/:number`, GET `/settings` |
| **Errors** | Wrong number or someone else's order: "No encontramos este pedido" |
| **Still to add** | WhatsApp with the order number in the message |

**Done when**
- The status is the one set in the panel. Pulling down updates it.
- The prices, delivery and address are those of the day of purchase.

## S9. Order history

| | |
|---|---|
| **Purpose** | List the customer's orders |
| **Roles** | Customer. A visitor sees "Ingresa para ver tus pedidos". |
| **Journeys** | C0, C7 |
| **Shows** | Number, date, status, products and total, newest first |
| **Actions** | Open an order (S8). A visitor can log in or register. |
| **APIs** | GET `/orders` |
| **Empty** | "Todavía no tienes pedidos" and "Ver productos" |
| **Still to add** | The empty message |

**Done when**
- The customer sees only their own orders, from the app and the website.

## S10. Profile

| | |
|---|---|
| **Purpose** | Manage the account |
| **Roles** | Customer. A visitor sees "Ingresa a tu cuenta", WhatsApp help and the legal texts. |
| **Journeys** | C0, C8, C10, C11 |
| **Shows** | Details, address, order notices, offers, WhatsApp help, terms, privacy, log out, delete account |
| **Actions** | Edit the name and phone, edit the address, turn notices on or off, open S13 or S14, log out, delete the account after confirming |
| **APIs** | GET, PATCH and DELETE `/me`, POST `/auth/logout`, GET `/settings` |
| **Errors** | Not saved: the form stays open with what they wrote. Not deleted: the account stays as it was. |
| **Still to add** | Saving in the backend, WhatsApp |

**Done when**
- Changes are still there after closing the app.
- A new address is used for the next order, and earlier orders keep theirs.
- Logging out leaves no cart or details on the phone.
- A deleted account can't log in again on the app or the website.

## S11. Notifications

| | |
|---|---|
| **Purpose** | Show order changes and offers |
| **Roles** | Customer. A visitor sees the empty list. |
| **Journeys** | C9 |
| **Shows** | Title, short text and date, newest first |
| **Actions** | Order notice (S8). Offer: its product (S5), or Home if it has none. |
| **APIs** | GET `/notifications`, POST `/push-tokens` |
| **Empty** | "No tienes avisos nuevos" |
| **Still to add** | Offers without a product. Notices on the phone, and permission to show them. |

**Done when**
- The customer sees only their own notices, and only the kinds they turned on.
- Tapping a notice on the phone opens the same place as in the list.
- With notices blocked on the phone, they still appear here.

## S12. Recover the password

| | |
|---|---|
| **Purpose** | Create a new password |
| **Roles** | Visitor |
| **Journeys** | C3 |
| **Shows** | First the email. Then the 6-digit code and the new password. |
| **Actions** | "Enviar código", "Guardar contraseña", "Enviar otro código" |
| **APIs** | POST `/auth/forgot-password`, POST `/auth/reset-password` |
| **Errors** | Wrong, expired or used code: "El código no es válido. Pide otro." |
| **Still to add** | Sending and checking the code |

**Done when**
- The message is the same whether the email has an account or not.
- The new password works and the old one doesn't.

## S13 and S14. Terms and conditions, and privacy policy

| | |
|---|---|
| **Purpose** | Show the legal texts |
| **Roles** | Visitor, customer |
| **Journeys** | C10 |
| **Shows** | The text saved in the panel |
| **Actions** | Back |
| **APIs** | GET `/settings` |
| **Still to add** | The text from the panel. Now it is a sample. |

**Done when**
- A change in the panel appears here without updating the app.

# Part 2: Admin panel

Only the admin can open these pages. The menu has Resumen, Pedidos, Productos, Categorías, Clientes, Banners y ofertas, Notificaciones, Configuración and "Cerrar sesión", which calls POST `/auth/logout`.

## P1. Login

| | |
|---|---|
| **Address** | `/login` |
| **Purpose** | Enter the panel |
| **Journeys** | A1 |
| **Shows** | Email and password |
| **Actions** | "Ingresar" (P4), "¿Olvidaste tu contraseña?" (P2) |
| **APIs** | POST `/auth/login` |
| **Errors** | Wrong details, or a customer's account: "Correo o contraseña incorrectos" |
| **Still to add** | The real login. Now the button opens the panel directly. |

**Done when**
- No page of the panel opens without the admin login.
- After the session ends, logging in returns to the page they were on.

## P2. Recover the password

| | |
|---|---|
| **Address** | `/recuperar` |
| **Purpose** | Ask for a link by email |
| **Journeys** | A1 |
| **Shows** | Email |
| **Actions** | "Enviar enlace", back to login |
| **APIs** | POST `/auth/forgot-password` |
| **Still to add** | Sending the link, and the message "Si el correo tiene una cuenta, recibirás un enlace" |

**Done when**
- The link opens P3 and works for 30 minutes, only once.

## P3. New password

| | |
|---|---|
| **Address** | `/nueva-contrasena` |
| **Purpose** | Create the new password |
| **Journeys** | A1 |
| **Shows** | New password, twice |
| **Actions** | "Guardar contraseña" (P1) |
| **APIs** | POST `/auth/reset-password` |
| **Errors** | They don't match: "Las contraseñas no son iguales". Expired or used link: "El enlace ya no es válido" and a way to ask for another. |
| **Still to add** | Saving, and the errors above |

**Done when**
- The new password works and all earlier sessions end.

## P4. Dashboard

| | |
|---|---|
| **Address** | `/` |
| **Purpose** | See how the day is going |
| **Journeys** | A2 |
| **Shows** | "Ventas de la semana", "Por preparar", "En camino", "Stock bajo", sales by day, low stock, latest orders, active banner |
| **Actions** | Add a product (P8), restock (P8), open an order (P6), edit the banner (P13) |
| **APIs** | GET `/dashboard` |
| **Empty** | Nothing sold: zeros. No low stock: "Todos los productos tienen stock". No banner: "No hay ningún banner activo". |
| **Still to add** | Real numbers |

**Done when**
- The week runs from Monday to Sunday, without cancelled orders.
- "Por preparar" counts "Recibido" and "En preparación".
- "Stock bajo" lists products with 5 units or fewer.

## P5. Orders

| | |
|---|---|
| **Address** | `/pedidos` |
| **Purpose** | Find an order |
| **Journeys** | A3 |
| **Shows** | Number, customer, date, where they bought, status, total |
| **Actions** | Search by number or customer. Filter by app or web, and by status or "Cancelado". Open an order (P6). |
| **APIs** | GET `/orders` |
| **Empty** | "No encontramos pedidos con estos filtros" |
| **Still to add** | Search, filters and pages in the backend |

**Done when**
- The newest order is first, and filters work together.
- An order of a deleted account shows "Cuenta eliminada".

## P6. Order

| | |
|---|---|
| **Address** | `/pedidos/[id]` |
| **Purpose** | Process or cancel an order |
| **Journeys** | A3, A3b |
| **Shows** | Progress with dates, products, totals, customer, address, payment |
| **Actions** | Choose the status, "Cancelar pedido" after confirming, open the customer (P10) |
| **APIs** | GET `/orders/:number`, PATCH `/orders/:number/status`, POST `/orders/:number/cancel` |
| **Errors** | Wrong number: "No encontramos este pedido". The order was already closed: the page updates and shows its real status. |
| **Still to add** | Saving in the backend |

**Done when**
- The customer sees the new status and receives a notice.
- Choosing an earlier status clears the later dates and sends no notice.
- Cancelling returns the products to the stock once. A delivered order can't be cancelled.
- The refund reminder appears on a cancelled order.

## P7. Products

| | |
|---|---|
| **Address** | `/productos` |
| **Purpose** | Find products and choose where they are shown |
| **Journeys** | A4 |
| **Shows** | Photo, name, size, code, category, price, stock, and switches for "Destacado", app and web |
| **Actions** | Search by name or code, filter by category, change a switch, add or edit (P8) |
| **APIs** | GET `/products`, PATCH `/products/:id`, GET `/categories` |
| **Errors** | A switch isn't saved: it goes back and a message says so |
| **Empty** | "No encontramos productos con estos filtros" |
| **Still to add** | Search and pages in the backend |

**Done when**
- A switch changes the app immediately, without another button.
- Hidden products are listed here.

## P8. Add or edit a product

| | |
|---|---|
| **Address** | `/productos/nuevo`, `/productos/[id]` |
| **Purpose** | Save a product and its offer |
| **Journeys** | A4, A5 |
| **Shows** | Name, code, size, category, price, offer price, stock, description, use, ingredients, photos, where it is shown, "Destacado" |
| **Actions** | Add, remove and choose the main photo, "Guardar", "Cancelar" (P7) |
| **APIs** | GET and PATCH `/products/:id`, POST `/products`, POST `/uploads`, GET `/categories` |
| **Errors** | Offer not lower than the price: "Debe ser menor que el precio". Repeated code: "Este código ya es de otro producto". Wrong photo: "Usa una foto JPG, PNG o WEBP de hasta 5 MB", and the form is kept. |
| **Still to add** | Uploading photos, and the errors for code and photos |

**Done when**
- The change appears in the app. Orders already made keep their price.
- Clearing the offer price ends the offer.
- Stock is only changed when the admin edits it, so a sale made meanwhile isn't lost.

## P9. Customers

| | |
|---|---|
| **Address** | `/clientes` |
| **Purpose** | Find a customer |
| **Journeys** | A9 |
| **Shows** | Name, email, phone, city, orders, total bought |
| **Actions** | Search by name or email, open a customer (P10) |
| **APIs** | GET `/customers` |
| **Empty** | "No encontramos clientes" |
| **Still to add** | Search and pages in the backend |

**Done when**
- Totals don't count cancelled orders.
- The admin's account and deleted accounts aren't listed.

## P10. Customer

| | |
|---|---|
| **Address** | `/clientes/[id]` |
| **Purpose** | See a customer's details and orders |
| **Journeys** | A9 |
| **Shows** | Email, phone, address, orders, total bought |
| **Actions** | Open an order (P6) |
| **APIs** | GET `/customers/:id` |
| **Errors** | "No encontramos este cliente" |
| **Empty** | "Este cliente todavía no tiene pedidos" |
| **Still to add** | Real data |

**Done when**
- Orders from the app and the website are listed together.

## P11. Categories

| | |
|---|---|
| **Address** | `/categorias` |
| **Purpose** | Organize the product sections |
| **Journeys** | A6 |
| **Shows** | Categories in the order customers see them |
| **Actions** | Add, rename, move up or down |
| **APIs** | GET and POST `/categories`, PATCH `/categories/:id`, PUT `/categories/order` |
| **Errors** | Empty name: the earlier one stays. Repeated name: "Esta categoría ya existe". |
| **Still to add** | The error for a repeated name |

**Done when**
- The app shows the same names and order.

## P12. Banners and offers

| | |
|---|---|
| **Address** | `/banners` |
| **Purpose** | Choose what Home shows, and see current offers |
| **Journeys** | A5, A7 |
| **Shows** | Banners with app and web switches, products on offer |
| **Actions** | Add or edit a banner (P13), change a switch, move, delete after confirming, edit an offer (P8) |
| **APIs** | GET `/banners`, PATCH and DELETE `/banners/:id`, PUT `/banners/order`, GET `/products` |
| **Empty** | "Todavía no hay banners", "No hay productos en oferta" |
| **Still to add** | A warning on a banner whose product is hidden |

**Done when**
- The app shows the first banner that is on for the app and whose product is visible.

## P13. Add or edit a banner

| | |
|---|---|
| **Address** | `/banners/nuevo`, `/banners/[id]` |
| **Purpose** | Write a banner |
| **Journeys** | A7 |
| **Shows** | Title (50 letters), short text (40), product, app and web switches, preview |
| **Actions** | "Guardar", "Cancelar" (P12) |
| **APIs** | GET and PATCH `/banners/:id`, POST `/banners`, GET `/products` |
| **Errors** | "No encontramos este banner" |
| **Still to add** | "Este producto está oculto" when the chosen product isn't visible |

**Done when**
- Home looks like the preview.

## P14. Notifications

| | |
|---|---|
| **Address** | `/notificaciones` |
| **Purpose** | Send an offer to customers |
| **Journeys** | A8 |
| **Shows** | Title (45 letters), message (120), product to open, preview, sent notices |
| **Actions** | "Enviar" after confirming |
| **APIs** | GET and POST `/offers`, GET `/products` |
| **Errors** | Not sent: a message says so and the text is kept |
| **Empty** | "Todavía no has enviado ofertas" |
| **Still to add** | Real sending, and the empty message |

**Done when**
- It reaches only customers with offers on, once each.
- It appears first in "Enviadas".

## P15. Settings

| | |
|---|---|
| **Address** | `/configuracion` |
| **Purpose** | Change the store's details |
| **Journeys** | A10 |
| **Shows** | Delivery cost, WhatsApp number, terms, privacy |
| **Actions** | "Guardar" |
| **APIs** | GET and PUT `/settings` |
| **Errors** | Wrong number: "Escribe un número válido, con el código del país". Negative cost: it isn't saved. |
| **Still to add** | Saving in the backend |

**Done when**
- The app uses the new values. Orders already made keep their delivery cost.

# Part 3: Every journey has a screen

| Journey | Screens |
|---|---|
| C0. Enter without an account | S1, S2, S6, S9, S10 |
| C1. Create an account | S1, S2 |
| C2. Log in | S1, S2 |
| C3. Recover the password | S1, S12 |
| C4. Find a product | S2, S3, S4, S5 |
| C5. Add to the cart | S4, S5, S6 |
| C6. Pay | S6, S7, S8 |
| C7. Follow an order | S9, S8 |
| C8. Get help | S5, S8, S10 |
| C9. Read notices | S2, S11, S8, S5 |
| C10. Manage the profile | S10, S13, S14 |
| C11. Log out or delete the account | S10, S1 |
| A1. Enter the panel | P1, P2, P3 |
| A2. Check the day | P4 |
| A3. Process an order | P5, P6 |
| A3b. Cancel an order | P6 |
| A4. Manage products | P7, P8 |
| A5. Create an offer | P8, P12 |
| A6. Organize categories | P11 |
| A7. Manage banners | P12, P13 |
| A8. Send an offer notice | P14 |
| A9. Look up a customer | P9, P10 |
| A10. Change the store settings | P15 |

In C6, the products are checked in the cart (S6). Checkout keeps its layout and shows the totals.
