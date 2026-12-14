import 'dart:async';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;
import '../models/profile.dart';

class ContactSection extends StatefulComponent {
  final Profile profile;

  const ContactSection({required this.profile, super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  void _copyEmail(String email) {
    if (!kIsWeb) return;
    try {
      web.window.navigator.clipboard.writeText(email);
    } catch (_) {}
    _resetTimer?.cancel();
    setState(() => _copied = true);
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  String _whatsappUrl(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    final message = Uri.encodeComponent(
      'Hi Mohamed, I came across your portfolio and would like to connect.',
    );
    return 'https://wa.me/$digits?text=$message';
  }

  @override
  Component build(BuildContext context) {
    final profile = component.profile;
    final displayEmail = profile.email.trim().isNotEmpty
        ? profile.email.trim()
        : 'hello@imilham.com';
    final waUrl = _whatsappUrl(profile.whatsapp);

    return section(
      id: 'contact',
      classes: 'py-24 px-6 bg-transparent border-t border-[#1A1A22]/60',
      [
        div(classes: 'max-w-5xl mx-auto space-y-12 text-center', [
          // Header
          div(classes: 'space-y-4 max-w-2xl mx-auto', [
            span(
              classes:
                  'text-xs font-semibold text-[#AB4AFF] uppercase tracking-wider',
              [Component.text("Let's Collaborate")],
            ),
            h2(
              classes:
                  'text-3xl sm:text-5xl font-extrabold tracking-tight text-white',
              [
                Component.text('Ready to Build Something '),
                span(classes: 'text-[#AB4AFF]', [Component.text('Extraordinary?')]),
              ],
            ),
            p(
              classes: 'text-base sm:text-lg text-[#8A8A93] leading-relaxed',
              [
                Component.text(
                  'Whether you have an ambitious mobile app concept, an architecture consultation, or a contract opportunity, my inbox is always open.',
                ),
              ],
            ),
          ]),

          // Contact Box
          div(
            classes:
                'p-8 sm:p-12 rounded-3xl bg-gradient-to-b from-[#121216] to-[#0D0D10] border border-[#2A2A36] max-w-xl mx-auto space-y-8 shadow-2xl',
            [
              div(classes: 'space-y-3', [
                div(
                  classes: 'text-xs uppercase tracking-wider text-[#8A8A93]',
                  [Component.text('Direct Inquiries')],
                ),
                div(classes: 'flex flex-wrap items-center justify-center gap-3', [
                  a(
                    href: 'mailto:$displayEmail',
                    classes:
                        'text-xl sm:text-2xl font-bold text-white hover:text-[#AB4AFF] transition-colors',
                    [Component.text(displayEmail)],
                  ),
                  button(
                    [Component.text(_copied ? 'Copied ✓' : 'Copy')],
                    onClick: () => _copyEmail(displayEmail),
                    classes: _copied
                        ? 'px-3 py-1 rounded-lg text-xs font-semibold bg-emerald-500/15 text-emerald-300 border border-emerald-500/40 transition-all cursor-pointer'
                        : 'px-3 py-1 rounded-lg text-xs font-semibold bg-[#1A1A22] hover:bg-[#2A2A36] text-[#C4C4CC] hover:text-white border border-[#2A2A36] transition-all cursor-pointer',
                    attributes: {'aria-label': 'Copy email address'},
                  ),
                ]),
              ]),

              div(classes: 'flex flex-wrap justify-center gap-3', [
                if (waUrl.isNotEmpty)
                  a(
                    href: waUrl,
                    target: Target.blank,
                    classes:
                        'px-4 py-2 rounded-xl text-xs font-semibold bg-emerald-500/10 text-emerald-300 hover:bg-emerald-500/20 border border-emerald-500/30 transition-all',
                    [Component.text('WhatsApp ↗')],
                  ),
                if (profile.github.isNotEmpty)
                  _socialLink('GitHub', profile.github),
                if (profile.linkedin.isNotEmpty)
                  _socialLink('LinkedIn', profile.linkedin),
                if (profile.twitter.isNotEmpty)
                  _socialLink('Twitter / X', profile.twitter),
              ]),

              div(classes: 'pt-4 border-t border-[#1A1A22] text-xs text-[#8A8A93]', [
                Component.text(
                    '📍 Based in ${profile.location.isNotEmpty ? profile.location : "Colombo, Sri Lanka"} • Remote Worldwide'),
              ]),
            ],
          ),
        ]),
      ],
    );
  }

  Component _socialLink(String title, String url) {
    return a(
      href: url,
      target: Target.blank,
      classes:
          'px-4 py-2 rounded-xl text-xs font-semibold bg-[#1A1A22] text-[#C4C4CC] hover:text-white hover:bg-[#2A2A36] border border-[#2A2A36] transition-all',
      [Component.text(title)],
    );
  }
}
