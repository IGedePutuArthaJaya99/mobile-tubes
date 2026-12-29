import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/auth_errors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialRegister = false});

  final bool initialRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  late bool _isRegister = widget.initialRegister;
  bool _hidePassword = true;
  bool _submitted = false;
  bool _loading = false;
  bool _googleLoading = false;
  String? _errorText;

  bool get _busy => _loading || _googleLoading;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    if (_busy) return;
    _formKey.currentState?.reset();
    setState(() {
      _isRegister = !_isRegister;
      _submitted = false;
      _errorText = null;
    });
  }

  void _clearError(String _) {
    if (_errorText != null) setState(() => _errorText = null);
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _googleLoading = false;
      _errorText = message;
    });
  }

  Future<void> _handleSubmit() async {
    if (_busy) return;
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final app = AppScope.of(context);
    setState(() {
      _loading = true;
      _errorText = null;
    });

    try {
      if (_isRegister) {
        final err = await app.auth.registerAsync(
          username: _usernameCtrl.text,
          phone: _phoneCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
        if (!mounted) return;
        if (err != null) {
          _showError(err);
          return;
        }
        _phoneCtrl.clear();
        _passwordCtrl.clear();
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Akun berhasil dibuat. Selamat datang di MyPeken!'),
              backgroundColor: AppColors.brand,
            ),
          );
        Navigator.pop(context, true);
        return;
      }

      final err = await app.auth.loginAsync(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      if (err != null) {
        _showError(err);
        return;
      }
      Navigator.pop(context, true);
    } catch (e) {
      _showError(authErrorMessage(e));
    }
  }

  Future<void> _handleGoogle() async {
    if (_busy) return;
    setState(() {
      _googleLoading = true;
      _errorText = null;
    });
    try {
      final res = await AppScope.of(context).auth.signInWithGoogleAsync();
      if (!mounted) return;
      if (res.cancelled) {
        setState(() => _googleLoading = false);
        return;
      }
      if (res.error != null) {
        _showError(res.error!);
        return;
      }
      Navigator.pop(context, true);
    } catch (e) {
      _showError(authErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              children: [
                const Text(
                  'MyPeken',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brand,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 24),
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: _isRegister ? 'Daftar Sekarang' : 'Masuk ke ',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black,
                              ),
                              children: _isRegister
                                  ? const []
                                  : const [
                                      TextSpan(
                                        text: 'MyPeken',
                                        style: TextStyle(color: AppColors.brand),
                                      ),
                                    ],
                            ),
                          ),
                          TextButton(
                            onPressed: _busy ? null : _toggleMode,
                            child: Text(
                              _isRegister ? 'Masuk' : 'Daftar',
                              style: const TextStyle(
                                color: AppColors.cta,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_errorText != null) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.highlight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.highlight.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _errorText!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.highlight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_isRegister) ...[
                        LabeledField(
                          label: 'Username *',
                          controller: _usernameCtrl,
                          hint: 'Contoh: budi_santoso',
                          onChanged: _clearError,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Belum diisi.';
                            if (!isValidUsername(v)) {
                              return 'Username 3-20 karakter (huruf, angka, atau _).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        LabeledField(
                          label: 'Nomor Telepon *',
                          controller: _phoneCtrl,
                          hint: '081234567890',
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(13),
                          ],
                          onChanged: _clearError,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Belum diisi.';
                            if (!isValidIndoPhone(v)) {
                              return 'Wajib awalan 08 dan 10-13 digit angka.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      LabeledField(
                        label: 'Email *',
                        controller: _emailCtrl,
                        hint: 'nama@email.com',
                        keyboardType: TextInputType.emailAddress,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        onChanged: _clearError,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Belum diisi.';
                          if (!isValidEmail(v)) return 'Format email tidak valid.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      LabeledField(
                        label: 'Password *',
                        controller: _passwordCtrl,
                        hint: 'Minimal 6 karakter',
                        obscureText: _hidePassword,
                        onChanged: _clearError,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _hidePassword = !_hidePassword),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Belum diisi.';
                          if (_isRegister && v.length < 6) {
                            return 'Password minimal 6 karakter.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: _busy ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.cta,
                          foregroundColor: AppColors.black,
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_isRegister ? 'Daftar' : 'Masuk'),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'atau',
                              style: TextStyle(fontSize: 12, color: AppColors.gray),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _handleGoogle,
                        icon: _googleLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  'G',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4285F4),
                                  ),
                                ),
                              ),
                        label: const Text('Lanjutkan dengan Google'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.black,
                          side: const BorderSide(color: AppColors.lightGray),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gunakan akun Google yang sudah masuk di browser atau perangkatmu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppColors.gray),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '© 2026, MyPeken | Pasar Digital Lokal Bali',
                  style: TextStyle(fontSize: 12, color: AppColors.gray),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
