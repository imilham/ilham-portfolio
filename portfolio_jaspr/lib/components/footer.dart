import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

class Footer extends StatelessComponent {
  const Footer({super.key});

  @override
  Component build(BuildContext context) {
    return footer(
      classes:
          'relative z-20 py-10 px-6 sm:px-10 bg-[#09090B]/95 backdrop-blur-md border-t border-white/[0.08]',
      [
        div(
          classes:
              'max-w-7xl mx-auto flex flex-col md:flex-row items-center justify-between gap-8 text-xs',
          [
            // Wordmark
            div(classes: 'flex items-center gap-3', [
              Link(
                to: '/',
                classes:
                    'font-display text-base font-bold tracking-tight text-[#FAFAFA] hover:opacity-90 transition-opacity flex items-center',
                child: span([
                  Component.text('imilham'),
                  span(classes: 'text-[#38BDF8]', [Component.text('.')]),
                ]),
              ),
            ]),

            // Copyright Statement
            div(
              classes:
                  'text-[#A1A1AA] text-center tracking-wide font-normal order-last md:order-none',
              [
                Component.text('All rights reserved © 2024 - 2026'),
              ],
            ),

            // Right: Status indicator, Privacy Policy & Terms Links
            div(
              classes:
                  'flex flex-col items-center md:items-end gap-2 text-xs text-[#A1A1AA]',
              [
                a(
                  href: '/#contact',
                  classes:
                      'group inline-flex items-center gap-2 text-[#A1A1AA] hover:text-white transition-colors cursor-pointer',
                  [
                    span(classes: 'relative flex h-2 w-2', [
                      span(
                        classes:
                            'animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75',
                        [],
                      ),
                      span(
                        classes:
                            'relative inline-flex rounded-full h-2 w-2 bg-emerald-500',
                        [],
                      ),
                    ]),
                    span(
                      classes:
                          'text-xs font-medium text-[#D4D4D8] group-hover:text-white transition-colors',
                      [Component.text('Available for Projects')],
                    ),
                  ],
                ),
                Link(
                  to: '/privacy',
                  classes:
                      'text-xs text-[#A1A1AA] hover:text-[#38BDF8] transition-colors font-normal',
                  child: span([Component.text('Privacy Policy')]),
                ),
                Link(
                  to: '/terms',
                  classes:
                      'text-xs text-[#A1A1AA] hover:text-[#38BDF8] transition-colors font-normal',
                  child: span([Component.text('Terms and Conditions')]),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
