================================================================
COMO PUBLICAR O RELEASE 3.9 (GitHub + Zenodo automatico)
================================================================

Voce tem a integracao GitHub<->Zenodo ativa no repositorio adrik29/sardaukar.
Quando voce cria um RELEASE no GitHub, o Zenodo automaticamente arquiva o
estado do repositorio e cunha um DOI de versao novo. Passos:

----------------------------------------------------------------
PASSO 1 -- Atualizar os arquivos no repositorio local
----------------------------------------------------------------
   Copie para a pasta do repositorio (substituindo os antigos):
     - SARDAUKAR_v3_9_working.html
     - SARDAUKAR_data.csv
     - README.md
     - CHANGELOG.md

   (Opcional, mas recomendado: renomear o HTML para algo estavel como
    SARDAUKAR.html ou sardaukar_v3.9.html, sem o "working", ja que agora
    e versao publica. Se renomear, ajuste o nome citado no README.)

----------------------------------------------------------------
PASSO 2 -- Commit e push
----------------------------------------------------------------
   git add -A
   git commit -m "v3.9: research-effort variable, free-exploration modules, 142-country re-grounded dataset"
   git push

----------------------------------------------------------------
PASSO 3 -- Criar o release no GitHub
----------------------------------------------------------------
   No GitHub: Releases -> Draft a new release
     Tag:    v3.9
     Title:  SARDAUKAR v3.9
     Description: cole o texto da secao "DESCRICAO DO RELEASE" abaixo.
   Publish release.

----------------------------------------------------------------
PASSO 4 -- Zenodo (automatico)
----------------------------------------------------------------
   O Zenodo detecta o release e cunha um DOI de versao novo em alguns minutos.
   Va ao Zenodo, confira o deposito, complete/ajuste os metadados se quiser
   (autores, ORCID, keywords) e confirme.

----------------------------------------------------------------
PASSO 5 -- Atualizar o DOI no manuscrito e no README
----------------------------------------------------------------
   Pegue o DOI de versao novo (10.5281/zenodo.XXXXXXXX) e:
     - substitua o placeholder XXXXXXXX no README.md (e commit de novo)
     - atualize a citacao do SARDAUKAR no manuscrito (estava v3.7)
     - atualize a legenda da Table 1 (que tinha dois DOIs inconsistentes)
   Lembre: o CONCEPT DOI 10.5281/zenodo.20838413 sempre aponta pra ultima
   versao; o DOI de versao e o que cita esta versao especifica.


================================================================
DESCRICAO DO RELEASE (colar no GitHub release e/ou Zenodo)
================================================================

SARDAUKAR v3.9 — Species–Area Richness Dashboard: Analysing Undersampling
in Kury's Arachnid Records.

This release introduces the research-effort dimension and a set of
free-exploration modules, and re-grounds the dataset to 142 countries with
documented provenance for every variable.

New in this version:
- Research-effort variable (ordinal 1–5 expert-elicitation estimate of
  collecting and taxonomic effort per country), with an a priori 5-category
  rubric. It is treated as a human, conceptually separate predictor and is
  never merged into the environmental model; the associated analysis is
  exploratory and heuristic (see README for the rubric and caveats).
- Free scatter (any variable vs any variable), live model builder, and a
  full correlation matrix.
- PCA enhancements: climate × insularity and research-effort colour modes,
  and an option to include research effort as a sixth PCA variable.
- "Effort in prediction" toggle on the main chart, switching the predictive
  model (and residuals) between environment-only and environment + effort.
- Per-country residual shown on hover; harmonised colour palettes; corrected
  legend counts and ISO-code handling for the four most diverse countries.

Key results: the environmental model reaches R² ≈ 0.44; adding research
effort raises it to R² ≈ 0.75, and effort alone explains about 34% of the
environmental residual. In the PCA, effort loads on an axis largely
orthogonal to the environmental variables, indicating an independent
dimension. These support the manuscript's argument that recorded
country-level richness reflects study effort as much as environment.

Data sources: species and endemism from WCO-Lite; area from the World Bank;
ruggedness from Nunn & Puga (2012); temperature and precipitation from the
World Bank CCKP (CRU TS 4.09, 1991–2020); forest cover from FAO FRA 2025;
insularity and research effort assigned by the authors.
