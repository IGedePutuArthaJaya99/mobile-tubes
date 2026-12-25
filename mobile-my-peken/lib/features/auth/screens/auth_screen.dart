import 'package:flutter/material.dart';
import '../../../app/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialRegister = false});

  final bool initialRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _identifierCtrl = TextEditingController();
  late bool _isRegister = widget.initialRegister;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    super.dispose();
  }

  bool get _isFilled => _identifierCtrl.text.trim().isNotEmpty;

  void _handleSubmit() {
    if (!_isFilled) return;
    if (_isRegister) {
      setState(() => _isRegister = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun terdaftar. Silakan masuk dengan nomor HP atau email kamu.'),
          backgroundColor: AppColors.brand,
        ),
      );
      return;
    }
    AppScope.of(context).auth.login(_identifierCtrl.text);
    Navigator.pop(context, true);
  }

  void _handleGoogleAuth() {
    AppScope.of(context).auth.login('budi.santoso@gmail.com');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
              const SizedBox(height: 28),
              AppCard(
                padding: const EdgeInsets.all(22),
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
                          onPressed: () => setState(() => _isRegister = !_isRegister),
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
                    TextField(
                      controller: _identifierCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(hintText: 'Nomor HP atau Email'),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Contoh: 08123456789',
                      style: TextStyle(fontSize: 11, color: AppColors.gray),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Hubungi bantuan MyPeken melalui menu Chat.'),
                            ),
                          );
                        },
                        child: const Text(
                          'Butuh bantuan?',
                          style: TextStyle(fontSize: 12, color: AppColors.cta),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _isFilled ? _handleSubmit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cta,
                        disabledBackgroundColor: AppColors.lightGray,
                        disabledForegroundColor: AppColors.black,
                      ),
                      child: Text(_isRegister ? 'Daftar' : 'Selanjutnya'),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'atau masuk dengan',
                            style: TextStyle(fontSize: 11, color: AppColors.gray),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _handleGoogleAuth,
                      icon: Image.asset(
                        'assets/images/google.png',
                        width: 18,
                        height: 18,
                        errorBuilder: (_, _, _) => const Icon(Icons.g_mobiledata),
                      ),
                      label: const Text('Google'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                '© 2026, MyPeken | Pasar Digital Lokal Bali',
                style: TextStyle(fontSize: 12, color: AppColors.gray),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
