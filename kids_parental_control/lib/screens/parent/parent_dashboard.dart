import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});
  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _selectedTab = 0;

  // Demo children data
  final List<ChildModel> _children = [
    ChildModel(id: '1', name: 'Sara',  age: 4,  avatarUrl: '', level: 1,
        dailyLimitMinutes: 60,  totalStars: 45,  streakDays: 3),
    ChildModel(id: '2', name: 'Ahmed', age: 8,  avatarUrl: '', level: 2,
        dailyLimitMinutes: 90,  totalStars: 120, streakDays: 7),
    ChildModel(id: '3', name: 'Zara',  age: 12, avatarUrl: '', level: 3,
        dailyLimitMinutes: 120, totalStars: 230, streakDays: 14),
  ];

  ChildModel? _selectedChild;

  @override
  void initState() {
    super.initState();
    _selectedChild = _children.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.parentGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildChildSelector(),
              const SizedBox(height: 16),
              _buildTabBar(),
              const SizedBox(height: 12),
              Expanded(child: _buildTabContent()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Parent Dashboard', style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            Text('Monitor & Control', style: TextStyle(
              fontSize: 13, color: Colors.white70)),
          ]),
          const Spacer(),
          // Alert bell
          Stack(children: [
            IconButton(
              icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 28),
              onPressed: () {},
            ),
            Positioned(
              right: 8, top: 8,
              child: Container(
                width: 10, height: 10,
                decoration: const BoxDecoration(
                  color: Colors.red, shape: BoxShape.circle),
              ),
            ),
          ]),
          // Settings
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 28),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildChildSelector() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _children.length + 1,
        itemBuilder: (ctx, i) {
          if (i == _children.length) {
            return GestureDetector(
              onTap: () {/* Add child */},
              child: Container(
                width: 70, margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 28),
                    Text('Add', style: TextStyle(color: Colors.white, fontSize: 11)),
                  ],
                ),
              ),
            );
          }
          final child = _children[i];
          final isSelected = _selectedChild?.id == child.id;
          final levelColors = [AppTheme.level1Color, AppTheme.level2Color, AppTheme.level3Color];
          final color = levelColors[(child.level - 1).clamp(0, 2)];
          return GestureDetector(
            onTap: () => setState(() => _selectedChild = child),
            child: AnimatedContainer(
              duration: 300.ms,
              width: isSelected ? 100 : 75,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? color : Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18, backgroundColor: color.withOpacity(0.2),
                    child: Text(child.name[0],
                      style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
                  ),
                  const SizedBox(height: 4),
                  Text(child.name, style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.black87 : Colors.white,
                  )),
                  if (isSelected) Text('Lv.${child.level}', style: TextStyle(
                    fontSize: 10, color: color, fontWeight: FontWeight.w600,
                  )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabBar() {
    final tabs = ['Overview', 'Screen Time', 'GPS', 'Reports', 'Controls'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final isSelected = e.key == _selectedTab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = e.key),
            child: AnimatedContainer(
              duration: 300.ms,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(e.value, style: TextStyle(
                color: isSelected ? AppTheme.primary : Colors.white,
                fontWeight: FontWeight.w700, fontSize: 13,
              )),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContent() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32), topRight: Radius.circular(32),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32), topRight: Radius.circular(32),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: [
            _buildOverviewTab(),
            _buildScreenTimeTab(),
            _buildGpsTab(),
            _buildReportsTab(),
            _buildControlsTab(),
          ][_selectedTab],
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    final child = _selectedChild!;
    return Column(children: [
      // Stats Row
      Row(children: [
        _StatCard('⏱️', 'Used Today', '45 min', AppTheme.primary),
        const SizedBox(width: 12),
        _StatCard('⭐', 'Total Stars', '${child.totalStars}', AppTheme.warning),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        _StatCard('🔥', 'Streak', '${child.streakDays} days', AppTheme.secondary),
        const SizedBox(width: 12),
        _StatCard('🚫', 'Blocked', '3 searches', AppTheme.danger),
      ]),
      const SizedBox(height: 20),
      // Recent activity
      _SectionTitle('Recent Activity'),
      const SizedBox(height: 8),
      ...[
        ('📺', 'Watched "ABC Song"',       '5 min ago',  Colors.blue),
        ('🎮', 'Played Number Puzzle',      '12 min ago', Colors.green),
        ('🚫', 'Search blocked: "violence"','20 min ago', Colors.red),
        ('📖', 'Read "The Lion Story"',     '35 min ago', Colors.orange),
      ].map((a) => _ActivityTile(a.$1, a.$2, a.$3, a.$4)),
    ].animate(interval: 80.ms).fadeIn().slideX(begin: -0.1));
  }

  Widget _buildScreenTimeTab() {
    return Column(children: [
      _SectionTitle('Weekly Screen Time (minutes)'),
      const SizedBox(height: 16),
      SizedBox(
        height: 200,
        child: BarChart(BarChartData(
          barGroups: [
            _bar(0, 45), _bar(1, 60), _bar(2, 30), _bar(3, 75),
            _bar(4, 50), _bar(5, 90), _bar(6, 40),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, _) => Text(
                ['M','T','W','T','F','S','S'][val.toInt()],
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            )),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
        )),
      ),
      const SizedBox(height: 20),
      _SectionTitle('Today\'s Limit Settings'),
      const SizedBox(height: 8),
      _LimitSlider('Weekday Limit', 60, 180, _selectedChild!.dailyLimitMinutes.toDouble()),
      _LimitSlider('Weekend Limit', 60, 240, _selectedChild!.weekendLimitMinutes.toDouble()),
    ]);
  }

  Widget _buildGpsTab() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle('📍 Live Location'),
      const SizedBox(height: 12),
      // Map placeholder
      Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.grey[200],
          image: const DecorationImage(
            image: NetworkImage(
              'https://maps.googleapis.com/maps/api/staticmap?center=24.8607,67.0011&zoom=14&size=400x220&key=YOUR_API_KEY'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(children: [
          Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.map_rounded, size: 60, color: Colors.grey),
            const SizedBox(height: 8),
            Text('Google Maps will show here', style: TextStyle(color: Colors.grey[600])),
            const Text('(Add Google Maps API key)', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ])),
          Positioned(
            bottom: 12, right: 12,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.my_location, size: 16),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      // Last seen info
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(children: [
          _InfoRow(Icons.location_on, 'Last Location', 'Gulshan-e-Iqbal, Karachi', Colors.green),
          const Divider(),
          _InfoRow(Icons.access_time, 'Last Updated', '2 minutes ago', Colors.blue),
          const Divider(),
          _InfoRow(Icons.gps_fixed, 'Accuracy', '15 meters', Colors.orange),
        ]),
      ),
      const SizedBox(height: 16),
      _SectionTitle('🏠 Safe Zones (Geofencing)'),
      const SizedBox(height: 8),
      _GeofenceCard('Home', 'Gulshan-e-Iqbal', '500m radius', true),
      _GeofenceCard('School', 'DHA School', '200m radius', true),
    ]);
  }

  Widget _buildReportsTab() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionTitle('📊 Content Watched Today'),
      const SizedBox(height: 12),
      SizedBox(
        height: 180,
        child: PieChart(PieChartData(
          sections: [
            PieChartSectionData(value: 40, color: AppTheme.primary,    title: 'Videos\n40%',  radius: 60),
            PieChartSectionData(value: 30, color: AppTheme.accent,     title: 'Learn\n30%',   radius: 60),
            PieChartSectionData(value: 20, color: AppTheme.warning,    title: 'Games\n20%',   radius: 60),
            PieChartSectionData(value: 10, color: AppTheme.secondary,  title: 'Stories\n10%', radius: 60),
          ],
          sectionsSpace: 3,
          centerSpaceRadius: 30,
        )),
      ),
      const SizedBox(height: 20),
      _SectionTitle('🚫 Blocked Content Attempts'),
      const SizedBox(height: 8),
      ...[
        ('violence', 'Search', '10:23 AM'),
        ('scary movie', 'Search', '11:45 AM'),
        ('adult.com', 'URL', '2:15 PM'),
      ].map((b) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red[50], borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.2)),
        ),
        child: Row(children: [
          const Icon(Icons.block_rounded, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('"${b.$1}"', style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.red)),
            Text('${b.$2} blocked at ${b.$3}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ])),
        ]),
      )),
    ]);
  }

  Widget _buildControlsTab() {
    return Column(children: [
      _ControlSwitch('🔒 Content Filter',        'Block inappropriate content', true,  Colors.purple),
      _ControlSwitch('📶 WiFi on Timeout',       'Disable WiFi when time is up', true, Colors.blue),
      _ControlSwitch('🌙 Bedtime Lock',          'Lock app at 9:00 PM',         true,  Colors.indigo),
      _ControlSwitch('📍 GPS Tracking',          'Track device location',        true,  Colors.green),
      _ControlSwitch('🔔 Parent Notifications',  'Get alerts for blocked content', true, Colors.orange),
      _ControlSwitch('🎮 Weekend Mode',          'Allow more time on weekends',   false, Colors.teal),
      const SizedBox(height: 16),
      // Emergency lock button
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showEmergencyLockDialog(),
          icon: const Icon(Icons.lock_rounded),
          label: const Text('🔴 Emergency Lock Now'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.star_rounded, color: Colors.amber),
          label: const Text('⭐ Award Bonus Time'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.all(14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    ].animate(interval: 60.ms).fadeIn().slideX(begin: 0.1));
  }

  void _showEmergencyLockDialog() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('🔴 Emergency Lock'),
      content: const Text("This will immediately lock the child's app and disable WiFi. Confirm?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () { Navigator.pop(context); /* trigger lock */ },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          child: const Text('Lock Now'),
        ),
      ],
    ));
  }

  BarChartGroupData _bar(int x, double y) => BarChartGroupData(x: x, barRods: [
    BarChartRodData(toY: y, color: AppTheme.primary, width: 20, borderRadius: BorderRadius.circular(6)),
  ]);

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 0, type: BottomNavigationBarType.fixed,
      selectedItemColor: AppTheme.primary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded),    label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.people_rounded),       label: 'Children'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded),    label: 'Reports'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_rounded),     label: 'Settings'),
      ],
    );
  }
}

// ── Reusable widgets ───────────────────────────────────────────────────────
Widget _StatCard(String emoji, String label, String value, Color color) =>
  Expanded(child: Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 24)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]),
  ));

Widget _SectionTitle(String title) => Text(title,
  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87));

Widget _ActivityTile(String emoji, String title, String time, Color color) =>
  Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
    ),
    child: Row(children: [
      Container(width: 40, height: 40,
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20)))),
      const SizedBox(width: 12),
      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
      Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]),
  );

Widget _LimitSlider(String label, double min, double max, double value) =>
  StatefulBuilder(builder: (ctx, setState) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        Text('${value.toInt()} min', style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700)),
      ]),
      Slider(value: value, min: min, max: max, divisions: ((max - min) ~/ 15),
        activeColor: AppTheme.primary,
        onChanged: (v) => setState(() => value = v)),
      const SizedBox(height: 8),
    ],
  ));

Widget _ControlSwitch(String title, String subtitle, bool val, Color color) =>
  StatefulBuilder(builder: (ctx, setState) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ])),
      Switch(value: val, activeColor: color,
        onChanged: (v) => setState(() => val = v)),
    ]),
  ));

Widget _InfoRow(IconData icon, String label, String value, Color color) =>
  Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
    Icon(icon, color: color, size: 20),
    const SizedBox(width: 10),
    Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
    const Spacer(),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
  ]));

Widget _GeofenceCard(String name, String location, String radius, bool active) =>
  Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
    ),
    child: Row(children: [
      Container(width: 44, height: 44,
        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.location_on, color: Colors.green)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text('$location • $radius', style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10)),
        child: Text(active ? 'Active' : 'Off',
          style: TextStyle(color: active ? Colors.green : Colors.grey,
            fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    ]),
  );
