use credit_risk_dataset;

/* Untersuche den Datensatz auf Missstände und Auffälligkeiten in der Kreditvergabe. 
Dazu gehören unter anderem: unrealistische oder fehlerhafte Daten (z.B. unplausible Werte, fehlende Werte, Ausreißer), 

Kredite die niemals hätten vergeben werden dürfen (z.B. extrem hohe Kreditsummen bei sehr niedrigem Einkommen), 
falsch vergebene Loan Grades (z.B. gute Bewertungen für offensichtlich riskante Kreditnehmer) 
sowie weitere Auffälligkeiten, die du in den Daten entdeckst. Begründe deine Erkenntnisse.*/

-- Alter (unplausibel)
SELECT *
FROM person
WHERE person_age < 18 
   OR person_age > 95;
 --  5 ROW  unrealistisch person age 144, die andere wir mussen die Kredit prüfen kann sein reiche Kunden
SELECT 
    CASE 
        WHEN person_income < 20000 THEN 'LOW'
        WHEN person_income BETWEEN 20000 AND 50000 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS income_group,
    
    ROUND(AVG(person_age)) AS avg_age
FROM person
WHERE person_age BETWEEN 18 AND 100
GROUP BY income_group;
SET SQL_SAFE_UPDATES = 0;
UPDATE person
SET person_age = ROUND((
    SELECT avg_age FROM (
        SELECT AVG(person_age) AS avg_age
        FROM person
        WHERE person_age BETWEEN 18 AND 100
    ) t
))
WHERE person_age < 18 
   OR person_age > 100;
SET SQL_SAFE_UPDATES = 1;

-- Einkommen (extrem / unrealistisch)

SELECT *
FROM person
WHERE person_income <= 0
   OR person_income > 1000000;

-- länger gearbeitet als gelebt 2 personnen 
SELECT *
FROM person
WHERE person_emp_length < 0
   OR person_emp_length > person_age;
SET SQL_SAFE_UPDATES = 0;
UPDATE person
SET person_emp_length = 0
WHERE person_emp_length < 0
   OR person_emp_length > person_age;
 SET SQL_SAFE_UPDATES = 1;
 --   
SELECT *
FROM loan
WHERE loan_int_rate < 0
   OR loan_int_rate > 50;
-- 
SELECT *
FROM person
WHERE person_income IS NULL;

-- 
SELECT *
FROM loan
WHERE loan_amnt IS NULL
   OR loan_int_rate IS NULL;
-- loan_int_rate 10949 null fehlt die werte

SELECT AVG(loan_int_rate) AS avg_rate
FROM loan
WHERE loan_int_rate IS NOT NULL;
-- Kreditdaten unvollständig =============!!!! 10949 Row loan rate fehlt
ALTER TABLE loan ADD COLUMN rate_missing_flag INT;
ALTER TABLE loan MODIFY rate_missing_flag VARCHAR(50);
SET SQL_SAFE_UPDATES = 0;

UPDATE loan
SET rate_missing_flag  = 
CASE 
    WHEN loan_int_rate IS NULL THEN 'missing'
    ELSE 'ok'
END;

UPDATE loan l
JOIN (
    SELECT loan_grade_id, AVG(loan_int_rate) AS avg_rate
    FROM loan
    WHERE loan_int_rate IS NOT NULL
    GROUP BY loan_grade_id
) t ON l.loan_grade_id = t.loan_grade_id
SET l.loan_int_rate = t.avg_rate
WHERE l.loan_int_rate IS NULL;
SET SQL_SAFE_UPDATES = 1;
-- =====================================================
-- AUSREISSER ERKENNEN
-- Ziel: Identifikation von auffälligen und riskanten Krediten
-- Kriterien:
-- 1. Hoher Kreditanteil am Einkommen (> 60%)
-- 2. Kreditbetrag > 2x Einkommen
-- 3. Hoher Zinssatz (> 25%)
-- =====================================================

SELECT 
    l.loan_id,
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,
    l.loan_status_id

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id

WHERE 
	l.loan_amnt > (p.person_income * 2)
    AND loan_status_id = 1
ORDER BY l.loan_percent_income DESC;


-- Alter
SELECT 
    l.loan_id,
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,
    l.loan_status_id,
    p.person_age

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id

WHERE 
	person_age >70
    
ORDER BY l.loan_percent_income DESC;

SELECT 
-- ===================================================
-- >60% Einkommen = hohe finanzielle Belastung
-- Kredit > 2x Einkommen = unverhältnismäßig hoch
-- Zins > 25% = hohes Risiko / schlechte Bonität
-- ===================================================

-- Klassifikation
-- =====================================================
-- KREDIT-KLASSIFIKATION
-- Ziel: Automatische Einteilung der Kreditrisiken
-- =====================================================

SELECT 
    l.loan_id,
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,

    -- Risiko-Klassifikation
    CASE 
        WHEN (p.person_income < 20000 AND l.loan_amnt > 50000)
             OR l.loan_amnt > (p.person_income * 2)
             OR l.loan_percent_income > 0.6
        THEN 'KRITISCH'

        WHEN l.loan_amnt > (p.person_income * 1.2)
             OR l.loan_percent_income > 0.3
             OR l.loan_int_rate > 20
        THEN 'RISIKO'

        ELSE 'OK'
    END AS risk_category

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id

ORDER BY 
    CASE 
        WHEN risk_category = 'KRITISCH' THEN 1
        WHEN risk_category = 'RISIKO' THEN 2
        ELSE 3
    END;
    
    
    -- 🟥 KRITISCH
-- sehr niedriges Einkommen + hoher Kredit
-- Kredit > 2x Einkommen
-- extreme Belastung (>60%)
-- → Diese Kredite hätten sehr wahrscheinlich nicht vergeben werden dürfen

-- 🟧 RISIKO
-- leicht überhöhte Kredite
-- mittlere Belastung
-- hohe Zinsen
-- → Erhöhtes Ausfallrisiko

-- 🟩 OK
-- stabile finanzielle Situation
-- realistische Kreditstruktur
-- → Unauffällige, gesunde Kredite


-- =====================================================
-- FALSCH VERGEBENE LOAN GRADES & AUFFÄLLIGKEITEN
-- Ziel:
-- Erkennung von Inkonsistenzen zwischen Kreditrisiko
-- und vergebenem Loan Grade (z.B. gute Ratings trotz Risiko)
-- =====================================================

SELECT 
    l.loan_id,
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,
    g.grade,

    CASE 
        WHEN (p.person_income < 20000 AND l.loan_amnt > 50000)
             OR l.loan_amnt > (p.person_income * 2)
             OR l.loan_percent_income > 0.6
        THEN 'KRITISCH'

        WHEN l.loan_percent_income > 0.3
             OR l.loan_int_rate > 20
        THEN 'RISIKO'

        ELSE 'OK'
    END AS risk_category

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id
JOIN loan_grade g 
    ON l.loan_grade_id = g.loan_grade_id

WHERE 
    g.grade IN ('A', 'B') 
    AND (
        l.loan_percent_income > 0.6
        OR l.loan_amnt > (p.person_income * 2)
        OR p.person_income < 20000
    );
    
-- AUFFÄLLIGKEIT: FALSCH VERGEBENE GRADES
-- gute Grades trotz hohem Risiko
-- =====================================================
SELECT * FROM home_ownership;
SELECT * FROM loan_status;
SELECT * FROM loan_intent;
SELECT * FROM loan_grade;
-- ======================================================= Analyse Risiko Grade ===============================================
SELECT 
    g.grade,
    COUNT(l.loan_id) AS num_loans,
    SUM(l.loan_amnt) AS Total_amount,
    AVG(l.loan_amnt) AS avg_loan_amount
FROM loan l
JOIN loan_grade g 
    ON l.loan_grade_id = g.loan_grade_id
GROUP BY g.grade
ORDER BY g.grade;

-- Grade A 
SELECT 
    l.loan_id,
    p.person_id,
	p.home_id,
    P.person_age,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,
    l.loan_intent_id,
    l.loan_status_id,
    g.grade
FROM person p 
INNER JOIN loan l 
    ON l.person_id = p.person_id
INNER JOIN loan_grade g 
    ON l.loan_grade_id = g.loan_grade_id
INNER Join loan_intent li
	ON l.loan_intent_id = li.loan_intent_id
    Where     g.grade = 'A';
    -- Jährliches Bruttoeinkommen des Kreditnehmers
SELECT 
    AVG(person_income) AS avg_income,
    MIN(person_income) AS Minincome,
    MAX(person_income) AS Maxincome,
    AVG(loan_amnt) AS avg_loan,
    AVG(loan_percent_income) AS avg_ratio
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
WHERE g.grade = 'A' ;

SELECT 
    AVG(loan_int_rate) AS avg_interest_rate
FROM loan l
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
WHERE g.grade = 'A';

SELECT 
    loan_status_id,
    COUNT(*) AS count
FROM loan l
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
Join loan_intent li ON l.loan_intent_id = li.loan_intent_id
WHERE g.grade = 'A'
GROUP BY loan_status_id;
-- Gibt es “falsche A-Kredite”?
SELECT *
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
WHERE g.grade = 'A'
AND (
    l.loan_percent_income > 0.2
    OR l.loan_int_rate > 10
    OR person_income < 20000 
) ;
-- 
SELECT 
    l.loan_status_id,
    p.person_default_on_file,
    COUNT(*) AS count
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
WHERE g.grade = 'A'
AND (
    l.loan_percent_income > 0.2
    OR l.loan_int_rate > 10
    OR person_income < 20000 
)
GROUP BY 
    l.loan_status_id,
    p.person_default_on_file
ORDER BY 
    l.loan_status_id,
    p.person_default_on_file;
    
SELECT *
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
Join loan_intent li ON l.loan_intent_id = li.loan_intent_id
WHERE g.grade = 'A'
AND l.loan_status_id =1
;
SELECT 
		MIN(l.loan_percent_income), 
        MAX(l.loan_percent_income)
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
Join loan_intent li ON l.loan_intent_id = li.loan_intent_id
WHERE g.grade = 'A'
AND (p.person_default_on_file = 'Y' AND l.loan_status_id =1)
;

-- =======================
SELECT 
    g.grade,
    COUNT(*) AS total_loans,
    SUM(l.loan_status_id) AS defaults,
    AVG(l.loan_status_id) AS default_rate
FROM loan l
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
GROUP BY g.grade
ORDER BY g.grade;

-- ================

SELECT 
    g.grade,
    Round(AVG(l.loan_percent_income),3) AS avg_loan_to_income,
    ROUND(AVG(l.loan_int_rate),3) AS avg_loan_int_rate,
    ROUND(AVG(p.person_income),3)AS AVG_person_income
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
GROUP BY g.grade
;

