# Andina: User Journey

| | |
|---|---|
| **Covers** | The mobile app and the admin panel |
| **Based on** | `PRD.md` version 1.3, and the screens already built |
| **Version** | 1.0, December 27, 2026 |

The website has its own order, so its journeys will be added when that work starts. It shares the same accounts, products, orders and panel.

Each journey has an ID, such as C3 or A2, so tasks and tests can refer to it. Items marked **(to confirm)** are explained in section 5.

## 1. Roles

| Role | Enters through | Can do |
|---|---|---|
| Customer | The mobile app, with their own account | Browse, buy, follow orders, manage their account, ask for help on WhatsApp |
| Admin | The admin panel in a web browser, with the one admin login | Manage orders, products, categories, customers, banners, offers and notifications |

The system also acts by itself: it confirms payments, updates stock and sends order notices. Section 4 lists these actions.

## 2. Customer

### C1. Create an account

**Starts at:** Welcome.

1. The customer opens the app and sees the logo and the form.
2. They choose "Crear cuenta".
3. They write their name, phone, email and password.
4. They tap "Crear cuenta" and Home opens.

**Success:** the account exists, and they stay logged in the next time they open the app.

**Errors**
- Empty field, invalid email or password under 8 characters: a message appears under that field.
- Email already registered: the app says so and offers to log in.

### C2. Log in

**Starts at:** Welcome.

1. The customer writes their email and password.
2. They tap "Ingresar" and Home opens.

**Success:** they see their own cart, orders and details.

**Errors**
- Wrong email or password: one message for both, so nobody can find out which emails are registered.
- Too many attempts: they are asked to wait before trying again.

### C3. Recover the password

**Starts at:** Welcome, "¿Olvidaste tu contraseña?".

1. The customer writes their email.
2. The app says that an email was sent, if the account exists.
3. They open the email and create a new password **(to confirm: Q3)**.
4. They log in with the new password.

**Success:** the old password stops working.

**Errors**
- The email expired or was already used: they can ask for a new one.

### C4. Find a product

**Starts at:** Home.

1. The customer sees the current banner and the featured products.
2. They choose one way to find a product:
   - Tap the banner, which opens its product.
   - Tap a featured product.
   - Tap the search box, which opens the product list.
   - Open "Categorías" and choose one.
3. In the list, they search by name and use the filters: up to $30, available, on offer, and category.
4. They tap a product and see its photo, code, price, size and description.

**Success:** the search and filters work together, and the number of results is correct.

**Errors**
- No results: a message suggests another word, with a button to see all products.
- The product was hidden while they were browsing: "Este producto ya no está disponible".
- Out of stock: it shows "Agotado" and can't be added.

### C5. Add to the cart

**Starts at:** the product page, or the plus button on a product card.

1. The customer chooses a quantity. The plus button adds one.
2. They tap "Agregar al carrito" and see a short confirmation.
3. They open the cart and see products, quantities, subtotal, delivery and total.
4. They change quantities or remove products. The total updates immediately.

**Success:** the cart is still there when they come back to the app.

**Errors**
- More units than the stock: the app keeps the highest quantity available and says so.
- A product ran out or its price changed: the cart shows it before they pay.
- Empty cart: a message with a button to see products.

### C6. Pay

**Starts at:** the cart, "Continuar".

1. The customer checks the delivery address, or adds one.
2. They check the products, delivery and total.
3. They enter their card in the payment company's secure form.
4. They tap "Pagar", which shows the exact amount.
5. The order status screen opens with the order number.

**Success:** one paid order is created, the stock goes down and the cart is emptied.

**Errors**
- No address: they must add one before paying.
- Card rejected: they stay on the page, the cart is kept and they can try again. No order is created.
- The connection fails while paying: the app checks the payment before allowing another try, so nobody pays twice.
- The last unit was sold to someone else: they are told, and they are not charged.

### C7. Follow an order

**Starts at:** "Pedidos", or an order notice.

1. The customer sees their orders, newest first.
2. They open one and see its progress on the gold curve: Recibido, En preparación, En camino, Entregado.
3. They see the products, the address and the total paid.

**Success:** the status is the same one that the admin set in the panel.

**Errors**
- No orders yet: a message with a button to see products.
- Someone else's order number: the app says that it doesn't exist.

### C8. Get help

**Starts at:** the product page, the order page or the profile.

1. The customer taps the WhatsApp button.
2. WhatsApp opens a chat with andina's number.

**Success:** from a product or an order, the message already names it.

**Errors**
- WhatsApp isn't installed: the app shows the number instead.

### C9. Read notices

**Starts at:** the bell on Home, or a notice on the phone.

1. The customer receives a notice when an order changes status, or when andina sends an offer.
2. The bell opens the list, newest first.
3. Tapping an order notice opens the order. Tapping an offer opens the product.

**Success:** they see only their own notices, and only the kinds they turned on.

**Errors**
- Notices are blocked on the phone: they still appear in the list.
- No notices: "No tienes avisos nuevos".
- The product of an offer was hidden: the "ya no está disponible" message.

### C10. Manage the profile

**Starts at:** "Perfil".

1. The customer edits their name and phone, or their delivery address.
2. They turn order notices and offers on or off.
3. They read the terms and conditions or the privacy policy.

**Success:** changes are saved. A new address is used for the next order, and earlier orders keep theirs.

**Errors**
- The changes can't be saved: what they wrote stays on the screen and they can try again.

### C11. Log out or delete the account

**Starts at:** "Perfil".

1. "Cerrar sesión" returns to Welcome.
2. "Eliminar mi cuenta" explains what they will lose and asks them to confirm.
3. If they confirm, the account is deleted and Welcome opens.

**Success:** a deleted account can't log in on the app or the website, and its personal details are removed. What must be kept for past orders is **(to confirm: Q8)**.

**Errors**
- They tap "Cancelar": nothing changes.
- The account can't be deleted: they are told, and the account stays as it was.

## 3. Admin

### A1. Enter the panel

**Starts at:** the login page.

1. The admin writes their email and password.
2. The dashboard opens.
3. If they forgot the password, they receive an email with a link to create a new one.

**Success:** only the admin can enter. A customer account can't.

**Errors**
- Wrong details: one message for both fields.
- The session ended: the login page opens, and returns them to where they were.

### A2. Check the day

**Starts at:** the dashboard.

1. The admin sees this week's sales, orders to prepare, orders on the way and low stock.
2. They open a recent order, a product to restock or the active banner.

**Success:** the numbers match the real orders and products.

**Errors**
- Nothing sold yet: the page shows zeros.

### A3. Process an order

**Starts at:** "Pedidos".

1. The admin finds the order by number, customer, status, or App or Web.
2. They see the products, customer, address and payment.
3. They change the status as the work moves forward.

**Success:** the customer sees the new status and receives a notice.

**Errors**
- Wrong status chosen: they choose the right one, and the later dates are cleared.
- The customer asks to cancel **(to confirm: Q2)**.

### A4. Manage products

**Starts at:** "Productos".

1. The admin searches by name or code.
2. They add or edit a product: name, code, size, category, price, stock, texts and photos.
3. They choose the main photo, and whether the product shows in the app and on the website.
4. They save.

**Success:** the change appears in the app and on the website. Orders already made keep their price.

**Errors**
- Name, price or stock is missing: the panel shows which one.
- The code belongs to another product: the panel says so.
- A photo is too large or isn't an image: it isn't added, and the rest of the form is kept.

### A5. Create an offer

**Starts at:** a product.

1. The admin writes an offer price and saves.
2. To end the offer, they clear that price.

**Success:** the old and new price appear in the product, and the new one is used in the cart.

**Errors**
- The offer isn't lower than the price: it isn't saved.

### A6. Organize categories

**Starts at:** "Categorías".

1. The admin adds a category, renames one or changes the order.

**Success:** customers see the same names and order.

**Errors**
- Empty name: the earlier name stays.
- The name already exists: the panel says so.

### A7. Manage banners

**Starts at:** "Banners y ofertas".

1. The admin adds or edits a banner: title, short text and the product it opens.
2. They check the preview, and choose the app, the website or both.
3. They change the order, or delete one after confirming.

**Success:** customers see the first active banner on Home.

**Errors**
- The banner's product is hidden: the panel warns them.
- No active banners: Home shows the featured products without a banner.

### A8. Send an offer notice

**Starts at:** "Notificaciones".

1. The admin writes a title and a message, and can choose a product to open.
2. They check the preview and confirm.

**Success:** it reaches the customers who turned on offers, and appears in the list of sent notices.

**Errors**
- It can't be sent: the panel says so and keeps the text.

### A9. Look up a customer

**Starts at:** "Clientes".

1. The admin searches by name or email.
2. They see the contact details and all the orders, from the app and the website.

**Success:** they can answer a customer's question on WhatsApp.

**Errors**
- No results: a message says so.

## 4. What happens automatically

| When | The system |
|---|---|
| The payment company confirms a payment | Creates one paid order as "Recibido", lowers the stock and empties the cart |
| An order changes status | Saves the date and notifies the customer, if they have order notices on |
| Stock reaches 5 or less | Shows the product under "Stock bajo" on the dashboard |
| Stock reaches 0 | Shows "Agotado" to customers |
| The connection fails anywhere | Shows a clear message and a button to try again |

## 5. Unclear or contradictory in the PRD

These need a decision before `System_Design.md`. The suggestion is used until someone decides otherwise.

| # | Problem | Suggestion | Who decides |
|---|---|---|---|
| Q1 | The PRD says that featured products come from the panel, but the panel has no way to choose them. | Add a "Destacado" switch to each product. | Team |
| Q2 | Customers cancel through WhatsApp, but there is no "Cancelado" status, so a cancelled order can't be closed. The PRD doesn't mention refunds. | Add a "Cancelado" status that returns the stock. Refunds are made on the payment company's page. | Client |
| Q3 | The PRD says that a password can be reset by email, but the app has no screen for writing the new one. | Send a 6-digit code by email, and add one screen for the code and the new password. | Team |
| Q4 | The PRD says "addresses", but the app keeps one address. | One address for now. | Team |
| Q5 | The app asks for an account before showing any product. Apple's review rules can reject an app that requires login just to browse. The website lets visitors browse. | Let people browse without an account, and ask them to log in when they pay. | Team lead |
| Q6 | Delivery cost, WhatsApp number and legal texts come from andina, but the panel has no place to change them. | Add a "Configuración" section to the panel. | Team lead |
| Q7 | The checkout shows a saved card, but the PRD doesn't say that cards are saved. | Don't save cards. The customer enters the card for each order. | Team |
| Q8 | The order information that must be kept after an account is deleted isn't decided. | Keep the order, without the customer's contact details. | Client |
| Q9 | The PRD says that a product has "photos", but the app shows one. The panel already allows several. | Let customers swipe between photos on the product page. | Team |
| Q10 | `PRD.md` doesn't list the Customers section, but the panel has it. It comes from the website's PRD. | Add it to `PRD.md`. | Team |
