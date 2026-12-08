# Flutter + ASP.NET Core Mobile Commerce & Catalog Starter

[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Material%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![C# ASP.NET Core](https://img.shields.io/badge/Backend-ASP.NET%20Core%20%7C%20C%23-512BD4?logo=dotnet&logoColor=white)](https://dotnet.microsoft.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-10%2F10%20Passing-brightgreen.svg)]()

<p align="center">
  <img src="docs/demo.gif" alt="Flutter Mobile Client Walkthrough Demo" width="360" style="border-radius: 16px; box-shadow: 0 8px 30px rgba(0,0,0,0.12);" />
  <br />
  <em>Live 35-second walkthrough: Catalog browsing, search & category filtering, cart state management, and express checkout.</em>
</p>

A clean, production-grade reference architecture combining an idiomatic **Flutter (Material 3)** cross-platform mobile application with a high-performance **C# ASP.NET Core REST API** and SQLite / Entity Framework Core persistence.

Built for freelancers, agencies, and engineering teams needing a reliable, responsive, and test-covered baseline for mobile shopping, product catalogs, and order management.

---

## 🏛️ System Architecture & Data Flow

```mermaid
flowchart LR
    subgraph Mobile ["Flutter Mobile Client (iOS / Android / Web)"]
        UI["UI Screens\n(Catalog, Detail, Cart, Checkout)"]
        CP["CartProvider\n(State Management)"]
        API_SVC["ApiService\n(HTTP Client + Offline Fallback)"]
        UI <--> CP
        UI --> API_SVC
    end

    subgraph Backend ["C# ASP.NET Core Web API"]
        CTRL["API Controllers\n(/api/products, /api/orders)"]
        EF["Entity Framework Core\n(CatalogDbContext)"]
        DB[("SQLite Database\n(catalog.db)")]
        CTRL <--> EF
        EF <--> DB
    end

    API_SVC -- "HTTP JSON / REST" --> CTRL
```

---

## ⚡ Key Technical Features

### 1. Flutter Mobile Client (`mobile/`)
* **Material 3 Design:** Responsive layout adapting across mobile phones (2 columns) and tablets/desktop (3–4 columns).
* **Live Search & Category Filtering:** Instant client-side or server-queried filtering across categories (*Keyboards, Ergonomics, Storage, Accessories*).
* **State Management via Provider:** Clean, reactive `CartProvider` managing quantities, subtotals, item addition/removal, and badge counts without boilerplate.
* **Graceful Offline Fallback:** If the backend API is unreachable or network connectivity drops, the client automatically degrades to a bundled fallback catalog rather than displaying an unhandled exception or blank screen.
* **Express Checkout Flow:** Form validation (Name, Email, Delivery Address), order total review, and asynchronous order submission.

### 2. C# ASP.NET Core Backend (`backend/`)
* **Minimal Dependencies:** Standard .NET 8 / .NET 11 Web API with SQLite persistence and Swagger/OpenAPI documentation enabled by default.
* **Robust Order Transactions:** Validates inventory before placing orders, atomically decrements stock counts, and prevents overselling.
* **Auto-Seeding:** Automatically seeds realistic workspace productivity hardware on first boot if the database is uninitialized.
* **Cross-Origin Resource Sharing (CORS):** Configured to accept requests from Flutter Web, Android emulators (`10.0.2.2`), and physical devices on local subnets.

---

## 🧪 Verified Test Coverage

This repository adheres to strict automated testing standards across both mobile and backend tiers.

### Mobile Tests (`mobile/test/cart_provider_test.dart`)
* `Initial cart should be empty`: Verifies zero items and zero total on boot.
* `Adding a product increases count and calculates total amount`: Verifies total calculation accuracy.
* `Adding duplicate items increments quantity rather than creating duplicate entries`: Prevents cart row pollution.
* `removeSingleItem decrements quantity before removing item`: Handles step-down quantity adjustments.
* `clear wipes all items`: Verifies state reset after checkout.
* `Product.fromJson deserialization`: Validates JSON schema mapping.

### Backend Tests (`backend.Tests/CatalogApiUnitTests.cs`)
* `GetProducts_ReturnsAllProducts_WhenNoFilterApplied`: Verifies baseline retrieval.
* `GetProducts_FiltersByCategoryCorrectly`: Verifies SQL query filtering.
* `CreateOrder_DeductsStock_AndCalculatesTotalAccurately`: Verifies transactional stock deduction and currency precision.
* `CreateOrder_ReturnsBadRequest_WhenInsufficientStock`: Verifies protection against inventory overselling.

---

## 🚀 Quickstart Guide

### 1. Run the Backend API (C# ASP.NET Core)
Prerequisites: [.NET SDK 8.0+](https://dotnet.microsoft.com/download)

```bash
cd backend
dotnet run
```
The API server will launch at `http://localhost:5000`. You can inspect and test the interactive Swagger documentation at:
```
http://localhost:5000/swagger
```

### 2. Run the Mobile Client (Flutter)
Prerequisites: [Flutter SDK 3.10+](https://flutter.dev/docs/get-started/install)

```bash
cd mobile
flutter pub get
flutter run
```
*Tip: Works out-of-the-box on Chrome/macOS/Windows desktop as well as iOS Simulator and Android Emulator.*

---

## 📂 Project Structure

```
flutter-aspnet-catalog-kit/
├── backend/                        # C# ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── ProductsController.cs   # GET /api/products, GET /api/products/{id}
│   │   └── OrdersController.cs     # POST /api/orders, GET /api/orders/{id}
│   ├── Data/
│   │   └── CatalogDbContext.cs     # Entity Framework Core DBContext
│   ├── Models/
│   │   ├── Product.cs              # Product entity definition
│   │   └── Order.cs                # Order & OrderItem entities
│   ├── Program.cs                  # WebApplication bootstrap & auto-seeding
│   ├── appsettings.json            # Connection strings & logging config
│   └── CatalogApi.csproj
│
├── backend.Tests/                  # xUnit test suite
│   ├── CatalogApiUnitTests.cs      # In-Memory DB controller & transactional tests
│   └── CatalogApiTests.csproj
│
├── mobile/                         # Flutter Cross-Platform Client
│   ├── lib/
│   │   ├── models/                 # Product and CartItem Dart models
│   │   ├── providers/              # CartProvider state management
│   │   ├── screens/
│   │   │   ├── catalog_screen.dart # Catalog grid, search, category chips
│   │   │   ├── product_detail_screen.dart # Detail view & specs
│   │   │   ├── cart_screen.dart    # Cart review & quantity editor
│   │   │   └── checkout_screen.dart# Customer form & order submission
│   │   ├── services/
│   │   │   └── api_service.dart    # HTTP service with resilient offline fallback
│   │   ├── widgets/
│   │   │   └── product_card.dart   # Reusable product card widget
│   │   └── main.dart               # Material 3 theme & MultiProvider setup
│   ├── test/
│   │   └── cart_provider_test.dart # Unit tests for cart logic & serialization
│   └── pubspec.yaml
│
└── README.md
```

---

## 💼 Upwork / Client Proposal Snippet

If you are applying for Flutter or .NET mobile/backend roles on Upwork, Freelancer, or Contra, you can reference this repository as concrete proof of work:

> *"Hi, I have production experience building cross-platform mobile apps with Flutter backed by clean C# ASP.NET Core APIs.*  
> *I recently published an open-source reference implementation showcasing full product catalog browsing, responsive grid layouts, reactive cart state management, checkout validation, and atomic stock deduction via Entity Framework Core:*  
> *https://github.com/mzulfaas/flutter-aspnet-catalog-kit*  
> *I communicate asynchronously via chat, provide screen recordings of working features on my local emulator, and write clean, test-covered code."*

---

## 📄 License
MIT License. Free for commercial and personal usage. Built by [Muhamad Zulfa](https://github.com/mzulfaas).

---

## 📦 Commercial Bundle & Book

* **Ready-to-Deploy Commercial Package:** [All Commercial Kits & Boilerplates on Gumroad](https://mzulfaas.gumroad.com)
* **Flutter Interview Book on Amazon:** [The Flutter & Mobile Systems Interview Playbook (2027 Edition) ($9.99)](https://www.amazon.com/dp/B0HV54CB8S)
* **Book on Amazon Kindle:** [Production Web Scraping & Resilient Data Pipelines ($9.99)](https://www.amazon.com/dp/B0HSQJFPGZ)
* **More Tools & Datasets:** [mzulfaas.gumroad.com](https://mzulfaas.gumroad.com)
