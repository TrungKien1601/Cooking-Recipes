import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/app_network_image.dart';

// --- THEME CONSTANTS ---
const Color kPrimaryBackground = Color(0xFFF4F7F5);
const Color kPrimaryColor = Color(0xFF9A3412);
const Color kSecondaryBackground = Colors.white;
const Color kPrimaryText = Color(0xFF0F172A);
const Color kSecondaryText = Color(0xFF475569);
const Color kErrorColor = Color(0xFFDC2626);
const Color kAlternateBorder = Color(0xFFF2E6E2);
const Color kInputFillColor = Color(0xFFF8F2F0);

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // Controllers
  late TextEditingController _phoneController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _nameController;

  String? _selectedGoal;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isDataChanged = false;

  // Image Picking
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> _goalOptions = [
    "Giảm cân",
    "Tăng cơ",
    "Tăng cân lành mạnh",
    "Duy trì vóc dáng",
    "Cải thiện tiêu hóa",
    "Tăng cường hệ miễn dịch",
    "Đẹp da & Chống lão hóa",
    "Tăng cường năng lượng",
    "Cải thiện giấc ngủ",
    "Thanh lọc cơ thể (Detox)"
  ];

  Map<String, dynamic> _userData = {
    'uid': '',
    'email': '',
    'username': '',
    'image': '',
    'phone': '',
    'gender': '',
    'age': '',
    'height': '',
    'weight': '',
    'goal': null,
    'healthConditions': '',
    'diets': '',
    'habits': '',
    'exclusions': '',
    'nutritionTargets': null,
    'ai_recommendations': '',
    'ai_foods_to_avoid': '',
  };

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _nameController = TextEditingController();

    _heightController.addListener(() => setState(() {}));
    _weightController.addListener(() => setState(() {}));

    _fetchUserProfile();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _listToString(dynamic list) {
    if (list is List) {
      if (list.isEmpty) return '';
      bool isLongText = list.any((e) => e.toString().length > 25);
      if (isLongText) return list.map((e) => "• $e").join('\n');
      return list.join(', ');
    }
    return list?.toString() ?? '';
  }

  Future<void> _fetchUserProfile() async {
    await _loadFromCache();
    final profileData = await _authService.getUserProfile();

    if (mounted) {
      if (profileData != null) {
        _populateDataToUI(profileData);
        _saveToLocalCache(profileData);
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    String? cachedData = prefs.getString('user_data');
    if (cachedData != null) {
      try {
        _populateDataToUI(jsonDecode(cachedData));
      } catch (e) {
        debugPrint("Lỗi parse cache: $e");
      }
    }
  }

  Future<void> _saveToLocalCache(Map<String, dynamic> newData) async {
    final prefs = await SharedPreferences.getInstance();
    String? currentCache = prefs.getString('user_data');
    Map<String, dynamic> mergedData = {};
    if (currentCache != null) mergedData = jsonDecode(currentCache);
    mergedData.addAll(newData);
    await prefs.setString('user_data', jsonEncode(mergedData));
  }

  void _populateDataToUI(Map<String, dynamic> data) {
    try {
      setState(() {
        _userData = {
          'uid': data['uid'] ?? data['_id'] ?? 'N/A',
          'email': data['email'] ?? '',
          'username': data['username'] ?? '',
          'image': data['image'] ?? '',
          'phone': data['phone'] ?? '',
          'gender': data['gender'] ?? '',
          'age': data['age']?.toString() ?? '',
          'height': (data['height'] is Map)
              ? (data['height']['value']?.toString() ?? '')
              : (data['height']?.toString() ?? ''),
          'weight': (data['weight'] is Map)
              ? (data['weight']['value']?.toString() ?? '')
              : (data['weight']?.toString() ?? ''),
          'healthConditions': _listToString(data['healthConditions']),
          'exclusions': (data['exclusions'] is List)
              ? (data['exclusions'] as List).join(', ')
              : _listToString(data['allergies']),
          'goal': data['goal'],
          'diets': data['diets'] ?? data['dietPreference'] ?? '',
          'habits': data['habits'] ?? [],
          'nutritionTargets': data['nutritionTargets'],
          'ai_recommendations': _listToString(data['ai_recommendations']),
          'ai_foods_to_avoid': _listToString(data['ai_foods_to_avoid']),
        };

        _phoneController.text = _userData['phone'];
        _heightController.text = _userData['height'];
        _weightController.text = _userData['weight'];
        _nameController.text = _userData['username'];

        String? serverGoal = _userData['goal'];
        if (serverGoal != null && serverGoal.isNotEmpty) {
          if (!_goalOptions.contains(serverGoal)) _goalOptions.add(serverGoal);
          _selectedGoal = serverGoal;
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint("❌ Lỗi Crash khi map dữ liệu lên UI: $e");
      setState(() => _isLoading = false);
    }
  }

  String _getProfileImageUrl() {
    String? serverImage = _userData['image'];
    if (serverImage == null ||
        serverImage.isEmpty ||
        serverImage.contains('default')) {
      return '';
    }
    if (serverImage.startsWith('http')) return serverImage;

    String baseUrl = _authService.baseUrl;
    String path =
        serverImage.startsWith('/') ? serverImage.substring(1) : serverImage;
    return "$baseUrl/$path?t=${DateTime.now().millisecondsSinceEpoch}";
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.photo_library, color: kPrimaryColor),
                  ),
                  title: Text(context.l10n.chooseFromGallery,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    _pickAndUploadImage(ImageSource.gallery);
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.blue),
                  ),
                  title: Text(context.l10n.takePhotoCamera,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    _pickAndUploadImage(ImageSource.camera);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: source, imageQuality: 70);
      if (pickedFile == null) return;

      File file = File(pickedFile.path);
      setState(() {
        _imageFile = file;
        _isLoading = true;
      });

      String? serverPath = await _authService.uploadAvatar(file);

      if (!mounted) return;

      if (serverPath != null) {
        bool success = await _authService.updateUserProfile({
          'image': serverPath,
          'username': _userData['username'],
        });

        if (success) {
          setState(() {
            _userData['image'] = serverPath;
            _isLoading = false;
            _isDataChanged = true;
          });
          _saveToLocalCache({'image': serverPath});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.avatarUpdateSuccess),
              backgroundColor: kPrimaryColor,
            ),
          );
        } else {
          setState(() => _isLoading = false);
          _showError(context.l10n.avatarUpdateError);
        }
      } else {
        setState(() => _isLoading = false);
        _showError(context.l10n.avatarUploadError);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("Lỗi ảnh: $e");
    }
  }

  Future<void> _saveProfileChanges() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSaving = true);

    try {
      double? heightVal = double.tryParse(_heightController.text);
      double? weightVal = double.tryParse(_weightController.text);
      int? ageVal = int.tryParse(_userData['age'].toString());

      bool success = await _authService.updateUserProfile({
        'username': _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : _userData['username'],
        'phone': _phoneController.text.trim(),
        'height': heightVal,
        'weight': weightVal,
        'goal': _selectedGoal,
        'gender': _userData['gender'],
        'age': ageVal,
        'image': _userData['image'],
        'nutritionTargets': _userData['nutritionTargets'],
      });

      if (!mounted) return;
      setState(() => _isSaving = false);

      if (success) {
        setState(() {
          _isDataChanged = true;
          _userData['username'] = _nameController.text.trim();
        });
        await _saveToLocalCache({
          'username': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'height': heightVal,
          'weight': weightVal,
          'goal': _selectedGoal,
          'image': _userData['image']
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(context.l10n.profileUpdateSuccess),
              ],
            ),
            backgroundColor: kPrimaryColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _showError(context.l10n.profileUpdateError);
      }
    } catch (e) {
      if (mounted) setState(() => _isSaving = false);
      _showError(context.l10n.connectionErrorDetail(e.toString()));
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: kErrorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --- BMI CALCULATOR ---
  double? get _calculatedBmi {
    final h = double.tryParse(_heightController.text);
    final w = double.tryParse(_weightController.text);
    if (h == null || w == null || h <= 0 || w <= 0) return null;
    final hMeters = h / 100.0;
    return w / (hMeters * hMeters);
  }

  String _getBmiCategory(BuildContext context) {
    return DomainLocalizer.bmiFromValue(context, _calculatedBmi);
  }

  Color get _bmiColor {
    final bmi = _calculatedBmi;
    if (bmi == null) return Colors.grey;
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 24.9) return const Color(0xFF059669);
    if (bmi < 29.9) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_isDataChanged);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: kPrimaryBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryText, size: 20),
              onPressed: () => Navigator.of(context).pop(_isDataChanged),
            ),
            title: Text(
              context.l10n.personalProfileTitle,
              style: GoogleFonts.interTight(
                color: kPrimaryText,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: kPrimaryColor))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileHeroCard(),
                          const SizedBox(height: 20),

                          _buildSectionTitle(context.l10n.bodyStatsSection, Icons.accessibility_new_rounded),
                          const SizedBox(height: 10),
                          _buildHealthStatCards(),
                          const SizedBox(height: 16),
                          _buildGoalCard(),
                          const SizedBox(height: 20),

                          _buildSectionTitle(context.l10n.contactInfoSection, Icons.badge_outlined),
                          const SizedBox(height: 10),
                          _buildContactCard(),
                          const SizedBox(height: 20),

                          if (_userData['healthConditions'].isNotEmpty ||
                              _userData['exclusions'].isNotEmpty ||
                              _userData['ai_recommendations'].isNotEmpty) ...[
                            _buildSectionTitle(context.l10n.aiNutritionNotesSection, Icons.auto_awesome),
                            const SizedBox(height: 10),
                            _buildDietaryAndAiCard(),
                            const SizedBox(height: 24),
                          ],

                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
          bottomNavigationBar: _isLoading
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfileChanges,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        _isSaving ? context.l10n.savingLabel : context.l10n.saveProfileChanges,
                        style: GoogleFonts.interTight(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: kPrimaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.interTight(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kPrimaryText,
          ),
        ),
      ],
    );
  }

  // --- HERO AVATAR CARD ---
  Widget _buildProfileHeroCard() {
    final imgUrl = _getProfileImageUrl();
    final name = _nameController.text.isNotEmpty
        ? _nameController.text
        : (_userData['username'] ?? 'Chef');
    final email = _userData['email'] ?? '';
    final age = _userData['age']?.toString() ?? '';
    final gender = _userData['gender']?.toString() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: kPrimaryColor.withValues(alpha: 0.3),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryColor.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : AppNetworkImage(
                            imageUrl: imgUrl,
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                            fallbackIcon: Icons.person_rounded,
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _showImagePickerOptions,
                    child: Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: kPrimaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: GoogleFonts.interTight(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kPrimaryText,
            ),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              email,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: kSecondaryText,
              ),
            ),
          ],
          if (age.isNotEmpty || gender.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (gender.isNotEmpty)
                  _buildTagBadge(_formatGenderBadge(context, gender)),
                if (gender.isNotEmpty && age.isNotEmpty)
                  const SizedBox(width: 8),
                if (age.isNotEmpty)
                  _buildTagBadge(context.l10n.ageYears(age)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTagBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: kPrimaryColor,
        ),
      ),
    );
  }

  // --- 3 STAT CARDS: HEIGHT, WEIGHT, BMI ---
  Widget _buildHealthStatCards() {
    final bmi = _calculatedBmi;

    return Row(
      children: [
        // Chiều cao
        Expanded(
          child: _buildMetricCard(
            title: context.l10n.heightLabel,
            valueText: _heightController.text.isNotEmpty ? "${_heightController.text} cm" : "--",
            icon: Icons.height_rounded,
            iconColor: Colors.blueAccent,
            child: TextFormField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.interTight(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kPrimaryText,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: "cm",
                suffixText: "cm",
                suffixStyle: GoogleFonts.inter(fontSize: 12, color: kSecondaryText),
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kAlternateBorder),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Cân nặng
        Expanded(
          child: _buildMetricCard(
            title: context.l10n.weightLabel,
            valueText: _weightController.text.isNotEmpty ? "${_weightController.text} kg" : "--",
            icon: Icons.monitor_weight_outlined,
            iconColor: Colors.orangeAccent,
            child: TextFormField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.interTight(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kPrimaryText,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: "kg",
                suffixText: "kg",
                suffixStyle: GoogleFonts.inter(fontSize: 12, color: kSecondaryText),
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kAlternateBorder),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // BMI Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _bmiColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.speed_rounded, size: 16, color: _bmiColor),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        context.l10n.bmiLabel,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 12, color: kSecondaryText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  bmi != null ? bmi.toStringAsFixed(1) : "--",
                  style: GoogleFonts.interTight(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _bmiColor,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _bmiColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getBmiCategory(context),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _bmiColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String valueText,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 12, color: kSecondaryText),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  // --- GOAL SELECTION CARD ---
  Widget _buildGoalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: kPrimaryColor, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.healthFitnessGoalLabel,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _goalOptions.contains(_selectedGoal) ? _selectedGoal : null,
            items: _goalOptions
                .map((g) => DropdownMenuItem(
                      value: g,
                      child: Text(
                        DomainLocalizer.tagOrOption(context, g),
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _selectedGoal = val),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: kInputFillColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kAlternateBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kAlternateBorder),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- CONTACT CARD ---
  Widget _buildContactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Tên hiển thị
          TextFormField(
            controller: _nameController,
            decoration: _buildInputDeco(context.l10n.fullNameLabel, Icons.person_outline),
            style: GoogleFonts.inter(color: kPrimaryText, fontSize: 14),
          ),
          const SizedBox(height: 12),

          // Số điện thoại
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: _buildInputDeco(context.l10n.phoneLabel, Icons.phone_outlined),
            style: GoogleFonts.inter(color: kPrimaryText, fontSize: 14),
          ),
          const SizedBox(height: 12),

          // Email (read-only)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: kInputFillColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kAlternateBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.email_outlined, color: kSecondaryText, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.loginEmailLabel,
                        style: GoogleFonts.inter(fontSize: 11, color: kSecondaryText),
                      ),
                      Text(
                        _userData['email']?.toString().isNotEmpty == true
                            ? _userData['email']
                            : 'N/A',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: kPrimaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.lock_outline, color: Colors.grey, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.inter(color: kSecondaryText, fontSize: 13),
      prefixIcon: Icon(icon, color: kPrimaryColor, size: 20),
      filled: true,
      fillColor: kInputFillColor,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAlternateBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAlternateBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
      ),
    );
  }

  // --- DIETARY & AI CARD ---
  Widget _buildDietaryAndAiCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_userData['healthConditions'].isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.health_and_safety_outlined,
              iconColor: Colors.redAccent,
              title: context.l10n.healthConditionLabel,
              content: DomainLocalizer.multilineOrCommaList(context, _userData['healthConditions']),
            ),
            const Divider(height: 20, color: kAlternateBorder),
          ],
          if (_userData['exclusions'].isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.no_food_outlined,
              iconColor: Colors.orange,
              title: context.l10n.allergiesAvoidLabel,
              content: DomainLocalizer.multilineOrCommaList(context, _userData['exclusions']),
            ),
            const Divider(height: 20, color: kAlternateBorder),
          ],
          if (_userData['ai_recommendations'].isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.tips_and_updates_outlined,
              iconColor: kPrimaryColor,
              title: context.l10n.aiPersonalizedAdviceLabel,
              content: _userData['ai_recommendations'],
              isHighlight: true,
            ),
          ],
        ],
      ),
    );
  }

  String _formatGenderBadge(BuildContext context, String rawGender) {
    final lower = rawGender.trim().toLowerCase();
    final label = DomainLocalizer.gender(context, rawGender);
    if (lower == 'male' || lower == 'nam') return '$label ♂';
    if (lower == 'female' || lower == 'nữ') return '$label ♀';
    return label;
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
    bool isHighlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kSecondaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.4,
                  color: kPrimaryText,
                  fontWeight: isHighlight ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
