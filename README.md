# edge_swipe_tab

[![pub package](https://img.shields.io/pub/v/edge_swipe_tab.svg)](https://pub.dev/packages/edge_swipe_tab)
[![CI](https://github.com/Abdulla-Noman/edge_swipe_tab/actions/workflows/ci.yml/badge.svg)](https://github.com/Abdulla-Noman/edge_swipe_tab/actions/workflows/ci.yml)
[![Live Demo](https://img.shields.io/badge/Live_Demo-GitHub_Pages-027DFD?style=flat-square)](https://abdulla-noman.github.io/edge_swipe_tab/)
[![License: MIT](https://img.shields.io/badge/License-MIT-334155?style=flat-square)](LICENSE)

A lightweight, zero-dependency Flutter package that solves nested scroll vs. `TabBarView` / `PageView` gesture conflicts on both **Android (`ClampingScrollPhysics`)** and **iOS/macOS (`BouncingScrollPhysics`)**.

**[Try the Live Web Playground →](https://abdulla-noman.github.io/edge_swipe_tab/)**

---

## The Problem

When you place a horizontally scrollable view (such as a syntax-highlighted code viewer or wide `DataTable`) inside a `TabBarView` or `PageView`:

1. The inner scrollable wins horizontal drags, leaving users trapped inside the tab.
2. Listening naively to overscroll creates an equally frustrating bug: scrolling right on a long line and then dragging back left past `x = 0` accidentally kicks the user out of the tab.

## How `EdgeSwipeTabBridge` Fixes It

`EdgeSwipeTabBridge` checks whether the active user drag (`dragDetails != null`) **started** at the start or end scroll edge:

- Returning from deep inside wide content stops cleanly at column `0` — works identically on both Android clamping overscroll and iOS bounce overscroll.
- A fresh swipe starting at the edge past `swipeThreshold` (default `48.0` logical px) invokes `onSwipeStartEdge` or `onSwipeEndEdge`.

---

## Installation

```bash
flutter pub add edge_swipe_tab
```

## Usage

### With `TabController`

```dart
import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:flutter/material.dart';

EdgeSwipeTabBridge(
  swipeThreshold: 48.0,
  showEdgeIndicator: true,
  onSwipeStartEdge: () => tabController.animateTo(0),
  onSwipeEndEdge: () => tabController.animateTo(2),
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: WideCodeOrTableWidget(),
  ),
)
```

### With `PageController`

```dart
EdgeSwipeTabBridge.forPageController(
  controller: pageController,
  showEdgeIndicator: true,
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: WideCodeOrTableWidget(),
  ),
)
```

---

## API Overview

| Property | Default | Description |
| :--- | :--- | :--- |
| `child` | required | Widget subtree containing a scrollable along `axis` |
| `onSwipeStartEdge` | `null` | Fired after dragging past `swipeThreshold` from `minScrollExtent` |
| `onSwipeEndEdge` | `null` | Fired after dragging past `swipeThreshold` from `maxScrollExtent` |
| `axis` | `Axis.horizontal` | Scroll axis monitored (`Axis.horizontal` or `Axis.vertical`) |
| `swipeThreshold` | `48.0` | Minimum cumulative overscroll distance (logical px) |
| `edgeTolerance` | `1.0` | Sub-pixel boundary tolerance |
| `enabled` | `true` | Toggle gesture bridging on or off |
| `showEdgeIndicator` | `false` | Draws a subtle RTL-aware pull progress bar along the active edge |
| `indicatorColor` | `Color(0xFF027DFD)` | Accent color for `EdgeSwipePullIndicator` |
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
