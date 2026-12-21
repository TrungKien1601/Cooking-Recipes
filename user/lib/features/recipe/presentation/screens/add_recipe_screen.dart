import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/recipe_service.dart';
import '../../../auth/presentation/screens/pro_paywall_screen.dart';
import '../widgets/ingredient_input_row.dart';
import '../widgets/recipe_nutrition_section.dart';

// --- MÀU SẮC ---
const Color kColorBackground = Color(0xFFFFFBEB);
const Color kColorAppBar = Color(0xFFFFFFFF);
const Color kColorCard = Color(0xFFFFFFFF);
const Color kColorBorder = Color(0xFFF2E6E2);
const Color kColorPrimary = Color(0xFF9A3412);
const Color kColorSecondary = Color(0xFF45B7D1);
const Color kColorError = Color(0xFFDC2626);
const Color kColorPrimaryText = Color(0xFF0F172A);
const Color kColorSecondaryText = Color(0xFF475569);

const Color kChartFat = Color(0xFFFBC02D);
const Color kChartCarbs = Color(0xFF0288D1);
const Color kColorProtein = Color(0xFFE64A19);

const List<String> kTimeOptions = [
  'Dưới 15 phút',
  '15-30 phút',
  '30-60 phút',
  'Trên 1 giờ'
];

final List<String> kServingsOptions =
    List.generate(12, (index) => '${index + 1} người');

class AddRecipeScreen extends StatefulWidget {
  final Map<String, dynamic>? existingRecipe;
  const AddRecipeScreen({super.key, this.existingRecipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _shortDescController;
  late TextEditingController _stepsController;
  late TextEditingController _videoUrlController;

  File? _selectedImage;
  File? _selectedVideo;

  // Data Tags
  List<dynamic> _apiMealTimeTags = [];
  List<dynamic> _apiDietTags = [];
  List<dynamic> _apiRegionTags = [];
  List<dynamic> _apiDishTypeTags = [];
  List<dynamic> _apiDifficultyTags = [];

  bool _isTagsLoading = true;

  final List<String> _selectedTags = [];

  String? _selectedTime;
  String? _selectedServings = "2 người";
  String? _selectedDifficulty = "Trung bình";

  final List<IngredientController> _ingredientRows = [];

  Map<String, dynamic>? _nutritionData;
  bool _isLoading = false;
  bool _isNutritionAnalyzed = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _shortDescController = TextEditingController();
    _stepsController = TextEditingController();
    _videoUrlController = TextEditingController();

    if (widget.existingRecipe != null) {
      _nameController.text = widget.existingRecipe!['name'] ?? '';
      _shortDescController.text = widget.existingRecipe!['description'] ?? '';
    }

    _addIngredientRow();
    _fetchTags();
  }

  Future<void> _fetchTags() async {
    final result = await RecipeService.getCreateOptions();
    if (mounted) {
      if (result['success'] == true) {
        setState(() {
          _apiMealTimeTags = result['data']['mealTimeTags'] ?? [];
          _apiDietTags = result['data']['dietTags'] ?? [];
          _apiRegionTags = result['data']['regionTags'] ?? [];
          _apiDishTypeTags = result['data']['dishtypeTags'] ?? [];
          _apiDifficultyTags = result['data']['difficultyTags'] ?? [];

          _isTagsLoading = false;
        });
      } else {
        setState(() => _isTagsLoading = false);
        _showSnackBar(
            context.l10n.loadTagsError(result['message']?.toString() ?? ''),
            isError: true);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortDescController.dispose();
    _stepsController.dispose();
    _videoUrlController.dispose();
    for (var row in _ingredientRows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _selectedImage = File(image.path));
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedVideo = File(video.path);
        _videoUrlController.clear();
      });
    }
  }

  void _removeVideo() {
    setState(() => _selectedVideo = null);
  }

  void _addIngredientRow() {
    setState(() {
      final controller = IngredientController();
      controller.addChangeListener(_resetNutritionStatus);
      _ingredientRows.add(controller);
      _isNutritionAnalyzed = false;
    });
  }

  void _removeIngredientRow(int index) {
    setState(() {
      _ingredientRows[index].dispose();
      _ingredientRows.removeAt(index);
      _isNutritionAnalyzed = false;
    });
  }

  void _resetNutritionStatus() {
    if (_isNutritionAnalyzed) {
      setState(() {
        _isNutritionAnalyzed = false;
        _nutritionData = null;
      });
    }
  }

  Future<void> _analyzeNutrition() async {
    // --- BƯỚC CHẶN 1: KIỂM TRA TỪNG DÒNG NGUYÊN LIỆU ---
    for (var row in _ingredientRows) {
      if (row.name.text.isNotEmpty && !row.isVerified) {
        _showSnackBar(context.l10n.selectValidIngredientError, isError: true);
        return;
      }
    }

    final ingredientsToSend = _ingredientRows
        .where((row) => row.name.text.isNotEmpty)
        .map((row) => row.toRecipePayload(includeWeight: true))
        .toList();

    if (ingredientsToSend.isEmpty) {
      _showSnackBar(context.l10n.addAtLeastOneIngredientError, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await RecipeService.analyzeIngredients(ingredientsToSend);
      if (result['success'] == true) {
        setState(() {
          _nutritionData = result['data'];
          _isNutritionAnalyzed = true;
        });
        _showSnackBar(context.l10n.nutritionAnalyzedSuccess, isError: false);
      } else {
        if (!mounted) return;
        if (await ProPaywallScreen.showIfQuotaExceeded(context, result)) return;
        _showSnackBar(context.l10n.analyzeFailedError(result['message']?.toString() ?? ''), isError: true);
      }
    } catch (e) {
      _showSnackBar(context.l10n.aiConnectionError(e.toString()), isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String? _findTagId(List<dynamic> sourceList, String nameToFind) {
    try {
      final tagObj = sourceList.firstWhere((t) => t['name'] == nameToFind);
      return tagObj['_id'];
    } catch (e) {
      return null;
    }
  }

  Future<void> _submitRecipe() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar(context.l10n.checkInputsError, isError: true);
      return;
    }

    // --- BƯỚC CHẶN 2: KIỂM TRA LÚC ĐĂNG BÀI ---
    for (var row in _ingredientRows) {
      if (row.name.text.isNotEmpty && !row.isVerified) {
        _showSnackBar(context.l10n.selectValidIngredientError, isError: true);
        return;
      }
    }

    if (_selectedImage == null) {
      _showSnackBar(context.l10n.selectDishImageError, isError: true);
      return;
    }
    if (!_isNutritionAnalyzed || _nutritionData == null) {
      _showSnackBar(context.l10n.analyzeNutritionBeforePostError,
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? finalVideoPath;
      if (_selectedVideo != null) {
        _showSnackBar(context.l10n.uploadingRecipeText, isError: false);
        finalVideoPath = await RecipeService.uploadVideo(_selectedVideo!);
        if (finalVideoPath == null) throw context.l10n.uploadVideoFailedError;
      } else if (_videoUrlController.text.isNotEmpty) {
        finalVideoPath = _videoUrlController.text;
      }

      List<String> mealTimeTagsToSend = [];
      List<String> dietTagsToSend = [];
      List<String> regionTagsToSend = [];
      List<String> dishtypeTagsToSend = [];

      final mealTimeNames =
          _apiMealTimeTags.map((e) => e['name'].toString()).toSet();
      final dietNames = _apiDietTags.map((e) => e['name'].toString()).toSet();
      final regionNames =
          _apiRegionTags.map((e) => e['name'].toString()).toSet();
      final dishtypeNames =
          _apiDishTypeTags.map((e) => e['name'].toString()).toSet();

      for (var tag in _selectedTags) {
        if (mealTimeNames.contains(tag)) {
          String? id = _findTagId(_apiMealTimeTags, tag);
          if (id != null) mealTimeTagsToSend.add(id);
        } else if (dietNames.contains(tag)) {
          String? id = _findTagId(_apiDietTags, tag);
          if (id != null) dietTagsToSend.add(id);
        } else if (regionNames.contains(tag)) {
          String? id = _findTagId(_apiRegionTags, tag);
          if (id != null) regionTagsToSend.add(id);
        } else if (dishtypeNames.contains(tag)) {
          String? id = _findTagId(_apiDishTypeTags, tag);
          if (id != null) dishtypeTagsToSend.add(id);
        }
      }

      final ingredients = _ingredientRows
          .map((row) => row.toRecipePayload(includeWeight: true))
          .toList();

      List<Map<String, String>> steps = _stepsController.text
          .split('\n')
          .where((s) => s.trim().isNotEmpty)
          .map((s) => {"description": s.trim()})
          .toList();

      int cookTime = 30;
      if (_selectedTime == 'Dưới 15 phút')
        cookTime = 15;
      else if (_selectedTime == '30-60 phút')
        cookTime = 60;
      else if (_selectedTime == 'Trên 1 giờ') cookTime = 90;

      int servings = int.tryParse(_selectedServings!.split(' ')[0]) ?? 2;

      final recipeData = {
        "name": _nameController.text,
        "description": _shortDescController.text.isNotEmpty
            ? _shortDescController.text
            : "Món ngon mỗi ngày",
        "servings": servings,
        "cookTimeMinutes": cookTime,
        "difficulty": _selectedDifficulty ?? "Trung bình",
        "video": finalVideoPath,
        "ingredients": ingredients,
        "steps": steps,
        "nutritionAnalysis": _nutritionData,
        "mealTimeTags": mealTimeTagsToSend,
        "dietTags": dietTagsToSend,
        "regionTags": regionTagsToSend,
        "dishtypeTags": dishtypeTagsToSend
      };

      final result =
          await RecipeService.createRecipe(recipeData, _selectedImage!);

      if (result['success'] == true) {
        _showSnackBar(context.l10n.createRecipeSuccess);
        Navigator.of(context).pop(true);
      } else {
        _showSnackBar(result['message'] ?? context.l10n.genericError, isError: true);
      }
    } catch (e) {
      _showSnackBar(context.l10n.errorPrefix(e.toString()), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? kColorError : kColorPrimary,
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final List<String> difficultyOptions = _apiDifficultyTags.isNotEmpty
        ? _apiDifficultyTags.map((e) => e['name'].toString()).toList()
        : ['Dễ', 'Trung bình', 'Khó'];

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: kColorBackground,
        appBar: AppBar(
          backgroundColor: kColorAppBar,
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_rounded, color: kColorPrimaryText),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(context.l10n.createRecipeTitle,
              style: GoogleFonts.inter(
                  color: kColorPrimaryText, fontWeight: FontWeight.bold)),
        ),
        body: Stack(
          children: [
            Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImagePicker(),
                    const SizedBox(height: 20),
                    _buildTextField(
                        controller: _nameController,
                        label: context.l10n.dishNameLabel,
                        hint: context.l10n.dishNameHint),
                    const SizedBox(height: 12),
                    _buildTextField(
                        controller: _shortDescController,
                        label: context.l10n.shortDescLabel,
                        hint: context.l10n.shortDescHint,
                        minLines: 2,
                        maxLines: 3,
                        textInputAction: TextInputAction.done),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            label: context.l10n.servings,
                            value: _selectedServings,
                            items: kServingsOptions,
                            itemLabel: (v) => DomainLocalizer.servingsLabel(context, v),
                            onChanged: (v) =>
                                setState(() => _selectedServings = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownField(
                            label: context.l10n.timeFieldLabel,
                            value: _selectedTime,
                            items: kTimeOptions,
                            itemLabel: (v) => DomainLocalizer.tagOrOption(context, v),
                            onChanged: (v) => setState(() => _selectedTime = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField(
                      label: context.l10n.difficultyLabel,
                      value: _selectedDifficulty,
                      items: difficultyOptions,
                      itemLabel: (v) => DomainLocalizer.difficulty(context, v),
                      onChanged: (v) => setState(() => _selectedDifficulty = v),
                    ),
                    const SizedBox(height: 20),
                    _buildSectionTitle(context.l10n.tagsCategoryTitle),
                    _buildDynamicCategorySection(),
                    const SizedBox(height: 20),
                    _buildSectionTitle(context.l10n.ingredients),
                    _buildIngredientList(),
                    TextButton.icon(
                      icon: const Icon(Icons.add, color: kColorPrimary),
                      label: Text(context.l10n.addRowBtn,
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: kColorPrimary)),
                      onPressed: _addIngredientRow,
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _stepsController,
                      label: context.l10n.stepsMethodLabel,
                      hint: context.l10n.stepsHint,
                      minLines: 4,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                    ),
                    const SizedBox(height: 20),
                    _buildSectionTitle(context.l10n.tutorialVideoLabel),
                    _buildVideoSelectionSection(),
                    const SizedBox(height: 20),
                    _buildNutritionSection(),
                    const SizedBox(height: 30),
                    _buildActionButtons(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              Container(
                color: Colors.white.withValues(alpha: 0.5),
                child: const Center(
                    child: CircularProgressIndicator(color: kColorPrimary)),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSelectionSection() {
    return Column(
      children: [
        _buildVideoPicker(),
        const SizedBox(height: 12),
        Center(
            child: Text(context.l10n.orSeparator,
                style: const TextStyle(color: kColorSecondaryText, fontSize: 12))),
        const SizedBox(height: 12),
        TextFormField(
          controller: _videoUrlController,
          keyboardType: TextInputType.url,
          onChanged: (value) {
            if (value.isNotEmpty && _selectedVideo != null) {
              setState(() => _selectedVideo = null);
            }
          },
          decoration: InputDecoration(
            labelText: context.l10n.youtubeTiktokLinkLabel,
            hintText: 'https://youtube.com/...',
            filled: true,
            fillColor: kColorCard,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            enabled: _selectedVideo == null,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kColorBorder)),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return InkWell(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
            color: kColorCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kColorBorder, width: 2),
            image: _selectedImage != null
                ? DecorationImage(
                    image: FileImage(_selectedImage!), fit: BoxFit.cover)
                : null),
        child: _selectedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined,
                      color: kColorSecondaryText, size: 48),
                  Text(context.l10n.tapSelectCoverImage,
                      style: GoogleFonts.inter(color: kColorSecondaryText)),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildVideoPicker() {
    return InkWell(
      onTap: _pickVideo,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kColorCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kColorBorder, width: 1),
          boxShadow: _selectedVideo != null
              ? [
                  BoxShadow(
                      color: kColorPrimary.withValues(alpha: 0.1),
                      blurRadius: 4,
                      spreadRadius: 2)
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _selectedVideo != null
                    ? kColorPrimary.withValues(alpha: 0.1)
                    : kColorBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _selectedVideo != null
                    ? Icons.videocam
                    : Icons.video_library_outlined,
                color: _selectedVideo != null
                    ? kColorPrimary
                    : kColorSecondaryText,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedVideo != null
                        ? context.l10n.videoSelectedFromDevice
                        : context.l10n.uploadVideoFromGallery,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: kColorPrimaryText,
                        fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedVideo != null
                        ? _selectedVideo!.path.split('/').last
                        : context.l10n.tapSelectVideoReplaceYoutube,
                    style: GoogleFonts.inter(
                        color: kColorSecondaryText, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (_selectedVideo != null)
              IconButton(
                icon: const Icon(Icons.close, color: kColorError),
                onPressed: _removeVideo,
              )
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicCategorySection() {
    if (_isTagsLoading) {
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(8.0),
        child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2)),
      ));
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kColorCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kColorBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_apiMealTimeTags.isNotEmpty) ...[
            Text(context.l10n.mealSectionLabel,
                style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _apiMealTimeTags.map((tagObj) {
                final tagName = tagObj['name'];
                final isSelected = _selectedTags.contains(tagName);
                return FilterChip(
                  label: Text(DomainLocalizer.tagOrOption(context, tagName.toString())),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedTags.add(tagName);
                      else
                        _selectedTags.remove(tagName);
                    });
                  },
                  selectedColor: kColorPrimary,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : kColorPrimaryText),
                  backgroundColor: kColorBackground,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (_apiDietTags.isNotEmpty) ...[
            Text(context.l10n.dietSectionLabel,
                style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _apiDietTags.map((tagObj) {
                final tagName = tagObj['name'];
                final isSelected = _selectedTags.contains(tagName);
                return FilterChip(
                  label: Text(DomainLocalizer.tagOrOption(context, tagName.toString())),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedTags.add(tagName);
                      else
                        _selectedTags.remove(tagName);
                    });
                  },
                  selectedColor: kColorPrimary,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : kColorPrimaryText),
                  backgroundColor: kColorBackground,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (_apiRegionTags.isNotEmpty) ...[
            Text(context.l10n.cuisineRegionLabel,
                style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _apiRegionTags.map((tagObj) {
                final tagName = tagObj['name'];
                final isSelected = _selectedTags.contains(tagName);
                return FilterChip(
                  label: Text(DomainLocalizer.tagOrOption(context, tagName.toString())),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedTags.add(tagName);
                      else
                        _selectedTags.remove(tagName);
                    });
                  },
                  selectedColor: kColorPrimary,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : kColorPrimaryText),
                  backgroundColor: kColorBackground,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (_apiDishTypeTags.isNotEmpty) ...[
            Text(context.l10n.cookingMethodLabel,
                style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _apiDishTypeTags.map((tagObj) {
                final tagName = tagObj['name'];
                final isSelected = _selectedTags.contains(tagName);
                return FilterChip(
                  label: Text(DomainLocalizer.tagOrOption(context, tagName.toString())),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedTags.add(tagName);
                      else
                        _selectedTags.remove(tagName);
                    });
                  },
                  selectedColor: kColorPrimary,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : kColorPrimaryText),
                  backgroundColor: kColorBackground,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _ingredientRows.length,
      itemBuilder: (context, index) {
        final row = _ingredientRows[index];
        return IngredientInputRow(
          key: ObjectKey(row),
          controller: row,
          canDelete: _ingredientRows.length > 1,
          showWeightField: true,
          showVerificationError: true,
          onChanged: () {
            setState(() {});
            _resetNutritionStatus();
          },
          onUnitChanged: (String? newValue) {
            if (newValue != null) {
              setState(() => row.unit = newValue);
              _resetNutritionStatus();
            }
          },
          onDelete: () => _removeIngredientRow(index),
        );
      },
    );
  }

  Widget _buildNutritionSection() {
    final int servings = int.tryParse(_selectedServings?.split(' ')[0] ?? '1') ?? 1;
    return RecipeNutritionSection(
      nutritionData: _nutritionData,
      isNutritionAnalyzed: _isNutritionAnalyzed,
      servings: servings,
      onAnalyzePressed: _analyzeNutrition,
    );
  }
  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      required String hint,
      TextInputType keyboardType = TextInputType.text,
      int? minLines = 1,
      int? maxLines = 1,
      TextInputAction? textInputAction,
      Function(String)? onChanged}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      textInputAction: textInputAction,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: kColorCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kColorBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kColorBorder)),
      ),
      validator: (val) =>
          (val == null || val.isEmpty) ? context.l10n.requiredFieldMsg : null,
    );
  }

  Widget _buildDropdownField(
      {required String label,
      required List<String> items,
      required String? value,
      String Function(String)? itemLabel,
      required Function(String?) onChanged}) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: items.contains(value) ? value : null,
      decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: kColorCard,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kColorBorder))),
      items: items
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text(itemLabel != null ? itemLabel(e) : e,
                    style: const TextStyle(fontSize: 14)),
              ))
          .toList(),
      selectedItemBuilder: (BuildContext context) {
        return items.map((String e) {
          return Text(
            itemLabel != null ? itemLabel(e) : e,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          );
        }).toList();
      },
      onChanged: onChanged,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: GoogleFonts.inter(
              color: kColorSecondaryText, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 50),
                side: const BorderSide(color: kColorError)),
            child: Text(context.l10n.cancel, style: const TextStyle(color: kColorError)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _submitRecipe,
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 50), backgroundColor: kColorPrimary),
            child: Text(context.l10n.publishRecipeBtn,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
