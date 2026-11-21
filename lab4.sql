CREATE TABLE products AS SELECT * FROM hr.products;
CREATE TABLE sales AS SELECT * FROM hr.sales;

-- ZADANIE 1
SELECT first_name, last_name, salary,
       RANK() OVER (ORDER BY salary DESC) AS ranking_pensji
FROM employees;

-- ZADANIE 2
SELECT first_name, last_name, salary,
       SUM(salary) OVER () AS calkowita_suma_pensji
FROM employees;

-- ZADANIE 3
SELECT e.last_name, p.product_name,
       SUM(s.price * s.quantity) OVER (PARTITION BY e.employee_id) AS skumulowana_sprzedaz_pracownika,
       RANK() OVER (ORDER BY (s.price * s.quantity) DESC) AS ranking_zamowienia
FROM sales s
JOIN employees e ON s.employee_id = e.employee_id
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 4
SELECT e.last_name, p.product_name, s.price,
       COUNT(*) OVER (PARTITION BY s.product_id, TRUNC(s.sale_date)) AS liczba_transakcji_dnia,
       SUM(s.price * s.quantity) OVER (PARTITION BY s.product_id, TRUNC(s.sale_date)) AS suma_zaplacona_dnia,
       LAG(s.price) OVER (PARTITION BY s.product_id ORDER BY s.sale_date, s.sale_id) AS poprzednia_cena,
       LEAD(s.price) OVER (PARTITION BY s.product_id ORDER BY s.sale_date, s.sale_id) AS kolejna_cena
FROM sales s
JOIN employees e ON s.employee_id = e.employee_id
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 5
SELECT p.product_name, s.price,
       SUM(s.price * s.quantity) OVER (PARTITION BY s.product_id, TRUNC(s.sale_date, 'MM')) AS suma_miesieczna,
       SUM(s.price * s.quantity) OVER (PARTITION BY s.product_id, TRUNC(s.sale_date, 'MM') ORDER BY s.sale_date, s.sale_id) AS suma_rosnaca_miesiac
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 6
SELECT p.product_name, p.product_category,
       s22.price AS cena_2022,
       s23.price AS cena_2023,
       (s23.price - s22.price) AS roznica_cen
FROM sales s22
JOIN sales s23 ON s22.product_id = s23.product_id
              AND TO_CHAR(s22.sale_date, 'MM-DD') = TO_CHAR(s23.sale_date, 'MM-DD')
              AND EXTRACT(YEAR FROM s22.sale_date) = 2022
              AND EXTRACT(YEAR FROM s23.sale_date) = 2023
JOIN products p ON s22.product_id = p.product_id;

-- ZADANIE 7
SELECT p.product_category, p.product_name, s.price,
       MIN(s.price) OVER (PARTITION BY p.product_category) AS min_cena_kategoria,
       MAX(s.price) OVER (PARTITION BY p.product_category) AS max_cena_kategoria,
       (MAX(s.price) OVER (PARTITION BY p.product_category) - MIN(s.price) OVER (PARTITION BY p.product_category)) AS roznica_cen
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 8
SELECT p.product_name,
       AVG(s.price) OVER (PARTITION BY s.product_id ORDER BY s.sale_date, s.sale_id ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) AS srednia_kroczaca
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 9
SELECT p.product_name, p.product_category,
       RANK() OVER (PARTITION BY p.product_category ORDER BY s.price DESC) AS ranking_cen,
       ROW_NUMBER() OVER (PARTITION BY p.product_category ORDER BY s.price DESC) AS numer_wiersza,
       DENSE_RANK() OVER (PARTITION BY p.product_category ORDER BY s.price DESC) AS ranking_gesty
FROM sales s
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 10
SELECT e.last_name, p.product_name,
       SUM(s.price * s.quantity) OVER (PARTITION BY s.employee_id ORDER BY s.sale_date, s.sale_id) AS wartosc_rosnaca_pracownik,
       RANK() OVER (ORDER BY (s.price * s.quantity) DESC) AS ranking_globalny
FROM sales s
JOIN employees e ON s.employee_id = e.employee_id
JOIN products p ON s.product_id = p.product_id;

-- ZADANIE 11
SELECT DISTINCT e.first_name, e.last_name, j.job_title
FROM employees e
JOIN jobs j ON e.job_id = j.job_id
JOIN sales s ON e.employee_id = s.employee_id;

DROP TABLE sales CASCADE CONSTRAINTS;
DROP TABLE products CASCADE CONSTRAINTS;