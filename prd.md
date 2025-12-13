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
---

## 7. Status de Implementação (v1.0.0)

### 7.1 Funcionalidades Implementadas ✅

#### FR-01: Onboarding e Calibragem ✅ COMPLETO
- ✅ Coleta de nome, data de nascimento, sexo e naturalidade
- ✅ Validação de formulário robusta
- ✅ Persistência local (SharedPreferences)
- ✅ Cálculo de expectativa de vida baseado em sexo
- ✅ Onboarding não reaparece após primeira execução

#### FR-02: Navegação por Zoom ✅ COMPLETO
- ✅ 6 níveis de zoom implementados (Segundos → Anos)
- ✅ Controles de zoom com feedback tátil (HapticFeedback)
- ✅ Timer adaptativo (frequência ajustada por nível)
- ✅ Gestos de pinça (pinch-to-zoom) implementado com debounce de 300ms
- ✅ Botões +/- mantidos como alternativa acessível

#### FR-03: Física do Líquido ✅ COMPLETO
- ✅ CustomPainter com renderização otimizada
- ✅ Animação de onda senoidal contínua
- ✅ Preenchimento da esquerda para direita
- ✅ 3 estados (Passado, Presente, Futuro)
- ✅ Transição suave de cores

#### NFR-01, NFR-02, NFR-03 ✅ COMPLETO
- ✅ CustomPainter implementado
- ✅ Cálculo dinâmico de tamanho de células
- ✅ Internacionalização PT-BR e EN completa

### 7.2 Melhoria de UI: Header de Usuário Modernizado ✅ IMPLEMENTADO

Para uma experiência mais surpreendente e moderna, o header de informações do usuário na tela principal foi redesenhado.

**O que mudou:**

*   **Componente Principal:** O header agora é um `Card` com elevação, destacando-o visualmente do fundo.
*   **Layout Aprimorado:** As informações estão organizadas em um `ListTile`, com o nome do usuário, a data/hora atual e um avatar personalizável.
*   **Cards de Estatísticas Redesenhados:** Os cards de "Idade" e "% de Vida Vivida" foram simplificados para focar nos dados.
*   **Animação Sutil (Removida):** O valor de "% de Vida Vivida" possuía uma animação de `Fade` (esmaecimento). Baseado no feedback do usuário de que o efeito de "piscar" era indesejado, a animação foi removida para uma exibição mais estável e direta.

**Resultado:** A nova interface é mais organizada, visualmente atraente e passa uma sensação mais premium e dinâmica, alinhada com a proposta de visualização de dados em tempo real do aplicativo.

---

## 8. Melhorias de UI Planejadas (Próximas Fases)

### 8.1 Prioridade Alta - Alinhamento com PRD

#### 1. Implementar Gestos de Pinch-to-Zoom ✅ IMPLEMENTADO
**Status:** ✅ Implementado (12/12/2025)

**O que foi feito:**
- ✅ Implementado `GestureDetector` com `onScaleStart`, `onScaleUpdate` e `onScaleEnd`
- ✅ Detecção de gestos de pinça com threshold de 0.15
- ✅ Debounce de 300ms para evitar múltiplos zooms rápidos
- ✅ Feedback tátil (`HapticFeedback.mediumImpact()`) ao completar gesto
- ✅ Botões +/- mantidos como alternativa acessível
- ✅ Widget convertido de `ConsumerWidget` para `ConsumerStatefulWidget`

**Arquivos modificados:**
- `lib/features/grid/presentation/widgets/liquid_grid_widget.dart:1-124`

**Como funciona:**
- **Zoom out (afastar):** Gesto de pinça para fora (scale > lastScale + 0.15) aumenta o zoom level
- **Zoom in (aproximar):** Gesto de pinça para dentro (scale < lastScale - 0.15) diminui o zoom level
- **Limites:** Respeita os níveis 0 (Segundos) a 5 (Anos)

---

#### 2. Internacionalizar Controles de Zoom ✅ IMPLEMENTADO
**Status:** ✅ Implementado (12/12/2025)

**O que foi feito:**
- ✅ Removidas strings hardcoded em português do `zoom_controls_widget.dart`
- ✅ Implementado uso de `AppLocalizations.of(context)` para obter strings traduzidas
- ✅ Utilizadas strings já existentes no sistema de i18n:
  - `timeSeconds` → "Segundos" / "Seconds"
  - `timeMinutes` → "Minutos" / "Minutes"
  - `timeHours` → "Horas" / "Hours"
  - `timeDays` → "Dias" / "Days"
  - `timeMonths` → "Meses" / "Months"
  - `timeYears` → "Anos" / "Years"

**Arquivos modificados:**
- `lib/features/grid/presentation/widgets/zoom_controls_widget.dart:1-122`

**Resultado:** Os controles de zoom agora suportam completamente PT-BR e EN, seguindo o idioma configurado no dispositivo

---

#### 3. Animação de Transição de Zoom ✅ IMPLEMENTADO
**Status:** ✅ Implementado (12/12/2025)

**O que foi feito:**
- ✅ Implementado `AnimatedSwitcher` ao redor do `LiquidGridWidget`
- ✅ Animação combinada de fade + scale ao trocar de nível de zoom
- ✅ Duração de 500ms com curvas `easeInOut` e `easeOutCubic`
- ✅ Scale começa em 0.92 e vai até 1.0 para efeito suave
- ✅ Key baseada no `zoomLevel.level` para triggerar animação
- ✅ Label de contexto já exibido pelo `LiquidGridWidget` (contextLabel)

**Arquivos modificados:**
- `lib/features/grid/presentation/pages/grid_page.dart:76-100`

**Efeito visual:**
- Ao mudar de zoom (botões ou pinch), o grid faz fade out + scale down
- Novo grid aparece com fade in + scale up de 0.92 para 1.0
- Transição suave e profissional de 500ms
- Label de contexto ("O Dia Atual", "A Hora Atual", etc.) já é exibido durante a transição

---

### 8.2 Prioridade Média - Polimento e Usabilidade

#### 4. Onboarding mais Envolvente
**Status:** 🟡 Funcional, mas básico

**Melhorias sugeridas:**
- Adicionar ilustrações ou animações de líquido no header
- Implementar wizard multi-step com indicador de progresso
- Adicionar animação de transição entre onboarding e grid (fade + scale)
- Preview do grid ao final do onboarding

**Arquivos afetados:**
- `lib/features/onboarding/presentation/pages/onboarding_page.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`

---

#### 5. Tela de Configurações Funcional ✅ IMPLEMENTADO
**Status:** ✅ Implementado (12/12/2025)

**O que foi implementado:**

**Arquitetura:**
- ✅ Model (SettingsModel) com persistência JSON
- ✅ Repository (SettingsRepository) usando SharedPreferences
- ✅ Provider (SettingsNotifier) com Riverpod
- ✅ Página de configurações completa e internacionalizada

**Funcionalidades:**
- ✅ Formato de Data (DD/MM/YYYY ou MM/DD/YYYY)
- ✅ Velocidade das Animações (Lenta, Normal, Rápida)
- ✅ Feedback Tátil (Liga/Desliga com switch)
- ✅ Seleção de Idioma (Português/Inglês)
- ✅ Personalização de Cores (link para ColorSettingsPage)
- ✅ Informações do App (Versão com package_info_plus)
- ✅ Licenças de código aberto
- ✅ Restaurar Configurações Padrão (com confirmação)

**Interface:**
- ✅ Organizada por seções (Geral, Aparência, Sobre)
- ✅ Diálogos de seleção com RadioListTile
- ✅ Switch para opções booleanas
- ✅ Ícones Material Design profissionais
- ✅ Totalmente internacionalizada (PT-BR e EN)

**Arquivos criados:**
- `lib/features/settings/data/settings_model.dart`
- `lib/features/settings/data/settings_repository.dart`
- `lib/features/settings/data/settings_provider.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`

**Arquivos modificados:**
- `lib/features/grid/presentation/pages/grid_page.dart` (conectado botão)
- `lib/core/l10n/app_localizations.dart` (adicionadas 23 strings)
- `lib/core/l10n/app_localizations_pt.dart` (traduções PT-BR)
- `lib/core/l10n/app_localizations_en.dart` (traduções EN)
- `pubspec.yaml` (adicionado package_info_plus)

---

#### 6. Melhorias no Header
**Status:** ✅ Modernizado, mas pode evoluir

**Sugestões adicionais:**
- Avatar personalizável (permitir foto do usuário)
- Animação de contagem para o percentual de vida (número incrementando)
- Tornar cards de estatísticas clicáveis (mostrar detalhes expandidos)
- Adicionar indicador visual de "batimento" na célula presente

---

### 8.3 Prioridade Baixa - Refinamentos

#### 7. Feedback Visual nas Células
**Sugestões:**
- Tooltip ao long-press em célula (mostrar data/hora específica)
- Highlight da célula atual com brilho ou borda animada
- Efeito de "respiro" na célula presente (pulsação suave com opacity)

---

#### 8. Microinterações
**Sugestões:**
- Animação de splash screen com líquido
- Ripple effect nos botões (já presente no Material 3)
- Shake animation em erros de validação do formulário
- Celebração sutil ao completar uma unidade de tempo significativa

---

#### 9. Melhorias de Acessibilidade
**Sugestões:**
- Adicionar labels semânticas (`Semantics` widget)
- Suporte completo a TalkBack (Android) / VoiceOver (iOS)
- Modo de alto contraste
- Opção de desativar animações (motion sensitivity)
- Tamanhos de fonte ajustáveis

---

## 9. Roadmap de Melhorias

### Fase 5: Polimento de UX (Pós-v1.0.0) ✅ COMPLETA
- [x] Implementar pinch-to-zoom (✅ 12/12/2025)
- [x] Internacionalizar controles de zoom (✅ 12/12/2025)
- [x] Adicionar animações de transição de zoom (✅ 12/12/2025)
- [x] Criar tela de configurações funcional (✅ 12/12/2025)

### Fase 6: Experiência Avançada (Futuro)
- [ ] Onboarding wizard multi-step
- [ ] Melhorias no header (avatar customizável)
- [ ] Feedback visual avançado nas células
- [ ] Microinterações e animações adicionais

### Fase 7: Acessibilidade e Inclusão (Futuro)
- [ ] Suporte completo a screen readers
- [ ] Modo de alto contraste
- [ ] Opções de motion sensitivity
- [ ] Tamanhos de fonte ajustáveis