import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Consistent 1.5px-stroke monochrome inline SVG icon helper.
class UiIcon extends StatelessComponent {
  final List<String> paths;
  final String classes;

  const UiIcon({
    required this.paths,
    this.classes = 'w-4 h-4 shrink-0',
    super.key,
  });

  factory UiIcon.briefcase({String classes = 'w-5 h-5 shrink-0', Key? key}) =>
      UiIcon(
        key: key,
        classes: classes,
        paths: const [
          'M16 20V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16',
          'M2 9a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2Z',
        ],
      );

  factory UiIcon.graduationCap({String classes = 'w-5 h-5 shrink-0', Key? key}) =>
      UiIcon(
        key: key,
        classes: classes,
        paths: const [
          'M21.42 10.922a1 1 0 0 0-.019-1.838L12.83 5.18a2 2 0 0 0-1.66 0L2.6 9.08a1 1 0 0 0 0 1.832l8.57 3.908a2 2 0 0 0 1.66 0z',
          'M22 10v6',
          'M6 12.5V16a6 3 0 0 0 12 0v-3.5',
        ],
      );

  factory UiIcon.mapPin({String classes = 'w-4 h-4 shrink-0', Key? key}) =>
      UiIcon(
        key: key,
        classes: classes,
        paths: const [
          'M20 10c0 4.993-5.539 10.193-7.399 11.799a1 1 0 0 1-1.202 0C9.539 20.193 4 14.993 4 10a8 8 0 0 1 16 0',
          'M12 13a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z',
        ],
      );

  factory UiIcon.check({String classes = 'w-4 h-4 shrink-0', Key? key}) =>
      UiIcon(
        key: key,
        classes: classes,
        paths: const ['M20 6 9 17l-5-5'],
      );

  factory UiIcon.menu({String classes = 'w-5 h-5 shrink-0', Key? key}) =>
      UiIcon(
        key: key,
        classes: classes,
        paths: const ['M4 6h16', 'M4 12h16', 'M4 18h16'],
      );

  @override
  Component build(BuildContext context) {
    return svg(
      viewBox: '0 0 24 24',
      classes: classes,
      attributes: {
        'fill': 'none',
        'stroke': 'currentColor',
        'stroke-width': '1.5',
        'stroke-linecap': 'round',
        'stroke-linejoin': 'round',
        'aria-hidden': 'true',
      },
      [
        for (final d in paths) path([], d: d),
      ],
    );
  }
}
