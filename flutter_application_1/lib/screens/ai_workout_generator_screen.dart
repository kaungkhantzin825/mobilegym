import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../theme.dart';

class AIWorkoutGeneratorScreen extends StatefulWidget {
  const AIWorkoutGeneratorScreen({super.key});

  @override
  State<AIWorkoutGeneratorScreen> createState() => _AIWorkoutGeneratorScreenState();
}

class _AIWorkoutGeneratorScreenState extends State<AIWorkoutGeneratorScreen> {
  bool _isGenerating = false;
  Map<String, dynamic>? _workoutPlan;
  
  // Form fields
  String _fitnessLevel = 'beginner';
  String _goal = 'general_fitness';
  int _duration = 45;
  List<String> _selectedEquipment = ['bodyweight'];
  List<String> _selectedFocusAreas = ['full_body'];
  int _daysPerWeek = 3;

  final List<Map<String, dynamic>> _equipmentOptions = [
    {'value': 'bodyweight', 'label': 'Bodyweight', 'icon': Icons.accessibility_new},
    {'value': 'dumbbells', 'label': 'Dumbbells', 'icon': Icons.fitness_center},
    {'value': 'barbell', 'label': 'Barbell', 'icon': Icons.sports_gymnastics},
    {'value': 'resistance_bands', 'label': 'Bands', 'icon': Icons.linear_scale},
    {'value': 'kettlebell', 'label': 'Kettlebell', 'icon': Icons.sports_handball},
    {'value': 'pull_up_bar', 'label': 'Pull-up Bar', 'icon': Icons.height},
  ];

  final List<Map<String, dynamic>> _focusAreaOptions = [
    {'value': 'full_body', 'label': 'Full Body'},
    {'value': 'upper_body', 'label': 'Upper Body'},
    {'value': 'lower_body', 'label': 'Lower Body'},
    {'value': 'core', 'label': 'Core'},
    {'value': 'cardio', 'label': 'Cardio'},
  ];

  @override
  void initState() {
    super.initState();
    _quickGenerate(); // Auto-generate on open
  }

  Future<void> _quickGenerate() async {
    setState(() => _isGenerating = true);
    
    try {
      final response = await ApiService.post('/ai/workout-plan/quick-generate', {});
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          setState(() => _workoutPlan = data['workout_plan']);
        } else {
          _showError(data['message'] ?? 'Failed to generate workout plan');
        }
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        _showError(data['message'] ?? 'Please complete your profile first');
      } else {
        final errorBody = response.body;
        debugPrint('Error response: $errorBody');
        _showError('Failed to generate workout plan. Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Exception in _quickGenerate: $e');
      _showError('Error: $e');
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateCustomPlan() async {
    setState(() {
      _isGenerating = true;
      _workoutPlan = null;
    });
    
    try {
      final response = await ApiService.post('/ai/workout-plan/generate', {
        'fitness_level': _fitnessLevel,
        'goal': _goal,
        'duration': _duration,
        'equipment': _selectedEquipment,
        'focus_areas': _selectedFocusAreas,
        'days_per_week': _daysPerWeek,
      });
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          setState(() => _workoutPlan = data['workout_plan']);
        } else {
          _showError(data['message'] ?? 'Failed to generate workout plan');
        }
      } else {
        _showError('Failed to generate workout plan');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showCustomizeDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildCustomizeSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Content
            Expanded(
              child: _isGenerating
                  ? _buildLoadingState()
                  : _workoutPlan != null
                      ? _buildWorkoutPlan()
                      : _buildEmptyState(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary.withOpacity(0.1), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'AI Workout Generator',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Personalized plan just for you',
                  style: GoogleFonts.inter(
                    color: AppTheme.textGrey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (_workoutPlan != null)
            IconButton(
              icon: const Icon(Icons.tune_rounded, color: Colors.white),
              onPressed: _showCustomizeDialog,
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome,
              color: AppTheme.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Generating Your Plan...',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'AI is analyzing your profile',
            style: GoogleFonts.inter(
              color: AppTheme.textGrey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              backgroundColor: AppTheme.cardDark,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, color: AppTheme.textGrey, size: 64),
            const SizedBox(height: 16),
            Text(
              'No Workout Plan Yet',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Generate a personalized workout plan',
              style: GoogleFonts.inter(
                color: AppTheme.textGrey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _quickGenerate,
              child: Text('Generate Plan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutPlan() {
    return RefreshIndicator(
      onRefresh: _quickGenerate,
      color: AppTheme.primary,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Plan Overview
          _buildPlanOverview(),
          const SizedBox(height: 24),
          
          // Weekly Schedule
          _buildWeeklySchedule(),
          const SizedBox(height: 24),
          
          // Tips
          if (_workoutPlan!['tips'] != null) _buildTips(),
          const SizedBox(height: 24),
          
          // Nutrition Advice
          if (_workoutPlan!['nutrition_advice'] != null) _buildNutritionAdvice(),
          const SizedBox(height: 24),
          
          // Regenerate Button
          _buildRegenerateButton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPlanOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.15),
            AppTheme.primary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, color: AppTheme.primary, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _workoutPlan!['plan_name'] ?? 'Your Workout Plan',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _workoutPlan!['overview'] ?? '',
            style: GoogleFonts.inter(
              color: AppTheme.textGrey,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySchedule() {
    final schedule = _workoutPlan!['weekly_schedule'] as List? ?? [];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weekly Schedule',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        ...schedule.map((day) => _buildDayCard(day)).toList(),
      ],
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day) {
    final exercises = day['exercises'] as List? ?? [];
    final dayNum = day['day']?.toString() ?? '1';
    final dayName = day['day_name']?.toString() ?? 'Workout Day';
    final totalDuration = day['total_duration']?.toString() ?? '45';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                dayNum,
                style: GoogleFonts.inter(
                  color: AppTheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          title: Text(
            dayName,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${exercises.length} exercises • $totalDuration min',
            style: GoogleFonts.inter(
              color: AppTheme.textGrey,
              fontSize: 12,
            ),
          ),
          children: exercises.map((exercise) => _buildExerciseItem(exercise)).toList(),
        ),
      ),
    );
  }

  Widget _buildExerciseItem(Map<String, dynamic> exercise) {
    final name = exercise['name']?.toString() ?? '';
    final sets = exercise['sets']?.toString() ?? '3';
    final reps = exercise['reps']?.toString() ?? '10';
    final restSeconds = exercise['rest_seconds']?.toString() ?? '60';
    final instructions = exercise['instructions']?.toString();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: AppTheme.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildExerciseDetail(
                Icons.repeat_rounded,
                '$sets sets',
              ),
              const SizedBox(width: 16),
              _buildExerciseDetail(
                Icons.numbers_rounded,
                '$reps reps',
              ),
              const SizedBox(width: 16),
              _buildExerciseDetail(
                Icons.timer_outlined,
                '${restSeconds}s rest',
              ),
            ],
          ),
          if (instructions != null && instructions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              instructions,
              style: GoogleFonts.inter(
                color: AppTheme.textGrey,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExerciseDetail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.textGrey, size: 14),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.inter(
            color: AppTheme.textGrey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildTips() {
    final tips = _workoutPlan!['tips'] as List? ?? [];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pro Tips',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ...tips.map((tip) => _buildTipItem(tip.toString())).toList(),
      ],
    );
  }

  Widget _buildTipItem(String tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppTheme.primary, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                color: AppTheme.textGrey,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionAdvice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.restaurant_rounded, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Nutrition Advice',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _workoutPlan!['nutrition_advice'] ?? '',
            style: GoogleFonts.inter(
              color: AppTheme.textGrey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _showCustomizeDialog,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(
          'Customize & Regenerate',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: BorderSide(color: AppTheme.primary),
          foregroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomizeSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: AppTheme.bgDark,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Customize Your Plan',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Form
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildDropdownField(
                      'Fitness Level',
                      _fitnessLevel,
                      ['beginner', 'intermediate', 'advanced'],
                      (value) => setModalState(() => _fitnessLevel = value!),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildDropdownField(
                      'Primary Goal',
                      _goal,
                      ['weight_loss', 'muscle_gain', 'strength', 'endurance', 'flexibility', 'general_fitness'],
                      (value) => setModalState(() => _goal = value!),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildSliderField(
                      'Duration (minutes)',
                      _duration.toDouble(),
                      15,
                      120,
                      (value) => setModalState(() => _duration = value.toInt()),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildSliderField(
                      'Days per Week',
                      _daysPerWeek.toDouble(),
                      1,
                      7,
                      (value) => setModalState(() => _daysPerWeek = value.toInt()),
                    ),
                    const SizedBox(height: 24),
                    
                    Text(
                      'Available Equipment',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _equipmentOptions.map((eq) {
                        final isSelected = _selectedEquipment.contains(eq['value']);
                        return FilterChip(
                          label: Text(eq['label']),
                          selected: isSelected,
                          onSelected: (selected) {
                            setModalState(() {
                              if (selected) {
                                _selectedEquipment.add(eq['value']);
                              } else {
                                _selectedEquipment.remove(eq['value']);
                              }
                            });
                          },
                          backgroundColor: AppTheme.cardDark,
                          selectedColor: AppTheme.primary.withOpacity(0.2),
                          checkmarkColor: AppTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? AppTheme.primary : AppTheme.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    
                    Text(
                      'Focus Areas',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _focusAreaOptions.map((area) {
                        final isSelected = _selectedFocusAreas.contains(area['value']);
                        return FilterChip(
                          label: Text(area['label']),
                          selected: isSelected,
                          onSelected: (selected) {
                            setModalState(() {
                              if (selected) {
                                _selectedFocusAreas.add(area['value']);
                              } else {
                                _selectedFocusAreas.remove(area['value']);
                              }
                            });
                          },
                          backgroundColor: AppTheme.cardDark,
                          selectedColor: AppTheme.primary.withOpacity(0.2),
                          checkmarkColor: AppTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? AppTheme.primary : AppTheme.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              
              // Generate Button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _generateCustomPlan();
                    },
                    child: Text('Generate Custom Plan'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> options,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: AppTheme.cardDark,
            style: GoogleFonts.inter(color: Colors.white),
            items: options.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(
                  option.replaceAll('_', ' ').toUpperCase(),
                  style: GoogleFonts.inter(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSliderField(
    String label,
    double value,
    double min,
    double max,
    void Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${value.toInt()}',
              style: GoogleFonts.inter(
                color: AppTheme.primary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          activeColor: AppTheme.primary,
          inactiveColor: AppTheme.cardDark,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
