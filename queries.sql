-- EventHive Management · queries.sql
-- Database: PostgreSQL
-- Tables: users, events, bookings

-- Query 1: Booking History
-- Retrieve the complete booking history, including attendee and event information.
-- Use INNER JOIN to connect bookings with users and events.
-- Sort the results by booking ID in ascending order..

select
    b.id as booking_id,
    u.name as attendee_name,
    b.event_id,
    e.title as event_title,
    b.tickets_booked,
    b.total_price,
    b.status


from bookings as b
inner join users u
on b.attendee_id = u.id

inner join events e
 on b.event_id = e.id
 order by b.id asc;


-- Query 2: Events Without Booking History
-- Retrieve events that have no booking records in the bookings table.
-- Events with only cancelled bookings are also excluded because
-- a booking record still exists for those events.
-- Sort the results by event ID in ascending order.
select
  e.id as event_id,
  e.title,
  e.category

from events e

where not exists (
  select 1
  from bookings b
  where b.event_id = e.id
)

order by e.id asc






-- Query 3: Available Tech Events
-- Retrieve tech events that have at least one available seat.
-- Include events starting on or after February 1, 2027, at 09:00 AM
-- (Dhaka time, UTC+06:00).
-- Sort the results by event date and then event ID in ascending order.
select
  id as event_id,
  title,
  available_seats,
  price
from events

where category = 'tech'
and available_seats >=1
and date >= '2027-02-01 09:00:00+06'
order by date asc, id asc;




-- Query 4: Ticket Sales and Revenue
-- Retrieve events with more than two confirmed bookings.
-- Calculate the total number of confirmed bookings,
-- total tickets sold, and total revenue for each event.
-- Exclude cancelled bookings from the calculations.
-- Sort the results by revenue in descending order,
-- using event ID in ascending order to break ties.
select
  e.id as event_id,
  e.title,
  count(b.id) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue

from events e
inner join bookings b
on e.id = b.event_id

where b.status = 'confirmed'

group by e.id, e.title
  
  
having count(b.id) > 2
  
order by revenue desc, event_id asc;