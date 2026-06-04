# Project Handoff: Eagle CRM - Salon & Spa Management

## Project Overview
Eagle CRM is an enterprise-grade, multi-tenant Salon & Spa management application built with Flutter. It follows **Clean Architecture** (Feature-first) and **MVVM** patterns, using **BLoC** for state management and **injectable/get_it** for Dependency Injection.

## Architecture & Infrastructure (Completed)
- **Phase 1: Clean Architecture Refactoring**: Standardized directory structure (`core/`, `features/`). Absolute imports enforced. Architecture diagram generated.
- **Phase 2: Dependency Injection**: Fully automated using `injectable`. Manual container removed.
- **Phase 3: Environment Configuration**: Multi-environment support (`dev`, `qa`, `staging`, `prod`) using `AppConfig`.
- **Phase 4: API Layer**: `Dio` configured with `AuthInterceptor`, `LoggingInterceptor`, `RetryInterceptor`, and `RefreshTokenInterceptor`.
- **Phase 5: API Response Wrapper**: Generic `ApiResponse<T>`, `PaginationInfo`, and `ApiErrorParser`.
- **Phase 6: Global Error Handling**: Custom `AppException` hierarchy and `Failure` mapping. `ErrorHandler` utility for UI feedback.
- **Phase 7: Secure Storage**: `SecureStorageService` implemented using `flutter_secure_storage` for tokens and user data.
- **Phase 8: Authentication Module**: Login, Logout, Session validation, and Token Refresh flow implemented with persistent storage.
- **Phase 9: Firebase Integration**: Analytics, Crashlytics, Performance Monitoring, and Messaging (FCM) setup.
- **Phase 10: Global Analytics**: `AnalyticsService` abstraction for unified event tracking.
- **Phase 11: Route Observer**: Automatic screen view tracking integrated with `GoRouter`.

## Features Implemented
- **Phase 12: Splash Screen**: Automatic session check and redirection logic.
- **Phase 13: Login Screen**: Form validation, secure entry, and professional UI.
- **Phase 14: Dashboard**: Real-time metrics (Revenue, Bookings, Active Staff), Activity Feed, and Quick Actions.
- **Phase 15: Booking Entity Design**: Defined core `Booking` data structures, `BookingStatus`, and `PaymentStatus` enums.
- **Phase 16: Booking Management**: Full CRUD Repository, Data Sources (Remote + Isar Local), and `BookingBloc`.
- **Phase 17: Booking Status Workflow**: Implemented state machine transitions (Check In -> Start Service -> Complete Service -> Close).

## Current Status
**Phase 18 (Customer Module)** is in progress. 
- **Done**: Repository updates, Remote/Local data source updates, Use Cases (`GetCustomers`, `AddCustomer`, `GetDetails`).
- **Next Step**: Implement/Enhance `CustomerBloc` and build the `CustomerListPage` and `CustomerDetailsPage`.

## Remaining Phases (Summary)
- **Phase 19-23**: Customer History, Before/After Images (Cloud Storage), Feedback Module with RBAC visibility.
- **Phase 24-27**: Staff Module (CRUD, Profile metrics, Monthly Ranking system).
- **Phase 28-31**: Attendance (Geo-timestamp), Leave Management, and Salary Deduction Engine.
- **Phase 32-35**: Offers, Packages (usage tracking), WhatsApp Automation Layer, and Payment Module.
- **Phase 36-43**: Advanced Offline-First features (Background sync, conflict resolution, connectivity monitoring).
- **Phase 44-53**: Push Notifications, Settings, Role-Based Access Control (Admin/Manager/Staff), reusable Pagination/Search frameworks, Localization.
- **Phase 54-60**: Full Event Tracking, deep Security hardening (SSL Pinning), and comprehensive Test Coverage (Unit, Widget, Integration).

## Key Commands
- **Build Runner**: `dart run build_runner build --delete-conflicting-outputs`
- **Analysis**: `flutter analyze`
- **Tests**: `flutter test`

## Important Files
- `lib/core/config/injection.dart`: DI entry point.
- `lib/core/routes/app_router.dart`: Navigation configuration.
- `lib/core/config/app_config.dart`: Environment settings.
- `lib/core/network/api_client.dart`: Dio wrapper.
- `lib/core/storage/secure_storage_service.dart`: Security layer.
