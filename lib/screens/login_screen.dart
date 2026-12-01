import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/splash_overlay.dart';
import '../widgets/welcome_overlay.dart';
import '../widgets/ui_kit.dart';
import '../services/intro_service.dart';
import 'instructions_screen.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLogin = true;
  bool _isAdminMode = false;
  bool _isLoading = false;
  bool _obscurePass = true;
  bool? _serverOnline;
  String? _errorMessage;

  /// Nombre que se muestra en el mensaje de bienvenida mientras se entra.
  String? _welcomeName;

  /// La pantalla de bienvenida solo se muestra al abrir la app, no al cerrar sesión.
  static bool _splashShown = false;
  bool _showSplash = !_splashShown;

  @override
  void initState() {
    super.initState();
    _splashShown = true;
    _checkServer();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkServer() async {
    try {
      final resp = await ApiService().get('/api/salud');
      if (!mounted) return;
      setState(() => _serverOnline = resp.ok);
    } catch (_) {
      if (!mounted) return;
      setState(() => _serverOnline = false);
    }
  }

  /// 0 = iniciar sesión, 1 = registrarse, 2 = administrador.
  void _selectTab(int index) {
    final login = index != 1;
    final admin = index == 2;
    if (_isLogin == login && _isAdminMode == admin) return;
    setState(() {
      _isLogin = login;
      _isAdminMode = admin;
      _errorMessage = null;
      _formKey.currentState?.reset();
    });
  }

  /// Sin correo electrónico no hay recuperación automática: la contraseña la
  /// restablece el administrador desde su panel.
  void _forgotPassword() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Olvidaste tu contraseña?'),
        content: const Text(
          'Pídele al administrador del juego que te genere una contraseña '
          'temporal. Con ella entras y luego la cambias en Perfil, dentro de '
          'Configuración.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    final result = _isLogin
        ? await _authService.login(username, password)
        : await _authService.register(username, password);

    if (!mounted) return;

    if (result.success && _isAdminMode) {
      final admin = await _authService.isAdmin();
      if (!mounted) return;
      if (!admin) {
        await _authService.logout();
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = 'Esta cuenta no es de administrador';
        });
        HapticFeedback.vibrate();
        return;
      }
      final adminUser = await _authService.getCurrentUser();
      if (!mounted) return;
      setState(() => _welcomeName = username);
      await Future.delayed(const Duration(milliseconds: 2300));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainShell(user: adminUser, startOnAdmin: true),
        ),
      );
      return;
    }

    if (result.success) {
      setState(() => _welcomeName = username);
      await Future.delayed(const Duration(milliseconds: 2300));
      final yaVioGuia = await IntroService.seen(result.user?.username ?? '');
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => yaVioGuia
              ? MainShell(user: result.user)
              : InstructionsScreen(user: result.user),
        ),
      );
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.message;
      });
      HapticFeedback.vibrate();
    }
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.blueLight),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.sky.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.blue, width: 2),
      ),
    );
  }

  Widget _logo() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.gold, Color(0xFFFFE082)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'lib/splash y icono/icono_app.jpg',
          width: 92,
          height: 92,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(
            width: 92,
            height: 92,
            child: Center(child: Text('🇭🇳', style: TextStyle(fontSize: 48))),
          ),
        ),
      ),
    );
  }

  Widget _serverChip() {
    final online = _serverOnline;
    final Color dot = online == null
        ? AppColors.gold
        : (online ? const Color(0xFF69F0AE) : const Color(0xFFFF5252));
    final String text = online == null
        ? 'Conectando con el servidor…'
        : (online
              ? 'Servidor en línea'
              : 'Sin conexión con el servidor · toca para reintentar');
    return GestureDetector(
      onTap: online == false
          ? () {
              setState(() => _serverOnline = null);
              _checkServer();
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTabs() {
    Widget tab(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: _isLoading ? null : onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.blue : AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          tab('Iniciar sesión', _isLogin && !_isAdminMode, () => _selectTab(0)),
          tab('Registrarse', !_isLogin, () => _selectTab(1)),
          tab('Administrador', _isAdminMode, () => _selectTab(2)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildLogin(),
        if (_welcomeName != null)
          Positioned.fill(child: WelcomeOverlay(name: _welcomeName!)),
        if (_showSplash)
          Positioned.fill(
            child: SplashOverlay(
              onDone: () {
                if (mounted) setState(() => _showSplash = false);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildLogin() {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.hero),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _logo(),
                    const SizedBox(height: 16),
                    const Text(
                      'Memory Honduras',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Juega, aprende y descubre Honduras',
                      style: TextStyle(fontSize: 14.5, color: Color(0xFFCFE0FF)),
                    ),
                    const SizedBox(height: 16),
                    _serverChip(),
                    const SizedBox(height: 18),
                    AppCard(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _modeTabs(),
                            if (_isAdminMode) ...[
                              const SizedBox(height: 14),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.shield_rounded,
                                    size: 16,
                                    color: AppColors.blueLight,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Acceso solo para quien administra el juego',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 22),
                            TextFormField(
                              controller: _usernameCtrl,
                              enabled: !_isLoading,
                              textInputAction: TextInputAction.next,
                              decoration: _decoration(
                                'Usuario',
                                Icons.person_outline,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Ingresa un usuario';
                                }
                                if (v.trim().length < 3) {
                                  return 'Mínimo 3 caracteres';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordCtrl,
                              enabled: !_isLoading,
                              obscureText: _obscurePass,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: _decoration(
                                'Contraseña',
                                Icons.lock_outline,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscurePass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: _isLoading
                                      ? null
                                      : () => setState(
                                          () => _obscurePass = !_obscurePass,
                                        ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Ingresa una contraseña';
                                }
                                if (!_isLogin && v.length < 4) {
                                  return 'Mínimo 4 caracteres';
                                }
                                return null;
                              },
                            ),
                            if (_isLogin && !_isAdminMode)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isLoading ? null : _forgotPassword,
                                  child: const Text('¿Olvidaste tu contraseña?'),
                                ),
                              ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBEE),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFEF9A9A),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: AppColors.danger,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(
                                          color: AppColors.danger,
                                          fontSize: 13,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            GradientButton(
                              label: _isAdminMode
                                  ? 'Entrar como administrador'
                                  : (_isLogin ? 'Entrar' : 'Crear cuenta'),
                              icon: _isAdminMode
                                  ? Icons.admin_panel_settings_rounded
                                  : (_isLogin
                                        ? Icons.login_rounded
                                        : Icons.person_add_alt_1_rounded),
                              loading: _isLoading,
                              onPressed: _submit,
                            ),
                            if (_isAdminMode || !_isLogin)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: TextButton.icon(
                                  onPressed: _isLoading ? null : () => _selectTab(0),
                                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                                  label: Text(
                                    _isAdminMode
                                        ? 'Volver al inicio'
                                        : '¿Ya tienes cuenta? Inicia sesión',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '🇭🇳 Hecho con orgullo catracho',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
