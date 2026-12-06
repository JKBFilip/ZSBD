SET SERVEROUTPUT ON;

-- ZADANIE 1
CREATE OR REPLACE PROCEDURE dodaj_job (
    p_job_id IN jobs.job_id%TYPE,
    p_job_title IN jobs.job_title%TYPE
) IS
BEGIN
    INSERT INTO jobs (job_id, job_title)
    VALUES (p_job_id, p_job_title);
    DBMS_OUTPUT.PUT_LINE('Dodano stanowisko: ' || p_job_id || ' - ' || p_job_title);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: Stanowisko o ID ' || p_job_id || ' już istnieje.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Wystąpił nieoczekiwany błąd: ' || SQLERRM);
END;
/

BEGIN
    dodaj_job('TEST_JOB', 'Tester Oprogramowania');
    dodaj_job('TEST_JOB', 'Duplikat Testera');
END;
/

-- ZADANIE 2
CREATE OR REPLACE PROCEDURE modyfikuj_job_title (
    p_job_id IN jobs.job_id%TYPE,
    p_new_title IN jobs.job_title%TYPE
) IS
    e_no_jobs_updated EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_jobs_updated, -20001);
BEGIN
    UPDATE jobs
    SET job_title = p_new_title
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Brak stanowisk do zaktualizowania (no Jobs updated).');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Zaktualizowano nazwę stanowiska dla: ' || p_job_id);
EXCEPTION
    WHEN e_no_jobs_updated THEN
        DBMS_OUTPUT.PUT_LINE('Błąd (' || SQLCODE || '): ' || SQLERRM);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

BEGIN
    modyfikuj_job_title('TEST_JOB', 'Starszy Tester');
    modyfikuj_job_title('NIE_MA_TAKIEGO', 'Nowa Nazwa');
END;
/

-- ZADANIE 3
CREATE OR REPLACE PROCEDURE usun_job (
    p_job_id IN jobs.job_id%TYPE
) IS
    e_no_jobs_deleted EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_jobs_deleted, -20002);
BEGIN
    DELETE FROM jobs
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Nie usunięto żadnego stanowiska (no Jobs deleted).');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunięto stanowisko: ' || p_job_id);
EXCEPTION
    WHEN e_no_jobs_deleted THEN
        DBMS_OUTPUT.PUT_LINE('Błąd (' || SQLCODE || '): ' || SQLERRM);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd podczas usuwania: ' || SQLERRM);
END;
/

BEGIN
    usun_job('TEST_JOB');
    usun_job('TEST_JOB');
END;
/

-- ZADANIE 4
CREATE OR REPLACE PROCEDURE pobierz_dane_pracownika (
    p_emp_id IN employees.employee_id%TYPE,
    p_salary OUT employees.salary%TYPE,
    p_last_name OUT employees.last_name%TYPE
) IS
BEGIN
    SELECT salary, last_name
    INTO p_salary, p_last_name
    FROM employees
    WHERE employee_id = p_emp_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nie znaleziono pracownika o ID: ' || p_emp_id);
        p_salary := NULL;
        p_last_name := NULL;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: ' || SQLERRM);
END;
/

DECLARE
    v_zarobki employees.salary%TYPE;
    v_nazwisko employees.last_name%TYPE;
BEGIN
    pobierz_dane_pracownika(100, v_zarobki, v_nazwisko);
    DBMS_OUTPUT.PUT_LINE('Pracownik 100: ' || v_nazwisko || ', Zarobki: ' || v_zarobki);
END;
/

-- ZADANIE 5
CREATE SEQUENCE seq_emp_id START WITH 300 INCREMENT BY 1;

CREATE OR REPLACE PROCEDURE dodaj_pracownika (
    p_first_name IN employees.first_name%TYPE DEFAULT 'Jan',
    p_last_name IN employees.last_name%TYPE DEFAULT 'Kowalski',
    p_email IN employees.email%TYPE DEFAULT 'JKOWALSKI',
    p_phone_number IN employees.phone_number%TYPE DEFAULT '515.123.4567',
    p_hire_date IN employees.hire_date%TYPE DEFAULT SYSDATE,
    p_job_id IN employees.job_id%TYPE DEFAULT 'IT_PROG',
    p_salary IN employees.salary%TYPE DEFAULT 5000,
    p_commission_pct IN employees.commission_pct%TYPE DEFAULT NULL,
    p_manager_id IN employees.manager_id%TYPE DEFAULT 100,
    p_department_id IN employees.department_id%TYPE DEFAULT 60
) IS
    e_za_wysoka_pensja EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_za_wysoka_pensja, -20003);
BEGIN
    IF p_salary > 20000 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Wynagrodzenie nie może przekraczać 20000.');
    END IF;

    INSERT INTO employees (
        employee_id, first_name, last_name, email, phone_number,
        hire_date, job_id, salary, commission_pct, manager_id, department_id
    ) VALUES (
        seq_emp_id.NEXTVAL, p_first_name, p_last_name, p_email, p_phone_number,
        p_hire_date, p_job_id, p_salary, p_commission_pct, p_manager_id, p_department_id
    );

    DBMS_OUTPUT.PUT_LINE('Dodano pracownika: ' || p_first_name || ' ' || p_last_name);
EXCEPTION
    WHEN e_za_wysoka_pensja THEN
        DBMS_OUTPUT.PUT_LINE('Błąd walidacji: ' || SQLERRM);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd dodawania pracownika: ' || SQLERRM);
END;
/

BEGIN
    dodaj_pracownika(p_first_name => 'Adam', p_last_name => 'Nowak', p_email => 'ANOWAK', p_salary => 8500);
    dodaj_pracownika(p_first_name => 'Bogdan', p_last_name => 'Bogaty', p_email => 'BBOGATY', p_salary => 25000);
END;
/

-- ZADANIE 6
CREATE OR REPLACE PROCEDURE srednia_zarobkow_managera (
    p_manager_id IN employees.manager_id%TYPE,
    p_srednia OUT NUMBER
) IS
BEGIN
    SELECT ROUND(AVG(salary), 2)
    INTO p_srednia
    FROM employees
    WHERE manager_id = p_manager_id;

    IF p_srednia IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Manager o ID ' || p_manager_id || ' nie ma podwładnych lub nie istnieje.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: ' || SQLERRM);
END;
/

DECLARE
    v_srednia NUMBER;
BEGIN
    srednia_zarobkow_managera(100, v_srednia);
    DBMS_OUTPUT.PUT_LINE('Średnia podwładnych managera 100: ' || v_srednia);
END;
/

-- ZADANIE 7
CREATE OR REPLACE PROCEDURE podwyzka_w_departamencie (
    p_dept_id IN departments.department_id%TYPE,
    p_procent IN NUMBER
) IS
    v_dept_count NUMBER;
    v_nowa_pensja NUMBER;
    v_min_sal jobs.min_salary%TYPE;
    v_max_sal jobs.max_salary%TYPE;

    e_fk_error EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_fk_error, -2291);
BEGIN
    SELECT COUNT(*) INTO v_dept_count FROM departments WHERE department_id = p_dept_id;
    IF v_dept_count = 0 THEN
        RAISE e_fk_error;
    END IF;

    FOR emp IN (SELECT employee_id, salary, job_id FROM employees WHERE department_id = p_dept_id) LOOP
        v_nowa_pensja := emp.salary * (1 + p_procent / 100);

        SELECT min_salary, max_salary
        INTO v_min_sal, v_max_sal
        FROM jobs
        WHERE job_id = emp.job_id;

        IF v_nowa_pensja BETWEEN v_min_sal AND v_max_sal THEN
            UPDATE employees
            SET salary = v_nowa_pensja
            WHERE employee_id = emp.employee_id;
            DBMS_OUTPUT.PUT_LINE('Zaktualizowano pensję dla ID ' || emp.employee_id || ' na ' || v_nowa_pensja);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Pominięto ID ' || emp.employee_id || ': nowa pensja (' || v_nowa_pensja || ') poza widełkami [' || v_min_sal || ' - ' || v_max_sal || '].');
        END IF;
    END LOOP;
EXCEPTION
    WHEN e_fk_error THEN
        DBMS_OUTPUT.PUT_LINE('Błąd ORA-02291: Nieistniejący department_id (' || p_dept_id || ').');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Wystąpił błąd: ' || SQLERRM);
END;
/

BEGIN
    podwyzka_w_departamencie(60, 5);
    podwyzka_w_departamencie(9999, 10);
END;
/

-- ZADANIE 8
CREATE OR REPLACE PROCEDURE przenies_pracownika (
    p_emp_id IN employees.employee_id%TYPE,
    p_new_dept_id IN departments.department_id%TYPE
) IS
    v_dept_exists NUMBER;
    e_no_employee EXCEPTION;
    e_no_department EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_employee, -20004);
    PRAGMA EXCEPTION_INIT(e_no_department, -20005);
BEGIN
    SELECT COUNT(*) INTO v_dept_exists FROM departments WHERE department_id = p_new_dept_id;
    IF v_dept_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Nowy departament o ID ' || p_new_dept_id || ' nie istnieje.');
    END IF;

    UPDATE employees
    SET department_id = p_new_dept_id
    WHERE employee_id = p_emp_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Pracownik o ID ' || p_emp_id || ' nie istnieje.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Przeniesiono pracownika ' || p_emp_id || ' do departamentu ' || p_new_dept_id);
EXCEPTION
    WHEN e_no_employee OR e_no_department THEN
        DBMS_OUTPUT.PUT_LINE('Błąd przenoszenia: ' || SQLERRM);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Nieoczekiwany błąd: ' || SQLERRM);
END;
/

BEGIN
    przenies_pracownika(105, 50);
    przenies_pracownika(9999, 50);
    przenies_pracownika(105, 9999);
END;
/

-- ZADANIE 9
CREATE OR REPLACE PROCEDURE usun_departament (
    p_dept_id IN departments.department_id%TYPE
) IS
    v_emp_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_emp_count
    FROM employees
    WHERE department_id = p_dept_id;

    IF v_emp_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'Nie można usunąć departamentu ' || p_dept_id || ', ponieważ są do niego przypisani pracownicy (' || v_emp_count || ').');
    END IF;

    DELETE FROM departments
    WHERE department_id = p_dept_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Departament o ID ' || p_dept_id || ' nie istnieje.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunięto pusty departament o ID: ' || p_dept_id);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Komunikat o błędzie: ' || SQLERRM);
END;
/

BEGIN
    usun_departament(60);
    usun_departament(270);
END;
/