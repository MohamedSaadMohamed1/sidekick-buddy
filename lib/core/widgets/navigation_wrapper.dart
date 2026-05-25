import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/wallets/screens/wallets_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/periodic/screens/periodic_screen.dart';
import '../theme/app_theme.dart';
import '../providers/data_providers.dart';
import '../localization/l10n.dart';
import 'glass_container.dart';
import 'premium_mesh_background.dart';

class NavigationWrapper extends ConsumerStatefulWidget {
  const NavigationWrapper({super.key});

  @override
  ConsumerState<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends ConsumerState<NavigationWrapper> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    WalletsScreen(),
    TransactionsScreen(),
    PeriodicScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;

    return PremiumMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(vertical: 8),
            borderRadius: 24,
            borderColor: AppColors.cardBorder.withOpacity(0.5),
            gradientColors: [
              AppColors.cardBackground.withOpacity(0.65),
              AppColors.background.withOpacity(0.75),
            ],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(icon: Icons.grid_view_rounded, label: L10n.translate('nav_home', language), index: 0),
                _buildNavItem(icon: Icons.account_balance_wallet_rounded, label: L10n.translate('nav_assets', language), index: 1),
                _buildNavItem(icon: Icons.receipt_long_rounded, label: L10n.translate('nav_transactions', language), index: 2),
                _buildNavItem(icon: Icons.calendar_today_rounded, label: L10n.translate('nav_periodic', language), index: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    final activeColor = AppColors.neonPurple;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: 200.ms,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isSelected ? activeColor.withOpacity(0.15) : Colors.transparent,
            ),
            child: Icon(
              icon,
              color: isSelected ? AppColors.neonMint : AppColors.textSecondary,
              size: 24,
            ).animate(target: isSelected ? 1.0 : 0.0).scale(begin: const Offset(1.0, 1.0), end: const Offset(1.15, 1.15)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
