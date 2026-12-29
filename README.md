# 🦴 OsteoRed — Modelagem Estatística do Risco de Fratura e Análise de Sobrevivência

![R](https://img.shields.io/badge/R-276DC3?style=for-the-badge&logo=r&logoColor=white)
![Quarto](https://img.shields.io/badge/Quarto-75AADB?style=for-the-badge&logo=quarto&logoColor=white)
![Statistical Modeling](https://img.shields.io/badge/Modelagem-GLM%20%7C%20GLMM%20%7C%20Survival-2E7D32?style=for-the-badge)

Estudo analítico e preditivo desenvolvido para apoiar a tomada de decisão clínica na **OsteoRed**, rede de acompanhamento de pacientes com osteoporose. O projeto investiga **quais perfis clínicos apresentam maior risco de fratura** e **em que momento ao longo do acompanhamento o evento ocorre**, quantificando o impacto da fragilidade óssea e o efeito protetor do tratamento preventivo sob heterogeneidade entre clínicas.

---

## 🎯 Problema Clínico e Perguntas de Negócio

Na gestão preventiva da osteoporose, estimar apenas se uma paciente sofrerá uma fratura não basta: equipes médicas precisam saber **quando o risco se acentua**, **como o tratamento modifica essa trajetória** e **se existem diferenças estruturais entre unidades de atendimento**. O projeto responde a essas questões em duas frentes:

1. **Ocorrência do Evento (*"Ocorre a fratura?"*):** Modelagem da probabilidade de fratura e validação metodológica demonstrando por que modelos lineares clássicos (OLS) falham em desfechos binários frente aos Modelos Lineares Generalizados (GLM).
2. **Dinâmica Temporal e Heterogeneidade (*"Quando ocorre e como varia por clínica?"*):** Modelagem longitudinal ao longo de 6 anos com censura administrativa, incorporando efeitos aleatórios por clínica (modelos mistos) e estratificação de severidade e endotipos clínicos.

---

## 📊 Bases de Dados

| Conjunto de Dados | Escopo e Estrutura | Papel na Análise |
| :--- | :--- | :--- |
| **Estudo GLOW** (`glow500` — pacote `aplore3`) | Dados reais de **500 mulheres** acompanhadas por 1 ano em **6 centros médicos** (25% de incidência de fratura). | *Benchmark* real para análise exploratória multivariada, diagnóstico de multicolinearidade (`bmi` vs. `weight`; `fracscore` vs. `age`) e calibração GLM vs. OLS. |
| **Coorte OsteoRed** (`cohorte.rds`) | Coorte longitudinal de **877 pacientes** distribuídas em **24 clínicas** ao longo de **6 revisões anuais**. | Base principal para modelagem de fragilidade óssea (`x1`), tratamento preventivo (`x2`), efeitos mistos por centro e desfechos politômicos. |
| **Base Pessoa-Período** (`pp.rds`) | Expansão longitudinal de `cohorte.rds` (uma linha por paciente e ano em risco até a fratura ou censura). | Estrutura necessária para estimar o risco discreto de sobrevivência ao longo do tempo. |

---

## 🔬 Pipeline Metodológico

* **1. Diagnóstico Exploratório e Validação de Calibração (OLS vs. GLM):**
  * Avaliação de correlações e distribuições condicionais via matrizes multivariadas (`GGally`).
  * Ajuste de regressão logística (`family = binomial(link = "logit")`) e comparação de calibração por **resíduos médios por tramos (*binned residuals*)**, evidenciando a eliminação de vieses sistemáticos presentes no ajuste linear (0/22 faixas fora da banda de erro no GLM contra 5/22 no OLS).
* **2. Modelos Mistos (GLMM — Efeitos Aleatórios):**
  * Inclusão de intercepto aleatório por clínica ($u_j \sim \mathcal{N}(0, \sigma_u^2)$) para capturar variações basais de risco e critérios clínicos entre os 24 centros.
* **3. Extensões Politômicas (Estratificação Clínica):**
  * **Modelo Ordinal (*Odds* Proporcionais):** Estimativa do estágio densitométrico (`sever_ord`: Leve < Moderado < Grave) com efeito aleatório por clínica.
  * **Modelo Multinomial Nominal:** Caracterização de endotipos de fragilidad sem ordenação (`clase_nom`: A, B e C) como traços intrínsecos das pacientes.
* **4. Análise de Sobrevivência em Tempo Discreto:**
  * Modelagem do risco condicional anual sobre a base expandida pessoa-período utilizando a função de enlace **log-log complementar (`cloglog`)**, lidando adequadamente com a censura à direita ao término dos 6 anos.

---

## 🗂️ Estrutura do Repositório

```text
├── analisis_c1_luana_cano.qmd       # Código-fonte principal em Quarto (modelagem, diagnósticos e visualizações)
├── analisis_c1_luana_cano.html      # Relatório analítico interativo compilado
├── Plantilla_informe_tecnico.pdf    # Relatório técnico formal com fundamentação matemática e resultados
├── OsteoRed - Presentacion.pptx     # Apresentação executiva voltada à tomada de decisão médica
├── codigo_anexo.R                   # Scripts auxiliares e funções complementares em R
├── cohorte.rds                      # Dados longitudinais agregados por paciente
└── pp.rds                           # Dados expandidos no formato pessoa-período
```

---

## 🛠️ Stack Técnica

* **Linguagem e Relatórios:** R, Quarto (`.qmd`), RMarkdown.
* **Principais Pacotes:** `tidyverse`, `broom`, `GGally`, `lme4`, `ordinal`, `nnet`, `aplore3`.

---

## 🚀 Como Reproduzir

1. Clone este repositório ou baixe todos os arquivos para um mesmo diretório local.
2. Abra o arquivo `analisis_c1_luana_cano.qmd` no **RStudio**.
3. Certifique-se de que os arquivos `cohorte.rds`, `pp.rds` e `codigo_anexo.R` estejam na raiz do diretório de trabalho.
4. Instale os pacotes necessários caso não estejam disponíveis e clique em **Render** para gerar novamente o relatório HTML.
