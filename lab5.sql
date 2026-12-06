-- ZADANIE 1

DECLARE
    numer_max NUMBER;
    nazwa_departamentu departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id)
    INTO numer_max
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, nazwa_departamentu);

    DBMS_OUTPUT.PUT_LINE('Dodano departament: ' || nazwa_departamentu);
END;
/

-- ZADANIE 2

UPDATE departments
SET location_id = 3000
WHERE department_id = (SELECT MAX(department_id) FROM departments);

-- ZADANIE 3

CREATE TABLE nowa (
    liczba VARCHAR2(10)
);

BEGIN
    FOR i IN 1..10 LOOP
        IF i != 4 AND i != 6 THEN
            INSERT INTO nowa VALUES (TO_CHAR(i));
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Dodano liczby do tabeli NOWA.');
END;
/

-- ZADANIE 4

DECLARE
    kraj countries%ROWTYPE;
BEGIN
    SELECT *
    INTO kraj
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Nazwa kraju: ' || kraj.country_name);
    DBMS_OUTPUT.PUT_LINE('Region ID: ' || kraj.region_id);
END;
/

-- ZADANIE 5

DECLARE
    dane_stanowiska jobs%ROWTYPE;
    liczba_rekordow NUMBER := 0;
BEGIN
    FOR dane_stanowiska IN (
        SELECT *
        FROM jobs
        WHERE job_title LIKE '%Manager%'
    ) LOOP
        UPDATE jobs
        SET min_salary = min_salary * 1.05
        WHERE job_id = dane_stanowiska.job_id;

        liczba_rekordow := liczba_rekordow + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Liczba zaktualizowanych rekordów: ' || liczba_rekordow);
END;
/

-- ZADANIE 6

ROLLBACK;

-- ZADANIE 7

DECLARE
    dane jobs%ROWTYPE;
BEGIN
    SELECT *
    INTO dane
    FROM jobs
    WHERE max_salary = (SELECT MAX(max_salary) FROM jobs);

    DBMS_OUTPUT.PUT_LINE('ID stanowiska: ' || dane.job_id);
    DBMS_OUTPUT.PUT_LINE('Nazwa stanowiska: ' || dane.job_title);
    DBMS_OUTPUT.PUT_LINE('Minimalna pensja: ' || dane.min_salary);
    DBMS_OUTPUT.PUT_LINE('Maksymalna pensja: ' || dane.max_salary);
END;
/

-- ZADANIE 8

DECLARE
    CURSOR k_kraje (p_region_id NUMBER) IS
        SELECT c.country_name,
               (SELECT COUNT(*)
                FROM employees e
                JOIN departments d ON e.department_id = d.department_id
                JOIN locations l ON d.location_id = l.location_id
                WHERE l.country_id = c.country_id) AS liczba_pracownikow
        FROM countries c
        WHERE c.region_id = p_region_id;

BEGIN
    FOR rekord IN k_kraje(1) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Kraj: ' || rekord.country_name ||
            ', Liczba pracowników: ' || rekord.liczba_pracownikow
        );
    END LOOP;
END;
/

-- ZADANIE 9

DECLARE
    CURSOR k_pracownicy IS
        SELECT salary, last_name
        FROM employees
        WHERE department_id = 50;

BEGIN
    FOR pracownik IN k_pracownicy LOOP
        IF pracownik.salary > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(
                pracownik.last_name || ' - nie dawać podwyżki'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                pracownik.last_name || ' - dać podwyżkę'
            );
        END IF;
    END LOOP;
END;
/

-- ZADANIE 10

DECLARE
    CURSOR k_pracownicy (
        p_min_salary NUMBER,
        p_max_salary NUMBER,
        p_imie VARCHAR2
    ) IS
        SELECT salary, first_name, last_name
        FROM employees
        WHERE salary BETWEEN p_min_salary AND p_max_salary
        AND UPPER(first_name) LIKE '%' || UPPER(p_imie) || '%';

BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Pracownicy: pensja 1000-5000, imię zawiera A ---');

    FOR pracownik IN k_pracownicy(1000, 5000, 'a') LOOP
        DBMS_OUTPUT.PUT_LINE(
            pracownik.first_name || ' ' ||
            pracownik.last_name || ' - ' ||
            pracownik.salary
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- Pracownicy: pensja 5000-20000, imię zawiera U ---');

    FOR pracownik IN k_pracownicy(5000, 20000, 'u') LOOP
        DBMS_OUTPUT.PUT_LINE(
            pracownik.first_name || ' ' ||
            pracownik.last_name || ' - ' ||
            pracownik.salary
        );
    END LOOP;
END;
/

-- ZADANIE 11

CREATE TABLE statystyki_menedzerow (
    manager_id NUMBER,
    liczba_podwladnych NUMBER,
    roznica_pensji NUMBER
);

DECLARE
    liczba_osob NUMBER;
    roznica NUMBER;
BEGIN
    FOR menedzer IN (
        SELECT DISTINCT manager_id
        FROM employees
        WHERE manager_id IS NOT NULL
    ) LOOP

        SELECT COUNT(*),
               MAX(salary) - MIN(salary)
        INTO liczba_osob, roznica
        FROM employees
        WHERE manager_id = menedzer.manager_id;

        INSERT INTO statystyki_menedzerow (
            manager_id,
            liczba_podwladnych,
            roznica_pensji
        )
        VALUES (
            menedzer.manager_id,
            liczba_osob,
            roznica
        );

        DBMS_OUTPUT.PUT_LINE(
            'Manager ID: ' || menedzer.manager_id ||
            ', Podwładni: ' || liczba_osob ||
            ', Różnica pensji: ' || roznica
        );

    END LOOP;
END;
/
