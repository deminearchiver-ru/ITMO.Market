import 'package:app/flutter.dart';

import 'onboarding_welcome_step.dart';

class OnboardingPage extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler(
      onPopWithResult: (_) {
        _navigatorKey.currentState?.maybePop();
      },
      child: Navigator(
        onGenerateInitialRoutes: (navigator, initialRoute) => [
          MaterialPageRoute(
            builder: (context) => const OnboardingWelcomeStep(),
          ),
        ],
      ),
    );
  }
}
