import 'package:flutter/material.dart';
import '../models/home_responses.dart';
import '../services/home_api_service.dart';
import '../widgets/banner_coursel.dart';
import '../widgets/category_grid.dart';
import '../widgets/section_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _error;

  List<BannerItem> _banners = [];
  List<HomeSection> _sections = [];
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await HomeApiService.fetchHomepage();

      setState(() {
        // Parse + sort banners by displayOrder
        _banners = (data['banners'] as List)
            .map((b) => BannerItem.fromJson(b))
            .toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        // Parse + sort sections by displayOrder
        _sections = (data['sections'] as List)
            .map((s) => HomeSection.fromJson(s))
            .toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        // Parse + sort categories by sortOrder
        _categories = (data['categories'] as List)
            .map((c) => Category.fromJson(c))
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });

      // If session expired, go back to login
      if (e.toString().contains('Session expired')) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ── Loading ─────────────────────────────────────────────────────────────
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ── Error ───────────────────────────────────────────────────────────────
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                    _loadData();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ── Main page ───────────────────────────────────────────────────────────
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bangalore',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue)),
            Text('Marathahalli, 560001',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _loading = true);
          await _loadData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Banner carousel
              BannerCarousel(banners: _banners),

              // 2. Categories grid (tap → bottom sheet)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  'Our Services',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              CategoryGrid(categories: _categories),

              // 3. Section rows (Most Booked, Men's Saloon etc.)
              ..._sections.map((s) => SectionRow(section: s)),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
