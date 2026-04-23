import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _mealReminders = true;
  bool _workoutReminders = true;
  bool _goalAchievements = true;
  bool _weeklyReports = true;
  bool _adminMessages = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications = prefs.getBool('notif_push') ?? true;
      _mealReminders = prefs.getBool('notif_meal') ?? true;
      _workoutReminders = prefs.getBool('notif_workout') ?? true;
      _goalAchievements = prefs.getBool('notif_goals') ?? true;
      _weeklyReports = prefs.getBool('notif_weekly') ?? true;
      _adminMessages = prefs.getBool('notif_admin') ?? true;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFFF59E0B).withOpacity(0.2), const Color(0xFFF59E0B).withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Color(0xFFF59E0B), size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stay Updated',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your notification preferences',
                          style: GoogleFonts.inter(
                            color: AppTheme.textGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Push Notifications Master Switch
            Text(
              'General',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),

            _NotificationToggle(
              icon: Icons.notifications_rounded,
              title: 'Push Notifications',
              subtitle: 'Enable or disable all push notifications',
              value: _pushNotifications,
              color: const Color(0xFFF59E0B),
              onChanged: (value) {
                setState(() => _pushNotifications = value);
                _savePreference('notif_push', value);
              },
            ),

            const SizedBox(height: 32),

            // Notification Types
            Text(
              'Notification Types',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),

            _NotificationToggle(
              icon: Icons.restaurant_rounded,
              title: 'Meal Reminders',
              subtitle: 'Get reminded to log your meals',
              value: _mealReminders && _pushNotifications,
              color: const Color(0xFFFF6B35),
              enabled: _pushNotifications,
              onChanged: (value) {
                setState(() => _mealReminders = value);
                _savePreference('notif_meal', value);
              },
            ),

            const SizedBox(height: 12),

            _NotificationToggle(
              icon: Icons.fitness_center_rounded,
              title: 'Workout Reminders',
              subtitle: 'Get reminded about your workout schedule',
              value: _workoutReminders && _pushNotifications,
              color: AppTheme.primary,
              enabled: _pushNotifications,
              onChanged: (value) {
                setState(() => _workoutReminders = value);
                _savePreference('notif_workout', value);
              },
            ),

            const SizedBox(height: 12),

            _NotificationToggle(
              icon: Icons.emoji_events_rounded,
              title: 'Goal Achievements',
              subtitle: 'Celebrate when you reach your goals',
              value: _goalAchievements && _pushNotifications,
              color: const Color(0xFFF59E0B),
              enabled: _pushNotifications,
              onChanged: (value) {
                setState(() => _goalAchievements = value);
                _savePreference('notif_goals', value);
              },
            ),

            const SizedBox(height: 12),

            _NotificationToggle(
              icon: Icons.bar_chart_rounded,
              title: 'Weekly Reports',
              subtitle: 'Receive weekly progress summaries',
              value: _weeklyReports && _pushNotifications,
              color: const Color(0xFF3B82F6),
              enabled: _pushNotifications,
              onChanged: (value) {
                setState(() => _weeklyReports = value);
                _savePreference('notif_weekly', value);
              },
            ),

            const SizedBox(height: 12),

            _NotificationToggle(
              icon: Icons.admin_panel_settings_rounded,
              title: 'Admin Messages',
              subtitle: 'Important updates from the team',
              value: _adminMessages && _pushNotifications,
              color: const Color(0xFF7C3AED),
              enabled: _pushNotifications,
              onChanged: (value) {
                setState(() => _adminMessages = value);
                _savePreference('notif_admin', value);
              },
            ),

            const SizedBox(height: 32),

            // Info Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can change these settings anytime. Some notifications may still appear for important account updates.',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.5,
                      ),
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

class _NotificationToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color color;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _NotificationToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    this.enabled = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: AppTheme.textGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeColor: color,
              inactiveThumbColor: AppTheme.textGrey2,
              inactiveTrackColor: AppTheme.textGrey2.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}
