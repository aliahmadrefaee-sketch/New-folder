import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/services/user_preferences.dart';
import 'features/auth/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences before running the app to prevent the splash screen freeze
  await SharedPreferences.getInstance();
  
  // Ensure the app properly checks SharedPreferences for existing data before showing the onboarding screen
  final bool hasProfile = await UserPreferences.hasUserProfile();

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ThemeProvider())],
      child: SocialGamesHubApp(hasProfile: hasProfile),
    ),
  );
}

class SocialGamesHubApp extends StatelessWidget {
  final bool hasProfile;
  const SocialGamesHubApp({super.key, required this.hasProfile});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: '4 FUN',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: hasProfile ? const SplashScreen() : const OnboardingScreen(),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ONBOARDING SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nicknameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  Future<void> _saveAndContinue() async {
    final nick = _nicknameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    
    if (nick.isEmpty || age <= 0) return;
    
    HapticFeedback.mediumImpact();
    await UserPreferences.saveUserProfile(nickname: nick, age: age);
    
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold wrapped around the entire UI fixes the "No Material widget found"
    return Scaffold(
      backgroundColor: const Color(0xFF0A1128),
      body: Stack(
        children: [
          // Background ambient shapes for 100% Antigravity Neon/Glassmorphism style
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.cyanAccent.withOpacity(0.15), Colors.transparent],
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
                  colors: [Colors.pinkAccent.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              // SingleChildScrollView fixes the "Bottom Overflowed" error
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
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
                          const SizedBox(height: 32),
    
                          // Let's Go button
                          GestureDetector(
                            onTap: _saveAndContinue,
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
        ],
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
}
