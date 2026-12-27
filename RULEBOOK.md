# andina app: Rulebook

What must and must not be done. How to do it is in `GUIDELINE.md`.

## Shared rules

This part is the same in the app, admin, website and backend folders. If it changes, change it in all four.

### Documents

- The documents in the app's `docs` folder are the source of truth. When code and documents disagree, stop and ask.
- Build only what they describe. Ask before adding a feature, a text or a rule.
- Never change the PDFs in `docs/client_update`. The client already has them.

### One backend

- The app, admin panel and website use the same backend, `bluequito_andina_backend`.
- Only the backend reads or writes the database.
- Prices, stock, totals, order status and permissions are decided in the backend. The others show the result.
- There is one record of each product, customer and order. Never make a separate copy for the app or the website.
- The API must match `System_Design.md` section 5. Change that document first, after asking.
- Don't rename or remove an API field, or change its meaning, until the app, admin panel and website have all been checked and updated. Adding a field is safe.

### Git

- One task is one commit, named `<ID>: <short title>`, as in the working loop. Outside the loop, commit only when asked.
- Never push, force push or rewrite history. The developer pushes.
- Each folder is its own repository. Commit in every folder the task changed.

### Security

- Secrets go only in `.env`, which git ignores. Never print them, or put them in code, documents or commits.
- Card details never reach our code, database or logs.
- Never show or log passwords, codes or login tokens.
- Use invented test data only, never real customers.

### Packages

- Ask before adding a package. Prefer what is already installed.
- Never install or run Node.js on the Mac. It runs only in Docker.
- Keep exact versions, the lock file and `.npmrc`, which stops packages from running scripts.

### Costs

- Use free tools only, until the client gives his own server, domain and accounts.

### Language and errors

- What people see is in Spanish. Code, comments, commits and documents are in English.
- The brand is written "andina", in lowercase, on the screens.
- Every error has a clear message and a way to continue. Never show technical details, and never ignore an error silently.

## Rules for this folder

- Keep the approved design. Never change the layout of the Cart and Checkout screens.
- Use the colors in `AppTheme` and the text styles in `AppTextStyles`. Never write a color or font size in a screen.
- Gold text only on navy. Red only for deleting and errors.
- Keep the login token in the phone's secure storage, never in plain settings.
- Never send or save a card number. During testing the form uses a sample card.
- Visitors can browse and fill the cart. Ask for a login only to pay, or for orders and the profile.
- Screens never call the API directly. They use a provider.
- A payment is sent only once. After a lost connection, check its status before allowing another try.
- Don't change the app's id, version, signing or store settings without asking.
