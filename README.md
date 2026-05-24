# 🌿 FreshRoute

> **Farm fresh produce, delivered straight to your doorstep.**

FreshRoute is a Flutter mobile application that bridges the gap between local farmers and customers, creating a direct marketplace for fresh, locally grown produce. Farmers can list their products, manage inventory, and fulfill orders — all from one app. Customers can browse vendors, explore products, manage their cart, and track their purchases in real time.

---

## 📱 Screenshots

> _Coming soon — run the app locally to explore the full UI._

---

## ✨ Features

### 👩‍🌾 For Farmers
- **Farmer Onboarding** — Set up a farm profile with name, location, and a description
- **Product Management** — Add, update, and remove produce listings with images and prices
- **Order Management** — View incoming customer orders and update their fulfillment status
- **Farmer Profile** — Manage personal and farm information

### 🛒 For Customers
- **Home Feed** — Browse available vendors and their freshest produce
- **Product Detail** — View product descriptions, prices, and seller info
- **Vendor Profile** — Explore a specific farmer's full inventory and ratings
- **Search & Filter** — Find products by name, category, or vendor
- **Shopping Cart** — Add items, adjust quantities, and review your order
- **Checkout** — Enter delivery details and place an order
- **Order History** — Track past and active orders
- **Customer Profile** — Manage account information and preferences

### 🔐 Authentication
- Sign Up / Login with email & password via Supabase Auth
- Persistent session management with auto-login
- Forgot Password flow via email

---

## 🏗️ Architecture & Project Structure

```
freshroute/
├── lib/
│   ├── main.dart                  # App entry point, Supabase init, routing
│   ├── theme/
│   │   └── app_theme.dart         # Centralized Material theme tokens
│   ├── models/
│   │   ├── product_model.dart     # Product data model
│   │   ├── vendor_model.dart      # Vendor/farmer data model
│   │   ├── cart_item_model.dart   # Shopping cart item model
│   │   └── review_model.dart      # Product review model
│   ├── providers/
│   │   ├── auth_provider.dart         # Auth state (login, signup, session)
│   │   ├── cart_provider.dart         # Cart state (add, remove, quantity)
│   │   ├── product_provider.dart      # Customer-side product fetching
│   │   └── farmer_product_provider.dart # Farmer-side product management
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── splash_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   ├── customer/
│   │   │   ├── home_screen.dart
│   │   │   ├── product_detail_screen.dart
│   │   │   ├── vendor_profile_screen.dart
│   │   │   ├── search_filter_screen.dart
│   │   │   ├── cart_screen.dart
│   │   │   ├── checkout_screen.dart
│   │   │   ├── orders_screen.dart
│   │   │   └── profile_screen.dart
│   │   └── farmer/
│   │       ├── farmer_home_screen.dart
│   │       ├── farmer_setup_screen.dart
│   │       ├── add_product_screen.dart
│   │       ├── farmer_orders_screen.dart
│   │       └── farmer_profile_screen.dart
│   ├── helpers/                   # Utility/helper functions
│   ├── widgets/                   # Reusable UI components
│   └── data/                      # Local data / constants
├── assets/
│   └── icon.png                   # App launcher icon
├── pubspec.yaml
└── README.md
```

---

## 🔧 Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | [Flutter](https://flutter.dev/) (Dart) |
| **State Management** | [Provider](https://pub.dev/packages/provider) `^6.1.1` |
| **Backend & Auth** | [Supabase Flutter](https://pub.dev/packages/supabase_flutter) `^2.3.4` |
| **Local Persistence** | [Shared Preferences](https://pub.dev/packages/shared_preferences) `^2.2.2` |
| **Image Handling** | [Image Picker](https://pub.dev/packages/image_picker) `^1.0.7` |
| **Launcher Icon** | [Flutter Launcher Icons](https://pub.dev/packages/flutter_launcher_icons) `^0.13.1` |

---

## 🗄️ Backend — Supabase

FreshRoute uses **Supabase** as its backend-as-a-service (BaaS), providing:

- **Authentication** — Email/password sign-up, sign-in, and session management using Supabase Auth
- **Database** — PostgreSQL tables for users, farmers, products, and orders
- **Storage** — Product images uploaded and served via Supabase Storage buckets
- **Real-time** — Order status updates streamed live to both farmer and customer dashboards

The Supabase client is initialized once in `main.dart` before `runApp()` is called:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

> ⚠️ **Important:** Never commit real Supabase credentials to a public repository. Use environment variables or a secrets manager in production.

---

## 🚦 State Management — Provider

The app uses the **Provider** package for reactive state management. Four `ChangeNotifier` providers are registered at the root:

| Provider | Responsibility |
|---|---|
| `AuthProvider` | Manages the current user session, login/signup/logout |
| `CartProvider` | Tracks cart items, quantities, and total price |
| `ProductProvider` | Fetches and caches product listings for customers |
| `FarmerProductProvider` | Manages a farmer's own product inventory (CRUD) |

All providers are injected via `MultiProvider` at the top of the widget tree, ensuring any widget can consume state without prop-drilling.

---

## 🗺️ Navigation

FreshRoute uses Flutter's named route system defined in `MaterialApp.routes`:

| Route | Screen |
|---|---|
| `/` | Splash Screen |
| `/login` | Login |
| `/signup` | Sign Up |
| `/home` | Customer Home |
| `/search` | Search & Filter |
| `/product-detail` | Product Detail |
| `/vendor-profile` | Vendor Profile |
| `/cart` | Shopping Cart |
| `/checkout` | Checkout |
| `/orders` | Customer Orders |
| `/profile` | Customer Profile |
| `/farmer-home` | Farmer Dashboard |
| `/farmer-setup` | Farmer Onboarding |
| `/add-product` | Add Product |
| `/farmer-profile` | Farmer Profile |
| `/farmer-orders` | Farmer Order Management |
| `/forgot-password` | Forgot Password |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.0.0`
- A [Supabase](https://supabase.com/) project with the required tables set up
- Android Studio / Xcode (for device emulators)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/imad-ship-it/freshroute.git
   cd freshroute
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase credentials**

   Open `lib/main.dart` and replace the placeholder values:
   ```dart
   await Supabase.initialize(
     url: 'YOUR_SUPABASE_PROJECT_URL',
     anonKey: 'YOUR_SUPABASE_ANON_KEY',
   );
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🗃️ Supabase Database Schema (Recommended)

Below is the recommended table structure to get FreshRoute working end-to-end:

```sql
-- Users (extended from auth.users)
create table profiles (
  id uuid references auth.users primary key,
  full_name text,
  role text check (role in ('customer', 'farmer')),
  created_at timestamp default now()
);

-- Farmers
create table farmers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id),
  farm_name text,
  location text,
  description text,
  image_url text
);

-- Products
create table products (
  id uuid primary key default gen_random_uuid(),
  farmer_id uuid references farmers(id),
  name text,
  description text,
  price numeric,
  unit text,
  image_url text,
  in_stock boolean default true,
  created_at timestamp default now()
);

-- Orders
create table orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references profiles(id),
  farmer_id uuid references farmers(id),
  status text default 'pending',
  total numeric,
  address text,
  created_at timestamp default now()
);

-- Order Items
create table order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid references orders(id),
  product_id uuid references products(id),
  quantity int,
  price numeric
);
```

---

## 🤝 Contributing

Contributions, issues and feature requests are welcome! Feel free to check the [issues page](https://github.com/imad-ship-it/freshroute/issues).

1. Fork the project
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is for educational and portfolio purposes.

---

## 👨‍💻 Author

**Imad ud Deen Tariq**  
GitHub: [@imad-ship-it](https://github.com/imad-ship-it)

---

> _Built with ❤️ and Flutter_
