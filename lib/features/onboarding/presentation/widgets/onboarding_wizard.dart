import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../grid/presentation/pages/grid_page.dart';
import '../../data/user_model.dart';
import '../../data/user_providers.dart';

/// Wizard multi-step para onboarding
class OnboardingWizard extends ConsumerStatefulWidget {
  const OnboardingWizard({super.key});

  @override
  ConsumerState<OnboardingWizard> createState() => _OnboardingWizardState();
}

class _OnboardingWizardState extends ConsumerState<OnboardingWizard> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Dados do formulário
  String _name = '';
  DateTime? _birthDate;
  Gender _gender = Gender.male;
  Country _country = Country.brazil;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      HapticFeedback.mediumImpact();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      HapticFeedback.lightImpact();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    if (_birthDate == null) return;

    HapticFeedback.mediumImpact();

    final user = UserModel(
      name: _name,
      birthDate: _birthDate!,
      gender: _gender,
      country: _country,
    );

    try {
      await ref.read(userNotifierProvider.notifier).saveUser(user);

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const GridPage(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar dados: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Indicador de progresso
        _buildProgressIndicator(),
        const SizedBox(height: 24),

        // PageView com as etapas
        Expanded(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                _currentStep = index;
              });
            },
            children: [
              _WelcomeStep(onNext: _nextStep),
              _PersonalDataStep(
                initialName: _name,
                initialBirthDate: _birthDate,
                onNext: (name, birthDate) {
                  setState(() {
                    _name = name;
                    _birthDate = birthDate;
                  });
                  _nextStep();
                },
                onBack: _previousStep,
              ),
              _DemographicDataStep(
                initialGender: _gender,
                initialCountry: _country,
                onNext: (gender, country) {
                  setState(() {
                    _gender = gender;
                    _country = country;
                  });
                  _nextStep();
                },
                onBack: _previousStep,
              ),
              _PreviewStep(
                name: _name,
                birthDate: _birthDate,
                gender: _gender,
                country: _country,
                onComplete: _completeOnboarding,
                onBack: _previousStep,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.primaryColor
                    : AppTheme.gridBorderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Etapa 1: Boas-vindas
class _WelcomeStep extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomeStep({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // Animação de líquido (ícone placeholder por enquanto)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                  ),
                  child: const Icon(
                    Icons.water_drop_outlined,
                    size: 60,
                    color: AppTheme.primaryColor,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 40),

          // Título
          const Text(
            'Bem-vindo ao\nMensure o Tempo',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),

          // Subtítulo
          Text(
            'Visualize sua vida em tempo real\natravés de uma grade líquida',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textSecondaryColor.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),

          const Spacer(),

          // Botão Começar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              child: const Text('Começar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etapa 2: Dados Pessoais
class _PersonalDataStep extends StatefulWidget {
  final String initialName;
  final DateTime? initialBirthDate;
  final Function(String name, DateTime birthDate) onNext;
  final VoidCallback onBack;

  const _PersonalDataStep({
    required this.initialName,
    required this.initialBirthDate,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<_PersonalDataStep> createState() => _PersonalDataStepState();
}

class _PersonalDataStepState extends State<_PersonalDataStep> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dateController;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedDate = widget.initialBirthDate;
    _dateController = TextEditingController(
      text: _selectedDate != null
          ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
          : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.black,
              surface: AppTheme.gridEmptyColor,
              onSurface: AppTheme.textPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  void _handleNext() {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      widget.onNext(_nameController.text.trim(), _selectedDate!);
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione sua data de nascimento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Título da etapa
            const Text(
              'Dados Pessoais',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Precisamos de algumas informações básicas',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 32),

            // Campo Nome
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Digite seu nome',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nome é obrigatório';
                }
                if (value.trim().length < 2) {
                  return 'Nome muito curto';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Campo Data de Nascimento
            TextFormField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Data de Nascimento',
                hintText: 'DD/MM/AAAA',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
              validator: (value) {
                if (_selectedDate == null) {
                  return 'Data de nascimento é obrigatória';
                }
                return null;
              },
            ),

            const Spacer(),

            // Botões de navegação
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onBack,
                    child: const Text('Voltar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _handleNext,
                    child: const Text('Continuar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Etapa 3: Dados Demográficos
class _DemographicDataStep extends StatefulWidget {
  final Gender initialGender;
  final Country initialCountry;
  final Function(Gender gender, Country country) onNext;
  final VoidCallback onBack;

  const _DemographicDataStep({
    required this.initialGender,
    required this.initialCountry,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<_DemographicDataStep> createState() => _DemographicDataStepState();
}

class _DemographicDataStepState extends State<_DemographicDataStep> {
  late Gender _selectedGender;
  late Country _selectedCountry;

  @override
  void initState() {
    super.initState();
    _selectedGender = widget.initialGender;
    _selectedCountry = widget.initialCountry;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Título da etapa
          const Text(
            'Dados Demográficos',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Para cálculos mais precisos da expectativa de vida',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 32),

          // Seletor de Gênero
          const Text(
            'Sexo',
            style: TextStyle(
              color: AppTheme.textSecondaryColor,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: Gender.values.map((gender) {
              final isSelected = _selectedGender == gender;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedGender = gender;
                      });
                      HapticFeedback.selectionClick();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withValues(alpha: 0.2)
                            : AppTheme.gridEmptyColor,
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.gridBorderColor,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          gender == Gender.male ? 'Masculino' : 'Feminino',
                          style: TextStyle(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondaryColor,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Seletor de País
          const Text(
            'Naturalidade',
            style: TextStyle(
              color: AppTheme.textSecondaryColor,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.gridEmptyColor,
              border: Border.all(color: AppTheme.gridBorderColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<Country>(
              value: _selectedCountry,
              isExpanded: true,
              underline: const SizedBox(),
              dropdownColor: AppTheme.gridEmptyColor,
              icon: const Icon(Icons.arrow_drop_down),
              items: Country.values.map((country) {
                return DropdownMenuItem<Country>(
                  value: country,
                  child: Text(country == Country.brazil ? 'Brasil' : 'Outro'),
                );
              }).toList(),
              onChanged: (Country? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedCountry = newValue;
                  });
                  HapticFeedback.selectionClick();
                }
              },
            ),
          ),

          const Spacer(),

          // Botões de navegação
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  child: const Text('Voltar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onNext(_selectedGender, _selectedCountry);
                  },
                  child: const Text('Continuar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Etapa 4: Preview
class _PreviewStep extends StatelessWidget {
  final String name;
  final DateTime? birthDate;
  final Gender gender;
  final Country country;
  final VoidCallback onComplete;
  final VoidCallback onBack;

  const _PreviewStep({
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.country,
    required this.onComplete,
    required this.onBack,
  });

  int _calculateAge() {
    if (birthDate == null) return 0;
    final today = DateTime.now();
    int age = today.year - birthDate!.year;
    if (today.month < birthDate!.month ||
        (today.month == birthDate!.month && today.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Título da etapa
          const Text(
            'Tudo pronto!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Confirme seus dados antes de continuar',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 32),

          // Card com resumo
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.gridEmptyColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.gridBorderColor),
            ),
            child: Column(
              children: [
                _buildInfoRow(Icons.person_outline, 'Nome', name),
                const SizedBox(height: 16),
                _buildInfoRow(
                  Icons.cake_outlined,
                  'Idade',
                  '${_calculateAge()} anos',
                ),
                const SizedBox(height: 16),
                _buildInfoRow(
                  Icons.wc_outlined,
                  'Sexo',
                  gender == Gender.male ? 'Masculino' : 'Feminino',
                ),
                const SizedBox(height: 16),
                _buildInfoRow(
                  Icons.public_outlined,
                  'Naturalidade',
                  country == Country.brazil ? 'Brasil' : 'Outro',
                ),
              ],
            ),
          ),

          const Spacer(),

          // Texto de motivação
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Prepare-se para uma nova perspectiva sobre o tempo',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondaryColor.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Botões de navegação
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onBack,
                  child: const Text('Voltar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onComplete,
                  child: const Text('Começar Jornada'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
