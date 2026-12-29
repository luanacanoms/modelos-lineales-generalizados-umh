# 📈 Modelos Lineales Generalizados — Estudos de Caso Aplicados (UMH)

![R](https://img.shields.io/badge/R-276DC3?style=for-the-badge&logo=r&logoColor=white)
![Quarto](https://img.shields.io/badge/Quarto-75AADB?style=for-the-badge&logo=quarto&logoColor=white)
![Statistical Modeling](https://img.shields.io/badge/Modelagem-GLM%20%7C%20GLMM%20%7C%20Log--Linear%20%7C%20Survival-2E7D32?style=for-the-badge)

Repositório de relatórios técnicos em Quarto, scripts em R e apresentações executivas desenvolvidos na disciplina de **Modelos Lineales Generalizados** durante o 3º ano da graduação em **Ciência de Dados** na **Universidad Miguel Hernández de Elche (UMH)** (2026).

---

## 🦴 Caso 1: OsteoRed — Modelagem Estatística do Risco de Fratura e Sobrevivência

Estudo analítico e preditivo desenvolvido individualmente para apoiar a tomada de decisão clínica na **OsteoRed**, rede de acompanhamento de pacientes com osteoporose. O projeto investiga **quais perfis clínicos apresentam maior risco de fratura** e **em que momento ao longo do acompanhamento o evento ocorre**, quantificando o impacto da fragilidade óssea e o efeito protetor do tratamento preventivo sob heterogeneidade entre clínicas.

### 🎯 Problema Clínico e Perguntas de Negócio

1. **Ocorrência do Evento (*"Ocorre a fratura?"*):** Modelagem da probabilidade de fratura e validação metodológica demonstrando por que modelos lineares clássicos (OLS) falham em desfechos binários frente aos Modelos Lineares Generalizados (GLM).
2. **Dinâmica Temporal e Heterogeneidade (*"Quando ocorre e como varia por clínica?"*):** Modelagem longitudinal ao longo de 6 anos com censura administrativa, incorporando efeitos aleatórios por clínica (modelos mistos) e estratificação de severidade e endotipos clínicos.

### 📊 Bases de Dados (Caso 1)

| Conjunto de Dados | Escopo e Estrutura | Papel na Análise |
| :--- | :--- | :--- |
| **Estudo GLOW** (`glow500` — pacote `aplore3`) | Dados reais de **500 mulheres** acompanhadas por 1 ano em **6 centros médicos** (25% de incidência de fratura). | *Benchmark* real para análise exploratória multivariada, diagnóstico de multicolinearidade (`bmi` vs. `weight`; `fracscore` vs. `age`) e calibração GLM vs. OLS. |
| **Coorte OsteoRed** (`cohorte.rds`) | Coorte longitudinal de **877 pacientes** distribuídas em **24 clínicas** ao longo de **6 revisões anuais**. | Base principal para modelagem de fragilidade óssea (`x1`), tratamento preventivo (`x2`), efeitos mistos por centro e desfechos politômicos. |
| **Base Pessoa-Período** (`pp.rds`) | Expansão longitudinal de `cohorte.rds` (uma linha por paciente e ano em risco até a fratura ou censura). | Estrutura necessária para estimar o risco discreto de sobrevivência ao longo do tempo. |

### 🔬 Pipeline Metodológico (Caso 1)

* **1. Diagnóstico Exploratório e Validação de Calibração (OLS vs. GLM):** Avaliação de correlações multivariadas (`GGally`), ajuste de regressão logística (`binomial(link = "logit")`) e comparação via **resíduos médios por tramos (*binned residuals*)**, evidenciando a eliminação de vieses sistemáticos presentes no OLS (0/22 faixas fora da banda de erro no GLM contra 5/22 no OLS).
* **2. Modelos Mistos (GLMM — Efeitos Aleatórios):** Inclusão de intercepto aleatório por clínica ($u_j \sim \mathcal{N}(0, \sigma_u^2)$) para capturar variações basais de risco entre os 24 centros.
* **3. Extensões Politômicas:** Estimativa do estágio densitométrico (`sever_ord`: Leve < Moderado < Grave) via **modelo ordinal de *odds* proporcionais** e caracterização de endotipos clínicos (`clase_nom`: A, B e C) via **modelo multinomial nominal**.
* **4. Análise de Sobrevivência em Tempo Discreto:** Modelagem do risco condicional anual sobre a base pessoa-período utilizando a função de enlace **log-log complementar (`cloglog`)**, lidando com a censura à direita ao término dos 6 anos.

---

## 🚗 Caso 2: Carteira Automóvel — Rede Territorial e Dinâmica Bonus-Malus

Estudo atuarial e financeiro sobre uma carteira de **2.924 apólices** distribuídas em **30 agências** e **6 regiões** (`cartera.csv` — Equipe 18). Este repositório reúne as duas frentes analíticas sob minha responsabilidade e coautoria:

### 🤝 Tarefa 3 — Direção de Rede Territorial (Coautoria)
* **Objetivo:** Avaliar se as disparidades observadas nas taxas brutas de sinistralidade entre agências (0,08 a 0,23 sinistros/ano) decorrem da gestão territorial, do perfil dos clientes ou da variabilidade individual, além de projetar a sinistralidade esperada para uma nova agência.
* **Metodologia e Resultados:**
  * Comparação entre modelos mistos de Poisson com efeitos aleatórios ao nível da observação (**OLRE** via `glmmTMB`) e modelos Binomial Negativa (`nbinom2`) com agrupamento aninhado (`región/agencia`).
  * Testes de razão de verossimilhança com correção de fronteira ($LR = 0$, $p = 0,75$) e análise de **BLUPs** demonstraram que a variância territorial é nula: toda a oscilação decorre da heterogeneidade intrínseca entre segurados ($\sigma_{\text{cli}} = 0,87$).
  * Previsão de sinistralidade para abertura de nova agência estimada em **0,15 sinistros por cliente/ano** (IC 95%: 0,14–0,16), estratificada por 5 perfis-tipo de segurados.

### 👤 Tarefa 4 — Direção Financeira & Sistema Bonus-Malus (Autoria Individual)
* **Objetivo:** Analisar o fluxo de transição anual entre os 5 níveis de tarifa Bonus-Malus, verificar se a carteira apresenta melhora líquida e projetar a distribuição de clientes e margens orçamentárias para o próximo exercício sob um cenário de **+10% de crescimento** (novos entrantes no nível 3).
* **Metodologia e Resultados:**
  * Contrastes de simetria ($G^2 = 430,68$, $p < 10^{-88}$) e homogeneidade marginal confirmaram uma deriva positiva da carteira (nível médio cai de 2,229 para 2,039).
  * Ajuste de modelo log-lineal de Poisson sobre a tabela de contingência $5 \times 5$ com tratamento de **zeros estruturais** (movimentos proibidos pela regra atuarial) e inércia própria no nível 1 (`Freq ~ prev + act + diagonal + queda1 + sube1`, $G^2 = 2,59$ com 4 gl, $p = 0,63$).
  * Simulação Monte Carlo (**5.000 réplicas** combinando incerteza paramétrica e variação multinomial) para estimar a matriz de transição $P(j \mid i)$ e os **Intervalos de Predição de 95%** para o orçamento de 3.216 apólices no próximo ano.

---

## 🗂️ Estrutura do Repositório

```text
├── analisis_c1_luana_cano.qmd       # Caso 1: Código-fonte Quarto (OsteoRed)
├── analisis_c1_luana_cano.html      # Caso 1: Relatório analítico compilado
├── Plantilla_informe_tecnico.pdf    # Caso 1: Relatório técnico formal
├── OsteoRed - Presentacion.pptx     # Caso 1: Apresentação executiva médica
├── codigo_anexo.R                   # Caso 1: Scripts auxiliares em R
├── cohorte.rds                      # Caso 1: Dados longitudinais agregados
├── pp.rds                           # Caso 1: Dados expandidos pessoa-período
├── caso2_t3_red_territorial.qmd     # Caso 2 (Tarefa 3 — Coautoria): Modelos mistos GLMM / OLRE
└── caso2_t4_bonus_malus.qmd         # Caso 2 (Tarefa 4 — Individual): Modelos log-lineares e simulação
