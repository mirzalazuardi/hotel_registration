# HotelRegistration API

A minimal in-memory hotel registration system built with Ruby, Sinatra, and RSpec.

## Setup
```
solutions/bin/setup
```

## Run
```
solutions/bin/hotel_registration  # starts on http://localhost:8080
```

## Test
```
solutions/bin/run_functional_tests
```

## Assumptions

- **In-memory storage**: All data is stored in memory and will be lost when the server stops
- **Single hotel instance**: The system manages one hotel at a time (POST /hotel resets the entire system)
- **Sequential room allocation**: Rooms are assigned sequentially starting from 1
- **No authentication**: All endpoints are publicly accessible
- **No persistence**: No database or file-based storage is used
- **Idempotent operations**: Checking in the same guest multiple times will allocate new rooms each time
- **Case-sensitive names**: Guest names and districts are case-sensitive
- **No partial updates**: All operations are complete (no PATCH endpoints)

All logic is designed with TDD and SOLID principles.

## Design Decisions

### Architecture
- **Separation of Concerns**: Business logic (`Hotel` class) is completely decoupled from the web layer (`Server` class)
  - `Hotel` (lib/hotel_registration/hotel.rb:6-60) handles all core registration logic
  - `Server` (lib/hotel_registration/server.rb:8-78) manages HTTP routing and JSON serialization
  - **Trade-off**: More classes to maintain, but enables easier testing and future extensibility

### Data Structure
- **Array-based Storage**: Rooms are stored as a simple array where index represents room position
  - `@rooms = Array.new(room_count)` (lib/hotel_registration/hotel.rb:14)
  - Nil values represent vacant rooms, hash values represent occupied rooms
  - **Trade-off**: O(n) search for vacant rooms but O(1) access by room number. Acceptable for small hotel sizes (< 1000 rooms)
  - **Alternative considered**: Hash-based storage would provide O(1) vacant room lookup but loses the intuitive sequential numbering

### Error Handling
- **Custom Exception for Hotel Full**: Uses `HotelFullError` exception (lib/hotel_registration/hotel.rb:4)
  - Caught at the web layer (lib/hotel_registration/server.rb:31-32) to return appropriate JSON error
  - **Trade-off**: Exception-based control flow vs return codes. Exceptions chosen for clearer separation between success and error paths

### Input Sanitization
- **Whitespace Stripping**: Names and districts are stripped of leading/trailing whitespace (lib/hotel_registration/hotel.rb:18-19)
  - Prevents accidental duplicates from whitespace differences
  - **Trade-off**: Loses original formatting but improves data consistency

### Checkout Behavior
- **Silent Failure on Invalid Room**: Checkout returns nil for invalid room numbers (lib/hotel_registration/hotel.rb:30)
  - **Trade-off**: Idempotent checkout operations vs explicit error messaging. Chosen for simplicity and RESTful consistency

### Singleton Hotel Instance
- **Class-level Hotel Instance**: Single hotel instance shared across all requests (lib/hotel_registration/server.rb:72-74)
  - **Trade-off**: Not thread-safe for concurrent modifications, but simple and sufficient for development/demo purposes
  - **Production consideration**: Would require mutex locks or per-thread instances for concurrent environments

## API Design Trade-offs

### POST /hotel Resets System
- Creating a new hotel completely replaces the existing one
- **Trade-off**: Simplicity vs data safety. Chosen for ease of testing and demo resets

### Room Number Offset
- Room numbers start at 1 (customer-facing) while array indices start at 0 (internal)
- Conversion happens at the boundary: `index + 1` for output, `room_number - 1` for input
- **Trade-off**: Slight complexity vs intuitive customer experience (hotels don't have "room 0")

### GET /guest/:name/room Returns Error JSON
- Returns `{"error": "Not found"}` instead of 404 status code (lib/hotel_registration/server.rb:62)
- **Trade-off**: Consistent JSON responses vs proper HTTP semantics
- **Design rationale**: Maintains uniform JSON response structure across all endpoints
