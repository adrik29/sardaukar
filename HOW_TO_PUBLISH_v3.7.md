# How to publish SARDAUKAR v3.7 — step by step

The repo and the Zenodo↔GitHub integration already exist. Publishing v3.7 is just
"update files → new release". Zenodo mints the new version DOI automatically.

## DOIs (for reference — confirmed against the Zenodo record)
- **Concept DOI (fixed, "Cite all versions", always resolves to the latest): 10.5281/zenodo.20838413**
- v3.5 version DOI: 10.5281/zenodo.20838414
- v3.6 version DOI: 10.5281/zenodo.20844724
- v3.7 version DOI: will be minted by Zenodo when you publish the release below.

(Note: the v3.6 how-to mislabelled ...413 as the v3.5 version DOI. That was wrong: ...413 is the
concept DOI; the v3.5 version DOI is ...414. Each release gets its own distinct version DOI.)

## Before you start
- v3.7 changes only the tool file (tooltip) and the version-bearing text files. The dataset
  (data/SARDAUKAR_data.csv) and the residual table (data/residual_table.csv) are unchanged from
  v3.6, because neither the data nor the full model changed. You do not need to re-export the
  residual table. If you ever do edit SARDAUKAR_data.csv, re-export the residual table from the
  tool and replace data/residual_table.csv before zipping.

## Part 1 — update the files on GitHub

You're replacing v3.6 files with v3.7 ones in the existing repo `adrik29/sardaukar`.

1. Unzip this package (SARDAUKAR_v3.7_release.zip). You'll have the folder with the new
   tool/SARDAUKAR_v3.7.html, updated README.md, CITATION.cff, zenodo_description.txt, etc.
2. Go to github.com/adrik29/sardaukar.
3. Upload the new/changed files. The simplest path on the web:
   - Click **Add file → Upload files**.
   - Drag in the *contents* of the unzipped folder (the tool/, data/, docs/ folders and the
     root files). GitHub overwrites files with the same path and adds new ones.
   - NOTE: the new tool is SARDAUKAR_v3.7.html. The old tool/SARDAUKAR_v3.6.html will still be
     there — that's fine (keeping old versions is harmless). If you'd rather remove it, open it
     on GitHub and use the trash/delete icon after uploading.
   - Commit (message e.g. "Update to v3.7: disambiguate tooltip (curve vs full-model prediction)").

   (If you use git locally: copy the files over, `git add -A`, `git commit -m "v3.7..."`,
    `git push`.)

## Part 2 — create the v3.7 release

1. On the repo page (right column) → **Releases** → **Draft a new release**
   (or github.com/adrik29/sardaukar/releases/new).
2. **Choose a tag**: type `v3.7` → "Create new tag: v3.7 on publish".
3. **Release title**: `SARDAUKAR v3.7`.
4. **Description** (suggested):
   > Tooltip disambiguated: each country now shows the prediction of the curve currently drawn
   > (which matches the residual seen on the plot) and, separately, the full five-variable model
   > prediction used in Table 1. Data, species–area fits and the full model (insularity, R² ≈ 0.65)
   > are unchanged from v3.6.
5. Leave "Set as the latest release" checked. Click **Publish release**.

## Part 3 — Zenodo (automatic)

- The switch is already ON, so Zenodo detects the v3.7 release automatically, archives it, and
  mints a NEW version DOI for v3.7. The concept DOI (10.5281/zenodo.20838413) now points to v3.7.
- Wait a few minutes, then check zenodo.org → "My dashboard" (or the GitHub settings page badge).
- You'll get a new version DOI, distinct from v3.6's (...724) and from the concept DOI (...413).

## Part 4 — record the new DOI

- Put the v3.7 version DOI into CITATION.cff (uncomment the version-DOI block) and commit.
- Update the manuscript reference to cite v3.7 with its version DOI (or cite the concept DOI
  ...413 if you want the citation to always resolve to the latest).
- Optionally edit the Zenodo metadata (author ORCID/affiliation, paste zenodo_description.txt,
  confirm MIT + keywords).

## Note on versioning
v3.5 (version DOI ...414) and v3.6 (version DOI ...724) stay archived with their own DOIs —
nothing is lost. v3.7 is a new version on top. The concept DOI (...413) always resolves to the
latest, so each release remains permanently and independently citable.
