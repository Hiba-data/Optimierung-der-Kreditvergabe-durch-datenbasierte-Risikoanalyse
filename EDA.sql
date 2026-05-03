use credit_risk_dataset;
SELECT DISTINCT * FROM loan_intent;
SELECT * FROM person;
SELECT * FROM loan;

SELECT 
    SUM(loan_amnt) AS total_loan_amount
FROM loan;

SELECT 
    intent,
    SUM(loan_amnt) AS total_loan_amount
FROM loan l
JOIN loan_intent li ON l.loan_intent_id = li.loan_intent_id 
GROUP BY intent
ORDER BY total_loan_amount DESC;


SELECT ROUND(AVG(person_income),3)
FROM person ;
-- =====================================================
-- KPI: DEFAULT RATE (Gesamtausfallquote)
-- Zweck: Misst den Anteil aller Kredite, die ausgefallen sind.
-- Wichtigste Kennzahl für Kreditrisiko-Analyse.
-- =====================================================



SELECT 
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status_id = 1 THEN 1 ELSE 0 END) AS default_loans,
    ROUND( SUM(CASE WHEN loan_status_id = 1 THEN 1 ELSE 0 END) / COUNT(*) * 100,2) AS default_rate_percent
FROM loan;


-- =====================================================
-- KPI: DEFAULT RATE BY INCOME SEGMENT
-- Zweck: Zeigt Risiko in Abhängigkeit vom Einkommen
-- =====================================================

SELECT 
    CASE 
        WHEN p.person_income < 20000 THEN 'Low Income'
        WHEN p.person_income BETWEEN 20000 AND 60000 THEN 'Middle Income'
        ELSE 'High Income'
    END AS income_segment,

    COUNT(*) AS total_loans,

    SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,

    ROUND(
        SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) / COUNT(*) * 100,
        2
    ) AS default_rate_percent

FROM loan l
JOIN person p ON l.person_id = p.person_id
GROUP BY income_segment
ORDER BY default_rate_percent DESC;

SELECT 
    p.person_default_on_file,
    l.loan_status_id,
    COUNT(*) AS total
FROM loan l
JOIN person p ON l.person_id = p.person_id
GROUP BY p.person_default_on_file, l.loan_status_id;

SELECT 
    i.intent,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,
    ROUND(
        SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) / COUNT(*) * 100,
        2
    ) AS default_rate_percent
FROM loan l
JOIN loan_intent i 
    ON l.loan_intent_id = i.loan_intent_id
GROUP BY i.intent
ORDER BY default_rate_percent DESC;
-- 

SELECT 
    h.home_type,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,
    ROUND(
        SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) * 1.0 
        / COUNT(*), 
        4
    ) AS default_rate
FROM loan l
JOIN person p ON l.person_id = p.person_id
JOIN home_ownership h ON p.home_id = h.home_id
GROUP BY h.home_type
ORDER BY default_rate DESC;

--
SELECT SUM(loan_amnt)
FROM loan l
JOIN person p ON l.person_id = p.person_id
WHERE l.loan_percent_income <0.05
AND l.loan_status_id = 1;

SELECT MAX(person_emp_length) FROM person;
--      
SELECT 
    CASE 
        WHEN p.person_cred_hist_length BETWEEN 0 AND 2 THEN '0-2'
        WHEN p.person_cred_hist_length BETWEEN 3 AND 5 THEN '3-5'
        WHEN p.person_cred_hist_length BETWEEN 6 AND 8 THEN '6-8'
        ELSE '9+'
    END AS credit_history_bin,

    COUNT(*) AS total_loans,

    SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,

    ROUND(
        SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) * 1.0 
        / COUNT(*), 
    4) AS default_rate

FROM person p
JOIN loan l 
    ON p.person_id = l.person_id

GROUP BY 
    CASE 
        WHEN p.person_cred_hist_length BETWEEN 0 AND 2 THEN '0-2'
        WHEN p.person_cred_hist_length BETWEEN 3 AND 5 THEN '3-5'
        WHEN p.person_cred_hist_length BETWEEN 6 AND 8 THEN '6-8'
        ELSE '9+'
    END

ORDER BY credit_history_bin;
---
SELECT 
    CASE 
        WHEN p.person_emp_length BETWEEN 0 AND 1 THEN '0-1'
        WHEN p.person_emp_length BETWEEN 2 AND 4 THEN '2-4'
        WHEN p.person_emp_length BETWEEN 5 AND 9 THEN '5-9'
        ELSE '10+'
    END AS emp_length_bin,

    COUNT(*) AS total_loans,

    SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,

    ROUND(
        SUM(CASE WHEN l.loan_status_id = 1 THEN 1 ELSE 0 END) * 1.0 
        / COUNT(*), 
    4
    ) AS default_rate

FROM person p
JOIN loan l 
    ON p.person_id = l.person_id

GROUP BY 
    CASE 
        WHEN p.person_emp_length BETWEEN 0 AND 1 THEN '0-1'
        WHEN p.person_emp_length BETWEEN 2 AND 4 THEN '2-4'
        WHEN p.person_emp_length BETWEEN 5 AND 9 THEN '5-9'
        ELSE '10+'
    END

ORDER BY emp_length_bin;


SELECT 
	g.grade,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN s.loan_status_id = 1 THEN 1 ELSE 0 END) AS defaults,
    ROUND(
        SUM(CASE WHEN s.loan_status_id = 1 THEN 1 ELSE 0 END) * 1.0 / COUNT(*),
        4
    ) AS default_rate
FROM loan l
JOIN loan_grade g ON l.loan_grade_id = g.loan_grade_id
JOIN loan_status s ON l.loan_status_id = s.loan_status_id
GROUP BY g.loan_grade_id
ORDER BY default_rate DESC;

SELECT SUM(loan_amnt) FROM loan
where loan_status_id=1 
 ;
 SELECT 
    SUM(loan_amnt) AS total_amount,
    SUM(CASE WHEN loan_status_id = 1 THEN loan_amnt ELSE 0 END) AS Ausgefallene_Kredite,
    SUM(CASE WHEN loan_status_id = 1 THEN loan_amnt ELSE 0 END) * 100.0
    / SUM(loan_amnt) AS anteil_prozent
FROM loan;
SELECT SUM(loan_amnt)
FROM loan;


-- =====================================================
-- KPI: KORRELATION Einkommen vs Kreditbetrag
-- Zweck: Misst linearen Zusammenhang zwischen Einkommen
--        und Höhe des aufgenommenen Kredits
-- =====================================================

SELECT 
    ROUND(
        (
            AVG(p.person_income * l.loan_amnt) 
            - AVG(p.person_income) * AVG(l.loan_amnt)
        ) 
        /
        (
            STDDEV(p.person_income) * STDDEV(l.loan_amnt)
        ),
        4
    ) AS correlation_income_loan
FROM loan l
JOIN person p 
    ON l.person_id = p.person_id;
    
    
-- =====================================================
-- KORRELATION NACH INCOME SEGMENT
-- =====================================================

SELECT 
    CASE 
        WHEN p.person_income < 20000 THEN 'Low'
        WHEN p.person_income BETWEEN 20000 AND 60000 THEN 'Mid'
        ELSE 'High'
    END AS income_group,

    ROUND(
        (
            AVG(p.person_income * l.loan_amnt) 
            - AVG(p.person_income) * AVG(l.loan_amnt)
        ) 
        /
        (
            STDDEV(p.person_income) * STDDEV(l.loan_amnt)
        ),
        4
    ) AS correlation

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id

GROUP BY income_group;





