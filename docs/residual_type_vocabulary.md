# Controlled vocabulary — residual types (SARdrik paper)

Each country's residual is described by combining a **knowledge axis** term and a
**biology axis** term, with a parenthetical reason where useful:

    [knowledge term] + [biology term] (reason)

This keeps the `residual type` column consistent and countable across all 77 countries.
The prose `interpretation` column carries the country-specific detail (collectors, references, history).

---

## KNOWLEDGE AXIS — how completely is the fauna known?
- **Undersampling** — real fauna exceeds what is recorded; species await discovery (richness will rise with effort).
- **Well-documented** — fauna thoroughly inventoried; observed ≈ real (e.g. long taxonomic tradition).
- **Intermediate** — partially known; some gaps remain.

## BIOLOGY AXIS — why is the real fauna large or small?
- **Low habitat suitability** (reason: cold / arid / both) — genuinely poor fauna; inhospitable environment.
- **High habitat suitability** — environment favourable; supports rich fauna.
- **Insular endemism / radiation** — oceanic island; richness inflated by in-situ speciation, high endemism.
- **Shared continental fauna** — land-bridge or continental; low endemism, fauna shared with neighbours.
- **Genuine evolutionary richness** — continental hotspot; richness exceeds environmental expectation by deep history/radiation (e.g. Brazil/Gonyleptidae).

---

## Worked examples (the model cases)
- **Mongolia (MNG)** — Undersampling + low habitat suitability (cold, arid)
- **New Zealand (NZL)** — Well-documented + insular endemism / radiation
- **Brazil (BRA)** — Well-documented + genuine evolutionary richness
- **United Kingdom (GBR)** — Well-documented + shared continental fauna (typical, on the curve)
- **Vietnam (VNM)** — Undersampling + high habitat suitability (rich environment, poorly collected)
- **Kazakhstan (KAZ)** — Undersampling + low habitat suitability (cold, arid)

---

## Notes
- Order signals emphasis: put the dominant mechanism first.
- A residual can have two biology mechanisms (e.g. cold AND arid) — list both in the reason.
- Knowledge vs biology are independent: a country can be well-documented AND poor (UK),
  or undersampled AND rich (Vietnam). Always state one of each axis.
- This is an INTERPRETIVE classification (output of residual analysis), distinct from the
  factual `climate` and `insularity` columns (inputs to the model).


---

## UPDATES (from worked cases KAZ, NZL)

### New biology-axis term
- **Area inflation / range-restricted fauna** — large country whose richness is concentrated
  in a fraction of its territory (e.g. humid mountains), while the vast remainder (steppe,
  desert, lowland) contributes little. Political area overstates the "effective" area, depressing
  the ratio. Cases: Russia (Caucasus), Kazakhstan (Tien Shan/Altai vs arid steppe),
  Andean countries (cordillera vs Amazon/lowland).

### Subtypes of "insular endemism / radiation" (note in the reason parenthesis)
- **(Gondwanan relict)** — ancient lineages isolated since Gondwana break-up, negligible dispersal
  (New Zealand, New Caledonia; esp. Cyphophthalmi/Pettalidae).
- **(young volcanic)** — radiation/colonisation on a geologically young oceanic island
  (São Tomé, Mauritius, Réunion, Hawaii).
- **(continental-shelf island)** — land-bridge island; fauna largely shared, lower singularity.

### Revised worked examples
- **Kazakhstan (KAZ)** — Undersampling + low habitat suitability (cold, arid) + area inflation
- **New Zealand (NZL)** — Well-documented + insular endemism / radiation (Gondwanan relict)

### Reminder
- High-leverage outliers (esp. New Zealand 8.6x) flagged for sensitivity analysis:
  test whether conclusions hold with/without them.


### New biology-axis term (from ITA)
- **Latitudinal elongation / climatic amplitude** — country strongly elongated on the N–S axis
  spans several climatic zones, each contributing distinct faunal elements; national mean climate
  cannot capture this internal gradient, so richness exceeds environmental prediction.
  (Inverse of the "Chile problem": there the mean misled downward; here it understates richness.)
  Likely cases: Italy, Chile, Argentina, Norway, Vietnam, Japan, Mexico, USA.
  Distinct from generic heterogeneity: the organising axis is latitudinal (the "Diamond effect").

### Worked example
- **Italy (ITA)** — Well-documented + high suitability (latitudinal climatic amplitude; montane/insular endemism)
  Deep tradition: Canestrini, Pavesi, di Caporiacco, Marcellino, Chemini, Martens.
  Endemism 32% (montane Alps/Apennines + Sardinia), against widespread shared European fauna.
