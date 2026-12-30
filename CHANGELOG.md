## 0.2.1

* Formatted library sources to match the Dart 3.5+ language-version formatter rules for full `pub.dev` static-analysis scoring.

## 0.2.0

* Added native `BouncingScrollPhysics` (iOS/macOS) edge bounce support alongside Android `ClampingScrollPhysics`.
* Added `EdgeSwipeTabBridge.forPageController(...)` convenience factory for `PageView`.
* Added `axis` parameter (`Axis.horizontal` / `Axis.vertical`) and optional `showEdgeIndicator` pull progress visual (`EdgeSwipePullIndicator`).
* Preserved tight parent constraints via `StackFit.passthrough` when `showEdgeIndicator` is enabled.
* Expanded `EdgeSwipeTelemetry` with `progress`, `activeBoundary`, and `minScrollExtent`.
* Upgraded Flutter Web playground with live Android/iOS physics toggle and RTL switch.

## 0.1.0

* Initial release of `EdgeSwipeTabBridge` and `EdgeSwipeTelemetry`.
* Supports start-edge and end-edge swipe callbacks with edge-start gesture guarding.
* Added interactive Flutter Web example playground and widget test suite.
