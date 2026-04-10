#let leisteenGroen = rgb("#3a5757")
#let morgendauwBlauw = rgb("#95cdea")
#let levendigGeel = rgb("#ffcd00")
#let keiGrijs = rgb("#7e9e9b")
#let jadeGrijsgroen = rgb("#bccec2")
#let wit = rgb("#ffffff")
#let zowatZwart = rgb("#3c3c3c")
#let margin = 3cm

#let firda_logo = image("./assets/Firda_Logo_Groen_RGB.svg")
#let firda_logo_met_driehoek = box(
  [
    #place(
      top + left,
      layout(size => [
        #let (height, width) = measure([#firda_logo], ..size)
        #polygon(fill: jadeGrijsgroen, (0pt, 0pt), ((width * 0.7055), 0pt), (0pt, width * 1.222))
      ]),
    )
    #firda_logo
  ],
)

#let firda_template(title, authors, title_page_content, doc) = {
  set page(fill: white)
  set heading(numbering: "1.")
  set text(
    fill: zowatZwart,
    size: 14pt,
    font: "Segoe UI",
    lang: "nl",
  )
  set page(
    margin: margin,
    header: place(
      left + top,
      float: true,
      dx: -margin,
      firda_logo_met_driehoek,
    ),
    numbering: "1/1",
    number-align: end,
  )

  show heading.where(level: 1): it => pagebreak(weak: true) + it

  let heading_settings = it => text(fill: leisteenGroen, font: "Constantia")[#it]

  show title: heading_settings
  show title: set text(size: 1.5em)
  show heading: heading_settings

  // Ref functie laat hiermee de inhoud van de heading zien.
  // Voor een gegeven heading met label: [ = Heading naam <heading-label> ]
  // maakt de ref functie met deze show regel een output van: [In deze tekst wordt verwezen naar Heading naam (p. 3)]
  // Waar (p. 3) de pagina is waar de heading zich bevindt en `Heading naam` de naam van de heading is.
  // Als er niet verwezen wordt naar een heading dan wordt de gebruikelijke wijze van refereren gebruikt.
  show ref: it => if it.element.func() != heading { it } else {
    let l = it.target // label
    let h = it.element // heading
    link(l, [#h.body (p. #h.location().page())])
  }
  // Tabellen layout
  show table: set table(stroke: zowatZwart, inset: 1em)
  show table.cell: it => {
    if it.x == 0 or it.y == 0 {
      strong(it)
    } else {
      it
    }
  }

  set table(fill: (x, y) => if calc.rem(y, 2) == 0 or x == 0 { jadeGrijsgroen })

  set document(title: title, author: authors)

  // Document preamble
  [
    #std.title()

    Geschreven door:
    #if type(authors) == array {
      authors = authors.sorted()
      for author in authors { if author != authors.last() [#author, ] else [#author] }
    } else {
      authors
    }

    Voor het laatst gecompileerd op #datetime.today().display("[day]-[month]-[year]").

    #title_page_content

    #outline()
  ]
  // The document content
  doc
}
