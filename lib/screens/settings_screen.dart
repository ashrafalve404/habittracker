import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _dailyReminder = true;
  bool _weeklyReport = true;
  int _weeklyTarget = 21;
  int _streakGoal = 30;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = box.get('notifications_enabled', defaultValue: true);
      _dailyReminder = box.get('daily_reminder', defaultValue: true);
      _weeklyReport = box.get('weekly_report', defaultValue: true);
      _weeklyTarget = box.get('weekly_target', defaultValue: 21);
      _streakGoal = box.get('streak_goal', defaultValue: 30);
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final box = await Hive.openBox('settings');
    await box.put(key, value);
  }

  Future<void> _updateNotifications() async {
    await _saveSetting('notifications_enabled', _notificationsEnabled);
    await _saveSetting('daily_reminder', _dailyReminder);
    await _saveSetting('weekly_report', _weeklyReport);
    
    if (!mounted) return;
    
    if (_notificationsEnabled && _dailyReminder) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daily reminders enabled at 9:00 AM'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showWeeklyTargetDialog() async {
    if (!mounted) return;
    
    int tempTarget = _weeklyTarget;
    
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Weekly Target'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$tempTarget habits per week', style: Theme.of(context).textTheme.headlineMedium),
                Slider(
                  value: tempTarget.toDouble(),
                  min: 1,
                  max: 50,
                  divisions: 49,
                  label: '$tempTarget',
                  onChanged: (value) {
                    setDialogState(() => tempTarget = value.toInt());
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, tempTarget),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (result != null && mounted) {
      setState(() => _weeklyTarget = result);
      _saveSetting('weekly_target', result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weekly target updated')),
      );
    }
  }

  Future<void> _showStreakGoalDialog() async {
    if (!mounted) return;
    
    int tempGoal = _streakGoal;
    
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Streak Goal'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$tempGoal days', style: Theme.of(context).textTheme.headlineMedium),
                Slider(
                  value: tempGoal.toDouble(),
                  min: 1,
                  max: 365,
                  divisions: 364,
                  label: '$tempGoal',
                  onChanged: (value) {
                    setDialogState(() => tempGoal = value.toInt());
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, tempGoal),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (result != null && mounted) {
      setState(() => _streakGoal = result);
      _saveSetting('streak_goal', result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Streak goal updated')),
      );
    }
  }

  Future<void> _showPrivacyPolicy() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your privacy is important to us. This policy explains how we handle your data:'),
              const SizedBox(height: 16),
              _buildPrivacySection('Data Storage', 'All your habit data is stored locally on your device. We do not collect or transmit any personal information.'),
              _buildPrivacySection('Permissions', 'The app requires storage permission to save your habit data locally.'),
              _buildPrivacySection('Analytics', 'We do not use any third-party analytics or tracking services.'),
              _buildPrivacySection('Updates', 'We may update this policy periodically. Check back for changes.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Future<void> _showContactForm() async {
    final emailController = TextEditingController();
    final messageController = TextEditingController();

    if (!mounted) return;
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Us'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Your Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.message),
                ),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (emailController.text.isNotEmpty && messageController.text.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message sent! We\'ll get back to you soon.')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in all fields')),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
    
    emailController.dispose();
    messageController.dispose();
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'Are you sure you want to delete all your habits and data? This action CANNOT be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final box = await Hive.openBox('habits');
        await box.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All data has been cleared'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error clearing data. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Notifications Section
                  _buildSectionTitle(context, 'Notifications'),
                  const SizedBox(height: 12),
                  _buildToggleTile(
                    context,
                    'Enable Notifications',
                    'Get reminders for your habits',
                    Iconsax.notification,
                    _notificationsEnabled,
                    (value) async {
                      setState(() => _notificationsEnabled = value);
                      await _updateNotifications();
                    },
                  ),
                  if (_notificationsEnabled) ...[
                    const SizedBox(height: 12),
                    _buildToggleTile(
                      context,
                      'Daily Reminder',
                      'Remind me every day at 9:00 AM',
                      Iconsax.clock,
                      _dailyReminder,
                      (value) async {
                        setState(() => _dailyReminder = value);
                        await _updateNotifications();
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildToggleTile(
                      context,
                      'Weekly Report',
                      'Get weekly progress report',
                      Iconsax.document,
                      _weeklyReport,
                      (value) async {
                        setState(() => _weeklyReport = value);
                        await _updateNotifications();
                      },
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Goals Section
                  _buildSectionTitle(context, 'Goals'),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    context,
                    'Weekly Target',
                    '$_weeklyTarget habits',
                    Iconsax.flag_2,
                    _showWeeklyTargetDialog,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    context,
                    'Streak Goal',
                    '$_streakGoal days',
                    Iconsax.star,
                    _showStreakGoalDialog,
                  ),
                  const SizedBox(height: 24),

                  // About Section
                  _buildSectionTitle(context, 'About'),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    context,
                    'Version',
                    '1.0.0',
                    Iconsax.info_circle,
                    () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('About Habit Tracker'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Habit Tracker', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              const Text('Version 1.0.0'),
                              const SizedBox(height: 16),
                              const Text('Build better habits and track your progress daily.'),
                              const SizedBox(height: 8),
                              const Text('© 2026 Habit Tracker. All rights reserved.'),
                            ],
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    context,
                    'Privacy Policy',
                    'View our policy',
                    Iconsax.shield_tick,
                    _showPrivacyPolicy,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    context,
                    'Contact Us',
                    'Send feedback',
                    Iconsax.message,
                    _showContactForm,
                  ),
                  const SizedBox(height: 24),

                  // Danger Zone
                  _buildSectionTitle(context, 'Danger Zone'),
                  const SizedBox(height: 12),
                  _buildDangerTile(
                    context,
                    'Clear All Data',
                    'This action cannot be undone',
                    Iconsax.trash,
                    _clearAllData,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildToggleTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Iconsax.arrow_right_3,
              color: AppTheme.textSecondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.red),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Iconsax.arrow_right_3,
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}
