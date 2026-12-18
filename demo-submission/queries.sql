-- BookNest Library Lending · queries.sql
-- Database: PostgreSQL
-- Tables used: members, books, loans

-- Query 1
-- Loan history: every loan with the member's name and the book's title.
-- INNER JOIN across all three tables, oldest loan ID first.
SELECT
    l.id          AS loan_id,
    m.name        AS member_name,
    b.id          AS book_id,
    b.title       AS book_title,
    l.borrowed_on AS borrowed_on,
    l.total_fee   AS total_fee,
    l.status      AS status
FROM loans AS l
INNER JOIN members AS m ON m.id = l.member_id
INNER JOIN books   AS b ON b.id = l.book_id
ORDER BY l.id ASC;

-- Query 2
-- Books that have never been borrowed (no row at all in loans).
-- NOT EXISTS keeps a book out of the result if even one loan points to it,
-- whether that loan is still borrowed or already returned.
SELECT
    b.id       AS book_id,
    b.title    AS title,
    b.category AS category
FROM books AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM loans AS l
    WHERE l.book_id = b.id
)
ORDER BY b.id ASC;

-- Query 3
-- Programming books published in 2020 or later that still have a free copy.
-- Oldest edition first; ties are broken by book ID.
SELECT
    b.id               AS book_id,
    b.title            AS title,
    b.published_year   AS published_year,
    b.available_copies AS available_copies
FROM books AS b
WHERE b.category = 'programming'
  AND b.published_year >= 2020
  AND b.available_copies > 0
ORDER BY b.published_year ASC, b.id ASC;

-- Query 4
-- Books returned more than twice, with the fees earned from returned loans.
-- WHERE removes loans that are still out BEFORE grouping,
-- HAVING then keeps only the groups with more than two returned loans.
-- Grouping by book ID keeps two books with the same title separate.
SELECT
    b.id             AS book_id,
    b.title          AS title,
    COUNT(l.id)      AS returned_loans,
    SUM(l.total_fee) AS fees_earned
FROM books AS b
INNER JOIN loans AS l ON l.book_id = b.id
WHERE l.status = 'returned'
GROUP BY b.id, b.title
HAVING COUNT(l.id) > 2
ORDER BY fees_earned DESC, b.id ASC;
