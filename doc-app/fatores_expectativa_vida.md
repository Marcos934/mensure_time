# Fatores de Expectativa de Vida - Análise e Implementação

## 📋 Sumário Executivo

Este documento apresenta uma análise detalhada dos fatores que influenciam a expectativa de vida, com o objetivo de aumentar a acurácia do cálculo de expectativa de vida no aplicativo. Todos os dados devem ser baseados em fontes oficiais e pesquisas científicas validadas.

**Status Atual:** O aplicativo utiliza apenas **Sexo** e **Nacionalidade** para calcular expectativa de vida.

**Objetivo:** Expandir o modelo de cálculo para incluir múltiplos fatores, aumentando a precisão e personalização da experiência do usuário.

---

## 1. Análise do Estado Atual

### 1.1 Implementação Atual

**Dados Coletados:**
- ✅ Nome (apenas para personalização)
- ✅ Data de Nascimento
- ✅ Sexo (Masculino/Feminino)
- ✅ Naturalidade/País (atualmente apenas Brasil)

**Cálculo Atual:**
```dart
// Baseado apenas em Sexo
Masculino: 73 anos
Feminino: 80 anos
Média: 76 anos
```

**Fonte Atual:** Valores fixos baseados em dados do IBGE (necessita atualização e fonte oficial específica).

### 1.2 Limitações Identificadas

1. **Valores Desatualizados:** Os valores (73/80) podem não refletir dados mais recentes do IBGE
2. **Falta de Granularidade:** Não considera variações regionais (estado, região)
3. **Fatores Socioeconômicos:** Não considera educação, renda, localização urbana/rural
4. **Fatores de Saúde:** Não considera hábitos de vida (tabagismo, atividade física, etc.)
5. **Fatores Demográficos:** Não considera raça/etnia (quando relevante estatisticamente)

---

## 2. Fatores que Influenciam Expectativa de Vida

### 2.1 Fatores Demográficos (Prioridade ALTA)

#### 2.1.1 Sexo/Gênero ✅ JÁ IMPLEMENTADO
**Impacto:** Alto (diferença de ~7 anos no Brasil)

**Dados Oficiais Necessários:**
- IBGE - Tábuas Completas de Mortalidade
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/populacao/9126-tabuas-completas-de-mortalidade.html`
- Última atualização: Verificar ano mais recente

**Valores de Referência (Brasil - IBGE):**
- Masculino: ~73-75 anos (verificar dados mais recentes)
- Feminino: ~80-82 anos (verificar dados mais recentes)

**Nota:** Valores variam anualmente. Implementar sistema de atualização periódica.

---

#### 2.1.2 Estado/Região de Residência (Prioridade ALTA)
**Impacto:** Médio-Alto (diferença de até 5-7 anos entre estados)

**Dados Oficiais Necessários:**
- IBGE - Expectativa de Vida por Unidade da Federação
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/populacao/9126-tabuas-completas-de-mortalidade.html`
- Dados por estado disponíveis nas Tábuas de Mortalidade

**Variações por Estado (Exemplos - verificar dados oficiais mais recentes):**
- **Maior expectativa:** Santa Catarina, Distrito Federal, Espírito Santo (~78-80 anos)
- **Menor expectativa:** Maranhão, Piauí, Alagoas (~70-72 anos)
- **Diferença:** Até 8-10 anos entre estados

**Implementação Sugerida:**
- Adicionar campo "Estado" no onboarding
- Criar enum `BrazilianState` com 27 estados + DF
- Tabela de expectativa de vida por estado/sexo

---

#### 2.1.3 Zona Urbana vs Rural (Prioridade MÉDIA)
**Impacto:** Médio (diferença de 2-4 anos)

**Dados Oficiais Necessários:**
- IBGE - Pesquisa Nacional por Amostra de Domicílios (PNAD)
- IBGE - Censo Demográfico
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/populacao.html`

**Tendências:**
- Zona Urbana: Geralmente maior expectativa (melhor acesso a saúde)
- Zona Rural: Pode variar (depende do acesso a serviços)

**Implementação Sugerida:**
- Campo simples: "Zona Urbana" / "Zona Rural"
- Ajuste de +1 a +3 anos para zona urbana (baseado em dados oficiais)

---

### 2.2 Fatores Socioeconômicos (Prioridade MÉDIA-ALTA)

#### 2.2.1 Nível de Escolaridade (Prioridade ALTA)
**Impacto:** Alto (diferença de 5-10 anos entre extremos)

**Dados Oficiais Necessários:**
- IBGE - Síntese de Indicadores Sociais (SIS)
- IBGE - Pesquisa Nacional por Amostra de Domicílios (PNAD)
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/educacao.html`

**Categorias Sugeridas:**
1. Sem escolaridade / Fundamental incompleto
2. Fundamental completo / Médio incompleto
3. Médio completo / Superior incompleto
4. Superior completo
5. Pós-graduação

**Impacto Estimado (baseado em estudos - verificar fontes oficiais):**
- Sem escolaridade: Baseline (0 anos)
- Fundamental completo: +2 a +3 anos
- Médio completo: +4 a +5 anos
- Superior completo: +6 a +8 anos
- Pós-graduação: +8 a +10 anos

**Nota:** Correlação forte entre educação e expectativa de vida. Fator importante a considerar.

---

#### 2.2.2 Renda Familiar (Prioridade MÉDIA)
**Impacto:** Médio-Alto (diferença de 3-7 anos entre quintis)

**Dados Oficiais Necessários:**
- IBGE - Pesquisa de Orçamentos Familiares (POF)
- IBGE - Síntese de Indicadores Sociais
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/rendimento-despesa-e-consumo.html`

**Categorias Sugeridas (Quintis de Renda):**
1. Até 1 salário mínimo
2. 1-2 salários mínimos
3. 2-5 salários mínimos
4. 5-10 salários mínimos
5. Acima de 10 salários mínimos

**Impacto Estimado:**
- Quintil mais baixo: Baseline (0 anos)
- Quintil mais alto: +3 a +5 anos

**Consideração de Privacidade:**
- Perguntar renda pode ser sensível
- Considerar tornar opcional
- Ou usar proxy (nível de escolaridade já é um bom indicador)

---

### 2.3 Fatores de Saúde e Estilo de Vida (Prioridade BAIXA-MÉDIA)

#### 2.3.1 Tabagismo (Prioridade MÉDIA)
**Impacto:** Médio (redução de 5-10 anos)

**Dados Oficiais Necessários:**
- Ministério da Saúde - Vigitel (Vigilância de Fatores de Risco)
- OMS - Relatórios sobre Tabagismo
- Fonte: `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/t/tabagismo`

**Categorias:**
- Nunca fumou
- Ex-fumante (há mais de 5 anos)
- Ex-fumante (há menos de 5 anos)
- Fumante atual

**Impacto Estimado:**
- Nunca fumou: Baseline (0 anos)
- Ex-fumante (>5 anos): -1 a -2 anos
- Ex-fumante (<5 anos): -3 a -5 anos
- Fumante atual: -5 a -10 anos

---

#### 2.3.2 Atividade Física (Prioridade BAIXA)
**Impacto:** Baixo-Médio (diferença de 2-4 anos)

**Dados Oficiais Necessários:**
- Ministério da Saúde - Vigitel
- OMS - Diretrizes de Atividade Física
- Fonte: `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/a/atividade-fisica`

**Categorias:**
- Sedentário (menos de 150 min/semana)
- Moderadamente ativo (150-300 min/semana)
- Muito ativo (mais de 300 min/semana)

**Impacto Estimado:**
- Sedentário: Baseline (0 anos)
- Moderadamente ativo: +1 a +2 anos
- Muito ativo: +2 a +4 anos

---

#### 2.3.3 Índice de Massa Corporal (IMC) (Prioridade BAIXA)
**Impacto:** Baixo-Médio (varia com extremos)

**Dados Oficiais Necessários:**
- Ministério da Saúde - Vigitel
- OMS - Classificação de IMC
- Fonte: `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/o/obesidade`

**Categorias:**
- Abaixo do peso (IMC < 18.5)
- Peso normal (IMC 18.5-24.9)
- Sobrepeso (IMC 25-29.9)
- Obesidade (IMC ≥ 30)

**Impacto Estimado:**
- Peso normal: Baseline (0 anos)
- Sobrepeso: -1 a -2 anos
- Obesidade: -2 a -5 anos
- Abaixo do peso: -1 a -3 anos

**Nota:** Requer peso e altura do usuário. Pode ser sensível ou opcional.

---

### 2.4 Fatores Demográficos Adicionais (Prioridade BAIXA)

#### 2.4.1 Raça/Etnia (Prioridade BAIXA - Sensível)
**Impacto:** Médio (diferença de 2-5 anos no Brasil)

**Dados Oficiais Necessários:**
- IBGE - Censo Demográfico
- IBGE - Pesquisas sobre Desigualdades Raciais
- Fonte: `https://www.ibge.gov.br/estatisticas/sociais/populacao.html`

**Considerações:**
- Dado sensível (LGPD)
- Pode ser opcional
- Importante para análise de desigualdades sociais

**Categorias (IBGE):**
- Branca
- Preta
- Parda
- Amarela
- Indígena

**Impacto Estimado:**
- Variações baseadas em acesso a saúde e condições socioeconômicas
- Diferenças refletem mais desigualdades sociais do que fatores biológicos

---

## 3. Modelo de Cálculo Proposto

### 3.1 Abordagem em Camadas

**Camada 1: Fatores Demográficos Básicos (Obrigatórios)**
- Sexo
- Estado/Região
- Zona (Urbana/Rural)

**Camada 2: Fatores Socioeconômicos (Opcionais mas Recomendados)**
- Nível de Escolaridade
- Renda (opcional, sensível)

**Camada 3: Fatores de Saúde (Opcionais)**
- Tabagismo
- Atividade Física
- IMC (opcional)

### 3.2 Fórmula de Cálculo Sugerida

```
Expectativa de Vida Base = f(Sexo, Estado, Zona)

Ajustes:
+ Escolaridade: +0 a +10 anos (baseado no nível)
+ Renda: +0 a +5 anos (baseado no quintil)
- Tabagismo: -0 a -10 anos (baseado no status)
+ Atividade Física: +0 a +4 anos (baseado no nível)
- IMC: -0 a -5 anos (baseado na categoria)

Expectativa Final = Base + Σ(Ajustes)
```

### 3.3 Validação e Limites

- **Mínimo:** 50 anos (limite de segurança)
- **Máximo:** 100 anos (limite de segurança)
- **Validação:** Comparar com dados oficiais do IBGE para perfis similares

---

## 4. Fontes de Dados Oficiais

### 4.1 Fontes Primárias (Brasil)

#### IBGE - Instituto Brasileiro de Geografia e Estatística
- **Tábuas Completas de Mortalidade**
  - URL: `https://www.ibge.gov.br/estatisticas/sociais/populacao/9126-tabuas-completas-de-mortalidade.html`
  - Dados por: Sexo, Estado, Idade
  - Atualização: Anual

- **Síntese de Indicadores Sociais (SIS)**
  - URL: `https://www.ibge.gov.br/estatisticas/sociais/saude.html`
  - Dados sobre: Educação, Renda, Saúde

- **Pesquisa Nacional por Amostra de Domicílios (PNAD)**
  - URL: `https://www.ibge.gov.br/estatisticas/sociais/trabalho.html`
  - Dados sobre: Educação, Renda, Trabalho

- **Censo Demográfico**
  - URL: `https://www.ibge.gov.br/estatisticas/sociais/populacao.html`
  - Dados sobre: Demografia, Raça/Etnia, Localização

#### Ministério da Saúde
- **Vigitel (Vigilância de Fatores de Risco)**
  - URL: `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/v/vigitel`
  - Dados sobre: Tabagismo, Atividade Física, IMC, Hábitos de Saúde
  - Atualização: Anual

### 4.2 Fontes Internacionais

#### OMS - Organização Mundial da Saúde
- **Global Health Observatory**
  - URL: `https://www.who.int/data/gho`
  - Dados sobre: Expectativa de vida, Fatores de risco
  - Útil para: Comparações internacionais, Metodologias

#### World Bank - Banco Mundial
- **World Development Indicators**
  - URL: `https://data.worldbank.org/indicator/SP.DYN.LE00.IN`
  - Dados sobre: Expectativa de vida por país
  - Útil para: Validação e comparações

---

## 5. Plano de Implementação

### 5.1 Fase 1: Validação e Atualização de Dados Atuais (Prioridade CRÍTICA)

**Objetivo:** Garantir que os dados atuais estão corretos e atualizados.

**Tarefas:**
1. ✅ Verificar dados oficiais mais recentes do IBGE
2. ✅ Atualizar constantes de expectativa de vida (Masculino/Feminino)
3. ✅ Adicionar comentários com fonte e data dos dados
4. ✅ Criar sistema de versionamento de dados

**Arquivos a Modificar:**
- `lib/core/constants/app_constants.dart`
- Criar: `lib/core/data/life_expectancy_data.dart`

**Prazo:** Imediato

---

### 5.2 Fase 2: Implementação de Fatores Demográficos (Prioridade ALTA)

**Objetivo:** Adicionar Estado/Região e Zona Urbana/Rural.

**Tarefas:**
1. Criar enum `BrazilianState` com 27 estados + DF
2. Criar enum `ZoneType` (Urban/Rural)
3. Criar tabela de expectativa de vida por estado/sexo
4. Adicionar campos no onboarding
5. Atualizar `UserModel` para incluir novos campos
6. Atualizar cálculo de expectativa de vida

**Arquivos a Criar/Modificar:**
- `lib/core/constants/brazilian_states.dart`
- `lib/core/data/life_expectancy_by_state.dart`
- `lib/features/onboarding/data/user_model.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`

**Prazo:** 1-2 semanas

---

### 5.3 Fase 3: Implementação de Fatores Socioeconômicos (Prioridade MÉDIA)

**Objetivo:** Adicionar Nível de Escolaridade (e opcionalmente Renda).

**Tarefas:**
1. Criar enum `EducationLevel`
2. Criar tabela de ajustes por nível de escolaridade
3. Adicionar campo no onboarding (obrigatório ou opcional)
4. Atualizar cálculo de expectativa de vida
5. Considerar adicionar campo de Renda (opcional, sensível)

**Arquivos a Criar/Modificar:**
- `lib/core/constants/education_levels.dart`
- `lib/core/data/life_expectancy_adjustments.dart`
- `lib/features/onboarding/data/user_model.dart`
- `lib/features/onboarding/presentation/widgets/onboarding_form.dart`

**Prazo:** 1-2 semanas

---

### 5.4 Fase 4: Implementação de Fatores de Saúde (Prioridade BAIXA)

**Objetivo:** Adicionar fatores de estilo de vida (opcionais).

**Tarefas:**
1. Criar enums para Tabagismo, Atividade Física, IMC
2. Criar tabela de ajustes por fator
3. Adicionar seção opcional no onboarding ou configurações
4. Atualizar cálculo de expectativa de vida
5. Implementar recálculo dinâmico (se usuário mudar hábitos)

**Arquivos a Criar/Modificar:**
- `lib/core/constants/health_factors.dart`
- `lib/core/data/health_adjustments.dart`
- `lib/features/onboarding/data/user_model.dart`
- Criar: `lib/features/settings/presentation/pages/health_profile_page.dart`

**Prazo:** 2-3 semanas

---

## 6. Estrutura de Dados Proposta

### 6.1 UserModel Expandido

```dart
class UserModel {
  // Dados Básicos (Obrigatórios)
  final String name;
  final DateTime birthDate;
  final Gender gender;
  final Country country;
  
  // Fatores Demográficos (Obrigatórios - Fase 2)
  final BrazilianState? state; // Nullable para compatibilidade
  final ZoneType? zone; // Nullable para compatibilidade
  
  // Fatores Socioeconômicos (Opcionais - Fase 3)
  final EducationLevel? educationLevel;
  final IncomeLevel? incomeLevel; // Opcional, sensível
  
  // Fatores de Saúde (Opcionais - Fase 4)
  final SmokingStatus? smokingStatus;
  final PhysicalActivityLevel? physicalActivity;
  final double? bmi; // Opcional (requer peso e altura)
  
  // Método de cálculo expandido
  int get lifeExpectancy {
    // Implementar cálculo em camadas
  }
}
```

### 6.2 Estrutura de Tabelas de Dados

```dart
// Tabela base por sexo e estado
class LifeExpectancyTable {
  static Map<Gender, Map<BrazilianState, int>> get baseExpectancy {
    return {
      Gender.male: {
        BrazilianState.acre: 72,
        BrazilianState.alagoas: 70,
        // ... todos os estados
      },
      Gender.female: {
        // ... similar
      },
    };
  }
  
  // Ajustes por fator
  static Map<EducationLevel, int> get educationAdjustments {
    return {
      EducationLevel.none: 0,
      EducationLevel.elementary: 2,
      EducationLevel.highSchool: 4,
      EducationLevel.college: 6,
      EducationLevel.postgraduate: 8,
    };
  }
  
  // ... outros ajustes
}
```

---

## 7. Considerações de Privacidade e UX

### 7.1 Dados Sensíveis

**Dados que podem ser sensíveis:**
- Renda (alto nível de sensibilidade)
- IMC/Peso/Altura (médio nível de sensibilidade)
- Raça/Etnia (alto nível de sensibilidade - LGPD)

**Recomendações:**
- Tornar campos sensíveis **opcionais**
- Explicar claramente o uso dos dados
- Permitir que usuário pule campos opcionais
- Oferecer cálculo básico mesmo sem dados opcionais

### 7.2 Experiência do Usuário

**Onboarding em Etapas:**
1. **Etapa 1 (Obrigatória):** Nome, Data de Nascimento, Sexo, Estado, Zona
2. **Etapa 2 (Opcional mas Recomendada):** Escolaridade
3. **Etapa 3 (Opcional):** Renda, Fatores de Saúde

**Permitir:**
- Pular etapas opcionais
- Editar dados depois nas configurações
- Ver impacto de cada fator no cálculo

---

## 8. Validação e Testes

### 8.1 Validação de Dados

**Checklist:**
- [ ] Todos os valores de expectativa de vida têm fonte oficial
- [ ] Datas das fontes estão documentadas
- [ ] Valores estão dentro de limites razoáveis (50-100 anos)
- [ ] Cálculo final é validado contra dados oficiais do IBGE

### 8.2 Testes de Cálculo

**Cenários de Teste:**
1. Perfil básico (apenas sexo) - deve retornar valor base
2. Perfil completo (todos os fatores) - deve retornar valor ajustado
3. Perfil com fatores extremos - deve respeitar limites (50-100)
4. Comparação com dados oficiais do IBGE para perfis similares

---

## 9. Próximos Passos

### 9.1 Imediato (Esta Semana)

1. ✅ Verificar dados oficiais mais recentes do IBGE
2. ✅ Atualizar constantes de expectativa de vida
3. ✅ Documentar fontes e datas dos dados

### 9.2 Curto Prazo (Próximas 2-4 Semanas)

1. Implementar Fase 2 (Estado/Região, Zona)
2. Coletar dados oficiais do IBGE por estado
3. Criar estrutura de dados para tabelas

### 9.3 Médio Prazo (Próximos 1-2 Meses)

1. Implementar Fase 3 (Escolaridade)
2. Coletar dados sobre correlação educação/expectativa de vida
3. Testar e validar cálculos

### 9.4 Longo Prazo (Futuro)

1. Implementar Fase 4 (Fatores de Saúde)
2. Considerar integração com APIs de saúde (se disponíveis)
3. Implementar recálculo dinâmico

---

## 10. Referências e Fontes

### 10.1 Fontes Oficiais Brasileiras

- **IBGE - Tábuas de Mortalidade:** `https://www.ibge.gov.br/estatisticas/sociais/populacao/9126-tabuas-completas-de-mortalidade.html`
- **IBGE - Síntese de Indicadores Sociais:** `https://www.ibge.gov.br/estatisticas/sociais/saude.html`
- **Ministério da Saúde - Vigitel:** `https://www.gov.br/saude/pt-br/assuntos/saude-de-a-z/v/vigitel`

### 10.2 Fontes Internacionais

- **OMS - Global Health Observatory:** `https://www.who.int/data/gho`
- **World Bank - World Development Indicators:** `https://data.worldbank.org/indicator/SP.DYN.LE00.IN`

### 10.3 Estudos e Pesquisas

- [Adicionar estudos científicos relevantes quando encontrados]
- [Adicionar papers sobre correlação entre fatores e expectativa de vida]

---

## 11. Notas Importantes

### 11.1 Limitações do Modelo

- **Não é uma previsão médica:** O cálculo é baseado em médias estatísticas, não em diagnóstico individual
- **Fatores não considerados:** Genética, histórico familiar, condições médicas pré-existentes
- **Variações individuais:** Cada pessoa é única e pode ter expectativa diferente da média

### 11.2 Responsabilidade

- **Uso educativo/reflexivo:** O app deve ser usado para reflexão sobre o tempo, não como ferramenta médica
- **Avisos legais:** Considerar adicionar disclaimer sobre limitações do cálculo

### 11.3 Atualização de Dados

- **Frequência:** Dados devem ser atualizados anualmente (quando IBGE publica novas tábuas)
- **Versionamento:** Manter histórico de versões dos dados
- **Notificações:** Informar usuários quando novos dados estiverem disponíveis

---

**Documento criado em:** [Data atual]
**Última atualização:** [Data atual]
**Versão:** 1.0.0
**Autor:** Equipe de Desenvolvimento

