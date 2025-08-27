import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:neverdone/provider/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:neverdone/config/api.dart';
import 'package:neverdone/screen/baseScreen.dart';
import 'package:neverdone/screen/change_password.dart';
import 'dart:convert';

class CustomToast {
  static void show({
    required BuildContext context,
    required String message,
    Color? backgroundColor,
    Color? textColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: textColor ?? colorScheme.onPrimary),
        ),
        backgroundColor: backgroundColor ?? colorScheme.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscureText = true;
  late AnimationController _visibilityController;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
    _visibilityController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
      if (!_obscureText) {
        _visibilityController.forward();
      } else {
        _visibilityController.reverse();
      }
    });
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _usernameController.text = prefs.getString('email') ?? prefs.getString('savedEmail') ?? '';
      _passwordController.text = prefs.getString('savedPassword') ?? '';
      _rememberMe = prefs.getBool('rememberMe') ?? false;
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiServices.login(
        _usernameController.text,
        _passwordController.text,
      );
      final statusCode = result["statusCode"];
      final data = result["body"];
      final message = data["message"] ?? "Something went wrong";
      final username = data["username"];
      final email = _usernameController.text;

      if (statusCode == 200) {
        if (data['authenticated'] == true) {
          CustomToast.show(
            context: context,
            message: message,
            backgroundColor: Theme.of(context).colorScheme.primary,
            textColor: Theme.of(context).colorScheme.onPrimary,
          );

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', data['token']);
          await prefs.setString('username', username);
          await prefs.setString('email', email);

          if (_rememberMe) {
            await prefs.setString('savedUsername', username);
            await prefs.setString('savedPassword', _passwordController.text);
            await prefs.setString('savedEmail', _usernameController.text);
            await prefs.setBool('rememberMe', true);
          } else {
            await prefs.remove('savedUsername');
            await prefs.remove('savedPassword');
            await prefs.remove('savedEmail');
            await prefs.remove('rememberMe');
          }

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BaseScreen(username: username),
              ),
            );
          }
        } else {
          setState(() => _errorMessage = message);
          CustomToast.show(
            context: context,
            message: message,
          );
        }
      } else {
        setState(() => _errorMessage = message);
        CustomToast.show(
          context: context,
          message: message,
        );
      }
    } catch (e) {
      const errorText = 'Connection error. Please try again.';
      setState(() => _errorMessage = errorText);
      CustomToast.show(
        context: context,
        message: errorText,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: Provider.of<ThemeProvider>(context).backgroundImage,
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surface.withOpacity(0.3),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withOpacity(0.2),
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
             padding: const EdgeInsets.all(12.0),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Task Tracker',
                        style: textTheme.headlineMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 40
                          
                        ),
                      ),
                      const SizedBox(height:50),
                      if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: colorScheme.error),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error, color: colorScheme.error),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_errorMessage != null) const SizedBox(height: 16),
                      SizedBox(
                        width: 600,
                        child: TextFormField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                            prefixIcon: Icon(
                              Icons.email,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: colorScheme.outlineVariant),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: colorScheme.primary, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                          ),
                          style: TextStyle(color: colorScheme.onSurface),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height:24),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscureText,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                          prefixIcon: Icon(
                            Icons.lock,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          suffixIcon: GestureDetector(
                            onTap: _toggleVisibility,
                            child: AnimatedBuilder(
                              animation: _visibilityController,
                              builder: (_, __) {
                                return Icon(
                                  _obscureText ? Icons.visibility_off : Icons.visibility,
                                  color: colorScheme.primary,
                                );
                              },
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: colorScheme.outlineVariant),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: colorScheme.primary, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
                        ),
                        style: TextStyle(color: colorScheme.onSurface),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                            activeColor: colorScheme.primary,
                            checkColor: colorScheme.onPrimary,
                          ),
                          Text(
                            'Remember me',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ForgotPasswordScreen(
                                    email: _usernameController.text,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Forgot password?',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                              : Text(
                                  'Login',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: Image.asset(
                              'assets/image/google.webp',
                              height: 24,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.surface,
                              side: BorderSide(color: colorScheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            onPressed: () {},
                            icon: Image.asset(
                              'assets/image/apple.png',
                              height: 24,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.surface,
                              side: BorderSide(color: colorScheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            onPressed: () {},
                            icon: Image.asset(
                              'assets/image/fb.webp',
                              height: 24,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.surface,
                              side: BorderSide(color: colorScheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          // TODO: Implement SignUpScreen navigation
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Placeholder(), // Replace with SignUpScreen
                            ),
                          );
                        },
                        child: Text(
                          'Don\'t have account? Sign Up',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _visibilityController.dispose();
    super.dispose();
  }
}