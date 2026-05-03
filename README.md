# Optimierung-der-Kreditvergabe-durch-datenbasierte-Risikoanalyse
 Kreditrisiken besser zu verstehen, Ausfälle frühzeitig zu erkennen und datenbasierte Entscheidungen in der Kreditvergabe zu ermöglichen.


Das Thema lautet:
„Optimierung der Kreditvergabe durch datenbasierte Risikoanalyse“

Ziel dieser Analyse ist es, Kreditrisiken besser zu verstehen, Ausfälle frühzeitig zu erkennen und datenbasierte Entscheidungen in der Kreditvergabe zu ermöglichen.


📂 Datensatz & KPIs
Anzahl Datensätze: 32.581
Gesamte Kreditsumme: 309 Millionen
Ausfallvolumen: 76,56 Millionen
Ausfallquote: ~25 %

👉 Interpretation:
Eine Ausfallquote von 25 % ist relativ hoch und zeigt ein erhebliches Risiko im Kreditportfolio.

🏦 Kreditverteilung nach Zweck

Die Kredite wurden in folgende Kategorien unterteilt:

DEBT CONSOLIDATION (Schuldentilgung)
PERSONAL (Privatkredite)
EDUCATION (Ausbildung)
MEDICAL (medizinische Ausgaben)
HOME IMPROVEMENT (Renovierung)
VENTURE (Investitionen / Gründung)

👉 Ergebnis:
Der Verwendungszweck hat einen klaren Einfluss auf das Risiko.

⚙️ Datenvorbereitung

Folgende Schritte wurden durchgeführt:

Entfernen von Duplikaten
Behandlung von Ausreißern (z. B. Alter)
Umgang mit fehlenden Werten:
Employment Length → auf 0 gesetzt
Interest Rate → durch Durchschnitt je Kredit-Grade ersetzt
Normalisierung der Daten

👉 Ziel:
Saubere und vergleichbare Datenbasis für zuverlässige Modelle

🔍 Zentrale Erkenntnisse
💰 Einkommen als Schlüsselfaktor
Niedriges Einkommen → 83 % Ausfallquote
Mittleres Einkommen → 22 %
Hohes Einkommen → 9 %

👉 Fazit: Einkommen ist einer der wichtigsten Risikotreiber

📊 Risiko-Klassen (A–G)
A & B → niedriges Risiko
F & G → hohes Risiko
Überraschung: erhöhte Ausfälle auch in B, C und D

👉 Interpretation:
Die aktuelle Risikoeinstufung ist gut, aber nicht optimal

⚠️ Kritische Muster
Hoher Kredit + niedriges Einkommen → hohes Risiko
Kleine Kredite bei hohem Einkommen → unerwartete Ausfälle
Alter > 70 → erhöhte Ausfallquote
🏠 Wohnsituation
Owner → niedrigstes Risiko
Mortgage → mittleres Risiko
Rent / Other → höheres Risiko
📜 Kredithistorie
Frühere Defaults erhöhen Risiko
Aber: kein deterministischer Faktor

👉 Wichtig: Kombination mehrerer Merkmale notwendig

🤖 Modellvalidierung

Das Modell zeigt:

Konsistente Ergebnisse
Steigende Ausfallquote mit höherem Risiko-Grade
Logische und nachvollziehbare Klassifikation

👉 Fazit:
Das Modell ist geeignet für den Einsatz in der Kreditvergabe

💡 Handlungsempfehlungen
🎯 Kreditvergabe stärker risikobasiert gestalten
📉 Niedrige Einkommen strenger prüfen
🔍 Auffällige Kombinationen gezielt analysieren
🏦 Scoring-Modelle weiterentwickeln
📊 Datenqualität kontinuierlich verbessern
🧠 Modell als Grundlage für zukünftige Optimierungen nutzen
🚀 Fazit

Die Analyse zeigt deutlich, dass datenbasierte Methoden einen großen Mehrwert bieten:

Risiken können frühzeitig erkannt werden
Kreditentscheidungen werden objektiver
Verluste können reduziert werden

👉 Machine Learning und Datenanalyse sind zentrale Werkzeuge für moderne Finanzentscheidungen.
