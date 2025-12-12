
# Product Requirements Document (PRD) - Mensure o Tempo

| Metadado | Detalhe |
| :--- | :--- |
| **Nome do Projeto** | MENSURE_O_TEMPO (Nome Provisório) |
| **Versão** | 1.0.0 (MVP/Core) |
| **Plataforma** | Flutter (Android & iOS) |
| **Status** | Especificação Aprovada |
| **Data do Documento** | 11/12/2025 |

---

## 1. Introdução e Objetivo
O **Mensure o Tempo** é uma aplicação de visualização temporal que utiliza a metáfora de "fluidos" para representar a passagem da vida. O objetivo é oferecer ao usuário uma perspectiva visual, tangível e em tempo real do tempo vivido e do tempo restante, variando de uma visão microscópica (segundos) até uma visão macroscópica (vida inteira).

### 1.1 Escopo da Versão 1.0.0
Esta versão foca exclusivamente no **Core Loop**: Entrada de dados iniciais e a visualização do Grid Líquido com zoom semântico. Funcionalidades sociais, autenticação em nuvem ou gamificação estão fora do escopo.

---

## 2. Requisitos Funcionais (FR)

### FR-01: Onboarding e Calibragem
O aplicativo deve solicitar dados iniciais apenas na primeira execução.
* **Entradas Obrigatórias:**
    1.  **Nome:** Para personalização simples.
    2.  **Data de Nascimento:** Base de cálculo para todos os grids.
    3.  **Sexo:** Masculino ou Feminino (para cálculo preciso da expectativa de vida).
    4.  **Naturalidade:** Nesta versão, restrito a uma opção ou seleção simples que habilite a constante de expectativa de vida.
        * *Regra de Negócio:* Se Naturalidade = "Brasil":
            * Sexo Masculino: usar constante `73 anos`.
            * Sexo Feminino: usar constante `80 anos`.
* **Persistência:** Os dados devem ser salvos localmente (SharedPreferences/Hive). O onboarding não deve reaparecer.

### FR-02: Navegação por Zoom (Semântica Temporal)
A interface principal deve ser um "Canvas Infinito" controlado por gestos de pinça (pinch-to-zoom). O nível de zoom altera a unidade de tempo representada por cada célula (quadradinho).

| Nível de Zoom | Unidade da Célula | Contexto Visual | Comportamento do Grid |
| :--- | :--- | :--- | :--- |
| **Nível 0 (Max Zoom)** | **Segundos** | O Minuto Atual | ~60 células. Preenchimento extremamente rápido. |
| **Nível 1** | **Minutos** | A Hora Atual | ~60 células. Preenchimento visível a olho nu. |
| **Nível 2 (Default)** | **Horas** | O Dia Atual | 24 células. Estado inicial do app. |
| **Nível 3** | **Dias** | O Mês Atual | 28 a 31 células. |
| **Nível 4** | **Meses** | O Ano Atual | 12 células. |
| **Nível 5 (Min Zoom)** | **Anos** | A Vida Inteira | ~73-80 células (baseado na expectativa por sexo). |

### FR-03: Física do Líquido (Visualização)
As células não devem ser barras de progresso padrão. Elas devem simular recipientes contendo líquido.
* **Direção do Preenchimento:** Da **Esquerda para a Direita** (LTR).
* **Animação de Preenchimento:** Transição suave (800-1000ms) ao mudar o percentual de preenchimento.
* **Borda do Líquido:** Deve apresentar uma animação de "Onda" (Wave Effect) contínua, simulando a superfície de um fluido instável.
* **Estados da Célula:**
    1.  **Passado:** 100% preenchido (Cor Sólida).
    2.  **Futuro:** 0% preenchido (Apenas Outline/Borda).
    3.  **Presente:** Preenchimento parcial com animação de onda ativa.

---

## 3. Requisitos Não Funcionais (NFR)

### NFR-01: Performance de Renderização
* O aplicativo deve manter **60 FPS** estáveis, mesmo com múltiplas células animando ondas simultaneamente.
* Uso obrigatório de `CustomPainter` para desenhar o grid e as ondas. O uso de Widgets compostos (Rows/Columns de Containers) é proibido para a renderização do grid devido ao custo de performance.

### NFR-02: Responsividade
* O tamanho dos quadrados deve ser calculado dinamicamente com base na largura (`MediaQuery`) do dispositivo.
* A interface deve funcionar em Orientação Retrato (Portrait).

### NFR-03: Internacionalização (i18n)
* O aplicativo deve ser desenvolvido com suporte total a múltiplos idiomas desde a versão inicial.
* **Idioma Padrão:** Português Brasileiro (PT-BR).
* **Idiomas Suportados na v1.0.0:** PT-BR e EN (Inglês).
* **Formato de Data Padrão:** DD/MM/AAAA (padrão brasileiro).
* Todas as strings da interface devem estar externalizadas em arquivos de tradução.
* O sistema deve permitir futura expansão para outros idiomas sem modificação de código.
* *Nota:* Futuramente, o usuário poderá escolher o formato de data preferido nas configurações.

---

## 4. Especificações Técnicas e Arquitetura

### 4.1 Constantes do Sistema
```dart
const String APP_NAME = "MENSURE_O_TEMPO";
const int LIFE_EXPECTANCY_BR_MALE = 73; // Expectativa de vida masculina (Brasil)
const int LIFE_EXPECTANCY_BR_FEMALE = 80; // Expectativa de vida feminina (Brasil)
const int LIFE_EXPECTANCY_BR_AVERAGE = 76; // Média geral (Brasil)
```

### 4.2 Stack Tecnológico

  * **Linguagem:** Dart (Flutter).
  * **Gerenciamento de Estado:** `Riverpod` (Para gerenciar o nível de zoom e o stream de tempo).
  * **Armazenamento Local:** `shared_preferences` (Dados simples).
  * **Internacionalização:** `intl` + Flutter Localizations (Suporte a PT-BR e EN).

### 4.3 Detalhamento do Algoritmo de Onda (Wave Shader)

Para atingir o efeito visual desejado no `CustomPainter`:

1.  Utilizar função Senoidal: `y = Amplitude * sin(Frequencia * x + Fase)`.
2.  A **Fase** deve ser incrementada a cada frame pelo `AnimationController`.
3.  O preenchimento (Eixo X) deve ser invertido: `width * (1.0 - porcentagem_concluida)` para garantir o fluxo Direita -\> Esquerda.

-----

## 5\. User Interface (UI) Guidelines

  * **Tema:** Dark Mode preferencial (Fundo Preto ou Azul Meia-Noite).
  * **Paleta de Cores:**
      * *Líquido:* Ciano Neon, Azul Elétrico ou Dourado (Cores vibrantes sobre fundo escuro).
      * *Grid Vazio:* Cinza Escuro (Outline suave).
  * **Interação:**
      * Ao alterar o nível de zoom, deve haver um feedback tátil (vibração suave) e uma transição suave (animateTo) das posições das células.

-----

## 6\. Roadmap de Desenvolvimento (v1.0.0)

  - [ ] **Fase 1: Setup & Onboarding**

      - Criar projeto Flutter.
      - Implementar tela de formulário (Nome, Data de Nascimento, Sexo, Naturalidade).
      - Salvar dados localmente.

  - [ ] **Fase 2: O Motor Gráfico (CustomPainter)**

      - Criar widget isolado capaz de desenhar 1 quadrado com líquido ondulando da direita para esquerda.
      - Otimizar o desenho da onda.

  - [ ] **Fase 3: O Grid & Zoom**

      - Implementar `InteractiveViewer` ou detector de gestos customizado.
      - Lógica matemática para alternar entre Segundos/Horas/Anos.

  - [ ] **Fase 4: Integração**

      - Conectar a Data de Nascimento real ao Grid.
      - Polimento visual e testes de performance.

<!-- end list -->

```
```