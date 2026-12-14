import 'dart:async';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../core/services/firebase_service.dart';
import '../core/utils/drive_utils.dart';
import '../models/portfolio_items.dart';
import '../models/profile.dart';
import 'ui_icons.dart';

class ContactSection extends StatefulComponent {
  final Profile profile;

  const ContactSection({required this.profile, super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  static const List<String> _followUpOptions = [
    'Mobile App Project',
    'Flutter Consultation',
    'Contract / Job Role',
    'General Inquiry',
  ];

  bool _copied = false;
  Timer? _resetTimer;

  // Contact form state
  String _name = '';
  String _email = '';
  String _followUpType = _followUpOptions.first;
  String _message = '';
  String _honeypot = '';

  bool _isSubmitting = false;
  String _formError = '';
  bool _submitSuccess = false;
  bool _showMailFallback = false;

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

  String _readTurnstileToken() {
    if (!kIsWeb) return '';
    try {
      final inputEl = web.document.querySelector(
        '#cf-turnstile-box input[name="cf-turnstile-response"]',
      );
      if (inputEl != null) {
        return (inputEl as web.HTMLInputElement).value.trim();
      }
    } catch (_) {}
    return '';
  }

  void _resetTurnstileWidget() {
    if (!kIsWeb) return;
    try {
      web.window.dispatchEvent(web.Event('reset-turnstile'));
    } catch (_) {}
  }

  String _buildFallbackMailto(String targetEmail) {
    final subject = Uri.encodeComponent('[$_followUpType] Inquiry from $_name');
    final body = Uri.encodeComponent(
      'Name: $_name\nEmail: $_email\nTopic: $_followUpType\n\n$_message',
    );
    return 'mailto:$targetEmail?subject=$subject&body=$body';
  }

  void _handleSubmit() async {
    if (_honeypot.isNotEmpty) {
      // Silently ignore bot submissions
      setState(() => _submitSuccess = true);
      return;
    }

    final trimmedName = _name.trim();
    final trimmedEmail = _email.trim();
    final trimmedMessage = _message.trim();

    if (trimmedName.isEmpty) {
      setState(() => _formError = 'Please enter your name.');
      return;
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(trimmedEmail)) {
      setState(() => _formError = 'Please enter a valid email address.');
      return;
    }
    if (trimmedMessage.length < 10) {
      setState(() => _formError = 'Please share a brief message (at least 10 characters).');
      return;
    }

    final siteKey = component.profile.turnstileSiteKey.trim();
    String turnstileToken = '';
    if (siteKey.isNotEmpty) {
      turnstileToken = _readTurnstileToken();
      if (turnstileToken.isEmpty) {
        setState(
          () => _formError = 'Please complete the Cloudflare verification check first.',
        );
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
      _formError = '';
      _submitSuccess = false;
      _showMailFallback = false;
    });

    final inquiry = ContactInquiry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: trimmedName,
      email: trimmedEmail,
      followUpType: _followUpType,
      message: trimmedMessage,
      createdAt: DateTime.now().toIso8601String(),
    );

    final result = await FirebaseService.submitContactInquiry(
      inquiry: inquiry,
      contactWebhookUrl: component.profile.contactWebhookUrl,
      turnstileToken: turnstileToken,
    );

    if (!mounted) return;

    if (result.success) {
      _resetTurnstileWidget();
      setState(() {
        _isSubmitting = false;
        _submitSuccess = true;
        _name = '';
        _email = '';
        _message = '';
        _formError = '';
      });
    } else {
      setState(() {
        _isSubmitting = false;
        _formError = result.errorMessage ?? 'Unable to send message right now.';
        _showMailFallback = result.needsMailFallback;
      });
    }
  }

  @override
  Component build(BuildContext context) {
    final profile = component.profile;
    final displayEmail = profile.email.trim().isNotEmpty
        ? profile.email.trim()
        : 'hello@imilham.com';
    final waUrl = _whatsappUrl(profile.whatsapp);
    final githubUrl = normalizeExternalUrl(profile.github);
    final linkedinUrl = normalizeExternalUrl(profile.linkedin);
    final twitterUrl = normalizeExternalUrl(profile.twitter);
    final siteKey = profile.turnstileSiteKey.trim();

    return section(
      id: 'contact',
      classes: 'py-24 px-6 bg-transparent border-t border-[#1A1A22]/60',
      [
        div(classes: 'max-w-6xl mx-auto space-y-12', [
          // Header
          div(classes: 'space-y-4 max-w-2xl mx-auto text-center', [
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
                span(
                  classes: 'text-[#AB4AFF]',
                  [Component.text('Extraordinary?')],
                ),
              ],
            ),
            p(
              classes: 'text-base sm:text-lg text-[#8A8A93] leading-relaxed',
              [
                Component.text(
                  'Whether you have an ambitious mobile app concept, an architecture consultation, or a contract opportunity, reach out directly below.',
                ),
              ],
            ),
          ]),

          // 2-Column Contact Layout: Left = Direct Channels, Right = Contact Us Form
          div(classes: 'grid grid-cols-1 lg:grid-cols-12 gap-8 items-stretch', [
            // Direct Inquiries Card
            div(
              classes:
                  'lg:col-span-5 p-7 sm:p-9 rounded-3xl bg-gradient-to-b from-[#121216] to-[#0D0D10] border border-[#2A2A36] flex flex-col justify-between gap-8 shadow-2xl',
              [
                div(classes: 'space-y-6', [
                  div(classes: 'space-y-2', [
                    div(
                      classes: 'text-xs uppercase tracking-wider text-[#8A8A93]',
                      [Component.text('Direct Inquiries')],
                    ),
                    div(classes: 'flex flex-wrap items-center gap-3', [
                      a(
                        href: 'mailto:$displayEmail',
                        classes:
                            'text-xl sm:text-2xl font-bold text-white hover:text-[#AB4AFF] transition-colors break-all',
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

                  div(classes: 'space-y-3', [
                    div(
                      classes: 'text-xs uppercase tracking-wider text-[#8A8A93]',
                      [Component.text('Connect Elsewhere')],
                    ),
                    div(classes: 'flex flex-wrap gap-2.5', [
                      if (waUrl.isNotEmpty)
                        a(
                          href: waUrl,
                          target: Target.blank,
                          classes:
                              'px-4 py-2 rounded-xl text-xs font-semibold bg-emerald-500/10 text-emerald-300 hover:bg-emerald-500/20 border border-emerald-500/30 transition-all',
                          [Component.text('WhatsApp ↗')],
                        ),
                      if (githubUrl.isNotEmpty)
                        _socialLink('GitHub', githubUrl),
                      if (linkedinUrl.isNotEmpty)
                        _socialLink('LinkedIn', linkedinUrl),
                      if (twitterUrl.isNotEmpty)
                        _socialLink('Twitter / X', twitterUrl),
                    ]),
                  ]),
                ]),

                div(
                  classes:
                      'pt-5 border-t border-[#1A1A22] text-xs text-[#8A8A93] space-y-1.5',
                  [
                    div(classes: 'flex items-center justify-center lg:justify-start gap-2', [
                      span(
                        classes: 'text-[#AB4AFF]',
                        [UiIcon.mapPin(classes: 'w-4 h-4')],
                      ),
                      Component.text(
                        'Based in ${profile.location.isNotEmpty ? profile.location : "Colombo, Sri Lanka"} • Remote Worldwide',
                      ),
                    ]),
                    div(
                      classes: 'text-[11px] text-[#6B6B76]',
                      [
                        Component.text(
                          'Available for Flutter architecture, consulting & product builds.',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // Contact Us Form Card
            div(
              classes:
                  'lg:col-span-7 p-7 sm:p-9 rounded-3xl bg-gradient-to-b from-[#121216] to-[#0D0D10] border border-[#2A2A36] shadow-2xl space-y-6',
              [
                div(
                  classes:
                      'flex flex-wrap items-center justify-between gap-2',
                  [
                    h3(
                      classes: 'text-lg sm:text-xl font-bold text-white',
                      [Component.text('Send a Message')],
                    ),
                    span(
                      classes:
                          'inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-medium bg-white/[0.04] border border-white/[0.08] text-[#A1A1AA]',
                      [
                        span(
                          classes: 'w-1.5 h-1.5 rounded-full bg-emerald-400',
                          [],
                        ),
                        Component.text('Follow-up within 24h'),
                      ],
                    ),
                  ],
                ),

                if (_submitSuccess)
                  div(
                    classes:
                        'p-4 rounded-2xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-xs sm:text-sm leading-relaxed',
                    [
                      Component.text(
                        'Message sent successfully! Thank you for reaching out — I will follow up shortly.',
                      ),
                    ],
                  ),

                if (_formError.isNotEmpty)
                  div(
                    classes:
                        'p-4 rounded-2xl bg-red-500/10 border border-red-500/30 text-red-300 text-xs sm:text-sm space-y-3',
                    [
                      div([Component.text(_formError)]),
                      if (_showMailFallback)
                        a(
                          href: _buildFallbackMailto(displayEmail),
                          classes:
                              'inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl text-xs font-semibold bg-white/10 hover:bg-white/20 text-white transition-colors',
                          [Component.text('Open in Email App Instead ↗')],
                        ),
                    ],
                  ),

                form(
                  events: {
                    'submit': (event) {
                      event.preventDefault();
                      _handleSubmit();
                    },
                  },
                  classes: 'space-y-4',
                  [
                    // Silent spam honeypot field
                    input<String>(
                      type: InputType.text,
                      value: _honeypot,
                      onInput: (v) => _honeypot = v,
                      classes: 'hidden',
                      attributes: {
                        'tabindex': '-1',
                        'autocomplete': 'off',
                        'aria-hidden': 'true',
                      },
                    ),

                    div(classes: 'grid grid-cols-1 sm:grid-cols-2 gap-4', [
                      div(classes: 'space-y-1.5', [
                        label(
                          classes:
                              'block text-[11px] font-bold text-[#A1A1AA] uppercase tracking-wider',
                          [Component.text('Your Name')],
                        ),
                        input<String>(
                          type: InputType.text,
                          value: _name,
                          onInput: (v) => _name = v,
                          classes: _fieldClass,
                          attributes: {'placeholder': 'John Doe'},
                        ),
                      ]),
                      div(classes: 'space-y-1.5', [
                        label(
                          classes:
                              'block text-[11px] font-bold text-[#A1A1AA] uppercase tracking-wider',
                          [Component.text('Email Address')],
                        ),
                        input<String>(
                          type: InputType.email,
                          value: _email,
                          onInput: (v) => _email = v,
                          classes: _fieldClass,
                          attributes: {'placeholder': 'john@company.com'},
                        ),
                      ]),
                    ]),

                    // Follow-up Topic Pills
                    div(classes: 'space-y-2', [
                      label(
                        classes:
                            'block text-[11px] font-bold text-[#A1A1AA] uppercase tracking-wider',
                        [Component.text('Follow-up Topic')],
                      ),
                      div(classes: 'flex flex-wrap gap-2', [
                        for (var option in _followUpOptions)
                          button(
                            [Component.text(option)],
                            type: ButtonType.button,
                            onClick: () =>
                                setState(() => _followUpType = option),
                            classes: _followUpType == option
                                ? 'px-3 py-1.5 rounded-lg text-xs font-semibold bg-[#AB4AFF]/20 text-[#E9D5FF] border border-[#AB4AFF]/50 transition-all cursor-pointer'
                                : 'px-3 py-1.5 rounded-lg text-xs font-medium bg-[#09090D] text-[#A1A1AA] hover:text-white border border-[#242432] transition-all cursor-pointer',
                          ),
                      ]),
                    ]),

                    // Message
                    div(classes: 'space-y-1.5', [
                      label(
                        classes:
                            'block text-[11px] font-bold text-[#A1A1AA] uppercase tracking-wider',
                        [Component.text('Project Details / Follow-up Notes')],
                      ),
                      textarea(
                        [Component.text(_message)],
                        onInput: (v) => _message = v,
                        classes: '$_fieldClass min-h-[110px] resize-y',
                        attributes: {
                          'placeholder':
                              'Tell me about your app, timeline, or how I can help...',
                        },
                      ),
                    ]),

                    // Cloudflare Turnstile Widget (renders automatically when siteKey is set in Admin)
                    if (siteKey.isNotEmpty)
                      div(classes: 'pt-1', [
                        div(
                          id: 'cf-turnstile-box',
                          attributes: {'data-sitekey': siteKey},
                          [],
                        ),
                      ]),

                    // Submit Button
                    div(classes: 'pt-2 flex items-center justify-between gap-4', [
                      button(
                        [
                          if (_isSubmitting)
                            span(
                              classes: 'animate-pulse',
                              [Component.text('Sending Message...')],
                            )
                          else
                            Component.text('Send Message →'),
                        ],
                        type: ButtonType.submit,
                        disabled: _isSubmitting,
                        classes:
                            'px-6 py-3 rounded-xl font-bold text-xs sm:text-sm text-white bg-gradient-to-r from-[#AB4AFF] to-[#8B1FFF] hover:from-[#9732f0] hover:to-[#7812e5] shadow-lg shadow-[#AB4AFF]/25 transition-all cursor-pointer disabled:opacity-50',
                      ),
                      if (siteKey.isNotEmpty)
                        span(
                          classes: 'text-[11px] text-[#6B6B76]',
                          [Component.text('Protected by Cloudflare Turnstile')],
                        ),
                    ]),
                  ],
                ),
              ],
            ),
          ]),
        ]),
      ],
    );
  }

  static const String _fieldClass =
      'w-full px-4 py-2.5 bg-[#09090D] border border-[#242432] rounded-xl focus:border-[#AB4AFF] focus:outline-none transition-colors text-xs sm:text-sm text-[#F4F4F6] placeholder-[#52525E]';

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
