// Voorbeeld- en testdocument voor de firda-template.
// Importeert de template direct uit deze repo, zodat `mise run watch`
// wijzigingen in template.typ meteen laat zien.
// In een ander project gebruik je: #import "@local/firda-template:0.1.0" as template
// Auteur: Sven Imholz
#import "/template.typ" as template

#show: template.firda_template.with(
  title: "Voorbeelddocument Firda-template",
  authors: ("Sven Imholz",),
)

#title()

Dit document laat zien hoe de Firda-huisstijl eruitziet.

#outline()

= Kopjes en tekst

== Subkopje

#lorem(40)

= Tabellen

#table(
  columns: 3,
  [Onderdeel], [Status], [Opmerking],
  [Projectplan], [Goed], [Duidelijk beschreven],
  [Functioneel ontwerp], [Voldoende], [Wireframes toevoegen],
  [Realisatie], [Onvoldoende], [Nog niet ingeleverd],
)

= Huisstijlkleuren

#let kleur(naam, k) = box(width: 100%, inset: 0.5em, fill: k, text(fill: if k == template.zowatZwart or k == template.leisteenGroen { white } else { black }, naam))

#grid(
  columns: (1fr,) * 2,
  gutter: 0.5em,
  kleur("leisteenGroen", template.leisteenGroen),
  kleur("morgendauwBlauw", template.morgendauwBlauw),
  kleur("levendigGeel", template.levendigGeel),
  kleur("keiGrijs", template.keiGrijs),
  kleur("jadeGrijsgroen", template.jadeGrijsgroen),
  kleur("zowatZwart", template.zowatZwart),
)
