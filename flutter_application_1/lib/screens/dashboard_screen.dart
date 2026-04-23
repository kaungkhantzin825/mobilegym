import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../auth_provider.dart';
import '../api_service.dart';
import 'login_screen.dart';
import 'ai_workout_generator_screen.dart' as ai_workout;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _recentMeals = [];
  bool _isLoading = true;
  bool _isUploading = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _fetchData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final dashResp = await ApiService.get('/dashboard');
      final mealsResp = await ApiService.get('/meals');
      if (dashResp.statusCode == 200) _dashboardData = jsonDecode(dashResp.body);
      if (mealsResp.statusCode == 200) {
        final decoded = jsonDecode(mealsResp.body);
        // Handle both paginated and plain list responses
        if (decoded is List) {
          _recentMeals = decoded.take(5).toList();
        } else if (decoded is Map && decoded.containsKey('data')) {
          _recentMeals = (decoded['data'] as List).take(5).toList();
        }
      }
    } catch (e) {
      print('Error: $e');
    }
    setState(() => _isLoading = false);
    _animController.forward(from: 0);
  }

  Future<void> _uploadMeal(ImageSource source) async {
    final img = await _picker.pickImage(source: source, imageQuality: 85);
    if (img == null) return;
    setState(() => _isUploading = true);
    try {
      final stream = await ApiService.uploadMeal('/meals', 'My Meal', img.path);
      final responseBody = await stream.stream.bytesToString();

      if (stream.statusCode == 201) {
        final mealData = jsonDecode(responseBody);
        setState(() => _isUploading = false);
        // Show AI scan result sheet
        _showScanResultSheet(mealData);
        _fetchData(); // Refresh dashboard
      } else {
        _showSnack('Upload failed (${stream.statusCode})', Colors.red.shade600);
        setState(() => _isUploading = false);
      }
    } catch (e) {
      _showSnack('Connection error: $e', Colors.red.shade600);
      setState(() => _isUploading = false);
    }
  }

  void _showScanResultSheet(Map<String, dynamic> meal) {
    final foodLogs = (meal['food_logs'] as List?) ?? [];
    final aiDetection = meal['ai_detection'] as Map<String, dynamic>?;
    final isQuotaError = aiDetection?['error'] != null;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (ctx, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(4))),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Color(0xFF7C3AED), size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Meal Analyzed!', style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        if (isQuotaError)
                          Text('⚠️ AI quota exceeded — showing fallback data', style: GoogleFonts.inter(color: Colors.orange.shade400, fontSize: 12)),
                      ]),
                    ),
                    // Total calories badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${meal['total_calories']} kcal', style: GoogleFonts.inter(color: const Color(0xFF7C3AED), fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                  ],
                ),
              ),
              // Macro pills
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _resultMacroPill('P', '${meal['total_protein']}g', const Color(0xFFF59E0B)),
                    _resultMacroPill('C', '${meal['total_carbs']}g', const Color(0xFF3B82F6)),
                    _resultMacroPill('F', '${meal['total_fat']}g', const Color(0xFFEC4899)),
                  ],
                ),
              ),
              Divider(color: Colors.white.withOpacity(0.06)),
              // Food items list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                  itemCount: foodLogs.length,
                  itemBuilder: (_, i) {
                    final food = foodLogs[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F0F1A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(color: const Color(0xFF7C3AED).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.fastfood_rounded, color: Color(0xFF7C3AED), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(food['food_name'] ?? '', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                              Text('${food['serving_size']}${food['serving_unit']} • ${food['protein']}g P / ${food['carbs']}g C / ${food['fat']}g F',
                                  style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 11)),
                            ]),
                          ),
                          Text('${food['calories']}\nkcal', textAlign: TextAlign.right,
                              style: GoogleFonts.inter(color: const Color(0xFF7C3AED), fontWeight: FontWeight.w900, fontSize: 14)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultMacroPill(String symbol, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.inter(color: color, fontSize: 16, fontWeight: FontWeight.w900)),
          Text(symbol == 'P' ? 'Protein' : symbol == 'C' ? 'Carbs' : 'Fat',
              style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 11)),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showPickerSheet() {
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
              Text('Analyze Your Meal 🤖', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              Text('AI will detect food & calculate macros', style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 13)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _pickerOption(Icons.camera_alt_rounded, 'Camera', const Color(0xFFF59E0B), () { Navigator.pop(context); _uploadMeal(ImageSource.camera); }),
                  _pickerOption(Icons.photo_library_rounded, 'Gallery', const Color(0xFF7C3AED), () { Navigator.pop(context); _uploadMeal(ImageSource.gallery); }),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pickerOption(IconData icon, String label, Color color, VoidCallback onTap) {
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

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    // Backend may return numbers as strings — parse safely
    num _n(String key, num fallback) {
      final v = _dashboardData?[key];
      if (v == null) return fallback;
      if (v is num) return v;
      return num.tryParse(v.toString()) ?? fallback;
    }
    final calories     = _n('total_calories_consumed', 0);
    final calorieTarget = _n('calorie_target', 2000);
    final protein      = _n('total_protein', 0);
    final carbs        = _n('total_carbs', 0);
    final fat          = _n('total_fat', 0);
    final calPercent   = (calories / calorieTarget).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: const Color(0xFF7C3AED)))
          : FadeTransition(
              opacity: _fadeAnim,
              child: RefreshIndicator(
                onRefresh: _fetchData,
                color: const Color(0xFF7C3AED),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader(user, calories, calorieTarget, calPercent, protein, carbs, fat)),
                    SliverToBoxAdapter(child: _buildAiWorkoutGeneratorBanner()),
                    SliverToBoxAdapter(child: _buildMealsSection()),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
            ),
      floatingActionButton: _isUploading
          ? FloatingActionButton.extended(
              onPressed: null,
              backgroundColor: const Color(0xFF7C3AED),
              icon: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
              label: Text('Analyzing...', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
            )
          : FloatingActionButton.extended(
              onPressed: _showPickerSheet,
              backgroundColor: const Color(0xFF7C3AED),
              icon: const Icon(Icons.camera_alt_rounded),
              label: Text('Scan Meal', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
            ),
    );
  }

  Widget _buildHeader(user, num calories, num calorieTarget, double calPercent, num protein, num carbs, num fat) {
    final greeting = DateTime.now().hour < 12 ? 'Good Morning' : DateTime.now().hour < 17 ? 'Good Afternoon' : 'Good Evening';
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF0F0F1A)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$greeting 👋', style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(user?['name'] ?? 'Athlete', style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Provider.of<AuthProvider>(context, listen: false).logout();
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.logout_rounded, color: Colors.grey.shade400, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Calorie Ring Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.2)),
              boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.1), blurRadius: 24, offset: const Offset(0, 8))],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircularPercentIndicator(
                      radius: 62,
                      lineWidth: 11,
                      percent: calPercent,
                      animation: true,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${calories.toInt()}', style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                          Text('kcal', style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 11)),
                        ],
                      ),
                      progressColor: const Color(0xFF7C3AED),
                      backgroundColor: const Color(0xFF7C3AED).withOpacity(0.12),
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Today's Goal", style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text('${calorieTarget.toInt()} kcal', style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: (calorieTarget - calories) > 0 ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${(calorieTarget - calories).abs().toInt()} kcal ${(calorieTarget - calories) > 0 ? 'left' : 'over'}',
                              style: GoogleFonts.inter(
                                fontSize: 12, fontWeight: FontWeight.w700,
                                color: (calorieTarget - calories) > 0 ? Colors.greenAccent : Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Divider(color: Colors.white.withOpacity(0.06)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _macroCell('Protein', protein.toInt(), 150, const Color(0xFFF59E0B)),
                    _macroCell('Carbs', carbs.toInt(), 250, const Color(0xFF3B82F6)),
                    _macroCell('Fat', fat.toInt(), 65, const Color(0xFFEC4899)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroCell(String label, int value, int target, Color color) {
    final pct = (value / target).clamp(0.0, 1.0).toDouble();
    return Column(
      children: [
        LinearPercentIndicator(
          width: 72, lineHeight: 5, percent: pct,
          progressColor: color, backgroundColor: color.withOpacity(0.15),
          barRadius: const Radius.circular(4), padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        Text('${value}g', style: GoogleFonts.inter(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(label, style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 12)),
      ],
    );
  }

  Widget _buildAiWorkoutGeneratorBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ai_workout.AIWorkoutGeneratorScreen(),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF7C3AED).withOpacity(0.2),
                const Color(0xFF7C3AED).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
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
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: const Color(0xFF7C3AED),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Meals', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              Text('See All', style: GoogleFonts.inter(color: const Color(0xFF7C3AED), fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          if (_recentMeals.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.restaurant_menu_rounded, size: 48, color: Color(0xFF7C3AED)),
                  const SizedBox(height: 12),
                  Text('No meals today!', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Tap "Scan Meal" to analyze your food with AI', textAlign: TextAlign.center, style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 13)),
                ],
              ),
            )
          else
            ..._recentMeals.map((meal) => _buildMealCard(meal)),
        ],
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    // Use photo_url directly from API response and fix for Android emulator
    final photoUrl = ApiService.fixPhotoUrl(meal['photo_url'] as String?);
    final hasPhoto = photoUrl.isNotEmpty;
    
    return GestureDetector(
      onTap: () {
        // Mocking the 'ai_detection' structure expected by the sheet or passing empty 
        // if this was historically scanned and we just have the food logs attached.
        _showScanResultSheet(meal);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                gradient: !hasPhoto ? const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)]) : null,
                color: hasPhoto ? Colors.black : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: hasPhoto
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                            color: const Color(0xFF7C3AED),
                            strokeWidth: 2,
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey, size: 24),
                    ),
                  )
                : const Icon(Icons.restaurant_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(meal['name'] ?? 'Meal', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text('${meal['food_logs']?.length ?? 0} items • ${meal['total_protein'] ?? 0}g protein',
                    style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 12)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${meal['total_calories'] ?? 0}', style: GoogleFonts.inter(color: const Color(0xFF7C3AED), fontSize: 20, fontWeight: FontWeight.w900)),
              Text('kcal', style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 11)),
            ]),
          ],
        ),
      ),
    );
  }
}
