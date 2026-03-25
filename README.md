# StayBooker

A vacation rental booking platform built as an **OrchardCore CMS module** (.NET) with a native **SwiftUI iOS** client. Guests search and book properties, write verified reviews, message hosts, and manage trips — all backed by a permission-aware API with a full CMS admin panel.

---

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
  - [Backend Setup](#backend-setup)
  - [iOS Setup](#ios-setup)
- [API Reference](#api-reference)
- [Data Architecture](#data-architecture)
- [Permissions & Roles](#permissions--roles)
- [Development Notes](#development-notes)
- [Screenshots](#screenshots)
- [Contributing](#contributing)
- [License](#license)

---

## Architecture Overview

```
┌───────────────────────────────────────────────────────────────┐
│                      StayBooker iOS App                       │
│  Explore (list/map)   Property Detail   Booking Flow          │
│  Saved Favorites      Messaging         Reviews   Profile     │
└──────────────────────┬────────────────────────────────────────┘
                       │ HTTPS / Bearer Token
                       ▼
┌───────────────────────────────────────────────────────────────┐
│         OrchardCore CMS — StayBooker.Stays Module             │
│                                                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │  REST API                                             │   │
│  │  GET  /api/stays/properties      Search + filter      │   │
│  │  GET  /api/stays/properties/{id} Property detail      │   │
│  │  POST /api/stays/bookings        Create booking       │   │
│  │  GET  /api/stays/bookings        User's bookings      │   │
│  │  PUT  /api/stays/bookings/{id}   Update booking       │   │
│  │  POST /api/stays/reviews         Post review          │   │
│  │  GET  /api/stays/reviews/{propId}Property reviews     │   │
│  └───────────────────────────────────────────────────────┘   │
│                                                               │
│  ContentItems (CMS): StayProperty, RoomType, AvailWindow      │
│  Records (YesSql):   BookingRecord, ReviewRecord,             │
│                      FavoriteRecord, MessageThreadRecord       │
│  Indexes:            Property, Booking, Review, Fav, Thread   │
│  Permissions:        RBAC via OrchardCore                     │
└──────────────────────┬────────────────────────────────────────┘
                       │
                       ▼
          YesSql (SQLite dev / SQL Server prod)
          OrchardCore Admin UI (/admin)
```

---

## Features

### Guests
- Search properties by destination, dates, guest count, and room type
- Advanced filters: price range, star rating, amenities, cancellation policy
- Toggle between list and map views
- View detailed property pages with photo gallery, amenities, and availability
- Book properties with full guest information and pricing breakdown
- Track booking status: pending → confirmed → completed / cancelled
- Write reviews — gated to verified completed stays only
- Save favourite properties
- Message hosts directly

### Hosts / Administrators
- Manage property listings via CMS admin panel
- Review and approve/cancel bookings (`/admin`)
- Full audit trail on all content changes (OrchardCore versioning)
- Role-based access — guests cannot manage others' bookings

---

## Tech Stack

| Layer | Technology |
|---|---|
| Backend framework | ASP.NET Core + OrchardCore CMS |
| Module pattern | OrchardCore Content Parts + MVC Controllers |
| Data (editorial) | YesSql ContentItems (StayProperty, RoomType) |
| Data (operational) | YesSql Records (BookingRecord, ReviewRecord, etc.) |
| Authentication | OrchardCore Bearer Token (`Api` scheme) |
| Authorization | OrchardCore Permissions + `[Authorize]` |
| iOS minimum | iOS 17+ |
| iOS framework | SwiftUI + `@Observable` |
| iOS state | Protocol-based `StayRepository` + Mock implementation |
| Deep linking | `DeepLinkRouter` for marketing campaigns |

---

## Project Structure

```
StayBooker/
├── screenshots/                    # App screenshots for reference
├── Backend/
│   └── StayBooker.Stays/           # OrchardCore module
│       ├── Models/
│       │   ├── StayPropertyPart.cs # Property content part (rooms, amenities, location)
│       │   ├── BookingRecord.cs    # Transactional booking data (YesSql record)
│       │   └── ApiDtos.cs          # C# record-based request/response DTOs
│       ├── Controllers/
│       │   ├── PropertiesApiController.cs  # Search, detail, favorites
│       │   ├── BookingsApiController.cs    # CRUD + status transitions
│       │   ├── BookingsAdminController.cs  # CMS admin booking management
│       │   └── ReviewsApiController.cs     # Create + list reviews
│       ├── Services/
│       │   └── PropertyMapper.cs   # Single DTO conversion point
│       ├── Drivers/
│       │   └── StayPropertyPartDriver.cs  # Admin form rendering
│       ├── Indexes/
│       │   └── StayIndexes.cs      # 5 index providers for fast queries
│       ├── Migrations/
│       │   └── StayMigrations.cs   # Schema + content type definitions
│       ├── StayPermissions.cs      # RBAC permission definitions
│       ├── AdminMenu.cs            # Admin navigation integration
│       └── Startup.cs              # DI registrations
└── iOS/
    ├── StayBooker.xcodeproj
    └── StayBooker/
        ├── App/
        │   ├── StayBookerApp.swift      # App entry point
        │   └── DeepLinkRouter.swift     # URL scheme routing
        ├── Core/
        │   ├── Repositories/
        │   │   ├── StayRepository.swift      # Protocol definition
        │   │   ├── MockStayRepository.swift  # Offline mock implementation
        │   │   └── SampleData.swift          # Realistic test data
        │   └── Models/
        │       ├── Property.swift
        │       └── Booking.swift
        ├── Features/
        │   ├── Explore/             # Home feed with list/map toggle
        │   ├── Search/              # Filter sheet + map results
        │   ├── PropertyDetail/      # Full property view
        │   ├── Booking/             # Booking flow form
        │   ├── Bookings/            # My trips list
        │   ├── Messaging/           # Host ↔ guest chat threads
        │   ├── Reviews/             # Write + browse reviews
        │   ├── Saved/               # Saved properties
        │   └── Profile/             # User profile + settings
        └── UI/
            ├── Components/
            │   └── RemoteImage.swift
            └── Styles/
                └── Theme.swift       # Centralized design tokens
```

---

## Prerequisites

### Backend
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) or later

### iOS
- macOS 13 (Ventura) or later
- Xcode 15 or later
- iOS 17+ simulator or physical device

---

## Getting Started

### Backend Setup

`StayBooker.Stays` is an OrchardCore module. Add it to an OrchardCore host project:

**1. Reference the module:**
```xml
<ProjectReference Include="../StayBooker.Stays/StayBooker.Stays.csproj" />
```

**2. Enable the module in your OrchardCore setup recipe or admin panel.**

**3. Run:**
```bash
dotnet run --project YourHost.csproj
```

Admin panel: `/admin` — Booking management under **StayBooker → Bookings**

---

### iOS Setup

1. Open `iOS/StayBooker.xcodeproj` in Xcode.
2. Select a simulator or connected device (iOS 17+).
3. To connect to a running backend, update the base URL in the live repository implementation and switch from `MockStayRepository` to the live implementation in `StayBookerApp.swift`.
4. Press **Run** (`⌘R`).

The app uses `MockStayRepository` by default, enabling full offline development with realistic sample data including properties in Lisbon, Paris, and Tokyo.

---

## API Reference

All endpoints are prefixed with `/api/stays`.

### Properties

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/properties` | Public | Search properties (`?destination=`, `?checkIn=`, `?checkOut=`, `?guests=`, `?minPrice=`, `?maxPrice=`, `?rating=`, `?amenities=`) |
| `GET` | `/properties/{id}` | Public | Full property detail with rooms and availability |
| `POST` | `/properties/{id}/favorite` | Bearer | Toggle saved/unsaved |

### Bookings

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `POST` | `/bookings` | Bearer | Create a booking (generates `SB-XXXXXX` reference) |
| `GET` | `/bookings` | Bearer | List current user's bookings |
| `GET` | `/bookings/{id}` | Bearer | Single booking detail |
| `PUT` | `/bookings/{id}` | Bearer | Update status (confirm / cancel) |

**Create booking request:**
```json
{
  "propertyId": "...",
  "roomTypeId": "...",
  "checkIn": "2025-07-01",
  "checkOut": "2025-07-08",
  "adults": 2,
  "children": 0,
  "guestName": "Jane Doe",
  "guestEmail": "jane@example.com",
  "guestPhone": "+1-555-0100",
  "specialRequests": "Late check-in please"
}
```

### Reviews

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `POST` | `/reviews` | Bearer (completed booking required) | Post a review |
| `GET` | `/reviews/{propertyId}` | Public | List reviews for a property |

**Post review request:**
```json
{
  "propertyId": "...",
  "bookingId": "...",
  "rating": 5,
  "title": "Wonderful stay",
  "body": "The apartment was spotless and the location was perfect.",
  "cleanlinessRating": 5,
  "locationRating": 5,
  "valueRating": 4
}
```

---

## Data Architecture

The module uses a deliberate split between two storage strategies:

| Type | Examples | Managed via |
|---|---|---|
| **ContentItems** | `StayProperty`, `RoomType`, `AvailabilityWindow` | OrchardCore CMS (editorial) |
| **Records** | `BookingRecord`, `ReviewRecord`, `FavoriteRecord`, `MessageThreadRecord` | YesSql documents (operational) |

ContentItems are managed by hosts through the CMS admin UI. Records are created by guests at runtime through the API. This separation means editorial content (property descriptions, photos, amenities) and operational data (bookings, messages) are independently stored and queried.

---

## Permissions & Roles

| Role | Capabilities |
|---|---|
| **Anonymous** | Search properties, read reviews |
| **Authenticated** | All anonymous + book, review (verified), favorite, message |
| **Administrator** | All authenticated + manage all bookings, moderate reviews |

---

## Development Notes

**Review eligibility gating**
`ReviewsApiController` verifies that a `BookingRecord` exists for the user with status `Completed` and matching `propertyId` before accepting a review. This prevents unverified reviews.

**Booking reference codes**
`BookingRecord` generates a `SB-XXXXXX` reference on creation using a random 6-character alphanumeric suffix. References are displayed in confirmation screens and booking history.

**Deep linking**
`DeepLinkRouter` handles URL scheme links (e.g. `staybooker://property/abc123`) for use in marketing emails and push notifications. Add new routes by extending the router's `handle(_:)` method.

---

## Screenshots

| Home | Search Filters | Property Detail |
|---|---|---|
| ![Home](screenshots/m1_home.png) | ![Filters](screenshots/m2_filters.png) | ![Detail](screenshots/m3_detail.png) |

| Booking | My Bookings | Reviews |
|---|---|---|
| ![Booking](screenshots/m4_booking.png) | ![Bookings](screenshots/m5_bookings.png) | ![Reviews](screenshots/m6_reviews.png) |

---

## Contributing

1. Fork the repository and create a feature branch from `main`.
2. Follow OrchardCore module conventions for backend changes.
3. Follow the existing MVVM + protocol-repository pattern for iOS changes.
4. Open a pull request with a clear description.

---

## License

This project is licensed under the [MIT License](../LICENSE).
