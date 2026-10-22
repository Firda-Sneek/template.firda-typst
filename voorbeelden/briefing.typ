// Voorbeeld van de variant firda-briefing (opdrachtbriefing voor studenten)
// Auteur: Sven Imholz
#import "/template.typ" as template

#show: template.firda-briefing.with(
  title: "Maak een website",
  gegevens: (
    "Opleiding": "Software Developer",
    "Leerlevel": "3 (Oriënterend)",
    "Projectnummer": "3",
    "Startdatum": "2 november 2026",
    "Inleverdatum": "4 december 2026",
    "Docent": "Sven Imholz",
  ),
  authors: ("Sven Imholz",),
  date: datetime(year: 2026, month: 10, day: 22),
)

= Opdracht

Je maakt een website voor een echte opdrachtgever. Je legt de afspraken vast in een projectplan.

= Op te leveren

- Projectplan
- Functioneel ontwerp
- Werkende website

#template.firda-balkje[Lever op tijd in via Teams]
