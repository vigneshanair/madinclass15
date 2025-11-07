# In-Class Activity 15 - Inventory Management App

## Features

- Full CRUD with Firebase Firestore:
  - Create, Read (real-time), Update, Delete items in `items` collection.
- Item model:
  - `id`, `name`, `quantity`, `price`, `category`, `createdAt`
  - `toMap()` / `fromMap()` for Firestore.
- FirestoreService:
  - `addItem`, `getItemsStream`, `updateItem`, `deleteItem`.
- UI:
  - Home screen with `StreamBuilder<List<Item>>` + `ListView.builder`
  - Tap item → edit screen (pre-filled)
  - FAB → add new item
  - Delete from edit screen

## Enhanced Features Implemented

1. **Advanced Search & Filtering**
   - Search bar filters by item name in real-time
   - Category dropdown
   - "Low stock only" toggle (qty ≤ 5)

2. **Data Insights Dashboard**
   - Separate Insights screen
   - Total unique items
   - Total inventory value (Σ qty * price)
   - List of out-of-stock items

## How to Run

1. Install dependencies:

   ```bash
   flutter pub get
