import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/settings_providers.dart';
import '../../../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _languages = [
    ('en', '🇬🇧', 'English',  'English'),
    ('hi', '🇮🇳', 'हिंदी',     'Hindi'),
    ('ar', '🇸🇦', 'العربية',   'Arabic'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l      = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final theme  = ref.watch(themeProvider);
    final isDark = theme == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Language ──────────────────────────────────────────
          _Header(l.language),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: List.generate(_languages.length, (i) {
                final lang   = _languages[i];
                final active = locale.languageCode == lang.$1;
                return Column(children: [
                  ListTile(
                    leading: Text(lang.$2,
                        style: const TextStyle(fontSize: 26)),
                    title: Row(children: [
                      Text(lang.$3,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Text('(${lang.$4})',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ]),
                    trailing: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? AppColors.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: active
                              ? AppColors.primary
                              : AppColors.divider,
                          width: 2,
                        ),
                      ),
                      child: active
                          ? const Icon(Icons.check,
                              size: 13, color: Colors.white)
                          : null,
                    ),
                    onTap: () {
                      ref
                          .read(localeProvider.notifier)
                          .setLocale(lang.$1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Language changed to ${lang.$4}'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(10)),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  if (i < _languages.length - 1)
                    const Divider(height: 1, indent: 60),
                ]);
              }),
            ),
          ),
          const SizedBox(height: 20),

          // ── Appearance ────────────────────────────────────────
          _Header(l.appearance),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(children: [
              SwitchListTile(
                secondary: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceVariant
                        : const Color(0xFFF3E5F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isDark
                        ? Icons.dark_mode
                        : Icons.light_mode_outlined,
                    size: 18,
                    color: isDark
                        ? Colors.white70
                        : const Color(0xFF7B1FA2),
                  ),
                ),
                title: Text(l.darkMode,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                subtitle: Text(
                  isDark ? 'Dark theme is on' : 'Light theme is on',
                  style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 12),
                ),
                value: isDark,
                activeColor: AppColors.primary,
                onChanged: (_) =>
                    ref.read(themeProvider.notifier).toggle(),
                dense: true,
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                dense: true,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                      Icons.brightness_auto_outlined,
                      size: 18),
                ),
                title: const Text('Use System Theme',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                trailing: Radio<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: theme,
                  activeColor: AppColors.primary,
                  onChanged: (v) =>
                      ref.read(themeProvider.notifier).setTheme(v!),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Notifications ─────────────────────────────────────
          _Header(l.notifications),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(children: [
              _Toggle(Icons.local_offer_outlined, 'Offers & Promotions',
                  const Color(0xFFFFF3E0), const Color(0xFFF57C00)),
              const Divider(height: 1, indent: 56),
              _Toggle(Icons.delivery_dining_outlined,
                  'Order Updates', AppColors.infoLight, AppColors.info),
              const Divider(height: 1, indent: 56),
              _Toggle(Icons.star_outline, 'Rating Reminders',
                  AppColors.accentLight, AppColors.accent),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Support ───────────────────────────────────────────
          _Header('Support'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(children: [
              _MenuTile(Icons.help_outline, l.helpSupport,
                  AppColors.infoLight, AppColors.info),
              const Divider(height: 1, indent: 56),
              _MenuTile(Icons.policy_outlined, l.privacyPolicy,
                  AppColors.successLight, AppColors.success),
              const Divider(height: 1, indent: 56),
              _MenuTile(Icons.info_outline, l.aboutApp,
                  AppColors.primarySurface, AppColors.primary),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Cache ─────────────────────────────────────────────
          _Header('Data'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.delete_outline,
                    color: AppColors.error, size: 18),
              ),
              title: const Text('Clear Cache',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
              subtitle: const Text('Free up storage space',
                  style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 12)),
              trailing: const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textHint),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cache cleared!'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Column(children: [
              const Text('Foody',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      fontSize: 16)),
              Text('Version 1.0.0',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall),
            ]),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(color: AppColors.textSecondary));
}

class _Toggle extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color bg, fg;
  const _Toggle(this.icon, this.label, this.bg, this.fg);
  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  bool _val = true;
  @override
  Widget build(BuildContext context) => SwitchListTile(
        dense: true,
        secondary: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: widget.bg,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(widget.icon, size: 18, color: widget.fg),
        ),
        title: Text(widget.label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        value: _val,
        activeColor: AppColors.primary,
        onChanged: (v) => setState(() => _val = v),
      );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg, fg;
  const _MenuTile(this.icon, this.label, this.bg, this.fg);
  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: fg),
        ),
        title: Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right,
            size: 18, color: AppColors.textHint),
        onTap: () {},
      );
}
