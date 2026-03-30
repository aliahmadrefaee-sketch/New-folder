import 'package:flutter/material.dart';
import 'package:social_games_hub/features/home/screens/home_screen.dart';
import 'package:social_games_hub/shared/widgets/liquid_button.dart';
import 'package:social_games_hub/shared/widgets/liquid_tabs.dart';
import 'package:social_games_hub/shared/widgets/frosted_text_field.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background ambient shapes to enhance the glassmorphism
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFF9B51E0), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFF00C9FF), Colors.transparent],
                ),
              ),
            ),
          ),
          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      size: 80,
                      color: Color(0xFF9B51E0),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Welcome to 4 FUN',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    LiquidTabs(
                      tabs: const ['Login', 'Register'],
                      onChanged: (index) {},
                    ),
                    const SizedBox(height: 32),

                    const FrostedTextField(
                      hintText: 'Email address...',
                      prefixIcon: Icon(Icons.email_outlined, color: Colors.black45),
                    ),
                    const SizedBox(height: 16),
                    
                    const FrostedTextField(
                      hintText: 'Password...',
                      obscureText: true,
                      prefixIcon: Icon(Icons.lock_outline, color: Colors.black45),
                    ),
                    const SizedBox(height: 32),

                    LiquidButton(
                      text: 'LOGIN',
                      gradientColors: const [Color(0xFF9B51E0), Color(0xFFFF61D2)],
                      onPressed: () {
                        // Navigate to Dashboard
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    LiquidButton(
                      text: 'CONTINUE AS GUEST',
                      gradientColors: const [Color(0xFF00C9FF), Color(0xFF92FE9D)],
                      onPressed: () {
                        // Continue as guest
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
