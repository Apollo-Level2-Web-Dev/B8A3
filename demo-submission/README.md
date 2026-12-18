# BookNest Library Lending System

> **Demo submission.** This shows the shape of a complete submission. It uses a different topic (a library) from your assignment (EventHive), so do not copy its tables or queries. Build your own for EventHive.

## Project Overview
BookNest is a PostgreSQL database project for a small community library.  
It stores members, books and loans, and answers practical questions such as which books are popular, which have never been borrowed, and how much borrowing fees have been earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: members, books and loans.
- One member can borrow the same book more than once, and one book can be borrowed by many members.
- Roles and loan statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- A loan keeps its fee as it was on the day of borrowing. A later change to a book's daily fee does not change old loans.
- The number of free copies of a book always stays between zero and the total number of copies.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Members Table
Stores the people who use the library.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (member or librarian, default member)
- created_at, updated_at

---

### Books Table
Stores the books the library owns.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because two editions can share a title)
- author (required)
- category (required)
- published_year (between 1900 and 2100)
- total_copies (greater than 0)
- available_copies (between 0 and total_copies)
- daily_fee (0 or more, two decimal places)
- created_at, updated_at

---

### Loans Table
Stores every time a member borrows a book. It links members and books.

Attributes:
- id (Primary Key, auto-generated)
- book_id (Foreign Key referencing Books)
- member_id (Foreign Key referencing Members)
- borrowed_on
- due_on (must be later than borrowed_on)
- status (borrowed or returned, default borrowed)
- total_fee (0 or more, fixed at borrowing time)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| Member → Loans | 1:N | N:1 | A member can have zero or more loans. Each loan belongs to one member. |
| Book → Loans | 1:N | N:1 | A book can appear in zero or more loans. Each loan is for one book. |
| Members ↔ Books | M:N | M:N | A member can borrow many books and a book can be borrowed by many members. The loans table sits in the middle and holds the extra data such as dates, status and fee. |

---

## ERD
[BookNest Library Lending ERD](https://drawsql.app/teams/programming-hero-12/diagrams/booknest-library-lending)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every loan with the member's name and the book's title, oldest loan first.

Explanation:  
The loans table is joined to members through member_id and to books through book_id, both with INNER JOIN.  
Every loan has a valid member and a valid book because of the foreign keys, so no loan is lost.  
Returned and still-borrowed loans both appear, and ORDER BY loan ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find books that have never been borrowed.

Explanation:  
For each book, the inner SELECT looks for any row in loans that points to it.  
NOT EXISTS keeps the book only when that search finds nothing.  
A book whose only loan was already returned still has history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List programming books published in 2020 or later that still have a free copy.

Explanation:  
Three conditions are joined with AND: the category is programming, the published year is 2020 or later (2020 itself is included), and available_copies is above zero.  
A new book with no free copy is filtered out.  
The result is sorted by published year, then by book ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
Find books returned more than twice and show how many returned loans each has and the fees earned from them.

Explanation:  
WHERE removes loans that are still out before the grouping happens, because WHERE filters rows.  
GROUP BY book ID makes one group per book, which keeps two books with the same title separate.  
HAVING then removes groups with two or fewer returned loans, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by fees earned (highest first), then by book ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Fee snapshot stored at borrowing time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset (5 members, 7 books, 15 loans)

---

## Viva Video
Your video submission link (Google Drive link or YouTube video link: unlisted or public. Make sure the link is publicly accessible, then paste it here)

---

## Conclusion
BookNest shows how a simple library can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
