-- EventHive Management · queries.sql
-- Database: PostgreSQL
-- Tables: users, events, bookings

-- Query 1: Booking History
-- Retrieve the complete booking history, including attendee and event information.
-- Use INNER JOIN to connect bookings with users and events.
-- Sort the results by booking ID in ascending order.

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    b.event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status


FROM bookings AS b
INNER JOIN users AS u
ON b.attendee_id = u.id

INNER JOIN events AS e
 ON b.event_id = e.id
 ORDER BY b.id ASC;


-- Query 2: Events Without Booking History
-- Retrieve events that have no booking records in the bookings table.
-- Events with only cancelled bookings are also excluded because
-- a booking record still exists for those events.
-- Sort the results by event ID in ascending order.
SELECT
  e.id AS event_id,
  e.title,
  e.category

FROM events AS e

WHERE NOT EXISTS (
  SELECT 1
  FROM bookings AS b
  WHERE b.event_id = e.id
)

ORDER BY e.id ASC;






-- Query 3: Available Tech Events
-- Retrieve tech events that have at least one available seat.
-- Include events starting on or after February 1, 2027, at 09:00 AM
-- (Dhaka time, UTC+06:00).
-- Sort the results by event date and then event ID in ascending order.
SELECT
  id AS event_id,
  title,
  available_seats,
  price
FROM events AS e

WHERE category = 'tech'
AND available_seats >=1
AND date >= '2027-02-01 09:00:00+06'
ORDER BY date ASC, id ASC;




-- Query 4: Ticket Sales and Revenue
-- Retrieve events with more than two confirmed bookings.
-- Calculate the total number of confirmed bookings,
-- total tickets sold, and total revenue for each event.
-- Exclude cancelled bookings from the calculations.
-- Sort the results by revenue in descending order,
-- using event ID in ascending order to break ties.
SELECT
  e.id AS event_id,
  e.title,
  COUNT(b.id) AS confirmed_bookings,
  SUM(b.tickets_booked) AS tickets_sold,
  SUM(b.total_price) AS revenue

FROM events AS e
INNER JOIN bookings AS b
ON e.id = b.event_id

WHERE b.status = 'confirmed'

GROUP BY e.id, e.title
  
  
HAVING COUNT(b.id) > 2
  
ORDER BY revenue DESC, event_id ASC;