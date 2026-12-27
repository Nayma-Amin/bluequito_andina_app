# andina app: Guideline

How the code is written. The rules are in `RULEBOOK.md`.

## Shared conventions

This part is the same in the app, admin, website and backend folders. If it changes, change it in all four.

### Same names everywhere

| Meaning | In code | On screen |
|---|---|---|
| Order status | `received`, `preparing`, `onTheWay`, `delivered` | Recibido, En preparación, En camino, Entregado |
| Cancelled order | `cancelledAt` has a date | Cancelado |
| Place of purchase | `app`, `web` | App, Web |
| Normal and offer price | `price`, `offerPrice` | Old price crossed out, new price |

### Values

- **Money:** cents as whole numbers in the database, dollars in the API, `$33.50` on screen.
- **Dates:** UTC in the API, `24 dic 2026` in Ecuador time on screen.
- **Errors:** read the `code` of the API's answer and show our own Spanish text for it. The codes are in `System_Design.md` section 5.
- **Photos:** a photo address that starts with `/` needs the API's address in front.

### Code

- Follow the style of the files around the one you change.
- Use clear names and small files. Reuse a shared part before making a new one.
- Comments explain why, not what. Mark unfinished work as `TODO(topic): …`.
- Remove sample data and its `TODO` when the real data replaces it.

## This folder

### Structure

```
lib/
  core/
    common/      shared widgets, such as PrimaryButton and ProductImage
    constants/   AssetConst, all image and icon paths
    router/      Routes and the app's navigation
    themes/      AppTheme (colors) and AppTextStyles
    utils/       Formatters, Validation, ToastManager
  features/<name>/
    model/
    presentation/providers, screens, widgets
```

`auth` is older and keeps `controller`, `screens` and `widgets` directly inside it.

### Data

- State uses Riverpod. A screen watches a provider, and the provider asks a repository.
- When a feature is connected, add `features/<name>/data/<name>_repository.dart`. It calls the API and returns models.
- One shared API client in `core/network/` adds the address and the login, and turns errors into one error type with its `code`.
- Models get a `fromJson`. The app's `price` is what the customer pays: `offerPrice`, or `price` without an offer. `oldPrice` is the API's `price` during an offer.
- A visitor's cart is kept on the phone. A customer's cart is kept in the backend.
- Every request says `channel=app`.

### Screens

- Open screens with `Routes`, never with a written path.
- Prices and dates use `Formatters`, field checks use `Validation`, short messages use `ToastManager`.
- Every list has loading, empty and error states, as in `Screen_by_screen.md` section 1.
- Buttons that only show an icon need a `label` for screen readers.

### Names

- Files: `product_detail_screen.dart`. Classes: `ProductDetailScreen`. Providers: `productsProvider`.
- Import with `package:bluequito_andina_app/…`.
- Give a changed image a new file name.

### Tests

- Tests are in `test/`. Cover totals, filters, login and what the app does with each API error.
- Tests use fake repositories, never the real API.
