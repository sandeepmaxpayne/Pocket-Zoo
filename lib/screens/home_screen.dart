import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../services/local_storage.dart';
import '../widgets/species_art.dart';
import 'compare_screen.dart';
import 'privacy_policy_screen.dart';
import 'quiz_screen.dart';
import 'species_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  int _navIndex = 0; // 0: Explore, 1: Journal, 2: Compare, 3: Quiz
  SpeciesCategory? _selectedCategory;
  ConservationStatus? _selectedStatus;
  Set<String> _favorites = {};
  int _highScore = 0;
  Species _compareLeft = kAllSpecies[0];
  Species _compareRight = kAllSpecies[12];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final favs = await LocalStorageService.instance.getFavorites();
    final best = await LocalStorageService.instance.getHighScore();
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _highScore = best;
    });
  }

  void _toggleFavorite(String id) {
    final next = Set<String>.from(_favorites);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    setState(() => _favorites = next);
    LocalStorageService.instance.setFavorites(next);
  }

  Species get _speciesOfDay {
    final day = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return kAllSpecies[day % kAllSpecies.length];
  }

  List<Species> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return kAllSpecies.where((s) {
      if (_navIndex == 1 && !_favorites.contains(s.id)) return false;
      if (_navIndex == 0 && _selectedCategory != null && s.category != _selectedCategory) {
        return false;
      }
      if (_navIndex == 0 && _selectedStatus != null && s.status != _selectedStatus) {
        return false;
      }
      if (q.isNotEmpty) {
        return s.name.toLowerCase().contains(q) ||
            s.scientificName.toLowerCase().contains(q) ||
            s.habitat.toLowerCase().contains(q) ||
            s.region.toLowerCase().contains(q) ||
            s.category.label.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void _openDetail(Species species) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpeciesDetailScreen(
          species: species,
          isFavorite: _favorites.contains(species.id),
          onToggleFavorite: () => _toggleFavorite(species.id),
          onCompare: (sp) => setState(() {
            _compareLeft = sp;
            _navIndex = 2;
          }),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _navIndex,
          children: [
            _buildExploreView(),
            _buildJournalView(),
            CompareTabView(
              left: _compareLeft,
              right: _compareRight,
              onPickLeft: (s) => setState(() => _compareLeft = s),
              onPickRight: (s) => setState(() => _compareRight = s),
            ),
            QuizTabView(
              highScore: _highScore,
              onNewHighScore: (best) => setState(() => _highScore = best),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0A2420),
        indicatorColor: const Color(0xFFF4B942).withValues(alpha: 0.24),
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: Color(0xFFF4B942)),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded, color: Color(0xFFF4B942)),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.compare_arrows_rounded),
            selectedIcon: Icon(Icons.compare_arrows_rounded, color: Color(0xFFF4B942)),
            label: 'Compare',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded, color: Color(0xFFF4B942)),
            label: 'Quiz',
          ),
        ],
      ),
    );
  }

  Widget _buildExploreView() {
    final list = _filtered;
    final spotlight = _speciesOfDay;

    return CustomScrollView(
      slivers: [
        // Editorial Hero Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Container(
              height: 162,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.28)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/hero_banner.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 1024,
                    cacheHeight: 500,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [
                          const Color(0xFF081F1C).withValues(alpha: 0.92),
                          const Color(0xFF081F1C).withValues(alpha: 0.35),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4B942).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Text(
                                'OFFLINE WILDLIFE ATLAS',
                                style: TextStyle(
                                  color: Color(0xFFF4B942),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: _showAboutDialog,
                              icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pocket Zoo',
                              style: TextStyle(
                                fontFamily: 'Courgette',
                                fontSize: 32,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${kAllSpecies.length} species  •  ${SpeciesCategory.values.length} classes  •  100% offline & ad-free',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Spotlight Card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              onTap: () => _openDetail(spotlight),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      spotlight.category.accent.withValues(alpha: 0.18),
                      const Color(0xFF0F2E2A),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: spotlight.category.accent.withValues(alpha: 0.38)),
                ),
                child: Row(
                  children: [
                    Text(spotlight.emblemEmoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SPECIES OF THE DAY',
                            style: TextStyle(
                              color: spotlight.category.accent,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            spotlight.name,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${spotlight.region} • ${spotlight.status.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Search + Category + Status Filters
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search species, habitat, or continent...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45)),
                    prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white54),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFF0F2E2A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _catChip(null, 'All (${kAllSpecies.length})', Icons.apps_rounded, const Color(0xFFF4B942)),
                      ...SpeciesCategory.values.map(
                        (cat) => _catChip(cat, cat.label, cat.icon, cat.accent),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _statusChip(null, 'Any Status', const Color(0xFF2EC4B6)),
                      ...ConservationStatus.values.map(
                        (st) => _statusChip(st, st.label, st.color),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Grid of Species Cards
        if (list.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No species match those filters.',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74,
              ),
              itemCount: list.length,
              itemBuilder: (_, idx) => _speciesCard(list[idx]),
            ),
          ),
      ],
    );
  }

  Widget _buildJournalView() {
    final saved = kAllSpecies.where((s) => _favorites.contains(s.id)).toList();
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: Text(
              'Field Journal',
              style: TextStyle(fontFamily: 'Courgette', fontSize: 30, color: Colors.white),
            ),
          ),
        ),
        if (saved.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Your Field Journal is empty.\nBookmark any animal to keep it saved offline here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.45),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74,
              ),
              itemCount: saved.length,
              itemBuilder: (_, idx) => _speciesCard(saved[idx]),
            ),
          ),
      ],
    );
  }

  Widget _speciesCard(Species s) {
    final isFav = _favorites.contains(s.id);
    return InkWell(
      onTap: () => _openDetail(s),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpeciesArtPlate(species: s, height: 122, borderRadius: 19),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.category.label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: s.category.accent,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _toggleFavorite(s.id),
                          child: Icon(
                            isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            size: 18,
                            color: isFav ? const Color(0xFFF4B942) : Colors.white38,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      s.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.58), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catChip(SpeciesCategory? cat, String label, IconData icon, Color accent) {
    final active = _selectedCategory == cat;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        showCheckmark: false,
        avatar: Icon(icon, size: 15, color: active ? const Color(0xFF081F1C) : accent),
        label: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF081F1C) : Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        selectedColor: accent,
        backgroundColor: const Color(0xFF0F2E2A),
        side: BorderSide(color: active ? accent : Colors.white.withValues(alpha: 0.08)),
        onSelected: (_) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  Widget _statusChip(ConservationStatus? st, String label, Color color) {
    final active = _selectedStatus == st;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = st),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.22) : const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? color : Colors.white.withValues(alpha: 0.08)),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? color : Colors.white70,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2E2A),
        title: const Text('About Pocket Zoo', style: TextStyle(fontFamily: 'Courgette', color: Colors.white)),
        content: Text(
          'Version 3.0.0\n'
          'Developer: Sandeep Dutta (AppRuLoft)\n\n'
          '• ${kAllSpecies.length} curated wildlife species across ${SpeciesCategory.values.length} taxonomic groups\n'
          '• Interactive species comparison & Field Ranger Quiz\n'
          '• 100% offline — zero ads, zero trackers, zero data collection\n'
          '• Family-friendly & COPPA compliant\n\n'
          'Contact: dutta15developer@gmail.com',
          style: const TextStyle(color: Colors.white70, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              );
            },
            child: const Text('Privacy Policy', style: TextStyle(color: Color(0xFF2EC4B6))),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
