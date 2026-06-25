# SARdrik — rascunho de escopo e metodologia

*Documento de trabalho. Versão analítica ("2.0") do checklist de Kury, Kury & Oliveira (2024).*

---

## 1. Enquadramento: do catálogo à análise

O paper de 2024 — **Kury, Kury & Oliveira (2024), Zootaxa 5515(1): 1–162**, "Checklists of extant harvestmen (Arachnida: Opiliones) species for all the countries of the world" — estabeleceu o *inventário*: quais espécies de Opiliones ocorrem em cada país do mundo. Foi um trabalho descritivo e de compilação, fechando uma lacuna de referência.

Este novo trabalho dá o passo seguinte, **analítico**: usa esse mesmo inventário como dado para perguntar *por que* a riqueza está distribuída como está. A pergunta deixa de ser "o que ocorre onde" e passa a ser "que fatores explicam a variação na riqueza de Opiliones entre países". É a transição natural de um catálogo para a macroecologia — e tem a vantagem de que o dado-fonte é controlado pelos próprios autores (WCO-Lite), com qualidade taxonômica que bases agregadas (GBIF) não garantem.

**Possível enquadramento de título/escopo:** uma análise da relação espécie–área (SAR) e dos determinantes ambientais da riqueza de Opiliones em escala global, usando o país como unidade operacional.

---

## 2. Pergunta(s) central(is)

1. A riqueza de Opiliones por país segue a relação espécie–área canônica (lei de potência de Arrhenius)? Com que inclinação (*z*)?
2. A inclinação difere entre contextos — clima, insularidade? Em particular, ilhas oceânicas exibem *z* mais íngreme que continentes, como prevê a teoria de biogeografia de ilhas (MacArthur & Wilson)?
3. Quanto da variação na riqueza a área explica sozinha, e quanto ganha-se ao adicionar variáveis ambientais (precipitação, amplitude altitudinal)?
4. Que países desviam mais do esperado (resíduos), e o que esses desvios sugerem — hotspots reais vs. lacunas de amostragem?

---

## 3. Dados

### 3.1 Variável resposta
- **Riqueza (S):** número de espécies válidas de Opiliones por país, extraído do WCO-Lite. Endemismo por país também registrado (número e proporção de espécies endêmicas).
- Entradas não-país (nomina dubia, registros sem localidade) excluídas.

### 3.2 Variável preditora principal
- **Área (A):** área territorial do país (km²).

### 3.3 Covariáveis ambientais
- **Precipitação média anual (mm):** fonte a fixar (World Bank Climate Change Knowledge Portal, ou WorldClim bio12). *Limitação reconhecida:* a média nacional achata países climaticamente heterogêneos (ex. Chile com Atacama + floresta valdiviana). Discutir como limitação; considerar, em versão futura, precipitação do quartil mais úmido como proxy de refúgio.
- **Amplitude altitudinal (m):** elevação máxima − mínima do país (≈ altitude do ponto culminante). Proxy de heterogeneidade de relevo e de "insularidade de habitat" montano.

### 3.4 Fatores categóricos
- **Clima:** Tropical / Temperate / Mediterranean-DryContinental / Cold. *[Critério de classificação a explicitar — atualmente atribuído por inspeção; formalizar.]*
- **Insularidade:** Continental / Land-bridge / Oceanic, pelo critério de plataforma continental (conexão por terra no Último Máximo Glacial, ~120–130 m abaixo do nível atual do mar). Ilhas land-bridge = plataforma rasa, conectadas no UMG (fauna de origem continental); oceânicas = nunca conectadas, separadas por águas profundas (fauna por dispersão, alto endemismo). Referência: Whittaker & Fernández-Palacios; Ali (2018).
- **Isolamento (km):** distância contínua à massa continental mais próxima (0 para continentes). Preparada para análise; complementa a categoria de insularidade.

---

## 4. Métodos analíticos

### 4.1 Relação espécie–área
- Modelo de **potência de Arrhenius**: log S = log c + z · log A (reta em espaço log–log). Forma canônica em escalas amplas.
- Comparação com o modelo **semi-log de Gleason** (S = c + z · log A) para justificar a escolha funcional. Comparação formal por AIC (não por R² direto, dado que as variáveis-resposta diferem em escala).
- Parâmetros reportados por grupo: *z* (inclinação, adimensional, comparável entre estudos), c (intercepto, com unidade declarada), R², n.
- **Cautela com n pequeno:** grupos com n < ~4 têm *z* instável; reportados como ilustrativos, não inferenciais.

### 4.2 Regressão múltipla
- Modelos aninhados, log–log, sobre todos os países:
  - M1: log S ~ log A
  - M2: log S ~ log A + log(amplitude altitudinal)
  - M3: log S ~ log A + log(precipitação)
  - M4: log S ~ log A + log(altitude) + log(precipitação)
- Seleção por AIC e R² ajustado.
- **Resultado preliminar (63 países):** R² sobe de 0.38 (área só) → 0.54 (modelo completo). Precipitação é o preditor mais forte (consistente com a ecologia de umidade dos Opiliones); altitude contribui de forma independente. AIC favorece o modelo completo. *[Números preliminares — sujeitos a revisão dos dados ambientais.]*

### 4.3 Análise de resíduos
- Desvio de cada país da predição do modelo, interpretado como riqueza acima/abaixo do esperado.
- Resíduos positivos altos + alto endemismo → candidatos a hotspots reais.
- Resíduos negativos altos → candidatos a lacunas de amostragem.

---

## 5. Limitações a declarar explicitamente

1. **Esforço amostral não controlado.** Não existe medida global comparável de esforço taxonômico por país. Parte do resíduo reflete heterogeneidade de coleta, não biologia. Agravado por assimetrias históricas (coleta colonial fácil no passado vs. red tape / Nagoia no presente). A taxa de descrição recente é proxy enganoso (confunde "fauna conhecida" com "país inacessível") e **não** é usada.
2. **País como unidade.** Unidade política, não biogeográfica. Arquipélagos (Filipinas, Indonésia) colapsam múltiplas ilhas/SARs num ponto; a Linha de Wallace corta a Indonésia. Países grandes mascaram heterogeneidade interna.
3. **Médias ambientais nacionais** achatam gradientes internos (problema-Chile).
4. **Classificação climática** simplifica um gradiente contínuo em 4 caixas.

---

## 6. A ferramenta SARdrik

Material suplementar / recurso web: ferramenta interativa (HTML standalone, lê CSV editável) que permite reajustar curvas ao vivo, trocar eixo (área/precipitação/altitude), alternar Arrhenius/Gleason, reagrupar por clima/insularidade, e exibir a tabela de regressão múltipla. Hospedável em wcolite.com. Garante reprodutibilidade e permite ao leitor explorar o dataset.

---

## 7. Pendências / decisões em aberto

- [ ] Formalizar o critério de classificação climática.
- [ ] Decidir tratamento de ilhas-em-país (Canárias→Espanha? Hispaniola = 1 ou 2 pontos?).
- [ ] Revisar dados ambientais preenchidos (altitude + precipitação dos 63).
- [ ] Decidir se amplia a amostra (mais países frios/insulares) ou fecha em ~63.
- [ ] Definir fonte única e citável para precipitação e área.
- [ ] Considerar variáveis futuras: precipitação do quartil úmido; latitude central; heterogeneidade de habitat.
- [ ] Autoria e ordem.
