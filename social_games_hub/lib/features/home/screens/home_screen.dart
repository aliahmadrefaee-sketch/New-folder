import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/user_preferences.dart';
import '../../../main.dart';
import '../../mafia_game/screens/mafia_setup_screen.dart';
import '../../trivia_game/screens/category_selection_screen.dart';
import '../../whout_game/screens/player_setup_screen.dart';
import '../../would_you_rather/screens/would_you_rather_screen.dart';
import '../../memory_match/screens/memory_match_screen.dart';
import '../../tic_tac_toe/screens/tic_tac_toe_screen.dart';
import '../../sudoku/screens/sudoku_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  // ----- Profile State -----
  String _nickname = '';
  int _age = 0;
  bool _profileLoaded = false;
  bool _showOnboarding = false;

  // ----- Drawer State -----
  bool _hapticEnabled = true;
  int _starRating = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ----- Bottom Nav State -----
  int _selectedIndex = 1; // center = home
  late AnimationController _navAnimController;
  late AnimationController _searchAnimController;
  late ScrollController _scrollController;
  bool _isNavVisible = true;

  // ----- Onboarding Controllers -----
  final TextEditingController _nicknameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  // ----- Search State -----
  bool _isSearching = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _navAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );
    _searchAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _loadProfile();
  }

  @override
  void dispose() {
    _navAnimController.dispose();
    _searchAnimController.dispose();
    _scrollController.dispose();
    _nicknameCtrl.dispose();
    _ageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_isNavVisible) {
        setState(() => _isNavVisible = false);
        _navAnimController.reverse();
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isNavVisible) {
        setState(() => _isNavVisible = true);
        _navAnimController.forward();
      }
    }
  }

  Future<void> _loadProfile() async {
    final has = await UserPreferences.hasUserProfile();
    if (!has) {
      setState(() {
        _showOnboarding = true;
        _profileLoaded = true;
      });
    } else {
      final nick = await UserPreferences.getNickname();
      final age = await UserPreferences.getAge();
      final haptic = await UserPreferences.getHaptic();
      setState(() {
        _nickname = nick;
        _age = age;
        _hapticEnabled = haptic;
        _profileLoaded = true;
      });
    }
  }

  Future<void> _saveOnboarding() async {
    final nick = _nicknameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    if (nick.isEmpty || age <= 0) return;
    await UserPreferences.saveUserProfile(nickname: nick, age: age);
    setState(() {
      _nickname = nick;
      _age = age;
      _showOnboarding = false;
    });
  }

  Future<void> _logout() async {
    await UserPreferences.clearProfile();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  void _triggerHaptic() {
    if (_hapticEnabled) HapticFeedback.lightImpact();
  }

  // ──────────────────────────────────────────────────
  //  BUILD
  // ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (!_profileLoaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A1128),
        body: Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF0A1128),
      extendBody: true,

      // ── APPBAR ──
      appBar: _buildAppBar(),

      // ── END DRAWER ──
      endDrawer: _buildEndDrawer(),

      // ── BODY ──
      body: Stack(
        children: [
          _buildBackgroundPatterns(),
          _buildBody(),
          // Bottom nav
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomNav(),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  APP BAR
  // ──────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.white.withOpacity(0.05),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // ── Leading: Profile Capsule ──
                    _buildProfileCapsule(),
                    const Spacer(),
                    // ── Title ──
                    Text(
                      '4 FUN',
                      style: GoogleFonts.nunito(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 3,
                        shadows: [
                          const Shadow(color: Colors.cyanAccent, blurRadius: 12),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // ── Search ──
                    _buildNeonIconButton(
                      Icons.search_rounded,
                      Colors.cyanAccent,
                      () {
                        _triggerHaptic();
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) {
                            _searchCtrl.clear();
                            _searchQuery = '';
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 4),
                    // ── Drawer Toggle ──
                    _buildNeonIconButton(
                      Icons.menu_rounded,
                      Colors.pinkAccent,
                      () {
                        _triggerHaptic();
                        _scaffoldKey.currentState?.openEndDrawer();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCapsule() {
    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        _scaffoldKey.currentState?.openEndDrawer();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.7), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.25),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
          gradient: LinearGradient(
            colors: [
              Colors.cyanAccent.withOpacity(0.15),
              Colors.pinkAccent.withOpacity(0.1),
            ],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.cyanAccent.withOpacity(0.2),
                border: Border.all(color: Colors.cyanAccent, width: 1),
              ),
              child: const Icon(Icons.person_rounded, color: Colors.cyanAccent, size: 16),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nickname.isNotEmpty ? _nickname : 'Guest',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                if (_age > 0)
                  Text(
                    'Age $_age',
                    style: GoogleFonts.nunito(
                      color: Colors.cyanAccent.withOpacity(0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNeonIconButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.25), blurRadius: 10),
          ],
          color: color.withOpacity(0.1),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  SEARCH BAR
  // ──────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 250),
      offset: _isSearching ? Offset.zero : const Offset(0, -1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: _isSearching ? 1 : 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: TextField(
                controller: _searchCtrl,
                style: GoogleFonts.nunito(color: Colors.white),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search games...',
                  hintStyle: GoogleFonts.nunito(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.cyanAccent),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  BODY
  // ──────────────────────────────────────────────────
  Widget _buildBody() {
    final allGames = _games(context);
    final filtered = _searchQuery.isEmpty
        ? allGames
        : allGames.where((g) {
            final title = (g['title'] as String).toLowerCase();
            final sub = (g['subtitle'] as String).toLowerCase();
            return title.contains(_searchQuery) || sub.contains(_searchQuery);
          }).toList();

    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)
                .copyWith(bottom: 120),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final g = filtered[index];
              return _buildGameCard(
                titleText: g['title'] as String,
                subtitleText: g['subtitle'] as String,
                icon: g['icon'] as IconData,
                gradientColors: g['gradient'] as List<Color>,
                onTap: g['onTap'] as VoidCallback,
                isFirstEntry: index == 0 && _searchQuery.isEmpty,
              );
            },
          ),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────
  //  END DRAWER
  // ──────────────────────────────────────────────────
  Widget _buildEndDrawer() {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xCC0A1128), Color(0xCC1A1040)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border(
                left: BorderSide(
                    color: Colors.cyanAccent.withOpacity(0.3), width: 1.5),
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Drawer Header ──
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.cyanAccent, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withOpacity(0.4),
                                  blurRadius: 20,
                                )
                              ],
                              gradient: LinearGradient(colors: [
                                Colors.cyanAccent.withOpacity(0.2),
                                Colors.pinkAccent.withOpacity(0.15),
                              ]),
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: Colors.cyanAccent, size: 38),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _nickname.isNotEmpty ? _nickname : 'Guest',
                            style: GoogleFonts.nunito(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                          if (_age > 0)
                            Text(
                              'Age $_age',
                              style: GoogleFonts.nunito(
                                color: Colors.cyanAccent,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    _drawerDivider(),

                    // ── Haptic Toggle ──
                    _buildDrawerSection(
                      icon: Icons.vibration_rounded,
                      iconColor: Colors.cyanAccent,
                      title: 'Haptic Feedback',
                      trailing: Switch(
                        value: _hapticEnabled,
                        onChanged: (v) async {
                          setState(() => _hapticEnabled = v);
                          await UserPreferences.setHaptic(v);
                          if (v) HapticFeedback.mediumImpact();
                        },
                        activeColor: Colors.cyanAccent,
                        activeTrackColor: Colors.cyanAccent.withOpacity(0.3),
                      ),
                    ),

                    _drawerDivider(),

                    // ── About Developer ──
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.info_outline_rounded,
                                color: Colors.pinkAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'About Developer',
                              style: GoogleFonts.nunito(
                                color: Colors.pinkAccent,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: Colors.pinkAccent.withOpacity(0.3),
                                  width: 1),
                              color: Colors.pinkAccent.withOpacity(0.07),
                            ),
                            child: Text(
                              'أنا علي أحمد الرفاعي... طالب من جامعة فيلادلفيا... صممت هذا التطبيق بهدف جمع الألعاب في مكان واحد',
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.cairo(
                                color: Colors.white.withOpacity(0.88),
                                fontSize: 14,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    _drawerDivider(),

                    // ── Share App ──
                    _buildDrawerButton(
                      icon: Icons.share_rounded,
                      color: Colors.cyanAccent,
                      label: 'Share App',
                      onTap: () {
                        _triggerHaptic();
                        Share.share(
                          '🎮 Check out "4 FUN" – a collection of amazing social games! Download now and play with friends!',
                          subject: '4 FUN App',
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // ── Rate App ──
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.amber.withOpacity(0.4), width: 1),
                        color: Colors.amber.withOpacity(0.06),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.star_rate_rounded,
                                color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Rate the App',
                              style: GoogleFonts.nunito(
                                color: Colors.amber,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              return GestureDetector(
                                onTap: () {
                                  _triggerHaptic();
                                  setState(() => _starRating = i + 1);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    i < _starRating
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: i < _starRating
                                        ? Colors.amber
                                        : Colors.white30,
                                    size: 36,
                                    shadows: i < _starRating
                                        ? [
                                            const Shadow(
                                              color: Colors.amber,
                                              blurRadius: 12,
                                            )
                                          ]
                                        : null,
                                  ),
                                ),
                              );
                            }),
                          ),
                          if (_starRating > 0)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _starRating == 5
                                      ? '⭐ Thank you!'
                                      : 'Thanks for $_starRating ★',
                                  style: GoogleFonts.nunito(
                                      color: Colors.amber, fontSize: 13),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    _drawerDivider(),

                    // ── Logout ──
                    _buildDrawerButton(
                      icon: Icons.logout_rounded,
                      color: Colors.redAccent,
                      label: 'Logout',
                      onTap: _logout,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _drawerDivider() => Divider(
      color: Colors.white.withOpacity(0.1), thickness: 1, height: 1);

  Widget _buildDrawerSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildDrawerButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.15), blurRadius: 12)
          ],
          color: color.withOpacity(0.08),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  BOTTOM NAV
  // ──────────────────────────────────────────────────
  Widget _buildBottomNav() {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      offset: _isNavVisible ? Offset.zero : const Offset(0, 1.5),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _isNavVisible ? 1.0 : 0.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(38),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  border:
                      Border.all(color: Colors.white.withOpacity(0.15)),
                  borderRadius: BorderRadius.circular(38),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(0, Icons.explore_rounded, Icons.explore_outlined, 'Explore'),
                    _buildCenterNavItem(),
                    _buildNavItem(2, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        setState(() => _selectedIndex = index);
      },
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isActive ? activeIcon : inactiveIcon,
                key: ValueKey(isActive),
                color: isActive ? Colors.cyanAccent : Colors.white38,
                size: isActive ? 28 : 24,
                shadows: isActive
                    ? [
                        const Shadow(
                            color: Colors.cyanAccent, blurRadius: 14),
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: isActive ? Colors.cyanAccent : Colors.white38,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterNavItem() {
    final isActive = _selectedIndex == 1;
    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        setState(() => _selectedIndex = 1);
      },
      child: Transform.translate(
        offset: const Offset(0, -8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: isActive
                  ? [Colors.cyanAccent, const Color(0xFF00B0FF)]
                  : [const Color(0xFF1E3A5F), const Color(0xFF102040)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent
                    .withOpacity(isActive ? 0.6 : 0.15),
                blurRadius: isActive ? 24 : 8,
                spreadRadius: isActive ? 2 : 0,
              ),
            ],
            border: Border.all(
              color: isActive
                  ? Colors.cyanAccent
                  : Colors.cyanAccent.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Icon(
            Icons.home_rounded,
            color: isActive ? const Color(0xFF0A1128) : Colors.cyanAccent,
            size: 30,
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  ONBOARDING OVERLAY
  // ──────────────────────────────────────────────────
  Widget _buildOnboardingOverlay() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: Material(
        color: Colors.transparent, // Fixes "No Material widget found"
        child: Container(
          color: Colors.black.withOpacity(0.7),
          child: Center(
            child: SingleChildScrollView(
              // Fixes bottom overflow on small screens
              padding: EdgeInsets.only(
                left: 28,
                right: 28,
                bottom: MediaQuery.of(context).viewInsets.bottom + 28,
                top: 28,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                          color: Colors.cyanAccent.withOpacity(0.5), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.cyanAccent.withOpacity(0.2),
                            blurRadius: 30)
                      ],
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.white.withOpacity(0.04),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.cyanAccent, width: 2),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.cyanAccent.withOpacity(0.4),
                                  blurRadius: 20)
                            ],
                            color: Colors.cyanAccent.withOpacity(0.15),
                          ),
                          child: const Icon(Icons.waving_hand_rounded,
                              color: Colors.cyanAccent, size: 34),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'مرحباً بك! 👋',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tell us a bit about yourself',
                          style: GoogleFonts.nunito(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 24),
  
                        // Nickname field
                        _buildOnboardingField(
                          controller: _nicknameCtrl,
                          label: 'Nickname',
                          icon: Icons.badge_rounded,
                          color: Colors.cyanAccent,
                          textInputType: TextInputType.name,
                        ),
                        const SizedBox(height: 14),
  
                        // Age field
                        _buildOnboardingField(
                          controller: _ageCtrl,
                          label: 'Age',
                          icon: Icons.cake_rounded,
                          color: Colors.pinkAccent,
                          textInputType: TextInputType.number,
                        ),
                        const SizedBox(height: 24),
  
                        // Let's Go button
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            _saveOnboarding();
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: const LinearGradient(
                                colors: [Colors.cyanAccent, Color(0xFF00B0FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.cyanAccent.withOpacity(0.45),
                                    blurRadius: 20)
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.rocket_launch_rounded,
                                    color: Color(0xFF0A1128), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  "Let's Play!",
                                  style: GoogleFonts.nunito(
                                    color: const Color(0xFF0A1128),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
    required TextInputType textInputType,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: TextField(
          controller: controller,
          keyboardType: textInputType,
          style: GoogleFonts.nunito(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            labelText: label,
            labelStyle:
                GoogleFonts.nunito(color: color.withOpacity(0.9), fontSize: 13),
            prefixIcon: Icon(icon, color: color, size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.07),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color.withOpacity(0.4), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  GAMES LIST DATA
  // ──────────────────────────────────────────────────
  List<Map<String, dynamic>> _games(BuildContext context) => [
        {
          'title': 'برا السالفة',
          'subtitle': "Who's Out?",
          'icon': Icons.masks_outlined,
          'gradient': const [Color(0xFFFF512F), Color(0xFFDD2476)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlayerSetupScreen()),
              ),
        },
        {
          'title': 'مافيا',
          'subtitle': 'Mafia Village',
          'icon': Icons.radio_button_unchecked,
          'gradient': const [Color(0xFFE040FB), Color(0xFF651FFF)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MafiaSetupScreen()),
              ),
        },
        {
          'title': 'تحدي المعارف',
          'subtitle': 'Trivia Challenge',
          'icon': Icons.lightbulb_outline,
          'gradient': const [Color(0xFF18FFFF), Color(0xFF00B0FF)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CategorySelectionScreen()),
              ),
        },
        {
          'title': 'لو خيروك',
          'subtitle': 'Would You Rather',
          'icon': Icons.help_outline,
          'gradient': const [Color(0xFF00E676), Color(0xFF00838F)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WouldYouRatherScreen()),
              ),
        },
        {
          'title': 'لعبة الذاكرة',
          'subtitle': 'Memory Match',
          'icon': Icons.grid_view_rounded,
          'gradient': const [Color(0xFF4B79A1), Color(0xFF283E51)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MemoryMatchScreen()),
              ),
        },
        {
          'title': 'سودوكو',
          'subtitle': 'Sudoku',
          'icon': Icons.apps_rounded,
          'gradient': const [Color(0xFF5C258D), Color(0xFF4389A2)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SudokuScreen()),
              ),
        },
        {
          'title': 'X O',
          'subtitle': 'Tic Tac Toe',
          'icon': Icons.grid_3x3_rounded,
          'gradient': const [Color(0xFF834D9B), Color(0xFFD04ED6)],
          'onTap': () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TicTacToeScreen()),
              ),
        },
      ];

  // ──────────────────────────────────────────────────
  //  GAME CARD
  // ──────────────────────────────────────────────────
  Widget _buildGameCard({
    required String titleText,
    required String subtitleText,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
    required bool isFirstEntry,
  }) {
    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        onTap();
      },
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: gradientColors[0].withOpacity(0.7), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.35),
              blurRadius: 20,
              spreadRadius: -2,
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    gradientColors[0].withOpacity(0.2),
                    Colors.white.withOpacity(0.02),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: gradientColors[0].withOpacity(0.8),
                          width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: gradientColors[0].withOpacity(0.4),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titleText,
                          style: GoogleFonts.cairo(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        Text(
                          subtitleText,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  isFirstEntry
                      ? _buildTrianglePlayButton(gradientColors)
                      : _buildCirclePlayButton(gradientColors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrianglePlayButton(List<Color> gradientColors) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [gradientColors[0], gradientColors[1]],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Container(
        padding: const EdgeInsets.only(left: 8),
        child: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 54,
        ),
      ),
    );
  }

  Widget _buildCirclePlayButton(List<Color> gradientColors) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gradientColors[0].withOpacity(0.15),
        border:
            Border.all(color: gradientColors[0].withOpacity(0.5), width: 2),
      ),
      child: Center(
        child: Icon(
          Icons.play_arrow_rounded,
          color: gradientColors[0].withOpacity(0.9),
          size: 32,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────
  //  BACKGROUND
  // ──────────────────────────────────────────────────
  Widget _buildBackgroundPatterns() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A1128), Color(0xFF1A2A4A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          top: -100,
          right: -50,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.cyanAccent.withOpacity(0.08),
                  Colors.transparent
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -100,
          child: Container(
            width: 500,
            height: 500,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.pinkAccent.withOpacity(0.06),
                  Colors.transparent
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: StarsPainter()),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────
//  STARS PAINTER
// ──────────────────────────────────────────────────
class StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.6);
    final positions = [
      const Offset(20, 50),
      const Offset(100, 120),
      const Offset(300, 40),
      const Offset(350, 200),
      const Offset(50, 300),
      const Offset(120, 380),
      const Offset(400, 350),
      const Offset(150, 500),
      const Offset(250, 600),
      const Offset(50, 700),
      const Offset(320, 750),
      const Offset(200, 250),
    ];
    for (var pos in positions) {
      if (pos.dx < size.width && pos.dy < size.height) {
        canvas.drawCircle(pos, 1.5, paint);
        canvas.drawCircle(
          pos,
          4.0,
          Paint()
            ..color = Colors.white.withOpacity(0.1)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
