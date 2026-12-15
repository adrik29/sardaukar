# Como publicar o release 4.0 (GitHub + Zenodo automático)

A integração GitHub ↔ Zenodo está ativa em `adrik29/sardaukar`. Criar um *release* no GitHub faz o
Zenodo arquivar o repositório e cunhar um DOI de versão novo.

## Passo 0 — Arrumar a estrutura do repositório (uma vez só)

No upload da v3.9 as pastas ficaram aninhadas (`tool/tool/`, `tool/data/`, `tool/docs/`) e há cópias
soltas de versões antigas na raiz de `tool/`. A estrutura final deve ser:

```
README.md  CHANGELOG.md  CITATION.cff  LICENSE  LICENSE-data.txt  zenodo_description.txt
tool/      SARDAUKAR_v4.0.html  SARDAUKAR_data.csv
data/      SARDAUKAR_data.csv  paper_model_fitted_values.csv  residual_table.csv
           research_effort_rubric_185.csv  research_effort_rubric.xlsx
           changes_vs_v3.9.csv  country_centroids.csv
docs/      model_comparison.csv  full_model_coefficients.csv  moran_robustness.csv
           sensitivity_rescoring.md
analysis/  README.md  Harvestmen_country_richness_analysis.R
           Supplementary Material S1.csv  Supplementary Material S2.csv
           harvestmen_country_richness_output/  (data, figures, models, tables)
```

Versões antigas (v3.5–v3.9) não precisam ficar no repositório: elas continuam arquivadas no Zenodo,
cada uma no seu DOI. Se preferir guardá-las, ponha numa pasta `archive/`.

## Passo 1 — Substituir os arquivos

Pelo site do GitHub: apague o conteúdo antigo e arraste o conteúdo da pasta `sardaukar_v4.0/`
(não a pasta em si, o conteúdo dela) para a raiz do repositório. O site aceita arrastar pastas
inteiras; nenhum arquivo passa de 25 MB. Commit com a mensagem:

> v4.0: research-effort rubric, Faucherium 2026-11-04 data, R count-model analysis of the paper

## Passo 2 — Criar o release

Releases → Draft a new release
- Tag: `v4.0`
- Title: `SARDAUKAR v4.0`
- Description: cole o texto de `zenodo_description.txt`
- Publish release

## Passo 3 — Zenodo

Em alguns minutos o Zenodo cunha o DOI de versão. Confira autor, ORCID e keywords.

## Passo 4 — Atualizar o DOI

Com o DOI novo (10.5281/zenodo.XXXXXXXX):
- substitua `XXXXXXXX` no README.md (novo commit);
- atualize no manuscrito: referência do SARDAUKAR (v3.9 → v4.0), seção Reproducibility e legendas
  das tabelas.

O concept DOI 10.5281/zenodo.20838413 sempre aponta para a versão mais recente; no paper cite o DOI de versão.

## Se a análise em R mudar depois

Se o Glauco e você decidirem mudar o modelo principal (por exemplo, tirar o campo espacial) ou se o
script for rodado de novo com outra coisa, o painel "Formal analysis of the paper" precisa ser
regerado a partir das tabelas novas. Isso vira um release v4.1; a v4.0 continua no seu DOI.
