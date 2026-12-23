
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../shared/providers/user_provider.dart';
import '../../shared/widgets/fien_logo.dart';
import '../../shared/widgets/governorate_field.dart';
import 'auth_provider.dart';
import '../chat/chat_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _loginController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();

  DateTime? _dateOfBirth;
  String? _governorate;
  bool _isRegister = false;
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _loginController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repository = ref.read(authRepositoryProvider);

      if (_isRegister) {
        await repository.register(
          userName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          phoneNum: _phoneController.text,
          dateOfBirth: _dateOfBirth!.toIso8601String().split('T').first,
          governorate: _governorate!,
        );

        if (!mounted) return;

        setState(() {
          _isRegister = false;
          _loginController.text = _emailController.text.trim().isNotEmpty
              ? _emailController.text.trim()
              : _phoneController.text.trim();
          _passwordController.clear();
          _error = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully. Please log in.'),
          ),
        );
      } else {
        await repository.login(
          login: _loginController.text,
          password: _passwordController.text,
        );

        final profile = await repository.me();

        // debugPrint('PROFILE RESPONSE: $profile');

        final userId = (profile['userId'] as num?)?.toInt();

        // debugPrint('CURRENT CHAT USER ID: $userId');

        final userName = profile['userName']?.toString();

        if (!mounted) return;

        if (userId == null) {
          throw Exception('User ID was not returned by the server.');
        }

        ref.read(currentChatUserIdProvider.notifier).state = userId;

        if (userName != null && userName.trim().isNotEmpty) {
          ref.read(userNameProvider.notifier).updateName(userName);
        }

        context.go('/home');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            (e is ApiException ? e.message : null) ??
            e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    // The server accepts users from the age of 16.
    final latest = DateTime(now.year - 16, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: latest,
      initialDatePickerMode: DatePickerMode.year,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Date of birth',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _dateOfBirth = picked;
      _dobController.text =
          '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/'
          '${picked.year}';
    });
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static const _passwordRule =
      'At least 8 characters, with letters, numbers and symbols (like @ # !)';

  // The same rule as the server. Older passwords still work for login.
  bool _isStrongPassword(String value) =>
      value.length >= 8 &&
      RegExp(r'\p{L}', unicode: true).hasMatch(value) &&
      RegExp(r'\p{Nd}', unicode: true).hasMatch(value) &&
      RegExp(r'[^\p{L}\p{Nd}\s]', unicode: true).hasMatch(value);

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();

    if (email.isEmpty) {
      return _phoneController.text.trim().isEmpty
          ? 'Enter an email or a phone number'
          : null;
    }
    return email.contains('@') ? null : 'Enter a valid email';
  }

  // The server checks the exact format.
  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();

    if (phone.isEmpty) {
      return _emailController.text.trim().isEmpty
          ? 'Enter an email or a phone number'
          : null;
    }
    return RegExp(r'^[+\d\s().-]{8,20}$').hasMatch(phone)
        ? null
        : 'Enter a valid phone number';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: FienLogo()),
                    const SizedBox(height: 16),
                    Text(
                      _isRegister
                          ? 'Create your F!en account'
                          : 'Welcome to F!en',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegister
                          ? 'Fill in your information to get started'
                          : 'Sign in to continue',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),

                    if (_isRegister) ...[
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          border: OutlineInputBorder(),
                        ),
                        validator: _required,
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (_isRegister) ...[
                      const Text(
                        'Enter an email, a phone number, or both. '
                        'You can log in with either one.',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('register-email'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('register-phone'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          hintText: '01012345678',
                          border: OutlineInputBorder(),
                        ),
                        validator: _validatePhone,
                      ),
                    ] else
                      TextFormField(
                        key: const ValueKey('login'),
                        controller: _loginController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email or phone number',
                          border: OutlineInputBorder(),
                        ),
                        validator: _required,
                      ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: _isRegister ? _passwordRule : null,
                        helperMaxLines: 2,
                        errorMaxLines: 2,
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        if (_isRegister && !_isStrongPassword(value)) {
                          return _passwordRule;
                        }
                        return null;
                      },
                    ),

                    if (_isRegister) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('date-of-birth'),
                        controller: _dobController,
                        readOnly: true,
                        onTap: _pickDateOfBirth,
                        decoration: const InputDecoration(
                          labelText: 'Date of birth',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (_) => _dateOfBirth == null
                            ? 'Choose your date of birth'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      GovernorateField(
                        value: _governorate,
                        required: true,
                        onChanged: (value) =>
                            setState(() => _governorate = value),
                      ),
                    ],

                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isRegister ? 'Create Account' : 'Login',
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => setState(() {
                                _isRegister = !_isRegister;
                                _error = null;
                              }),
                      child: Text(
                        _isRegister
                            ? 'Already have an account? Login'
                            : "Don't have an account? Register",
                      ),
                    ),
                    if (!_isRegister) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loading
                            ? null
                            : () => context.push('/admin/login'),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                        ),
                        label: const Text('Admin Portal'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
