# B8A3 · Sample data and expected query results

[Assignment requirements](README.md) · [Submission guide](SUBMISSION-GUIDE.md)


Use this dataset to check your four PostgreSQL queries. The input tables show the fields used in the exercise. The optional SQL below also supplies event descriptions and dummy password hashes. The database fills in the timestamps.

## Sample data

### Users

| id | name | email | role |
| ---: | --- | --- | --- |
| 1 | Farah Ahmed | farah@example.com | organizer |
| 2 | Sami Khan | sami@example.com | organizer |
| 3 | Nadia Islam | nadia@example.com | attendee |
| 4 | Arif Rahman | arif@example.com | attendee |
| 5 | Jui Roy | jui@example.com | attendee |

### Events

All times are in Dhaka (UTC+06:00). The prices are in Bangladeshi taka (BDT). The available seat counts already reflect the bookings below.

| id | title | category | date | location | total_seats | available_seats | price | organizer_id |
| ---: | --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| 101 | SQL Bootcamp | tech | 2027-02-12 10:00 | Dhaka | 12 | 6 | 500.00 | 1 |
| 102 | Acoustic Night | music | 2027-02-08 18:00 | Dhaka | 10 | 5 | 800.00 | 2 |
| 103 | Git Workshop | tech | 2027-02-01 09:00 | Online | 20 | 20 | 0.00 | 1 |
| 104 | SQL Bootcamp | tech | 2027-02-20 10:00 | Chattogram | 6 | 0 | 350.00 | 2 |
| 105 | Design Lab | workshop | 2027-02-18 15:00 | Khulna | 25 | 25 | 350.00 | 1 |
| 106 | Cloud Basics | tech | 2027-01-31 14:00 | Online | 15 | 15 | 250.00 | 2 |
| 107 | Photo Walk | workshop | 2027-02-14 08:00 | Sylhet | 10 | 5 | 600.00 | 2 |

### Bookings

Event 104 changed its ticket price from BDT 300 to BDT 350 after booking 7. Earlier bookings keep their original totals.

| id | event_id | attendee_id | tickets_booked | total_price | status |
| ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 101 | 3 | 2 | 1000.00 | confirmed |
| 2 | 102 | 4 | 4 | 3200.00 | confirmed |
| 3 | 101 | 2 | 1 | 500.00 | confirmed |
| 4 | 104 | 3 | 1 | 300.00 | confirmed |
| 5 | 102 | 3 | 1 | 800.00 | cancelled |
| 6 | 101 | 5 | 3 | 1500.00 | confirmed |
| 7 | 104 | 4 | 2 | 600.00 | confirmed |
| 8 | 102 | 1 | 1 | 800.00 | confirmed |
| 9 | 104 | 5 | 1 | 350.00 | confirmed |
| 10 | 106 | 4 | 2 | 500.00 | cancelled |
| 11 | 104 | 3 | 2 | 700.00 | confirmed |
| 12 | 101 | 4 | 2 | 1000.00 | cancelled |
| 13 | 107 | 3 | 2 | 1200.00 | confirmed |
| 14 | 107 | 5 | 2 | 1200.00 | confirmed |
| 15 | 107 | 1 | 1 | 600.00 | confirmed |

<details>
<summary><strong>Optional · Load the sample rows into PostgreSQL</strong></summary>

Run this block once in an empty practice database with the three EventHive tables already created. It assumes the listed IDs and default timestamps. These statements are for testing only and do not belong in your submitted `queries.sql`.

```sql
BEGIN;
SET LOCAL TIME ZONE 'Asia/Dhaka';

INSERT INTO users (id, name, email, password, role)
OVERRIDING SYSTEM VALUE
VALUES
  (1, 'Farah Ahmed', 'farah@example.com', '$2y$10$r.R4w8cxfN2s6DvMXL/Kke7.iLPmUeHWwspXppxKuOI/X97vLWkNq', 'organizer'),
  (2, 'Sami Khan', 'sami@example.com', '$2y$10$llOw4OXGa8o8SyjsPUumwOs5qm1TXhevkuKA5D7v3rxasLuZBF0FG', 'organizer'),
  (3, 'Nadia Islam', 'nadia@example.com', '$2y$10$jwSUz3GemSwvq0VPFLR5O.DdJiA0UXBh5Lq0py/OXz8jVgjm89J42', 'attendee'),
  (4, 'Arif Rahman', 'arif@example.com', '$2y$10$ZsYsdQOoi26dCOge9JzlAOUCD9mt7BKJG45rKSAikeDRw1iJJdO7m', 'attendee'),
  (5, 'Jui Roy', 'jui@example.com', '$2y$10$/0Tos9aGhI5DiD6dbmLFT.9zSxEjQc1LVOSf36gKd19eUXODC7GnS', 'attendee');

INSERT INTO events (id, title, description, category, date, location,
                    total_seats, available_seats, price, organizer_id)
OVERRIDING SYSTEM VALUE
VALUES
  (101, 'SQL Bootcamp', 'Practice joins and grouping.', 'tech', '2027-02-12 10:00:00+06', 'Dhaka', 12, 6, 500.00, 1),
  (102, 'Acoustic Night', 'Live acoustic music.', 'music', '2027-02-08 18:00:00+06', 'Dhaka', 10, 5, 800.00, 2),
  (103, 'Git Workshop', 'Learn Git with a team.', 'tech', '2027-02-01 09:00:00+06', 'Online', 20, 20, 0.00, 1),
  (104, 'SQL Bootcamp', 'Explore relational databases.', 'tech', '2027-02-20 10:00:00+06', 'Chattogram', 6, 0, 350.00, 2),
  (105, 'Design Lab', 'Build a design system.', 'workshop', '2027-02-18 15:00:00+06', 'Khulna', 25, 25, 350.00, 1),
  (106, 'Cloud Basics', 'Learn cloud fundamentals.', 'tech', '2027-01-31 14:00:00+06', 'Online', 15, 15, 250.00, 2),
  (107, 'Photo Walk', 'Practice outdoor photography.', 'workshop', '2027-02-14 08:00:00+06', 'Sylhet', 10, 5, 600.00, 2);

INSERT INTO bookings (id, event_id, attendee_id, tickets_booked, total_price, status)
OVERRIDING SYSTEM VALUE
VALUES
  (1, 101, 3, 2, 1000.00, 'confirmed'),
  (2, 102, 4, 4, 3200.00, 'confirmed'),
  (3, 101, 2, 1, 500.00, 'confirmed'),
  (4, 104, 3, 1, 300.00, 'confirmed'),
  (5, 102, 3, 1, 800.00, 'cancelled'),
  (6, 101, 5, 3, 1500.00, 'confirmed'),
  (7, 104, 4, 2, 600.00, 'confirmed'),
  (8, 102, 1, 1, 800.00, 'confirmed'),
  (9, 104, 5, 1, 350.00, 'confirmed'),
  (10, 106, 4, 2, 500.00, 'cancelled'),
  (11, 104, 3, 2, 700.00, 'confirmed'),
  (12, 101, 4, 2, 1000.00, 'cancelled'),
  (13, 107, 3, 2, 1200.00, 'confirmed'),
  (14, 107, 5, 2, 1200.00, 'confirmed'),
  (15, 107, 1, 1, 600.00, 'confirmed');

COMMIT;
```

</details>

---

## Expected results

Match the column names and row order below.

> **Column names must match exactly, word for word.** If the column names in a query's output differ from the expected output, that query receives **zero marks**.

Equivalent numeric displays such as `500` and `500.00` have the same value.

### Query 1 · Booking history

Show every booking (all 15), including cancelled ones, sorted by booking ID. The attendee is the user who made the booking.

| booking_id | attendee_name | event_id | event_title | tickets_booked | total_price | status |
| ---: | --- | ---: | --- | ---: | ---: | --- |
| 1 | Nadia Islam | 101 | SQL Bootcamp | 2 | 1000.00 | confirmed |
| 2 | Arif Rahman | 102 | Acoustic Night | 4 | 3200.00 | confirmed |
| 3 | Sami Khan | 101 | SQL Bootcamp | 1 | 500.00 | confirmed |
| 4 | Nadia Islam | 104 | SQL Bootcamp | 1 | 300.00 | confirmed |
| 5 | Nadia Islam | 102 | Acoustic Night | 1 | 800.00 | cancelled |
| 6 | Jui Roy | 101 | SQL Bootcamp | 3 | 1500.00 | confirmed |
| 7 | Arif Rahman | 104 | SQL Bootcamp | 2 | 600.00 | confirmed |
| 8 | Farah Ahmed | 102 | Acoustic Night | 1 | 800.00 | confirmed |
| 9 | Jui Roy | 104 | SQL Bootcamp | 1 | 350.00 | confirmed |
| 10 | Arif Rahman | 106 | Cloud Basics | 2 | 500.00 | cancelled |
| 11 | Nadia Islam | 104 | SQL Bootcamp | 2 | 700.00 | confirmed |
| 12 | Arif Rahman | 101 | SQL Bootcamp | 2 | 1000.00 | cancelled |
| 13 | Nadia Islam | 107 | Photo Walk | 2 | 1200.00 | confirmed |
| 14 | Jui Roy | 107 | Photo Walk | 2 | 1200.00 | confirmed |
| 15 | Farah Ahmed | 107 | Photo Walk | 1 | 600.00 | confirmed |

### Query 2 · Events with no booking history

List events that have never been booked. An event whose bookings were all cancelled still counts as booked. Sort by event ID.

| event_id | title | category |
| ---: | --- | --- |
| 103 | Git Workshop | tech |
| 105 | Design Lab | workshop |

**Check your result.** Event 106 has all its seats available, but booking 10 is part of its history.

### Query 3 · Available tech events

List `tech` events that still have seats and start on or after `2027-02-01 09:00:00+06` (this exact time is included). Sort by start time, then event ID.

| event_id | title | available_seats | price |
| ---: | --- | ---: | ---: |
| 103 | Git Workshop | 20 | 0.00 |
| 101 | SQL Bootcamp | 6 | 500.00 |

**Check your result.** Event 103 starts exactly at the cutoff. Event 104 starts later but has no seats left.

### Query 4 · Ticket sales and revenue

For events with more than two confirmed bookings, show the event ID, title, number of confirmed bookings, tickets sold, and revenue (confirmed bookings only). Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.

| event_id | title | confirmed_bookings | tickets_sold | revenue |
| ---: | --- | ---: | ---: | ---: |
| 101 | SQL Bootcamp | 3 | 6 | 3000.00 |
| 107 | Photo Walk | 3 | 5 | 3000.00 |
| 104 | SQL Bootcamp | 4 | 6 | 1950.00 |

**Check your result.** Event 102 sold five tickets across exactly two confirmed bookings. It falls below the required booking count. Events 101 and 104 have the same title but are separate events. Events 101 and 107 both earn 3000.00, so the smaller event ID (101) comes first.
