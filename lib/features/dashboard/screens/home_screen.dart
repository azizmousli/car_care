import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:projet_flutter/features/auth/data/auth_repository.dart';
import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/core/widgets/car_painters.dart';
import 'package:projet_flutter/features/dashboard/widgets/module_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/accueil';

  static const _modules = [
    _Module(
      icon: Icons.build_rounded,
      title: 'Entretien',
      subtitle: 'Vidange, filtres, freins',
      color: AppColors.blue,
    ),
    _Module(
      icon: Icons.folder_open_rounded,
      title: 'Papiers',
      subtitle: 'Carte grise, assurance',
      color: Color(0xFF3B78E7),
    ),
    _Module(
      icon: Icons.location_on_rounded,
      title: 'Position',
      subtitle: 'Suivi en temps réel',
      color: Color(0xFF1E88E5),
    ),
    _Module(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Budget',
      subtitle: 'Dépenses et alertes',
      color: Color(0xFF19A15A),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    final user = argument is UserAccount ? argument : null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                28,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A4484), AppColors.navyDeep],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 54,
                    child: CustomPaint(painter: ShieldLogoPainter()),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Car Care',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Votre voiture, sous contrôle',
                          style: TextStyle(
                            color: Color(0xD6FFFFFF),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: _VehicleCard(user: user),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Text(
                'Que souhaitez-vous suivre ?',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Text(
                'Entretien, documents, position et budget de votre véhicule.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              childAspectRatio: 0.78,
              children: [
                for (final module in _modules) _ModuleCard(module: module),
              ],
            ),
            const SizedBox(height: 14),
            const ModuleBanner(
              icon: Icons.speed_rounded,
              title: 'Conduite et météo',
              subtitle: 'Trajets automatiques, score et prévisions',
              route: '/conduite',
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed('/');
                },
                child: const Text('Revoir l\'introduction'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Module {
  const _Module({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.user});

  final UserAccount? user;

  @override
  Widget build(BuildContext context) {
    final account = user;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1414325F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.directions_car_filled_rounded,
                  color: AppColors.blue,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account == null
                        ? 'Mon véhicule'
                        : '${account.vehicleBrand} · ${account.vehicleType}',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    account == null
                        ? 'Ajoutez votre voiture pour suivre son entretien.'
                        : '${account.vehicleYear} · ${account.mileage} km',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module});

  final _Module module;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      shadowColor: const Color(0x1414325F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1414325F),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: module.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(module.icon, color: module.color, size: 22),
              ),
              const Spacer(),
              Text(
                module.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                module.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
