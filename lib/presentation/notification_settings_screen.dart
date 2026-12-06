import 'package:material_ui/material_ui.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  static const Color vert = Color(0xFF397D70);

  bool _enabled = NotificationService.enabled;
  bool _sound = NotificationService.sound;
  bool _vibration = NotificationService.vibration;
  int _advance = NotificationService.advanceMinutes;

  String tr(String ar, String fr, String en) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await NotificationService.loadSettings();

    if (!mounted) return;

    setState(() {
      _enabled = NotificationService.enabled;
      _sound = NotificationService.sound;
      _vibration = NotificationService.vibration;
      _advance = NotificationService.advanceMinutes;
    });
  }

  Future<void> _changeEnabled(bool value) async {
    await NotificationService.setEnabled(value);
    if (!mounted) return;
    setState(() => _enabled = value);
  }

  Future<void> _changeSound(bool value) async {
    await NotificationService.setSound(value);
    if (!mounted) return;
    setState(() => _sound = value);
  }

  Future<void> _changeVibration(bool value) async {
    await NotificationService.setVibration(value);
    if (!mounted) return;
    setState(() => _vibration = value);
  }

  Future<void> _changeAdvance(int? value) async {
    if (value == null) return;

    await NotificationService.setAdvanceMinutes(value);
    if (!mounted) return;
    setState(() => _advance = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final surface = colors.surfaceContainerLow;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(
          tr('الإشعارات', 'Notifications', 'Notifications'),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: vert,
              title: Text(
                tr(
                  'تفعيل التذكيرات',
                  'Activer les rappels',
                  'Enable reminders',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                tr(
                  'تلقي تذكيرات مواعيد الأدوية',
                  'Recevoir les rappels des médicaments',
                  'Receive medication reminders',
                ),
              ),
              value: _enabled,
              onChanged: _changeEnabled,
            ),
          ),
          const SizedBox(height: 16),
          Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !_enabled,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: vert,
                      secondary: const Icon(
                        Icons.volume_up_outlined,
                        color: vert,
                      ),
                      title: Text(
                        tr('الصوت', 'Son', 'Sound'),
                      ),
                      value: _sound,
                      onChanged: _changeSound,
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: vert,
                      secondary: const Icon(
                        Icons.vibration,
                        color: vert,
                      ),
                      title: Text(
                        tr('الاهتزاز', 'Vibration', 'Vibration'),
                      ),
                      value: _vibration,
                      onChanged: _changeVibration,
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.alarm_outlined,
                          color: vert,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tr(
                              'وقت التذكير قبل الجرعة',
                              'Rappel avant la prise',
                              'Reminder before dose',
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _advance,
                      dropdownColor: colors.surfaceContainer,
                      style: TextStyle(color: colors.onSurface),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(
                            tr('في الموعد', 'À l’heure', 'At dose time'),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 5,
                          child: Text(
                            tr(
                              '5 دقائق قبل',
                              '5 minutes avant',
                              '5 minutes before',
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 10,
                          child: Text(
                            tr(
                              '10 دقائق قبل',
                              '10 minutes avant',
                              '10 minutes before',
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 15,
                          child: Text(
                            tr(
                              '15 دقيقة قبل',
                              '15 minutes avant',
                              '15 minutes before',
                            ),
                          ),
                        ),
                      ],
                      onChanged: _changeAdvance,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}