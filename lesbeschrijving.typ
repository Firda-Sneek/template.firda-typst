// Lesbeschrijvingsformulier (PDG, NHL Stenden) in de Firda-huisstijl,
// in te vullen met YAML. Auteur: Sven Imholz
//
// Gebruik:
//   #import "@local/firda-template:0.3.0": firda-lesbeschrijving
//   #firda-lesbeschrijving(yaml("/lessen/mijn-les.yaml"))
//
// Blad 1 "Lesbeschrijvingsformulier": lesgegevens, kopregel met hulptekst
// (Betekenissen | Beginsituatie | Doel en activiteit(en)) en de velden
// Betekenis, Beginsituatie, Doel, Persoonlijk leerdoel, Gebruikte bronnen.
// Blad 2 "Ontwerp": tabel Tijd | Ontwerp van de activiteit | Didactische
// werkvormen en leerlingactiviteiten | Organisatie en middelen, met de fasen
// Inleiding, Kern en Afsluiting.
//
// - Verplicht (zodra er iets is ingevuld): titel en datum.
// - Een leeg veld wordt een leeg vak met lijnen; een helemaal leeg YAML-
//   bestand (of alleen lege velden) geeft dus een printbaar leeg formulier.
// - Zie sjablonen/lesbeschrijving.yaml voor alle velden.

#import "template.typ": firda-document, leisteenGroen, jadeGrijsgroen, zowatZwart, levendigGeel

#let _velden-les = (
  "titel", "datum", "naam", "klas", "vak", "lesnummer", "duur", "lokaal", "mentor",
  "doelgroep", "toon-hulptekst", "subtitel", "ontwerp-liggend",
  "betekenis", "beginsituatie", "doel", "persoonlijk-leerdoel", "bronnen", "ontwerp",
)
#let _fasen = (("inleiding", "Inleiding"), ("kern", "Kern"), ("afsluiting", "Afsluiting"))
#let _kolommen-stap = ("tijd", "activiteit", "werkvorm", "organisatie")
#let _velden-stap = _kolommen-stap + ("differentiatie",)
#let _niveaus = (("basis", "Basis"), ("ondersteuning", "Ondersteuning"), ("uitdaging", "Uitdaging"))

#let _leeg(w) = (
  w == none or w == "" or w == () or w == (:) or (type(w) == str and w.trim() == "")
)

// Alle waarden leeg (ook in ontwerp)? Dan een blanco formulier.
#let _alles-leeg(w) = if type(w) == dictionary {
  w.values().all(_alles-leeg)
} else if type(w) == array {
  w.all(_alles-leeg)
} else { _leeg(w) }

#let _tekst(w) = if type(w) == str { w.trim() } else { str(w) }

// Tijd in minuten: "10", "10 min", "10 minuten", of "09:00–09:10"
#let _minuten(t) = {
  if _leeg(t) { return none }
  if type(t) == int { return t }
  let s = _tekst(t)
  let m = s.match(regex("^(\d+)\s*(min|minuten|m|')?\.?$"))
  if m != none { return int(m.captures.at(0)) }
  m = s.match(regex("^(\d{1,2})[:.](\d{2})\s*[-–—]\s*(\d{1,2})[:.](\d{2})$"))
  if m != none {
    let c = m.captures.map(int)
    let d = (c.at(2) * 60 + c.at(3)) - (c.at(0) * 60 + c.at(1))
    if d >= 0 { return d }
  }
  none
}

#let _minuten-tekst(m) = if m >= 60 {
  let u = calc.quo(m, 60)
  let r = calc.rem(m, 60)
  str(m) + " min (" + str(u) + ":" + (if r < 10 { "0" } else { "" }) + str(r) + " u)"
} else { str(m) + " min" }

// ISO-datum (2026-10-27) wordt 27-10-2026; anders de tekst zoals ingevuld
#let _datum(w) = {
  if _leeg(w) { return none }
  let s = _tekst(w)
  let m = s.match(regex("^(\d{4})-(\d{1,2})-(\d{1,2})$"))
  if m != none {
    let c = m.captures.map(int)
    datetime(year: c.at(0), month: c.at(1), day: c.at(2)).display("[day]-[month]-[year]")
  } else { s }
}

// Tekst uit YAML: alinea's (lege regel ertussen) of een lijst (YAML-array)
#let _inhoud(w) = {
  if type(w) == array {
    list(..w.map(x => _tekst(x)))
  } else {
    let delen = _tekst(w).split(regex("\n\s*\n"))
    delen.map(p => par(p.split("\n").map(r => r.trim()).join(" "))).join()
  }
}

// Schrijflijnen voor een leeg vak (decoratie)
#let _lijnen(n, afstand: 0.68cm) = pdf.artifact(stack(
  ..range(n).map(_ => {
    v(afstand)
    line(length: 100%, stroke: 0.5pt + jadeGrijsgroen)
  }),
))

#let _label(t) = text(weight: "semibold", fill: leisteenGroen, t)
#let _hint(t) = text(size: 0.8em, style: "italic", t)

// Eén veld als omkaderd vak, zoals op het formulier: label linksboven.
#let _veld(label, waarde, lijnen: 3) = block(
  width: 100%,
  breakable: not _leeg(waarde),
  stroke: 0.75pt + jadeGrijsgroen,
  inset: (x: 0.7em, top: 0.6em, bottom: 0.7em),
  below: 0.6em,
  {
    block(below: 0.5em, sticky: true, _label(label))
    if _leeg(waarde) { _lijnen(lijnen) } else { _inhoud(waarde) }
  },
)

#let firda-lesbeschrijving(
  data,
  toon-hulptekst: auto,
  doelgroep: auto,
  ontwerp-liggend: false,
  lijnen: 3,
  ..opties,
) = {
  let data = if data == none { (:) } else { data }
  assert(
    type(data) == dictionary,
    message: "firda-lesbeschrijving: verwacht een dictionary (YAML met velden zoals titel:, datum:), kreeg " + str(type(data)),
  )
  for k in data.keys() {
    if k not in _velden-les {
      panic("firda-lesbeschrijving: onbekend veld '" + k + "'. Toegestaan: " + _velden-les.join(", "))
    }
  }
  let blanco = _alles-leeg(data)
  if not blanco {
    for k in ("titel", "datum") {
      if _leeg(data.at(k, default: none)) {
        panic("firda-lesbeschrijving: verplicht veld '" + k + "' ontbreekt of is leeg")
      }
    }
  }
  let w(k) = { let v = data.at(k, default: none); if _leeg(v) { none } else { v } }

  let doelgroep = if doelgroep != auto { doelgroep } else if w("doelgroep") != none { _tekst(w("doelgroep")) } else { "studenten" }
  let toon-hulptekst = if toon-hulptekst != auto { toon-hulptekst } else if w("toon-hulptekst") != none { w("toon-hulptekst") } else { true }
  assert(type(toon-hulptekst) == bool, message: "firda-lesbeschrijving: toon-hulptekst moet true of false zijn")
  let ontwerp-liggend = if w("ontwerp-liggend") != none { w("ontwerp-liggend") } else { ontwerp-liggend }
  assert(type(ontwerp-liggend) == bool, message: "firda-lesbeschrijving: ontwerp-liggend moet true of false zijn")

  let titel = if blanco { "Lesbeschrijving" } else { _tekst(w("titel")) }
  let naam = if w("naam") != none { _tekst(w("naam")) } else if blanco { none } else { "Sven Imholz" }
  let datum = _datum(w("datum"))
  let subtitel = if w("subtitel") != none { _tekst(w("subtitel")) } else if blanco { "Lesbeschrijvingsformulier · PDG" } else {
    ("Lesbeschrijving", w("klas"), datum).filter(x => x != none).map(x => _tekst(x)).join(" · ")
  }

  // Ontwerp: per fase een lijst met stappen
  let ontwerp = if w("ontwerp") == none { (:) } else { w("ontwerp") }
  assert(type(ontwerp) == dictionary, message: "firda-lesbeschrijving: ontwerp moet de fasen inleiding:, kern: en afsluiting: bevatten")
  for k in ontwerp.keys() {
    if k not in _fasen.map(f => f.at(0)) {
      panic("firda-lesbeschrijving: onbekende fase 'ontwerp." + k + "'. Toegestaan: inleiding, kern, afsluiting")
    }
  }
  let stappen(fase) = {
    let s = ontwerp.at(fase, default: none)
    if _leeg(s) { return () }
    assert(type(s) == array, message: "firda-lesbeschrijving: ontwerp." + fase + " moet een lijst met stappen zijn (- tijd: ..., activiteit: ...)")
    for (i, stap) in s.enumerate() {
      assert(type(stap) == dictionary, message: "firda-lesbeschrijving: ontwerp." + fase + " stap " + str(i + 1) + " moet velden hebben (tijd, activiteit, werkvorm, organisatie)")
      for k in stap.keys() {
        if k not in _velden-stap {
          panic("firda-lesbeschrijving: onbekend veld '" + k + "' in ontwerp." + fase + " stap " + str(i + 1) + ". Toegestaan: " + _velden-stap.join(", "))
        }
      }
      let d = stap.at("differentiatie", default: none)
      if type(d) == dictionary {
        for k in d.keys() {
          if k not in _niveaus.map(n => n.at(0)) {
            panic("firda-lesbeschrijving: onbekend niveau '" + k + "' in ontwerp." + fase + " stap " + str(i + 1) + " differentiatie. Toegestaan: basis, ondersteuning, uitdaging")
          }
        }
      } else if d != none and type(d) not in (str, array) {
        panic("firda-lesbeschrijving: differentiatie in ontwerp." + fase + " stap " + str(i + 1) + " moet tekst, een lijst of (basis/ondersteuning/uitdaging) zijn")
      }
    }
    s.filter(stap => not _alles-leeg(stap))
  }

  show: firda-document.with(
    title: titel,
    subtitle: subtitel,
    authors: if naam == none { () } else { (naam,) },
    cover: true,
    outline: false,
    heading-numbering: none,
    title-page-content: [Lesbeschrijvingsformulier (PDG)],
    ..opties,
  )

  // Eigen tabelstijl voor het formulier: dunne lijnen, geen zebra, geen
  // automatisch vet (labels en koppen zijn expliciet semibold).
  show table: set table(stroke: 0.75pt + jadeGrijsgroen, inset: 0.6em)
  set table(fill: none)
  show table.cell: set par(justify: false)
  show strong: it => it.body
  let kop(t) = text(weight: "semibold", t)
  let licht = color.lighten(jadeGrijsgroen, 60%)

  // ---- Blad 1 ----
  heading(level: 1)[Lesbeschrijvingsformulier]

  let gegevens = (
    ("Naam", naam), ("Datum", datum),
    ("Klas/groep", w("klas")), ("Vak/module", w("vak")),
    ("Lesnummer", w("lesnummer")), ("Duur", w("duur")),
    ("Lokaal", w("lokaal")), ("Mentor/werkplekbegeleider", w("mentor")),
  )
  table(
    columns: (auto, 1fr, auto, 1fr),
    inset: (x: 0.55em, y: 0.7em),
    align: left + horizon,
    fill: (x, y) => if calc.even(x) { licht },
    ..gegevens.map(((l, v)) => (text(size: 0.9em, kop(l)), if v == none { [] } else { _tekst(v) })).flatten(),
  )
  v(0.4em)

  let hint(t) = _hint(t.replace("kinderen", doelgroep))
  table(
    columns: (1fr, 1fr, 1fr),
    fill: (x, y) => if y == 0 { jadeGrijsgroen },
    table.header(kop[Betekenissen], kop[Beginsituatie], kop[Doel en activiteit(en)]),
    ..if toon-hulptekst {(
      hint("De aan te bieden activiteiten hebben naar mijn idee de volgende betekenis voor kinderen."),
      hint("Beschrijf zo nauwkeurig mogelijk wat de kinderen al weten en kunnen. Leg hierbij de relatie met het doel van de activiteit. Raadpleeg je mentor."),
      hint("Geef concreet aan wat de kinderen aan het eind van de activiteit beheersen. Formuleer het doel SMART."),
    )},
  )
  v(0.2em)

  let velden = (
    ("Betekenis:", "betekenis"),
    ("Beginsituatie:", "beginsituatie"),
    ("Doel:", "doel"),
    ("Persoonlijk leerdoel:", "persoonlijk-leerdoel"),
    ("Gebruikte bronnen: (boeken, naslagwerken, methoden)", "bronnen"),
  )
  if velden.all(((l, k)) => w(k) == none) {
    // Blanco blad 1: de vijf vakken vullen samen de rest van de pagina, zoals
    // op het papieren formulier, met zoveel schrijflijnen als er passen.
    for (l, k) in velden {
      block(
        width: 100%,
        height: 1fr,
        breakable: false,
        below: 0.5em,
        stroke: 0.75pt + jadeGrijsgroen,
        inset: (x: 0.7em, top: 0.6em, bottom: 0.4em),
        layout(sz => {
          let kopje = block(below: 0pt, _label(l))
          let n = calc.max(1, calc.floor((sz.height - measure(kopje).height) / 0.68cm - 0.3))
          kopje
          _lijnen(n)
        }),
      )
    }
  } else {
    for (l, k) in velden { _veld(l, w(k), lijnen: lijnen) }
  }

  // ---- Blad 2: Ontwerp ----
  let blad2 = {
    heading(level: 1)[Ontwerp]
    let cel(v) = if _leeg(v) { [] } else { _inhoud(v) }
    // Differentiatie: afgebakend blokje onder de activiteit (geen extra kolom).
    // Tekst/lijst: label "Differentiatie"; dict: per niveau "Ondersteuning: ...".
    let differentiatie(d) = {
      if _alles-leeg(d) { return none }
      let label(t) = text(weight: "semibold", fill: leisteenGroen, t)
      let regels = if type(d) == dictionary {
        _niveaus.filter(((k, _)) => not _alles-leeg(d.at(k, default: none))).map(((k, naam)) => {
          let w = d.at(k)
          if type(w) == array { [#label(naam + ":") #list(..w.map(_tekst))] } else { [#label(naam + ":") #_tekst(w)] }
        })
      } else {
        (if type(d) == array { [#label[Differentiatie:] #list(..d.map(_tekst))] } else { [#label[Differentiatie:] #_tekst(d)] },)
      }
      block(
        above: 0.7em,
        width: 100%,
        inset: (left: 0.5em, y: 0.1em),
        stroke: (left: 2pt + levendigGeel),
        {
          set text(size: 0.92em)
          set list(spacing: 0.35em)
          regels.map(r => block(above: 0.45em, below: 0.45em, r)).join()
        },
      )
    }
    let hoogte = (inleiding: 4cm, kern: 8.5cm, afsluiting: 4cm)
    let rijen = ()
    let totaal = 0
    for (sleutel, fase) in _fasen {
      let s = stappen(sleutel)
      let mins = s.map(st => _minuten(st.at("tijd", default: none)))
      let fase-totaal = if s.len() > 0 and mins.all(m => m != none) { mins.sum() } else { none }
      if fase-totaal == none { totaal = none } else if totaal != none { totaal += fase-totaal }
      rijen.push(table.cell(fill: licht, if fase-totaal != none { kop(_minuten-tekst(fase-totaal)) }))
      rijen.push(table.cell(colspan: 3, fill: licht, kop(fase + ":")))
      if s.len() == 0 {
        rijen += (box(height: hoogte.at(sleutel)), [], [], [])
      } else {
        for st in s {
          // afbreken alleen in de smalle kolommen (code in de activiteit niet)
          rijen += _kolommen-stap.map(k => text(hyphenate: k in ("werkvorm", "organisatie"), {
            cel(st.at(k, default: none))
            if k == "activiteit" { differentiatie(st.at("differentiatie", default: none)) }
          }))
        }
      }
    }
    if totaal != none {
      rijen += (kop(_minuten-tekst(totaal)), table.cell(colspan: 3, kop[Totaal les]))
    }
    set text(size: 0.92em, hyphenate: false)
    // een stap breekt niet over twee pagina's (de kop herhaalt wel)
    set table.cell(breakable: false)
    table(
      columns: (2.4cm, 2.1fr, 1.4fr, 1.2fr),
      fill: (x, y) => if y == 0 { jadeGrijsgroen },
      table.header(
        kop[Tijd],
        kop[Ontwerp van de activiteit],
        kop[Didactische werkvormen en leerling#sym.hyph.soft;activiteiten],
        kop[Organisatie en middelen],
      ),
      ..rijen,
    )
  }
  if ontwerp-liggend {
    set page(flipped: true)
    blad2
  } else { blad2 }
}
