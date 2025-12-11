import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/enum_extensions.dart';
import '../../data/user_model.dart';
import '../../data/user_providers.dart';
import '../../../grid/presentation/pages/grid_page.dart';

/// Formulário de Onboarding
class OnboardingForm extends ConsumerStatefulWidget {
  const OnboardingForm({super.key});

  @override
  ConsumerState<OnboardingForm> createState() => _OnboardingFormState();
}

class _OnboardingFormState extends ConsumerState<OnboardingForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();

  Gender _selectedGender = Gender.male;
  Country _selectedCountry = Country.brazil;
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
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

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    final l10n = AppLocalizations.of(context);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.validationBirthDateRequired),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Feedback tátil
    HapticFeedback.mediumImpact();

    final user = UserModel(
      name: _nameController.text.trim(),
      birthDate: _selectedDate!,
      gender: _selectedGender,
      country: _selectedCountry,
    );

    try {
      await ref.read(userNotifierProvider.notifier).saveUser(user);

      if (mounted) {
        // Navega para a tela principal do Grid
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
            content: Text('${l10n.errorSavingData}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campo Nome
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.nameLabel,
                hintText: l10n.nameHint,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.validationNameRequired;
                }
                if (value.trim().length < 2) {
                  return l10n.validationNameTooShort;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Campo Data de Nascimento
            TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: l10n.birthDateLabel,
                hintText: l10n.birthDateHint,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
              validator: (value) {
                if (_selectedDate == null) {
                  return l10n.validationBirthDateRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Campo Sexo
            _buildGenderSelector(context, l10n),
            const SizedBox(height: 24),

            // Campo Naturalidade
            _buildCountrySelector(context, l10n),
            const SizedBox(height: 40),

            // Botão Continuar
            ElevatedButton(
              onPressed: _isLoading ? null : _submitForm,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    )
                  : Text(l10n.buttonStart),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderSelector(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.genderLabel,
          style: const TextStyle(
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
                          ? AppTheme.primaryColor.withOpacity(0.2)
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
                        gender.getDisplayName(context),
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
      ],
    );
  }

  Widget _buildCountrySelector(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.countryLabel,
          style: const TextStyle(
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
                child: Text(country.getDisplayName(context)),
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
      ],
    );
  }
}
