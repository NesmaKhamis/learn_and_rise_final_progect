// Backwards-compatible entry point.
//
// The child bottom navigation bar now lives in
// `lib/core/widgets/child_bottom_nav.dart`. Existing imports of this file keep
// working through the re-export and typedef below.
export 'child_bottom_nav.dart';

import 'child_bottom_nav.dart';

/// Legacy name for the child shell screen.
typedef BottomNavigationBarScreen = ChildShellScreen;
