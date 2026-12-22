import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/core/widgets/car_painters.dart';
import 'package:projet_flutter/features/auth/widgets/onboarding_illustrations.dart';
import 'package:projet_flutter/features/auth/widgets/page_dots.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const routeName = '/';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _pageCount = 5;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) {
      return;
    }
    final page = _controller.page;
    if (page == null) {
      return;
    }
    final next = page.round().clamp(0, _pageCount - 1).toInt();
    if (next != _index) {
      setState(() => _index = next);
    }
  }

  void _openHome() {
    Navigator.of(context).pushReplacementNamed('/connexion');
  }

  void _next() {
    if (_index >= _pageCount - 1) {
      _openHome();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  bool get _onDark => _index == 0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _onDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _onDark ? AppColors.navyDeep : Colors.white,
        body: Stack(
          children: [
            PageView(
              controller: _controller,
              children: const [
                _BrandPage(),
                _FeaturePage(
                  title: 'Suivez l\'entretien\nde votre véhicule',
                  subtitle: 'Rappels, échéances et historique des entretiens.',
                  art: MaintenanceArt(),
                ),
                _FeaturePage(
                  title: 'Gardez vos papiers\ntoujours à portée de main',
                  subtitle: 'Carte grise, assurance, contrôle technique...',
                  art: PapersArt(),
                ),
                _FeaturePage(
                  title: 'Suivez la position\nde votre véhicule',
                  subtitle: 'En temps réel, où que vous soyez.',
                  art: LocationArt(),
                ),
                _FeaturePage(
                  title: 'Suivez votre budget\net les erreurs du véhicule',
                  subtitle:
                      'Maîtrisez vos dépenses et soyez alerté en cas de problème.',
                  art: BudgetArt(),
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 8,
              child: SafeArea(
                child: _index == _pageCount - 1
                    ? const SizedBox(width: 48, height: 48)
                    : TextButton(
                        onPressed: _openHome,
                        child: Text(
                          'Passer',
                          style: TextStyle(
                            color: _onDark ? Colors.white : AppColors.muted,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _onDark
                        ? const [
                            Color(0x00071633),
                            Color(0xF0071633),
                            AppColors.navyDeep,
                          ]
                        : const [
                            Color(0x00FFFFFF),
                            Color(0xF2FFFFFF),
                            Colors.white,
                          ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PageDots(
                          count: _pageCount,
                          index: _index,
                          onDark: _onDark,
                          onSelect: _goTo,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: _onDark
                                  ? Colors.white
                                  : AppColors.blue,
                              foregroundColor: _onDark
                                  ? AppColors.navy
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: _next,
                            child: Text(
                              _index == _pageCount - 1
                                  ? 'Commencer'
                                  : 'Suivant',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandPage extends StatelessWidget {
  const _BrandPage();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14356E), Color(0xFF071633), Color(0xFF050E22)],
        ),
      ),
      child: CustomPaint(
        painter: SplashWavePainter(),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(28, 24, 28, 150),
            child: Center(child: WelcomeHero()),
          ),
        ),
      ),
    );
  }
}

class _FeaturePage extends StatelessWidget {
  const _FeaturePage({
    required this.title,
    required this.subtitle,
    required this.art,
  });

  final String title;
  final String subtitle;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4F8FD), Color(0xFFFFFFFF)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 56, 28, 148),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 26,
                  height: 1.22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: art),
            ],
          ),
        ),
      ),
    );
  }
}
