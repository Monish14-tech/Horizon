import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/services/user_prefs.dart';
import '../../data/services/notification_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _picker = ImagePicker();

  Future<void> _pickProfileImage() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        await UserPrefs.setProfileImagePath(picked.path);
        if (mounted) setState(() {});
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not pick image', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.coral,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  void _editField(String title, String current, Future<void> Function(String) onSave,
      {TextInputType keyboard = TextInputType.text}) {
    final ctrl = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          keyboardType: keyboard,
          autofocus: true,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.violet, foregroundColor: Colors.white),
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await onSave(ctrl.text.trim());
                if (mounted) setState(() {});
              }
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    final bg = isDark ? AppTheme.bgPrimary : const Color(0xFFF4F5FA);
    final profilePath = UserPrefs.profileImagePath;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Settings', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
            Text('Manage your preferences', style: GoogleFonts.inter(fontSize: 13, color: subColor)),
            const SizedBox(height: 28),

            // Avatar + Profile picker
            Center(
              child: Column(children: [
                GestureDetector(
                  onTap: _pickProfileImage,
                  child: Stack(
                    children: [
                      Container(
                        width: 88, height: 88,
                        decoration: BoxDecoration(
                          gradient: profilePath.isEmpty ? AppTheme.gradViolet : null,
                          shape: BoxShape.circle,
                          boxShadow: AppTheme.glowViolet,
                          border: Border.all(color: AppTheme.violet, width: 2),
                        ),
                        child: ClipOval(
                          child: profilePath.isNotEmpty
                              ? Image.file(File(profilePath), fit: BoxFit.cover)
                              : Center(
                                  child: Text(
                                    UserPrefs.userName.isNotEmpty ? UserPrefs.userName[0].toUpperCase() : 'H',
                                    style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white),
                                  ),
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                            color: AppTheme.violet,
                            shape: BoxShape.circle,
                            border: Border.all(color: bg, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(UserPrefs.userName,
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: textColor)),
                GestureDetector(
                  onTap: _pickProfileImage,
                  child: Text('Tap photo to change',
                      style: GoogleFonts.inter(fontSize: 12, color: AppTheme.violet)),
                ),
              ]),
            ),
            const SizedBox(height: 32),

            // Profile Section
            _SectionLabel('Profile', subColor),
            const SizedBox(height: 10),
            _SettingGroup(isDark: isDark, items: [
              _SettingRow(icon: Icons.person_rounded, iconColor: AppTheme.violet,
                  title: 'Name', value: UserPrefs.userName, isDark: isDark,
                  onTap: () => _editField('Your Name', UserPrefs.userName, (v) => UserPrefs.setUserName(v))),
              _SettingRow(icon: Icons.emoji_events_rounded, iconColor: AppTheme.amber,
                  title: 'Primary Goal', value: UserPrefs.primaryGoal, isDark: isDark,
                  onTap: () => _editField('Primary Goal', UserPrefs.primaryGoal, (v) => UserPrefs.setPrimaryGoal(v))),
              _SettingRow(icon: Icons.account_balance_wallet_rounded, iconColor: AppTheme.green,
                  title: 'Budget', value: '₹${UserPrefs.weeklyBudget} / ${UserPrefs.budgetType}', isDark: isDark,
                  onTap: () => _editField('Budget Amount (₹)', UserPrefs.weeklyBudget.toString(), (v) async {
                    final n = int.tryParse(v);
                    if (n != null) await UserPrefs.setWeeklyBudget(n);
                  }, keyboard: TextInputType.number)),
              _SettingRow(icon: Icons.calendar_month_rounded, iconColor: AppTheme.coral,
                  title: 'Next Exam', value: UserPrefs.nextExamName, isDark: isDark,
                  onTap: () => _editField('Exam Name', UserPrefs.nextExamName, (v) => UserPrefs.setNextExamName(v))),
            ]),

            const SizedBox(height: 24),

            // Appearance
            _SectionLabel('Appearance', subColor),
            const SizedBox(height: 10),
            _SettingGroup(isDark: isDark, items: [
              _SwitchRow(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: AppTheme.cyan, title: 'Dark Mode',
                value: isDark, isDark: isDark,
                onChanged: (_) => ref.read(themeProvider.notifier).toggleTheme(),
              ),
            ]),

            const SizedBox(height: 24),

            // Notifications
            _SectionLabel('Notifications', subColor),
            const SizedBox(height: 10),
            _SettingGroup(isDark: isDark, items: [
              _ActionRow(
                icon: Icons.notifications_active_rounded, iconColor: AppTheme.violet,
                title: 'Send Test Notification', subtitle: 'Check if notifications are working',
                isDark: isDark,
                onTap: () async {
                  await NotificationService.showNow(
                    id: 999, title: '✅ HORIZON Notifications Active',
                    body: 'Your productivity reminders are working!',
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Test notification sent!', style: GoogleFonts.inter()),
                      backgroundColor: AppTheme.green,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ));
                  }
                },
              ),
              _ActionRow(
                icon: Icons.schedule_rounded, iconColor: AppTheme.amber,
                title: 'Reschedule Daily Reminders', subtitle: '9 AM, 12 PM, 3 PM, 6 PM check-ins',
                isDark: isDark,
                onTap: () async {
                  await NotificationService.schedulePeriodicReminders();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Daily reminders rescheduled!', style: GoogleFonts.inter()),
                      backgroundColor: AppTheme.violet,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ));
                  }
                },
              ),
            ]),

            const SizedBox(height: 24),

            // About
            _SectionLabel('About', subColor),
            const SizedBox(height: 10),
            _SettingGroup(isDark: isDark, items: [
              _InfoRow(icon: Icons.info_outline_rounded, iconColor: subColor, title: 'App Name', value: 'HORIZON', isDark: isDark),
              _InfoRow(icon: Icons.code_rounded, iconColor: subColor, title: 'Version', value: '2.0.0', isDark: isDark),
              _InfoRow(icon: Icons.business_rounded, iconColor: AppTheme.violet, title: 'Developed By', value: 'MONISH TECH SOLUTIONS', isDark: isDark),
            ]),
          ]),
        ),
      ),
    );
  }
}

Widget _SectionLabel(String label, Color color) => Padding(
  padding: const EdgeInsets.only(left: 4),
  child: Text(label, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.6)),
);

class _SettingGroup extends StatelessWidget {
  final bool isDark;
  final List<Widget> items;
  const _SettingGroup({required this.isDark, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.bgSecondary : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppTheme.border : Colors.black.withOpacity(0.06)),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        children: items.asMap().entries.map((e) {
          final isLast = e.key == items.length - 1;
          return Column(children: [
            e.value,
            if (!isLast) Divider(height: 1, color: isDark ? AppTheme.border : Colors.black.withOpacity(0.05)),
          ]);
        }).toList(),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, value;
  final VoidCallback onTap;
  final bool isDark;

  const _SettingRow({required this.icon, required this.iconColor, required this.title, required this.value, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
      title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      subtitle: Text(value, style: GoogleFonts.inter(fontSize: 12, color: subColor)),
      trailing: Icon(Icons.chevron_right_rounded, color: subColor, size: 18),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value, isDark;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({required this.icon, required this.iconColor, required this.title, required this.value, required this.onChanged, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
      title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: AppTheme.violet),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionRow({required this.icon, required this.iconColor, required this.title, required this.subtitle, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
      title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: subColor)),
      trailing: Icon(Icons.chevron_right_rounded, color: subColor, size: 18),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, value;
  final bool isDark;

  const _InfoRow({required this.icon, required this.iconColor, required this.title, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.10), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
      title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      trailing: Flexible(child: Text(value, textAlign: TextAlign.right, style: GoogleFonts.inter(fontSize: 12, color: subColor, fontWeight: FontWeight.w500))),
    );
  }
}
