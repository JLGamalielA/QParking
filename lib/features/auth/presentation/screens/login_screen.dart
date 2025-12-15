/**
 * Company: CETAM
 * Project: QParking
 * File: login_screen.dart
 * Created on: 15/11/2025
 * Created by: Daniel Yair Mendoza Alvarez
 * Approved by: Daniel Yair Mendoza Alvarez
 *
 * Changelog:
 * - ID: 1 | Modified on: 25/11/2025 |
 * Modified by: Gamaliel Alejandro Juarez |
 * Description: Adaptation to programming manual standards |
 * - ID: 2 | Modified on: 30/11/2025 |
 * Modified by: Carlos Adair Bautista Godinez |
 * Description: Standardization of icons |
 * - ID: 3 | Modified on: 13/12/2025 |
 * Modified by: Rodrigo Peña Vega |
 * Description: Changed 'Register' link color to dark emphasis (Tertiary) as requested. |
 */

library;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// Imports l10n
import '../../../../../l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/icons/app_icons.dart';

// NEW IMPORTS FOR FUNCTIONALITY (Corrected relative paths)
import '../../../../core/constants/constants_exports.dart';
import '../../business/auth_status_provider.dart';
import '../../data/services/auth_service.dart';

// State providers (Used by the UI structure)
final loginLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);
final obscurePasswordProvider = StateProvider.autoDispose<bool>((ref) => true);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Service instance for API calls and validation
  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // Helper to show centralized error snackbar
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: WHITE_COLOR)),
        backgroundColor: AppTheme.danger,
      ),
    );
  }

  Future<void> _onLogin() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Set loading state
    ref.read(loginLoadingProvider.notifier).state = true;

    try {
      // 1. SERVICE CALL (Simulating API)
      final authData = await _authService.login(email, password);

      // 2. HANDLE SUCCESS & REDIRECTION LOGIC

      // Check if it's the first login (API response dictates subscription necessity)
      final bool isFirstLogin = authData['is_first_login'] ?? true;

      // Update global login state
      ref.read(isLoggedInProvider.notifier).state = true;

      // Set mandatory subscription flag
      ref.read(needsSubscriptionSetupProvider.notifier).state = isFirstLogin;

      // Reset loading state. Navigation handled by GoRouter's redirect.
      if (!mounted) return;
      ref.read(loginLoadingProvider.notifier).state = false;

    } catch (e) {
      // 3. HANDLE FAILURE
      if (!mounted) return;
      ref.read(loginLoadingProvider.notifier).state = false;

      // --- CORRECCIÓN: USANDO STRINGS LITERALES PARA ERROR DE COMPILACIÓN ---
      final errorMessage = e.toString().contains('Network connection failed')
          ? 'Error de conexión. Intenta de nuevo.' // Reemplazado l10n.error_network_failed
          : e.toString().replaceFirst('Exception: ', 'Credenciales inválidas.'); // Reemplazado l10n.error_login_failed

      _showErrorSnackbar(errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(loginLoadingProvider);
    // Watch the password visibility state from the provider
    final isObscure = ref.watch(obscurePasswordProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Header ---
                  const Text(
                    'QParking',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.login_subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.gray600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- Email Input ---
                  SizedBox(
                    height: 60,
                    child: TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontSize: 16, color: AppTheme.gray900),
                      decoration: InputDecoration(
                        labelText: l10n.form_email_label,
                        prefixIcon: const AppIcon(name: AppIconName.email),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.error_required_field;
                        }
                        // Manual validation check for email format
                        if (!_authService.isValidEmail(value)) {
                          // --- CORRECCIÓN: USANDO STRING LITERAL ---
                          return 'El formato del correo electrónico no es válido.'; // Reemplazado l10n.error_invalid_email
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- Password Input (Functional) ---
                  SizedBox(
                    height: 60,
                    child: TextFormField(
                      controller: _passCtrl,
                      obscureText: isObscure,
                      style: const TextStyle(fontSize: 16, color: AppTheme.gray900),
                      decoration: InputDecoration(
                        labelText: l10n.form_password_label,
                        prefixIcon: const AppIcon(name: AppIconName.lock),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.error_required_field;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- Main Button ---
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _onLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(180, 52),
                      ),
                      icon: isLoading
                          ? const SizedBox.shrink()
                          : const AppIcon(
                        name: AppIconName.login,
                        color: AppTheme.white,
                      ),
                      label: isLoading
                          ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: AppTheme.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(l10n.action_login),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Register Link  ---
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.login_no_account,
                        style: const TextStyle(color: AppTheme.gray600, fontSize: 14),
                      ),
                      TextButton(
                        onPressed: () => context.push('/register'),
                        child: Text(
                          l10n.action_register,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.tertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}