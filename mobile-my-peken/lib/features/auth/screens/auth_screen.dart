import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/app_scope.dart';
import '../../../core/theme/app_theme.dart';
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
  final _passwordCtrl = TextEditingController();
  late bool _isRegister = widget.initialRegister;
  bool _hidePassword = true;
  bool _submitted = false;
  bool _loading = false;
  String? _errorText;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    if (_loading) return;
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

  Future<void> _handleSubmit() async {
    if (_loading) return;
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final app = AppScope.of(context);
    setState(() {
      _loading = true;
      _errorText = null;
    });

    if (_isRegister) {
      final err = await app.auth.registerAsync(
        username: _usernameCtrl.text,
        phone: _phoneCtrl.text,
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _loading = false;
          _errorText = err;
        });
        return;
      }
      _phoneCtrl.clear();
      _passwordCtrl.clear();
      setState(() {
        _loading = false;
        _isRegister = false;
        _submitted = false;
        _errorText = null;
      });
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Akun terdaftar sebagai Pembeli. Silakan masuk dengan username & password kamu.'),
            backgroundColor: AppColors.brand,
          ),
        );
      return;
    }

    final err = await app.auth.loginAsync(
      username: _usernameCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _errorText = err;
      });
      return;
    }
    app.kyc.bindUser(app.auth.userId);
    app.cart.bindUser(app.auth.userId);
    app.address.bindUser(app.auth.userId);
    Navigator.pop(context, true);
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
                            onPressed: _toggleMode,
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
                            border: Border.all(color: AppColors.highlight.withValues(alpha: 0.4)),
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
                      LabeledField(
                        label: 'Username *',
                        controller: _usernameCtrl,
                        hint: 'Contoh: budi_santoso',
                        onChanged: _clearError,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Belum diisi.';
                          if (_isRegister && !isValidUsername(v)) {
                            return 'Username 3-20 karakter (huruf, angka, atau _).';
                          }
                          return null;
                        },
                      ),
                      if (_isRegister) ...[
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
                      ],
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
                          if (_isRegister && v.length < 6) return 'Password minimal 6 karakter.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: _loading ? null : _handleSubmit,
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
