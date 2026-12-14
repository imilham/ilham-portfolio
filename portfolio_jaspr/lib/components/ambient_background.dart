import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class AmbientBackground extends StatelessComponent {
  const AmbientBackground({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes:
          'fixed inset-0 pointer-events-none overflow-hidden z-0 select-none bg-studio-canvas',
      [
        // Crisp 48px architectural hairline grid faded vertically
        div(
          classes: 'absolute inset-0 bg-studio-grid',
          [],
        ),
      ],
    );
  }
}
