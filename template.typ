// firda-template – Typst-template in de Firda-huisstijl
// Auteur: Sven Imholz
// Huisstijlregels en de vertaling naar deze template: docs/huisstijl.md

// ---------------------------------------------------------------------------
// Kleuren
// ---------------------------------------------------------------------------
#let leisteenGroen = rgb("#3a5757")
#let morgendauwBlauw = rgb("#95cdea")
#let levendigGeel = rgb("#ffcd00")
#let keiGrijs = rgb("#7e9e9b") // alleen als vlak/decoratie, niet voor kleine tekst
#let jadeGrijsgroen = rgb("#bccec2") // alleen als vlak/decoratie, te weinig contrast voor tekst
#let wit = rgb("#ffffff")
#let zowatZwart = rgb("#3c3c3c")
#let linkBlauw = morgendauwBlauw.darken(45%) // links: contrast ±5,2:1 op wit (WCAG AA)
#let margin = 3cm

// Kleuren die als tekstkleur voor tussenkopjes/quotes zijn toegestaan
#let accentkleuren = (leisteenGroen, morgendauwBlauw, keiGrijs)

// ---------------------------------------------------------------------------
// Lettertypes
// ---------------------------------------------------------------------------
// Larken (alleen regular) voor titel, hoofdkoppen, quotes en grote cijfers.
// Larken is commercieel: iedereen licenseert hem zelf (zie docs/huisstijl.md).
// Work Sans voor al het andere (meegeleverd in assets/fonts, OFL).
//
// Typst kan niet zien welke fonts er zijn en waarschuwt bij elke onbekende
// fontnaam ("unknown font family"). Daarom staan alleen fonts in de lijst die
// er zijn of die je aanzet:
// - Larken: --input firda-larken=true, of parameter larken: true. De
//   mise-tasks geven de input mee als install Larken vond of FIRDA_LARKEN=1.
// - Constantia en Segoe UI (Office-vervangers): --input
//   firda-systeemfonts=true, of parameter system-fonts: true. De mise-tasks
//   doen dat op Windows of met FIRDA_SYSTEEMFONTS=1.
// Libertinus Serif zit in Typst zelf en is altijd de laatste fallback.
#let _aan(naam) = lower(sys.inputs.at(naam, default: "")) in ("true", "1", "yes", "ja")
#let _font-lijsten(larken: auto, system-fonts: auto) = {
  let l = if larken == auto { _aan("firda-larken") } else { larken }
  let s = if system-fonts == auto { _aan("firda-systeemfonts") } else { system-fonts }
  assert(type(l) == bool, message: "larken moet auto, true of false zijn")
  assert(type(s) == bool, message: "system-fonts moet auto, true of false zijn")
  (
    kop: (if l { ("Larken",) } else { () }) + (if s { ("Constantia",) } else { () }) + ("Libertinus Serif",),
    tekst: ("Work Sans",) + (if s { ("Segoe UI",) } else { () }) + ("Libertinus Serif",),
  )
}
// Standaardlijsten volgens de inputs (zonder inputs: alleen meegeleverde fonts)
#let kop-fonts = _font-lijsten().kop
#let tekst-fonts = _font-lijsten().tekst
// Actuele lijsten; firda-template zet ze volgens larken/system-fonts
#let _fonts = state("firda-fonts", _font-lijsten())

// Standaardgroottes voor A4
#let titel-grootte = 36pt
#let kop1-grootte = 24pt

#let _check-kleur(kleur, toegestaan, wat) = {
  assert(
    toegestaan.contains(kleur),
    message: wat + ": kleur niet toegestaan volgens de Firda-huisstijl (zie docs/huisstijl.md)",
  )
}

// HTML-export (typst compile --features html --format html): print-opmaak
// (pagina, marges, driehoeken, grids, v()) bestaat daar niet. Functies hieronder
// kiezen met `context _html()` voor semantische HTML; de PDF blijft gelijk.
// De bijbehorende webstijl staat in template.firda-css.
#let _html() = target() == "html"
#let _html-elem(tag, attrs: (:), body) = html.elem(tag, attrs: attrs, body)

// ---------------------------------------------------------------------------
// Logo
// ---------------------------------------------------------------------------
#let firda-logo = image("./assets/Firda_Logo_Groen_RGB.svg", alt: "Logo van Firda")
#let firda_logo = firda-logo // deprecated alias

// De driehoek achter het logo heeft een schuine zijde van 60° (zoals de
// snede tussen de 'r' en de 'd' in het logo). De driehoek schaalt mee met
// de breedte van het logo, dus de hoek blijft 60°.
// width: breedte van het logobestand (auto = passend in de header). Het
// woordmerk zelf is ca. 75% van die breedte.
#let _logo-met-driehoek(width: auto) = context if _html() { firda-logo } else {
  let logo = if width == auto { firda-logo } else {
    image("./assets/Firda_Logo_Groen_RGB.svg", alt: "Logo van Firda", width: width)
  }
  box(
    [
      #place(
        top + left,
        layout(size => [
          #let (height, width) = measure([#logo], ..size)
          #pdf.artifact(polygon(fill: jadeGrijsgroen, (0pt, 0pt), ((width * 0.7055), 0pt), (0pt, width * 1.222)))
        ]),
      )
      #logo
    ],
  )
}
#let firda-logo-met-driehoek = _logo-met-driehoek()
#let firda_logo_met_driehoek = firda-logo-met-driehoek // deprecated alias

// Paginanummer in een donkere driehoek rechtsonder, tegen de onder- en
// rechterrand (aflopend). De schuine zijde staat onder +60° zoals de andere
// diagonalen: breedte b, hoogte b·√3. Het nummer (wit, Work Sans semibold)
// staat in het brede onderste deel, met minstens ca. 0,4·b tot de schuine
// rand. Decoratief: driehoek en nummer zijn een PDF-artifact (paginering).
// Standaard b = 1,7 cm: hoogte 2,94 cm, dus kleiner dan de onder- en
// rechtermarge (3 cm). Tekst, tabellen, voetnoten en een aflopend balkje
// blijven daardoor altijd vrij van de driehoek.
#let _paginanummer-driehoek(b, fonts) = context {
  // Geplaatst t.o.v. de hoek rechtsonder (werkt ook bij flipped: true en
  // height: auto), niet via page.width/page.height.
  let h = b * calc.sqrt(3)
  let schaal = b / 1.7cm
  let nr = text(
    font: fonts,
    weight: "semibold",
    size: 11pt * schaal,
    fill: wit,
    top-edge: "cap-height",
    bottom-edge: "baseline",
    counter(page).display("1"),
  )
  let w = measure(nr).width
  // midden van het nummer op 0,32·b van de rechterrand, basislijn op 0,3·b
  pdf.artifact({
    place(bottom + right, polygon(fill: leisteenGroen, (0pt, h), (b, h), (b, 0pt)))
    place(bottom + right, dx: -(0.32 * b - w / 2), dy: -0.3 * b, nr)
  })
}

// ---------------------------------------------------------------------------
// Basis-template
// ---------------------------------------------------------------------------
#let firda-template(
  title: "Firda template-document",
  authors: (),
  lang: "nl",
  font-size: 11pt,
  title-size: titel-grootte,
  heading1-size: kop1-grootte,
  heading-numbering: "1.",
  pagebreak-h1: true,
  subheading-color: leisteenGroen,
  paper: "a4",
  date: auto,
  larken: auto,
  system-fonts: auto,
  paginanummer-driehoek: true,
  paginanummer-breedte: 1.7cm,
  doc,
) = {
  _check-kleur(subheading-color, accentkleuren, "subheading-color")
  assert(
    paginanummer-breedte >= 1cm and paginanummer-breedte <= 3cm,
    message: "firda-template: paginanummer-breedte moet tussen 1cm en 3cm liggen",
  )
  let fl = _font-lijsten(larken: larken, system-fonts: system-fonts)
  let kop-fonts = fl.kop
  let tekst-fonts = fl.tekst

  set document(title: title, author: authors, date: date)
  show: it => context if _html() { it } else {
  set page(
    paper: paper,
    fill: white,
    margin: margin,
    header: place(left + top, float: true, dx: -margin, firda-logo-met-driehoek),
    numbering: "1",
    footer: if paginanummer-driehoek { none } else { auto },
    foreground: if paginanummer-driehoek { _paginanummer-driehoek(paginanummer-breedte, tekst-fonts) },
  )
  it
  }
  set text(fill: zowatZwart, size: font-size, font: tekst-fonts, lang: lang)
  set par(leading: 0.7em, spacing: 1.2em)
  set heading(numbering: heading-numbering)

  // Titel: Larken regular, zowatZwart
  show std.title: set text(font: kop-fonts, weight: "regular", size: title-size, fill: zowatZwart)
  show std.title: set block(below: 1em)

  // Hoofdkop (niveau 1): Larken regular, zowatZwart, met groot hoofdstuknummer
  // in leisteen groen IN DE LINKERMARGE; de koptekst lijnt uit met de
  // tekstkolom en een lange kop loopt daarin door. De eerste regel van de kop staat
  // op dezelfde basislijn als het nummer. Het nummer hoort bij de kop (H1-tag).
  show heading.where(level: 1): it => {
    if pagebreak-h1 { pagebreak(weak: true) }
    set text(font: kop-fonts, weight: "regular", fill: zowatZwart)
    set par(justify: false)
    let kop = text(size: heading1-size, top-edge: "cap-height", it.body)
    block(above: 1.5em, below: 1em, sticky: true, width: 100%, {
      if it.numbering != none and type(it.numbering) == str {
        context {
          let nr = counter(heading).display(it.numbering).trim(".", at: end)
          let nr-grootte = heading1-size * 1.6
          let hoogte(grootte) = measure(text(size: grootte, top-edge: "cap-height", bottom-edge: "baseline", "H")).height
          // Kapitaalhoogte van nummer en kop verschillen; schuif de kop omlaag
          // zodat beide basislijnen gelijk liggen.
          let verschil = hoogte(nr-grootte) - hoogte(heading1-size)
          // Het nummer hangt in de linkermarge (rechts uitgelijnd tegen de
          // tekstkolom); de koptekst lijnt uit met de lopende tekst.
          let nr-tekst = text(size: nr-grootte, fill: leisteenGroen, top-edge: "cap-height", bottom-edge: "baseline", nr)
          let afstand = 0.4em
          place(top + left, dx: -(measure(nr-tekst).width + afstand), nr-tekst)
          pad(top: verschil, kop)
        }
      } else {
        kop
      }
    })
  }

  // Tussenkopjes (niveau 2+): Larken regular (net als H1) in een huisstijlkleur,
  // nummer in de linkermarge
  show heading.where(level: 2): set text(size: font-size * 1.35)
  show heading.where(level: 3): set text(size: font-size * 1.15)
  show heading: it => {
    if it.level == 1 { return it }
    set text(font: kop-fonts, weight: "regular", fill: subheading-color)
    // Het nummer hangt in de linkermarge, net als bij hoofdstukken; de
    // koptekst lijnt uit met de tekstkolom.
    block(above: 1.4em, below: 0.8em, sticky: true, {
      if it.numbering != none {
        context {
          let nr = counter(heading).display(it.numbering)
          place(top + left, dx: -(measure(nr).width + 0.5em), nr)
        }
      }
      it.body
    })
  }

  // Inhoudsopgave: hoofdstukken met grote Larken-cijfers
  // Vaste nummerkolom (breed genoeg voor twee cijfers), tekst op de basislijn
  // van het nummer; kopjes zonder nummer lijnen uit met de tekstkolom.
  // Staat ná de kopregels zodat hij eerst werkt. HTML: gewone kop <h2> (h1 is
  // de titel) t/m <h6>, met het Typst-nummer in <span class="firda-nr">.
  show: it => context if _html() {
    // Nummer als <span class="firda-nr"> (zelfde tekst als in de PDF); de
    // webstijl hangt het in de marge.
    show heading: it => _html-elem("h" + str(calc.min(it.level + 1, 6)), {
      if it.numbering != none {
        let nr = counter(heading).display(it.numbering)
        if it.level == 1 and type(nr) == str { nr = nr.trim(".", at: end) }
        _html-elem("span", attrs: (class: "firda-nr"), nr)
      }
      it.body
    })
    it
  } else { it }

  show outline.entry.where(level: 1): it => context if _html() { it } else {
    set block(above: 1.1em)
    let el = it.element
    let genummerd = el.func() == heading and el.numbering != none and type(el.numbering) == str
    let nr-stijl = (font: kop-fonts, weight: "regular", fill: leisteenGroen, top-edge: "cap-height", bottom-edge: "baseline")
    context {
      let nr-grootte = 1.8em.to-absolute()
      let hoogte(..opts) = measure(text(top-edge: "cap-height", bottom-edge: "baseline", ..opts, "H")).height
      let verschil = hoogte(..nr-stijl, size: nr-grootte) - hoogte(weight: "semibold")
      let kolom = measure(text(..nr-stijl, size: nr-grootte, "00")).width
      let nr = if genummerd {
        let n = numbering(el.numbering, ..counter(heading).at(el.location())).trim(".", at: end)
        text(..nr-stijl, size: nr-grootte, n)
      }
      link(el.location(), grid(
        columns: (kolom, 1fr),
        column-gutter: 0.4em,
        align: top + left,
        nr,
        pad(top: if genummerd { verschil } else { 0pt }, text(weight: "semibold", top-edge: "cap-height", it.inner())),
      ))
    }
  }

  _fonts.update(fl)

  // HTML: grid wordt anders genegeerd (inhoud kwijt). Cellen worden <div>'s in
  // <div class="firda-grid">; de webstijl zet ze naast elkaar.
  show grid: it => context if _html() {
    _html-elem("div", attrs: (class: "firda-grid"), it.children.filter(c => c.func() == grid.cell).map(c => _html-elem("div", c.body)).join())
  } else { it }

  // Links (URL's): donker morgendauw blauw met onderstreping, zodat duidelijk is
  // dat je erop kunt klikken. Interne links (inhoudsopgave, verwijzingen)
  // houden hun eigen opmaak.
  show link: it => if type(it.dest) == str {
    underline(stroke: 0.6pt + linkBlauw, offset: 2pt, text(fill: linkBlauw, it))
  } else { it }

  // Tabellen
  show table: set table(stroke: none, inset: 0.75em)
  show table.cell: it => if it.x == 0 or it.y == 0 { strong(it) } else { it }
  set table(fill: (x, y) => if y == 0 {
    jadeGrijsgroen
  } else if x == 0 { color.lighten(jadeGrijsgroen, 40%) } else if calc.rem(y, 2) == 0 {
    color.lighten(jadeGrijsgroen, 80%)
  })

  doc
}

// ---------------------------------------------------------------------------
// Tekstelementen
// ---------------------------------------------------------------------------

// Intro: Work Sans semibold, zowatZwart of leisteenGroen
#let firda-intro(body, color: zowatZwart) = {
  _check-kleur(color, (zowatZwart, leisteenGroen, black), "firda-intro")
  context if _html() { _html-elem("p", attrs: (class: "firda-intro"), strong(body)) } else {
    block(below: 1.4em, text(weight: "semibold", size: 1.15em, fill: color, body))
  }
}

// Subtitel: Work Sans light
#let firda-subtitel(body) = context if _html() { _html-elem("p", attrs: (class: "firda-subtitel"), body) } else {
  block(text(weight: "light", size: 1.4em, body))
}

// Quote in Larken met groot aanhalingsteken. Grootte ≈ 1/3 van de titelgrootte.
// Huisstijlregel: een illustratieve quote eindigt zonder punt (? en ! mogen wel).
// Interpunctie wordt bewust niet automatisch aangepast.
#let firda-quote(body, attribution: none, color: leisteenGroen, size: titel-grootte / 3) = {
  _check-kleur(color, accentkleuren, "firda-quote")
  context if _html() { quote(block: true, attribution: attribution, body) } else { block(above: 1.6em, below: 1.6em, context {
    // Aanhalingsteken ongeveer even hoog als een 'j' (met punt) in de
    // quote-tekst; het teken zelf is ca. 0,28 em hoog.
    let kop-fonts = _fonts.get().kop
    let h-j = measure(text(font: kop-fonts, size: size, top-edge: "bounds", bottom-edge: "bounds", "j")).height
    let teken-grootte = h-j / 0.28
    let teken = pdf.artifact(block(height: h-j, below: 0.6em, place(top + left, text(
      font: kop-fonts,
      weight: "regular",
      size: teken-grootte,
      fill: color,
      top-edge: "bounds",
      "“",
    ))))
    quote(block: true, quotes: false, attribution: attribution, {
      teken
      text(font: kop-fonts, weight: "regular", size: size, fill: color, body)
    })
  }) }
}

// Groot getal (infographics): Larken-cijfer met bijschrift in Work Sans
#let firda-getal(getal, bijschrift: none, color: leisteenGroen, size: titel-grootte * 1.6) = {
  _check-kleur(color, (leisteenGroen, morgendauwBlauw, zowatZwart), "firda-getal")
  context if _html() {
    _html-elem("p", attrs: (class: "firda-getal"), { strong(getal); if bijschrift != none { [ ]; bijschrift } })
  } else { box(stack(
    spacing: 0.4em,
    text(font: _fonts.get().kop, weight: "regular", size: size, fill: color, top-edge: "cap-height", getal),
    if bijschrift != none { text(size: 0.9em, bijschrift) },
  )) }
}

// ---------------------------------------------------------------------------
// Opmaakelementen: diagonaal vlak, diagonale lijn, geel balkje
// Alle schuine zijden lopen onder +60° (oplopend naar rechts), net als de
// snede tussen 'r' en 'd' in het logo. Nooit gespiegeld.
// ---------------------------------------------------------------------------
#let _wortel3 = calc.sqrt(3)

// Snijdt een polygoon af met de 60°-lijn x + y/√3 = c.
// voor: true -> deel rechtsonder de lijn, false -> deel linksboven.
#let _knip(punten, c, voor) = {
  let f(p) = p.at(0) + p.at(1) / _wortel3 - c
  let binnen(p) = if voor { f(p) >= 0pt } else { f(p) < 0pt }
  let uit = ()
  let n = punten.len()
  for i in range(n) {
    let p = punten.at(i)
    let q = punten.at(calc.rem(i + 1, n))
    if binnen(p) { uit.push(p) }
    if binnen(p) != binnen(q) {
      let t = f(p) / (f(p) - f(q))
      uit.push((p.at(0) + (q.at(0) - p.at(0)) * t, p.at(1) + (q.at(1) - p.at(1)) * t))
    }
  }
  uit
}

#let _oppervlak(punten) = {
  let n = punten.len()
  let som = 0.0
  for i in range(n) {
    let (x1, y1) = punten.at(i)
    let (x2, y2) = punten.at(calc.rem(i + 1, n))
    som += (x1 / 1pt) * (y2 / 1pt) - (x2 / 1pt) * (y1 / 1pt)
  }
  calc.abs(som) / 2
}

// Diagonaal vlak: verdeelt een pagina (of een vlak van width x height) met
// 1 of 2 diagonalen onder 60° in 2 of 3 vlakken, van rand tot rand.
// - snijlijnen: waar elke diagonaal de bovenrand snijdt, als ratio van de
//   breedte (mag > 100%: dan komt de lijn binnen via de rechterrand).
// - vullingen: per vlak (van linksboven naar rechtsonder) none (wit, ruimte
//   voor tekst), een huisstijlkleur of een afbeelding (content).
// - min-vlak: kleinste toegestane vlak als ratio van het totaal.
#let firda-diagonaal-vlak(
  snijlijnen: (85%,),
  vullingen: (none, leisteenGroen),
  width: auto,
  height: auto,
  min-vlak: 10%,
) = {
  assert(snijlijnen.len() in (1, 2), message: "firda-diagonaal-vlak: gebruik 1 of 2 diagonalen (maximaal 3 vlakken)")
  assert(vullingen.len() == snijlijnen.len() + 1, message: "firda-diagonaal-vlak: geef precies één vulling per vlak")
  let _maat(v, totaal, standaard) = if v == auto { standaard } else if type(v) == ratio {
    totaal * (v / 100%)
  } else if type(v) == relative { v.length.to-absolute() + totaal * (v.ratio / 100%) } else { v.to-absolute() }
  context if _html() { none } else { layout(ruimte => context {
    let b = _maat(width, ruimte.width, page.width)
    let h = _maat(height, ruimte.height, page.height)
    let rechthoek = ((0pt, 0pt), (b, 0pt), (b, h), (0pt, h))
    let cs = snijlijnen.map(s => b * (s / 100%)).sorted()
    for c in cs {
      assert(c > 0pt and c < b + h / _wortel3, message: "firda-diagonaal-vlak: een diagonaal moet van rand tot rand lopen")
    }
    let vlakken = if cs.len() == 1 {
      (_knip(rechthoek, cs.at(0), false), _knip(rechthoek, cs.at(0), true))
    } else {
      (
        _knip(rechthoek, cs.at(0), false),
        _knip(_knip(rechthoek, cs.at(0), true), cs.at(1), false),
        _knip(rechthoek, cs.at(1), true),
      )
    }
    let totaal = (b / 1pt) * (h / 1pt)
    for v in vlakken {
      assert(
        v.len() >= 3 and _oppervlak(v) >= totaal * (min-vlak / 100%),
        message: "firda-diagonaal-vlak: een vlak is te klein; verschuif de diagonalen",
      )
    }
    pdf.artifact(box(width: b, height: h, {
      for (v, vulling) in vlakken.zip(vullingen) {
        if vulling == none { continue }
        let fill = if type(vulling) == color { vulling } else {
          tiling(size: (b, h), block(width: b, height: h, clip: true, {
            set image(width: 100%, height: 100%, fit: "cover")
            vulling
          }))
        }
        place(top + left, polygon(fill: fill, ..v))
      }
    }))
  }) }
}

// Diagonale lijn onder +60° (decoratief). Op wit: jadeGrijsgroen,
// leisteenGroen, keiGrijs, morgendauwBlauw of levendigGeel. Op een gekleurde
// achtergrond: alleen levendigGeel of wit. Nooit zowatZwart, nooit over tekst
// en nooit precies op de rand tussen twee vlakken.
#let firda-diagonale-lijn(lengte: 4cm, color: jadeGrijsgroen, dikte: 3pt, achtergrond: white) = {
  let toegestaan = if achtergrond == white or achtergrond == wit {
    (jadeGrijsgroen, leisteenGroen, keiGrijs, morgendauwBlauw, levendigGeel)
  } else {
    (levendigGeel, white, wit)
  }
  _check-kleur(color, toegestaan, "firda-diagonale-lijn")
  let dx = lengte / 2 // cos 60°
  let dy = lengte * _wortel3 / 2 // sin 60°
  context if _html() { none } else { pdf.artifact(box(width: dx, height: dy, line(start: (0pt, dy), end: (dx, 0pt), stroke: (paint: color, thickness: dikte, cap: "butt")))) }
}

// Geel balkje: accent in levendigGeel met een boodschap (body is verplicht).
// Altijd horizontaal, één schuine zijde van 60°, de andere kant loopt door
// tot de papierrand (links of rechts, side: left/right). Tekst: Work Sans
// Medium in zowatZwart; de hoogte past zich aan de tekst aan.
// - max-width: maximale tekstbreedte (ratio: relatief aan de tekstbreedte van de
//   pagina); langere tekst loopt door op een volgende regel.
#let firda-balkje(body, side: right, inset: 0.6em, max-width: 80%) = {
  assert(side == left or side == right, message: "firda-balkje: side moet left of right zijn")
  assert(body != none and body != [], message: "firda-balkje: een balkje is nooit leeg")
  context if _html() { _html-elem("p", attrs: (class: "firda-balkje"), _html-elem("mark", body)) } else { block(width: 100%, above: 1.4em, below: 1.4em, layout(ruimte => context {
    let links = here().position().x // afstand van papierrand tot dit blok
    let rechts = page.width - links - ruimte.width
    let tekst = text(font: _fonts.get().tekst, weight: "medium", fill: zowatZwart, body)
    let max-b = if type(max-width) == length { max-width.to-absolute() } else { ruimte.width * (max-width / 100%) }
    let tb = calc.min(measure(tekst).width, max-b)
    let th = measure(block(width: tb, tekst)).height
    let h = th + 2 * inset
    let s = h / _wortel3 // horizontale verschuiving van de 60°-zijde
    let vorm = if side == right {
      let x0 = ruimte.width - tb - 2 * inset - s // onderhoek van de schuine zijde
      ((x0, h), (x0 + s, 0pt), (ruimte.width + rechts, 0pt), (ruimte.width + rechts, h))
    } else {
      let x1 = tb + 2 * inset // onderhoek van de schuine zijde
      ((-links, 0pt), (x1 + s, 0pt), (x1, h), (-links, h))
    }
    let tekst-x = if side == right { ruimte.width - tb - inset } else { inset }
    block(height: h, width: 100%, {
      place(top + left, pdf.artifact(polygon(fill: levendigGeel, ..vorm)))
      place(top + left, dx: tekst-x, dy: inset, block(width: tb, tekst))
    })
  })) }
}

// ---------------------------------------------------------------------------
// Varianten
// ---------------------------------------------------------------------------
#let _datum-tekst(date) = {
  let d = if date == none or date == auto { datetime.today() } else { date }
  d.display("[day]-[month]-[year]")
}

#let _auteurs(authors) = if type(authors) == array {
  authors.sorted().join(", ")
} else { authors }

// Document met titelpagina (optioneel als cover met diagonaal vlak),
// auteurs, datum en inhoudsopgave.
// - date: none = vandaag, of een vaste datetime(...)
// - cover: true geeft een titelpagina met diagonaal vlak (cover-fill)
// - subtitle: staat op de cover in het gele balkje (zonder cover onder de titel)
// - cover-balkje: tekst voor het balkje als er geen subtitle is (anders geen balkje)
// - cover-balkje-dy: bovenkant van het balkje, als deel van de paginahoogte
// - cover-balkje-marge: minimale horizontale afstand van de schuine kant van
//   het balkje tot de snijlijn van het donkere vlak (standaard 3 cm)
// - cover-balkje-onderrand: minimale afstand van de onderkant van het balkje
//   tot de papierrand (standaard 1,65 cm); een hoger balkje schuift omhoog
//   (standaard 92%; toegestaan 50%-95%). De onderkant blijft altijd minstens
//   cover-balkje-onderrand boven de papierrand; zo nodig schuift het balkje iets omhoog.
// - cover-logo-width: breedte van het woordmerk op de cover, als deel van de
//   paginabreedte (standaard 35%; andere pagina's houden het kleine logo)
// - cover-title-dy: bovenkant van het titelblok, als deel van de paginahoogte
// - cover-title-gap: minimale horizontale afstand van het titelblok tot de
//   60°-zijde van de logodriehoek en tot de diagonaal, in titelgroottes (em)
// Overige named args gaan door naar firda-template.
#let firda-document(
  title: "Firda template-document",
  subtitle: none,
  authors: (),
  date: none,
  title-page-content: [],
  cover: false,
  cover-fill: leisteenGroen,
  cover-snijlijn: 110%,
  cover-balkje: none,
  cover-balkje-dy: 92%,
  cover-balkje-marge: 3cm,
  cover-balkje-onderrand: 1.65cm,
  cover-logo-width: 35%,
  cover-title-dy: 25%,
  cover-title-gap: 1.25,
  outline: true,
  ..opties,
  doc,
) = {
  show: firda-template.with(
    title: title,
    authors: authors,
    date: if date == none { auto } else { date },
    ..opties,
  )

  // Op de cover staat de subtitel in het gele balkje (niet onder de titel);
  // zonder subtitel valt het balkje terug op cover-balkje, of vervalt.
  let balkje-tekst = if subtitle != none and subtitle != [] and subtitle != "" { subtitle } else { cover-balkje }
  let titelblok = [
    #std.title()
    #if subtitle != none and not cover { firda-subtitel(subtitle) }
    #context if not _html() { v(if cover { 0.25em } else { 1em }) }
    #if authors != () [Geschreven door: #_auteurs(authors) \ ]
    Voor het laatst gecompileerd op #_datum-tekst(date).

    #title-page-content
  ]

  if cover {
    // HTML: geen coverpagina; titel, subtitel en gegevens gewoon bovenaan.
    context if _html() { [
      #std.title()
      #if balkje-tekst != none and balkje-tekst != [] and balkje-tekst != "" { firda-subtitel(balkje-tekst) }
      #if authors != () [Geschreven door: #_auteurs(authors) \ ]
      Voor het laatst gecompileerd op #_datum-tekst(date).

      #title-page-content
    ] } else {
    assert(
      cover-balkje-dy >= 50% and cover-balkje-dy <= 95%,
      message: "firda-document: cover-balkje-dy moet tussen 50% en 95% liggen",
    )
    page(
      background: {
        firda-diagonaal-vlak(snijlijnen: (cover-snijlijn,), vullingen: (none, cover-fill))
        // groot logo tegen de bovenrand; woordmerk is ca. 75% van de breedte van het logobestand
        context place(top + left, _logo-met-driehoek(width: page.width * (cover-logo-width / 100%) / 0.75))
      },
      header: none,
      numbering: none,
      foreground: none,
      context {
        // posities relatief aan de pagina; de inhoud begint op de bovenmarge
        // Titelblok vrij van de logodriehoek en de diagonaal, berekend uit de
        // geometrie. Driehoek: (0,0), (0,7055·L, 0), (0, 1,222·L), met L de
        // breedte van het logobestand; de schuine zijde ligt op
        // x = 0,7055·L − y/√3 en wijkt naar links naarmate y groter wordt, dus
        // de bovenkant van het titelblok is het krapste punt.
        let L = page.width * (cover-logo-width / 100%) / 0.75
        let y0 = page.height * (cover-title-dy / 100%)
        let gap = cover-title-gap * opties.named().at("title-size", default: titel-grootte)
        let x-driehoek = 0.7055 * L - y0 / _wortel3
        let x-links = calc.max(margin, x-driehoek + gap)
        let breedte = page.width - margin - x-links
        // De diagonaal (x = c − y/√3) wijkt ook naar links: krapste punt is
        // de onderkant van het titelblok.
        let c = page.width * (cover-snijlijn / 100%)
        let h = measure(block(width: breedte, titelblok)).height
        breedte = calc.min(breedte, c - (y0 + h) / _wortel3 - gap - x-links)
        place(top + left, dx: x-links - margin, dy: y0 - margin, block(width: breedte, titelblok))
        if balkje-tekst != none and balkje-tekst != [] and balkje-tekst != "" {
          // Het balkje blijft helemaal in het donkere vlak. De snijlijn ligt op
          // x = c − y/√3; het smalste punt is de bovenkant van het balkje. De
          // schuine kant van het balkje loopt evenwijdig aan de snijlijn, op
          // minstens cover-balkje-marge (horizontaal) afstand. De tekstbreedte
          // volgt daaruit (en hoogstens 80% van de tekstbreedte). Een hoger
          // balkje (meer regels) schuift omhoog, waar het vlak smaller is;
          // daarom een paar keer meten tot de positie stabiel is.
          let inset = 0.6em.to-absolute()
          let tekstbreedte = page.width - 2 * margin
          let y-gewenst = page.height * (cover-balkje-dy / 100%)
          let max-tb(top-y) = calc.min(
            tekstbreedte * 0.8,
            page.width - margin - 2 * inset - (c - top-y / _wortel3 + cover-balkje-marge),
          )
          let top-y = y-gewenst
          let tb = max-tb(top-y)
          let h = 0pt
          for _ in range(6) {
            tb = max-tb(top-y)
            assert(tb > 2cm, message: "firda-document: te weinig ruimte voor het balkje in het donkere vlak; verhoog cover-balkje-dy of cover-snijlijn")
            h = measure(block(width: tekstbreedte, firda-balkje(balkje-tekst, side: right, max-width: tb))).height
            // onderkant minstens cover-balkje-onderrand boven de papierrand
            let nieuw = calc.min(y-gewenst, page.height - cover-balkje-onderrand - h)
            if nieuw == top-y { break }
            top-y = nieuw
          }
          place(top + left, dy: top-y - margin, firda-balkje(balkje-tekst, side: right, max-width: max-tb(top-y)))
        }
      },
    )
    }
  } else {
    titelblok
  }

  if outline { std.outline() }
  doc
}

// Callout (kader met label), gelijk aan <aside data-type> in template.firda-css.
// soort: "info", "tip", "waarschuwing", "opdracht" of "docent"; label: eigen
// tekst in plaats van het standaardlabel. HTML: <aside data-type="...">.
#let _callout-stijl = (
  info: (leisteenGroen, none, "Info"),
  tip: (morgendauwBlauw, color.lighten(morgendauwBlauw, 75%), "Tip"),
  waarschuwing: (levendigGeel, color.lighten(levendigGeel, 80%), "Let op"),
  opdracht: (jadeGrijsgroen, none, "Opdracht"),
  docent: (levendigGeel, color.lighten(levendigGeel, 60%), "Docent – alleen voor docenten"),
)
#let firda-callout(soort: "info", label: none, body) = {
  assert(soort in _callout-stijl, message: "firda-callout: soort moet info, tip, waarschuwing, opdracht of docent zijn")
  let (rand, vulling, standaard) = _callout-stijl.at(soort)
  context if _html() {
    let attrs = ("data-type": soort)
    if label != none { attrs.insert("data-label", label) }
    _html-elem("aside", attrs: attrs, body)
  } else {
    block(width: 100%, inset: (left: 0.9em, rest: 0.7em), fill: vulling, stroke: (left: 3pt + rand), above: 1.2em, below: 1.2em, {
      text(weight: "semibold", fill: leisteenGroen, if label == none { standaard } else { label })
      parbreak()
      body
    })
  }
}

// Opdrachtbriefing voor studenten: zakelijk, compact, met een tabel met
// opdrachtgegevens bovenaan.
// - gegevens: dictionary, bv. (Leerlevel: "3", Inleverdatum: "...")
#let firda-briefing(
  title: "Opdrachtbriefing",
  subtitle: "Opdrachtbriefing",
  gegevens: (:),
  authors: (),
  date: none,
  ..opties,
  doc,
) = {
  show: firda-template.with(
    title: title,
    authors: authors,
    date: if date == none { auto } else { date },
    pagebreak-h1: false,
    ..opties,
  )
  std.title()
  firda-subtitel(subtitle)
  context if not _html() { v(0.5em) }
  if gegevens.len() > 0 {
    table(
      columns: (auto, 1fr),
      table.header[Opdrachtgegevens][],
      ..gegevens.pairs().map(((k, v)) => (k, v)).flatten(),
    )
  }
  doc
}

// Docentblad: zelfde basis, duidelijk gemarkeerd als alleen voor docenten
// (verticale band op elke pagina + label onder de titel). Het paginanummer
// staat onderaan in de band, zonder de driehoek die bij andere varianten
// rechtsonder zit.
#let firda-docentblad(
  title: "Docentblad",
  authors: (),
  date: none,
  label: "Docentblad – alleen voor docenten",
  ..opties,
  doc,
) = {
  show: firda-template.with(
    title: title,
    authors: authors,
    date: if date == none { auto } else { date },
    pagebreak-h1: false,
    paginanummer-driehoek: false,
    ..opties,
  )
  show: it => context if _html() { it } else {
  let band = 1.1cm
  set page(
    footer: none,
    background: context place(
      right + top,
      pdf.artifact(block(width: band, height: page.height, fill: leisteenGroen, align(center + horizon, rotate(
        -90deg,
        reflow: true,
        text(fill: white, weight: "semibold", size: 9pt, tracking: 0.08em, upper(label)),
      )))),
    ),
    foreground: context {
      let nr = text(
        fill: white,
        weight: "semibold",
        size: 11pt,
        top-edge: "cap-height",
        bottom-edge: "baseline",
        counter(page).display("1"),
      )
      let w = measure(nr).width
      pdf.artifact(place(bottom + right, dx: -(band - w) / 2, dy: -0.5cm, nr))
    },
  )
  it
  }
  std.title()
  context if _html() { _html-elem("aside", attrs: ("data-type": "docent", "data-label": label), []) } else {
    block(fill: color.lighten(levendigGeel, 60%), inset: 0.6em, width: 100%, text(weight: "semibold", label))
  }
  doc
}

// ---------------------------------------------------------------------------
// Deprecated aliassen (0.1.x); gebruik de kebab-case namen
// ---------------------------------------------------------------------------
#let firda_template = firda-template
#let firda_document(title: "Firda template-document", authors: (), title_page_content: [], ..opties, doc) = firda-document(
  title: title,
  authors: authors,
  title-page-content: title_page_content,
  ..opties,
  doc,
)
