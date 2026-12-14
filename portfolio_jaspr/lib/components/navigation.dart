import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'ui_icons.dart';

class Navigation extends StatelessComponent {
  const Navigation({super.key});

  static const String _closeDrawerScript =
      "var t=document.getElementById('mobile-nav-toggle');if(t)t.checked=false;";

  @override
  Component build(BuildContext context) {
    return nav(
      classes:
          'fixed top-0 left-0 right-0 z-50 bg-[#09090B]/90 backdrop-blur-md border-b border-white/[0.08] transition-colors',
      [
        div(
          classes: 'max-w-7xl mx-auto px-6 py-4 relative',
          [
            // Pure-CSS toggle checkbox for zero-JS-hydration mobile menu
            input(
              id: 'mobile-nav-toggle',
              type: InputType.checkbox,
              classes: 'peer hidden',
            ),

            div(classes: 'flex items-center justify-between', [
              // Wordmark
              Link(
                to: '/',
                classes:
                    'font-display text-xl sm:text-2xl font-bold tracking-tight text-[#FAFAFA] hover:opacity-90 flex items-center',
                child: span([
                  Component.text('imilham'),
                  span(classes: 'text-[#38BDF8]', [Component.text('.')]),
                ]),
              ),

              // Desktop Navigation Links
              div(classes: 'hidden md:flex items-center gap-8', [
                a(
                  href: '/#about',
                  classes:
                      'text-sm font-medium text-[#A1A1AA] hover:text-[#FAFAFA] transition-colors',
                  [Component.text('About')],
                ),
                a(
                  href: '/#projects',
                  classes:
                      'text-sm font-medium text-[#A1A1AA] hover:text-[#FAFAFA] transition-colors',
                  [Component.text('Projects')],
                ),
                a(
                  href: '/#gallery',
                  classes:
                      'text-sm font-medium text-[#A1A1AA] hover:text-[#FAFAFA] transition-colors',
                  [Component.text('Gallery')],
                ),
                Link(
                  to: '/blog',
                  classes:
                      'text-sm font-medium text-[#A1A1AA] hover:text-[#FAFAFA] transition-colors',
                  child: Component.text('Blog'),
                ),
                a(
                  href: '/#contact',
                  classes:
                      'px-4 py-2 rounded-lg text-sm font-semibold text-white bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors shadow-[0_6px_16px_-4px_rgba(37,99,235,0.45)]',
                  [Component.text('Get in Touch')],
                ),
              ]),

              // Mobile Action + Hamburger Button
              div(classes: 'md:hidden flex items-center gap-2.5', [
                a(
                  href: '/#contact',
                  classes:
                      'px-3.5 py-1.5 rounded-lg text-xs font-semibold text-white bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors',
                  [Component.text('Contact')],
                ),
                label(
                  classes:
                      'inline-flex items-center justify-center w-9 h-9 rounded-lg bg-[#111115] border border-white/[0.1] text-[#E4E4E7] hover:border-[#38BDF8]/50 cursor-pointer select-none transition-colors',
                  attributes: {
                    'for': 'mobile-nav-toggle',
                    'aria-label': 'Toggle navigation menu',
                  },
                  [
                    UiIcon.menu(classes: 'w-4 h-4'),
                  ],
                ),
              ]),
            ]),

            // Mobile Collapsible Drawer
            div(
              classes:
                  'hidden peer-checked:flex md:hidden flex-col gap-1.5 mt-4 pt-4 border-t border-white/[0.08]',
              [
                _mobileAnchorLink('/#about', 'About'),
                _mobileAnchorLink('/#projects', 'Featured Projects'),
                Link(
                  to: '/projects',
                  classes:
                      'px-3 py-2.5 rounded-lg text-sm font-medium text-[#D4D4D8] hover:text-white hover:bg-white/[0.05] transition-colors',
                  child: span(
                    attributes: {'onclick': _closeDrawerScript},
                    [Component.text('All Projects')],
                  ),
                ),
                _mobileAnchorLink('/#gallery', 'Gallery'),
                Link(
                  to: '/blog',
                  classes:
                      'px-3 py-2.5 rounded-lg text-sm font-medium text-[#D4D4D8] hover:text-white hover:bg-white/[0.05] transition-colors',
                  child: span(
                    attributes: {'onclick': _closeDrawerScript},
                    [Component.text('Blog')],
                  ),
                ),
                a(
                  href: '/#contact',
                  classes:
                      'mt-1 px-4 py-2.5 rounded-lg text-sm font-semibold text-center text-white bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors',
                  attributes: {'onclick': _closeDrawerScript},
                  [Component.text('Get in Touch')],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Component _mobileAnchorLink(String href, String title) {
    return a(
      href: href,
      classes:
          'px-3 py-2.5 rounded-lg text-sm font-medium text-[#D4D4D8] hover:text-white hover:bg-white/[0.05] transition-colors',
      attributes: {'onclick': _closeDrawerScript},
      [Component.text(title)],
    );
  }
}
