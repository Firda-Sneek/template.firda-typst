// Voorbeeld: lesbeschrijving uit YAML. Auteur: Sven Imholz
// typst compile --root . --input bestand=voorbeelden/lesbeschrijving.yaml voorbeelden/lesbeschrijving.typ
// Zonder --input: de voorbeeldles. Met --input bestand=sjablonen/lesbeschrijving.yaml: leeg formulier.
#import "/lib.typ": firda-lesbeschrijving
#let bestand = sys.inputs.at("bestand", default: "voorbeelden/lesbeschrijving.yaml")
#firda-lesbeschrijving(yaml("/" + bestand.trim("/", at: start)))
