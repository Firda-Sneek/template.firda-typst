// Voorbeeld van de variant firda-docentblad (alleen voor docenten)
// Auteur: Sven Imholz
#import "/template.typ" as template

#show: template.firda-docentblad.with(
  title: "Docentblad: Maak een website",
  authors: ("Sven Imholz",),
  date: datetime(year: 2026, month: 10, day: 22),
)

= Beoordeling

#table(
  columns: (auto, 1fr),
  [Criterium], [Let op],
  [Projectplan], [Zijn de afspraken getekend met start- en einddatum?],
  [Ontwerp], [Past het ontwerp bij de wensen van de opdrachtgever?],
)

= Antwoordindicatie

#lorem(40)
