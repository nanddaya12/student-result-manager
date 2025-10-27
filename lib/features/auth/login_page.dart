import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user.dart';
import '../../providers/providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  final Function(User)? onLogin;

  const LoginPage({super.key, this.onLogin});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pw = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _studentId = TextEditingController();
  final TextEditingController _teacherId = TextEditingController();

  bool _isLoading = false;
  bool _isSignup = false;
  UserRole _selectedRole = UserRole.student;

  void _toggleMode() {
    setState(() {
      _isSignup = !_isSignup;
      _form.currentState?.reset();
    });
  }

  void _login() async {
    if (_form.currentState!.validate()) {
      setState(() => _isLoading = true);

      final userRepo = ref.read(userRepoProvider);
      final user = await userRepo.login(_email.text, _pw.text, _selectedRole);

      setState(() => _isLoading = false);

      if (user != null) {
        ref.read(currentUserProvider.notifier).setUser(user);
        widget.onLogin?.call(user);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid credentials')),
        );
      }
    }
  }

  void _signup() async {
    if (_form.currentState!.validate()) {
      setState(() => _isLoading = true);

      final userRepo = ref.read(userRepoProvider);
      final user = await userRepo.signup(
        email: _email.text,
        password: _pw.text,
        name: _name.text,
        role: _selectedRole,
        studentId: _selectedRole == UserRole.student ? _studentId.text : null,
        teacherId: _selectedRole == UserRole.teacher ? _teacherId.text : null,
      );

      setState(() => _isLoading = false);

      if (user != null) {
        ref.read(currentUserProvider.notifier).setUser(user);
        widget.onLogin?.call(user);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User already exists')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.8),
              Theme.of(context).primaryColor,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.school,
                        size: 64,
                        color: Theme.of(context).primaryColor,
                      ).animate().fadeIn(duration: 600.ms).scale(),
                      const SizedBox(height: 16),
                      Text(
                        'Student Result Manager',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 24),

                      // Role Selection
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<UserRole>(
                              title: const Text('Student'),
                              value: UserRole.student,
                              groupValue: _selectedRole,
                              onChanged: (value) => setState(() => _selectedRole = value!),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<UserRole>(
                              title: const Text('Teacher'),
                              value: UserRole.teacher,
                              groupValue: _selectedRole,
                              onChanged: (value) => setState(() => _selectedRole = value!),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 300.ms),

                      if (_isSignup) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _name,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value?.isEmpty ?? true) return 'Please enter name';
                            return null;
                          },
                        ).animate().fadeIn(delay: 400.ms).slideX(),
                        const SizedBox(height: 16),
                        if (_selectedRole == UserRole.student)
                          TextFormField(
                            controller: _studentId,
                            decoration: InputDecoration(
                              labelText: 'Student ID',
                              prefixIcon: const Icon(Icons.badge),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Please enter student ID';
                              return null;
                            },
                          ).animate().fadeIn(delay: 500.ms).slideX()
                        else
                          TextFormField(
                            controller: _teacherId,
                            decoration: InputDecoration(
                              labelText: 'Teacher ID',
                              prefixIcon: const Icon(Icons.work),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Please enter teacher ID';
                              return null;
                            },
                          ).animate().fadeIn(delay: 500.ms).slideX(),
                      ],

                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _email,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Please enter email';
                          if (!value!.contains('@')) return 'Enter valid email';
                          return null;
                        },
                      ).animate().fadeIn(delay: 600.ms).slideX(),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pw,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Please enter password';
                          if (value!.length < 6) return 'Password too short';
                          return null;
                        },
                      ).animate().fadeIn(delay: 700.ms).slideX(),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : (_isSignup ? _signup : _login),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(_isSignup ? 'Sign Up' : 'Login'),
                        ),
                      ).animate().fadeIn(delay: 800.ms).scale(),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _toggleMode,
                        child: Text(_isSignup ? 'Already have an account? Login' : 'Don\'t have an account? Sign Up'),
                      ).animate().fadeIn(delay: 900.ms),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn().scale(),
          ),
        ),
      ),
    );
  }
}
