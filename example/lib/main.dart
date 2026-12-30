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
  double _threshold = 48.0;
  int _tabSwitchCount = 0;
  EdgeSwipeTelemetry? _telemetry;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _animateToTab(int index) {
    if (index < 0 || index >= _tabController.length) return;
    setState(() => _tabSwitchCount++);
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'edge_swipe_tab',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.phone_android, size: 18), text: 'Preview'),
            Tab(icon: Icon(Icons.code, size: 18), text: 'Wide Code'),
            Tab(icon: Icon(Icons.table_chart_outlined, size: 18), text: 'Data Table'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Live Controls + Telemetry Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Wrap(
              spacing: 16,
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
                    const SizedBox(width: 6),
                    Text(
                      _bridgeEnabled ? 'EdgeSwipeTabBridge ON' : 'Bridge OFF (Default)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Threshold: ${_threshold.round()}px'),
                    SizedBox(
                      width: 130,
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
                    'edgeStart: ${_telemetry?.startedAtStartEdge ?? false} · '
                    'switches: $_tabSwitchCount',
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPreviewTab(scheme),
                _buildCodeTab(),
                _buildWideTableTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewTab(ColorScheme scheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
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
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Switch to Wide Code, drag left to read a long line, then drag back to column 0. '
                    'It stops cleanly at x = 0 instead of kicking you back here. '
                    'A fresh right drag from column 0 returns smoothly to Preview.',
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

  Widget _buildCodeTab() {
    const sampleCode = '''
import 'package:edge_swipe_tab/edge_swipe_tab.dart';
import 'package:flutter/material.dart';

class SourceViewerPane extends StatelessWidget {
  const SourceViewerPane({super.key, required this.tabController, required this.sourceCode});

  final TabController tabController;
  final String sourceCode;

  @override
  Widget build(BuildContext context) {
    // Try scrolling far right on this deliberately long Dart line, then scroll back left to x = 0 without switching tabs!
    return EdgeSwipeTabBridge(
      swipeThreshold: 48.0,
      onSwipeStartEdge: () => tabController.animateTo(0),
      onSwipeEndEdge: () => tabController.animateTo(2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: SelectableText(sourceCode, style: const TextStyle(fontFamily: 'monospace')),
      ),
    );
  }
}
''';

    return EdgeSwipeTabBridge(
      enabled: _bridgeEnabled,
      swipeThreshold: _threshold,
      onSwipeStartEdge: () => _animateToTab(0),
      onSwipeEndEdge: () => _animateToTab(2),
      onTelemetryChanged: (t) => setState(() => _telemetry = t),
      child: Container(
        color: const Color(0xFF0F172A),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: const Text(
              sampleCode,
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
    );
  }

  Widget _buildWideTableTab() {
    return EdgeSwipeTabBridge(
      enabled: _bridgeEnabled,
      swipeThreshold: _threshold,
      onSwipeStartEdge: () => _animateToTab(1),
      onTelemetryChanged: (t) => setState(() => _telemetry = t),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Package')),
              DataColumn(label: Text('Platform')),
              DataColumn(label: Text('Scroll Physics')),
              DataColumn(label: Text('Edge Guard')),
              DataColumn(label: Text('Zero Dependencies')),
              DataColumn(label: Text('Status')),
            ],
            rows: const [
              DataRow(cells: [
                DataCell(Text('edge_swipe_tab')),
                DataCell(Text('Android / iOS / Web / Desktop')),
                DataCell(Text('ClampingScrollPhysics')),
                DataCell(Text('Start + End Boundaries')),
                DataCell(Text('Yes (Flutter SDK only)')),
                DataCell(Text('Ready')),
              ]),
              DataRow(cells: [
                DataCell(Text('Raw SingleChildScrollView')),
                DataCell(Text('All Platforms')),
                DataCell(Text('Nested horizontal arena')),
                DataCell(Text('Blocks parent TabBarView')),
                DataCell(Text('Yes')),
                DataCell(Text('Stuck inside tab')),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
