import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/reminder_model.dart';
import '../../widgets/glass_card.dart';
import '../../data/services/notification_service.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Custom Reminders', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Reminder>('reminders').listenable(),
        builder: (context, Box<Reminder> box, _) {
          if (box.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 16),
                  Text('No reminders yet', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Push notifications that wake you up when it matters', 
                    style: GoogleFonts.inter(color: AppTheme.textMuted)),
                ],
              ),
            );
          }

          final reminders = box.values.toList();
          // Sort by time
          reminders.sort((a, b) => a.hour.compareTo(b.hour));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reminders.length,
            itemBuilder: (context, index) {
              final r = reminders[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(r.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.title,
                              style: GoogleFonts.outfit(
                                fontSize: 16, 
                                fontWeight: FontWeight.w600,
                                color: r.active ? AppTheme.textPrimary : AppTheme.textMuted,
                              ),
                            ),
                            if (r.note.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                r.note,
                                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text('🕒 ${r.formattedTime}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                                const SizedBox(width: 12),
                                Text('🔄 ${r.repeatLabel}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: r.active,
                        onChanged: (val) {
                          r.active = val;
                          r.save();
                          if (val) {
                            NotificationService.scheduleReminder(r);
                          } else {
                            NotificationService.cancelReminder(r);
                          }
                        },
                        activeColor: AppTheme.violet,
                        activeTrackColor: AppTheme.violet.withOpacity(0.3),
                        inactiveTrackColor: AppTheme.bgTertiary,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.coral, size: 20),
                        onPressed: () => _confirmDelete(context, r),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/reminders/add'),
        backgroundColor: AppTheme.violet,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('New Reminder', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Reminder r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        title: Text('Delete Reminder?', style: GoogleFonts.outfit()),
        content: Text('Are you sure you want to delete "${r.title}"?', style: GoogleFonts.inter(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textMuted)),
          ),
          TextButton(
            onPressed: () {
              NotificationService.cancelReminder(r);
              r.delete();
              Navigator.pop(ctx);
            },
            child: Text('Delete', style: GoogleFonts.inter(color: AppTheme.coral, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
