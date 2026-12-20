-- EventHive Management · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: history of every booking including organizer info.
-- INNER JOIN across all three tables, order by booking ID from lowest to highest.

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


-- Query 2
-- Events with no booking history (no row at all in bookings).
-- An event with only cancelled bookings will also not add in history.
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






-- Query 3
-- Available tech events.
-- events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka..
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




-- Query 4
-- Ticket sales and revenue.
-- events with more than two confirmed bookings.
-- calculate revenue and shorting.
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