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

#let firda_template(title: "Firda template-document", authors: (), doc) = {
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

  let heading_settings(size: 1em, it) = text(fill: leisteenGroen, font: "Constantia", size: size)[#it]

  show title: heading_settings.with(size: 2em)
  show heading: heading_settings

  // Tabellen layout
  show table: set table(stroke: none, inset: 1em)
  show table.cell: it => {
    if it.x == 0 or it.y == 0 {
      strong(it)
    } else {
      it
    }
  }

  set table(fill: (x, y) => if y == 0 {
    jadeGrijsgroen
  } else if x == 0 { color.lighten(jadeGrijsgroen, 40%) } else if calc.rem(y, 2) == 0 {
    color.lighten(jadeGrijsgroen, 80%)
  })

  set document(title: title, author: authors)

  doc
}

#let firda_document(title: "Firda template-document", authors: (), title_page_content: [], doc) = {
  show: firda_template.with(title: title, authors: authors)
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
