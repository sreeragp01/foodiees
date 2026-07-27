import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/auth_provider.dart';
import '../../../../l10n/app_localizations.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  final _phoneCtrl = TextEditingController(text: '+91 98765 43210');
  final _dobCtrl   = TextEditingController(text: '01 Jan 1995');

  @override
  void initState() {
    super.initState();
    final auth   = ref.read(authProvider);
    _nameCtrl    = TextEditingController(text: auth.userName ?? '');
    _emailCtrl   = TextEditingController(text: auth.userEmail ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l    = AppLocalizations.of(context);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.editProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          // Avatar
          Center(
            child: Stack(children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark]),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6)),
                  ],
                ),
                child: Center(
                  child: Text(
                    (auth.userName?.isNotEmpty == true
                        ? auth.userName![0].toUpperCase()
                        : 'U'),
                    style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins'),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt,
                      size: 13, color: Colors.white),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 32),

          // Fields
          ...[
            (l.name,   _nameCtrl,  Icons.person_outline,   TextInputType.name),
            (l.email,  _emailCtrl, Icons.email_outlined,   TextInputType.emailAddress),
            ('Phone',  _phoneCtrl, Icons.phone_outlined,   TextInputType.phone),
            ('Date of Birth', _dobCtrl, Icons.cake_outlined, TextInputType.datetime),
          ].map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.$1,
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextField(
                controller: f.$2,
                keyboardType: f.$4,
                style: const TextStyle(fontFamily: 'Poppins'),
                decoration: InputDecoration(
                  prefixIcon: Icon(f.$3,
                      size: 18, color: AppColors.textHint),
                ),
              ),
            ]),
          )),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: const Text('Profile updated! ✅'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ));
              Navigator.pop(context);
            },
            child: Text(l.saveChanges),
          ),
        ]),
      ),
    );
  }
}
