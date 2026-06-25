# How to publish SARDAUKAR (GitHub + Zenodo) — step by step

You do the clicks; everything you need is in this package.

## Part 1 — GitHub (optional but recommended)

GitHub gives you version control and the cleanest path to a Zenodo DOI. If you'd rather
skip it, jump to Part 2 (you can upload the zip straight to Zenodo).

1. Create a free account at github.com if you don't have one.
2. Click **New repository**. Name it `SARDAUKAR` (or `sardaukar`). Make it **Public**.
   Do NOT initialise with a README (we already have one).
3. On your computer, unzip this package. You'll have a folder `SARDAUKAR/` with
   `tool/`, `data/`, `docs/`, `README.md`, `LICENSE`, `LICENSE-data.txt`, `CITATION.cff`.
4. Upload: on the empty repo page, click **uploading an existing file**, then drag the
   *contents* of the `SARDAUKAR/` folder in (not the folder itself). Commit.
   - (If you know git: `git init`, `git add .`, `git commit -m "SARDAUKAR v3.5"`,
     `git branch -M main`, `git remote add origin <url>`, `git push -u origin main`.)
5. Create a **Release**: repo page → **Releases** → **Create a new release** →
   tag `v3.5`, title "SARDAUKAR v3.5", publish.

## Part 2 — Zenodo (gets you the DOI)

### Option A — via GitHub (automatic, recommended)
1. Log in to zenodo.org with your GitHub account.
2. Go to **Settings → GitHub**. Find your `SARDAUKAR` repo in the list and flip the switch ON.
3. Back on GitHub, create the release (Part 1, step 5) — or if already created, make a new
   one (e.g. v3.5.1). Zenodo automatically archives it and mints a DOI.
4. Return to Zenodo → your upload → **Edit** the metadata:
   - Authors: Kury, Adriano B. (Museu Nacional / UFRJ)
   - Description: paste the text from `zenodo_description.txt` (in this package)
   - License: MIT
   - Keywords: Opiliones, harvestmen, species-area relationship, macroecology, WCO-Lite
   - Publish.
5. Zenodo shows two DOIs: a **version DOI** (cite this in the paper for v3.5) and a
   **concept DOI** (always points to the latest version — good as the living reference).

### Option B — direct upload (no GitHub)
1. Log in to zenodo.org → **New upload**.
2. Drag the **zip** of this package in.
3. Fill metadata as in Option A step 4. Choose **Software** as the upload type.
4. Publish → get the DOI.

## Part 3 — after you have the DOI

- Put the version DOI into `CITATION.cff` (uncomment the `doi:` line) and into the paper.
- Update the reference in your manuscript:
  Kury, A. B. (2026). SARDAUKAR... (Version 3.5) [Software]. Zenodo. https://doi.org/10.5281/zenodo.XXXXXXX

## Reminders
- The tool was tested (headless render) before packaging — it draws all 77 countries and the
  regression table. The log–log subtitle was corrected (temperature noted as linear).
- Data values (temp, precip, elevation for the newer countries) were partly estimated and
  should ideally get a final review pass before the DOI is permanent — a Zenodo version is
  forever. If you spot a value to fix, fix it, then release v3.5.1.
