# IceFlow - B2B Distribution Mobile App

A complete Flutter mobile application for managing ice cream distribution to small shops (customers).

## Features

- **Authentication**: Email/Password login with Supabase
- **Dashboard**: Overview with quick actions and statistics
- **Product Management**: Full CRUD operations for products (name, cost price, stock)
- **Customer Management**: Full CRUD operations for customers (name, address, phone)
- **Transaction Management**: Multi-step order creation flow with dynamic pricing
- **Settings**: Global margin configuration and logout

## Tech Stack

- **Flutter** (Latest)
- **State Management**: `flutter_riverpod`
- **Backend**: `supabase_flutter`
- **Navigation**: `go_router`
- **UI**: Material 3, `google_fonts` (Poppins), `flutter_animate`

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Supabase

1. Create a Supabase project at [supabase.com](https://supabase.com)
2. Get your Supabase URL and anon key from the project settings
3. Update `lib/main.dart` with your credentials:

```dart
await SupabaseService.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

### 3. Database Setup

Create the following tables in your Supabase database:

#### Products Table
```sql
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  cost_price DECIMAL(10, 2) NOT NULL,
  stock INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

#### Customers Table
```sql
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  phone TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

#### App Settings Table
```sql
CREATE TABLE app_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

-- Insert default global margin
INSERT INTO app_settings (key, value) VALUES ('global_margin', '20');
```

#### Transactions Table
```sql
CREATE TABLE transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id UUID NOT NULL REFERENCES customers(id),
  total_price DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

#### Transaction Items Table
```sql
CREATE TABLE transaction_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  quantity INTEGER NOT NULL,
  price_at_transaction DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### 4. Enable Row Level Security (RLS)

Enable RLS on all tables and create policies as needed for your authentication setup.

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── supabase_client.dart      # Supabase initialization
│   └── router/
│       └── app_router.dart       # Navigation setup with auth guard
├── features/
│   ├── auth/
│   │   ├── providers/
│   │   │   └── auth_provider.dart
│   │   └── presentation/
│   │       └── pages/
│   │           └── login_page.dart
│   ├── home/
│   │   └── presentation/
│   │       └── pages/
│   │           ├── home_page.dart        # Bottom nav shell
│   │           └── dashboard_page.dart
│   ├── product/
│   │   ├── providers/
│   │   │   └── product_provider.dart
│   │   └── presentation/
│   │       └── pages/
│   │           ├── product_list_page.dart
│   │           └── product_form_page.dart
│   ├── customer/
│   │   ├── providers/
│   │   │   └── customer_provider.dart
│   │   └── presentation/
│   │       └── pages/
│   │           ├── customer_list_page.dart
│   │           └── customer_form_page.dart
│   ├── transaction/
│   │   ├── providers/
│   │   │   └── transaction_provider.dart
│   │   └── presentation/
│   │       └── pages/
│   │           ├── transactions_page.dart
│   │           └── create_order_page.dart
│   └── settings/
│       ├── providers/
│       │   └── settings_provider.dart
│       └── presentation/
│           └── pages/
│               └── settings_page.dart
└── main.dart
```

## Key Features Explained

### Dynamic Pricing
Product display prices are calculated using: `DisplayPrice = CostPrice + (CostPrice * GlobalMargin / 100)`

The global margin is fetched from the `app_settings` table and can be updated in the Settings page.

### Transaction Flow
1. Select Customer
2. Select Products (with dynamic pricing)
3. Review Order Summary
4. Submit (creates transaction, decreases stock)

### Authentication Guard
The router automatically redirects:
- Unauthenticated users → `/login`
- Authenticated users trying to access `/login` → `/home`

## License

This project is private and not intended for public use.
# POS-Mobile
