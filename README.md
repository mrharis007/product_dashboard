# Product Dashboard

A responsive **Product Dashboard** Web App built using **Flutter Web** and **BLoC/Cubit** for state management.  
This project allows users to view, search, filter, add, edit, and delete products with persistent local storage.

---

## 📝 Objective

Build a “Product Dashboard” Web App using Flutter Web and BLoC/Cubit for state management.

This project demonstrates:

- Mastery of BLoC/Cubit
- Responsive Flutter Web layout
- Data handling with mock API / local JSON
- Code scalability and modularity
- Clean UI/UX design

---

## ⏱ Duration

This project was designed to be completed within 2 days.

---

## ⚙️ Core Features

### Product List Page

- Display a list of products in a responsive **DataTable** (desktop) or **GridView** (mobile).
- Each product displays:
  - Product ID
  - Name
  - Category
  - Price
  - Stock status (In Stock / Out of Stock)
- Includes search and filter options (by name or category).

### Add/Edit Product Modal

- Popup/modal form for adding or editing a product.
- Form includes validation for required fields.
- State updates reactively via BLoC.

### Product Details Page

- Clicking a product navigates to a details page.
- Displays product details and an Edit button using the same form logic.

### Persistent Data

- Uses **local storage** to save products.
- Fetches products from a mock API (`https://dummyjson.com/products`).
- Supports adding, updating, and deleting products with persistence.

---

## 💻 Technical Details

- **State Management:** BLoC/Cubit
- **Routing:** `go_router`
- **Responsive Design:** Layout adapts to desktop and mobile screens
- **Folder Structure:** Feature-based / clean architecture


---

## 🎨 UI/UX

- Clean, minimal dashboard layout
- Sidebar navigation (Dashboard / Products / Settings)
- AppBar with app name and search field
- Material 3 inspired design

---

## ⚡ Bonus Features Implemented

- Pagination for product list with **infinite scroll**
- Theme switcher (Light / Dark)
- Mock authentication with login page storing session locally

> **Note:** Sorting and deployment to Firebase/Vercel not implemented.

---

## 🛠 Libraries Used

- `flutter_bloc` – BLoC state management
- `go_router` – Routing
- `flutter_secure_storage` – Local storage for persistence
- `http` – Fetching data from mock API
- `equatable` – Comparing BLoC states and events

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK >= 3.0
- Chrome / Edge browser
- Optional: VS Code / Android Studio

### Installation

1. Clone the repository:

```bash
git clone https://github.com/mrharis007/product_dashboard.git
cd product_dashboard
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the project (Flutter Web):

```bash
flutter run -d chrome
```
