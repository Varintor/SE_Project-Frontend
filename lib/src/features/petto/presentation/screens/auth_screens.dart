import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/data/petto_mock_data.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_widgets.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({
    super.key,
    required this.onLogin,
    required this.onSignup,
    required this.onContinueAsGuest,
  });

  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    final compact = context.pettoCompact;
    final horizontalPadding = compact ? 20.0 : 32.0;
    final logoSize = compact ? 46.0 : 52.0;
    final heroPetSize = compact ? 92.0 : 112.0;
    final titleSize = compact ? 28.0 : 32.0;
    return Stack(
      children: [
        const SoftBlobs(
          children: [
            Positioned(
              top: -90,
              right: -60,
              child: _Blob(size: 340, color: PettoColors.amberPale),
            ),
            Positioned(
              bottom: -60,
              left: -30,
              child: _Blob(size: 240, color: PettoColors.sagePale),
            ),
            Positioned(
              top: 180,
              left: 60,
              child: _Blob(size: 120, color: PettoColors.terraPale),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                24,
                horizontalPadding,
                32,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Spacer(),
                      PettoReveal(
                        delay: const Duration(milliseconds: 80),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: logoSize,
                              height: logoSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: const LinearGradient(
                                  colors: [
                                    PettoColors.amber,
                                    PettoColors.amberLight,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: PettoColors.amber.withOpacity(.28),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.pets_rounded,
                                color: PettoColors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PETTO',
                                  style: PettoTextStyles.display(
                                    PettoColors.ink0,
                                    size: compact ? 24 : 28,
                                  ),
                                ),
                                Text(
                                  'CARING FOR EVERY PAW',
                                  style: PettoTextStyles.label(
                                    PettoColors.ink2,
                                    size: 10,
                                    spacing: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                      PettoReveal(
                        delay: const Duration(milliseconds: 180),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PettoBob(
                              offset: 4,
                              duration: const Duration(milliseconds: 2500),
                              child: PetIllustration(
                                type: PetType.dog,
                                color: PettoColors.amber,
                                size: heroPetSize,
                              ),
                            ),
                            SizedBox(width: compact ? 6 : 10),
                            PettoBob(
                              offset: 5,
                              duration: const Duration(milliseconds: 2900),
                              child: PetIllustration(
                                type: PetType.cat,
                                color: PettoColors.terra,
                                size: heroPetSize,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 28 : 42),
                      PettoReveal(
                        delay: const Duration(milliseconds: 280),
                        child: Text(
                          'Your pets deserve\nthe best care',
                          textAlign: TextAlign.center,
                          style: PettoTextStyles.display(
                            PettoColors.ink0,
                            size: titleSize,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      PettoReveal(
                        delay: const Duration(milliseconds: 360),
                        child: Text(
                          'Health tracking, daily care, reminders, and a friendly AI companion in one warm place.',
                          textAlign: TextAlign.center,
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: 15,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const Spacer(),
                      PettoReveal(
                        delay: const Duration(milliseconds: 440),
                        child: Column(
                          children: [
                            PettoButton(
                              label: 'Sign In',
                              onPressed: onLogin,
                              icon: Icons.login_rounded,
                              fullWidth: true,
                            ),
                            const SizedBox(height: 12),
                            PettoButton(
                              label: 'Create Account',
                              onPressed: onSignup,
                              icon: Icons.person_add_alt_1_rounded,
                              fullWidth: true,
                              outline: true,
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: onContinueAsGuest,
                              child: Text(
                                'Continue with demo account',
                                style: PettoTextStyles.body(
                                  PettoColors.ink2,
                                  size: 13,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onBack,
    required this.onSuccess,
    required this.onSignup,
    required this.onForgotPassword,
    required this.onGoogle,
  });

  final VoidCallback onBack;
  final ValueChanged<UserProfile> onSuccess;
  final VoidCallback onSignup;
  final VoidCallback onForgotPassword;
  final VoidCallback onGoogle;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'demo@petto.app');
  final _passwordController = TextEditingController(text: '123456');
  String? _error;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Please fill in both email and password.');
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }

    setState(() => _loading = false);
    widget.onSuccess(
      UserProfile(
        name: 'Demo User',
        email: _emailController.text,
        isNew: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          top: -80,
          right: -40,
          child: _Blob(size: 260, color: PettoColors.amberPale),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.filledTonal(
                  onPressed: widget.onBack,
                  style: IconButton.styleFrom(
                    backgroundColor: PettoColors.white,
                    foregroundColor: PettoColors.ink1,
                    side: const BorderSide(
                      color: PettoColors.cream2,
                      width: 1.4,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back',
                          style: PettoTextStyles.display(
                            PettoColors.ink0,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sign in to keep an eye on every paw.',
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: 15,
                          ),
                        ),
                        const SizedBox(height: 28),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: widget.onForgotPassword,
                            child: Text(
                              'Forgot password?',
                              style: PettoTextStyles.body(
                                PettoColors.terra,
                                size: 13,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: PettoColors.terraPale,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: PettoColors.roseBorder),
                            ),
                            child: Text(
                              _error!,
                              style: PettoTextStyles.body(
                                PettoColors.terra,
                                size: 13,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        PettoButton(
                          label: _loading ? 'Signing In...' : 'Sign In',
                          onPressed: _loading ? null : _submit,
                          fullWidth: true,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Don\'t have an account?',
                              style: PettoTextStyles.body(
                                PettoColors.ink2,
                                size: 13,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onSignup,
                              child: Text(
                                'Create one',
                                style: PettoTextStyles.body(
                                  PettoColors.amber,
                                  size: 13,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Expanded(
                              child: Divider(color: PettoColors.cream2),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'or',
                                style: PettoTextStyles.body(
                                  PettoColors.ink3,
                                  size: 12,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(color: PettoColors.cream2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        PettoButton(
                          label: 'Continue with Google',
                          onPressed: widget.onGoogle,
                          fullWidth: true,
                          outline: true,
                          icon: Icons.g_mobiledata_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _emailController = TextEditingController(text: 'demo@petto.app');
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          top: -90,
          right: -40,
          child: _Blob(size: 260, color: PettoColors.rosePale),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.filledTonal(
                  onPressed: widget.onBack,
                  style: IconButton.styleFrom(
                    backgroundColor: PettoColors.white,
                    foregroundColor: PettoColors.ink1,
                    side: const BorderSide(
                      color: PettoColors.cream2,
                      width: 1.4,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reset password',
                          style: PettoTextStyles.display(
                            PettoColors.ink0,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We will send a verified email link so you can set a new password securely.',
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 28),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PettoButton(
                          label: _submitted
                              ? 'Reset Link Sent'
                              : 'Send Reset Link',
                          onPressed: () {
                            if (_emailController.text.trim().isEmpty) {
                              return;
                            }
                            setState(() => _submitted = true);
                          },
                          fullWidth: true,
                          icon: _submitted
                              ? Icons.mark_email_read_rounded
                              : Icons.mark_email_unread_rounded,
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: PettoColors.sagePale,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: PettoColors.sageBorder),
                          ),
                          child: Text(
                            _submitted
                                ? 'A mock verified reset email has been sent to ${_emailController.text.trim()}.'
                                : 'Use the same email address registered with your PETTO account.',
                            style: PettoTextStyles.body(
                              PettoColors.sage,
                              size: 13,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    required this.onBack,
    required this.onSuccess,
    required this.onLogin,
    required this.onGoogle,
  });

  final VoidCallback onBack;
  final ValueChanged<UserProfile> onSuccess;
  final VoidCallback onLogin;
  final VoidCallback onGoogle;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }

    if (_passwordController.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) {
      return;
    }

    setState(() => _loading = false);
    widget.onSuccess(
      UserProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        isNew: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          top: -90,
          left: -40,
          child: _Blob(size: 280, color: PettoColors.sagePale),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.filledTonal(
                  onPressed: widget.onBack,
                  style: IconButton.styleFrom(
                    backgroundColor: PettoColors.white,
                    foregroundColor: PettoColors.ink1,
                    side: const BorderSide(
                      color: PettoColors.cream2,
                      width: 1.4,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create account',
                          style: PettoTextStyles.display(
                            PettoColors.ink0,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start caring for your pets today.',
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: 15,
                          ),
                        ),
                        const SizedBox(height: 28),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Your name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password (min 6 chars)',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                              ),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: PettoColors.terraPale,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: PettoColors.roseBorder),
                            ),
                            child: Text(
                              _error!,
                              style: PettoTextStyles.body(
                                PettoColors.terra,
                                size: 13,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        PettoButton(
                          label: _loading
                              ? 'Creating account...'
                              : 'Create Account',
                          onPressed: _loading ? null : _submit,
                          fullWidth: true,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: PettoTextStyles.body(
                                PettoColors.ink2,
                                size: 13,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onLogin,
                              child: Text(
                                'Sign in',
                                style: PettoTextStyles.body(
                                  PettoColors.amber,
                                  size: 13,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        PettoButton(
                          label: 'Continue with Google',
                          onPressed: widget.onGoogle,
                          fullWidth: true,
                          outline: true,
                          icon: Icons.g_mobiledata_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.user, required this.onDone});

  final UserProfile user;
  final ValueChanged<PetProfile> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  PetType _type = PetType.dog;
  String _gender = 'Unknown';
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _finish() {
    final pet = PettoMockData.createOnboardedPet(
      name: _nameController.text.trim(),
      type: _type,
      breed: _breedController.text.trim(),
      gender: _gender,
      age: int.tryParse(_ageController.text) ?? 1,
      weight: double.tryParse(_weightController.text) ?? 0,
    );
    widget.onDone(pet);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _type == PetType.cat ? PettoColors.terra : PettoColors.amber;

    if (_step == 0) {
      return Stack(
        children: [
          const Positioned(
            top: -70,
            right: -30,
            child: _Blob(size: 240, color: PettoColors.amberPale),
          ),
          const Positioned(
            bottom: -40,
            left: -30,
            child: _Blob(size: 190, color: PettoColors.sagePale),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '🎉',
                  style: PettoTextStyles.display(PettoColors.ink0, size: 38),
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome, ${widget.user.name.split(' ').first}!',
                  textAlign: TextAlign.center,
                  style: PettoTextStyles.display(PettoColors.ink0, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  'Let\'s get your first fur baby set up. It only takes a minute.',
                  textAlign: TextAlign.center,
                  style: PettoTextStyles.body(
                    PettoColors.ink2,
                    size: 15,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 36),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    PetIllustration(
                      type: PetType.dog,
                      color: PettoColors.amber,
                      size: 98,
                    ),
                    SizedBox(width: 20),
                    PetIllustration(
                      type: PetType.cat,
                      color: PettoColors.terra,
                      size: 98,
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                PettoButton(
                  label: 'Set up my first pet',
                  onPressed: () => setState(() => _step = 1),
                  fullWidth: true,
                  icon: Icons.pets_rounded,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: () => setState(() => _step = 0),
                style: IconButton.styleFrom(
                  backgroundColor: PettoColors.white,
                  foregroundColor: PettoColors.ink1,
                  side: const BorderSide(color: PettoColors.cream2, width: 1.4),
                ),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Your Pet',
                    style: PettoTextStyles.heading(PettoColors.ink0, size: 22),
                  ),
                  Text(
                    'Tell us about your furry friend',
                    style: PettoTextStyles.body(PettoColors.ink3, size: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SelectCard(
                        selected: _type == PetType.dog,
                        color: PettoColors.amber,
                        label: 'Dog',
                        illustration: const PetIllustration(
                          type: PetType.dog,
                          color: PettoColors.amber,
                          size: 70,
                        ),
                        onTap: () => setState(() => _type = PetType.dog),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SelectCard(
                        selected: _type == PetType.cat,
                        color: PettoColors.terra,
                        label: 'Cat',
                        illustration: const PetIllustration(
                          type: PetType.cat,
                          color: PettoColors.terra,
                          size: 70,
                        ),
                        onTap: () => setState(() => _type = PetType.cat),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                PetIllustration(type: _type, color: accent, size: 96),
                const SizedBox(height: 12),
                Text(
                  'Photo upload can be added later by the next developer without changing this flow.',
                  textAlign: TextAlign.center,
                  style: PettoTextStyles.body(PettoColors.ink3, size: 12),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Pet\'s name *'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _breedController,
                  decoration: const InputDecoration(labelText: 'Breed'),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age (years)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Gender',
                    style: PettoTextStyles.label(PettoColors.ink3, size: 12),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['Male', 'Female', 'Unknown'].map((gender) {
                    final selected = _gender == gender;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => setState(() => _gender = gender),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? PettoColors.amberPale
                                  : PettoColors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? PettoColors.amber
                                    : PettoColors.cream2,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                gender,
                                style: PettoTextStyles.body(
                                  selected
                                      ? PettoColors.amber
                                      : PettoColors.ink2,
                                  size: 13,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                PettoButton(
                  label: 'Let\'s go!',
                  onPressed: _nameController.text.trim().isEmpty
                      ? () {
                          setState(() {});
                        }
                      : _finish,
                  fullWidth: true,
                  color: accent,
                  icon: Icons.pets_rounded,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PettoBob(
      offset: size * .018,
      duration: Duration(milliseconds: 3200 + size.round()),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(.75),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _SelectCard extends StatelessWidget {
  const _SelectCard({
    required this.selected,
    required this.color,
    required this.label,
    required this.illustration,
    required this.onTap,
  });

  final bool selected;
  final Color color;
  final String label;
  final Widget illustration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(.08) : PettoColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : PettoColors.cream2,
            width: 1.8,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(.16),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Column(
          children: [
            illustration,
            const SizedBox(height: 10),
            Text(
              label,
              style: PettoTextStyles.body(
                selected ? color : PettoColors.ink3,
                size: 15,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 3,
              decoration: BoxDecoration(
                color: selected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
