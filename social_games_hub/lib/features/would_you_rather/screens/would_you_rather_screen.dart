import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WouldYouRatherScreen extends StatefulWidget {
  const WouldYouRatherScreen({super.key});

  @override
  State<WouldYouRatherScreen> createState() => _WouldYouRatherScreenState();
}

class _WouldYouRatherScreenState extends State<WouldYouRatherScreen>
    with TickerProviderStateMixin {
  // Fun/Weird question list
  static const _questions = [
    [
      'تأكل شوكولاتة كل يوم لكن لا تأكل بيتزا أبداً',
      'تأكل بيتزا كل يوم لكن لا تأكل شوكولاتة أبداً',
    ],
    ['تطير في السماء', 'تغوص في البحر'],
    ['تعرف كل أسرار أصدقائك', 'يخبرك أصدقاؤك بكل شيء عنك'],
    ['تكون مشهوراً بلا مال', 'تكون ثرياً بلا شهرة'],
    ['تعيش 500 سنة', 'تعيش 100 سنة بصحة مثالية'],
    ['تتحدث مع الحيوانات', 'تفهم لغة كل البشر'],
    ['لا تنام أبداً', 'تنام دائماً'],
    ['لا تشعر بالبرد أبداً', 'لا تشعر بالحر أبداً'],
    ['تكون خفياً لا يراك أحد', 'تستطيع القراءة الذهنية'],
    ['تسافر في الزمن للماضي', 'تسافر في الزمن للمستقبل'],
    ['تكون أذكى شخص في العالم', 'تكون أقوى شخص في العالم'],
    ['تعيش بلا إنترنت', 'تعيش بلا تلفاز'],
    ['يضحك الناس عليك دائماً', 'لا يلاحظك أحد أبداً'],
    ['تكون عملاقاً طوله 3 أمتار', 'تكون قزماً طوله متر واحد'],
    ['تضيع في الغابة', 'تضيع في الصحراء'],
  ];

  // Shuffled deck — questions play in random order with no repeats per round.
  final List<int> _deck = [];
  int _currentIndex = 0;
  int _questionNumber = 0; // 1-based counter shown to user
  int? _selectedChoice;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _choiceController;

  @override
  void initState() {
    super.initState();
    _shuffleDeck();
    _currentIndex = _deck.removeAt(0);
    _questionNumber = 1;
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
    _choiceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _shuffleDeck() {
    _deck.clear();
    _deck.addAll(List.generate(_questions.length, (i) => i)..shuffle());
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _choiceController.dispose();
    super.dispose();
  }

  void _selectChoice(int choice) {
    if (_selectedChoice != null) return;
    setState(() => _selectedChoice = choice);
    _choiceController.forward();
  }

  void _nextQuestion() {
    _fadeController.reset();
    _choiceController.reset();
    // Refill deck when exhausted
    if (_deck.isEmpty) _shuffleDeck();
    setState(() {
      _currentIndex = _deck.removeAt(0);
      _questionNumber++;
      _selectedChoice = null;
    });
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final pair = _questions[_currentIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'لو خيروك',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withAlpha(40),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.greenAccent.withAlpha(120)),
              ),
              child: Text(
                'سؤال #$_questionNumber',
                style: GoogleFonts.cairo(
                  color: Colors.greenAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF013220), Color(0xFF000D09)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                const SizedBox(height: 16),
                // "OR" Badge in middle
                Text(
                  '🎯  أيهما تختار؟',
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    color: Colors.greenAccent.shade400,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                // Left / top choice
                Expanded(
                  child: _buildChoiceCard(
                    text: pair[0],
                    index: 0,
                    color: const Color(0xFF1B5E20),
                    glowColor: Colors.green,
                  ),
                ),
                // OR divider
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF013220),
                      border: Border.all(color: Colors.greenAccent, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.greenAccent.withAlpha(60),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'OR',
                        style: GoogleFonts.cairo(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                // Right / bottom choice
                Expanded(
                  child: _buildChoiceCard(
                    text: pair[1],
                    index: 1,
                    color: const Color(0xFF004D40),
                    glowColor: Colors.tealAccent,
                  ),
                ),
                const SizedBox(height: 20),
                if (_selectedChoice != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: _nextQuestion,
                        icon: const Icon(Icons.skip_next_rounded),
                        label: Text(
                          'سؤال تالٍ',
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent.shade700,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 8,
                          shadowColor: Colors.greenAccent.withAlpha(80),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard({
    required String text,
    required int index,
    required Color color,
    required Color glowColor,
  }) {
    final isSelected = _selectedChoice == index;
    final isOther = _selectedChoice != null && _selectedChoice != index;

    return AnimatedOpacity(
      opacity: isOther ? 0.4 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AnimatedScale(
          scale: isSelected ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          child: GestureDetector(
            onTap: () => _selectChoice(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              decoration: BoxDecoration(
                color: isSelected ? color.withAlpha(220) : color.withAlpha(140),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isSelected ? glowColor : Colors.white24,
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: glowColor.withAlpha(100),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ]
                    : [],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      color: glowColor,
                      size: 36,
                    ),
                  if (isSelected) const SizedBox(height: 10),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
