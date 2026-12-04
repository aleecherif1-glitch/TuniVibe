import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.appState, required this.signUp, super.key});

  final TuniVibeState appState;
  final bool signUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final success = widget.signUp
        ? await widget.appState.signUp(
            name: _nameController.text.trim(),
            email: email,
            password: _passwordController.text,
          )
        : await widget.appState.signIn(
            email: email,
            password: _passwordController.text,
          );
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.signUp
                ? context.tr('accountExists')
                : context.tr('wrongCredentials'),
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.signUp
              ? context.tr('accountCreated')
              : context.tr('loginSuccess'),
        ),
      ),
    );
  }

  void _forgotPassword() {
    final email = _emailController.text.trim();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          email.isEmpty
              ? context.tr('resetPasswordHint')
              : context.tr('resetEmailSent').replaceAll('{email}', email),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSignUp = widget.signUp;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 57,
                  height: 57,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F3EC),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: Color(0xFFB83A2D),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  isSignUp ? context.tr('joinUs') : context.tr('welcomeBack'),
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  isSignUp ? context.tr('signupText') : context.tr('loginText'),
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 27),
                if (isSignUp) ...[
                  _FormLabel(label: context.tr('fullName')),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration(
                      hint: context.tr('enterName'),
                      icon: Icons.person_outline_rounded,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? context.tr('enterName')
                        : null,
                  ),
                  const SizedBox(height: 17),
                ],
                _FormLabel(label: context.tr('email')),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(
                    hint: 'vous@exemple.com',
                    icon: Icons.mail_outline_rounded,
                  ),
                  validator: (value) =>
                      value == null ||
                          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())
                      ? context.tr('invalidEmail')
                      : null,
                ),
                const SizedBox(height: 17),
                _FormLabel(label: context.tr('password')),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration:
                      _inputDecoration(
                        hint: context.tr('passwordHint'),
                        icon: Icons.lock_outline_rounded,
                      ).copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                  validator: (value) => value == null || value.length < 6
                      ? context.tr('passwordShort')
                      : null,
                ),
                if (isSignUp) ...[
                  const SizedBox(height: 17),
                  _FormLabel(label: context.tr('confirmPassword')),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: _obscurePassword,
                    decoration: _inputDecoration(
                      hint: context.tr('confirmPassword'),
                      icon: Icons.lock_reset_rounded,
                    ),
                    validator: (value) => value != _passwordController.text
                        ? context.tr('passwordMismatch')
                        : null,
                  ),
                ],
                if (!isSignUp)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _forgotPassword,
                      child: Text(context.tr('forgotPassword')),
                    ),
                  )
                else
                  const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB83A2D),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      isSignUp
                          ? context.tr('createMyAccount')
                          : context.tr('loginAction'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: Text(
                    context.tr('demoNoDataSent'),
                    style: TextStyle(
                      color: const Color(0xFF1F2937).withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        isSignUp
                            ? context.tr('alreadyHaveAccount')
                            : context.tr('newToApp'),
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 13,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => AuthScreen(
                              appState: widget.appState,
                              signUp: !isSignUp,
                            ),
                          ),
                        ),
                        child: Text(
                          isSignUp
                              ? context.tr('signIn')
                              : context.tr('createAccount'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      errorMaxLines: 2,
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
