SET SERVEROUTPUT ON;

-- ZADANIE 1
CREATE OR REPLACE FUNCTION get_job_title (
    p_job_id IN jobs.job_id%TYPE
) RETURN jobs.job_title%TYPE IS
    v_title jobs.job_title%TYPE;
BEGIN
    SELECT job_title
    INTO v_title
    FROM jobs
    WHERE job_id = p_job_id;

    RETURN v_title;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20010, 'Praca o podanym ID (' || p_job_id || ') nie istnieje.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20011, 'Wystąpił błąd: ' || SQLERRM);
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 1 (OK): ' || get_job_title('IT_PROG'));
    DBMS_OUTPUT.PUT_LINE('Zadanie 1 (Błąd): ' || get_job_title('BRAK_ID'));
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

-- ZADANIE 2
CREATE OR REPLACE FUNCTION get_annual_salary (
    p_emp_id IN employees.employee_id%TYPE
) RETURN NUMBER IS
    v_salary employees.salary%TYPE;
    v_comm employees.commission_pct%TYPE;
BEGIN
    SELECT salary, NVL(commission_pct, 0)
    INTO v_salary, v_comm
    FROM employees
    WHERE employee_id = p_emp_id;

    RETURN (v_salary * 12) + (v_salary * v_comm);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20012, 'Pracownik o podanym ID (' || p_emp_id || ') nie istnieje.');
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 2 (ID 100): ' || get_annual_salary(100));
    DBMS_OUTPUT.PUT_LINE('Zadanie 2 (ID 145 z prowizją): ' || get_annual_salary(145));
END;
/

-- ZADANIE 3
CREATE OR REPLACE FUNCTION format_phone_area (
    p_phone IN VARCHAR2
) RETURN VARCHAR2 IS
    v_dot_pos NUMBER;
BEGIN
    v_dot_pos := INSTR(p_phone, '.');
    IF v_dot_pos > 0 THEN
        RETURN '(' || SUBSTR(p_phone, 1, v_dot_pos - 1) || ')' || SUBSTR(p_phone, v_dot_pos);
    ELSE
        RETURN '(' || SUBSTR(p_phone, 1, 3) || ')' || SUBSTR(p_phone, 4);
    END IF;
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 3: ' || format_phone_area('515.123.4567'));
END;
/

-- ZADANIE 4
CREATE OR REPLACE FUNCTION capitalize_edges (
    p_text IN VARCHAR2
) RETURN VARCHAR2 IS
    v_len NUMBER;
BEGIN
    IF p_text IS NULL THEN
        RETURN NULL;
    END IF;

    v_len := LENGTH(p_text);
    IF v_len = 1 THEN
        RETURN UPPER(p_text);
    ELSE
        RETURN UPPER(SUBSTR(p_text, 1, 1)) ||
               LOWER(SUBSTR(p_text, 2, v_len - 2)) ||
               UPPER(SUBSTR(p_text, -1, 1));
    END IF;
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 4: ' || capitalize_edges('pRoGrAmOwAnIe'));
END;
/

-- ZADANIE 5
CREATE OR REPLACE FUNCTION pesel_to_date (
    p_pesel IN VARCHAR2
) RETURN VARCHAR2 IS
    v_year NUMBER;
    v_month NUMBER;
    v_day VARCHAR2(2);
    v_full_year NUMBER;
BEGIN
    IF LENGTH(p_pesel) != 11 OR NOT REGEXP_LIKE(p_pesel, '^[0-9]{11}$') THEN
        RAISE_APPLICATION_ERROR(-20013, 'Nieprawidłowy format numeru PESEL.');
    END IF;

    v_year := TO_NUMBER(SUBSTR(p_pesel, 1, 2));
    v_month := TO_NUMBER(SUBSTR(p_pesel, 3, 2));
    v_day := SUBSTR(p_pesel, 5, 2);

    IF v_month > 80 THEN
        v_full_year := 1800 + v_year;
        v_month := v_month - 80;
    ELSIF v_month > 60 THEN
        v_full_year := 2200 + v_year;
        v_month := v_month - 60;
    ELSIF v_month > 40 THEN
        v_full_year := 2100 + v_year;
        v_month := v_month - 40;
    ELSIF v_month > 20 THEN
        v_full_year := 2000 + v_year;
        v_month := v_month - 20;
    ELSE
        v_full_year := 1900 + v_year;
    END IF;

    RETURN TO_CHAR(TO_DATE(v_full_year || '-' || LPAD(v_month, 2, '0') || '-' || v_day, 'YYYY-MM-DD'), 'YYYY-MM-DD');
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20014, 'Błędna data w numerze PESEL: ' || SQLERRM);
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 5 (lata 90.): ' || pesel_to_date('95051212345'));
    DBMS_OUTPUT.PUT_LINE('Zadanie 5 (po 2000 r.): ' || pesel_to_date('02241512345'));
END;
/

-- ZADANIE 6
CREATE OR REPLACE FUNCTION get_country_stats (
    p_country_name IN countries.country_name%TYPE,
    p_emp_count OUT NUMBER
) RETURN NUMBER IS
    v_country_id countries.country_id%TYPE;
    v_dept_count NUMBER;
BEGIN
    SELECT country_id
    INTO v_country_id
    FROM countries
    WHERE UPPER(country_name) = UPPER(p_country_name);

    SELECT COUNT(DISTINCT d.department_id), COUNT(e.employee_id)
    INTO v_dept_count, p_emp_count
    FROM departments d
    JOIN locations l ON d.location_id = l.location_id
    LEFT JOIN employees e ON d.department_id = e.department_id
    WHERE l.country_id = v_country_id;

    RETURN v_dept_count;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20015, 'Kraj o nazwie "' || p_country_name || '" nie istnieje.');
END;
/

DECLARE
    v_pracownicy NUMBER;
    v_departamenty NUMBER;
BEGIN
    v_departamenty := get_country_stats('United States of America', v_pracownicy);
    DBMS_OUTPUT.PUT_LINE('Zadanie 6 (USA): Departamenty = ' || v_departamenty || ', Pracownicy = ' || v_pracownicy);
    
    v_departamenty := get_country_stats('Narnia', v_pracownicy);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Zadanie 6 (Błąd): ' || SQLERRM);
END;
/

-- ZADANIE 7
CREATE OR REPLACE FUNCTION generate_access_id (
    p_emp_id IN employees.employee_id%TYPE
) RETURN VARCHAR2 IS
    v_first_name employees.first_name%TYPE;
    v_last_name employees.last_name%TYPE;
    v_phone employees.phone_number%TYPE;
    v_clean_phone VARCHAR2(30);
BEGIN
    SELECT first_name, last_name, phone_number
    INTO v_first_name, v_last_name, v_phone
    FROM employees
    WHERE employee_id = p_emp_id;

    v_clean_phone := REGEXP_REPLACE(v_phone, '[^0-9]', '');

    RETURN UPPER(SUBSTR(v_last_name, 1, 3)) ||
           SUBSTR(v_clean_phone, -4) ||
           UPPER(SUBSTR(v_first_name, 1, 1));
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20016, 'Nie znaleziono pracownika o ID: ' || p_emp_id);
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('Zadanie 7 (ID 100): ' || generate_access_id(100));
END;
/