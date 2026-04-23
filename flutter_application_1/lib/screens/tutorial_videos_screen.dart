import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import 'video_detail_screen.dart';

class TutorialVideosScreen extends StatefulWidget {
  const TutorialVideosScreen({super.key});

  @override
  _TutorialVideosScreenState createState() => _TutorialVideosScreenState();
}

class _TutorialVideosScreenState extends State<TutorialVideosScreen>
    with SingleTickerProviderStateMixin {
  List<dynamic> _allVideos = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchVideos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchVideos() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/videos');
      if (response.statusCode == 200) {
        setState(() => _allVideos = jsonDecode(response.body));
      }
    } catch (e) {
      // Show demo data on network error
      setState(() => _allVideos = _demoVideos);
    }
    setState(() => _isLoading = false);
  }

  List<dynamic> get _demoVideos => [
    {'title': 'Beginner Full Body Blast', 'description': 'Perfect 20-min full body workout for all levels.', 'video_url': 'https://www.youtube.com/watch?v=1vRtoEqxNps', 'gender_target': 'both', 'muscle_group': 'full_body'},
    {'title': 'Advanced Chest & Triceps', 'description': 'Build a massive chest with push day superset.', 'video_url': 'https://www.youtube.com/watch?v=rxD321l22T0', 'gender_target': 'boy', 'muscle_group': 'chest'},
    {'title': 'Glute & Leg Activation', 'description': 'Sculpt strong glutes and toned legs.', 'video_url': 'https://www.youtube.com/watch?v=CqS3XwO8n6U', 'gender_target': 'girl', 'muscle_group': 'legs'},
    {'title': '10-Min Core Crusher', 'description': 'Intense abs workout for a shredded core.', 'video_url': 'https://www.youtube.com/watch?v=dJlFmxiL11s', 'gender_target': 'both', 'muscle_group': 'core'},
    {'title': 'Shoulder & Back Pump', 'description': 'Build wide shoulders and a thick back.', 'video_url': 'https://www.youtube.com/watch?v=1vRtoEqxNps', 'gender_target': 'boy', 'muscle_group': 'upper_body'},
    {'title': 'Yoga & Flexibility Flow', 'description': 'Improve mobility and flexibility.', 'video_url': 'https://www.youtube.com/watch?v=CqS3XwO8n6U', 'gender_target': 'girl', 'muscle_group': 'flexibility'},
  ];

  List<dynamic> _filtered(String gender) {
    if (gender == 'all') return _allVideos;
    return _allVideos.where((v) => v['gender_target'] == gender || v['gender_target'] == 'both').toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Column(
          children: [
            // ---- Header ----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gym Tutorials', style: GoogleFonts.inter(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                        Text('No login required · Free for everyone', style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.fitness_center_rounded, color: Color(0xFF7C3AED), size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ---- Gender Tabs ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelPadding: const EdgeInsets.symmetric(vertical: 12),
                  tabs: [
                    _buildTab(Icons.people_rounded, 'All'),
                    _buildTab(Icons.male_rounded, 'Boy'),
                    _buildTab(Icons.female_rounded, 'Girl'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---- Video List ----
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: const Color(0xFF7C3AED)))
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildVideoList('all'),
                        _buildVideoList('boy'),
                        _buildVideoList('girl'),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(IconData icon, String label) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildVideoList(String gender) {
    final videos = _filtered(gender);
    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.video_library_rounded, color: Color(0xFF7C3AED), size: 48),
            const SizedBox(height: 12),
            Text('No videos found', style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 16)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchVideos,
      color: const Color(0xFF7C3AED),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        itemCount: videos.length,
        itemBuilder: (ctx, i) => _buildVideoCard(videos[i]),
      ),
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> video) {
    final gender = video['gender_target'] ?? 'both';
    final gradients = {
      'boy': [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
      'girl': [const Color(0xFFEC4899), const Color(0xFF9D174D)],
      'both': [const Color(0xFF7C3AED), const Color(0xFF4F46E5)],
    };
    final colors = gradients[gender] ?? gradients['both']!;
    final muscleGroup = (video['muscle_group'] ?? '').toString().replaceAll('_', ' ').toUpperCase();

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
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: colors[0].withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 6))],
          border: Border.all(color: colors[0].withOpacity(0.15)),
        ),
        child: Row(
          children: [
            // Left accent strip + Play icon
            Container(
              width: 90,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), bottomLeft: Radius.circular(24)),
              ),
              child: const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 42)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildBadge(gender, colors[0]),
                        const SizedBox(width: 8),
                        if (muscleGroup.isNotEmpty)
                          Text(muscleGroup, style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 10, letterSpacing: 1.1)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      video['title'] ?? 'Workout',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video['description'] ?? '',
                      style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String gender, Color color) {
    final label = gender == 'boy' ? '♂ BOY' : gender == 'girl' ? '♀ GIRL' : '⚡ ALL';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: GoogleFonts.inter(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}
