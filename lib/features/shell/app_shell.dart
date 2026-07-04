import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _routes = [
    '/dashboard', '/study', '/expense', '/goals', '/chat',
  ];

  void _onTap(int index) {
    if (index == 4) {
      // "More" — show a bottom sheet
      _showMoreSheet();
      return;
    }
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }

  void _showMoreSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.bgSecondary : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('More', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _moreItem(Icons.bar_chart_rounded, 'Analytics', () { Navigator.pop(context); context.go('/analytics'); }),
            _moreItem(Icons.notifications_rounded, 'Reminders', () { Navigator.pop(context); context.go('/reminders'); }),
            _moreItem(Icons.settings_rounded, 'Settings', () { Navigator.pop(context); context.go('/settings'); }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _moreItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.violet.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.violet, size: 20),
      ),
      title: Text(label, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.bgSecondary : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppTheme.border : Colors.black.withOpacity(0.06),
              width: 1,
            ),
          ),
          boxShadow: isDark ? [] : [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, -4)),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex.clamp(0, 3),
          backgroundColor: Colors.transparent,
          indicatorColor: AppTheme.violet.withOpacity(0.12),
          height: 68,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: _onTap,
          destinations: [
            _navDest(Icons.grid_view_rounded, 'Home', 0),
            _navDest(Icons.menu_book_rounded, 'Study', 1),
            _navDest(Icons.account_balance_wallet_rounded, 'Finance', 2),
            _navDest(Icons.track_changes_rounded, 'Goals', 3),
            _navDestMore(),
          ],
        ),
      ),
    );
  }

  NavigationDestination _navDest(IconData icon, String label, int idx) {
    final selected = _currentIndex == idx;
    return NavigationDestination(
      icon: Icon(icon, size: 22),
      selectedIcon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.violet.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.violet, size: 20),
      ),
      label: label,
    );
  }

  NavigationDestination _navDestMore() {
    return const NavigationDestination(
      icon: Icon(Icons.more_horiz_rounded, size: 22),
      label: 'More',
    );
  }
}
