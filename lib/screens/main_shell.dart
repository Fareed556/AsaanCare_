import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../repositories/health_repository.dart';
import '../repositories/local_health_repository.dart';
import '../theme/app_colors.dart';
import '../utils/route_visibility.dart';
import '../widgets/common/app_loading.dart';
import 'appointments/my_appointments_screen.dart';
import 'health/health_dashboard_screen.dart';
import 'home/home_screen.dart';
import 'payments/payments_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final HealthRepository _healthRepository = LocalHealthRepository();
  final Map<int, Widget> _builtTabs = {};

  void _selectTab(int index) {
    _ensureTabBuilt(index);
    setState(() => _currentIndex = index);
  }

  void _ensureTabBuilt(int index) {
    if (_builtTabs.containsKey(index)) return;
    switch (index) {
      case 0:
        _builtTabs[0] = _KeepAliveTab(
          child: HomeScreen(
            isTabVisible: () => _currentIndex == 0,
            onProfileTap: () => _selectTab(4),
            onHealthTap: () => _selectTab(2),
            onAppointmentsTap: () => _selectTab(1),
          ),
        );
      case 1:
        _builtTabs[1] = const _KeepAliveTab(child: MyAppointmentsScreen());
      case 2:
        _builtTabs[2] = _KeepAliveTab(
          child: HealthDashboardScreen(repository: _healthRepository),
        );
      case 3:
        _builtTabs[3] = _KeepAliveTab(child: PaymentsScreen());
      case 4:
        _builtTabs[4] = const _KeepAliveTab(child: ProfileScreen());
    }
  }

  @override
  void initState() {
    super.initState();
    _ensureTabBuilt(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: List.generate(
          5,
          (index) {
            final tab = _builtTabs[index];
            if (tab == null) return const _PendingTab();
            return RouteVisibilityScope(
              isVisible: _currentIndex == index,
              child: Offstage(
                offstage: _currentIndex != index,
                child: IgnorePointer(
                  ignoring: _currentIndex != index,
                  child: tab,
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
        items: List.generate(5, (index) {
          final icons = [
            Iconsax.home_2,
            Iconsax.calendar,
            Iconsax.heart,
            Iconsax.wallet_3,
            Iconsax.user,
          ];
          final labels = [
            'Home',
            'Appointments',
            'Health',
            'Payments',
            'Profile',
          ];
          final selected = _currentIndex == index;
          return BottomNavigationBarItem(
            icon: AnimatedScale(
              scale: selected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Icon(icons[index]),
            ),
            label: labels[index],
          );
        }),
      ),
    );
  }
}

class _PendingTab extends StatelessWidget {
  const _PendingTab();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: Center(child: _PendingSpinner()),
    );
  }
}

class _PendingSpinner extends StatelessWidget {
  const _PendingSpinner();

  @override
  Widget build(BuildContext context) => AppLoading.indicator();
}

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child});

  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
