# How to publish SARDAUKAR v3.6 — step by step

Good news: the repo and the Zenodo↔GitHub integration already exist (set up for v3.5).
Publishing v3.6 is just "update files → new release". Zenodo mints the new DOI automatically.

## Before you start
- Decide whether to review the environmental data first (some temp/precip/elevation values
  for the newer countries were estimates). A Zenodo version is permanent, so it's the moment
  to finalise the data. If you change SARDAUKAR_data.csv, re-export the residual table from the
  tool and replace data/residual_table.csv before zipping.

## Part 1 — update the files on GitHub

You're replacing v3.5 files with v3.6 ones in the existing repo `adrik29/sardaukar`.

1. Unzip this package (SARDAUKAR_v3.6_release.zip). You'll have the folder with the new
   tool/SARDAUKAR_v3.6.html, updated README.md, CITATION.cff, etc.
2. Go to github.com/adrik29/sardaukar.
3. Upload the new/changed files. The simplest path on the web:
   - Click **Add file → Upload files**.
   - Drag in the *contents* of the unzipped folder (the tool/, data/, docs/ folders and the
     root files). GitHub overwrites files with the same path and adds new ones.
   - NOTE: the new tool is SARDAUKAR_v3.6.html. The old tool/SARDAUKAR_v3.5.html will still be
     there — that's fine (keeping old versions is harmless). If you'd rather remove it, open it
     on GitHub and use the trash/delete icon after uploading.
   - Commit (message e.g. "Update to v3.6: insularity in full model + table export").

   (If you use git locally: copy the files over, `git add -A`, `git commit -m "v3.6..."`,
    `git push`.)

## Part 2 — create the v3.6 release

1. On the repo page (right column) → **Releases** → **Draft a new release**
   (or github.com/adrik29/sardaukar/releases/new).
2. **Choose a tag**: type `v3.6` → "Create new tag: v3.6 on publish".
3. **Release title**: `SARDAUKAR v3.6`.
4. **Description** (suggested):
   > Insularity added to the full model (R² ≈ 0.65); on-screen model now matches the exported
   > table. New one-click export of the per-country residual table (Table 1). Interface text
   > updated. Built on the v3.5 codebase.
5. Leave "Set as the latest release" checked. Click **Publish release**.

## Part 3 — Zenodo (automatic)

- The switch is already ON, so Zenodo detects the v3.6 release automatically, archives it, and
  mints a NEW version DOI for v3.6. The concept DOI (10.5281/zenodo.20838414) now points to v3.6.
- Wait a few minutes, then check zenodo.org → "My dashboard" (or the GitHub settings page badge).
- You'll get a new version DOI (different from v3.5's 10.5281/zenodo.20838413).

## Part 4 — record the new DOI

- Put the v3.6 version DOI into CITATION.cff (uncomment the doi line) and commit.
- Update the manuscript reference to cite v3.6 with its version DOI.
- Optionally edit the Zenodo metadata (author ORCID/affiliation, paste zenodo_description.txt,
  confirm MIT + keywords).

## Note on versioning
v3.5 stays archived with its own DOI (...413) — nothing is lost. v3.6 is a new version on top.
This is exactly the "living resource" model: each release is permanently citable, and the
concept DOI always resolves to the latest.
