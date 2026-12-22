import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:projet_flutter/features/auth/data/auth_repository.dart';
import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/auth/widgets/auth_header.dart';
import 'package:projet_flutter/features/auth/screens/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  static const routeName = '/inscription';

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const _vehicleTypes = [
    'Citadine',
    'Berline',
    'SUV',
    'Break',
    'Utilitaire',
    'Moto',
  ];

  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _brandController = TextEditingController();
  final _mileageController = TextEditingController();
  final _yearController = TextEditingController();
  String? _vehicleType;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _brandController.dispose();
    _mileageController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final outcome = await (await Auth.repository).signUp(
      lastName: _lastNameController.text,
      firstName: _firstNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      vehicleType: _vehicleType!,
      vehicleBrand: _brandController.text,
      vehicleYear: int.parse(_yearController.text.trim()),
      mileage: int.parse(_mileageController.text.trim()),
    );
    if (!mounted) {
      return;
    }
    if (outcome is AuthDenied) {
      setState(() {
        _submitting = false;
        _error = outcome.message;
      });
      return;
    }
    final email = _emailController.text.trim();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(email);
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      LoginScreen.routeName,
      (route) => false,
      arguments: email,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AuthHeader(
              title: 'Inscription',
              subtitle: 'Créez votre compte et ajoutez votre véhicule',
              leading: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1414325F),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _SectionLabel(
                            icon: Icons.person_outline_rounded,
                            label: 'Compte',
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-nom'),
                            controller: _lastNameController,
                            label: 'Nom',
                            hint: 'Votre nom',
                            icon: Icons.badge_outlined,
                            textInputAction: TextInputAction.next,
                            validator: _requiredName,
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-prenom'),
                            controller: _firstNameController,
                            label: 'Prénom',
                            hint: 'Votre prénom',
                            icon: Icons.person_outline_rounded,
                            textInputAction: TextInputAction.next,
                            validator: _requiredName,
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-email'),
                            controller: _emailController,
                            label: 'Email',
                            hint: 'nom@email.com',
                            icon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (!RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(email)) {
                                return 'Entrez une adresse email valide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-password'),
                            controller: _passwordController,
                            label: 'Mot de passe',
                            hint: '6 caractères minimum',
                            icon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            suffix: IconButton(
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.muted,
                              ),
                            ),
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return 'Le mot de passe doit contenir au moins 6 caractères.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          const _SectionLabel(
                            icon: Icons.directions_car_outlined,
                            label: 'Véhicule',
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: const Key('signup-type'),
                            isExpanded: true,
                            initialValue: _vehicleType,
                            decoration: _dropdownDecoration(
                              label: 'Type de véhicule',
                              icon: Icons.category_outlined,
                            ),
                            hint: const Text('Choisir un type'),
                            items: [
                              for (final type in _vehicleTypes)
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _vehicleType = value),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Choisissez un type de véhicule.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-marque'),
                            controller: _brandController,
                            label: 'Marque du véhicule',
                            hint: 'Ex. Peugeot, Renault, Toyota',
                            icon: Icons.directions_car_outlined,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if ((value ?? '').trim().length < 2) {
                                return 'Indiquez la marque du véhicule.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-km'),
                            controller: _mileageController,
                            label: 'Kilométrage',
                            hint: 'Ex. 45000',
                            icon: Icons.speed_rounded,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            suffix: const Padding(
                              padding: EdgeInsets.only(right: 14),
                              child: Text(
                                'km',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final mileage = int.tryParse(
                                (value ?? '').trim(),
                              );
                              if (mileage == null || mileage < 0) {
                                return 'Indiquez un kilométrage valide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            fieldKey: const Key('signup-annee'),
                            controller: _yearController,
                            label: 'Année du véhicule',
                            hint: 'Ex. 2018',
                            icon: Icons.calendar_today_outlined,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              final year = int.tryParse((value ?? '').trim());
                              final maxYear = DateTime.now().year;
                              if (year == null ||
                                  year < 1950 ||
                                  year > maxYear) {
                                return 'Indiquez une année entre 1950 et $maxYear.';
                              }
                              return null;
                            },
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.red,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          PrimaryButton(
                            label: _submitting
                                ? 'Création...'
                                : 'Créer mon compte',
                            onPressed: _submitting ? null : _signup,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Déjà un compte ?',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Se connecter'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _requiredName(String? value) {
    if ((value ?? '').trim().length < 2) {
      return 'Ce champ doit contenir au moins 2 caractères.';
    }
    return null;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.blue, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

InputDecoration _dropdownDecoration({
  required String label,
  required IconData icon,
}) {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide(color: Color(0xFFE1EAF3)),
  );
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: AppColors.blue),
    filled: true,
    fillColor: const Color(0xFFF8FBFE),
    labelStyle: const TextStyle(color: AppColors.muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border,
    enabledBorder: border,
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.blue, width: 1.6),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.red),
    ),
  );
}
