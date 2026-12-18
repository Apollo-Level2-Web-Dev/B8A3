# BookNest · Library Lending Database

**Demo submission · PostgreSQL**

> This is a **demo** that shows what a complete submission looks like. It uses a different topic (a library) from your assignment (EventHive). Do not copy its tables or queries. Build your own for EventHive.

## Submission links

| Item | Link |
|---|---|
| ERD (drawSQL) | [BookNest Library Lending ERD](https://drawsql.app/teams/programming-hero-12/diagrams/booknest-library-lending) |
| Viva video | `Your video submission link (Google Drive link or YouTube video link: unlisted or public. Make sure the link is publicly accessible, then paste it here)` |

---

## 1. About BookNest

BookNest is a small database for a community library. Members borrow physical books, and the library wants to know which books are popular, which have never left the shelf, and how much borrowing fees have brought in.

Two rules shape every report:

- One member can borrow the same book more than once, and several copies of a book can be out at the same time.
- A loan keeps its fee as it was **on the day of borrowing**. If the daily fee of a book changes later, old loans do not change.

## 2. Tables

### `members`

| Column | Type | Rules |
|---|---|---|
| id | INTEGER, identity | PK |
| name | VARCHAR(100) | required |
| email | VARCHAR(150) | required, unique |
| password | TEXT | required, stored as a hash |
| role | VARCHAR(20) | required, default `member`, only `member` or `librarian` |
| created_at, updated_at | TIMESTAMPTZ | required, default `now()` |

### `books`

| Column | Type | Rules |
|---|---|---|
| id | INTEGER, identity | PK |
| title | VARCHAR(150) | required, not unique (two editions can share a title) |
| author | VARCHAR(100) | required |
| category | VARCHAR(50) | required |
| published_year | INTEGER | required, between 1900 and 2100 |
| total_copies | INTEGER | required, greater than 0 |
| available_copies | INTEGER | required, between 0 and `total_copies` |
| daily_fee | NUMERIC(8,2) | required, 0 or more |
| created_at, updated_at | TIMESTAMPTZ | required, default `now()` |

### `loans`

| Column | Type | Rules |
|---|---|---|
| id | INTEGER, identity | PK |
| book_id | INTEGER | required, FK → `books.id` |
| member_id | INTEGER | required, FK → `members.id` |
| borrowed_on | DATE | required |
| due_on | DATE | required, later than `borrowed_on` |
| status | VARCHAR(20) | required, default `borrowed`, only `borrowed` or `returned` |
| total_fee | NUMERIC(8,2) | required, 0 or more, fixed at borrowing time |
| created_at, updated_at | TIMESTAMPTZ | required, default `now()` |

## 3. Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| member → loans | 1:N | N:1 | A member can have zero or more loans. Each loan belongs to one member. |
| book → loans | 1:N | N:1 | A book can appear in zero or more loans. Each loan is for one book. |
| members ↔ books | M:N | M:N | A member can borrow many books and a book can be borrowed by many members. The `loans` table sits in the middle and carries the extra data (dates, status, fee). |

## 4. Queries (`queries.sql`)

### Query 1 · Loan history
**Task:** list every loan with the member's name and the book's title, oldest loan first.

**How it works:** `loans` is the base table. It is joined to `members` through `member_id` and to `books` through `book_id`, both with `INNER JOIN`. Every loan has a valid member and a valid book (the foreign keys guarantee it), so no loan is lost. Returned and still-borrowed loans both appear. `ORDER BY l.id ASC` gives the order.

### Query 2 · Books never borrowed
**Task:** find books that have no loan at all.

**How it works:** the inner `SELECT 1 FROM loans WHERE loans.book_id = books.id` checks whether a loan exists for the current book. `NOT EXISTS` keeps the book only when that check finds nothing. A book whose only loan has been returned still has history, so it is not listed.

### Query 3 · Recent programming books you can borrow now
**Task:** list `programming` books published in 2020 or later with at least one free copy, oldest edition first.

**How it works:** three conditions are joined with `AND`: category is `programming`, `published_year >= 2020` (the year 2020 itself is included), and `available_copies > 0`. A newer book with zero free copies is filtered out. `ORDER BY published_year ASC, id ASC` sorts by year and breaks ties by ID.

### Query 4 · Most returned books and their fees
**Task:** for books returned **more than twice**, show the number of returned loans and the fees earned from them, highest fees first.

**How it works:**
1. `INNER JOIN` connects each book to its loans.
2. `WHERE l.status = 'returned'` removes loans that are still out *before* grouping. `WHERE` filters rows.
3. `GROUP BY b.id, b.title` makes one group per book. Grouping by ID keeps two books with the same title apart.
4. `HAVING COUNT(l.id) > 2` removes groups with two or fewer returned loans. `HAVING` filters groups after the aggregates are calculated.
5. `COUNT` gives `returned_loans` and `SUM(l.total_fee)` gives `fees_earned`. The result is sorted by fees (high to low), then by book ID.

## 5. Checking the results

I loaded a small set of sample data (5 members, 7 books, 15 loans) into a fresh PostgreSQL database and ran `queries.sql`. The outputs matched my hand-calculated results:

- Query 1 returned all 15 loans.
- Query 2 returned two books: `205` and `206`.
- Query 3 returned three books: `202`, `201` and `206`.
- Query 4 returned two books: `201` (3 returned loans) and `203` (4 returned loans). Book `204` has four loans but only two are returned, so it is left out.
