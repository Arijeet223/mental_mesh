import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/api_service.dart';

class MeshScreen extends StatefulWidget {
  const MeshScreen({super.key});

  @override
  State<MeshScreen> createState() => _MeshScreenState();
}

class _MeshScreenState extends State<MeshScreen> {
  late final WebViewController _controller;
  bool _pageFinished = false;
  Map<String, dynamic>? _pendingGraphData;
  String? _error;

  static const String _userId = 'demo_user_priya';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          _pageFinished = true;
          if (_pendingGraphData != null) {
            _injectGraph(_pendingGraphData!);
          }
        },
      ))
      ..loadFlutterAsset('assets/graph/mesh_graph.html');

    _loadGraph();
  }

  Future<void> _loadGraph() async {
    setState(() => _error = null);
    try {
      final data = await ApiService().getMesh(_userId);
      _pendingGraphData = data;
      if (_pageFinished) {
        _injectGraph(data);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _injectGraph(Map<String, dynamic> data) {
    final jsonStr = jsonEncode(data).replaceAll("'", "\\'");
    _controller.runJavaScript("loadGraph('$jsonStr')");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          // Background Gradient base
          Container(
            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          
          // The actual D3 Graph via WebView
          WebViewWidget(controller: _controller),
          
          if (_error != null)
            Center(
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                child: Text('Graph unavailable: $_error', style: const TextStyle(color: Colors.red)),
              ),
            ),
            
          // Overlays
          Positioned(
            left: 0,
            right: 0,
            bottom: 120, // above the insight card and nav bar
            child: _buildFilters(),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24, // pushed up slightly to accommodate custom bottom nav (or let bottom nav cover bottom)
            child: _buildInsightCard(),
          ),
        ],
      ),
      bottomNavigationBar: const _CustomBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRect(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withAlpha(200),
            border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Your Mental Mesh', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                onPressed: _loadGraph, // Refresh action repurposed for now
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FilterPill(label: 'Emotions', isSelected: true),
        const SizedBox(width: 8),
        _FilterPill(label: 'Triggers', isSelected: false),
        const SizedBox(width: 8),
        _FilterPill(label: 'Events', isSelected: false),
      ],
    );
  }

  Widget _buildInsightCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 70), // Leave room for bottom nav
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(240),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withAlpha(25)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, size: 16, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Quick Insight', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black87, fontSize: 12, height: 1.5),
                    children: [
                      const TextSpan(text: 'Your '),
                      TextSpan(text: '"Work" ', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                      const TextSpan(text: 'trigger is often followed by '),
                      const TextSpan(text: '"Anxious" ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                      const TextSpan(text: 'nodes. Try a 5-min breathing break when work nodes cluster.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.psychology, color: Theme.of(context).colorScheme.primary.withAlpha(150)),
          )
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _FilterPill({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white.withAlpha(200),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.withAlpha(50)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 5)],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _CustomBottomNav extends StatelessWidget {
  const _CustomBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 24, top: 12, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_outlined, label: 'Home', isSelected: false, route: '/home'),
          _NavItem(icon: Icons.menu_book, label: 'Journal', isSelected: false, route: '/journal'),
          _NavItem(icon: Icons.hub, label: 'Mesh', isSelected: true, route: '/mesh'),
          _NavItem(icon: Icons.insights_outlined, label: 'Insights', isSelected: false, route: '/home'),
          _NavItem(icon: Icons.person_outline, label: 'Profile', isSelected: false, route: '/support'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final String route;

  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.route});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: () {
        if (!isSelected) Navigator.pushReplacementNamed(context, route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isSelected ? primary : Colors.grey, size: 24),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? primary : Colors.grey)),
        ],
      ),
    );
  }
}
