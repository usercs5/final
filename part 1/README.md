# Part 1 — Campus Library & Study Room Reservation System (Monolith)

> **Video Walkthrough Link:** `[INSERT_PUBLIC_YOUTUBE_OR_DRIVE_LINK_HERE]` *(Segment 1: 00:00 – 05:30)*

## 1. Project Context & Requirements
University libraries manage physical book circulation, tier-based borrowing limits, seasonal fine waivers (such as finals week), and collaborative study rooms within a single campus administrative unit. A **single-deployable Monolithic architecture** is ideal here because all operations share strong ACID transactional consistency over a unified catalog and member database without network serialization overhead.

### Functional Requirements
- **FR1:** Retrieve the live library book catalog with copy counts and replacement values.
- **FR2:** Checkout books enforcing member-tier borrowing limits (`STUDENT`, `FACULTY`, `GUEST`) and optional checkout add-ons.
- **FR3:** Process book returns and compute overdue fines dynamically based on member tier and academic calendar mode.
- **FR4:** Reserve study rooms with optional equipment (projector, whiteboard, accessible desk) while preventing double-bookings.
- **FR5:** Record an immutable audit trail and dispatch member notifications for every state-changing action.

### Non-Functional Requirements
- **NFR1 (Single Deployable):** Packaged as one self-contained Spring Boot JAR with an embedded H2 database.
- **NFR2 (Maintainability):** Clean separation between REST controllers, Facade orchestration, GoF design patterns, and JPA repositories.
- **NFR3 (Verifiability):** Automated JUnit 5 unit tests and Spring `MockMvc` acceptance tests.

## 2. Use Cases
- **UC1 — Browse Catalog:** Any member queries `GET /api/library/books` to inspect available copies.
- **UC2 — Checkout Book:** Member submits `POST /api/library/loans/borrow`; system verifies quota via `LoanPolicyFactory`, applies `BookCheckoutDecorator` add-ons, decrements inventory, and fires `BOOK_BORROWED`.
- **UC3 — Return Book & Assess Fine:** Member submits `POST /api/library/loans/return`; system selects `FineCalculationStrategy` using `LibraryConfigManager` state, restores inventory, and fires `BOOK_RETURNED`.
- **UC4 — Reserve Study Room:** Member submits `POST /api/library/rooms/reserve`; system validates slot availability, constructs ticket via `ReservationTicket.Builder`, and fires `ROOM_RESERVED`.

## 3. Architecture & UML Diagrams
See [`docs/UML_DIAGRAMS.md`](docs/UML_DIAGRAMS.md) for full Mermaid **Use Case**, **Class**, and **Sequence** diagrams.

```
[REST Client] ---> [LibraryController] ---> [LibraryOperationsFacade]
                                                   |
       +-------------------+-----------------------+-----------------------+
       v                   v                       v                       v
[LoanPolicyFactory] [FineStrategy]      [CheckoutDecorator]     [ReservationBuilder]
                                                   |
                                      [Spring Data JPA / H2 DB]
                                                   |
                                        [LibraryEventPublisher]
                                           /               \
                                [EmailAlertObserver] [AuditLogObserver]
```

## 4. Seven Design Patterns Implemented

| # | Pattern | Class / Package | Why It Fits the Problem |
| :- | :--- | :--- | :--- |
| 1 | **Singleton** | `pattern.singleton.LibraryConfigManager` | Centralizes global overdue rates, room capacity, and exam-week flags in one thread-safe instance. |
| 2 | **Factory Method** | `pattern.factory.LoanPolicyFactory` | Encapsulates creation of `StudentLoanPolicy`, `FacultyLoanPolicy`, and `GuestLoanPolicy` without `if/else` clutter. |
| 3 | **Strategy** | `pattern.strategy.FineCalculationStrategy` | Allows runtime swapping between `StandardFineStrategy`, `ExamWeekWaiverFineStrategy`, and `FacultyGraceFineStrategy`. |
| 4 | **Observer** | `pattern.observer.LibraryEventPublisher` | Decouples core transactions from `EmailAlertObserver` and `AuditLogObserver` side effects. |
| 5 | **Builder** | `pattern.builder.ReservationTicket` | Safely constructs immutable room reservation tickets with optional amenities and capacity validation. |
| 6 | **Decorator** | `pattern.decorator.BookCheckoutDecorator` | Dynamically stacks `DamageInsuranceDecorator` and `PrintedSlipDecorator` onto `BaseBookCheckout`. |
| 7 | **Facade** | `pattern.facade.LibraryOperationsFacade` | Shields `LibraryController` behind a unified transaction workflow coordinating all subsystems. |

## 5. Refactoring Summary & AI Prompts
- **Refactoring Details:** See [`docs/REFACTORING_SUMMARY.md`](docs/REFACTORING_SUMMARY.md) and [`docs/before_refactor/LegacyLibraryController.java`](docs/before_refactor/LegacyLibraryController.java).
- **AI Prompts Log:** See [`docs/PROMPTS_AND_AI_WORKFLOW.md`](docs/PROMPTS_AND_AI_WORKFLOW.md).

## 6. Setup, Run & Test Instructions
### Prerequisites
- Java 17+ and Maven 3.8+

### Run All Unit & Acceptance Tests
```bash
mvn clean test
```

### Start the Monolith Server
```bash
mvn spring-boot:run
```

### Sample Demo `curl` Commands
```bash
# 1. List seeded catalog
curl -s http://localhost:8080/api/library/books

# 2. Borrow a book with Damage Insurance + Printed Slip
curl -s -X POST http://localhost:8080/api/library/loans/borrow \
  -H "Content-Type: application/json" \
  -d '{"memberCode":"STU-1001","isbn":"978-0134685991","includeDamageInsurance":true,"includePrintedSlip":true}'

# 3. Return the book 4 days overdue
curl -s -X POST http://localhost:8080/api/library/loans/return \
  -H "Content-Type: application/json" \
  -d '{"loanId":1,"returnDate":"2026-12-30"}'

# 4. Reserve a study room
curl -s -X POST http://localhost:8080/api/library/rooms/reserve \
  -H "Content-Type: application/json" \
  -d '{"roomCode":"ROOM-302","memberCode":"FAC-2001","reservationDate":"2026-12-15","timeSlot":"14:00-16:00","groupSize":4,"projectorIncluded":true,"whiteboardIncluded":true,"accessibleDeskRequired":false}'
```
