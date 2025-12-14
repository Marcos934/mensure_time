# PRD - Melhorias de Acurácia de Expectativa de Vida v1.0.0

## 📋 Metadados do Documento

| Campo | Valor |
| :--- | :--- |
| **Versão do PRD** | 1.0.0 |
| **Versão do App** | 1.0.0 |
| **Data de Criação** | Dezembro 2024 |
| **Status** | Aprovado para Implementação |
| **Prioridade** | ALTA - Melhorias Básicas Essenciais |

---

## 1. Objetivo

Este PRD define as melhorias básicas de acurácia de expectativa de vida que devem ser implementadas na versão 1.0.0 do aplicativo. O foco é em **fatores principais e básicos** que:

- ✅ Têm impacto significativo na expectativa de vida (diferença de 3+ anos)
- ✅ São simples de perguntar (não invasivos, não sensíveis)
- ✅ Não sobrecarregam o onboarding (máximo 2-3 perguntas adicionais)
- ✅ Podem ser mostrados na UI de forma simples e não intrusiva

**Princípio Guia:** Onboarding rápido, informações úteis, experiência não massante.

---

## 2. Escopo

### 2.1 O que ESTÁ no Escopo (v1.0.0)

#### Fatores Básicos a Implementar:
1. **Estado/Região de Residência** (Obrigatório)
2. **Zona Urbana/Rural** (Obrigatório)
3. **Tabagismo** (Opcional, mas recomendado)

#### Funcionalidades de UI:
- Card informativo discreto mostrando impacto dos hábitos
- Cálculo automático de expectativa de vida considerando fatores básicos
- Visualização simples e não intrusiva

### 2.2 O que NÃO ESTÁ no Escopo (Versões Premium)

#### Funcionalidades Avançadas (Premium):
- ❌ Comparações "E se..." (ex: "Se você parar de fumar, ganhará X anos")
- ❌ Múltiplos cenários de estilo de vida
- ❌ Fatores adicionais: IMC, Atividade Física detalhada, Renda, Educação
- ❌ Análises profundas com gráficos e projeções
- ❌ Histórico e evolução de hábitos ao longo do tempo
- ❌ Simulador de mudanças de estilo de vida

**Nota:** Essas funcionalidades serão desenvolvidas em versões futuras (v1.1.0+) como recursos premium.

---

## 3. Análise do Estado Atual

### 3.1 Implementação Atual

**Dados Coletados:**
- ✅ Nome
- ✅ Data de Nascimento
- ✅ Sexo (Masculino/Feminino)
- ✅ Naturalidade/País (apenas Brasil)

**Cálculo Atual:**
```dart
// Baseado apenas em Sexo
Masculino: 73 anos
Feminino: 80 anos
```

**Limitações:**
- Não considera variações regionais (estado)
- Não considera diferenças urbana/rural
- Não considera hábitos de vida (tabagismo)
- Valores podem estar desatualizados

### 3.2 Impacto Esperado das Melhorias

Com as melhorias propostas, a acurácia do cálculo aumentará significativamente:

| Fator | Impacto na Expectativa | Exemplo |
| :--- | :--- | :--- |
| Estado/Região | Até ±8 anos | SC: +3 anos vs MA: -5 anos |
| Zona Urbana/Rural | ±2 a 4 anos | Urbana: +2 anos |
| Tabagismo | -5 a -10 anos | Fumante: -7 anos |

**Resultado:** Expectativa de vida pode variar de **65 a 90 anos** dependendo dos fatores, vs. atual **73-80 anos** fixo.

---

## 4. Requisitos Funcionais

### FR-01: Coleta de Estado/Região (Obrigatório)

**Descrição:** O aplicativo deve coletar o estado brasileiro onde o usuário reside.

**Implementação:**
- Adicionar campo no onboarding (após Naturalidade)
- Dropdown com 27 estados + Distrito Federal
- Ordenação alfabética ou por região
- Campo obrigatório (não pode pular)

**Dados Necessários:**
- Tabela de expectativa de vida por estado/sexo
- Fonte: IBGE - Tábuas Completas de Mortalidade
- Atualização: Anual (quando IBGE publica novos dados)

**Validação:**
- Deve selecionar um estado
- Não pode ser nulo ou vazio

**Arquivos a Modificar:**
- `lib/features/onboarding/data/user_model.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- Criar: `lib/core/constants/brazilian_states.dart`
- Criar: `lib/core/data/life_expectancy_by_state.dart`

---

### FR-02: Coleta de Zona Urbana/Rural (Obrigatório)

**Descrição:** O aplicativo deve coletar se o usuário reside em zona urbana ou rural.

**Implementação:**
- Adicionar campo no onboarding (após Estado)
- Opções: "Zona Urbana" / "Zona Rural"
- Campo obrigatório (não pode pular)
- Interface: Radio buttons ou botões de seleção

**Dados Necessários:**
- Ajuste de expectativa de vida baseado em zona
- Fonte: IBGE - Censo Demográfico / PNAD
- Ajuste estimado: +2 a +3 anos para zona urbana

**Validação:**
- Deve selecionar uma opção
- Não pode ser nulo

**Arquivos a Modificar:**
- `lib/features/onboarding/data/user_model.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- Criar: `lib/core/constants/zone_type.dart`

---

### FR-03: Coleta de Tabagismo (Opcional)

**Descrição:** O aplicativo deve coletar o status de tabagismo do usuário, de forma opcional e não invasiva.

**Implementação:**
- Adicionar campo no onboarding (última etapa, opcional)
- Opções: "Sim, fumo" / "Não, nunca fumei" / "Parei de fumar"
- Campo opcional (pode pular com botão "Prefiro não informar")
- Interface: Botões de seleção simples

**Dados Necessários:**
- Ajuste de expectativa de vida baseado em tabagismo
- Fonte: Ministério da Saúde - Vigitel / OMS
- Ajuste estimado:
  - Fumante atual: -7 anos
  - Ex-fumante (há menos de 5 anos): -3 anos
  - Ex-fumante (há mais de 5 anos): -1 ano
  - Nunca fumou: 0 anos (baseline)

**Validação:**
- Pode ser nulo (se usuário pular)
- Se informado, deve selecionar uma opção

**Arquivos a Modificar:**
- `lib/features/onboarding/data/user_model.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`
- Criar: `lib/core/constants/smoking_status.dart`

---

### FR-04: Cálculo de Expectativa de Vida Aprimorado

**Descrição:** O sistema deve calcular a expectativa de vida considerando todos os fatores básicos coletados.

**Fórmula de Cálculo:**
```
Expectativa Base = f(Sexo, Estado, Zona)

Ajustes:
- Tabagismo: -0 a -7 anos (baseado no status)

Expectativa Final = Base + Ajustes

Limites:
- Mínimo: 50 anos
- Máximo: 100 anos
```

**Implementação:**
- Atualizar método `lifeExpectancy` em `UserModel`
- Criar classe `LifeExpectancyCalculator`
- Implementar tabelas de dados por estado/sexo
- Aplicar ajustes de zona e tabagismo

**Validação:**
- Resultado deve estar entre 50-100 anos
- Comparar com dados oficiais do IBGE para validação
- Logging de cálculos (apenas em modo debug)

**Arquivos a Criar/Modificar:**
- `lib/core/data/life_expectancy_calculator.dart`
- `lib/core/data/life_expectancy_by_state.dart`
- `lib/features/onboarding/data/user_model.dart`

---

### FR-05: Visualização de Impacto na UI (Card Informativo)

**Descrição:** O aplicativo deve mostrar de forma discreta e não intrusiva o impacto dos hábitos de vida na expectativa de vida.

**Implementação:**
- Card informativo abaixo do header do usuário
- Visível apenas se houver fatores que reduzam expectativa (ex: tabagismo)
- Design discreto, não alarmante
- Botão "Ver detalhes" que abre modal explicativo

**Conteúdo do Card:**
```
┌─────────────────────────────────────┐
│ ℹ️ Seu estilo de vida                │
│                                     │
│ Fumar pode reduzir sua expectativa  │
│ de vida em aproximadamente 7 anos  │
│                                     │
│ [Ver detalhes]                      │
└─────────────────────────────────────┘
```

**Modal de Detalhes:**
- Explicação breve sobre o impacto
- Dados baseados em pesquisas oficiais
- Tom educativo, não alarmante
- Botão "Entendi" para fechar

**Regras de Exibição:**
- Mostrar apenas se houver fatores negativos (ex: tabagismo)
- Não mostrar se todos os fatores forem neutros/positivos
- Pode ser minimizado/ocultado pelo usuário

**Arquivos a Criar:**
- `lib/features/grid/presentation/widgets/lifestyle_impact_card.dart`
- `lib/features/grid/presentation/widgets/lifestyle_impact_modal.dart`

**Arquivos a Modificar:**
- `lib/features/grid/presentation/pages/grid_page.dart`

---

## 5. Requisitos Não Funcionais

### NFR-01: Performance
- Cálculo de expectativa de vida deve ser instantâneo (< 10ms)
- Tabelas de dados devem ser carregadas uma vez na inicialização
- Cache de cálculos para evitar recálculos desnecessários

### NFR-02: Privacidade
- Dados de tabagismo são opcionais e não devem ser obrigatórios
- Não coletar dados sensíveis (renda, IMC, etc.) na v1.0.0
- Dados armazenados localmente apenas (SharedPreferences)

### NFR-03: Usabilidade
- Onboarding não deve levar mais de 2 minutos
- Máximo 3 perguntas adicionais (Estado, Zona, Tabagismo)
- Tabagismo pode ser pulado sem impacto na funcionalidade básica
- Interface clara e intuitiva

### NFR-04: Acessibilidade
- Todos os campos devem ter labels semânticas
- Suporte a screen readers
- Contraste adequado em todos os elementos

### NFR-05: Internacionalização
- Todas as strings devem estar externalizadas
- Suporte a PT-BR e EN
- Nomes de estados em português (padrão brasileiro)

---

## 6. Estrutura de Dados

### 6.1 UserModel Expandido

```dart
class UserModel {
  // Dados Básicos (Já existentes)
  final String name;
  final DateTime birthDate;
  final Gender gender;
  final Country country;
  
  // Novos Campos (v1.0.0)
  final BrazilianState state; // Obrigatório
  final ZoneType zone; // Obrigatório
  final SmokingStatus? smokingStatus; // Opcional
  
  // Método de cálculo expandido
  int get lifeExpectancy {
    return LifeExpectancyCalculator.calculate(
      gender: gender,
      state: state,
      zone: zone,
      smokingStatus: smokingStatus,
    );
  }
}
```

### 6.2 Novos Enums

```dart
enum BrazilianState {
  acre,
  alagoas,
  amapa,
  amazonas,
  bahia,
  ceara,
  distritoFederal,
  espiritoSanto,
  goias,
  maranhao,
  matoGrosso,
  matoGrossoDoSul,
  minasGerais,
  para,
  paraiba,
  parana,
  pernambuco,
  piaui,
  rioDeJaneiro,
  rioGrandeDoNorte,
  rioGrandeDoSul,
  rondonia,
  roraima,
  santaCatarina,
  saoPaulo,
  sergipe,
  tocantins;
  
  String get displayName => // Nome completo do estado
}

enum ZoneType {
  urban,
  rural;
  
  String get displayName => // "Zona Urbana" / "Zona Rural"
}

enum SmokingStatus {
  neverSmoked,      // "Não, nunca fumei"
  currentSmoker,    // "Sim, fumo"
  formerSmokerRecent, // "Parei de fumar (há menos de 5 anos)"
  formerSmokerLong;   // "Parei de fumar (há mais de 5 anos)"
  
  String get displayName => // Nome amigável
}
```

### 6.3 Tabela de Dados por Estado

```dart
class LifeExpectancyByState {
  // Expectativa de vida por estado e sexo
  static Map<Gender, Map<BrazilianState, int>> get baseExpectancy {
    return {
      Gender.male: {
        BrazilianState.santaCatarina: 76,
        BrazilianState.distritoFederal: 75,
        BrazilianState.espiritoSanto: 74,
        // ... todos os estados
        BrazilianState.maranhao: 68,
        BrazilianState.piaui: 69,
      },
      Gender.female: {
        // Similar para feminino
      },
    };
  }
  
  // Ajustes por zona
  static int getZoneAdjustment(ZoneType zone) {
    switch (zone) {
      case ZoneType.urban:
        return 2; // +2 anos para zona urbana
      case ZoneType.rural:
        return 0; // Baseline
    }
  }
  
  // Ajustes por tabagismo
  static int getSmokingAdjustment(SmokingStatus? status) {
    if (status == null) return 0;
    
    switch (status) {
      case SmokingStatus.neverSmoked:
        return 0;
      case SmokingStatus.formerSmokerLong:
        return -1;
      case SmokingStatus.formerSmokerRecent:
        return -3;
      case SmokingStatus.currentSmoker:
        return -7;
    }
  }
}
```

---

## 7. Interface do Usuário

### 7.1 Onboarding - Nova Estrutura

**Etapa 1 (Já existe - Obrigatória):**
1. Nome
2. Data de Nascimento
3. Sexo
4. Naturalidade/País

**Etapa 2 (Nova - Obrigatória):**
5. Estado de Residência (Dropdown)
6. Zona Urbana/Rural (Radio buttons)

**Etapa 3 (Nova - Opcional):**
7. Você fuma? (Botões de seleção)
   - Opções: "Sim, fumo" / "Não, nunca fumei" / "Parei de fumar"
   - Botão: "Prefiro não informar" (pula a pergunta)

### 7.2 Tela Principal - Card Informativo

**Localização:** Abaixo do header do usuário, antes dos controles de zoom.

**Design:**
- Card com fundo sutil (cor do tema com opacidade)
- Ícone informativo (ℹ️)
- Texto breve e claro
- Botão "Ver detalhes" discreto
- Pode ser minimizado/ocultado

**Exemplo Visual:**
```
┌─────────────────────────────────────────────┐
│ 👤 João | 28 anos | 35.2% vivido           │
├─────────────────────────────────────────────┤
│                                             │
│ ┌───────────────────────────────────────┐  │
│ │ ℹ️ Seu estilo de vida                  │  │
│ │                                       │  │
│ │ Fumar pode reduzir sua expectativa    │  │
│ │ de vida em aproximadamente 7 anos    │  │
│ │                                       │  │
│ │ [Ver detalhes]                        │  │
│ └───────────────────────────────────────┘  │
│                                             │
│ [+ Controles de Zoom]                      │
│                                             │
│ [Grid Líquido]                             │
└─────────────────────────────────────────────┘
```

### 7.3 Modal de Detalhes

**Conteúdo:**
- Título: "Impacto do seu estilo de vida"
- Explicação breve sobre o fator (ex: tabagismo)
- Dados baseados em pesquisas oficiais
- Tom educativo e positivo
- Botão "Entendi" para fechar

**Exemplo:**
```
┌─────────────────────────────────────┐
│ Impacto do seu estilo de vida      │
├─────────────────────────────────────┤
│                                     │
│ 🚬 Tabagismo                        │
│                                     │
│ Fumar pode reduzir sua expectativa  │
│ de vida em aproximadamente 7 anos, │
│ segundo dados do Ministério da      │
│ Saúde e OMS.                        │
│                                     │
│ Parar de fumar pode ajudar a        │
│ recuperar parte dessa expectativa.  │
│                                     │
│ [Entendi]                           │
└─────────────────────────────────────┘
```

---

## 8. Fontes de Dados Oficiais

### 8.1 Dados por Estado/Região

**Fonte Principal:**
- **IBGE - Tábuas Completas de Mortalidade**
- URL: `https://www.ibge.gov.br/estatisticas/sociais/populacao/9126-tabuas-completas-de-mortalidade.html`
- Dados por: Sexo, Estado, Idade
- Atualização: Anual

**Como Obter:**
1. Acessar site do IBGE
2. Baixar Tábuas Completas de Mortalidade mais recentes
3. Extrair expectativa de vida ao nascer por estado e sexo
4. Atualizar tabela `LifeExpectancyByState`

### 8.2 Dados sobre Zona Urbana/Rural

**Fonte Principal:**
- **IBGE - Censo Demográfico / PNAD**
- URL: `https://www.ibge.gov.br/estatisticas/sociais/populacao.html`
- Dados sobre: Diferenças urbana/rural

**Ajuste Estimado:**
- Zona Urbana: +2 a +3 anos (melhor acesso a saúde)
- Zona Rural: Baseline (0 anos)

**Nota:** Valores devem ser validados com dados oficiais mais recentes.

### 8.3 Dados sobre Tabagismo

**Fonte Principal:**
- **Ministério da Saúde - Vigitel**
- URL: `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/v/vigitel`
- **OMS - Relatórios sobre Tabagismo**
- URL: `https://www.who.int/health-topics/tobacco`

**Ajustes Estimados (baseados em pesquisas):**
- Fumante atual: -7 anos
- Ex-fumante (há menos de 5 anos): -3 anos
- Ex-fumante (há mais de 5 anos): -1 ano
- Nunca fumou: 0 anos (baseline)

**Nota:** Valores devem ser validados com dados oficiais mais recentes.

---

## 9. Plano de Implementação

### Fase 1: Preparação de Dados (1-2 dias)

**Tarefas:**
1. ✅ Coletar dados oficiais do IBGE sobre expectativa de vida por estado
2. ✅ Validar e atualizar valores de expectativa base (Masculino/Feminino)
3. ✅ Criar estrutura de dados para estados
4. ✅ Criar tabelas de expectativa por estado/sexo

**Entregáveis:**
- Arquivo `life_expectancy_by_state.dart` com dados oficiais
- Documentação das fontes e datas dos dados

### Fase 2: Implementação de Estado e Zona (3-5 dias)

**Tarefas:**
1. Criar enum `BrazilianState` com 27 estados + DF
2. Criar enum `ZoneType` (Urban/Rural)
3. Adicionar campos no `UserModel`
4. Atualizar onboarding para coletar Estado e Zona
5. Implementar cálculo de expectativa considerando estado e zona
6. Testes unitários do cálculo

**Entregáveis:**
- Enums criados
- UserModel atualizado
- Onboarding atualizado
- Cálculo funcionando

### Fase 3: Implementação de Tabagismo (2-3 dias)

**Tarefas:**
1. Criar enum `SmokingStatus`
2. Adicionar campo opcional no `UserModel`
3. Adicionar pergunta opcional no onboarding
4. Implementar ajuste de expectativa por tabagismo
5. Testes unitários

**Entregáveis:**
- Enum criado
- UserModel atualizado
- Onboarding com pergunta opcional
- Cálculo considerando tabagismo

### Fase 4: UI - Card Informativo (2-3 dias)

**Tarefas:**
1. Criar widget `LifestyleImpactCard`
2. Criar modal `LifestyleImpactModal`
3. Integrar card na `GridPage`
4. Implementar lógica de exibição (apenas se houver fatores negativos)
5. Testes de UI

**Entregáveis:**
- Card informativo funcionando
- Modal de detalhes funcionando
- Integração completa

### Fase 5: Testes e Validação (2-3 dias)

**Tarefas:**
1. Testes unitários completos
2. Testes de integração
3. Validação de cálculos contra dados oficiais
4. Testes de usabilidade
5. Ajustes finais

**Entregáveis:**
- Código testado e validado
- Documentação atualizada

**Prazo Total Estimado:** 10-16 dias úteis (2-3 semanas)

---

## 10. Critérios de Aceitação

### CA-01: Estado/Região
- [ ] Usuário pode selecionar estado brasileiro no onboarding
- [ ] Campo é obrigatório (não pode pular)
- [ ] Cálculo de expectativa considera o estado selecionado
- [ ] Valores estão baseados em dados oficiais do IBGE

### CA-02: Zona Urbana/Rural
- [ ] Usuário pode selecionar zona no onboarding
- [ ] Campo é obrigatório (não pode pular)
- [ ] Cálculo de expectativa considera a zona selecionada
- [ ] Ajuste aplicado corretamente (+2 anos para urbana)

### CA-03: Tabagismo
- [ ] Usuário pode informar status de tabagismo (opcional)
- [ ] Usuário pode pular a pergunta sem impacto na funcionalidade
- [ ] Cálculo de expectativa considera tabagismo quando informado
- [ ] Ajustes aplicados corretamente (-7 anos para fumante, etc.)

### CA-04: Cálculo de Expectativa
- [ ] Cálculo considera todos os fatores básicos
- [ ] Resultado está entre 50-100 anos (limites de segurança)
- [ ] Cálculo é instantâneo (< 10ms)
- [ ] Valores validados contra dados oficiais do IBGE

### CA-05: UI - Card Informativo
- [ ] Card aparece apenas se houver fatores negativos
- [ ] Card é discreto e não intrusivo
- [ ] Modal de detalhes funciona corretamente
- [ ] Informações são claras e educativas

### CA-06: Onboarding
- [ ] Onboarding não leva mais de 2 minutos
- [ ] Máximo 3 perguntas adicionais (Estado, Zona, Tabagismo)
- [ ] Tabagismo pode ser pulado
- [ ] Interface é clara e intuitiva

---

## 11. Riscos e Mitigações

### Risco 1: Dados Desatualizados
**Descrição:** Dados do IBGE podem estar desatualizados ou mudar anualmente.

**Mitigação:**
- Documentar fonte e data dos dados
- Criar sistema de versionamento de dados
- Planejar atualização anual quando IBGE publicar novos dados

### Risco 2: Onboarding Muito Longo
**Descrição:** Adicionar muitas perguntas pode tornar o onboarding massante.

**Mitigação:**
- Limitar a 3 perguntas adicionais
- Tornar tabagismo opcional
- Manter interface simples e rápida

### Risco 3: Dados Sensíveis
**Descrição:** Alguns dados podem ser considerados sensíveis pelos usuários.

**Mitigação:**
- Não coletar dados sensíveis na v1.0.0 (renda, IMC, etc.)
- Tornar tabagismo opcional
- Explicar claramente o uso dos dados

### Risco 4: Cálculo Incorreto
**Descrição:** Cálculo pode gerar valores incorretos ou fora dos limites.

**Mitigação:**
- Implementar limites de segurança (50-100 anos)
- Validar cálculos contra dados oficiais
- Testes unitários extensivos
- Logging em modo debug

---

## 12. Funcionalidades Premium (Futuras Versões)

### 12.1 Comparações "E se..."

**Descrição:** Permitir que usuário veja como sua expectativa mudaria se alterasse hábitos.

**Exemplos:**
- "Se você parar de fumar, sua expectativa aumentaria em ~7 anos"
- "Se você começar a se exercitar regularmente, ganharia ~3 anos"
- Comparação lado a lado: "Atual vs Se mudar"

**Complexidade:** Média-Alta
**Monetização:** Premium Feature

### 12.2 Fatores Adicionais

**Descrição:** Adicionar mais fatores de estilo de vida.

**Fatores:**
- Atividade Física (nível detalhado)
- IMC (peso e altura)
- Educação (nível de escolaridade)
- Renda (quintis - opcional e sensível)

**Complexidade:** Média
**Monetização:** Premium Feature

### 12.3 Análises Avançadas

**Descrição:** Gráficos, projeções e insights personalizados.

**Funcionalidades:**
- Gráfico de expectativa ao longo do tempo
- Comparação com média nacional/estadual
- Insights personalizados baseados em hábitos
- Projeções futuras

**Complexidade:** Alta
**Monetização:** Premium Feature

### 12.4 Histórico e Evolução

**Descrição:** Acompanhar mudanças de hábitos ao longo do tempo.

**Funcionalidades:**
- Histórico de mudanças de hábitos
- Gráfico de evolução da expectativa
- Celebrações ao melhorar hábitos
- Metas e desafios

**Complexidade:** Média-Alta
**Monetização:** Premium Feature

---

## 13. Notas Finais

### 13.1 Princípios de Design

1. **Simplicidade:** Onboarding rápido, perguntas simples
2. **Não Invasivo:** Dados opcionais podem ser pulados
3. **Educativo:** Informações úteis, não alarmantes
4. **Base Sólida:** Estrutura preparada para expansão futura

### 13.2 Considerações de Privacidade

- Dados armazenados localmente apenas
- Tabagismo é opcional
- Não coletar dados sensíveis na v1.0.0
- Explicar claramente o uso dos dados

### 13.3 Manutenção Futura

- Dados devem ser atualizados anualmente (quando IBGE publica)
- Sistema de versionamento de dados
- Documentação de fontes e datas
- Testes regulares de validação

---

**Documento criado em:** Dezembro 2024
**Última atualização:** Dezembro 2024
**Versão:** 1.0.0
**Status:** Aprovado para Implementação

