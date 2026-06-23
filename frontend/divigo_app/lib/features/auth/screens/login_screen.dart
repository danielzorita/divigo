import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/components/gradient_button.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Por favor rellena todos los campos.');
      return;
    }
    setState(() => _errorMessage = null);
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(_emailController.text.trim(), _passwordController.text);
    
    if (success) { 
      if (mounted) context.go('/'); 
    } else { 
      setState(() => _errorMessage = 'Credenciales inválidas.'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Illustration Header
                SizedBox(
                  height: 192,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuBMID6N2wp0nSfquapn-PtiihhubKNdPtS-eVCsMylOOHngbu2gn8zXOf_bHlpLtkftb6R1g8SL6xF_RbRD7dA3N2_oxr8B4wY0qmZJSUjFXjWGAUeMv_nGMxRco0K4qwLjTiJgGJwbQ4BVmdKkTUJ-UtRYLIDaXbixSHaF1BGcfX5dvkQE5p7-JBBZq71Q_1i7dtkS6TmkiOu_lVRrnXQNUtXS-gftS1NTLKMN88Sq1JtpEMT53jLNu83xqei0h3vDP0OiCUa-zxc',
                        fit: BoxFit.cover,
                        color: Colors.white.withOpacity(0.2),
                        colorBlendMode: BlendMode.lighten,
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                AppColors.surface,
                                AppColors.surface.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 24,
                        left: 24,
                        child: Text(
                          'DiviGO',
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Form Content
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bienvenido de nuevo', style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('Ingresa tus credenciales para continuar', style: textTheme.bodyMedium),
                      const SizedBox(height: 32),
                      
                      Text('Correo Electrónico', style: textTheme.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'nombre@ejemplo.com',
                          prefixIcon: Icon(Icons.mail_outline, color: AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Text('Contraseña', style: textTheme.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppColors.textSecondary),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      
                      if (_errorMessage != null) ...[
                        Text(_errorMessage!, style: textTheme.bodySmall?.copyWith(color: AppColors.error)),
                        const SizedBox(height: 16),
                      ],

                      const SizedBox(height: 8),
                      Consumer<AuthProvider>(
                        builder: (context, auth, _) => GradientButton(
                          text: 'Iniciar Sesión',
                          onPressed: _login,
                          isLoading: auth.isLoading,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Divider
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('O CONTINÚA CON', style: textTheme.labelSmall),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Social Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: Image.network('https://lh3.googleusercontent.com/aida-public/AB6AXuDsl9GV0_anfapQpMph0K0-wOL7fZDXwm7BoZwv6t2H4xILG-tJL3zFnwSYOAJcP8yjx1UQM1v2G2tSO7ryRSMa6f0wVVIcuvyB5tGsLGfajh-arFdJxh-bFx0bCDXPlHNaWQQJCHh3I1QMfapzT5QcQL88QitYsffjiCQKYR1_DHOW-6lH84LQeNf7p7r1wALfX_rxvjF3aOqqZUhq4TZ_euy6EirQjR4KLKujTXJnvMuB4c3VcUf4hLzNP4T0CY_0o6S_q3cnqt8', width: 20, height: 20),
                              label: const Text('Google', style: TextStyle(color: AppColors.textPrimary)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.apple, color: Colors.black, size: 24),
                              label: const Text('Apple', style: TextStyle(color: AppColors.textPrimary)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿No tienes cuenta? ', style: textTheme.bodyMedium),
                          GestureDetector(
                            onTap: () => context.push('/register'),
                            child: Text(
                              'Regístrate gratis',
                              style: textTheme.bodyMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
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
}
