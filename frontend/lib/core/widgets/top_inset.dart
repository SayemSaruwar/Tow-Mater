import 'package:flutter/widgets.dart';

extension TopSafeX on BuildContext {
  /// Returns the top safe-area inset (`MediaQuery.paddingOf(this).top`).
  double get topInset => MediaQuery.paddingOf(this).top;
}

/// Applies top padding equal to `context.topInset` above [child].
/// Use when a screen or header does not sit inside an `AppBar` or `SafeArea(top: true)`.
class TopSafe extends StatelessWidget {
  const TopSafe({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.topInset),
      child: child,
    );
  }
}
