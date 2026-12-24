import 'package:deensathi/app/router/route_paths.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension BackNavigation on BuildContext {
  /// Back to the previous screen, or Home when there is none: a deep link or
  /// a browser refresh opens a screen with nothing behind it.
  void goBack() => canPop() ? pop() : go(RoutePaths.home);
}
