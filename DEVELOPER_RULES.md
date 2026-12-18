# Developer Rules & Coding Standards

Same rules as the Distributor app, so both Flutter apps read alike.

## 1. Directory Structure & MVC Pattern
We follow the GetX-based MVC (Model-View-Controller) design pattern:
- **Model**: Data structures and serialization logic, located in `lib/features/<feature_name>/model/`
- **View/Presentation**: UI screens and views, located in `lib/features/<feature_name>/presentation/`
- **Controller**: Business logic and state management, located in `lib/features/<feature_name>/controller/`

## 2. Frontend File Size Limit (Max 150 Lines)
- Screen/view files stay at **150 lines or fewer**.
- When a screen grows past that, move sections into `lib/features/<feature_name>/presentation/widget/`.

## 3. Code Reuse & Component Promotion
- Do not duplicate code. Reuse widgets.
- A widget used by more than one feature lives in `lib/core/component/`.

## 4. State Management
- GetX controllers hold the state (`Rx` values, `Obx`).
- API calls and business rules stay in controllers and `data/` classes, never in the view.
