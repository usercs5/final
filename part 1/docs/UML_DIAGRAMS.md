# Part 1 — UML Diagrams (Campus Library & Study Room Monolith)

## 1. Use Case Diagram
```mermaid
flowchart LR
    Student((Student))
    Faculty((Faculty))
    Guest((Guest))
    Librarian((Librarian Admin))

    subgraph Campus Library Monolith
        UC1([UC1: Browse Book Catalog])
        UC2([UC2: Checkout Book with Add-Ons])
        UC3([UC3: Return Book & Compute Overdue Fine])
        UC4([UC4: Reserve Study Room])
        UC5([UC5: Toggle Exam Week Policy])
        UC6([UC6: Inspect Compliance Audit Trail])
    end

    Student --> UC1
    Student --> UC2
    Student --> UC3
    Student --> UC4
    Faculty --> UC1
    Faculty --> UC2
    Faculty --> UC3
    Faculty --> UC4
    Guest --> UC1
    Guest --> UC2
    Guest --> UC3
    Librarian --> UC5
    Librarian --> UC6
```

## 2. Class Diagram (7 Design Patterns)
```mermaid
classDiagram
    class LibraryController {
        -LibraryOperationsFacade facade
        +borrowBook(BorrowRequest)
        +returnBook(ReturnRequest)
        +reserveRoom(ReservationRequest)
    }

    class LibraryOperationsFacade {
        <<Facade>>
        -LoanPolicyFactory policyFactory
        -LibraryEventPublisher eventPublisher
        +borrowBook(BorrowRequest) LoanRecord
        +returnBook(ReturnRequest) LoanRecord
        +reserveStudyRoom(ReservationRequest) StudyRoomReservation
    }

    class LibraryConfigManager {
        <<Singleton>>
        -double baseDailyOverdueRate
        -boolean examWeekMode
        +getInstance()$ LibraryConfigManager
    }

    class LoanPolicyFactory {
        <<Factory Method>>
        +createPolicy(MemberTier) LoanPolicy
    }
    class LoanPolicy {
        <<interface>>
        +getLoanDurationDays() int
        +getMaxConcurrentBooks() int
    }
    LoanPolicy <|.. StudentLoanPolicy
    LoanPolicy <|.. FacultyLoanPolicy
    LoanPolicy <|.. GuestLoanPolicy
    LoanPolicyFactory --> LoanPolicy

    class FineCalculationStrategy {
        <<Strategy>>
        +calculateFine(long, double) double
    }
    FineCalculationStrategy <|.. StandardFineStrategy
    FineCalculationStrategy <|.. ExamWeekWaiverFineStrategy
    FineCalculationStrategy <|.. FacultyGraceFineStrategy

    class BookCheckoutComponent {
        <<Decorator>>
        +getDescription() String
        +getServiceCost() double
    }
    BookCheckoutComponent <|.. BaseBookCheckout
    BookCheckoutComponent <|.. BookCheckoutDecorator
    BookCheckoutDecorator <|-- DamageInsuranceDecorator
    BookCheckoutDecorator <|-- PrintedSlipDecorator

    class ReservationTicket {
        <<Builder>>
        +Builder
    }

    class LibraryEventPublisher {
        <<Observer Subject>>
        +publish(LibraryEvent)
    }
    class LibraryEventListener {
        <<Observer>>
        +onLibraryEvent(LibraryEvent)
    }
    LibraryEventListener <|.. EmailAlertObserver
    LibraryEventListener <|.. AuditLogObserver
    LibraryEventPublisher o-- LibraryEventListener

    LibraryController --> LibraryOperationsFacade
    LibraryOperationsFacade --> LoanPolicyFactory
    LibraryOperationsFacade --> FineCalculationStrategy
    LibraryOperationsFacade --> BookCheckoutComponent
    LibraryOperationsFacade --> ReservationTicket
    LibraryOperationsFacade --> LibraryEventPublisher
    LibraryOperationsFacade --> LibraryConfigManager
```

## 3. Sequence Diagram: Request to Response (`POST /api/library/loans/borrow`)
```mermaid
sequenceDiagram
    actor Client
    participant Ctrl as LibraryController
    participant Facade as LibraryOperationsFacade
    participant Factory as LoanPolicyFactory
    participant Dec as BookCheckoutDecorator
    participant Repo as JPA Repositories (H2)
    participant Pub as LibraryEventPublisher
    participant Obs as Email & Audit Observers

    Client->>Ctrl: POST /api/library/loans/borrow
    Ctrl->>Facade: borrowBook(BorrowRequest)
    Facade->>Repo: findByMemberCode & findByIsbn
    Facade->>Factory: createPolicy(MemberTier.STUDENT)
    Factory-->>Facade: StudentLoanPolicy (14 days, max 5)
    Facade->>Dec: BaseBookCheckout -> DamageInsurance -> PrintedSlip
    Dec-->>Facade: description + total serviceFee ($1.35)
    Facade->>Repo: decrement copies & save(LoanRecord)
    Facade->>Pub: publish(BOOK_BORROWED)
    Pub->>Obs: onLibraryEvent(event)
    Facade-->>Ctrl: LoanRecord
    Ctrl-->>Client: HTTP 201 Created (ApiResponse)
```
