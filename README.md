# ArtHome

Browse real museum artworks, pick a print size and order art prints for your home.

**Team:** _Your name_ (add your partner here if you work in a pair)

## API

[Cleveland Museum of Art Open Access API](https://openaccess-api.clevelandart.org/): free, with no API key.
The app uses `GET /api/artworks/` with `q`, `type`, `highlight`, `has_image` and `limit`.
The museum sells no prints, so each price is worked out from the artwork id and the print size.

## Screenshots

| Home | Product | Cart | Checkout |
|---|---|---|---|
| ![](Screenshots/home.png) | ![](Screenshots/detail.png) | ![](Screenshots/cart.png) | ![](Screenshots/checkout.png) |

| Art styles | Style list | Favorites | Profile | Edit profile |
|---|---|---|---|---|
| ![](Screenshots/styles.png) | ![](Screenshots/list.png) | ![](Screenshots/favorites.png) | ![](Screenshots/profile.png) | ![](Screenshots/edit-profile.png) |

| Loading | Error |
|---|---|
| ![](Screenshots/loading.png) | ![](Screenshots/error.png) |

## Swift packages

| Package | Why |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | Downloads and caches artwork images. Each download is tied to its image view and cancelled in `prepareForReuse()`, so a reused cell never shows the wrong picture. |

## How it is built

- **Stack:** Swift + UIKit, Storyboard + Auto Layout (no constraints in code), iOS 17+.
- **Screens:** Tab bar (Explore, Art styles, Profile) → Home → Product (modal) / Cart (push) → Checkout (modal);
  Art styles → Artwork list (segue) → Product (push); Home ♥ → Favorites;
  Profile → Edit profile (modal), Favorites, Bag.
- **Data forward:** `prepare(for:sender:)` (style → list), properties set before push or present (`artwork`, `source`, `summary`).
- **Data back:** custom delegates `ArtworkDetailViewControllerDelegate` (add to bag, favorite changed) and
  `CartItemCellDelegate` (+/− quantity), `EditProfileViewControllerDelegate` (saved profile); closure `onOrderPlaced` (checkout → cart).
- **Networking:** `APIClient` (URLSession + Codable, generic, result delivered on the main thread) → `ArtworkService`
  (behind the `ArtworkServicing` protocol). No networking code in view controllers. `CodingKeys` map
  `creation_date` → `creationDate` and `description` → `summary`.
- **States:** `ViewState` enum (`loading / loaded / empty / failed`), drawn once in the base class
  `StatefulViewController` (activity indicator, message and *Try again* button).
- **Models are structs** (`Artwork`, `CartItem`, `Order`…). Classes are used only where needed:
  view controllers and cells (UIKit subclassing), `StatefulViewController` (inheritance), and
  `CartStore` / `FavoritesStore` / `ProfileStore` (one shared instance, i.e. identity).
- **Protocol with several conformances:** `ConfigurableCell`: `HeroCell`, `ArtworkCardCell`, `ArtworkRowCell`,
  `ArtStyleCell`, `CartItemCell`; protocol conformances are split into extensions.
- **UIKit components:** UILabel, UIButton, UIImageView, UITextField, UISwitch, UISegmentedControl,
  UIActivityIndicatorView, UIPageControl, UIStackView, UIScrollView, UITableView, UICollectionView.

## Run

Open `Artwork.xcodeproj` in Xcode 26 and run the **Artwork** scheme on an iPhone simulator.
Xcode downloads Kingfisher automatically (the version is locked in `Package.resolved`).
