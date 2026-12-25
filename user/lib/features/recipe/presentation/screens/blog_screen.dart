import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/utils/cooking_time_helper.dart';
import '../../../../core/utils/media_url_helper.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/cooking_timer_sheet.dart';
import '../../../../core/services/shopping_list_service.dart';
import 'cooking_mode_screen.dart';
import 'shopping_list_screen.dart';
import '../../../../core/services/util_service.dart';
import '../../../../core/services/recipe_service.dart';

// ... (Các hằng số màu sắc giữ nguyên) ...
const Color kColorBackground = Color(0xFFFFFBEB);
const Color kColorCard = Color(0xFFFFFFFF);
const Color kColorPrimary = Color(0xFF9A3412);
const Color kColorSecondaryText = Color(0xFF475569);
const Color kColorPrimaryText = Color(0xFF0F172A);
const Color kColorAlternate = Color(0xFFF2E6E2);
const Color kChartFat = Color(0xFFFBC02D);
const Color kChartCarbs = Color(0xFF0288D1);
const Color kColorProtein = Color(0xFFE64A19);

class BlogScreen extends StatefulWidget {
  final dynamic recipeData;
  final bool isOwner;
  final bool showSaveButton;

  const BlogScreen({
    super.key,
    required this.recipeData,
    this.isOwner = false,
    this.showSaveButton = true,
  });

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  // ... (Các biến state giữ nguyên) ...
  bool _isSaved = false;
  bool _isLoadingDetail = false;

  // Data fields (stored raw so locale switches re-format cleanly)
  String _name = '';
  dynamic _cookMinutes;
  dynamic _rawTimeText;
  String _calories = '';
  int _servingsCount = 2;
  String _description = '';
  String? _passedImageUrl;
  String _difficulty = 'Trung bình';
  String? _chefTips;

  // Tags strings
  String _strDietTags = '';
  String _strMealTimeTags = '';
  String _strRegionTags = '';
  String _strDishTypeTags = '';

  Map<String, dynamic> _nutritionData = {
    'calories': 0,
    'protein': 0.0,
    'carbs': 0.0,
    'fat': 0.0,
    'sugars': 0.0,
    'sodium': 0.0
  };

  List<Map<String, String>> _ingredients = [];
  List<String> _instructions = [];
  final Set<int> _checkedIngredients = {};

  // Controllers
  final ScrollController _scrollController = ScrollController();
  YoutubePlayerController? _youtubeController;
  VideoPlayerController? _videoPlayerController;
  bool _hasYoutubeVideo = false;
  bool _hasUploadedVideo = false;
  String? _uploadedVideoUrl;

  @override
  void initState() {
    super.initState();
    _parseData(widget.recipeData);

    if (widget.recipeData != null) {
      _isSaved = widget.recipeData['isSaved'] ??
          widget.recipeData['isFavorite'] ??
          false;

      final String? id = widget.recipeData['_id'] ?? widget.recipeData['id'];
      bool isDataIncomplete = _instructions.isEmpty || _ingredients.isEmpty;
      
      if (id != null && id.isNotEmpty && isDataIncomplete) {
        _fetchFullRecipeDetail(id);
      }
    }
  }

  Future<void> _fetchFullRecipeDetail(String id) async {
    if (!mounted) return;
    setState(() => _isLoadingDetail = true);

    try {
      final result = await RecipeService.getRecipeDetail(id);
      if (result['success'] == true && result['data'] != null) {
        if (mounted) {
          setState(() {
            _parseData(result['data']);
            if (result['data']['isSaved'] != null) {
              _isSaved = result['data']['isSaved'];
            }
          });
        }
      }
    } catch (e) {
      print("Lỗi tải chi tiết: $e");
    } finally {
      if (mounted) setState(() => _isLoadingDetail = false);
    }
  }

  Future<void> _handleToggleSave() async {
    String? id = widget.recipeData['_id'] ?? widget.recipeData['id'];
    
    if (id == null) {
       _showSnackBar(context.l10n.recipeNotSyncedError, isSuccess: false);
       return;
    }

    try {
      setState(() => _isSaved = !_isSaved);

      final result = await RecipeService.toggleSave(id);

      if (result['success'] == true) {
        bool serverStatus = result['isSaved'] ?? false;
        if (mounted) {
          setState(() => _isSaved = serverStatus);
          _showSnackBar(
              serverStatus ? context.l10n.savedToCollectionMsg : context.l10n.unsavedToast,
              isSuccess: serverStatus);
        }
      } else {
        if (mounted) {
          setState(() => _isSaved = !_isSaved);
          _showSnackBar(context.l10n.actionErrorMsg, isSuccess: false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaved = !_isSaved);
        _showSnackBar(context.l10n.connectionError, isSuccess: false);
      }
    }
  }

  // ... (Các hàm _showSnackBar, dispose, _safeParse, _parseTagsToString giữ nguyên) ...
  void _showSnackBar(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isSuccess ? kColorPrimary : kColorSecondaryText,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _youtubeController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  double _safeParse(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      if (value.isEmpty) return 0.0;
      String clean = value.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(clean) ?? 0.0;
    }
    return 0.0;
  }

  String _parseTagsToString(dynamic tags) {
    if (tags == null) return "";
    if (tags is String) return tags;
    if (tags is List) {
      if (tags.isEmpty) return "";
      return tags
          .map((t) {
            if (t is Map) return t['name'] ?? "";
            return t.toString();
          })
          .where((s) => s.toString().isNotEmpty)
          .join(", ");
    }
    return tags.toString();
  }

  void _parseData(dynamic data) {
    if (data == null) return;

    _name = (data['name'] ?? '').toString();
    _cookMinutes = data['cookTimeMinutes'];
    _rawTimeText = data['time'];
    _difficulty = data['difficulty'] ?? 'Trung bình';
    _servingsCount = int.tryParse(data['servings']?.toString() ?? '') ?? 2;
    _chefTips = data['chef_tips'];

    dynamic nut = data['nutritionAnalysis'] ?? data['macros'];
    _calories = "${nut?['calories'] ?? data['calories'] ?? 0}";

    if (nut != null && nut is Map) {
      _nutritionData = {
        'calories': nut['calories']?.toString() ?? _calories,
        'protein': _safeParse(nut['protein']),
        'carbs': _safeParse(nut['carbs']),
        'fat': _safeParse(nut['fat']),
        'sugars': _safeParse(nut['sugars']),
        'sodium': _safeParse(nut['sodium']),
      };
    }
    _strDietTags = _parseTagsToString(data['dietTags']);
    _strMealTimeTags = _parseTagsToString(data['mealTimeTags']);
    _strRegionTags = _parseTagsToString(data['regionTags']);
    _strDishTypeTags = _parseTagsToString(data['dishtypeTags']);
    _description = (data['description'] ?? '').toString().trim();

    // Fix ảnh
    String? inputImg = data['image'] ?? data['image_url'];
    if (inputImg != null && inputImg.isNotEmpty) {
      final resolved = MediaUrlHelper.resolve(inputImg, domain: RecipeService.domain);
      _passedImageUrl = resolved.isNotEmpty ? resolved : null;
    }                                                                                   

    String? rawVideo = data['video'];
    if (rawVideo == null || rawVideo.isEmpty) {
      if (data['videoUrl'] is String) rawVideo = data['videoUrl'];
    }

    if (rawVideo != null && rawVideo.isNotEmpty) {
      if (rawVideo.contains('youtube.com') || rawVideo.contains('youtu.be')) {
        String? videoId = YoutubePlayer.convertUrlToId(rawVideo);
        if (videoId != null) {
          if (_youtubeController == null) {
            _youtubeController = YoutubePlayerController(
              initialVideoId: videoId,
              flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
            );
          } else {
            _youtubeController!.load(videoId);
            _youtubeController!.pause();
          }
          _hasYoutubeVideo = true;
          _hasUploadedVideo = false;
        }
      } else {
        String finalUrl = rawVideo;
        if (!finalUrl.startsWith('http')) {
          String cleanPath =
              finalUrl.startsWith('/') ? finalUrl.substring(1) : finalUrl;
          finalUrl = '${RecipeService.domain}/$cleanPath';
        }

        if (_uploadedVideoUrl != finalUrl) {
          _uploadedVideoUrl = finalUrl;
          _videoPlayerController?.dispose();
          _videoPlayerController =
              VideoPlayerController.networkUrl(Uri.parse(_uploadedVideoUrl!))
                ..initialize().then((_) {
                  if (mounted) setState(() {});
                }).catchError((e) {});

          _hasUploadedVideo = true;
          _hasYoutubeVideo = false;
        }
      }
    }

    var rawIng = data['ingredients'] ?? data['all_ingredients'];
    if (rawIng is List && rawIng.isNotEmpty) {
      _ingredients = rawIng.map((item) {
            if (item is Map) {
              String name = (item['name'] ?? '').toString();
              dynamic qVal = item['quantity'];
              String qty = '';
              if (qVal != null) {
                double d = _safeParse(qVal.toString());
                if (d > 0) qty = (d % 1 == 0) ? d.toInt().toString() : d.toString();
              }
              String unit = (item['unit'] ?? '').toString();
              String amount = "";
              if (qty.isNotEmpty && qty != "0") amount += "$qty ";
              if (unit.isNotEmpty) amount += unit;
              return {
                "amount": amount.trim(),
                "qty": qty,
                "unit": unit,
                "name": name.trim()
              };
            } else {
              return {"amount": "", "qty": "", "unit": "", "name": item.toString()};
            }
          }).toList().cast<Map<String, String>>();
    } else {
      _ingredients = [];
    }

    var rawInst = data['steps'] ?? data['instructions'];
    if (rawInst is List && rawInst.isNotEmpty) {
      _instructions = rawInst.map((item) {
            if (item is Map) {
              return item['description']?.toString() ?? '';
            } else {
              return item.toString()
                  .replaceAll(RegExp(r'^(Bước|Step)\s*\d+[:.]?\s*|^\d+[:.]\s*', caseSensitive: false), '')
                  .trim();
            }
          }).where((s) => s.trim().isNotEmpty).toList().cast<String>();
    } else {
      _instructions = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorBackground,
      body: Stack(
        children: [
          _buildBackgroundImage(),
          _buildContentScrollable(context),
          _buildOverlayButtons(context),
          if (_isLoadingDetail)
            Positioned.fill(
              child: Container(
                color: Colors.black45,
                child: const Center(
                    child: CircularProgressIndicator(color: kColorPrimary)),
              ),
            )
        ],
      ),
      bottomNavigationBar: _instructions.isNotEmpty
          ? SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CookingModeScreen(
                          recipeTitle: _name.isNotEmpty ? _name : context.l10n.unnamedDish,
                          instructions: _instructions,
                          ingredients: _ingredients,
                          imageUrl: _passedImageUrl,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.soup_kitchen_rounded, size: 22),
                  label: Text(
                    context.l10n.startCookingNowBtn,
                    style: GoogleFonts.interTight(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kColorPrimary,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
  Widget _buildBackgroundImage() {
    if (_passedImageUrl != null && _passedImageUrl!.isNotEmpty) {
      return AppNetworkImage(
        imageUrl: _passedImageUrl,
        width: double.infinity,
        height: 400.0,
        fit: BoxFit.cover,
      );
    }
    return FutureBuilder<String>(
      future: ImageSearchHelperDetail.findImage(_name),
      builder: (context, snapshot) {
        final String displayUrl = (snapshot.hasData && snapshot.data!.isNotEmpty)
            ? snapshot.data!
            : "";
        return AppNetworkImage(
          imageUrl: displayUrl,
          width: double.infinity,
          height: 400.0,
          fit: BoxFit.cover,
        );
      },
    );
  }

  Widget _buildOverlayButtons(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (context, _) {
          final EdgeInsets safePadding = MediaQuery.paddingOf(context);
          final double topPadding = safePadding.top;
          final double headerHeight = topPadding + kToolbarHeight;
          final double offset =
              _scrollController.hasClients ? _scrollController.offset : 0.0;
          final double collapseEnd =
              (320.0 - headerHeight).clamp(1.0, double.infinity);
          final double collapseStart =
              (collapseEnd - 70.0).clamp(0.0, collapseEnd - 1.0);
          final double t =
              ((offset - collapseStart) / (collapseEnd - collapseStart))
                  .clamp(0.0, 1.0);
          final double titleOpacity =
              ((offset - (collapseEnd + 20.0)) / 50.0).clamp(0.0, 1.0);
          final bool isCollapsed = t > 0.5;

          final Widget headerBar = Listener(
            behavior: isCollapsed
                ? HitTestBehavior.opaque
                : HitTestBehavior.deferToChild,
            child: Container(
              height: headerHeight,
              padding: EdgeInsets.only(
                top: topPadding,
                left: safePadding.left + 16.0,
                right: safePadding.right + 16.0,
              ),
              decoration: BoxDecoration(
                color: kColorBackground.withValues(alpha: t),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08 * t),
                    width: 1.0,
                  ),
                ),
                boxShadow: isCollapsed
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05 * t),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  _buildCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    color: kColorPrimaryText,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Opacity(
                      opacity: titleOpacity,
                      child: Text(
                        _name.isNotEmpty ? _name : context.l10n.unnamedDish,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: kColorPrimaryText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (widget.isOwner) ...[
                    const SizedBox(width: 12),
                    _buildCircleButton(
                      icon: Icons.edit,
                      color: Colors.blue,
                      onPressed: () => ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(
                              content:
                                  Text(context.l10n.editFeatureUpdatingMsg))),
                    ),
                    const SizedBox(width: 8),
                    _buildCircleButton(
                      icon: Icons.delete,
                      color: Colors.red,
                      onPressed: _showDeleteConfirmDialog,
                    ),
                  ] else if (widget.showSaveButton) ...[
                    const SizedBox(width: 12),
                    _buildCircleButton(
                      icon: _isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: _isSaved ? kColorPrimary : kColorPrimaryText,
                      onPressed: _handleToggleSave,
                    ),
                  ],
                ],
              ),
            ),
          );

          return Stack(
            children: [
              headerBar,
              if (isCollapsed)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: AnnotatedRegion<SystemUiOverlayStyle>(
                      value: SystemUiOverlayStyle(
                        statusBarColor: Colors.transparent,
                        statusBarIconBrightness: Brightness.dark,
                        statusBarBrightness: Brightness.light,
                      ),
                      child: SizedBox.expand(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteRecipeQuestion),
        content: Text(context.l10n.cannotUndoWarning),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () async {
              await RecipeService.deleteRecipe(widget.recipeData['_id']);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) Navigator.pop(context, true);
            },
            child: Text(context.l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton(
      {required IconData icon,
      required Color color,
      required VoidCallback onPressed}) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)
          ]),
      child: IconButton(
          icon: Icon(icon, color: color, size: 24), onPressed: onPressed),
    );
  }

  Widget _buildContentScrollable(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        children: [
          const SizedBox(height: 320.0),
          Container(
            decoration: const BoxDecoration(
                color: kColorBackground,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5))
                ]),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                _buildRecipeInfo(),
                const SizedBox(height: 24),
                _buildTagsInfoSection(),
                const SizedBox(height: 16),
                _buildChefTipsSection(),
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.introSectionTitle,
                        style: GoogleFonts.inter(
                            color: kColorPrimaryText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: kColorCard,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10)
                          ]),
                      child: Text(
                          _description.isNotEmpty
                              ? _description
                              : context.l10n.defaultRecipeDesc,
                          style: GoogleFonts.inter(
                              color: kColorSecondaryText,
                              fontSize: 15,
                              height: 1.6)),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _buildVideoSection(),
                const SizedBox(height: 32),
                _buildIngredientsSection(),
                const SizedBox(height: 32),
                _buildInstructionsSection(),
                const SizedBox(height: 32),
                _buildNutritionSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagsInfoSection() {
    List<Widget> chips = [];
    if (_strMealTimeTags.isNotEmpty && _strMealTimeTags != "Chưa cập nhật")
      chips.add(_buildInfoChip(
          Icons.schedule,
          DomainLocalizer.commaSeparatedTags(context, _strMealTimeTags),
          Colors.purple));
    if (_strRegionTags.isNotEmpty && _strRegionTags != "Chưa cập nhật")
      chips.add(_buildInfoChip(
          Icons.public,
          DomainLocalizer.commaSeparatedTags(context, _strRegionTags),
          Colors.teal));
    if (_strDishTypeTags.isNotEmpty && _strDishTypeTags != "Chưa cập nhật")
      chips.add(_buildInfoChip(
          Icons.restaurant_menu,
          DomainLocalizer.commaSeparatedTags(context, _strDishTypeTags),
          Colors.deepOrange));
    if (_strDietTags.isNotEmpty && _strDietTags != "Chưa cập nhật")
      chips.add(_buildInfoChip(
          Icons.spa,
          DomainLocalizer.commaSeparatedTags(context, _strDietTags),
          kColorPrimary));

    Color difficultyColor = Colors.green;
    final lowerDiff = _difficulty.trim().toLowerCase();
    if (lowerDiff == 'trung bình' || lowerDiff == 'medium') difficultyColor = Colors.orange;
    if (lowerDiff == 'khó' || lowerDiff == 'hard') difficultyColor = Colors.red;
    chips.add(_buildInfoChip(
        Icons.signal_cellular_alt,
        context.l10n.difficultyValueLabel(DomainLocalizer.difficulty(context, _difficulty)),
        difficultyColor));

    if (chips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.classificationInfoTitle,
            style: GoogleFonts.inter(
                color: kColorPrimaryText,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: kColorCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ]),
          child: Wrap(spacing: 10, runSpacing: 10, children: chips),
        ),
      ],
    );
  }

  Widget _buildChefTipsSection() {
    if (_chefTips == null || _chefTips!.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.lightbulb, color: Colors.amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(context.l10n.chefTipsLabel(_chefTips!),
                  style: const TextStyle(
                      color: kColorSecondaryText, fontStyle: FontStyle.italic)))
        ])
      ]),
    );
  }

  Widget _buildVideoSection() {
    if (!_hasYoutubeVideo && !_hasUploadedVideo) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.videoGuideTitle,
          style: GoogleFonts.inter(
              color: kColorPrimaryText,
              fontSize: 20,
              fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      if (_hasYoutubeVideo && _youtubeController != null) ...[
        ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: YoutubePlayer(
                controller: _youtubeController!,
                showVideoProgressIndicator: true)),
      ] else if (_hasUploadedVideo &&
          _videoPlayerController != null &&
          _videoPlayerController!.value.isInitialized) ...[
        AspectRatio(
          aspectRatio: _videoPlayerController!.value.aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(alignment: Alignment.bottomCenter, children: [
              VideoPlayer(_videoPlayerController!),
              VideoProgressIndicator(_videoPlayerController!,
                  allowScrubbing: true),
              GestureDetector(
                onTap: () => setState(() =>
                    _videoPlayerController!.value.isPlaying
                        ? _videoPlayerController!.pause()
                        : _videoPlayerController!.play()),
                child: Center(
                    child: Icon(
                        _videoPlayerController!.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        size: 50,
                        color: Colors.white.withValues(alpha: 0.7))),
              )
            ]),
          ),
        ),
      ]
    ]);
  }

  Widget _buildRecipeInfo() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_name.isNotEmpty ? _name : context.l10n.unnamedDish,
          style: GoogleFonts.inter(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: kColorPrimaryText,
              height: 1.2)),
      const SizedBox(height: 12),
      Wrap(spacing: 10, runSpacing: 10, children: [
        _buildInfoChip(
            Icons.access_time_filled,
            DomainLocalizer.formatCookTime(context, _cookMinutes, _rawTimeText),
            Colors.blueAccent),
        _buildInfoChip(Icons.local_fire_department, '$_calories Kcal',
            Colors.orangeAccent),
        _buildInfoChip(Icons.people, context.l10n.servingsCount(_servingsCount), Colors.green),
      ])
    ]);
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.inter(
                color: kColorPrimaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        )
      ]),
    );
  }

  Widget _buildIngredientsSection() {
    if (_ingredients.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.ingredients,
            style: GoogleFonts.inter(
                color: kColorPrimaryText,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kColorCard,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(context.l10n.ingredientsUpdating,
              style: GoogleFonts.inter(color: kColorSecondaryText, fontSize: 14)),
        ),
      ]);
    }
    final bool allChecked =
        _checkedIngredients.length == _ingredients.length &&
            _ingredients.isNotEmpty;
    final double prepProgress = _ingredients.isNotEmpty
        ? _checkedIngredients.length / _ingredients.length
        : 0.0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(context.l10n.ingredients,
                  style: GoogleFonts.inter(
                      color: kColorPrimaryText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: kColorPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${_checkedIngredients.length}/${_ingredients.length}",
                  style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: context.l10n.addToShoppingListTooltip,
                icon: const Icon(Icons.add_shopping_cart,
                    color: kColorPrimary, size: 20),
                onPressed: () async {
                  final added = await ShoppingListService().addRecipeIngredients(
                      _name.isNotEmpty ? _name : context.l10n.unnamedDish,
                      _ingredients);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(added > 0
                            ? context.l10n.addedToShoppingListMsg(added)
                            : context.l10n.alreadyInShoppingListMsg),
                        action: SnackBarAction(
                          label: context.l10n.viewCartAction,
                          textColor: Colors.amber,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ShoppingListScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (allChecked) {
                      _checkedIngredients.clear();
                    } else {
                      _checkedIngredients.addAll(
                          List.generate(_ingredients.length, (i) => i));
                    }
                  });
                },
                child: Text(
                  allChecked ? context.l10n.deselectAll : context.l10n.selectAll,
                  style: GoogleFonts.inter(
                    color: kColorPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      if (_ingredients.isNotEmpty) ...[
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: prepProgress,
            backgroundColor: kColorAlternate,
            valueColor: const AlwaysStoppedAnimation<Color>(kColorPrimary),
            minHeight: 4,
          ),
        ),
      ],
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: kColorCard,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5))
            ]),
        child: Column(
          children: _ingredients.asMap().entries.map((entry) {
            final int index = entry.key;
            final item = entry.value;
            final isLast = index == _ingredients.length - 1;
            final isChecked = _checkedIngredients.contains(index);

            return InkWell(
              onTap: () {
                setState(() {
                  if (isChecked) {
                    _checkedIngredients.remove(index);
                  } else {
                    _checkedIngredients.add(index);
                  }
                });
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: EdgeInsets.only(bottom: isLast ? 0 : 6),
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(
                                color: kColorAlternate
                                    .withValues(alpha: 0.5)))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: Checkbox(
                        value: isChecked,
                        activeColor: kColorPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _checkedIngredients.add(index);
                            } else {
                              _checkedIngredients.remove(index);
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 1.4,
                            decoration: isChecked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isChecked
                                ? kColorSecondaryText
                                    .withValues(alpha: 0.6)
                                : kColorPrimaryText,
                          ),
                          children: [
                            if ((item['qty'] ?? '').isNotEmpty ||
                                (item['unit'] ?? '').isNotEmpty ||
                                (item['amount'] ?? '').isNotEmpty)
                              TextSpan(
                                text: ((item['qty'] ?? '').isNotEmpty || (item['unit'] ?? '').isNotEmpty)
                                    ? '${[
                                        if ((item['qty'] ?? '').isNotEmpty && item['qty'] != '0') item['qty']!,
                                        if ((item['unit'] ?? '').isNotEmpty) DomainLocalizer.unit(context, item['unit']),
                                      ].join(' ')} '
                                    : '${item['amount']} ',
                                style: TextStyle(
                                  color: isChecked
                                      ? kColorSecondaryText
                                          .withValues(alpha: 0.5)
                                      : kColorSecondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            TextSpan(
                              text: (item['name'] != null && item['name']!.isNotEmpty)
                                  ? item['name']!
                                  : context.l10n.ingredients,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isChecked
                                    ? kColorSecondaryText
                                        .withValues(alpha: 0.6)
                                    : kColorPrimaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ]);
  }

  Widget _buildInstructionsSection() {
    if (_instructions.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.directionsTitle,
            style: GoogleFonts.inter(
                color: kColorPrimaryText,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kColorCard,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(context.l10n.instructionsUpdating,
              style: GoogleFonts.inter(color: kColorSecondaryText, fontSize: 14)),
        ),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.directionsTitle,
          style: GoogleFonts.inter(
              color: kColorPrimaryText,
              fontSize: 20,
              fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      ..._instructions.asMap().entries.map((e) {
        final int? timerSeconds =
            CookingTimeHelper.extractDurationInSeconds(e.value);
        final String? timeLabel =
            CookingTimeHelper.extractTimeLabel(e.value);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: kColorPrimary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: kColorPrimary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4))
                    ]),
                child: Center(
                    child: Text("${e.key + 1}",
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)))),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: kColorCard,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.value,
                      style: GoogleFonts.inter(
                        color: kColorPrimaryText,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    if (timerSeconds != null) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => CookingTimerSheet.show(
                          context,
                          initialSeconds: timerSeconds,
                          title: context.l10n.stepTimeLabel(e.key + 1, timeLabel ?? ''),
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: kColorPrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: kColorPrimary.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.timer_outlined,
                                  color: kColorPrimary, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.setTimerLabel(timeLabel ?? ''),
                                style: GoogleFonts.inter(
                                  color: kColorPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.play_circle_outline,
                                  color: kColorPrimary, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ]),
        );
      }),
    ]);
  }

  Widget _buildNutritionSection() {
    double protein = _nutritionData['protein'] ?? 0.0;
    double carbs = _nutritionData['carbs'] ?? 0.0;
    double fat = _nutritionData['fat'] ?? 0.0;
    double sugars = _nutritionData['sugars'] ?? 0.0;
    double sodium = _nutritionData['sodium'] ?? 0.0;

    double totalMass = protein + carbs + fat;
    bool isDataEmpty = totalMass == 0;
    if (totalMass == 0) totalMass = 1;

    int getPercent(double value) => ((value / totalMass) * 100).round();
    bool showTitle(double value) => getPercent(value) >= 10;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.nutrition,
          style: GoogleFonts.inter(
              color: kColorPrimaryText,
              fontSize: 20,
              fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: kColorCard, borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Row(children: [
            SizedBox(
                height: 150,
                width: 150,
                child: Stack(alignment: Alignment.center, children: [
                  PieChart(PieChartData(
                      sectionsSpace: isDataEmpty ? 0 : 2,
                      centerSpaceRadius: 40,
                      startDegreeOffset: -90,
                      sections: isDataEmpty
                          ? [
                              PieChartSectionData(
                                  color: Colors.grey.withValues(alpha: 0.1),
                                  value: 1,
                                  title: '',
                                  radius: 30)
                            ]
                          : [
                              if (protein > 0)
                                PieChartSectionData(
                                    color: kColorProtein,
                                    value: protein,
                                    title: '${getPercent(protein)}%',
                                    showTitle: showTitle(protein),
                                    radius: 30,
                                    titleStyle: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              if (carbs > 0)
                                PieChartSectionData(
                                    color: kChartCarbs,
                                    value: carbs,
                                    title: '${getPercent(carbs)}%',
                                    showTitle: showTitle(carbs),
                                    radius: 30,
                                    titleStyle: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              if (fat > 0)
                                PieChartSectionData(
                                    color: kChartFat,
                                    value: fat,
                                    title: '${getPercent(fat)}%',
                                    showTitle: showTitle(fat),
                                    radius: 30,
                                    titleStyle: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                            ])),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_calories,
                        style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kColorPrimaryText)),
                    Text("Kcal",
                        style: GoogleFonts.inter(
                            fontSize: 12, color: kColorSecondaryText))
                  ])
                ])),
            const SizedBox(width: 20),
            Expanded(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  _Indicator(
                      color: kColorProtein,
                      text: isDataEmpty
                          ? 'Protein (0g)'
                          : 'Protein (${protein.toInt()}g - ${getPercent(protein)}%)'),
                  const SizedBox(height: 8),
                  _Indicator(
                      color: kChartCarbs,
                      text: isDataEmpty
                          ? 'Carbs (0g)'
                          : 'Carbs (${carbs.toInt()}g - ${getPercent(carbs)}%)'),
                  const SizedBox(height: 8),
                  _Indicator(
                      color: kChartFat,
                      text: isDataEmpty
                          ? 'Fat (0g)'
                          : 'Fat (${fat.toInt()}g - ${getPercent(fat)}%)'),
                ]))
          ]),
          const SizedBox(height: 20),
          const Divider(color: kColorAlternate),
          Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(context.l10n.otherNutritionDetails,
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          color: kColorPrimaryText,
                          fontWeight: FontWeight.bold)),
                  children: [
                    _buildDetailRow(context.l10n.sugarFullLabel, sugars, 'g'),
                    const SizedBox(height: 8),
                    _buildDetailRow(context.l10n.sodiumFullLabel, sodium, 'mg')
                  ])),
        ]),
      )
    ]);
  }

  Widget _buildDetailRow(String label, double value, String unit) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style:
                  GoogleFonts.inter(color: kColorSecondaryText, fontSize: 14)),
          Text('${value.toStringAsFixed(1)} $unit',
              style: GoogleFonts.inter(
                  color: kColorPrimaryText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14))
        ]));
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
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
      const SizedBox(width: 8),
      Expanded(
          child: Text(text,
              style: GoogleFonts.inter(fontSize: 14, color: kColorPrimaryText)))
    ]);
  }
}

class ImageSearchHelperDetail {
  static final Map<String, String> _cache = {};

  static Future<String> findImage(String query) async {
    if (_cache.containsKey(query)) return _cache[query]!;
    final String? serverImage = await UtilService.searchImage(query);
    if (serverImage != null && serverImage.isNotEmpty) {
      _cache[query] = serverImage;
      return serverImage;
    }
    return '';
  }
}