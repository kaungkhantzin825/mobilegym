import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../auth_provider.dart';
import '../api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _analytics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    setState(() => _isLoading = true);
    try {
      final resp = await ApiService.get('/analytics/report');
      if (resp.statusCode == 200) {
        setState(() => _analytics = jsonDecode(resp.body));
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: const Color(0xFF7C3AED)))
            : RefreshIndicator(
                onRefresh: _fetchAnalytics,
                color: const Color(0xFF7C3AED),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 12),
                    // Profile header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 90, height: 90,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)]),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.4), blurRadius: 20)],
                            ),
                            child: Center(
                              child: Text(
                                ((user?['name'] ?? 'A') as String).substring(0, 1).toUpperCase(),
                                style: GoogleFonts.inter(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(user?['name'] ?? 'Athlete', style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(user?['email'] ?? '', style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 14)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    Text('30-Day Report', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),

                    // Analytics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _statCard('🔥', 'Calories In', '${_analytics?['total_calories_consumed_30d'] ?? 0}', 'kcal', const Color(0xFFF59E0B)),
                        _statCard('⚡', 'Calories Burned', '${_analytics?['total_calories_burned_30d'] ?? 0}', 'kcal', const Color(0xFF7C3AED)),
                        _statCard('📊', 'Net Calories', '${_analytics?['net_calories'] ?? 0}', 'kcal', const Color(0xFF3B82F6)),
                        _statCard('🏋️', 'Workouts', '${_analytics?['workouts_count_30d'] ?? 0}', 'sessions', const Color(0xFF10B981)),
                        _statCard('🍽️', 'Meals Logged', '${_analytics?['meals_logged_count_30d'] ?? 0}', 'meals', const Color(0xFFEC4899)),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _statCard(String emoji, String label, String value, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: GoogleFonts.inter(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
              Text(unit, style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 11)),
              const SizedBox(height: 2),
              Text(label, style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
