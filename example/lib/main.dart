import 'dart:ui';

import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const EdgeSwipeDemoApp());
}

class _DragScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

class EdgeSwipeDemoApp extends StatelessWidget {
  const EdgeSwipeDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'edge_swipe_tab Playground',
      debugShowCheckedModeBanner: false,
      scrollBehavior: _DragScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF027DFD),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF027DFD),
      ),
      home: const EdgeSwipeDemoScreen(),
    );
  }
}

class EdgeSwipeDemoScreen extends StatefulWidget {
  const EdgeSwipeDemoScreen({super.key});

  @override
  State<EdgeSwipeDemoScreen> createState() => _EdgeSwipeDemoScreenState();
}

class _EdgeSwipeDemoScreenState extends State<EdgeSwipeDemoScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _bridgeEnabled = true;
  bool _useBouncingPhysics = false;
  bool _isRtl = false;
  bool _showIndicator = true;
  double _threshold = 48.0;
  int _tabSwitchCount = 0;
  EdgeSwipeTelemetry? _telemetry;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    _tabController.addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (!_tabController.indexIsChanging && _telemetry != null) {
      setState(() => _telemetry = null);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  ScrollPhysics get _activePhysics => _useBouncingPhysics
      ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
      : const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  void _animateToTab(int index) {
    if (index < 0 || index >= _tabController.length) return;
    setState(() => _tabSwitchCount++);
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pullProgress = _telemetry?.progress ?? 0.0;

    return Directionality(
      textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'edge_swipe_tab v0.2.1',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SegmentedButton<bool>(
                key: const Key('rtl_toggle'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('LTR')),
                  ButtonSegment(value: true, label: Text('RTL')),
                ],
                selected: {_isRtl},
                onSelectionChanged: (s) => setState(() => _isRtl = s.first),
              ),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.phone_android, size: 18), text: 'Preview'),
              Tab(icon: Icon(Icons.code, size: 18), text: 'Wide Code'),
              Tab(
                icon: Icon(Icons.table_chart_outlined, size: 18),
                text: 'Data Table',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        key: const Key('bridge_enabled_switch'),
                        value: _bridgeEnabled,
                        onChanged: (v) => setState(() => _bridgeEnabled = v),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _bridgeEnabled ? 'Bridge ON' : 'Bridge OFF',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  SegmentedButton<bool>(
                    key: const Key('physics_toggle'),
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Clamping (Android)'),
                      ),
                      ButtonSegment(value: true, label: Text('Bouncing (iOS)')),
                    ],
                    selected: {_useBouncingPhysics},
                    onSelectionChanged: (s) =>
                        setState(() => _useBouncingPhysics = s.first),
                  ),
                  FilterChip(
                    key: const Key('indicator_toggle'),
                    label: const Text('Edge Indicator'),
                    selected: _showIndicator,
                    onSelected: (v) => setState(() => _showIndicator = v),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Threshold: ${_threshold.round()}px'),
                      SizedBox(
                        width: 120,
                        child: Slider(
                          min: 24,
                          max: 96,
                          divisions: 6,
                          value: _threshold,
                          onChanged: (v) => setState(() => _threshold = v),
                        ),
                      ),
                    ],
                  ),
                  Chip(
                    label: Text(
                      'x: ${(_telemetry?.pixels ?? 0).round()}px · '
                      'pull: ${(pullProgress * 100).round()}% · '
                      'switches: $_tabSwitchCount',
                    ),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: pullProgress,
              minHeight: 3,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPreviewTab(),
                  _buildCodeTab(scheme),
                  _buildWideTableTab(scheme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tab 1 — Live Widget Preview',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Switch between Android Clamping and iOS Bouncing physics in the toolbar, '
                    'scroll deep into Wide Code, then drag back to column 0. Returning stops '
                    'cleanly at the edge; a fresh edge drag glides back to Preview.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _tabController.animateTo(1),
                    icon: const Icon(Icons.code),
                    label: const Text('Go to Wide Code Tab'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeTab(ColorScheme scheme) {
    const sampleCode = '''
import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:flutter/material.dart';

class SourceViewerPane extends StatelessWidget {
  const SourceViewerPane({super.key, required this.tabController, required this.sourceCode});

  final TabController tabController;
  final String sourceCode;

  @override
  Widget build(BuildContext context) {
    // Scroll far right along this intentionally wide line, then drag back left to column 0: EdgeSwipeTabBridge stops cleanly at the start boundary without kicking you out to the Preview tab until you start a fresh edge drag.
    return EdgeSwipeTabBridge(
      swipeThreshold: 48.0,
      showEdgeIndicator: true,
      onSwipeStartEdge: () => tabController.animateTo(0),
      onSwipeEndEdge: () => tabController.animateTo(2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        child: Text(sourceCode, style: const TextStyle(fontFamily: 'monospace', fontSize: 13.5, height: 1.6)),
      ),
    );
  }
}
''';

    return EdgeSwipeTabBridge(
      enabled: _bridgeEnabled,
      swipeThreshold: _threshold,
      showEdgeIndicator: _showIndicator,
      indicatorColor: scheme.primary,
      onSwipeStartEdge: () => _animateToTab(0),
      onSwipeEndEdge: () => _animateToTab(2),
      onTelemetryChanged: (t) => setState(() => _telemetry = t),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minCodeWidth = constraints.maxWidth + 420;
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFF0F172A),
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: _activePhysics,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: minCodeWidth),
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      sampleCode,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        height: 1.6,
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWideTableTab(ColorScheme scheme) {
    return EdgeSwipeTabBridge(
      enabled: _bridgeEnabled,
      swipeThreshold: _threshold,
      showEdgeIndicator: _showIndicator,
      indicatorColor: scheme.primary,
      onSwipeStartEdge: () => _animateToTab(1),
      onTelemetryChanged: (t) => setState(() => _telemetry = t),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minTableWidth = constraints.maxWidth + 320;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: _activePhysics,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: minTableWidth),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Scroll Physics')),
                    DataColumn(label: Text('Platform Default')),
                    DataColumn(label: Text('Overscroll Signal')),
                    DataColumn(label: Text('Deep-Return Guard')),
                    DataColumn(label: Text('Edge Indicator')),
                    DataColumn(label: Text('RTL Support')),
                    DataColumn(label: Text('Axis Mode')),
                  ],
                  rows: const [
                    DataRow(
                      cells: [
                        DataCell(Text('ClampingScrollPhysics')),
                        DataCell(Text('Android / Web / Windows')),
                        DataCell(Text('OverscrollNotification')),
                        DataCell(Text('Guarded at ScrollStart')),
                        DataCell(Text('Supported')),
                        DataCell(Text('AlignmentDirectional')),
                        DataCell(Text('Horizontal & Vertical')),
                      ],
                    ),
                    DataRow(
                      cells: [
                        DataCell(Text('BouncingScrollPhysics')),
                        DataCell(Text('iOS / macOS')),
                        DataCell(Text('Out-of-range ScrollUpdate')),
                        DataCell(Text('Guarded at ScrollStart')),
                        DataCell(Text('Supported')),
                        DataCell(Text('AlignmentDirectional')),
                        DataCell(Text('Horizontal & Vertical')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
