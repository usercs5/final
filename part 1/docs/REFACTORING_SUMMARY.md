# Part 1 — Refactoring Summary & Request-to-Response Execution Flow

## 1. Before vs. After Refactoring

| Dimension | Before Refactoring (`LegacyLibraryController.java`) | After Refactoring (Final Architecture) | Design & Maintainability Benefit |
| :--- | :--- | :--- | :--- |
| **Controller Responsibility** | Fat controller performing input parsing, policy branching, fine math, and DB writes directly. | Thin `LibraryController` handling only HTTP routing, DTO validation (`@Valid`), and status mapping. | Strict Separation of Concerns; REST layer can evolve independently of domain rules. |
| **Tier & Fine Logic** | Nested `if/else` blocks checking `"STUDENT"`, `"FACULTY"`, and `examWeek` booleans. | Polymorphic `LoanPolicyFactory` (Factory Method) and `FineCalculationStrategy` (Strategy). | Open/Closed Principle: adding a new tier (e.g., `ALUMNI`) requires zero edits to existing checkout/return flows. |
| **Checkout Add-Ons** | Hardcoded boolean flags adding magic numbers (`1.10`, `0.25`) inside a single method. | Composable `BookCheckoutDecorator` chain (`BaseBookCheckout` -> `DamageInsuranceDecorator` -> `PrintedSlipDecorator`). | Single Responsibility & runtime composability without subclass explosion. |
| **Side Effects** | Inline `System.out.println` calls mixed inside transaction logic. | Event-driven `LibraryEventPublisher` dispatching `LibraryEvent` records to `EmailAlertObserver` and `AuditLogObserver`. | Zero coupling between core persistence and secondary notifications/auditing. |
| **Room Reservation** | Multi-parameter method prone to invalid states and missing field checks. | Fluent `ReservationTicket.Builder` validating capacity against `LibraryConfigManager` (Singleton). | Guarantees immutable, valid domain tickets at construction time. |

## 2. How the Final Code Works (Request to Response)
1. **HTTP Ingress:** Client sends `POST /api/library/loans/borrow` with JSON `{ "memberCode": "STU-1001", "isbn": "978-0134685991", "includeDamageInsurance": true, "includePrintedSlip": true }`.
2. **Validation & Delegation:** `LibraryController.borrowBook()` validates non-blank fields via Jakarta `@Valid` and invokes `LibraryOperationsFacade.borrowBook()`.
3. **Entity Lookup & Policy Creation:** `LibraryOperationsFacade` loads `Member` and `Book` via JPA repositories, checks stock, and asks `LoanPolicyFactory` for the tier's `LoanPolicy` (`StudentLoanPolicy` -> 14-day loan, max 5 books).
4. **Dynamic Decoration:** `BaseBookCheckout` is wrapped in `DamageInsuranceDecorator` (`2%` of replacement value) and `PrintedSlipDecorator` (`+$0.25`), computing total service fee and itemized summary.
5. **Atomic Persistence:** Inventory is decremented and `LoanRecord` is persisted inside a single `@Transactional` boundary in H2.
6. **Observer Notification:** `LibraryEventPublisher` broadcasts a `BOOK_BORROWED` event to `EmailAlertObserver` and `AuditLogObserver`.
7. **HTTP Egress:** `LibraryController` wraps the saved `LoanRecord` in `ApiResponse<LoanRecord>` and returns `201 Created`.
