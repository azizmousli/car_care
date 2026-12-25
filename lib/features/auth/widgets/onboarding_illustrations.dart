import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/core/widgets/car_painters.dart';
import 'package:projet_flutter/features/auth/widgets/phone_frame.dart';

class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 148,
          height: 164,
          child: CustomPaint(painter: ShieldLogoPainter()),
        ),
        SizedBox(height: 28),
        Text(
          'Car Care',
          style: TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Votre voiture, sous contrôle',
          style: TextStyle(
            color: Color(0xD6FFFFFF),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class MaintenanceArt extends StatelessWidget {
  const MaintenanceArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = _phoneWidth(constraints, 0.62, 0.86);
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: constraints.maxWidth * 0.02,
              top: constraints.maxHeight * 0.08,
              child: const _SoftBadge(
                icon: Icons.settings_rounded,
                size: 68,
              ),
            ),
            Positioned(
              left: constraints.maxWidth * 0.04,
              top: constraints.maxHeight * 0.40,
              child: const _SoftBadge(
                icon: Icons.build_rounded,
                size: 54,
              ),
            ),
            Align(
              alignment: const Alignment(0.22, -0.16),
              child: PhoneFrame(
                width: phoneWidth,
                child: const _TaskList(
                  title: 'Entretien',
                  items: [
                    _TaskItem(Icons.water_drop_outlined, 'Vidange'),
                    _TaskItem(Icons.filter_alt_outlined, 'Filtres'),
                    _TaskItem(Icons.album_outlined, 'Freins'),
                    _TaskItem(Icons.fact_check_outlined, 'Contrôle technique'),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: SizedBox(
                width: phoneWidth * 1.25,
                height: phoneWidth * 0.52,
                child: const CustomPaint(painter: SedanPainter()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class PapersArt extends StatelessWidget {
  const PapersArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = _phoneWidth(constraints, 0.56, 0.72);
        final cardWidth = math.min(148.0, constraints.maxWidth * 0.46);
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Align(
              alignment: const Alignment(0, -0.72),
              child: PhoneFrame(
                width: phoneWidth,
                child: const _TaskList(
                  title: 'Papiers',
                  items: [
                    _TaskItem(Icons.directions_car_outlined, 'Carte grise'),
                    _TaskItem(Icons.shield_outlined, 'Assurance'),
                    _TaskItem(
                      Icons.assignment_turned_in_outlined,
                      'Contrôle technique',
                    ),
                    _TaskItem(Icons.badge_outlined, 'Permis de conduire'),
                  ],
                ),
              ),
            ),
            Positioned(
              left: constraints.maxWidth * 0.02,
              bottom: constraints.maxHeight * 0.16,
              child: Transform.rotate(
                angle: -0.14,
                child: _PaperCard(
                  color: AppColors.cardBlue,
                  title: 'CARTE GRISE',
                  icon: Icons.directions_car_filled,
                  width: cardWidth,
                ),
              ),
            ),
            Positioned(
              right: constraints.maxWidth * 0.02,
              bottom: constraints.maxHeight * 0.20,
              child: Transform.rotate(
                angle: 0.12,
                child: _PaperCard(
                  color: AppColors.greenCard,
                  title: 'ASSURANCE',
                  icon: Icons.verified_user,
                  width: cardWidth,
                ),
              ),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.02,
              child: _LicenseCard(width: cardWidth + 16),
            ),
          ],
        );
      },
    );
  }
}

class LocationArt extends StatelessWidget {
  const LocationArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = _phoneWidth(constraints, 0.58, 0.70);
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Align(
              alignment: const Alignment(0.05, -0.78),
              child: PhoneFrame(
                width: phoneWidth,
                expandChild: true,
                child: const _MapScreen(),
              ),
            ),
            Positioned(
              left: 0,
              right: constraints.maxWidth * 0.08,
              bottom: 0,
              height: constraints.maxHeight * 0.34,
              child: const CustomPaint(painter: RoadPainter()),
            ),
            Positioned(
              left: constraints.maxWidth * 0.16,
              bottom: constraints.maxHeight * 0.04,
              child: SizedBox(
                width: phoneWidth * 0.95,
                height: phoneWidth * 0.42,
                child: const CustomPaint(painter: SedanPainter()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class BudgetArt extends StatelessWidget {
  const BudgetArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = _phoneWidth(constraints, 0.56, 0.78);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 0,
              top: constraints.maxHeight * 0.18,
              child: const _Badge(
                icon: Icons.device_thermostat,
                color: AppColors.red,
              ),
            ),
            Positioned(
              right: constraints.maxWidth * 0.02,
              top: constraints.maxHeight * 0.02,
              child: const _Badge(
                icon: Icons.settings_rounded,
                color: AppColors.orange,
                size: 46,
              ),
            ),
            Positioned(
              right: 0,
              top: constraints.maxHeight * 0.28,
              child: const _Badge(
                icon: Icons.wifi_rounded,
                color: Color(0xFF7EA2C9),
                size: 44,
              ),
            ),
            Positioned(
              right: constraints.maxWidth * 0.08,
              bottom: constraints.maxHeight * 0.16,
              child: const _Badge(
                icon: Icons.insert_chart_outlined,
                color: AppColors.green,
                size: 46,
              ),
            ),
            Align(
              alignment: const Alignment(-0.08, -0.08),
              child: PhoneFrame(
                width: phoneWidth,
                child: const _BudgetScreen(),
              ),
            ),
            Positioned(
              right: -phoneWidth * 0.28,
              bottom: constraints.maxHeight * 0.02,
              child: SizedBox(
                width: phoneWidth * 1.05,
                height: phoneWidth * 0.48,
                child: const CustomPaint(painter: SedanPainter()),
              ),
            ),
          ],
        );
      },
    );
  }
}

double _phoneWidth(BoxConstraints constraints, double widthFactor, double heightFactor) {
  final byWidth = constraints.maxWidth * widthFactor;
  final byHeight = (constraints.maxHeight * heightFactor) / 1.78;
  return math.min(196, math.min(byWidth, byHeight));
}

class _TaskItem {
  const _TaskItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.title, required this.items});

  final String title;
  final List<_TaskItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items) ...[
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.blueSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, size: 14, color: AppColors.blue),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.check_circle, color: AppColors.green, size: 16),
            ],
          ),
          const SizedBox(height: 7),
        ],
      ],
    );
  }
}

class _MapScreen extends StatelessWidget {
  const _MapScreen();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Color(0xFFE7F3FC)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 78,
          child: CustomPaint(painter: SkylinePainter()),
        ),
        Positioned.fill(child: CustomPaint(painter: RoutePainter())),
        Align(
          alignment: Alignment(0.05, -0.18),
          child: _MapPin(),
        ),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.location_on, size: 52, color: AppColors.blue),
          Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Icon(
              Icons.directions_car_filled,
              size: 15,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetScreen extends StatelessWidget {
  const _BudgetScreen();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.blue,
              size: 16,
            ),
            SizedBox(width: 6),
            Text(
              'Budget',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        SizedBox(
          width: 112,
          height: 112,
          child: CustomPaint(
            painter: GaugePainter(progress: 0.72),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '145 €',
                  style: TextStyle(
                    color: AppColors.blue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'ce mois',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        _ErrorBanner(),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD5D5)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.red, size: 16),
          SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Erreur détectée',
                  style: TextStyle(
                    color: AppColors.red,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Température moteur élevée',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF9A6A74),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({
    required this.color,
    required this.title,
    required this.icon,
    required this.width,
  });

  final Color color;
  final String title;
  final IconData icon;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: math.max(84, width * 0.68),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330E2A4A),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              height: 1.1,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _LicenseCard extends StatelessWidget {
  const _LicenseCard({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: math.max(78, width * 0.62),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2A14325F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.blueSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: AppColors.blue, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5E2F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 7,
                  width: width * 0.28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6EEF6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftBadge extends StatelessWidget {
  const _SoftBadge({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFD7E8FA),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: const Color(0xFF8FB4D6), size: size * 0.48),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.color,
    this.size = 52,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.48),
    );
  }
}
