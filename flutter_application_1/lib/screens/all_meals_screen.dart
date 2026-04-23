import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../api_service.dart';
import '../theme.dart';

class AllMealsScreen extends StatefulWidget {
  const AllMealsScreen({super.key});

  @override
  State<AllMealsScreen> createState() => _AllMealsScreenState();
}

class _AllMealsScreenState extends State<AllMealsScreen> {
  List<dynamic> _meals = [];
  bool _isLoading = true;
  DateTime? _selectedDate;
  DateTimeRange? _selectedDateRange;
  String _filterType = 'all'; // 'all', 'today', 'date', 'range'

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() => _isLoading = true);
    
    try {
      String endpoint = '/meals?';
      
      if (_filterType == 'today') {
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        endpoint += 'date=$today';
      } else if (_filterType == 'date' && _selectedDate != null) {
        final date = DateFormat('yyyy-MM-dd').format(_selectedDate!);
        endpoint += 'date=$date';
      } else if (_filterType == 'range' && _selectedDateRange != null) {
        final startDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange!.start);
        final endDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange!.end);
        endpoint += 'start_date=$startDate&end_date=$endDate';
      }
      
      final response = await ApiService.get(endpoint);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _meals = data['data'] ?? data;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading meals: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMeal(int mealId) async {
    try {
      final response = await ApiService.delete('/meals/$mealId');
      if (response.statusCode == 200) {
        setState(() {
          _meals.removeWhere((meal) => meal['id'] == mealId);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Meal deleted')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting meal: $e')),
        );
      }
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Meals',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),
            
            _FilterOption(
              icon: Icons.all_inclusive_rounded,
              title: 'All Meals',
              subtitle: 'Show all meals',
              isSelected: _filterType == 'all',
              onTap: () {
                setState(() {
                  _filterType = 'all';
                  _selectedDate = null;
                  _selectedDateRange = null;
                });
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            
            _FilterOption(
              icon: Icons.today_rounded,
              title: 'Today',
              subtitle: DateFormat('MMMM d, yyyy').format(DateTime.now()),
              isSelected: _filterType == 'today',
              onTap: () {
                setState(() {
                  _filterType = 'today';
                  _selectedDate = null;
                  _selectedDateRange = null;
                });
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            
            _FilterOption(
              icon: Icons.calendar_today_rounded,
              title: 'Specific Date',
              subtitle: _selectedDate != null 
                  ? DateFormat('MMMM d, yyyy').format(_selectedDate!)
                  : 'Select a date',
              isSelected: _filterType == 'date',
              onTap: () async {
                Navigator.pop(context);
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: AppTheme.primary,
                          surface: AppTheme.cardDark,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (date != null) {
                  setState(() {
                    _filterType = 'date';
                    _selectedDate = date;
                    _selectedDateRange = null;
                  });
                  _loadMeals();
                }
              },
            ),
            
            _FilterOption(
              icon: Icons.date_range_rounded,
              title: 'Date Range',
              subtitle: _selectedDateRange != null
                  ? '${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d, yyyy').format(_selectedDateRange!.end)}'
                  : 'Select date range',
              isSelected: _filterType == 'range',
              onTap: () async {
                Navigator.pop(context);
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  initialDateRange: _selectedDateRange,
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: AppTheme.primary,
                          surface: AppTheme.cardDark,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (range != null) {
                  setState(() {
                    _filterType = 'range';
                    _selectedDateRange = range;
                    _selectedDate = null;
                  });
                  _loadMeals();
                }
              },
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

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
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list_rounded, color: Colors.white),
                if (_filterType != 'all')
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterDialog,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_meals.length} meals',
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
      body: Column(
        children: [
          // Filter indicator
          if (_filterType != 'all')
            Container(
              margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    _filterType == 'today' 
                        ? Icons.today_rounded 
                        : _filterType == 'date'
                            ? Icons.calendar_today_rounded
                            : Icons.date_range_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getFilterText(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _filterType = 'all';
                        _selectedDate = null;
                        _selectedDateRange = null;
                      });
                      _loadMeals();
                    },
                    child: Icon(
                      Icons.close_rounded,
                      color: AppTheme.textGrey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          
          // Meals list
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  )
                : _meals.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadMeals,
                        color: AppTheme.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                          itemCount: _meals.length,
                          itemBuilder: (context, index) {
                            final meal = _meals[index] as Map<String, dynamic>;
                            return _buildMealCard(meal);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  String _getFilterText() {
    if (_filterType == 'today') {
      return 'Today - ${DateFormat('MMM d, yyyy').format(DateTime.now())}';
    } else if (_filterType == 'date' && _selectedDate != null) {
      return DateFormat('MMMM d, yyyy').format(_selectedDate!);
    } else if (_filterType == 'range' && _selectedDateRange != null) {
      return '${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d, yyyy').format(_selectedDateRange!.end)}';
    }
    return 'All Meals';
  }

  Widget _buildEmptyState() {
    return Center(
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
            _filterType == 'all' ? 'No meals yet!' : 'No meals found',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _filterType == 'all'
                ? 'Start scanning your meals to see them here'
                : 'Try a different date or date range',
            style: GoogleFonts.inter(
              color: AppTheme.textGrey,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    final name = meal['name'] ?? 'Scanned Meal';
    final calories = meal['total_calories'] ?? 0;
    final proteinValue = meal['total_protein'];
    final photoUrl = meal['photo_url'];
    final mealTime = meal['meal_time'];
    final foodLogs = meal['food_logs'] as List? ?? [];
    
    // Convert protein to double safely
    double protein = 0.0;
    if (proteinValue != null) {
      if (proteinValue is num) {
        protein = proteinValue.toDouble();
      } else if (proteinValue is String) {
        protein = double.tryParse(proteinValue) ?? 0.0;
      }
    }
    
    String timeText = '';
    if (mealTime != null) {
      try {
        final date = DateTime.parse(mealTime);
        timeText = DateFormat('MMM d, yyyy • h:mm a').format(date);
      } catch (e) {
        timeText = mealTime.toString();
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Navigate to meal detail
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Photo
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 80,
                    height: 80,
                    color: AppTheme.bgDark,
                    child: photoUrl != null
                        ? Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholder(),
                          )
                        : _buildPlaceholder(),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (foodLogs.isNotEmpty)
                        Text(
                          foodLogs.map((f) => f['food_name']).take(2).join(', '),
                          style: GoogleFonts.inter(
                            color: AppTheme.textGrey,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$calories kcal',
                              style: GoogleFonts.inter(
                                color: AppTheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${protein.toStringAsFixed(1)}g P',
                            style: GoogleFonts.inter(
                              color: AppTheme.textGrey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      if (timeText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          timeText,
                          style: GoogleFonts.inter(
                            color: AppTheme.textGrey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: AppTheme.cardDark,
                        title: Text(
                          'Delete Meal?',
                          style: GoogleFonts.inter(color: Colors.white),
                        ),
                        content: Text(
                          'This action cannot be undone.',
                          style: GoogleFonts.inter(color: AppTheme.textGrey),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel', style: GoogleFonts.inter(color: AppTheme.textGrey)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _deleteMeal(meal['id']);
                            },
                            child: Text('Delete', style: GoogleFonts.inter(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppTheme.bgDark,
      child: Icon(
        Icons.restaurant_rounded,
        color: AppTheme.textGrey,
        size: 32,
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary.withOpacity(0.15) : AppTheme.bgDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppTheme.primary : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? AppTheme.primary.withOpacity(0.2)
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? AppTheme.primary : AppTheme.textGrey,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          color: AppTheme.textGrey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.primary,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
