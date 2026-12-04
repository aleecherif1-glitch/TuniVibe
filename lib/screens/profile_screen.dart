import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import 'booking_ticket_screen.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.appState, super.key});

  final TuniVibeState appState;

  Future<void> _openAuth(BuildContext context, {required bool signUp}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AuthScreen(appState: appState, signUp: signUp),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final nameController = TextEditingController(text: appState.name);
    final emailController = TextEditingController(text: appState.email);
    final formKey = GlobalKey<FormState>();
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('editProfile')),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: context.tr('fullName')),
                validator: (value) => value == null || value.trim().isEmpty
                    ? context.tr('requiredName')
                    : null,
              ),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: context.tr('email')),
                validator: (value) => value == null || !value.contains('@')
                    ? context.tr('invalidEmail')
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
    if (updated == true) {
      try {
        await appState.updateProfile(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
        );
      } on StateError catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.tr('accountExists'))));
        }
      }
    }
    nameController.dispose();
    emailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final signedIn = appState.isSignedIn;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            children: [
              Text(
                context.tr('myProfile'),
                style: TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(child: Text(context.tr('language'))),
                  DropdownButton<String>(
                    value: appState.languageCode,
                    items: [
                      DropdownMenuItem(
                        value: 'fr',
                        child: Text(context.tr('french')),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(context.tr('english')),
                      ),
                      DropdownMenuItem(
                        value: 'ar',
                        child: Text(context.tr('arabic')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) appState.setLanguageCode(value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB83A2D), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 29,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: Text(
                        signedIn ? appState.name!.trim()[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            signedIn
                                ? appState.name!
                                : context.tr('welcomeProfile'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            signedIn
                                ? appState.email!
                                : context.tr('profileHint'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (signedIn) ...[
                _ProfileAction(
                  icon: Icons.edit_outlined,
                  title: context.tr('editProfile'),
                  onTap: () => _editProfile(context),
                ),
                const SizedBox(height: 9),
                _ProfileAction(
                  icon: Icons.logout_rounded,
                  title: context.tr('logout'),
                  destructive: true,
                  onTap: () async {
                    await appState.signOut();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.tr('loggedOut'))),
                    );
                  },
                ),
              ] else ...[
                _ProfileAction(
                  icon: Icons.login_rounded,
                  title: context.tr('loginAction'),
                  onTap: () => _openAuth(context, signUp: false),
                ),
                const SizedBox(height: 9),
                _ProfileAction(
                  icon: Icons.person_add_alt_1_rounded,
                  title: context.tr('createAccount'),
                  onTap: () => _openAuth(context, signUp: true),
                ),
              ],
              if (signedIn) ...[
                const SizedBox(height: 27),
                Text(
                  context.tr('myBookings').toUpperCase(),
                  style: TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                if (appState.userBookings.isEmpty)
                  Text(
                    context.tr('noBookings'),
                    style: TextStyle(color: Color(0xFF1F2937), fontSize: 13),
                  )
                else
                  ...appState.userBookings.map((booking) {
                    final event = appState.eventForBooking(booking);
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: const Icon(
                          Icons.confirmation_number_outlined,
                          color: Color(0xFFB83A2D),
                        ),
                        title: Text(
                          event?.titleFor(appState.languageCode) ??
                              context.tr('eventUnavailable'),
                        ),
                        subtitle: Text(
                          '${booking.ticketCount} ${context.tr('ticketCount')} · '
                          '${booking.statusLabelFor(appState.languageCode)}',
                        ),
                        trailing: const Icon(Icons.qr_code_rounded),
                        onTap: event == null
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BookingTicketScreen(
                                    booking: booking,
                                    event: event,
                                    appState: appState,
                                  ),
                                ),
                              ),
                      ),
                    );
                  }),
              ],
              const SizedBox(height: 27),
              Text(
                context.tr('aboutApp'),
                style: TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              _ProfileAction(
                icon: Icons.event_available_rounded,
                title: 'TuniVibe',
                subtitle: context.tr('slogan'),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  context.tr('localVersion'),
                  style: TextStyle(color: Color(0xFF1F2937), fontSize: 11),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final foreground = destructive
        ? const Color(0xFFB83A2D)
        : const Color(0xFF1F2937);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: foreground, size: 21),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF1F2937),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
