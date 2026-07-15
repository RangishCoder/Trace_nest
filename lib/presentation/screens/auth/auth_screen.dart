import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../services/api_service.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AuthScreen – Parent login / register gate.
//  Tab 0 = Login   Tab 1 = Register
//  "Continue without account" skips auth and goes straight to home.
// ─────────────────────────────────────────────────────────────────────────────

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // ── Form fields ────────────────────────────────────────────────────────────
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();   // child name (register only)

  bool _loading = false;
  bool _obscurePass = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _tabs.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please enter your email and password.');
      return;
    }
    setState(() { _loading = true; _error = null; });

    try {
      final data = await ApiService.login(email, pass);
      final token = data['token'] as String;
      final userId = data['userId'] as int;
      final profiles = data['profiles'] as List<dynamic>;

      int profileId;
      if (profiles.isNotEmpty) {
        profileId = profiles.first['id'] as int;
      } else {
        // Auto-create a default child profile on first login
        await ApiService.saveSession(token: token, userId: userId, profileId: 0);
        final p = await ApiService.createProfile('My Child', '🐣');
        profileId = p['profileId'] as int;
      }

      await ApiService.saveSession(
          token: token, userId: userId, profileId: profileId);

      if (mounted) context.goNamed('home');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;
    final childName = _nameCtrl.text.trim().isEmpty
        ? 'My Child'
        : _nameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    if (pass != confirm) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final data = await ApiService.register(email, pass);
      final token = data['token'] as String;
      final userId = data['userId'] as int;

      // Create default child profile right after registration
      await ApiService.saveSession(token: token, userId: userId, profileId: 0);
      final p = await ApiService.createProfile(childName, '🐣');
      final profileId = p['profileId'] as int;

      await ApiService.saveSession(
          token: token, userId: userId, profileId: profileId);

      if (mounted) context.goNamed('home');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgHome,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.lg, vertical: AppSizes.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Logo ──────────────────────────────────────────────────
                  Container(
                    width: 90,
                    height: 90,
                    decoration: const BoxDecoration(
                      color: AppColors.btnPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_stories_rounded,
                        color: AppColors.textOnDark, size: 48),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0, 0),
                        end: const Offset(1, 1),
                        duration: 500.ms,
                        curve: Curves.elasticOut,
                      ),

                  const SizedBox(height: AppSizes.md),

                  const Text(
                    AppStrings.appName,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AppColors.btnPrimary,
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: AppSizes.xs),

                  const Text(
                    'Parent Account',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: AppSizes.fontSm,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: AppSizes.xl),

                  // ── Tab bar ───────────────────────────────────────────────
                  KidsCard(
                    borderColor: AppColors.borderRed,
                    bgColor: AppColors.cardWhite,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        // Tab selector
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgHome,
                            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: TabBar(
                            controller: _tabs,
                            labelColor: AppColors.textOnDark,
                            unselectedLabelColor: AppColors.textSecondary,
                            labelStyle: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: AppSizes.fontMd,
                              fontWeight: FontWeight.w800,
                            ),
                            unselectedLabelStyle: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: AppSizes.fontMd,
                              fontWeight: FontWeight.w600,
                            ),
                            indicator: BoxDecoration(
                              color: AppColors.btnPrimary,
                              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            dividerColor: Colors.transparent,
                            tabs: const [
                              Tab(text: '  Login  '),
                              Tab(text: '  Register  '),
                            ],
                          ),
                        ),

                        // Tab content
                        Padding(
                          padding: const EdgeInsets.all(AppSizes.lg),
                          child: AnimatedBuilder(
                            animation: _tabs,
                            builder: (_, __) => _tabs.index == 0
                                ? _buildLoginForm()
                                : _buildRegisterForm(),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

                  // ── Error message ─────────────────────────────────────────
                  if (_error != null) ...[
                    const SizedBox(height: AppSizes.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: AppColors.btnPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.btnPrimary, width: 2),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: AppSizes.fontSm,
                          fontWeight: FontWeight.w700,
                          color: AppColors.btnPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ).animate().fadeIn().shake(),
                  ],

                  const SizedBox(height: AppSizes.xl),

                  // ── Submit button ─────────────────────────────────────────
                  _loading
                      ? const CircularProgressIndicator(
                          color: AppColors.btnPrimary)
                      : KidsButton(
                          label: _tabs.index == 0 ? 'Login' : 'Create Account',
                          icon: _tabs.index == 0
                              ? Icons.login_rounded
                              : Icons.person_add_rounded,
                          onTap: _tabs.index == 0 ? _login : _register,
                          color: AppColors.btnPrimary,
                          shadowColor: AppColors.borderRed,
                          width: double.infinity,
                        ),

                  const SizedBox(height: AppSizes.md),

                  // ── Skip ──────────────────────────────────────────────────
                  TextButton(
                    onPressed: () => context.goNamed('home'),
                    child: const Text(
                      'Continue without account →',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: AppSizes.fontSm,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSizes.md),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Login form ─────────────────────────────────────────────────────────────

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Email'),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _emailCtrl,
          hint: 'parent@example.com',
          icon: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppSizes.md),
        _label('Password'),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _passCtrl,
          hint: '••••••••',
          icon: Icons.lock_rounded,
          obscure: _obscurePass,
          toggleObscure: () =>
              setState(() => _obscurePass = !_obscurePass),
        ),
      ],
    );
  }

  // ── Register form ──────────────────────────────────────────────────────────

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Your Email'),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _emailCtrl,
          hint: 'parent@example.com',
          icon: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppSizes.md),
        _label('Password'),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _passCtrl,
          hint: 'Min. 6 characters',
          icon: Icons.lock_rounded,
          obscure: _obscurePass,
          toggleObscure: () =>
              setState(() => _obscurePass = !_obscurePass),
        ),
        const SizedBox(height: AppSizes.md),
        _label('Confirm Password'),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _confirmCtrl,
          hint: 'Re-enter password',
          icon: Icons.lock_outline_rounded,
          obscure: true,
        ),
        const SizedBox(height: AppSizes.md),
        _label("Child's Name (optional)"),
        const SizedBox(height: AppSizes.xs),
        _field(
          controller: _nameCtrl,
          hint: 'e.g. Aravind',
          icon: Icons.child_care_rounded,
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: AppSizes.fontSm,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    VoidCallback? toggleObscure,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      onSubmitted: (_) =>
          _tabs.index == 0 ? _login() : _register(),
      style: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'Nunito',
          fontSize: AppSizes.fontMd,
          color: AppColors.textSecondary.withValues(alpha: 0.6),
        ),
        prefixIcon: Icon(icon, color: AppColors.btnPrimary, size: 20),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: toggleObscure,
              )
            : null,
        filled: true,
        fillColor: AppColors.bgHome,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: AppSizes.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.borderRed.withValues(alpha: 0.4), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.borderRed.withValues(alpha: 0.3), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: const BorderSide(color: AppColors.btnPrimary, width: 2.5),
        ),
      ),
    );
  }
}
