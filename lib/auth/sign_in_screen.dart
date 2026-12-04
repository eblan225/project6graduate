import 'package:material_ui/material_ui.dart';

import '../ui/app_theme.dart';
import 'degree_cover.dart';
import 'google_auth.dart';
import 'google_button.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key, required this.auth, required this.onGuest});
  final GoogleAuth auth;
  final VoidCallback onGuest;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final actions = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Open your planner',
                style: TextStyle(
                  color: AppStyle.ink,
                  fontSize: compact ? 30 : 37,
                  height: 1.08,
                  letterSpacing: -1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Map your courses and build a schedule for each semester.',
                style: TextStyle(
                  color: AppStyle.muted,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: auth.busy ? null : onGuest,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text('Explore without signing in'),
              ),
              const SizedBox(height: 12),
              googleButton(
                onPressed: auth.ready && !auth.busy ? auth.signIn : null,
              ),
              if (!auth.configured)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Google sign-in is awaiting app setup.',
                    style: TextStyle(color: AppStyle.muted),
                  ),
                ),
              if (auth.busy)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (auth.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      auth.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: AppStyle.rule),
              const SizedBox(height: 14),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.devices_outlined, color: AppStyle.muted, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Schedules and degree-plan inputs stay on this device. Goals last for this session; nothing syncs to an account or cloud service.',
                      style: TextStyle(
                        color: AppStyle.muted,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              if (auth.configured)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Signing in shares your Google profile and email.',
                    style: TextStyle(color: AppStyle.muted, fontSize: 13),
                  ),
                ),
            ],
          );
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 20 : 42,
              vertical: compact ? 18 : 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const GraduateMark(size: 42),
                        const SizedBox(width: 8),
                        const Text(
                          'Graduate!',
                          style: TextStyle(
                            fontSize: 27,
                            color: AppStyle.ink,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 16 : 22),
                    const Divider(height: 1, color: AppStyle.rule),
                    SizedBox(height: compact ? 20 : 38),
                    if (compact) ...[
                      const DegreeCover(compact: true),
                      const SizedBox(height: 26),
                      actions,
                    ] else
                      Row(
                        children: [
                          const Expanded(
                            flex: 6,
                            child: DegreeCover(compact: false),
                          ),
                          SizedBox(
                            width: constraints.maxWidth > 1000 ? 64 : 32,
                          ),
                          Expanded(flex: 5, child: actions),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.child, this.auth});
  final Widget child;
  final GoogleAuth? auth;
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final GoogleAuth auth;
  bool guest = false;
  @override
  void initState() {
    super.initState();
    auth = widget.auth ?? GoogleAuth();
    auth.initialize();
  }

  @override
  void dispose() {
    auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (context, _) {
      if (!guest && auth.user == null) {
        return SignInScreen(
          auth: auth,
          onGuest: () => setState(() => guest = true),
        );
      }
      return Column(
        children: [
          SafeArea(
            bottom: false,
            child: Material(
              color: AppStyle.surface,
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppStyle.border)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  leading: const GraduateMark(size: 42),
                  title: Text(
                    guest
                        ? 'Guest preview'
                        : auth.user!.displayName ?? 'Google account',
                  ),
                  subtitle: guest ? null : Text(auth.user!.email),
                  trailing: TextButton(
                    onPressed: auth.busy
                        ? null
                        : () async {
                            if (guest) {
                              final ended = await auth.endGuestSession();
                              if (!mounted || !ended) return;
                              setState(() => guest = false);
                            } else {
                              await auth.signOut();
                            }
                          },
                    child: Text(guest ? 'End guest preview' : 'Sign out'),
                  ),
                ),
              ),
            ),
          ),
          if (auth.error != null) Text(auth.error!),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AbsorbPointer(absorbing: auth.busy, child: widget.child),
                if (auth.busy)
                  const ColoredBox(
                    color: Color(0x66000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
