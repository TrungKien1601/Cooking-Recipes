import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/auth_service.dart';
import '../../../auth/presentation/screens/pro_paywall_screen.dart';
import '../../../home/presentation/screens/homepage_screen.dart'; // Đảm bảo import đúng đường dẫn

// --- ĐỊNH NGHĨA MÀU SẮC ---
const Color kColorBackground = Color(0xFFFFFBEB);
const Color kColorCard = Color(0xFFFFFFFF);
const Color kColorPrimary = Color(0xFF9A3412);
const Color kColorPrimaryText = Color(0xFF0F172A);
const Color kColorSecondaryText = Color(0xFF475569);
const Color kColorBorder = Color(0xFFF2E6E2);
const Color kColorError = Color(0xFFDC2626);
const Color kColorInfo = Colors.white;
const Color kChartFat = Color(0xFFFBC02D);
const Color kChartCarbs = Color(0xFF0288D1);
const Color kChartProtein = Color(0xFFE64A19);

class OnboardingFlowScreen extends StatefulWidget {
  final String? userId;

  const OnboardingFlowScreen({super.key, this.userId});

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  final PageController _pageController = PageController();
  final AuthService _authService = AuthService(); // Singleton

  int _currentPage = 0;
  final int _totalPages = 10;

  // --- DỮ LIỆU FORM ---
  final Map<String, dynamic> _formData = {
    'gender': null,
    'age': '',
    'height': 160.0,
    'weight': 60.0,
    'target_weight': 60.0,
    'healthConditions': <String>[],
    'goal': null,
    'diets': null,
    'habits': <String>[],
    'preferredCuisines': <String>[],
    'exclusions': <String>[],
    'food_restrictions': '',
  };

  // --- CONTROLLERS ---
  final _page2Key = GlobalKey<FormState>();
  final _page3Key = GlobalKey<FormState>();
  final _pageGoalKey = GlobalKey<FormState>();

  late TextEditingController _ageController;
  late TextEditingController _restrictionsController;

  // --- DỮ LIỆU OPTIONS ---
  List<String> _healthConditionOptions = [];
  List<String> _habitOptions = [];
  List<String> _goalOptions = [];
  List<String> _dietOptions = [];
  List<String> _exclusionOptions = [];
  List<String> _cuisineOptions = [];
  final List<String> _genderOptions = ['Nam', 'Nữ', 'Khác'];

  // --- STATE ---
  bool _isLoadingOptions = true;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _aiData;
  double? _bmiValue;

  @override
  void initState() {
    super.initState();
    _ageController = TextEditingController();
    _restrictionsController = TextEditingController();

    _fetchOptionsFromServer();
    _calculateBmi();
  }

  // --- HELPER: Parse số an toàn ---
  double _parseSafeNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  Future<void> _fetchOptionsFromServer() async {
    try {
      final options = await _authService.getSurveyOptions();

      if (mounted) {
        setState(() {
          _healthConditionOptions = List<String>.from(options['healthConditions'] ?? []);
          _habitOptions = List<String>.from(options['habits'] ?? []);
          _goalOptions = List<String>.from(options['goals'] ?? []);
          _dietOptions = List<String>.from(options['diets'] ?? []);
          _exclusionOptions = List<String>.from(options['exclusions'] ?? []);
          _cuisineOptions = List<String>.from(options['cuisines'] ?? []);
          _isLoadingOptions = false;

          // Set default values if available
          if ((_formData['goal'] == null || !_goalOptions.contains(_formData['goal'])) &&
              _goalOptions.isNotEmpty) {
            _formData['goal'] = _goalOptions.first;
          }
          if ((_formData['diets'] == null || !_dietOptions.contains(_formData['diets'])) &&
              _dietOptions.isNotEmpty) {
            _formData['diets'] = _dietOptions.first;
          }
        });
      }
    } catch (e) {
      debugPrint("Lỗi fetch options: $e");
      if (mounted) {
        setState(() => _isLoadingOptions = false);
      }
    }
  }

  void _calculateBmi() {
    final double height = _formData['height'];
    final double weight = _formData['weight'];

    if (height > 0 && weight > 0) {
      final double heightInMeters = height / 100.0;
      final double bmi = weight / (heightInMeters * heightInMeters);

      setState(() {
        _bmiValue = bmi;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ageController.dispose();
    _restrictionsController.dispose();
    super.dispose();
  }

  void _onBackPressed() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onNextPressed() {
    FocusScope.of(context).unfocus();

    bool isValid = true;
    switch (_currentPage) {
      case 1:
        isValid = _page2Key.currentState!.validate();
        break;
      case 2:
        isValid = _page3Key.currentState!.validate();
        if (isValid) _formData['age'] = int.tryParse(_ageController.text) ?? 20;
        break;
      case 5:
        _formData['food_restrictions'] = _restrictionsController.text.trim();
        break;
      case 7:
        isValid = _pageGoalKey.currentState!.validate();
        break;
    }

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.pleaseFillAllRequired),
          backgroundColor: kColorError));
      return;
    }

    // Nếu ở trang chọn Goal (Trang 7) -> Chuyển sang trang 8 (AI Analysis) thì gọi API
    if (_currentPage == 7) {
      _runAiAnalysis();
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submitProfile();
    }
  }

  // --- LOGIC GỌI AI & LỌC RECIPE ---
  Future<void> _runAiAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _aiData = null;
    });

    final Map<String, dynamic> dataToSend = Map.from(_formData);
    dataToSend['food_restrictions'] = _restrictionsController.text.trim();

    // FIX: Chuyển 'diets' từ String sang List<String> để khớp với Backend
    if (dataToSend['diets'] != null && dataToSend['diets'] is String) {
      dataToSend['diets'] = [dataToSend['diets']];
    } else {
      dataToSend['diets'] = [];
    }

    // Gọi Service (đã được sửa trả về full data gồm cả nutrition & filteredRecipes)
    Map<String, dynamic>? result;
    try {
      result = await _authService.submitSurvey(dataToSend);
    } on ServerException catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        if (await ProPaywallScreen.showIfQuotaExceeded(context, e)) return;
      }
    }

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _aiData = result;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.l10n.serverConnectionRetry),
            backgroundColor: kColorError),
      );
    }

    if (mounted) {
      setState(() => _isAnalyzing = false);
    }
  }

  // --- LOGIC CHUYỂN TRANG HOME ---
  Future<void> _submitProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSurveyDone', true);

    if (mounted) {
      // Lấy dữ liệu đã lọc sẵn để truyền qua Home
      final List<dynamic>? filteredRecipes = _aiData?['filteredRecipes'];
      final Map<String, dynamic>? nutritionData = _aiData?['nutrition'];

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => HomePage(
            // Truyền dữ liệu qua để Home hiển thị luôn không cần load lại
            // Lưu ý: HomePage của bạn cần update constructor để nhận 2 biến này
            initialRecipes: filteredRecipes,
            nutritionData: nutritionData,
          ),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorBackground,
      appBar: AppBar(
        backgroundColor: kColorBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: List.generate(_totalPages, (index) {
            return Expanded(
              child: Container(
                height: 4.0,
                margin: const EdgeInsets.symmetric(horizontal: 2.0),
                decoration: BoxDecoration(
                  color: _currentPage >= index ? kColorPrimary : kColorBorder,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            );
          }),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentPage = index),
        children: [
          _buildPage_Intro(), // 0
          _buildPage_Gender(), // 1
          _buildPage_Age(), // 2
          _buildPage_BodyStats(), // 3
          _buildPage_TargetWeight(), // 4
          _buildPage_HealthAndHabits(), // 5: Sức khỏe & Dị ứng
          _buildPage_CuisineAndDiet(), // 6: Thói quen, Vùng miền & Chế độ ăn
          _buildPage_Goal(), // 7
          _buildPage_AiAnalysis(), // 8
          _buildPage_Done(), // 9
        ],
      ),
      bottomNavigationBar: Container(
        color: kColorCard,
        padding: EdgeInsets.fromLTRB(
            24.0, 16.0, 24.0, MediaQuery.of(context).padding.bottom + 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Opacity(
              opacity: _currentPage == 0 ? 0.0 : 1.0,
              child: OutlinedButton(
                onPressed: _currentPage == 0 ? null : _onBackPressed,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(120, 50),
                  foregroundColor: kColorSecondaryText,
                  side: const BorderSide(color: kColorBorder, width: 1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0)),
                ),
                child: Text(context.l10n.back,
                    style: GoogleFonts.interTight(
                        fontWeight: FontWeight.w600, fontSize: 16.0)),
              ),
            ),
            ElevatedButton(
              onPressed:
                  (_currentPage == 8 && _isAnalyzing) ? null : _onNextPressed,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 50),
                backgroundColor: kColorPrimary,
                foregroundColor: kColorInfo,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0)),
              ),
              child: Text(
                _currentPage == _totalPages - 1 ? context.l10n.surveyEnterKitchen : context.l10n.nextStepLabel,
                style: GoogleFonts.interTight(
                    fontWeight: FontWeight.w600, fontSize: 16.0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET CÁC TRANG ---

  Widget _buildPage_Intro() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu_rounded,
              color: kColorPrimary, size: 80.0),
          const SizedBox(height: 24.0),
          Text(context.l10n.surveyWelcomeTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.interTight(
                  color: kColorPrimaryText,
                  fontSize: 28.0,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16.0),
          Text(context.l10n.surveyWelcomeSubtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  color: kColorSecondaryText, fontSize: 16.0, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildPage_Gender() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
          key: _page2Key,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildHeader(context.l10n.surveyGenderQuestion,
                context.l10n.surveyGenderSubtitle),
            const SizedBox(height: 32.0),
            _buildDropdownField(
                label: context.l10n.genderLabel,
                hint: context.l10n.chooseAnOption,
                value: _formData['gender'],
                items: _genderOptions,
                itemLabel: (val) => DomainLocalizer.gender(context, val),
                onChanged: (value) =>
                    setState(() => _formData['gender'] = value))
          ])),
    );
  }

  Widget _buildPage_Age() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
          key: _page3Key,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildHeader(context.l10n.surveyAgeQuestion,
                context.l10n.surveyAgeSubtitle),
            const SizedBox(height: 32.0),
            _buildTextField(
                controller: _ageController,
                label: context.l10n.ageLabel,
                hint: context.l10n.ageHint,
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || value.isEmpty)
                    ? context.l10n.ageRequired
                    : null)
          ])),
    );
  }

  Widget _buildPage_BodyStats() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildHeader(context.l10n.surveyBodyStatsTitle, context.l10n.surveyBodyStatsSubtitle,
            isDark: false),
        const SizedBox(height: 32.0),
        _buildNumberSlider(
            currentValue: _formData['height'],
            minValue: 100,
            maxValue: 250,
            unit: 'cm',
            onChanged: (value) {
              setState(() => _formData['height'] = value);
              _calculateBmi();
            }),
        const SizedBox(height: 24.0),
        const Divider(color: kColorBorder, height: 1),
        const SizedBox(height: 24.0),
        _buildNumberSlider(
            currentValue: _formData['weight'],
            minValue: 30,
            maxValue: 200,
            unit: 'kg',
            onChanged: (value) {
              setState(() => _formData['weight'] = value);
              _calculateBmi();
            }),
        const SizedBox(height: 32.0),
        if (_bmiValue != null)
          Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                  color: kColorCard,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: kColorPrimary, width: 1.0)),
              child: Column(children: [
                Text(context.l10n.estimatedBmi,
                    style: GoogleFonts.inter(
                        color: kColorSecondaryText, fontSize: 14.0)),
                const SizedBox(height: 8.0),
                Text("${_bmiValue!.toStringAsFixed(1)} (${DomainLocalizer.surveyBmiFromValue(context, _bmiValue!)})",
                    style: GoogleFonts.interTight(
                        color: kColorPrimary,
                        fontSize: 22.0,
                        fontWeight: FontWeight.w600))
              ]))
      ]),
    );
  }

  Widget _buildPage_TargetWeight() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildHeader(context.l10n.surveyTargetWeightTitle,
            context.l10n.surveyTargetWeightSubtitle,
            isDark: false),
        const SizedBox(height: 40.0),
        _buildNumberSlider(
            currentValue: _formData['target_weight'],
            minValue: 30,
            maxValue: 200,
            unit: 'kg',
            onChanged: (value) =>
                setState(() => _formData['target_weight'] = value))
      ]),
    );
  }

  bool _isNoneOption(String option) {
    final norm = option.trim().toLowerCase();
    return norm == 'không có' || norm == 'none';
  }

  void _toggleExclusiveChip(
      List<String> selectedList, bool isSelected, String option) {
    if (!isSelected) {
      selectedList.remove(option);
      return;
    }
    if (_isNoneOption(option)) {
      selectedList
        ..clear()
        ..add(option);
    } else {
      selectedList.removeWhere(_isNoneOption);
      if (!selectedList.contains(option)) {
        selectedList.add(option);
      }
    }
  }

  Widget _buildPage_HealthAndHabits() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildHeader(
            context.l10n.surveyHealthHabitsTitle, context.l10n.surveyHealthHabitsSubtitle),
        const SizedBox(height: 32.0),
        _buildSectionTitle(context.l10n.healthConditionLabel),
        _healthConditionOptions.isEmpty
            ? (_isLoadingOptions
                ? Center(
                    child:
                        Text(context.l10n.loading, style: const TextStyle(color: Colors.grey)))
                : Text(context.l10n.noData,
                    style: const TextStyle(color: Colors.grey)))
            : _buildChipGroup(
                _healthConditionOptions, _formData['healthConditions'],
                (isSelected, option) {
                setState(() {
                  _toggleExclusiveChip(
                      _formData['healthConditions'], isSelected, option);
                });
              }),
        const SizedBox(height: 24.0),
        _buildSectionTitle(context.l10n.allergiesHabitsGroup),
        _exclusionOptions.isEmpty
            ? Text(context.l10n.noData,
                style: const TextStyle(color: Colors.grey))
            : _buildChipGroup(_exclusionOptions, _formData['exclusions'],
                (isSelected, option) {
                setState(() {
                  _toggleExclusiveChip(
                      _formData['exclusions'], isSelected, option);
                });
              }),
        const SizedBox(height: 16.0),
        TextFormField(
          controller: _restrictionsController,
          decoration: InputDecoration(
            labelText: context.l10n.otherRestrictionsLabel,
            hintText: context.l10n.otherRestrictionsHint,
            prefixIcon: const Icon(Icons.edit_note, color: kColorPrimary),
            filled: true,
            fillColor: kColorCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
          maxLines: 2,
          onChanged: (val) => _formData['food_restrictions'] = val.trim(),
        ),
      ]),
    );
  }

  Widget _buildPage_CuisineAndDiet() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildHeader(context.l10n.surveyCuisineAndDietTitle,
            context.l10n.surveyCuisineAndDietSubtitle),
        const SizedBox(height: 32.0),
        if (_habitOptions.isNotEmpty) ...[
          _buildSectionTitle(context.l10n.habitsLabel),
          _buildChipGroup(_habitOptions, _formData['habits'],
              (isSelected, option) {
            setState(() {
              isSelected
                  ? _formData['habits'].add(option)
                  : _formData['habits'].remove(option);
            });
          }),
          const SizedBox(height: 24.0),
        ],
        if (_cuisineOptions.isNotEmpty) ...[
          _buildSectionTitle(context.l10n.favoriteCuisinesLabel),
          _buildChipGroup(
              _cuisineOptions, _formData['preferredCuisines'],
              (isSelected, option) {
            setState(() {
              isSelected
                  ? _formData['preferredCuisines'].add(option)
                  : _formData['preferredCuisines'].remove(option);
            });
          }),
          const SizedBox(height: 24.0),
        ],
        _buildSectionTitle(context.l10n.dietLabel),
        _buildRadioGroup(
            label: context.l10n.dietQuestion,
            options: _dietOptions,
            groupValue: _formData['diets'] ??
                (_dietOptions.isNotEmpty ? _dietOptions.first : ''),
            onChanged: (value) => setState(() {
                  _formData['diets'] = value!;
                })),
      ]),
    );
  }

  Widget _buildPage_Goal() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
          key: _pageGoalKey,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildHeader(
                context.l10n.surveyGoalQuestion, context.l10n.surveyGoalSubtitle),
            const SizedBox(height: 32.0),
            _isLoadingOptions
                ? const Center(child: CircularProgressIndicator())
                : (_goalOptions.isEmpty
                    ? Text(context.l10n.noGoalData,
                        style: const TextStyle(color: Colors.grey))
                    : _buildDropdownField(
                        label: context.l10n.goalLabel,
                        hint: context.l10n.chooseMainGoal,
                        value: _formData['goal'],
                        items: _goalOptions,
                        itemLabel: (val) => DomainLocalizer.tagOrOption(context, val),
                        onChanged: (value) =>
                            setState(() => _formData['goal'] = value)))
          ])),
    );
  }

  Widget _buildPage_AiAnalysis() {
    if (_isAnalyzing) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircularProgressIndicator(color: kColorPrimary),
        const SizedBox(height: 24.0),
        Text(context.l10n.surveyAnalyzingAi,
            style:
                GoogleFonts.inter(color: kColorSecondaryText, fontSize: 16.0))
      ]));
    }
    return _aiData == null
        ? Center(child: Text(context.l10n.noAnalysisData))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0), child: _buildAnalysisReport());
  }

  Widget _buildAnalysisReport() {
    if (_aiData == null || _aiData!['nutrition'] == null) return const SizedBox();
    
    final nutrition = _aiData!['nutrition'];
    final recommendations = List<String>.from(_aiData!['recommendations'] ?? []);
    final foodsToAvoid = List<String>.from(_aiData!['foodsToAvoid'] ?? []);
    
    double pVal = _parseSafeNumber(nutrition['protein']);
    double cVal = _parseSafeNumber(nutrition['carbs']);
    double fVal = _parseSafeNumber(nutrition['fat']);
    
    bool isDataEmpty = (pVal + cVal + fVal) == 0;
    if (isDataEmpty) {
      pVal = 30;
      cVal = 40;
      fVal = 30;
    }
    
    double totalVal = pVal + cVal + fVal;
    double pPercent = (pVal / totalVal) * 100;
    double cPercent = (cVal / totalVal) * 100;
    double fPercent = (fVal / totalVal) * 100;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildHeader(
          context.l10n.aiNutritionAnalysisTitle, context.l10n.analysisSubtitle),
      const SizedBox(height: 24.0),
      Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
              color: kColorPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Expanded(
                child: _buildStatItem("BMI", "${nutrition['bmi'] ?? 0}",
                    DomainLocalizer.tagOrOption(context, nutrition['bmiStatus']?.toString() ?? ""))),
            Expanded(
                child: _buildStatItem(
                    context.l10n.waterLabel, nutrition['water'] ?? "2L", context.l10n.perDaySuffix)),
            Expanded(
                child: _buildStatItem(
                    context.l10n.calories, "${nutrition['calories'] ?? 0}", context.l10n.kcalPerDay)),
          ])),
      const SizedBox(height: 24.0),
      _buildSectionTitle(context.l10n.macrosRatioTitle),
      SizedBox(
          height: 200,
          child: PieChart(PieChartData(
              sectionsSpace: 4,
              centerSpaceRadius: 50,
              startDegreeOffset: -90,
              sections: [
                PieChartSectionData(
                    color: kChartProtein,
                    value: pVal,
                    title: isDataEmpty ? 'Pro' : '${pPercent.round()}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                PieChartSectionData(
                    color: kChartCarbs,
                    value: cVal,
                    title: isDataEmpty ? 'Carb' : '${cPercent.round()}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                PieChartSectionData(
                    color: kChartFat,
                    value: fVal,
                    title: isDataEmpty ? 'Fat' : '${fPercent.round()}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))
              ]))),
      if (isDataEmpty)
        Center(
            child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(context.l10n.sampleMacrosNote,
                    style: GoogleFonts.inter(
                        color: Colors.grey,
                        fontSize: 12,
                        fontStyle: FontStyle.italic)))),
      const SizedBox(height: 16.0),
      _buildPieChartLegend(),
      const SizedBox(height: 32.0),
      _buildSectionTitle(context.l10n.expertAdviceTitle),
      Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
              color: kColorCard,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: kColorBorder)),
          child: Column(children: [
            _buildAnalysisItem(Icons.check_circle_outline, context.l10n.shouldDoLabel,
                recommendations, kColorPrimary)
          ])),
      const SizedBox(height: 16.0),
      if (foodsToAvoid.isNotEmpty)
        Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: kColorError.withValues(alpha: 0.3))),
            child: Column(children: [
              _buildAnalysisItem(Icons.warning_amber_rounded, context.l10n.shouldAvoidLabel,
                  foodsToAvoid, kColorError)
            ])),
      const SizedBox(height: 50),
    ]);
  }

  // --- HELPER WIDGETS ---
  Widget _buildStatItem(String label, String value, String sub) {
    return Column(children: [
      Text(label,
          style: GoogleFonts.inter(color: kColorSecondaryText, fontSize: 12)),
      const SizedBox(height: 4),
      Text(value,
          style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontWeight: FontWeight.bold,
              fontSize: 18)),
      if (sub.isNotEmpty)
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                    color: kColorSecondaryText, fontSize: 10)))
    ]);
  }

  Widget _buildPage_Done() {
    // Đếm số lượng món ăn đã lọc được từ backend
    final int recipeCount =
        (_aiData != null && _aiData!['filteredRecipes'] != null)
            ? (_aiData!['filteredRecipes'] as List).length
            : 0;

    return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.check_circle_outline_rounded,
              color: kColorPrimary, size: 80.0),
          const SizedBox(height: 24.0),
          Text(context.l10n.surveyDoneTitle,
              style: GoogleFonts.interTight(
                  color: kColorPrimaryText,
                  fontSize: 28.0,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16.0),
          Text(context.l10n.surveyDoneSubtitle,
              style: GoogleFonts.inter(
                  color: kColorSecondaryText, fontSize: 16.0)),
          const SizedBox(height: 20),
          
          // --- HIỂN THỊ KẾT QUẢ TÌM ĐƯỢC ---
          if (recipeCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: kColorPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: kColorPrimary.withValues(alpha: 0.3))
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.restaurant, color: kColorPrimary, size: 20),
                  const SizedBox(width: 8),
                  Text(context.l10n.foundRecipesForYou(recipeCount),
                      style: GoogleFonts.inter(
                          color: kColorPrimary, 
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ]));
  }

  Widget _buildHeader(String title, String subtitle, {bool isDark = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: GoogleFonts.interTight(
              color: kColorPrimaryText,
              fontSize: 28.0,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 8.0),
      Text(subtitle,
          style: GoogleFonts.inter(color: kColorSecondaryText, fontSize: 16.0))
    ]);
  }

  Widget _buildNumberSlider(
      {required double currentValue,
      required double minValue,
      required double maxValue,
      required String unit,
      required Function(double) onChanged}) {
    final int divisions = (maxValue - minValue).toInt() * 2;
    return Column(children: [
      Text('${currentValue.toStringAsFixed(1)} $unit',
          style: GoogleFonts.interTight(
              color: kColorPrimary,
              fontSize: 44.0,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 24.0),
      SliderTheme(
          data: SliderTheme.of(context).copyWith(
              activeTrackColor: kColorPrimary,
              inactiveTrackColor: kColorBorder,
              thumbColor: kColorCard,
              overlayColor: kColorPrimary.withValues(alpha: 0.2),
              trackHeight: 6.0,
              thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 12.0, elevation: 4)),
          child: Slider(
              value: currentValue,
              min: minValue,
              max: maxValue,
              divisions: divisions > 0 ? divisions : 1,
              label: currentValue.toStringAsFixed(1),
              onChanged: onChanged)),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${minValue.toInt()}',
            style: const TextStyle(color: kColorSecondaryText)),
        Text('${maxValue.toInt()}',
            style: const TextStyle(color: kColorSecondaryText))
      ])
    ]);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Text(title,
            style: GoogleFonts.interTight(
                color: kColorPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 16.0)));
  }

  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      required String hint,
      IconData? icon,
      TextInputType keyboardType = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: icon != null
                ? Icon(icon, color: kColorSecondaryText, size: 20)
                : null,
            filled: true,
            fillColor: kColorCard,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12.0))),
        validator: validator ??
            (value) => (value == null || value.isEmpty) ? context.l10n.requiredFieldMsg : null);
  }

  Widget _buildDropdownField(
      {required String label,
      required String hint,
      String? value,
      required List<String> items,
      String Function(String)? itemLabel,
      required void Function(String?)? onChanged}) {
    return DropdownButtonFormField<String>(
        initialValue: value,
        items: items
            .map((item) => DropdownMenuItem(
                value: item,
                child: Text(itemLabel != null ? itemLabel(item) : item)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            filled: true,
            fillColor: kColorCard,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12.0))),
        validator: (value) => value == null ? context.l10n.requiredFieldMsg : null);
  }

  Widget _buildRadioGroup(
      {required String label,
      required List<String> options,
      required String groupValue,
      required void Function(String?)? onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.inter(
              color: kColorSecondaryText,
              fontSize: 14.0,
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 8.0),
      Container(
          decoration: BoxDecoration(
              color: kColorCard,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: kColorBorder)),
          child: Column(
              children: options
                  .map((option) => RadioListTile<String>(
                      title: Text(DomainLocalizer.tagOrOption(context, option),
                          style: GoogleFonts.inter(fontSize: 14.0)),
                      value: option,
                      groupValue: groupValue,
                      onChanged: onChanged,
                      activeColor: kColorPrimary))
                  .toList()))
    ]);
  }

  Widget _buildChipGroup(List<String> options, List<String> selectedValues,
      Function(bool, String) onSelected) {
    return Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: options.map((option) {
          final isSelected = selectedValues.contains(option);
          return FilterChip(
              label: Text(DomainLocalizer.tagOrOption(context, option)),
              selected: isSelected,
              onSelected: (selected) => onSelected(selected, option),
              labelStyle: GoogleFonts.inter(
                  color: isSelected ? Colors.white : kColorPrimaryText,
                  fontWeight: FontWeight.w500),
              backgroundColor: kColorCard,
              selectedColor: kColorPrimary,
              showCheckmark: false,
              shape: StadiumBorder(
                  side: BorderSide(
                      color: isSelected ? kColorPrimary : kColorBorder)));
        }).toList());
  }

  Widget _buildPieChartLegend() {
    return const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Indicator(color: kChartProtein, text: 'Protein'),
          _Indicator(color: kChartCarbs, text: 'Carbs'),
          _Indicator(color: kChartFat, text: 'Fat')
        ]);
  }

  Widget _buildAnalysisItem(
      IconData icon, String title, List<String> items, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: color, size: 20.0),
        const SizedBox(width: 12.0),
        Text(title,
            style: GoogleFonts.inter(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
                color: kColorPrimaryText))
      ]),
      const SizedBox(height: 8.0),
      ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 32.0, bottom: 4.0),
          child: Text('• $item',
              style: GoogleFonts.inter(
                  fontSize: 14.0, color: kColorSecondaryText))))
    ]);
  }
}

class _Indicator extends StatelessWidget {
  final Color color;
  final String text;
  const _Indicator({required this.color, required this.text});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(text,
          style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: kColorSecondaryText))
    ]);
  }
}