# Part 1 — AI-Assisted Development Prompts & Workflow

Below are the structured prompts used to design, implement, verify, and refactor the **Campus Library & Study Room Monolith**:

### Prompt 1: Architecture & Domain Specification
> "Design a single-deployable Java 17 Spring Boot 3 monolithic application for a Campus Library & Study Room Reservation System using Spring Web, Spring Data JPA, and an in-memory H2 database. Define clear layered package boundaries (`controller`, `pattern`, `model`, `repository`, `dto`) so all business logic resides cleanly in a domain layer rather than HTTP controllers."

### Prompt 2: Embedding 7 GoF Design Patterns
> "Implement seven distinct Gang of Four design patterns inside `com.campus.library.pattern`:
> 1. Singleton (`LibraryConfigManager`) using Bill Pugh initialization-on-demand for thread-safe library policy settings.
> 2. Factory Method (`LoanPolicyFactory`) returning Student, Faculty, and Guest `LoanPolicy` objects.
> 3. Strategy (`FineCalculationStrategy`) with Standard, ExamWeekWaiver, and FacultyGrace fine algorithms.
> 4. Observer (`LibraryEventPublisher` + `EmailAlertObserver` and `AuditLogObserver`) for domain events.
> 5. Builder (`ReservationTicket.Builder`) for validated study room reservations with optional projector/whiteboard/accessibility flags.
> 6. Decorator (`BookCheckoutDecorator`) wrapping `BaseBookCheckout` with optional `DamageInsuranceDecorator` and `PrintedSlipDecorator`.
> 7. Facade (`LibraryOperationsFacade`) coordinating checkout, return, and reservation workflows."

### Prompt 3: Refactoring Initial Procedural Code
> "Inspect `LegacyLibraryController` and refactor all nested `if/else` conditionals, hardcoded constants, and inline console notifications out of the controller. Make `LibraryController` a thin REST adapter delegating to `LibraryOperationsFacade`, enforce Bean Validation on request DTOs, and centralize exception handling via `@ExceptionHandler`."

### Prompt 4: Automated Unit & Acceptance Testing
> "Generate JUnit 5 unit tests covering each of the 7 design patterns in isolation (`SingletonAndFactoryTest`, `FineStrategyAndDecoratorTest`, `ObserverAndBuilderTest`) plus full Spring Boot `@AutoConfigureMockMvc` acceptance tests (`LibraryAcceptanceTest`) verifying end-to-end HTTP borrow, overdue return fine calculation, audit trail recording, and double-booking conflict rejection."
