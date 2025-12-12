import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/feature_flags.dart';
import 'color_settings_provider.dart';

/// Página de configuração de cores (apenas Debug Mode)
class ColorSettingsPage extends ConsumerWidget {
  const ColorSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Verificar se está em modo debug
    if (!FeatureFlags.debugMode) {
      return Scaffold(
        appBar: AppBar(title: const Text('Configurações de Cores')),
        body: const Center(
          child: Text('Disponível apenas em modo Debug'),
        ),
      );
    }

    final colorSettings = ref.watch(colorSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎨 Configuração de Cores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Resetar para padrão',
            onPressed: () {
              ref.read(colorSettingsProvider.notifier).resetToDefault();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cores resetadas para padrão'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Explicação sobre psicologia das cores
          _buildPsychologyCard(context),
          const SizedBox(height: 24),

          // Cor do Passado
          _buildColorSection(
            context: context,
            ref: ref,
            title: '🕰️ Cor do Passado',
            description:
                'Representa: Sabedoria, memórias, reflexão, espiritualidade',
            currentColor: colorSettings.liquidPastColor,
            onColorChanged: (color) {
              ref.read(colorSettingsProvider.notifier).updatePastColor(color);
            },
          ),

          const SizedBox(height: 24),

          // Cor do Presente
          _buildColorSection(
            context: context,
            ref: ref,
            title: '⚡ Cor do Presente',
            description:
                'Representa: Clareza, consciência presente, fluxo, energia vital',
            currentColor: colorSettings.liquidPresentColor,
            onColorChanged: (color) {
              ref
                  .read(colorSettingsProvider.notifier)
                  .updatePresentColor(color);
            },
          ),

          const SizedBox(height: 24),

          // Preview
          _buildPreviewCard(context, colorSettings),
        ],
      ),
    );
  }

  Widget _buildPsychologyCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Psicologia das Cores',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'As cores padrão foram escolhidas com base em estudos de psicologia:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Passado (Violeta): Sabedoria, profundidade, memórias\n'
              '• Presente (Ciano): Clareza, energia, momento atual',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSection({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String description,
    required Color currentColor,
    required Function(Color) onColorChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 16),
            ColorPicker(
              color: currentColor,
              onColorChanged: onColorChanged,
              width: 40,
              height: 40,
              borderRadius: 8,
              spacing: 5,
              runSpacing: 5,
              wheelDiameter: 200,
              heading: Text(
                'Escolha a cor',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subheading: Text(
                'Selecione o tom',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: false,
                ColorPickerType.bw: false,
                ColorPickerType.custom: false,
                ColorPickerType.wheel: true,
              },
            ),
            const SizedBox(height: 8),
            Text(
              'HEX: ${currentColor.hex}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context, colorSettings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '👁️ Preview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colorSettings.liquidPastColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Passado', style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colorSettings.liquidPresentColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Presente', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
