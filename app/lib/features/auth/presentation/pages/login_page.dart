import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'Étudiant';
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthCubit>();
    if (_role == 'Étudiant') {
      auth.loginStudent(_emailController.text.trim(), _passwordController.text);
    } else {
      auth.loginStaff(_emailController.text.trim(), _passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state.status == AuthStatus.failure && state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
                  }
                  if (state.status == AuthStatus.authenticated) {
                    final role = state.user?.role.name;
                    if (role == 'admin') {
                      context.go('/admin');
                    } else if (role == 'staff') {
                      context.go('/staff');
                    } else {
                      context.go('/home');
                    }
                  }
                },
                builder: (context, state) {
                  final loading = state.status == AuthStatus.loading;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.restaurant, color: AppColors.primaryDark, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              'CampusEats',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.primaryDark,
                                    fontSize: 22,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Heureux de vous\nretrouver.',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 32, height: 1.15),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Connectez-vous pour commander.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: _role == 'Étudiant' ? TextInputType.emailAddress : TextInputType.text,
                          decoration: InputDecoration(
                            labelText: _role == 'Étudiant' ? 'Adresse e-mail' : 'Identifiant',
                            hintText: _role == 'Étudiant' ? 'prenom@bit.bf' : 'STAFF001',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return _role == 'Étudiant' ? 'Adresse e-mail requise' : 'Identifiant requis';
                            }
                            if (_role == 'Étudiant' && !v.contains('@')) return 'Adresse e-mail invalide';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Mot de passe requis' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _role,
                          decoration: const InputDecoration(labelText: 'Je suis'),
                          items: const [
                            DropdownMenuItem(value: 'Étudiant', child: Text('Étudiant')),
                            DropdownMenuItem(value: 'Personnel de la cantine', child: Text('Personnel de la cantine')),
                            DropdownMenuItem(value: 'Administrateur', child: Text('Administrateur')),
                          ],
                          onChanged: loading ? null : (v) => setState(() => _role = v ?? 'Étudiant'),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Se connecter'),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: loading ? null : () => context.go('/register'),
                          child: const Text('Nouveau ici ? Créer un compte'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
