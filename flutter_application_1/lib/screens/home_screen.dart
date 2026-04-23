import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';

import '../api_service.dart';
import '../auth_provider.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'support_screen.dart';
import 'about_screen.dart';
import 'privacy_screen.dart';
import 'notification_settings_screen.dart';
import 'video_detail_screen.dart';
import 'ai_workout_generator_screen.dart';
import 'all_meals_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  Map<String, dynamic>? _dash;
  List<dynamic> _meals = [];
  bool _loading = true;
  bool _uploading = false;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final d = await ApiService.get('/dashboard');
      final m = await ApiService.get('/meals');
      if (d.statusCode == 200) _dash = jsonDecode(d.body);
      if (m.statusCode == 200) {
        final dec = jsonDecode(m.body);
        _meals = (dec is List ? dec : (dec['data'] ?? []));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _scanMeal(ImageSource src) async {
    final img = await _picker.pickImage(source: src, imageQuality: 85);
    if (img == null) return;
    setState(() => _uploading = true);
    try {
      final stream = await ApiService.uploadMeal('/meals', 'Scanned Meal', img.path);
      final body   = await stream.stream.bytesToString();
      if (stream.statusCode == 201) {
        // Pass the local file path so we show it instantly without waiting for a network URL
        _showResultSheet(jsonDecode(body), localImagePath: img.path);
        _fetchData();
      }
    } catch (_) {}
    if (mounted) setState(() => _uploading = false);
  }

  void _showScanPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScanPickerSheet(onCamera: () { Navigator.pop(context); _scanMeal(ImageSource.camera); },
                                        onGallery: () { Navigator.pop(context); _scanMeal(ImageSource.gallery); }),
    );
  }

  void _showResultSheet(Map<String, dynamic> meal, {String? localImagePath, String? networkImageUrl}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MealResultSheet(
        meal: meal,
        localImagePath: localImagePath,
        networkImageUrl: networkImageUrl,
      ),
    );
  }

  Future<void> _deleteMeal(int mealId) async {
    setState(() => _meals.removeWhere((m) => m['id'] == mealId));
    try {
      final r = await ApiService.delete('/meals/$mealId');
      if (r.statusCode != 200) {
        _fetchData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete meal'), backgroundColor: Colors.red),
        );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Meal deleted'),
          backgroundColor: const Color(0xFF1A1A1A),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppTheme.primary,
            onPressed: () async {
              await ApiService.post('/meals/$mealId/restore', {});
              _fetchData();
            },
          ),
        ));
      }
    } catch (_) { _fetchData(); }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _HomeTab(
            dash: _dash,
            meals: _meals,
            loading: _loading,
            uploading: _uploading,
            onRefresh: _fetchData,
            onScan: _showScanPicker,
            onMealTap: (meal, {networkImageUrl}) => _showResultSheet(meal, networkImageUrl: networkImageUrl),
            onMealDelete: _deleteMeal,
          ),
          const _WorkoutTab(),
          const _StatsTab(),
          const _SettingsTab(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        selected: _selectedTab,
        onSelect: (i) => setState(() => _selectedTab = i),
      ),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// HOME TAB
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _HomeTab extends StatelessWidget {
  final Map<String, dynamic>? dash;
  final List<dynamic> meals;
  final bool loading, uploading;
  final VoidCallback onRefresh, onScan;
  final Function(Map<String, dynamic>, {String? networkImageUrl}) onMealTap;
  final Function(int) onMealDelete;
  const _HomeTab({required this.dash,required this.meals,required this.loading,required this.uploading,required this.onRefresh,required this.onScan,required this.onMealTap,required this.onMealDelete});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    num _n(Map? m, String k, num fb) { final v = m?[k]; if (v == null) return fb; if (v is num) return v; return num.tryParse(v.toString()) ?? fb; }
    final calories = _n(dash, 'total_calories_consumed', 0);
    final target   = _n(dash, 'calorie_target', 2000);
    final pct = (calories / target).clamp(0.0, 1.0).toDouble();

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppTheme.primary,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(user: user)),
          SliverToBoxAdapter(child: _FeaturedWorkoutCard(calories: calories, uploading: uploading, onScan: onScan)),
          SliverToBoxAdapter(child: _HealthMetrics(dash: dash, calories: calories, target: target, pct: pct)),
          SliverToBoxAdapter(child: _MealsSection(meals: meals, loading: loading, onMealTap: onMealTap, onMealDelete: onMealDelete)),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// HEADER
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _Header extends StatelessWidget {
  final Map<String, dynamic>? user;
  const _Header({this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withOpacity(0.2),
              border: Border.all(color: AppTheme.primary, width: 2),
            ),
            child: const Icon(Icons.person_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Welcome Back', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.w500)),
            Text(user?['name'] ?? 'Athlete', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          ]),
          const Spacer(),
          _IconBtn(icon: Icons.search_rounded, onTap: () {}),
          const SizedBox(width: 10),
          _IconBtn(icon: Icons.notifications_outlined, onTap: () {}),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: AppTheme.cardDark2, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: Colors.white, size: 20),
    ),
  );
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// FEATURED WORKOUT CARD
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _FeaturedWorkoutCard extends StatelessWidget {
  final num calories; final bool uploading; final VoidCallback onScan;
  const _FeaturedWorkoutCard({required this.calories, required this.uploading, required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A0A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          // Green glow
          Positioned(
            right: -20, top: -20,
            child: Container(
              width: 160, height: 160,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.primary.withOpacity(0.06)),
            ),
          ),
          // Silhouette placeholder
          Positioned(
            right: 0, bottom: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(bottomRight: Radius.circular(24), topRight: Radius.circular(24)),
              child: Container(
                width: 150, height: 180,
                color: AppTheme.primary.withOpacity(0.07),
                child: Icon(Icons.directions_run_rounded, size: 90, color: AppTheme.primary.withOpacity(0.35)),
              ),
            ),
          ),
          // Text content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Full Body\nExercise X3', style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.local_fire_department_rounded, color: AppTheme.primary, size: 14),
                const SizedBox(width: 4),
                Text('${calories.toInt()} kCal', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                const Icon(Icons.timer_outlined, color: AppTheme.primary, size: 14),
                const SizedBox(width: 4),
                Text('50min', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onScan,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (uploading) 
                      const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    else 
                      const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.black),
                    const SizedBox(width: 8),
                    Text(uploading ? 'Scanning...' : 'Scan Meal', style: GoogleFonts.inter(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// HEALTH METRICS
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _HealthMetrics extends StatelessWidget {
  final Map<String, dynamic>? dash;
  final num calories, target; final double pct;
  const _HealthMetrics({this.dash, required this.calories, required this.target, required this.pct});

  @override
  Widget build(BuildContext context) {
    num _n(Map? m, String k, num fb) { final v = m?[k]; if (v == null) return fb; if (v is num) return v; return num.tryParse(v.toString()) ?? fb; }
    final protein = _n(dash, 'total_protein', 0);
    final carbs   = _n(dash, 'total_carbs', 0);
    final fat     = _n(dash, 'total_fat', 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Health Metrics', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            GestureDetector(
              onTap: () {
                // Navigate to Stats tab (index 2)
                // This will be handled by parent widget
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Switch to Stats tab to see all metrics', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    backgroundColor: AppTheme.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: Text('See All', style: GoogleFonts.inter(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _MetricCard(
            label: 'Calories',
            value: '${calories.toInt()}',
            unit: 'kcal',
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFF6B35),
            sub: '/ ${target.toInt()} target',
          )),
          const SizedBox(width: 14),
          Expanded(child: _MetricCard(
            label: 'Progress',
            value: '${(pct * 100).toInt()}%',
            unit: '',
            icon: Icons.show_chart_rounded,
            color: AppTheme.primary,
            sub: 'Daily goal',
            percent: pct,
          )),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _MetricCard(label: 'Protein', value: '${protein.toInt()}', unit: 'g', icon: Icons.egg_alt_rounded, color: const Color(0xFFF59E0B), sub: 'Today')),
          const SizedBox(width: 14),
          Expanded(child: _MetricCard(label: 'Carbs', value: '${carbs.toInt()}', unit: 'g', icon: Icons.grain_rounded, color: const Color(0xFF3B82F6), sub: 'Today')),
          const SizedBox(width: 14),
          Expanded(child: _MetricCard(label: 'Fat', value: '${fat.toInt()}', unit: 'g', icon: Icons.water_drop_rounded, color: const Color(0xFFEC4899), sub: 'Today')),
        ]),
      ]),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label, value, unit, sub;
  final IconData icon; final Color color;
  final double? percent;
  const _MetricCard({required this.label,required this.value,required this.unit,required this.icon,required this.color,required this.sub,this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 16),
          ),
          const Spacer(),
          if (percent != null)
            SizedBox(
              width: 28, height: 28,
              child: CircularPercentIndicator(
                radius: 14, lineWidth: 3,
                percent: percent!,
                progressColor: color,
                backgroundColor: color.withOpacity(0.15),
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ),
        ]),
        const SizedBox(height: 10),
        RichText(text: TextSpan(children: [
          TextSpan(text: value, style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          if (unit.isNotEmpty) TextSpan(text: ' $unit', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12)),
        ])),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// MEALS SECTION
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _MealsSection extends StatelessWidget {
  final List<dynamic> meals; final bool loading;
  final Function(Map<String, dynamic>, {String? networkImageUrl}) onMealTap;
  final Function(int) onMealDelete;
  const _MealsSection({required this.meals, required this.loading, required this.onMealTap, required this.onMealDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Featured Meals', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          GestureDetector(
            onTap: () {
              // Navigate to new All Meals screen with date filter
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AllMealsScreen(),
                ),
              );
            },
            child: Text('See All', style: GoogleFonts.inter(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 16),
        if (loading)
          const Center(child: CircularProgressIndicator(color: AppTheme.primary))
        else if (meals.isEmpty)
          _EmptyMeals()
        else
          ...meals.take(10).map((m) {
            final meal = m as Map<String, dynamic>;
            return _MealCard(
              meal: meal,
              onTap: (m2, {networkImageUrl}) => onMealTap(m2, networkImageUrl: networkImageUrl),
              onDelete: () => onMealDelete(meal['id'] as int),
            );
          }),
      ]),
    );
  }
}

class _EmptyMeals extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.12), shape: BoxShape.circle),
          child: const Icon(Icons.restaurant_menu_rounded, color: AppTheme.primary, size: 28),
        ),
        const SizedBox(height: 16),
        Text('No meals yet!', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Tap "Scan Meal" to analyze your food with AI', textAlign: TextAlign.center, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13, height: 1.4)),
      ]),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Map<String, dynamic> meal;
  final Function(Map<String, dynamic>, {String? networkImageUrl}) onTap;
  final VoidCallback onDelete;
  const _MealCard({required this.meal, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    // Use photo_url directly from API response and fix for Android emulator
    final photoUrl = ApiService.fixPhotoUrl(meal['photo_url'] as String?);
    final hasPhoto = photoUrl.isNotEmpty;
    final foods = (meal['food_logs'] as List?)?.map((f) => f['food_name'] as String).join(', ') ?? 'No items';
    final mealId = meal['id']?.toString() ?? UniqueKey().toString();

    return Dismissible(
      key: Key('meal_$mealId'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Delete Meal?', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w800)),
            content: Text('This meal will be deleted. You can undo this action.', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textGrey))),
              TextButton(onPressed: () => Navigator.pop(context, true),
                child: Text('Delete', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.w700))),
            ],
          ),
        ) ?? false;
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade800,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text('Delete', style: GoogleFonts.inter(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
      ),
      child: GestureDetector(
        onTap: () => onTap(meal, networkImageUrl: hasPhoto ? photoUrl : null),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(children: [
            // Photo thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
              child: Container(
                width: 90, height: 90,
                color: AppTheme.primary.withOpacity(0.1),
                child: hasPhoto
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                            color: AppTheme.primary,
                            strokeWidth: 2,
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: AppTheme.textGrey),
                    )
                  : const Icon(Icons.restaurant_rounded, color: AppTheme.primary, size: 32),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(meal['name'] ?? 'Meal', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(foods, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12)),
                const SizedBox(height: 8),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                    child: Text('${meal['total_calories'] ?? 0} kcal', style: GoogleFonts.inter(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Text('${meal['total_protein'] ?? 0}g P', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11)),
                ]),
              ]),
            )),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                GestureDetector(
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: const Color(0xFF1A1A1A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: Text('Delete Meal?', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w800)),
                        content: Text('This will be removed from your history.', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false),
                            child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textGrey))),
                          TextButton(onPressed: () => Navigator.pop(context, true),
                            child: Text('Delete', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.w700))),
                        ],
                      ),
                    );
                    if (confirm == true) onDelete();
                  },
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                  ),
                ),
                const SizedBox(height: 4),
                Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textGrey2, size: 12),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// MEAL RESULT BOTTOM SHEET
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _MealResultSheet extends StatelessWidget {
  final Map<String, dynamic> meal;
  final String? localImagePath;   // just taken from camera/gallery
  final String? networkImageUrl;  // from history (already on server)
  const _MealResultSheet({required this.meal, this.localImagePath, this.networkImageUrl});

  @override
  Widget build(BuildContext context) {
    final foodLogs = (meal['food_logs'] as List?) ?? [];
    final hasLocal   = localImagePath != null;
    // Fix network URL for Android emulator
    final fixedNetworkUrl = ApiService.fixPhotoUrl(networkImageUrl);
    final hasNetwork = fixedNetworkUrl.isNotEmpty;
    // Prefer local (just scanned), then fall back to network (from history)
    final showPhoto  = hasLocal || hasNetwork;

    return DraggableScrollableSheet(
      initialChildSize: showPhoto ? 0.80 : 0.65,
      maxChildSize: 0.95,
      minChildSize: 0.45,
      builder: (ctx, sc) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF141414),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          // โ”€โ”€ Drag handle โ”€โ”€
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textGrey2, borderRadius: BorderRadius.circular(4))),

          // โ”€โ”€ PHOTO HERO โ”€โ”€
          if (showPhoto)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Image (local file OR network)
                    SizedBox(
                      width: double.infinity,
                      height: 220,
                      child: hasLocal
                        ? Image.file(File(localImagePath!), fit: BoxFit.cover)
                        : Image.network(
                            fixedNetworkUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: AppTheme.primary,
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: AppTheme.cardDark,
                              child: const Icon(Icons.broken_image, color: AppTheme.textGrey, size: 48),
                            ),
                          ),
                    ),
                    // Dark gradient overlay at the bottom
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: Container(
                        height: 100,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Color(0xFF141414), Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    // Calorie badge on top-right
                    Positioned(
                      top: 12, right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${meal['total_calories'] ?? 0} kcal',
                          style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                      ),
                    ),
                    // AI label bottom-left
                    Positioned(
                      bottom: 14, left: 14,
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primary, size: 16),
                        ),
                        const SizedBox(width: 8),
                        Text('AI Analyzed', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                      ]),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // โ”€โ”€ If no photo, show header row โ”€โ”€
          if (!showPhoto)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Meal Analyzed!', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  Text(meal['name'] ?? '', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
                  child: Text('${meal['total_calories'] ?? 0} kcal',
                      style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ]),
            ),

          // โ”€โ”€ AI Error/Status message โ”€โ”€
          if (meal['error'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    meal['hint'] ?? meal['error'] ?? 'AI analysis incomplete',
                    style: GoogleFonts.inter(color: Colors.orange.shade300, fontSize: 11),
                  )),
                ]),
              ),
            ),

          // โ”€โ”€ Macro pills โ”€โ”€
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Row(children: [
              _MacroPill('Protein', '${meal['total_protein'] ?? 0}g', const Color(0xFFF59E0B)),
              const SizedBox(width: 8),
              _MacroPill('Carbs', '${meal['total_carbs'] ?? 0}g', const Color(0xFF3B82F6)),
              const SizedBox(width: 8),
              _MacroPill('Fat', '${meal['total_fat'] ?? 0}g', const Color(0xFFEC4899)),
            ]),
          ),

          Divider(color: Colors.white.withOpacity(0.06), height: 24),

          // โ”€โ”€ Food items list โ”€โ”€
          Expanded(child: foodLogs.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.no_food_rounded, color: AppTheme.textGrey2, size: 40),
                const SizedBox(height: 12),
                Text('No foods detected', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 14)),
              ]))
            : ListView.builder(
                controller: sc,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                itemCount: foodLogs.length,
                itemBuilder: (_, i) {
                  final food = foodLogs[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.fastfood_rounded, color: AppTheme.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(food['food_name'] ?? '', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          '${food['serving_size'] ?? 0}${food['serving_unit'] ?? 'g'} ยท ${food['protein'] ?? 0}g P  ${food['carbs'] ?? 0}g C  ${food['fat'] ?? 0}g F',
                          style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11),
                        ),
                      ])),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text('${food['calories'] ?? 0}', style: GoogleFonts.inter(color: AppTheme.primary, fontWeight: FontWeight.w900, fontSize: 16)),
                        Text('kcal', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 10)),
                      ]),
                    ]),
                  );
                },
              ),
          ),
        ]),
      ),
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label, value; final Color color;
  const _MacroPill(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
    child: Column(children: [
      Text(value, style: GoogleFonts.inter(color: color, fontSize: 16, fontWeight: FontWeight.w900)),
      const SizedBox(height: 2),
      Text(label, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11)),
    ]),
  ));
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// SCAN PICKER SHEET
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _ScanPickerSheet extends StatelessWidget {
  final VoidCallback onCamera, onGallery;
  const _ScanPickerSheet({required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF141414), borderRadius: BorderRadius.circular(24)),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textGrey2, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 24),
          Text('Analyze Your Meal ๐ค–', style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('AI will detect food & calculate macros', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
          const SizedBox(height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _PickerOption(Icons.camera_alt_rounded, 'Camera', AppTheme.primary, onCamera),
            _PickerOption(Icons.photo_library_rounded, 'Gallery', const Color(0xFF3B82F6), onGallery),
          ]),
          const SizedBox(height: 12),
        ]),
      )),
    );
  }
}

class _PickerOption extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _PickerOption(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(24)),
        child: Icon(icon, color: color, size: 36),
      ),
      const SizedBox(height: 12),
      Text(label, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
    ]),
  );
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// PLACEHOLDER TABS
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _WorkoutTab extends StatefulWidget {
  const _WorkoutTab();
  @override
  State<_WorkoutTab> createState() => _WorkoutTabState();
}

class _WorkoutTabState extends State<_WorkoutTab> {
  List<dynamic> _videos = [];
  bool _loading = true;
  String _filter = 'All';
  final List<String> _categories = ['All', 'Strength', 'Cardio', 'Flexibility', 'HIIT'];

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    try {
      final r = await ApiService.get('/videos');
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body);
        if (mounted) setState(() => _videos = (d is List ? d : (d['data'] ?? [])));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'All'
        ? _videos
        : _videos.where((v) => (v['category'] ?? '').toString().toLowerCase() == _filter.toLowerCase()).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // AI Workout Generator Feature Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AIWorkoutGeneratorScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primary.withOpacity(0.2),
                        AppTheme.primary.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: Colors.black,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Workout Generator',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Get personalized plan instantly',
                              style: GoogleFonts.inter(
                                color: AppTheme.textGrey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Workout Library', style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text('Gym training tutorials for all levels', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
                const SizedBox(height: 20),
                // Category filter chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _categories.map((cat) {
                      final isSelected = cat == _filter;
                      return GestureDetector(
                        onTap: () => setState(() => _filter = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primary : AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? AppTheme.primary : Colors.white.withOpacity(0.08)),
                          ),
                          child: Text(cat, style: GoogleFonts.inter(
                            color: isSelected ? Colors.black : AppTheme.textGrey,
                            fontWeight: FontWeight.w700, fontSize: 13,
                          )),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ]),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Videos grid
          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppTheme.primary)))
          else if (filtered.isEmpty)
            SliverFillRemaining(child: _EmptyVideos())
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _VideoCard(video: filtered[i]),
                  childCount: filtered.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _EmptyVideos extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(
      width: 80, height: 80,
      decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.10), shape: BoxShape.circle),
      child: const Icon(Icons.play_circle_outline_rounded, color: AppTheme.primary, size: 38),
    ),
    const SizedBox(height: 20),
    Text('No videos yet', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    Text('Add tutorial videos from the admin panel', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
  ]));
}

class _VideoCard extends StatelessWidget {
  final dynamic video;
  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    final thumbUrl = video['thumbnail_path'] != null
        ? '${ApiService.storageUrl}/${video['thumbnail_path']}'
        : null;
    final category     = video['category'] ?? 'Workout';
    final duration     = video['duration'] ?? '';
    final isFemale     = category.toString().toLowerCase().contains('yoga') ||
                         (video['gender'] ?? '').toString().toLowerCase() == 'female';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoDetailScreen(video: video),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
            child: Container(
              width: 100, height: 100,
              color: AppTheme.primary.withOpacity(0.08),
              child: thumbUrl != null
                ? Image.network(thumbUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _VideoPlaceholder(isFemale: isFemale))
                : _VideoPlaceholder(isFemale: isFemale),
            ),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Category + gender badge
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text(category, style: GoogleFonts.inter(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  Icon(isFemale ? Icons.female_rounded : Icons.male_rounded,
                    color: isFemale ? const Color(0xFFEC4899) : const Color(0xFF3B82F6), size: 16),
                ]),
                const SizedBox(height: 6),
                Text(video['title'] ?? 'Tutorial',
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.timer_outlined, color: AppTheme.textGrey, size: 13),
                  const SizedBox(width: 4),
                  Text(duration.isNotEmpty ? duration : 'N/A',
                    style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11)),
                  const Spacer(),
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 18),
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  final bool isFemale;
  const _VideoPlaceholder({this.isFemale = false});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(
        isFemale ? Icons.self_improvement_rounded : Icons.fitness_center_rounded,
        color: AppTheme.primary.withOpacity(0.5), size: 36,
      ),
      const SizedBox(height: 4),
      Icon(Icons.play_circle_rounded, color: AppTheme.primary.withOpacity(0.7), size: 20),
    ]),
  );
}

class _StatsTab extends StatefulWidget {
  const _StatsTab();
  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  Map<String, dynamic>? _analytics;
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final analyticsResp = await ApiService.get('/analytics/report');
      final profileResp = await ApiService.get('/profile');
      
      if (analyticsResp.statusCode == 200) {
        _analytics = jsonDecode(analyticsResp.body);
      }
      if (profileResp.statusCode == 200) {
        _profile = jsonDecode(profileResp.body);
      }
    } catch (e) {
      print('Error fetching analytics: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    num _n(Map? m, String k, num fb) { final v = m?[k]; if (v == null) return fb; if (v is num) return v; return num.tryParse(v.toString()) ?? fb; }
    final caloriesIn     = _n(_analytics, 'total_calories_consumed_30d', 0);
    final caloriesBurned = _n(_analytics, 'total_calories_burned_30d', 0);
    final netCalories    = _n(_analytics, 'net_calories', 0);
    final workoutsCount  = _n(_analytics, 'workouts_count_30d', 0);
    final mealsCount     = _n(_analytics, 'meals_logged_count_30d', 0);

    final currentWeight  = _n(_profile, 'current_weight', 0);
    final targetWeight   = _n(_profile, 'target_weight', 0);
    final height         = _n(_profile, 'height', 0);
    final age            = _n(_profile, 'age', 0);

    return RefreshIndicator(
      onRefresh: _fetchData,
      color: AppTheme.primary,
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.bar_chart_rounded, color: AppTheme.primary, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Analytics', style: GoogleFonts.inter(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                            Text('Last 30 days overview', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),

          // Stats Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.1,
              ),
              delegate: SliverChildListDelegate([
                _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Calories In',
                  value: caloriesIn.toInt().toString(),
                  unit: 'kcal',
                  color: const Color(0xFFFF6B35),
                  gradient: const [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                ),
                _StatCard(
                  icon: Icons.flash_on_rounded,
                  label: 'Burned',
                  value: caloriesBurned.toInt().toString(),
                  unit: 'kcal',
                  color: const Color(0xFF7C3AED),
                  gradient: const [Color(0xFF7C3AED), Color(0xFF9D5CFF)],
                ),
                _StatCard(
                  icon: Icons.trending_up_rounded,
                  label: 'Net Calories',
                  value: netCalories.toInt().toString(),
                  unit: 'kcal',
                  color: const Color(0xFF3B82F6),
                  gradient: const [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                ),
                _StatCard(
                  icon: Icons.fitness_center_rounded,
                  label: 'Workouts',
                  value: workoutsCount.toInt().toString(),
                  unit: 'sessions',
                  color: const Color(0xFF10B981),
                  gradient: const [Color(0xFF10B981), Color(0xFF34D399)],
                ),
                _StatCard(
                  icon: Icons.restaurant_rounded,
                  label: 'Meals Logged',
                  value: mealsCount.toInt().toString(),
                  unit: 'meals',
                  color: const Color(0xFFEC4899),
                  gradient: const [Color(0xFFEC4899), Color(0xFFF472B6)],
                ),
                _StatCard(
                  icon: Icons.monitor_weight_rounded,
                  label: 'Current Weight',
                  value: currentWeight > 0 ? currentWeight.toStringAsFixed(1) : '--',
                  unit: 'kg',
                  color: AppTheme.primary,
                  gradient: const [AppTheme.primary, Color(0xFFD4FF6B)],
                ),
              ]),
            ),
          ),

          // Profile Info Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile Info', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      children: [
                        _ProfileInfoRow(Icons.monitor_weight_rounded, 'Current Weight', currentWeight > 0 ? '${currentWeight.toStringAsFixed(1)} kg' : 'Not set'),
                        const Divider(color: Colors.white10, height: 24),
                        _ProfileInfoRow(Icons.flag_rounded, 'Target Weight', targetWeight > 0 ? '${targetWeight.toStringAsFixed(1)} kg' : 'Not set'),
                        const Divider(color: Colors.white10, height: 24),
                        _ProfileInfoRow(Icons.height_rounded, 'Height', height > 0 ? '${height.toInt()} cm' : 'Not set'),
                        const Divider(color: Colors.white10, height: 24),
                        _ProfileInfoRow(Icons.cake_rounded, 'Age', age > 0 ? '${age.toInt()} years' : 'Not set'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value, unit;
  final Color color;
  final List<Color> gradient;
  const _StatCard({required this.icon, required this.label, required this.value, required this.unit, required this.color, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: value, style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    TextSpan(text: ' $unit', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(label, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _ProfileInfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12)),
              const SizedBox(height: 2),
              Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();
  
  @override
  Widget build(BuildContext context) {
    // Changed listen: false to listen: true so it rebuilds when user data changes
    final auth = Provider.of<AuthProvider>(context, listen: true);
    final user = auth.user;
    
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header with Profile
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                children: [
                  // Profile Avatar
                  Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, Color(0xFFD4FF6B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: ClipOval(
                      child: (user?['profile_photo'] != null && (user!['profile_photo'] as String).isNotEmpty)
                          ? Image.network(
                              ApiService.fixPhotoUrl(user['profile_photo'] as String),
                              fit: BoxFit.cover,
                              width: 100,
                              height: 100,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                        : null,
                                    color: Colors.black,
                                    strokeWidth: 2,
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  ((user['name'] ?? 'A') as String).substring(0, 1).toUpperCase(),
                                  style: GoogleFonts.inter(color: Colors.black, fontSize: 40, fontWeight: FontWeight.w900),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                ((user?['name'] ?? 'A') as String).substring(0, 1).toUpperCase(),
                                style: GoogleFonts.inter(color: Colors.black, fontSize: 40, fontWeight: FontWeight.w900),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(user?['name'] ?? 'Athlete', style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(user?['email'] ?? '', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 14)),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Settings Options
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  
                  // Settings Cards
                  _SettingsCard(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profile',
                    subtitle: 'Update your personal information',
                    color: const Color(0xFF3B82F6),
                    onTap: () => _showEditProfileSheet(context),
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    subtitle: 'Manage notification preferences',
                    color: const Color(0xFFF59E0B),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    icon: Icons.lock_outline_rounded,
                    title: 'Privacy & Security',
                    subtitle: 'Manage your privacy settings',
                    color: const Color(0xFF10B981),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'Get help and contact support',
                    color: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SupportScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    icon: Icons.info_outline_rounded,
                    title: 'About',
                    subtitle: 'App version and information',
                    color: AppTheme.textGrey,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Logout Button
                  GestureDetector(
                    onTap: () => _showLogoutDialog(context, auth),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.red.shade900.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.shade800.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 20),
                          const SizedBox(width: 10),
                          Text('Log Out', style: GoogleFonts.inter(color: Colors.red.shade400, fontSize: 16, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _EditProfileSheet(),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Coming Soon!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.cardDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.fitness_center_rounded, color: AppTheme.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Text('GymApp', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w900)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 14)),
            const SizedBox(height: 12),
            Text('Your personal fitness & nutrition tracking companion powered by AI.',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 13, height: 1.5)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter(color: AppTheme.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log Out?', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () {
              auth.logout();
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            child: Text('Log Out', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _SettingsCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.inter(color: AppTheme.textGrey, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textGrey2, size: 16),
          ],
        ),
      ),
    );
  }
}

// โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€
// ALL MEALS SCREEN
// โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€โ"€
class _AllMealsScreen extends StatelessWidget {
  final List<dynamic> meals;
  final Function(Map<String, dynamic>, {String? networkImageUrl}) onMealTap;
  final Function(int) onMealDelete;
  
  const _AllMealsScreen({
    required this.meals,
    required this.onMealTap,
    required this.onMealDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'All Meals',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${meals.length} meals',
                style: GoogleFonts.inter(
                  color: AppTheme.textGrey,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: meals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.restaurant_menu_rounded,
                      color: AppTheme.primary,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No meals yet!',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start scanning your meals to see them here',
                    style: GoogleFonts.inter(
                      color: AppTheme.textGrey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index] as Map<String, dynamic>;
                return _MealCard(
                  meal: meal,
                  onTap: (m, {networkImageUrl}) => onMealTap(m, networkImageUrl: networkImageUrl),
                  onDelete: () {
                    onMealDelete(meal['id'] as int);
                    // If this was the last meal, pop back
                    if (meals.length == 1) {
                      Navigator.pop(context);
                    }
                  },
                );
              },
            ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();
  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  bool _loading = false;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      _nameController.text = user?['name'] ?? '';
      _emailController.text = user?['email'] ?? '';
      
      final resp = await ApiService.get('/profile');
      if (resp.statusCode == 200) {
        final profile = jsonDecode(resp.body);
        _weightController.text = (profile['current_weight'] ?? '').toString();
        _targetWeightController.text = (profile['target_weight'] ?? '').toString();
        _heightController.text = (profile['height'] ?? '').toString();
        _ageController.text = (profile['age'] ?? '').toString();
      }
    } catch (_) {}
  }

  Future<void> _pickImage(ImageSource source) async {
    final img = await _picker.pickImage(source: source, imageQuality: 85);
    if (img != null) {
      setState(() => _selectedImage = File(img.path));
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(24)),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 16),
              Text('Choose Profile Photo', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _imagePickerOption(Icons.camera_alt_rounded, 'Camera', const Color(0xFFF59E0B), () { Navigator.pop(context); _pickImage(ImageSource.camera); }),
                  _imagePickerOption(Icons.photo_library_rounded, 'Gallery', const Color(0xFF7C3AED), () { Navigator.pop(context); _pickImage(ImageSource.gallery); }),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePickerOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 76, height: 76,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Icon(icon, color: color, size: 34),
          ),
          const SizedBox(height: 10),
          Text(label, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    setState(() => _loading = true);
    try {
      // Only pass image path if an image was actually selected
      final imagePath = _selectedImage?.path;
      
      // Build data map with only non-empty values
      final Map<String, dynamic> data = {};
      
      // Always include name and email
      if (_nameController.text.isNotEmpty) {
        data['name'] = _nameController.text;
      }
      if (_emailController.text.isNotEmpty) {
        data['email'] = _emailController.text;
      }
      
      // Only include numeric fields if they have valid values
      final currentWeight = double.tryParse(_weightController.text);
      if (currentWeight != null && currentWeight > 0) {
        data['current_weight'] = currentWeight;
      }
      
      final targetWeight = double.tryParse(_targetWeightController.text);
      if (targetWeight != null && targetWeight > 0) {
        data['target_weight'] = targetWeight;
      }
      
      final height = double.tryParse(_heightController.text);
      if (height != null && height > 0) {
        data['height'] = height;
      }
      
      final age = int.tryParse(_ageController.text);
      if (age != null && age > 0) {
        data['age'] = age;
      }
      
      final resp = await ApiService.uploadProfileWithPhoto(
        '/profile',
        data,
        imagePath,
      );
      
      final responseBody = await resp.stream.bytesToString();
      
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final data = jsonDecode(responseBody);
        // Update auth provider with new user data
        if (mounted) {
          Provider.of<AuthProvider>(context, listen: false).updateUser(data['user']);
          
          // Also fetch fresh user data from API to ensure everything is in sync
          await Provider.of<AuthProvider>(context, listen: false).fetchUser();
          
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profile updated successfully!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              backgroundColor: Colors.green.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        // Show error message
        if (mounted) {
          final errorData = jsonDecode(responseBody);
          final errorMessage = errorData['message'] ?? 'Failed to update profile';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final profilePhoto = user?['profile_photo'] as String?;
    
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textGrey2, borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 24),
              Text('Edit Profile', style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 24),
              
              // Profile Photo Picker
              Center(
                child: GestureDetector(
                  onTap: _showImagePicker,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primary.withOpacity(0.2),
                          border: Border.all(color: AppTheme.primary, width: 3),
                        ),
                        child: ClipOval(
                          child: _selectedImage != null
                              ? Image.file(_selectedImage!, fit: BoxFit.cover)
                              : (profilePhoto != null && profilePhoto.isNotEmpty)
                                  ? Image.network(
                                      ApiService.fixPhotoUrl(profilePhoto),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: AppTheme.primary, size: 50),
                                    )
                                  : const Icon(Icons.person_rounded, color: AppTheme.primary, size: 50),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF141414), width: 3),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.black, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              _buildTextField('Name', _nameController, Icons.person_outline_rounded, TextInputType.text),
              const SizedBox(height: 16),
              _buildTextField('Email', _emailController, Icons.email_outlined, TextInputType.emailAddress),
              const SizedBox(height: 16),
              _buildField('Current Weight (kg)', _weightController, Icons.monitor_weight_rounded),
              const SizedBox(height: 16),
              _buildField('Target Weight (kg)', _targetWeightController, Icons.flag_rounded),
              const SizedBox(height: 16),
              _buildField('Height (cm)', _heightController, Icons.height_rounded),
              const SizedBox(height: 16),
              _buildField('Age', _ageController, Icons.cake_rounded),
              const SizedBox(height: 28),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                      : Text('Save Changes', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, TextInputType keyboardType) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: AppTheme.textGrey),
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        filled: true,
        fillColor: AppTheme.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: AppTheme.textGrey),
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        filled: true,
        fillColor: AppTheme.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }
}

// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
// BOTTOM NAVIGATION BAR
// โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€
class _BottomNav extends StatelessWidget {
  final int selected; final Function(int) onSelect;
  const _BottomNav({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.home_rounded, label: 'Home', index: 0, selected: selected, onTap: onSelect),
            _NavItem(icon: Icons.fitness_center_rounded, label: 'Workout', index: 1, selected: selected, onTap: onSelect),
            _NavItem(icon: Icons.bar_chart_rounded, label: 'Stats', index: 2, selected: selected, onTap: onSelect),
            _NavItem(icon: Icons.settings_rounded, label: 'Settings', index: 3, selected: selected, onTap: onSelect),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon; final String label; final int index, selected;
  final Function(int) onTap;
  const _NavItem({required this.icon,required this.label,required this.index,required this.selected,required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selected;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 20 : 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: isSelected ? Colors.black : AppTheme.textGrey, size: 20),
          if (isSelected) ...[
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 13)),
          ],
        ]),
      ),
    );
  }
}
