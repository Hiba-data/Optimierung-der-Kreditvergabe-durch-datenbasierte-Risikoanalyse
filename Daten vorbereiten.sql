use credit_risk_dataset;
/* Daten exploriren 
 Daten Reinigung: 
duplikate entfernen
Aussreise erkennen
Daten normaliesieren 
Daten analysiren   */
--  Daten exploriren
SELECT * FROM credit_risk;
SELECT *
FROM credit_risk
LIMIT 100;

-- anzahl_datensaetze
SELECT COUNT(*) AS anzahl_datensaetze
FROM credit_risk;
-- 
SHOW COLUMNS FROM credit_risk;
DESCRIBE credit_risk;
-- Tabelle hat keine ID-Spalte
-- Primärschlüssel sicher hinzufügen
ALTER TABLE credit_risk
ADD id INT AUTO_INCREMENT PRIMARY KEY;

-- 
SELECT DISTINCT person_age
FROM credit_risk;
SELECT DISTINCT loan_intent
FROM credit_risk;

-- 		============ Data Cleaning (Datenbereinigung)===================================================
-- Duplikate erkenen 
-- Duplikate werden mit GROUP BY und COUNT erkannt, indem identische Datensätze gruppiert werden

SELECT 
person_age,
person_income,
person_home_ownership,
person_emp_length,
loan_intent,
loan_grade,
loan_amnt,
loan_int_rate,
loan_status,
loan_percent_income,
cb_person_default_on_file,
cb_person_cred_hist_length,
COUNT(*) AS anzahl
FROM credit_risk
GROUP BY 
person_age,
person_income,
person_home_ownership,
person_emp_length,
loan_intent,
loan_grade,
loan_amnt,
loan_int_rate,
loan_status,
loan_percent_income,
cb_person_default_on_file,
cb_person_cred_hist_length
HAVING COUNT(*) > 1;

-- 165 Duplikate die mussen entfernen
-- 
SELECT *
FROM (
    SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY 
            person_age,
            person_income,
            person_home_ownership,
            person_emp_length,
            loan_intent,
            loan_grade,
            loan_amnt,
            loan_int_rate,
            loan_status,
            loan_percent_income,
            cb_person_default_on_file,
            cb_person_cred_hist_length
        ORDER BY id
    ) AS rn
    FROM credit_risk
) t
WHERE rn > 1;
-- ===================================================================================
-- Erst Backup
CREATE TABLE credit_risk_backup AS
SELECT * FROM credit_risk;
-- duplikate entfernen
SET SQL_SAFE_UPDATES = 0;
DELETE FROM credit_risk
WHERE id IN (
    SELECT id FROM (
        SELECT id,
        ROW_NUMBER() OVER (
            PARTITION BY 
                person_age,
                person_income,
                person_home_ownership,
                person_emp_length,
                loan_intent,
                loan_grade,
                loan_amnt,
                loan_int_rate,
                loan_status,
                loan_percent_income,
                cb_person_default_on_file,
                cb_person_cred_hist_length
            ORDER BY id
        ) AS rn
        FROM credit_risk
    ) AS t
    WHERE rn > 1
)
AND id IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;
-- Fehlende Werte
SELECT *
FROM credit_risk
WHERE person_income IS NULL
   OR person_age IS NULL
   OR loan_amnt IS NULL;

-- Aussreise erkennen
-- person_age

SELECT id, person_age,   person_income, loan_amnt
FROM credit_risk
WHERE person_age IS NULL
   OR person_age > 100 
   OR person_age < 18;

SELECT 
  CASE 
    WHEN person_age < 18 THEN 'Zu jung'
    WHEN person_age > 85 THEN 'Zu alt'
    ELSE 'OK'
  END AS altersgruppe,
  COUNT(*) AS anzahl
FROM credit_risk
GROUP BY altersgruppe;

-- person_income
SELECT id, person_income
FROM credit_risk
WHERE person_income <= 0 
   OR person_income > 1000000;

SELECT 
  MIN(person_income) AS min_income,
  MAX(person_income) AS max_income,
  AVG(person_income) AS avg_income
FROM credit_risk;

SELECT 
  id,
  person_income,
  loan_amnt
FROM credit_risk
WHERE person_income > 1000000;



-- Daten normaliesieren 
-- 3NF sorgt dafür, dass Daten ohne Redundanz gespeichert werden 
-- und jede Information nur vom Primärschlüssel abhängt.
-- PERSON

-- HOME OWNERSHIP
CREATE TABLE home_ownership (
    home_id INT AUTO_INCREMENT PRIMARY KEY,
    home_type VARCHAR(20)
);

-- PERSON
CREATE TABLE person (
    person_id INT AUTO_INCREMENT PRIMARY KEY,
    person_age INT,
    person_income INT,
    person_emp_length DOUBLE,
    person_cred_hist_length INT,
    person_default_on_file VARCHAR(5),
    home_id INT,
    FOREIGN KEY (home_id) REFERENCES home_ownership(home_id)
);
-- Verbesserung 
ALTER TABLE person
MODIFY person_income DECIMAL(12,2);


-- LOAN INTENT
CREATE TABLE loan_intent (
    loan_intent_id INT AUTO_INCREMENT PRIMARY KEY,
    intent VARCHAR(30)
);

-- LOAN GRADE
CREATE TABLE loan_grade (
    loan_grade_id INT AUTO_INCREMENT PRIMARY KEY,
    grade VARCHAR(5)
);

-- LOAN STATUS
CREATE TABLE loan_status (
    loan_status_id INT PRIMARY KEY,
    status_description VARCHAR(50)
);


-- LOAN (FAKTENTABELLE)
CREATE TABLE loan (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    person_id INT,
    loan_intent_id INT,
    loan_grade_id INT,
    loan_status_id INT,
    
    loan_amnt INT,
    loan_int_rate DOUBLE,
    loan_percent_income DOUBLE,
    
    FOREIGN KEY (person_id) REFERENCES person(person_id),
    FOREIGN KEY (loan_intent_id) REFERENCES loan_intent(loan_intent_id),
    FOREIGN KEY (loan_grade_id) REFERENCES loan_grade(loan_grade_id),
    FOREIGN KEY (loan_status_id) REFERENCES loan_status(loan_status_id)
);
-- Verbesserung 
ALTER TABLE loan
MODIFY loan_int_rate DECIMAL(5,2);

-- =====================================================
-- 2. DATEN MIGRATION (ALT → NEU)
-- Voraussetzung: alte Tabelle = credit_risk
-- =====================================================

-- HOME OWNERSHIP
INSERT INTO home_ownership (home_type)
SELECT DISTINCT person_home_ownership
FROM credit_risk;

-- LOAN INTENT
INSERT INTO loan_intent (intent)
SELECT DISTINCT loan_intent
FROM credit_risk;

-- LOAN GRADE
INSERT INTO loan_grade (grade)
SELECT DISTINCT loan_grade
FROM credit_risk;

-- LOAN STATUS
INSERT INTO loan_status (loan_status_id, status_description)
SELECT DISTINCT loan_status,
       CASE 
           WHEN loan_status = 0 THEN 'No Default'
           WHEN loan_status = 1 THEN 'Default'
       END
FROM credit_risk;

-- =====================================================
-- 3. PERSON DATEN LADEN
-- =====================================================
INSERT INTO person (
    person_age,
    person_income,
    person_emp_length,
    person_cred_hist_length,
    person_default_on_file,
    home_id
)
SELECT 
    c.person_age,
    c.person_income,
    c.person_emp_length,
    c.cb_person_cred_hist_length,
    c.cb_person_default_on_file,
    h.home_id
FROM credit_risk c
JOIN home_ownership h 
    ON c.person_home_ownership = h.home_type;

-- =====================================================
-- 4. LOAN DATEN LADEN
-- =====================================================
INSERT INTO loan (
    person_id,
    loan_intent_id,
    loan_grade_id,
    loan_status_id,
    loan_amnt,
    loan_int_rate,
    loan_percent_income
)
SELECT 
    p.person_id,
    i.loan_intent_id,
    g.loan_grade_id,
    s.loan_status_id,
    c.loan_amnt,
    c.loan_int_rate,
    c.loan_percent_income
FROM credit_risk c
JOIN person p 
    ON c.person_age = p.person_age 
   AND c.person_income = p.person_income
   AND c.person_emp_length = p.person_emp_length
JOIN loan_intent i 
    ON c.loan_intent = i.intent
JOIN loan_grade g 
    ON c.loan_grade = g.grade
JOIN loan_status s 
    ON c.loan_status = s.loan_status_id;


-- DUPLIKATE Prüfen 

SELECT 
    
    COUNT(*) AS anzahl
FROM person
GROUP BY 
    person_age,
    person_income,
    person_emp_length
HAVING COUNT(*) > 1;

SELECT COUNT(*) FROM credit_risk;

SELECT 
    c.person_age,
    c.person_income,
    c.person_emp_length,
    COUNT(*) as matches
FROM credit_risk c
JOIN person p
ON c.person_age = p.person_age
AND c.person_income = p.person_income
AND c.person_emp_length = p.person_emp_length
GROUP BY 
    c.person_age,
    c.person_income,
    c.person_emp_length
HAVING matches > 1;

-- 
TRUNCATE TABLE loan;

INSERT INTO loan (
    person_id,
    loan_intent_id,
    loan_grade_id,
    loan_status_id,
    loan_amnt,
    loan_int_rate,
    loan_percent_income
)
SELECT 
    p.person_id,
    i.loan_intent_id,
    g.loan_grade_id,
    s.loan_status_id,
    c.loan_amnt,
    COALESCE(c.loan_int_rate, 0),
    c.loan_percent_income
FROM credit_risk c
JOIN person p 
    ON c.id = p.person_id
JOIN loan_intent i 
    ON c.loan_intent = i.intent
JOIN loan_grade g 
    ON c.loan_grade = g.grade
JOIN loan_status s 
    ON c.loan_status = s.loan_status_id;

--  jetzt sauber join 