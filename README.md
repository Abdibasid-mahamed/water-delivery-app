# Group54 Delivery Application

A complete food/drink delivery application with a Flutter mobile app, Flutter admin panel, and Node.js backend.

## 📁 Project Structure

```
Group54/
├── delivery/              # Flutter Mobile App (Customer)
├── delivery_admin/        # Flutter Admin Panel (Web/Desktop)
├── delivery-backend/      # Node.js REST API Server
└── images/                # Shared image assets
```

---

## 🚀 delivery/ (Flutter Mobile App)

Customer-facing mobile application for ordering products.

```
delivery/lib/
├── main.dart              # App entry point
├── models/                # Data models
│   ├── order_model.dart
│   ├── product_model.dart
│   ├── products_data.dart
│   └── user_model.dart
├── providers/             # State management (Provider)
│   ├── auth_provider.dart
│   ├── order_provider.dart
│   ├── product_management_provider.dart
│   └── user_management_provider.dart
├── screens/               # UI screens
│   ├── address_screen.dart
│   ├── edit_profile_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── menu_screen.dart
│   ├── order_history_screen.dart
│   ├── order_screen.dart
│   ├── order_success_screen.dart
│   ├── product_management_screen.dart
│   ├── profile_screen.dart
│   ├── register_screen.dart
│   ├── splash_screen.dart
│   └── user_management_screen.dart
├── services/              # API services
│   └── api_service.dart
└── widgets/               # Reusable UI components
    ├── animated_drawer_item.dart
    ├── custom_button.dart
    ├── order_item.dart
    └── product_card.dart
```

---

## 🖥️ delivery_admin/ (Flutter Admin Panel)

Admin dashboard for managing products, orders, and users.

```
delivery_admin/lib/
├── main.dart              # App entry point
├── models/                # Data models
│   ├── analytics_model.dart
│   ├── order_model.dart
│   ├── product_model.dart
│   └── user_model.dart
├── providers/             # State management
│   ├── admin_auth_provider.dart
│   ├── analytics_provider.dart
│   ├── order_provider.dart
│   ├── product_management_provider.dart
│   └── user_provider.dart
├── screens/               # UI screens
│   ├── admin_dashboard_screen.dart
│   ├── analytics_screen.dart
│   ├── login_screen.dart
│   ├── order_management_screen.dart
│   ├── product_management_screen.dart
│   └── user_management_screen.dart
├── services/              # API services
│   └── admin_api_service.dart
└── widgets/               # Reusable UI components
    ├── order_card.dart
    ├── product_form_dialog.dart
    └── sidebar.dart
```

---

## ⚙️ delivery-backend/ (Node.js API)

REST API server built with Express.js and MySQL.

```
delivery-backend/
├── .env                   # Environment variables
├── server.js              # Express app entry point
├── package.json           # Dependencies
├── config/                # Database configuration
│   └── db.js
├── controllers/           # Route handlers
│   ├── adminController.js
│   ├── authController.js
│   ├── orderController.js
│   └── productController.js
├── middleware/            # Express middleware
│   ├── adminMiddleware.js
│   └── upload.js          # Multer file upload config
├── models/                # Database models
│   ├── orderModel.js
│   ├── productModel.js
│   └── userModel.js
├── routes/                # API routes
│   ├── adminRoutes.js
│   ├── authRoutes.js
│   ├── orderRoutes.js
│   └── productRoutes.js
├── scripts/               # Utility scripts
│   ├── add_profile_image_column.js
│   ├── check_schema.js
│   ├── create_admin.js
│   └── seed_products.js
└── uploads/               # Uploaded product images
```

---

## 🔧 Getting Started

### Prerequisites
- Flutter SDK 3.x
- Node.js 18+
- MySQL 8.x

### Backend Setup
```bash
cd delivery-backend
npm install
cp .env.example .env  # Configure your database
npm start
```

### Mobile App Setup
```bash
cd delivery
flutter pub get
flutter run
```

### Admin Panel Setup
```bash
cd delivery_admin
flutter pub get
flutter run -d chrome  # or flutter run -d windows
```

---

## 📚 API Endpoints

### Authentication
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login

### Products
- `GET /api/products` - List all products
- `POST /api/admin/products` - Create product (admin)
- `PUT /api/admin/products/:id` - Update product (admin)
- `DELETE /api/admin/products/:id` - Delete product (admin)

### Orders
- `POST /api/orders` - Create order
- `GET /api/orders` - Get user orders
- `GET /api/admin/orders` - Get all orders (admin)
- `PUT /api/admin/orders/:id/status` - Update order status (admin)

### Admin
- `GET /api/admin/users` - Get all users
- `DELETE /api/admin/users/:id` - Delete user
- `GET /api/admin/analytics` - Get dashboard analytics
