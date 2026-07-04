import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/reminder_model.dart';
import '../../widgets/glass_card.dart';

import '../../data/services/notification_service.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  
  String _selectedEmoji = '🔔';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  RepeatType _selectedRepeat = RepeatType.daily;
  
  final List<String> _emojis = ['🔔','📚','💧','🏃','💪','😴','💊','📝','🎯','🍎','☕','🧘','📖','💰','🚗','🌟'];

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a title', style: GoogleFonts.inter()),
          backgroundColor: AppTheme.coral,
        ),
      );
      return;
    }
    
    final reminder = Reminder(
      id: 'rem-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      emoji: _selectedEmoji,
      note: _noteCtrl.text.trim(),
      hour: _selectedTime.hour,
      minute: _selectedTime.minute,
      repeat: _selectedRepeat,
      active: true,
      createdAt: DateTime.now(),
    );
    
    Hive.box<Reminder>('reminders').add(reminder);
    
    // Schedule the local push notification
    NotificationService.scheduleReminder(reminder);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reminder saved!', style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppTheme.green,
      ),
    );
    
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Reminder', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji Picker
            Text('ICON', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((e) => GestureDetector(
                onTap: () => setState(() => _selectedEmoji = e),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: _selectedEmoji == e ? AppTheme.violet.withOpacity(0.3) : AppTheme.surface,
                    border: Border.all(
                      color: _selectedEmoji == e ? AppTheme.violet : AppTheme.border,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text(e, style: const TextStyle(fontSize: 20))),
                ),
              )).toList(),
            ),
            
            const SizedBox(height: 24),
            
            // Title
            Text('TITLE', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleCtrl,
              style: GoogleFonts.inter(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'e.g. Drink Water, Study Java...',
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Note
            Text('NOTE (OPTIONAL)', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              style: GoogleFonts.inter(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Add a short description...',
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Time & Repeat
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TIME', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime,
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: AppTheme.violet,
                                    onPrimary: Colors.white,
                                    surface: AppTheme.bgSecondary,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (time != null) {
                            setState(() => _selectedTime = time);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: AppTheme.radiusElement,
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime.format(context),
                                style: GoogleFonts.inter(fontSize: 15, color: Colors.white),
                              ),
                              const Icon(Icons.access_time_rounded, color: AppTheme.textMuted, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('REPEAT', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: AppTheme.radiusElement,
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<RepeatType>(
                            value: _selectedRepeat,
                            isExpanded: true,
                            dropdownColor: AppTheme.bgSecondary,
                            style: GoogleFonts.inter(fontSize: 15, color: Colors.white),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textMuted),
                            items: RepeatType.values.map((rt) {
                              String label = '';
                              switch (rt) {
                                case RepeatType.once: label = 'Once'; break;
                                case RepeatType.daily: label = 'Daily'; break;
                                case RepeatType.weekdays: label = 'Weekdays'; break;
                                case RepeatType.weekly: label = 'Weekly'; break;
                              }
                              return DropdownMenuItem(
                                value: rt,
                                child: Text(label),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedRepeat = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('✓ Save Reminder'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
