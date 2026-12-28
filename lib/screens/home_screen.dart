import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../services/local_storage.dart';
import '../services/voice_service.dart';
import '../widgets/ribbon_celebration.dart';
import '../widgets/species_art.dart';
import 'atlas_screen.dart';
import 'compare_screen.dart';
import 'privacy_policy_screen.dart';
import 'quiz_screen.dart';
import 'species_detail_screen.dart';
import 'weekly_reveal_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<bool> onLargeTextChanged;
  final bool largeText;

  const HomeScreen({
    super.key,
    required this.onLargeTextChanged,
    required this.largeText,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  int _navIndex = 0; // 0: Explore, 1: Journal, 2: Compare, 3: Quiz
  int _journalSubTab = 0; // 0: Saved, 1: Atlas & Lab, 2: Progress & Settings
  SpeciesCategory? _selectedCategory;
  ConservationStatus? _selectedStatus;
  String? _selectedHabitatId;
  String? _pendingQuizTopic;

  Set<String> _favorites = {};
  Set<String> _discovered = {};
  QuizStats _quizStats = const QuizStats();
  bool _voiceEnabled = true;
  double _speechRate = 0.92;
  bool _deepModeDefault = false;

  Species _compareLeft = kAllSpecies[0];
  Species _compareRight = kAllSpecies[12];

  late WeeklyRevealSnapshot _weeklySnapshot;
  bool _showRibbonCelebration = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weeklySnapshot = evaluateWeeklyReveal(
      now: now,
      startMonday: mondayOf(now),
      previousMaxUnlocked: 1,
    );
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final favs = await LocalStorageService.instance.getFavorites();
    final disc = await LocalStorageService.instance.getDiscovered();
    final stats = await LocalStorageService.instance.getQuizStats();
    final settings = await LocalStorageService.instance.getSettings();
    final weeklyState = await LocalStorageService.instance.getWeeklyRevealState();

    final now = DateTime.now();
    final startMonday = parseIsoDate(weeklyState.startMondayIso) ?? mondayOf(now);
    final snapshot = evaluateWeeklyReveal(
      now: now,
      startMonday: startMonday,
      previousMaxUnlocked: weeklyState.maxUnlocked,
    );

    if (weeklyState.startMondayIso == null || snapshot.unlockedCount > weeklyState.maxUnlocked) {
      await LocalStorageService.instance.saveWeeklyRevealState(
        startMondayIso: formatIsoDate(snapshot.startMonday),
        maxUnlocked: snapshot.unlockedCount,
      );
    }

    final shouldCelebrate = snapshot.allRevealed && !weeklyState.congratsShown;
    if (shouldCelebrate) {
      await LocalStorageService.instance.saveWeeklyRevealState(congratsShown: true);
    }

    VoiceService.instance.enabled.value = settings.voiceEnabled;
    VoiceService.instance.speechRate.value = settings.speechRate;
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _discovered = disc;
      _quizStats = stats;
      _voiceEnabled = settings.voiceEnabled;
      _speechRate = settings.speechRate;
      _deepModeDefault = settings.deepMode;
      _weeklySnapshot = snapshot;
      if (snapshot.lockedRevealIds.contains(_compareLeft.id)) {
        _compareLeft = kAllSpecies[0];
      }
      if (snapshot.lockedRevealIds.contains(_compareRight.id)) {
        _compareRight = kAllSpecies[12];
      }
      if (shouldCelebrate) {
        _showRibbonCelebration = true;
      }
    });
  }

  void _openWeeklyVault() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WeeklyRevealScreen(
          snapshot: _weeklySnapshot,
          onOpenSpecies: _openDetail,
          onReplayCelebration: () {
            Navigator.of(context).pop();
            setState(() => _showRibbonCelebration = true);
          },
        ),
      ),
    );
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

  void _markDiscovered(String id) {
    if (_discovered.contains(id)) return;
    final next = Set<String>.from(_discovered)..add(id);
    setState(() => _discovered = next);
    LocalStorageService.instance.setDiscovered(next);
  }

  List<Species> get _unlockedSpecies => unlockedSpeciesFor(_weeklySnapshot.lockedRevealIds);

  Species get _speciesOfDay {
    final pool = _unlockedSpecies;
    final day = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return pool[day % pool.length];
  }

  List<Species> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _unlockedSpecies.where((s) {
      if (_selectedCategory != null && s.category != _selectedCategory) return false;
      if (_selectedStatus != null && s.status != _selectedStatus) return false;
      if (_selectedHabitatId != null && !s.habitatIds.contains(_selectedHabitatId)) return false;
      if (q.isNotEmpty) {
        return s.name.toLowerCase().contains(q) ||
            s.scientificName.toLowerCase().contains(q) ||
            s.orderName.toLowerCase().contains(q) ||
            s.familyName.toLowerCase().contains(q) ||
            s.habitat.toLowerCase().contains(q) ||
            s.region.toLowerCase().contains(q) ||
            s.category.label.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void _openDetail(Species species) {
    _markDiscovered(species.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpeciesDetailScreen(
          species: species,
          isFavorite: _favorites.contains(species.id),
          defaultDeepMode: _deepModeDefault,
          lockedIds: _weeklySnapshot.lockedRevealIds,
          onToggleFavorite: () => _toggleFavorite(species.id),
          onCompare: (sp) => setState(() {
            _compareLeft = sp;
            _navIndex = 2;
          }),
          onStartCategoryQuiz: (cat) => setState(() {
            _pendingQuizTopic = cat.name;
            _navIndex = 3;
          }),
          onOpenSpecies: _openDetail,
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
    return Stack(
      children: [
        Scaffold(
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
                  lockedIds: _weeklySnapshot.lockedRevealIds,
                  onPickLeft: (s) => setState(() => _compareLeft = s),
                  onPickRight: (s) => setState(() => _compareRight = s),
                ),
                QuizTabView(
                  stats: _quizStats,
                  initialTopic: _pendingQuizTopic,
                  onConsumedInitialTopic: () => _pendingQuizTopic = null,
                  onStatsUpdated: (s) => setState(() => _quizStats = s),
                  onOpenSpecies: _openDetail,
                ),
              ],
            ),
          ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0A2420),
        indicatorColor: const Color(0xFFF4B942).withValues(alpha: 0.24),
        selectedIndex: _navIndex,
        onDestinationSelected: (i) {
          VoiceService.instance.stop();
          setState(() => _navIndex = i);
        },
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
        ),
        if (_showRibbonCelebration)
          RibbonCelebrationOverlay(
            onClose: () => setState(() => _showRibbonCelebration = false),
          ),
      ],
    );
  }

  // Matches the clean v3.0 Explore layout exactly, updated with 300 species (250 + 50 Monday reveals) & 9 groups.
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
                              '${_unlockedSpecies.length} / ${kAllSpecies.length} species  •  ${SpeciesCategory.values.length} groups  •  100% offline',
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

        // Sleek Monday Mystery Vault Bar (50 sequential weekly reveals)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: InkWell(
              onTap: _openWeeklyVault,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C2622),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.32)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4B942).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _weeklySnapshot.allRevealed
                            ? Icons.celebration_rounded
                            : Icons.lock_clock_rounded,
                        color: const Color(0xFFF4B942),
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _weeklySnapshot.allRevealed
                                ? 'ALL $kWeeklyRevealTotal MONDAY MYSTERIES UNLOCKED!'
                                : 'MONDAY MYSTERY • ${_weeklySnapshot.unlockedCount} / $kWeeklyRevealTotal REVEALED',
                            style: const TextStyle(
                              color: Color(0xFFF4B942),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            _weeklySnapshot.allRevealed
                                ? 'Tap to blast congratulations ribbons again!'
                                : 'Next reveal: ${formatShortMonday(_weeklySnapshot.nextRevealMonday)} • Tap for hint',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFF4B942), size: 14),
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
                      _catChip(null, 'All (${_unlockedSpecies.length})', Icons.apps_rounded, const Color(0xFFF4B942)),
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
                if (_selectedHabitatId != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Habitat: ${kHabitats.firstWhere((h) => h.id == _selectedHabitatId).name} (${list.length})',
                        style: const TextStyle(color: Color(0xFFF4B942), fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => setState(() => _selectedHabitatId = null),
                        child: const Text('Clear', style: TextStyle(color: Color(0xFF2EC4B6), fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        // Grid of Species Cards (clean v3.0 card style)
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Field Journal',
                style: TextStyle(fontFamily: 'Courgette', fontSize: 30, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: [
                    _journalTabBtn(0, 'Saved (${_favorites.length})'),
                    _journalTabBtn(1, 'Atlas & Lab'),
                    _journalTabBtn(2, 'Badges & Voice'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _journalSubTab,
            children: [
              _buildSavedList(),
              AtlasTabView(
                showHeader: false,
                lockedIds: _weeklySnapshot.lockedRevealIds,
                onOpenSpecies: _openDetail,
                onFilterHabitat: (habId) => setState(() {
                  _selectedHabitatId = habId;
                  _selectedCategory = null;
                  _selectedStatus = null;
                  _navIndex = 0;
                }),
              ),
              _buildBadgesAndSettings(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _journalTabBtn(int idx, String label) {
    final active = _journalSubTab == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _journalSubTab = idx),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFF4B942) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: active ? const Color(0xFF081F1C) : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedList() {
    final saved = kAllSpecies.where((s) => _favorites.contains(s.id)).toList();
    if (saved.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Your Field Journal is empty.\nBookmark any animal to keep it saved offline here!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.45),
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: saved.length,
      itemBuilder: (_, idx) => _speciesCard(saved[idx]),
    );
  }

  Widget _buildBadgesAndSettings() {
    final indiaDiscovered = kAllSpecies.where((s) => s.indiaPresence && _discovered.contains(s.id)).length;
    final badges = <_BadgeItem>[
      _BadgeItem('First Step', 'Open 1 species profile', '🌱', _discovered.isNotEmpty),
      _BadgeItem('Field Explorer', 'Discover 15 species', '🧭', _discovered.length >= 15),
      _BadgeItem('Atlas Master', 'Discover 50 species', '📚', _discovered.length >= 50),
      _BadgeItem('India Ranger', 'Discover 10 India species', '🇮🇳', indiaDiscovered >= 10),
      _BadgeItem('Bookworm', 'Bookmark 5 favourites', '🔖', _favorites.length >= 5),
      _BadgeItem('Quiz Rookie', 'Finish 1 quiz round', '🎯', _quizStats.roundsPlayed >= 1),
      _BadgeItem('High Scorer', 'Score 7 or 8 in a round', '⭐', _quizStats.highScore >= 7),
      _BadgeItem('Perfect 8/8', 'Ace an entire round', '🏆', _quizStats.highScore >= 8),
      _BadgeItem('Mystery Master', 'Reveal all 50 Mondays', '🎉', _weeklySnapshot.allRevealed),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2EC4B6).withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Species Discovered', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  Text('${_discovered.length} / ${kAllSpecies.length}', style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_discovered.length / kAllSpecies.length).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF2EC4B6)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Local Explorer Badges', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.35,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: badges.map((b) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: b.earned ? const Color(0xFFF4B942).withValues(alpha: 0.14) : const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: b.earned ? const Color(0xFFF4B942).withValues(alpha: 0.65) : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Text(b.earned ? b.emoji : '🔒', style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: b.earned ? const Color(0xFFF4B942) : Colors.white60, fontSize: 12, fontWeight: FontWeight.w800)),
                          Text(b.desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              )).toList(),
        ),
        const SizedBox(height: 18),
        const Text('Accessibility & Voice Settings', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Voice Read-Aloud & Pronunciation', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                subtitle: const Text('Uses Android’s offline built-in Text-to-Speech', style: TextStyle(color: Colors.white60, fontSize: 11.5)),
                value: _voiceEnabled,
                onChanged: (v) {
                  VoiceService.instance.enabled.value = v;
                  if (!v) VoiceService.instance.stop();
                  setState(() => _voiceEnabled = v);
                  LocalStorageService.instance.saveSettings(voiceEnabled: v);
                },
              ),
              Row(
                children: [
                  const Text('Speech Speed', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                  Expanded(
                    child: Slider(
                      value: _speechRate,
                      min: 0.65,
                      max: 1.25,
                      divisions: 6,
                      label: '${_speechRate.toStringAsFixed(2)}×',
                      onChanged: (v) {
                        VoiceService.instance.speechRate.value = v;
                        setState(() => _speechRate = v);
                        LocalStorageService.instance.saveSettings(speechRate: v);
                      },
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Default to Deep Dive Mode', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                subtitle: const Text('Open full ecology & life-cycle notes automatically', style: TextStyle(color: Colors.white60, fontSize: 11.5)),
                value: _deepModeDefault,
                onChanged: (v) {
                  setState(() => _deepModeDefault = v);
                  LocalStorageService.instance.saveSettings(deepMode: v);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Larger Reading Text', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                subtitle: const Text('Boosts text size slightly for comfortable reading', style: TextStyle(color: Colors.white60, fontSize: 11.5)),
                value: widget.largeText,
                onChanged: (v) {
                  widget.onLargeTextChanged(v);
                  LocalStorageService.instance.saveSettings(largeText: v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                icon: const Icon(Icons.privacy_tip_outlined, size: 17),
                label: const Text('Privacy Policy'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showAboutDialog,
                icon: const Icon(Icons.info_outline_rounded, size: 17),
                label: const Text('About App'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Exact v3.0 clean species card style.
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
          'Version 3.1.0\n'
          'Developer: Sandeep Dutta (AppRuLoft)\n\n'
          '• ${kAllSpecies.length} species across ${SpeciesCategory.values.length} taxonomic groups\n'
          '• ${kQuizQuestions.length} offline quiz questions (8-Q rounds, 3 formats)\n'
          '• ${kHabitats.length} habitats, ${kScienceExplainers.length} superpowers & ${kMythCards.length} myth busters\n'
          '• ${kGlossaryTerms.length}-term searchable Animal Wordbook\n'
          '• Offline Android Text-to-Speech pronunciation\n'
          '• 100% offline — zero ads, zero trackers, zero data collection\n\n'
          'Contact: dutta15developer@gmail.com',
          style: const TextStyle(color: Colors.white70, height: 1.45, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
            },
            child: const Text('Privacy Policy', style: TextStyle(color: Color(0xFF2EC4B6))),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _BadgeItem {
  final String title;
  final String desc;
  final String emoji;
  final bool earned;
  _BadgeItem(this.title, this.desc, this.emoji, this.earned);
}
