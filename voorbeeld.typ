// Voorbeeld- en testdocument voor de firda-template (huisstijl 0.2.4).
// Importeert de template direct uit deze repo, zodat `mise run watch`
// wijzigingen in template.typ meteen laat zien.
// In een ander project: #import "@local/firda-template:0.2.4" as template
// Auteur: Sven Imholz
#import "/template.typ" as template: leisteenGroen, morgendauwBlauw, keiGrijs, levendigGeel

#show: template.firda-document.with(
  title: "Voorbeelddocument Firda-template",
  subtitle: "Huisstijl in Typst", // op de cover in het gele balkje
  authors: ("Sven Imholz",),
  date: datetime(year: 2026, month: 10, day: 22), // vaste datum; laat weg voor vandaag
  cover: true,
  // cover-balkje: [Typst-tooling Firda], // balkjetekst als er geen subtitle is
  // paginanummer-breedte: 1.7cm, // driehoek rechtsonder met paginanummer
)

= Typografie

#template.firda-intro[
  Een intro staat in Work Sans semibold. Daarna volgt de lopende tekst in Work Sans regular, altijd in zowat zwart.
]

Titel en hoofdkoppen staan in Larken (alleen regular). Zonder Larken: Constantia (Windows) of Libertinus Serif.
Hoofdstuknummers en de inhoudsopgave gebruiken grote Larken-cijfers.
_Cursief_ en *vet* gebruiken de toegestane Work Sans-gewichten.

== Tussenkopje

Tussenkopjes staan in Work Sans semibold in leisteen groen (instelbaar met `subheading-color`).

=== Kleiner tussenkopje

#lorem(30)

= Quotes en grote cijfers

#template.firda-quote(attribution: [Sven Imholz])[Wat je zelf maakt, onthoud je het best]

#template.firda-quote[Durf jij de volgende stap te zetten?]

Een illustratieve quote eindigt zonder punt; een vraag- of uitroepteken mag wel.

#grid(
  columns: (1fr,) * 3,
  template.firda-getal("24", bijschrift: [leerlevels]),
  template.firda-getal("3", bijschrift: [leerfases]),
  template.firda-getal("5", bijschrift: [weken per level], color: template.zowatZwart),
)

= Tabellen

#table(
  columns: 3,
  [Onderdeel], [Status], [Opmerking],
  [Projectplan], [Goed], [Duidelijk beschreven],
  [Functioneel ontwerp], [Voldoende], [Wireframes toevoegen],
  [Realisatie], [Onvoldoende], [Nog niet ingeleverd],
)

= Opmaakelementen

== Diagonaal vlak en diagonale lijn

Diagonalen lopen altijd onder +60°, van rand tot rand. Maximaal twee diagonalen, dus twee of drie vlakken.
De diagonale lijn loopt nooit door tekst en nooit precies over de rand tussen twee vlakken.

#figure(
  block(width: 100%, height: 6.5cm, {
    template.firda-diagonaal-vlak(
      snijlijnen: (55%, 95%),
      vullingen: (none, leisteenGroen, morgendauwBlauw),
      width: 100%,
      height: 6.5cm,
    )
    place(top + left, dx: 8mm, dy: 1cm, template.firda-diagonale-lijn(lengte: 3cm))
    place(top + left, dx: 80mm, dy: 2.5cm, template.firda-diagonale-lijn(
      lengte: 3cm,
      color: levendigGeel,
      achtergrond: leisteenGroen,
    ))
  }),
  caption: [Diagonaal vlak met twee diagonalen en twee diagonale lijnen],
  alt: "Voorbeeldvlak: wit, leisteen groen en morgendauw blauw, gescheiden door twee diagonalen van 60 graden, met een jade en een gele diagonale lijn.",
)

== Geel balkje

Een geel balkje draagt altijd een boodschap en loopt door tot de papierrand.

#template.firda-balkje[Inschrijven kan tot 1 november]

#template.firda-balkje(side: left)[Vragen? Loop even binnen bij je coach]

#lorem(25)
