import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/components/gradient_button.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _termsAccepted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Debes aceptar los términos.')));
      return;
    }
    if (_nameController.text.trim().isEmpty || _emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor rellena todos los campos.')));
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (success) {
      if (mounted) context.go('/');
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al registrar cuenta. Inténtalo de nuevo.')));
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
                      Text('Crea tu cuenta', style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('Únete a la mejor gestión financiera digital', style: textTheme.bodyMedium),
                      const SizedBox(height: 32),
                      
                      Text('Nombre Completo', style: textTheme.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        decoration: const InputDecoration(
                          hintText: 'Ej. Juan Pérez',
                          prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 16),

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
                          hintText: 'Crea una contraseña fuerte',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppColors.textSecondary),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _termsAccepted,
                              onChanged: (val) => setState(() => _termsAccepted = val ?? false),
                              activeColor: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                                children: const [
                                  TextSpan(text: 'Acepto los '),
                                  TextSpan(text: 'Términos de Servicio', style: TextStyle(color: AppColors.primary, decoration: TextDecoration.underline)),
                                  TextSpan(text: ' y la '),
                                  TextSpan(text: 'Política de Privacidad', style: TextStyle(color: AppColors.primary, decoration: TextDecoration.underline)),
                                  TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Consumer<AuthProvider>(
                        builder: (context, auth, _) => GradientButton(
                          text: 'Crear Cuenta',
                          onPressed: _register,
                          isLoading: auth.isLoading,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿Ya tienes cuenta? ', style: textTheme.bodyMedium),
                          GestureDetector(
                            onTap: () => context.push('/login'),
                            child: Text(
                              'Inicia Sesión',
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
