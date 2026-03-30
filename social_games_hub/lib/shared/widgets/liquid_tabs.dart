import 'package:flutter/material.dart';

class LiquidTabs extends StatefulWidget {
  final List<String> tabs;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  final double width;
  final double height;

  const LiquidTabs({
    super.key,
    required this.tabs,
    required this.onChanged,
    this.initialIndex = 0,
    this.width = 300,
    this.height = 56,
  });

  @override
  State<LiquidTabs> createState() => _LiquidTabsState();
}

class _LiquidTabsState extends State<LiquidTabs> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFF4), // Very soft grey inner backing
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 4),
            blurStyle: BlurStyle.inner, // Inner shadow effect
          ),
          BoxShadow(
            color: Colors.white.withAlpha(240),
            blurRadius: 10,
            offset: const Offset(-4, -4),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Moving Tab Indicator
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.fastOutSlowIn,
            alignment: _currentIndex == 0 ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: (widget.width - 12) / 2, // 12 padding
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          // Tab Texts
          Row(
            children: widget.tabs.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              final isSelected = _currentIndex == index;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _currentIndex = index;
                    });
                    widget.onChanged(index);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        color: isSelected ? Colors.black87 : Colors.black45,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 16,
                      ),
                      child: Text(text),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
