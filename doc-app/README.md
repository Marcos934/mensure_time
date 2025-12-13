# Mensure o Tempo

Uma aplicação Flutter de visualização temporal que utiliza a metáfora de "fluidos" para representar a passagem da vida.

## 📱 Sobre o Projeto

O **Mensure o Tempo** oferece uma perspectiva visual, tangível e em tempo real do tempo vivido e do tempo restante, variando de uma visão microscópica (segundos) até uma visão macroscópica (vida inteira).

### Versão Atual: 1.0.0 (MVP/Core)

Esta versão foca no **Core Loop**: Entrada de dados iniciais e visualização do Grid Líquido com zoom semântico.

## ✨ Funcionalidades

- ✅ Onboarding com coleta de dados (Nome, Data de Nascimento, Sexo, Naturalidade)
- ✅ Cálculo de expectativa de vida baseado em dados do IBGE
- 🚧 Grid Líquido com navegação por zoom (6 níveis: Segundos → Anos)
- 🚧 Física do Líquido com animação de ondas
- 🚧 Visualização em tempo real da passagem do tempo

## 🎨 Design

- **Tema:** Dark Mode (Azul Meia-Noite)
- **Cores:** Ciano Neon, Azul Elétrico, Dourado
- **Performance:** 60 FPS usando CustomPainter

## 🛠️ Stack Tecnológico

- **Framework:** Flutter 3.0+
- **Linguagem:** Dart
- **Gerenciamento de Estado:** Riverpod
- **Armazenamento Local:** SharedPreferences
- **Plataformas:** Android & iOS

## 📋 Pré-requisitos

- Flutter SDK 3.0.0 ou superior
- Dart SDK 3.0.0 ou superior

## 🚀 Como Executar

1. Clone o repositório
2. Instale as dependências:
   ```bash
   flutter pub get
   ```
3. Execute o aplicativo:
   ```bash
   flutter run
   ```

## 📂 Estrutura do Projeto

```
lib/
├── core/
│   ├── constants/      # Constantes do sistema
│   ├── theme/          # Tema e estilos
│   └── utils/          # Utilitários
├── features/
│   ├── onboarding/     # Funcionalidade de onboarding
│   │   ├── data/       # Modelos e repositórios
│   │   └── presentation/  # UI e widgets
│   └── grid/           # Grid líquido principal
│       ├── data/
│       └── presentation/
└── main.dart           # Ponto de entrada
```

## 📖 Documentação

Esta pasta contém toda a documentação do projeto:

- [PRD (Product Requirements Document)](prd.md) - Especificações completas do produto
- [Planejamento de Funcionalidades v1.0.0](planejamento_funcionalidades_v1.0.0.md) - Roadmap detalhado de implementação

## 📝 Roadmap v1.0.0

- [x] **Fase 1:** Setup & Onboarding
- [ ] **Fase 2:** Motor Gráfico (CustomPainter)
- [ ] **Fase 3:** Grid & Zoom
- [ ] **Fase 4:** Integração e Polimento

## 📄 Licença

Este projeto é para uso pessoal e educacional.

