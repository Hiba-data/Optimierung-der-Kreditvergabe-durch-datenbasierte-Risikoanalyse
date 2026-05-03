use credit_risk_dataset;

/* 
Teile die Kreditnehmer mithilfe einer CASE WHEN  Abfrage in drei Risikogruppen ein: hohes, mittleres und niedriges Risiko. 
Erarbeite die Grenzwerte für die Einteilung aus deiner Analyse in Aufgabe 1 
und begründe, warum du welche Parameter und Schwellenwerte gewählt 
hast. 
Prüfe anschließend die Verteilung der Risikogruppen – diese muss im 
Sinne der Bank ausgewogen sein (eine konkrete Erklärung dazu, findest du weiter unten im Text).*/


-- =====================================================
-- RISIKOKLASSIFIKATION DER KREDITNEHMER
-- Ziel:
-- Ausgewogene Einteilung in HOCH / MITTEL / NIEDRIGES Risiko
--
-- Hinweis (Business-Relevanz):
-- Die Wahl der Grenzwerte beeinflusst direkt die Strategie der Bank:
--
-- • Zu viele "HOCH RISIKO" → Bank vergibt weniger Kredite → geringere Gewinne
-- • Zu viele "NIEDRIG RISIKO" → Risiko wird unterschätzt → höhere Kreditausfälle
--
-- Ziel ist eine realistische Balance zwischen Gewinn und Risikosteuerung.
-- =====================================================

SELECT 
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,

    CASE 
        -- 🔴 HOHES RISIKO
        WHEN (p.person_income < 20000 AND l.loan_amnt > 50000)
             OR l.loan_amnt > (p.person_income * 2)
             OR l.loan_percent_income > 0.6
             OR l.loan_int_rate > 25
        THEN 'HOHES RISIKO'

        -- 🟠 MITTLERES RISIKO
        WHEN l.loan_percent_income > 0.3
             OR l.loan_amnt > (p.person_income * 1.2)
             OR l.loan_int_rate > 15
        THEN 'MITTLERES RISIKO'

        -- 🟢 NIEDRIGES RISIKO
        ELSE 'NIEDRIGES RISIKO'
    END AS risk_group

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id;
    
    
-- ================== VIEW: RISIKOKLASSIFIKATION DER KREDITNEHMER ==================

-- =====================================================
-- Diese View erstellt eine dynamische Risikoeinstufung
-- (HOHES / MITTLERES / NIEDRIGES RISIKO)
-- basierend auf Einkommen, Kreditbetrag, Belastung und Zinssatz
-- =====================================================

CREATE VIEW vw_risk_classification AS
SELECT 
    p.person_id,
    p.person_income,
    l.loan_amnt,
    l.loan_percent_income,
    l.loan_int_rate,

    CASE 
        -- 🔴 HOHES RISIKO
        WHEN (p.person_income < 20000 AND l.loan_amnt > 50000)
             OR l.loan_amnt > (p.person_income * 2)
             OR l.loan_percent_income > 0.6
             OR l.loan_int_rate > 25
        THEN 'HOHES RISIKO'

        -- 🟠 MITTLERES RISIKO
        WHEN l.loan_percent_income > 0.3
             OR l.loan_amnt > (p.person_income * 1.2)
             OR l.loan_int_rate > 15
        THEN 'MITTLERES RISIKO'

        -- 🟢 NIEDRIGES RISIKO
        ELSE 'NIEDRIGES RISIKO'
    END AS risk_group

FROM loan l
JOIN person p 
    ON l.person_id = p.person_id;
    
    
    
    

-- =====================================================
-- NEUE LOAN GRADES BASIEREND AUF RISIKO
-- Ziel: fairere, risikobasierte Kreditbewertung
-- =====================================================
CREATE VIEW vw_risikoklassen_verteilung AS
SELECT 
    risikoklasse,
    COUNT(*) AS anzahl,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS anteil_prozent
FROM (
    SELECT 
        CASE 

            -- 🟢 Niedriges Risiko
            WHEN 
                l.loan_percent_income < 0.15
                AND p.person_income > 60000
                AND (h.home_type = 'OWNER'
                     OR p.person_default_on_file = 'N')
            THEN 'Niedriges Risiko'

            -- 🟡 Mittleres Risiko
            WHEN 
                (l.loan_percent_income BETWEEN 0.15 AND 0.20
                 AND p.person_income BETWEEN 20000 AND 60000)
                OR h.home_type = 'MORTGAGE'
                OR li.intent IN ('PERSONAL', 'HOMEIMPROVEMENT')
            THEN 'Mittleres Risiko'

            -- 🔴 Hohes Risiko
            WHEN 
				p.person_age > 70
                AND (l.loan_percent_income > 0.20
                 AND p.person_income < 20000)
                 
                OR h.home_type = 'RENT'
                OR li.intent IN ('MEDICAL', 'DEBTCONSOLIDATION')
            THEN 'Hohes Risiko'

            ELSE 'Nicht klassifiziert'
        END AS risikoklasse

    FROM loan l
    JOIN person p ON l.person_id = p.person_id
    JOIN home_ownership h ON p.home_id = h.home_id
    JOIN loan_intent li ON li.loan_intent_id = l.loan_intent_id
) t
GROUP BY risikoklasse;
-- ---------------------------------------------------------------------------
SELECT 
    risikoklasse,
    COUNT(*) AS anzahl,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS anteil_prozent
FROM (
    SELECT 
        CASE 

            -- 🔴 Hohes Risiko (zuerst prüfen!)
            WHEN 
                (
                    p.person_age > 70
                    AND l.loan_percent_income > 0.20
                    AND p.person_income < 20000
                )
                OR h.home_type = 'RENT'
                OR li.intent IN ('MEDICAL', 'DEBTCONSOLIDATION')
            THEN 'Hohes Risiko'

            -- 🟢 Niedriges Risiko
            WHEN 
                l.loan_percent_income < 0.15
                AND p.person_income > 60000
                AND (
                    h.home_type = 'OWNER'
                    OR p.person_default_on_file = 'N'
                )
            THEN 'Niedriges Risiko'

            -- 🟡 Mittleres Risiko
            WHEN 
                (
                    l.loan_percent_income BETWEEN 0.15 AND 0.20
                    AND p.person_income BETWEEN 20000 AND 60000
                )
                OR h.home_type = 'MORTGAGE'
                OR li.intent IN ('PERSONAL', 'HOMEIMPROVEMENT')
            THEN 'Mittleres Risiko'

            ELSE 'Nicht klassifiziert'
        END AS risikoklasse

    FROM loan l
    JOIN person p ON l.person_id = p.person_id
    JOIN home_ownership h ON p.home_id = h.home_id
    JOIN loan_intent li ON li.loan_intent_id = l.loan_intent_id
) t
GROUP BY risikoklasse;

-- ========================== Valiedierung ======================================================
SELECT 
    risikoklasse,
    COUNT(*) AS anzahl_kredite,

    SUM(CASE WHEN loan_status_id = 1 THEN 1 ELSE 0 END) AS ausfaelle,

    ROUND(
        SUM(CASE WHEN loan_status_id = 1 THEN 1 ELSE 0 END) 
        / NULLIF(COUNT(*), 0) * 100, 2
    ) AS ausfallquote_prozent

FROM (
    SELECT 
        l.loan_status_id,
        CASE 

            -- 🟢 Niedriges Risiko
            WHEN 
				
                l.loan_percent_income < 0.15
                AND p.person_income > 60000
                AND (h.home_type = 'OWNER'
                     OR p.person_default_on_file = 'N')
            THEN 'Niedriges Risiko'

            -- 🟡 Mittleres Risiko
            WHEN 
                (l.loan_percent_income BETWEEN 0.15 AND 0.20
                 AND p.person_income BETWEEN 20000 AND 60000)
                OR h.home_type = 'MORTGAGE'
                OR li.intent IN ('PERSONAL', 'HOMEIMPROVEMENT')
            THEN 'Mittleres Risiko'

            -- 🔴 Hohes Risiko
            WHEN 
                (p.person_age > 70
                AND l.loan_percent_income > 0.20
                 AND p.person_income < 20000)
                OR h.home_type = 'RENT'
                OR li.intent IN ('MEDICAL', 'DEBTCONSOLIDATION')
               
            THEN 'Hohes Risiko'

            ELSE 'Nicht klassifiziert'
        END AS risikoklasse

    FROM loan l
    JOIN person p ON l.person_id = p.person_id
    JOIN home_ownership h ON p.home_id = h.home_id
    JOIN loan_intent li ON li.loan_intent_id = l.loan_intent_id
) t

GROUP BY risikoklasse
ORDER BY ausfallquote_prozent DESC;