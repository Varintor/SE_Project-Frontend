import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/data/petto_mock_data.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/presentation/screens/app_shell_screen.dart';
import 'package:se_project_frontend/src/features/petto/presentation/screens/auth_screens.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_widgets.dart';

class PettoAppPage extends StatefulWidget {
  const PettoAppPage({super.key});

  @override
  State<PettoAppPage> createState() => _PettoAppPageState();
}

class _PettoAppPageState extends State<PettoAppPage> {
  PettoAuthStage _stage = PettoAuthStage.landing;
  UserProfile? _user;
  List<PetProfile> _pets = const [];

  void _handleAuthSuccess(UserProfile user) {
    setState(() {
      _user = user;
      if (user.isNew) {
        _stage = PettoAuthStage.onboarding;
      } else {
        _pets = PettoMockData.pets();
        _stage = PettoAuthStage.app;
      }
    });
  }

  void _handleDemoLogin() {
    _handleAuthSuccess(
      const UserProfile(
        name: 'Demo User',
        email: 'demo@petto.app',
        isNew: false,
      ),
    );
  }

  void _handleOnboardingDone(PetProfile pet) {
    setState(() {
      _pets = [pet];
      _stage = PettoAuthStage.app;
    });
  }

  void _handleLogout() {
    setState(() {
      _user = null;
      _pets = const [];
      _stage = PettoAuthStage.landing;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (_stage) {
      case PettoAuthStage.landing:
        page = AuthLandingScreen(
          onLogin: () => setState(() => _stage = PettoAuthStage.login),
          onSignup: () => setState(() => _stage = PettoAuthStage.signup),
          onContinueAsGuest: _handleDemoLogin,
        );
      case PettoAuthStage.login:
        page = LoginScreen(
          onBack: () => setState(() => _stage = PettoAuthStage.landing),
          onSuccess: _handleAuthSuccess,
          onSignup: () => setState(() => _stage = PettoAuthStage.signup),
          onForgotPassword: () =>
              setState(() => _stage = PettoAuthStage.forgotPassword),
          onGoogle: _handleDemoLogin,
        );
      case PettoAuthStage.signup:
        page = SignupScreen(
          onBack: () => setState(() => _stage = PettoAuthStage.landing),
          onSuccess: _handleAuthSuccess,
          onLogin: () => setState(() => _stage = PettoAuthStage.login),
          onGoogle: _handleDemoLogin,
        );
      case PettoAuthStage.forgotPassword:
        page = PasswordResetScreen(
          onBack: () => setState(() => _stage = PettoAuthStage.login),
        );
      case PettoAuthStage.onboarding:
        page = OnboardingScreen(user: _user!, onDone: _handleOnboardingDone);
      case PettoAuthStage.app:
        page = PettoAppShellScreen(
          user: _user!,
          initialPets: _pets,
          onLogout: _handleLogout,
        );
    }

    return Scaffold(
      body: PettoViewport(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(key: ValueKey(_stage), child: page),
        ),
      ),
    );
  }
}
