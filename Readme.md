# EventHive Management System

> **PostgreSQL Database Project.** EventHive is an event management and ticket booking system that stores users, events, and bookings. It demonstrates relational database design, primary keys, foreign keys, constraints, and practical SQL queries.

## Project Overview

EventHive is a PostgreSQL database project for an event management and ticket booking platform.

It manages users, events, and ticket bookings. Users can register as attendees or organizers. Organizers can create and manage events, while attendees can book tickets for available events.

The database supports practical operations such as viewing booking history, finding events that have never been booked, filtering available tech events, and calculating ticket sales and revenue.

The project demonstrates relational database concepts together with four core SQL query techniques: `INNER JOIN`, `NOT EXISTS`, `WHERE`, and `GROUP BY` with `HAVING`.

---

## Design Considerations

- The database consists of three main tables: `users`, `events`, and `bookings`.
- A user can register as either an attendee or an organizer.
- One organizer can create multiple events, while each event belongs to one organizer.
- One attendee can make multiple bookings, while each booking belongs to one attendee.
- One event can have multiple bookings, and each booking belongs to one event.
- The `bookings` table connects attendees and events and stores additional information such as tickets booked, booking status, and total price.
- User roles are restricted to `attendee` and `organizer`.
- Booking statuses are restricted to `confirmed` and `cancelled`.
- Foreign keys maintain valid relationships between the tables.
- Check constraints prevent invalid values, such as negative prices, zero or negative ticket quantities, and invalid seat counts.
- Each event maintains its total seat capacity and currently available seats.
- A booking stores its `total_price` at booking time, preserving the original booking amount.
- All three tables include `created_at` and `updated_at` timestamps.
- Primary keys uniquely identify records, while unique constraints prevent duplicate user email addresses.

---

## Database Tables

### Users Table

Stores registered users of the EventHive platform, including attendees and organizers.

Attributes:

- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (Unique, required)
- `password` (required, hashed)
- `role` (attendee or organizer, default attendee)
- `created_at`
- `updated_at`

### Events Table

Stores event information created and managed by organizers.

Attributes:

- `id` (Primary Key, auto-generated)
- `title` (required)
- `description`
- `category` (required)
- `date` (required)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and total_seats)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing users)
- `created_at`
- `updated_at`

### Bookings Table

Stores ticket booking records made by attendees for events.

Attributes:

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing events)
- `attendee_id` (Foreign Key referencing users)
- `tickets_booked` (greater than 0)
- `total_price` (0 or more, two decimal places)
- `status` (confirmed or cancelled, default confirmed)
- `created_at`
- `updated_at`

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| Users → Events (Organizer) | 1:N | N:1 | One organizer can create multiple events. Each event belongs to one organizer. |
| Users → Bookings (Attendee) | 1:N | N:1 | One attendee can make multiple bookings. Each booking belongs to one attendee. |
| Events → Bookings | 1:N | N:1 | One event can have multiple bookings. Each booking belongs to one event. |
| Attendees ↔ Events | M:N | M:N | An attendee can book tickets for multiple events, and an event can receive bookings from multiple attendees. The bookings table connects them. |

---

## ERD

[EventHive Database ERD](https://drawsql.app/teams/codebymonir/diagrams/eventhive)

---

## queries.sql Explanation

All four SQL queries are written in the `queries.sql` file. Each query is labelled with a comment describing its purpose and requirements.

### Query 1: INNER JOIN

**Requirement:**

Show the complete booking history with the attendee's name and the corresponding event title. Sort the results by booking ID from lowest to highest.

**Explanation:**

The `bookings` table is joined with the `users` table using `attendee_id` to retrieve the attendee's name.

It is also joined with the `events` table using `event_id` to retrieve the event title.

Both relationships use `INNER JOIN`. Since bookings reference valid users and events through foreign keys, the query retrieves the associated information for every booking.

Both confirmed and cancelled bookings are included because there is no status filter.

Finally, `ORDER BY b.id ASC` sorts the booking history by booking ID in ascending order.

### Query 2: NOT EXISTS

**Requirement:**

Find events that have never had any booking records.

**Explanation:**

The outer query retrieves event information from the `events` table.

For each event, the inner query checks whether a corresponding booking exists in the `bookings` table.

`NOT EXISTS` keeps only those events for which no matching booking record is found.

An event with only cancelled bookings is also excluded because a booking record still exists for that event.

The results are sorted by event ID in ascending order.

### Query 3: WHERE

**Requirement:**

List tech events that have at least one available seat and start on or after February 1, 2027, at 09:00 AM in Dhaka (UTC+06:00).

**Explanation:**

The query uses three conditions with `AND`:

- `category = 'tech'` selects only events in the tech category.
- `available_seats >= 1` ensures that at least one seat is available.
- `date >= '2027-02-01 09:00:00+06'` includes events starting at or after the specified date and time.

Events that do not satisfy all three conditions are excluded.

Finally, `ORDER BY date ASC, id ASC` sorts events by date first and event ID second, both in ascending order.

### Query 4: GROUP BY and HAVING

**Requirement:**

Find events with more than two confirmed bookings and calculate the number of confirmed bookings, total tickets sold, and total revenue for each event.

**Explanation:**

The `events` table is joined with the `bookings` table to connect event information with booking records.

`WHERE b.status = 'confirmed'` filters out cancelled bookings before aggregation.

`GROUP BY e.id, e.title` creates a separate group for each event. Grouping by event ID ensures that two different events with the same title remain separate.

The aggregate functions calculate:

- `COUNT(b.id)` counts the confirmed bookings for each event.
- `SUM(b.tickets_booked)` calculates the total number of tickets sold.
- `SUM(b.total_price)` calculates the total revenue from confirmed bookings.

`HAVING COUNT(b.id) > 2` keeps only events with more than two confirmed bookings.

Finally, `ORDER BY revenue DESC, event_id ASC` sorts events by highest revenue first. If two events have the same revenue, the event with the smaller ID appears first.

---

## Key Features

- Three-table relational database design with primary keys and foreign keys.
- User roles: attendee and organizer.
- Event creation and ticket booking data management.
- Booking status management with confirmed and cancelled values.
- Data validation using `NOT NULL`, `UNIQUE`, `CHECK`, and foreign key constraints.
- Available seat and total seat tracking.
- Booking price snapshot using `total_price`.
- Practical use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.
- SQL queries organized and documented in a separate `queries.sql` file.
- PostgreSQL database hosted on Neon and tested using Postman.

---

## Viva Video

**Viva Video Submission:**

[Viva Video Link](https://drive.google.com/file/d/1ZNwrDe4MHJKDPO3FyaXLXXtqjCAhDvef/view?usp=sharing)

Public video link.

---

## Conclusion

EventHive demonstrates how a relational database can support an event management and ticket booking platform.

By using three related tables, appropriate constraints, primary keys, and foreign keys, the project maintains structured and consistent data.

The four SQL queries demonstrate practical database operations, including joining related tables, checking for missing records, filtering data, grouping records, and calculating ticket sales and revenue.

Overall, this project provides practical experience in PostgreSQL database design and SQL query development.