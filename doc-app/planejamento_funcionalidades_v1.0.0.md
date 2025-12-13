---
name: Planejamento Funcionalidades v1.0.0
overview: Planejamento profissional de funcionalidades para a versão 1.0.0 do Mensure o Tempo, focado em experiência do usuário e funcionalidades essenciais, com sugestões de funcionalidades premium para versões futuras.
todos:
  - id: onboarding-wizard
    content: Implementar wizard multi-step no onboarding com animações de transição e preview do grid
    status: pending
  - id: splash-screen
    content: Criar splash screen com animação de líquido e transição suave para tela principal
    status: pending
  - id: cell-feedback
    content: Adicionar tooltip ao long-press, highlight animado na célula atual e efeito de respiro
    status: pending
  - id: header-improvements
    content: Implementar avatar personalizável, animação de contagem no percentual e cards clicáveis com detalhes expandidos
    status: pending
  - id: statistics-page
    content: Criar tela completa de estatísticas com métricas detalhadas, visualização gráfica e compartilhamento
    status: pending
  - id: accessibility-screen-readers
    content: Adicionar suporte completo a screen readers com Semantics widgets e navegação por teclado
    status: pending
  - id: accessibility-high-contrast
    content: Implementar modo de alto contraste com toggle nas configurações
    status: pending
  - id: accessibility-motion
    content: Adicionar opções de motion sensitivity para reduzir/desativar animações
    status: pending
  - id: microinteractions
    content: "Implementar microinterações: shake animation em erros, celebração sutil em marcos, feedback tátil aprimorado"
    status: pending
  - id: performance-optimization
    content: Otimizar performance com RepaintBoundary, lazy loading e cache de cálculos
    status: pending
  - id: error-handling
    content: Implementar tratamento robusto de erros e edge cases (validação de datas, timezone, fallbacks)
    status: pending
---

# Planejamento de Funcionalidades - Mensure o Tempo v1.0.0

## 1. Análise da Situação Atual

### 1.1 Big Idea

O **Mensure o Tempo** é uma aplicação de visualização temporal que utiliza a metáfora de "fluidos" para representar a passagem da vida. A proposta única é oferecer uma perspectiva visual, tangível e em tempo real do tempo vivido e do tempo restante, variando de uma visão microscópica (segundos) até uma visão macroscópica (vida inteira).

### 1.2 Estado Atual da Implementação

**Funcionalidades Core Implementadas:**

- ✅ Onboarding completo com coleta de dados (Nome, Data de Nascimento, Sexo, Naturalidade)
- ✅ Grid líquido com 6 níveis de zoom (Segundos → Anos)
- ✅ Física do líquido com animação de ondas senoidais
- ✅ Pinch-to-zoom com feedback tátil
- ✅ Configurações básicas (formato de data, velocidade de animação, idioma)
- ✅ Internacionalização PT-BR e EN
- ✅ Header modernizado com estatísticas do usuário
- ✅ CustomPainter otimizado para 60 FPS

**Gaps Identificados para v1.0.0:**

- Onboarding funcional mas básico (sem wizard multi-step)
- Falta de feedback visual avançado nas células
- Acessibilidade limitada
- Sem sistema de estatísticas detalhadas
- Sem exportação de dados
- Sem notificações ou lembretes

---

## 2. Funcionalidades Essenciais para v1.0.0

### 2.1 Melhorias de Experiência do Usuário (Prioridade ALTA)

#### 2.1.1 Onboarding Aprimorado

**Objetivo:** Criar uma experiência de primeiro uso memorável e envolvente.

**Implementação:**

- **Wizard Multi-Step:** Dividir o onboarding em 3-4 telas com indicador de progresso
- Tela 1: Boas-vindas com animação de líquido
- Tela 2: Coleta de dados pessoais (Nome, Data de Nascimento)
- Tela 3: Dados demográficos (Sexo, Naturalidade)
- Tela 4: Preview do grid com dados inseridos
- **Animações de Transição:** Fade + scale entre telas
- **Validação em Tempo Real:** Feedback visual imediato nos campos
- **Ilustrações:** Adicionar ilustrações minimalistas de líquido no header

**Arquivos a Modificar:**

- `lib/features/onboarding/presentation/pages/onboarding_page.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- Criar: `lib/features/onboarding/presentation/widgets/onboarding_wizard.dart`

#### 2.1.2 Feedback Visual Avançado nas Células

**Objetivo:** Tornar a interação com o grid mais informativa e envolvente.

**Implementação:**

- **Tooltip ao Long-Press:** Mostrar data/hora específica da célula
- Formato: "15 de Dezembro de 2025, 14:30:45" (baseado no zoom level)
- **Highlight da Célula Atual:** Borda animada pulsante na célula presente
- **Efeito de "Respiro":** Pulsação suave (opacity 0.8 → 1.0) na célula presente
- **Indicador de Milestone:** Destaque visual ao completar unidades significativas (hora, dia, mês, ano)

**Arquivos a Modificar:**

- `lib/features/grid/presentation/widgets/liquid_cell_widget.dart`
- `lib/features/grid/presentation/painters/liquid_cell_painter.dart`
- Criar: `lib/features/grid/presentation/widgets/cell_tooltip_widget.dart`

#### 2.1.3 Estatísticas Detalhadas

**Objetivo:** Fornecer insights mais profundos sobre o tempo vivido.

**Implementação:**

- **Tela de Estatísticas:** Acessível via botão no header ou menu
- **Métricas Principais:**
- Tempo total vivido (anos, meses, dias, horas, minutos, segundos)
- Tempo restante estimado (baseado na expectativa de vida)
- Percentual de vida vivida (com precisão de 10 casas decimais)
- Próximos marcos importantes (próximo aniversário, meio da vida, etc.)
- Comparações interessantes (ex: "Você já viveu X vezes a idade de Y")
- **Visualização Gráfica:** Gráfico de pizza ou barra mostrando passado vs futuro
- **Compartilhamento:** Botão para compartilhar estatísticas como imagem

**Arquivos a Criar:**

- `lib/features/statistics/presentation/pages/statistics_page.dart`
- `lib/features/statistics/data/statistics_provider.dart`
- `lib/features/statistics/data/statistics_model.dart`
- `lib/features/statistics/presentation/widgets/statistics_card_widget.dart`

#### 2.1.4 Melhorias no Header

**Objetivo:** Tornar o header mais informativo e interativo.

**Implementação:**

- **Avatar Personalizável:** Permitir seleção de avatar/emoji (sem foto ainda na v1.0.0)
- **Animação de Contagem:** Número de percentual incrementando suavemente
- **Cards Clicáveis:** Ao tocar em "Idade" ou "% de Vida", abrir detalhes expandidos
- **Indicador de "Batimento":** Pulsação visual sutil no card de percentual

**Arquivos a Modificar:**

- `lib/features/grid/presentation/pages/grid_page.dart` (método `_buildModernUserHeader`)

#### 2.1.5 Splash Screen com Animação

**Objetivo:** Criar uma primeira impressão impactante.

**Implementação:**

- **Animação de Líquido:** Splash screen com líquido preenchendo o logo
- **Transição Suave:** Fade para a tela principal após 2-3 segundos
- **Branding:** Logo animado com cores do tema

**Arquivos a Criar:**

- `lib/core/widgets/splash_screen.dart`
- Modificar: `lib/main.dart` para incluir splash screen

---

### 2.2 Funcionalidades de Acessibilidade (Prioridade MÉDIA-ALTA)

#### 2.2.1 Suporte a Screen Readers

**Objetivo:** Tornar o app acessível para usuários com deficiência visual.

**Implementação:**

- **Semantics Widgets:** Adicionar labels semânticas em todos os elementos interativos
- **TalkBack/VoiceOver:** Suporte completo para leitura de células e estatísticas
- **Navegação por Teclado:** Suporte para navegação sem toque (Android TV, acessibilidade)

**Arquivos a Modificar:**

- Todos os widgets principais (`liquid_cell_widget.dart`, `zoom_controls_widget.dart`, etc.)

#### 2.2.2 Modo de Alto Contraste

**Objetivo:** Melhorar visibilidade para usuários com baixa visão.

**Implementação:**

- **Tema de Alto Contraste:** Cores mais contrastantes (branco/preto)
- **Toggle nas Configurações:** Opção para ativar/desativar
- **Aplicação Automática:** Respeitar configurações do sistema quando disponível

**Arquivos a Criar:**

- `lib/core/theme/high_contrast_theme.dart`
- Modificar: `lib/features/settings/data/settings_model.dart` (adicionar `highContrastEnabled`)

#### 2.2.3 Opções de Motion Sensitivity

**Objetivo:** Respeitar preferências de usuários sensíveis a movimento.

**Implementação:**

- **Reduzir Animação:** Opção para desativar animações de onda
- **Transições Simplificadas:** Animações mais curtas ou instantâneas
- **Respeitar Sistema:** Verificar `MediaQuery.of(context).disableAnimations`

**Arquivos a Modificar:**

- `lib/features/settings/data/settings_model.dart`
- `lib/features/grid/presentation/painters/liquid_cell_painter.dart` (condicional para animação)

---

### 2.3 Polimento e Refinamentos (Prioridade MÉDIA)

#### 2.3.1 Microinterações

**Objetivo:** Adicionar toques sutis que melhoram a percepção de qualidade.

**Implementação:**

- **Ripple Effect:** Já presente no Material 3, mas garantir consistência
- **Shake Animation:** Em erros de validação do formulário
- **Celebração Sutil:** Animação discreta ao completar unidades significativas (confetti minimalista)
- **Feedback Tátil Aprimorado:** Diferentes intensidades para diferentes ações

**Arquivos a Modificar:**

- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- `lib/features/grid/presentation/widgets/liquid_grid_widget.dart`

#### 2.3.2 Melhorias de Performance

**Objetivo:** Garantir 60 FPS estáveis mesmo em dispositivos mais antigos.

**Implementação:**

- **Otimização de Repaint:** Usar `RepaintBoundary` em células individuais
- **Lazy Loading:** Carregar apenas células visíveis no viewport
- **Cache de Cálculos:** Cachear cálculos de tempo que não mudam frequentemente
- **Profiling:** Usar Flutter DevTools para identificar gargalos

**Arquivos a Modificar:**

- `lib/features/grid/presentation/widgets/liquid_cell_widget.dart`
- `lib/features/grid/data/grid_providers.dart`

#### 2.3.3 Tratamento de Erros e Edge Cases

**Objetivo:** Garantir robustez em todos os cenários.

**Implementação:**

- **Validação de Data:** Prevenir datas futuras ou muito antigas (>150 anos)
- **Tratamento de Timezone:** Garantir consistência em diferentes fusos horários
- **Fallback Visual:** Se cálculo falhar, mostrar estado de erro elegante
- **Logging:** Sistema de logging para debug (apenas em modo debug)

**Arquivos a Modificar:**

- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- `lib/features/grid/data/grid_providers.dart`
- Criar: `lib/core/utils/error_handler.dart`

---

## 3. Funcionalidades Premium (Futuras Versões - Não v1.0.0)

### 3.1 Funcionalidades Premium Sugeridas

#### 3.1.1 Múltiplos Perfis

**Descrição:** Permitir que usuários criem e gerenciem múltiplos perfis (família, amigos, etc.)
**Valor:** Permite visualizar tempo de pessoas queridas
**Complexidade:** Média
**Monetização:** Premium Feature (R$ 9,90/mês ou compra única R$ 49,90)

#### 3.1.2 Exportação e Backup

**Descrição:** Exportar dados como JSON, CSV ou PDF. Backup automático em nuvem.
**Valor:** Preservação de dados e análise externa
**Complexidade:** Baixa-Média
**Monetização:** Premium Feature

#### 3.1.3 Widgets para Home Screen

**Descrição:** Widgets mostrando percentual de vida ou célula atual na home screen
**Valor:** Acesso rápido sem abrir o app
**Complexidade:** Média
**Monetização:** Premium Feature

#### 3.1.4 Notificações Personalizadas

**Descrição:** Lembretes de marcos importantes (aniversários, meio da vida, etc.)
**Valor:** Engajamento e reflexão
**Complexidade:** Baixa
**Monetização:** Premium Feature

#### 3.1.5 Temas Premium

**Descrição:** Temas adicionais além do padrão (Solar, Ocean, Fire, etc.)
**Valor:** Personalização visual
**Complexidade:** Baixa
**Monetização:** Compra única por tema (R$ 4,90) ou pacote (R$ 19,90)

#### 3.1.6 Estatísticas Avançadas e Insights

**Descrição:** Análises mais profundas, comparações históricas, projeções futuras
**Valor:** Insights mais ricos sobre o tempo
**Complexidade:** Alta
**Monetização:** Premium Feature

#### 3.1.7 Sincronização em Nuvem

**Descrição:** Sincronizar dados entre dispositivos (Firebase/Supabase)
**Valor:** Acesso em múltiplos dispositivos
**Complexidade:** Média-Alta
**Monetização:** Premium Feature

#### 3.1.8 Compartilhamento Social

**Descrição:** Compartilhar estatísticas em redes sociais com designs personalizados
**Valor:** Viralização e engajamento
**Complexidade:** Baixa-Média
**Monetização:** Gratuito (com marca d'água) ou Premium (sem marca)

#### 3.1.9 Modo de Apresentação

**Descrição:** Modo fullscreen para apresentações ou meditação
**Valor:** Experiência imersiva
**Complexidade:** Baixa
**Monetização:** Premium Feature

#### 3.1.10 API e Integrações

**Descrição:** API para desenvolvedores integrarem dados do app
**Valor:** Ecossistema e extensibilidade
**Complexidade:** Alta
**Monetização:** Enterprise/Developer Plan

---

## 4. Roadmap de Implementação v1.0.0

### Fase 1: Polimento de UX (2-3 semanas)

1. ✅ Onboarding aprimorado (wizard multi-step)
2. ✅ Splash screen com animação
3. ✅ Feedback visual avançado nas células
4. ✅ Melhorias no header (avatar, animações)

### Fase 2: Funcionalidades Essenciais (2-3 semanas)

5. ✅ Tela de estatísticas detalhadas
6. ✅ Compartilhamento de estatísticas
7. ✅ Tratamento de erros e edge cases

### Fase 3: Acessibilidade (1-2 semanas)

8. ✅ Suporte a screen readers
9. ✅ Modo de alto contraste
10. ✅ Opções de motion sensitivity

### Fase 4: Refinamentos Finais (1 semana)

11. ✅ Microinterações
12. ✅ Otimizações de performance
13. ✅ Testes finais e bug fixes

---

## 5. Critérios de Sucesso para v1.0.0

### 5.1 Técnicos

- ✅ 60 FPS estáveis em dispositivos mid-range
- ✅ Tempo de inicialização < 3 segundos
- ✅ Sem crashes em 1000+ sessões de teste
- ✅ Cobertura de testes > 70%

### 5.2 Experiencia do Usuário

- ✅ Onboarding completo em < 2 minutos
- ✅ Feedback visual imediato em todas as interações
- ✅ Acessibilidade completa (WCAG 2.1 AA)
- ✅ Interface intuitiva (testes de usabilidade > 4.5/5)

### 5.3 Funcionalidades

- ✅ Todas as funcionalidades core funcionando perfeitamente
- ✅ Internacionalização completa (PT-BR e EN)
- ✅ Configurações persistentes e funcionais
- ✅ Estatísticas precisas e informativas

---

## 6. Considerações de Arquitetura

### 6.1 Estrutura de Features

Manter a estrutura atual de features separadas:

- `features/onboarding/`
- `features/grid/`
- `features/settings/`
- `features/statistics/` (nova)

### 6.2 Gerenciamento de Estado

Continuar usando Riverpod para todos os providers. Criar novos providers conforme necessário:

- `statisticsProvider`
- `themeProvider` (para alto contraste)

### 6.3 Internacionalização

Adicionar novas strings conforme funcionalidades são implementadas. Manter estrutura atual em `lib/core/l10n/`.

---

## 7. Notas Finais

Este planejamento foca em **experiência do usuário** e **funcionalidades essenciais** para a v1.0.0, mantendo o tema central da aplicação: **visualização temporal com metáfora de fluidos**.

As funcionalidades premium sugeridas são para **versões futuras** (v1.1.0+) e devem ser avaliadas com base no feedback dos usuários após o lançamento da v1.0.0.

**Princípio Guia:** "Simplicidade com profundidade" - interface simples, mas com insights profundos sobre o tempo.

