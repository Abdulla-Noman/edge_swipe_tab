# edge_swipe_tab

[![CI](https://github.com/Abdulla-Noman/edge_swipe_tab/actions/workflows/ci.yml/badge.svg)](https://github.com/Abdulla-Noman/edge_swipe_tab/actions/workflows/ci.yml)
[![Live Demo](https://img.shields.io/badge/Live_Demo-GitHub_Pages-027DFD?style=flat-square)](https://abdulla-noman.github.io/edge_swipe_tab/)
[![License: MIT](https://img.shields.io/badge/License-MIT-334155?style=flat-square)](LICENSE)

A lightweight, zero-dependency Flutter widget that solves the nested horizontal scroll vs. `TabBarView` / `PageView` gesture conflict.

**[Try the Live Web Playground →](https://abdulla-noman.github.io/edge_swipe_tab/)**

---

## The Problem

When you put a horizontally scrollable view (like a syntax-highlighted code viewer, wide `DataTable`, or timeline) inside a `TabBarView`:

1. The inner horizontal `ScrollView` claims horizontal drag gestures, so users get trapped and cannot swipe back to adjacent tabs.
2. A naive `OverscrollNotification` listener creates a second annoyance: scrolling far right to read a long line and then dragging back left past `x = 0` accidentally kicks the user out of the tab.

## How `EdgeSwipeTabBridge` Fixes It

`EdgeSwipeTabBridge` listens to horizontal `ScrollNotification`s and records whether the active user drag (`dragDetails != null`) **started** at the start or end scroll edge:

- Dragging back from deep inside a wide line stops cleanly at `x = 0`.
- A fresh swipe starting at `x = 0` that crosses `swipeThreshold` (default `48.0` logical px) invokes `onSwipeStartEdge` (or `onSwipeEndEdge` at `maxScrollExtent`).

---

## Usage

```dart
import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:flutter/material.dart';

EdgeSwipeTabBridge(
  swipeThreshold: 48.0,
  onSwipeStartEdge: () => tabController.animateTo(0),
  onSwipeEndEdge: () => tabController.animateTo(2),
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const ClampingScrollPhysics(),
    child: WideCodeOrTableWidget(),
  ),
)
```

> **Tip:** Use `ClampingScrollPhysics()` on the inner horizontal scrollable so overscroll deltas are reported reliably as `OverscrollNotification` on both Android and iOS/Web.

---

## API Overview

| Property | Default | Description |
| :--- | :--- | :--- |
| `child` | required | Widget subtree containing a horizontal `Scrollable` |
| `onSwipeStartEdge` | `null` | Fired after overscrolling past `swipeThreshold` from `minScrollExtent` |
| `onSwipeEndEdge` | `null` | Fired after overscrolling past `swipeThreshold` from `maxScrollExtent` |
| `swipeThreshold` | `48.0` | Minimum cumulative overscroll distance (logical px) |
| `edgeTolerance` | `1.0` | Sub-pixel tolerance around scroll boundaries |
| `enabled` | `true` | Toggle gesture bridging on or off |
| `onTelemetryChanged` | `null` | Optional callback emitting `EdgeSwipeTelemetry` |

---

## Running Tests & Example

```bash
flutter test
cd example && flutter run -d chrome
```

---

## Author

**Abdulla Al Noman** — [Portfolio](https://noman.hibee.bd/) · [LinkedIn](https://www.linkedin.com/in/abdulla-al-noman-/)
