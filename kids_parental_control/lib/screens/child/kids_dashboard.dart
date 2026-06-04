import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/screen_time_service.dart';

class KidsDashboard extends StatefulWidget {
  final ChildModel child;
  const KidsDashboard({super.key, required this.child});
  @override
  State<KidsDashboard> createState() => _KidsDashboardState();
}

class _KidsDashboardState extends State<KidsDashboard> {
  final ScreenTimeService _timer = ScreenTimeService();

  // Content categories per level
  List<_Category> get _categories {
    switch (widget.child.level) {
      case 1: return _level1Categories;
      case 2: return _level2Categories;
      default: return _level3Categories;
    }
  }

  LinearGradient get _bgGradient {
    switch (widget.child.level) {
      case 1: return AppTheme.level1Gradient;
      case 2: return AppTheme.level2Gradient;
      default: return AppTheme.level3Gradient;
    }
  }

  // ── Level 1 Categories (Toddlers 2-5) ──────────────────────────────
  static const _level1Categories = [
    _Category('🎵', 'Songs',    Color(0xFFFF6584), 'Rhymes & Music'),
    _Category('🎨', 'Colors',   Color(0xFFFFD93D), 'Draw & Paint'),
    _Category('🔤', 'ABC',      Color(0xFF6C63FF), 'Letters & Words'),
    _Category('🔢', '123',      Color(0xFF43E97B), 'Count & Learn'),
    _Category('📚', 'Stories',  Color(0xFFFF9A9E), 'Bedtime Tales'),
    _Category('🧩', 'Puzzles',  Color(0xFF4FC3F7), 'Fun Puzzles'),
  ];

  // ── Level 2 Categories (Kids 6-9) ──────────────────────────────────
  static const _level2Categories = [
    _Category('📺', 'Videos',   Color(0xFF6C63FF), 'Educational Shows'),
    _Category('🎮', 'Games',    Color(0xFFFF6584), 'Learning Games'),
    _Category('📖', 'Read',     Color(0xFFFFD93D), 'Books & Stories'),
    _Category('🔬', 'Science',  Color(0xFF43E97B), 'Explore & Discover'),
    _Category('🌍', 'Geography',Color(0xFF4FC3F7), 'World & Maps'),
    _Category('🧮', 'Math',     Color(0xFFFF9A9E), 'Numbers & Logic'),
  ];

  // ── Level 3 Categories (Pre-teens 10-13) ───────────────────────────
  static const _level3Categories = [
    _Category('💻', 'Coding',   Color(0xFF6C63FF), 'Learn to Code'),
    _Category('🔭', 'Science',  Color(0xFF43E97B), 'Advanced Science'),
    _Category('📰', 'News',     Color(0xFF4FC3F7), 'Safe Kids News'),
    _Category('🎨', 'Arts',     Color(0xFFFF6584), 'Creative Arts'),
    _Category('📚', 'Library',  Color(0xFFFFD93D), 'Books & Essays'),
    _Category('🏆', 'Quizzes',  Color(0xFFFF9A9E), 'Challenge Yourself'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: _bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ───────────────────────────────────────────────
              _buildTopBar(),
              const SizedBox(height: 16),

              // ── Timer Bar ─────────────────────────────────────────────
              _buildTimerBar(),
              const SizedBox(height: 20),

              // ── Welcome message ───────────────────────────────────────
              _buildWelcome(),
              const SizedBox(height: 20),

              // ── Content Grid ──────────────────────────────────────────
              Expanded(child: _buildContentGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Text(widget.child.name[0],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                  color: AppTheme.primary)),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hi, ${widget.child.name}! 👋',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                    color: Colors.white)),
              Text('Level ${widget.child.level} Explorer',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8))),
            ],
          ),
          const Spacer(),
          // Stars
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              const Text('⭐', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text('${widget.child.totalStars}',
                style: const TextStyle(fontWeight: FontWeight.w800,
                    color: Colors.white, fontSize: 16)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerBar() {
    return StreamBuilder<int>(
      stream: _timer.timerStream,
      builder: (context, snap) {
        final remaining = snap.data ?? (widget.child.dailyLimitMinutes * 60);
        final total     = widget.child.dailyLimitMinutes * 60;
        final fraction  = remaining / total;
        final isLow     = fraction < 0.2;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.5)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Icon(Icons.timer_rounded, color: isLow ? Colors.red : Colors.white, size: 20),
                    const SizedBox(width: 6),
                    Text('Screen Time', style: TextStyle(
                      color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w600)),
                  ]),
                  Text(_timer.formattedRemaining,
                    style: TextStyle(
                      color: isLow ? Colors.red[200] : Colors.white,
                      fontWeight: FontWeight.w800, fontSize: 16,
                    )),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0.0, 1.0),
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation(
                    isLow ? Colors.red[300]! : Colors.white,
                  ),
                  minHeight: 10,
                ),
              ),
            ],
          ),
        ).animate(target: isLow ? 1 : 0)
         .shake(duration: 500.ms);
      },
    );
  }

  Widget _buildWelcome() {
    final messages = {
      1: 'What do you want to learn today? 🌈',
      2: 'Ready for an adventure? 🚀',
      3: 'Keep exploring and growing! 💡',
    };
    return Text(
      messages[widget.child.level] ?? 'Let\'s learn!',
      style: const TextStyle(
        fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white,
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3);
  }

  Widget _buildContentGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.1,
      ),
      itemCount: _categories.length,
      itemBuilder: (ctx, i) {
        final cat = _categories[i];
        return _CategoryCard(category: cat, index: i);
      },
    );
  }
}

// ── Category Card ─────────────────────────────────────────────────────────
class _CategoryCard extends StatelessWidget {
  final _Category category;
  final int index;
  const _CategoryCard({required this.category, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to content list for this category
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening ${category.label}...')),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: category.color.withOpacity(0.3),
              blurRadius: 15, spreadRadius: 2, offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background decoration circle
            Positioned(
              right: -20, bottom: -20,
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: category.color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(category.emoji,
                    style: const TextStyle(fontSize: 40)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.label,
                        style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800,
                          color: category.color,
                        )),
                      Text(category.subtitle,
                        style: TextStyle(
                          fontSize: 11, color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: index * 80))
       .fadeIn(duration: 400.ms)
       .slideY(begin: 0.3, duration: 400.ms, curve: Curves.easeOut),
    );
  }
}

class _Category {
  final String emoji;
  final String label;
  final Color color;
  final String subtitle;
  const _Category(this.emoji, this.label, this.color, this.subtitle);
}
