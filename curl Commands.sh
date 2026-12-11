# 1. List seeded catalog
curl -s http://localhost:8080/api/library/books

# 2. Borrow a book with Damage Insurance + Printed Slip
curl -s -X POST http://localhost:8080/api/library/loans/borrow \\
  -H "Content-Type: application/json" \\
  -d '{"memberCode":"STU-1001","isbn":"978-0134685991","includeDamageInsurance":true,"includePrintedSlip":true}'

# 3. Return the book 4 days overdue
curl -s -X POST http://localhost:8080/api/library/loans/return \\
  -H "Content-Type: application/json" \\
  -d '{"loanId":1,"returnDate":"2026-12-30"}'

# 4. Reserve a study room
curl -s -X POST http://localhost:8080/api/library/rooms/reserve \\
  -H "Content-Type: application/json" \\
  -d '{"roomCode":"ROOM-302","memberCode":"FAC-2001","reservationDate":"2026-12-15","timeSlot":"14:00-16:00","groupSize":4,"projectorIncluded":true,"whiteboardIncluded":true,"accessibleDeskRequired":false}'