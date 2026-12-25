import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
// --- IMPORTS ---
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/utils/media_url_helper.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/recipe_service.dart';
import '../../../../core/services/util_service.dart';

// Screens
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../recipe/presentation/screens/add_recipe_screen.dart';
import '../../../recipe/presentation/screens/markdown_recipe_screen.dart';
import '../../../recipe/presentation/screens/my_recipes_screen.dart';
import '../../../recipe/presentation/screens/blog_screen.dart';
import '../../../recipe/presentation/screens/shopping_list_screen.dart';
import '../../../scan/presentation/screens/pantry_screen.dart';
import 'settings_screen.dart';
import 'filter_screen.dart';
import 'notifications_screen.dart';
import 'aboutus_screen.dart';
import 'contactus_screen.dart';

class HomePage extends StatefulWidget {
  // Biến nhận dữ liệu từ Survey (Giữ nguyên logic này để app mượt)
  final List<dynamic>? initialRecipes;
  final Map<String, dynamic>? nutritionData;
  final List<String>? suggestedMeals;

  const HomePage({
    super.key, 
    this.suggestedMeals,
    this.initialRecipes,
    this.nutritionData
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // --- CONTROLLERS ---
  late TextEditingController _searchController;
  late PageController _pageController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // --- SETTINGS ---
  final String baseUrl = RecipeService.domain;
  final AuthService _authService = AuthService();

  // --- STATE DATA ---
  String _currentAvatar = "";
  String _currentName = "Chef";
  int _selectedIndex = 0;
  int _activeAiSlide = 0;

  List<dynamic> _aiRecommendations = [];
  List<dynamic> _allRecipes = [];
  final Map<String, Future<String?>> _aiImageFutures = {};

  bool _isLoadingInitial = true;
  bool _hasUnreadNotifications = false;
  String _searchQuery = "";
  Timer? _searchDebounce;
  Map<String, List<String>> _currentFilters = {};

  // --- COLORS (mapped to shared AppColors tokens) ---
  Color get primaryBackground => AppColors.background;
  Color get secondaryBackground => AppColors.surface;
  Color get primaryColor => AppColors.primary;
  Color get secondaryText => AppColors.textSecondary;
  Color get primaryText => AppColors.textPrimary;
  Color get orangeAccent => AppColors.secondary;
  Color get errorColor => AppColors.error;

  Future<String?> _getAiImageFuture(String foodName) {
    return _aiImageFutures.putIfAbsent(
      foodName,
      () => UtilService.searchImage(foodName),
    );
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _pageController = PageController(viewportFraction: 0.9); // Để lộ 1 chút card sau
    _initialDataLoad();
  }

  // ============================================================
  // 1. LOGIC TẢI DỮ LIỆU
  // ============================================================

  Future<void> _initialDataLoad() async {
    setState(() => _isLoadingInitial = true);

    await Future.wait([
      _loadUserProfile(),
      _checkUnreadNotifications(),
    ]);

    // Nếu có dữ liệu từ Survey truyền qua -> Dùng luôn
    if (widget.initialRecipes != null && widget.initialRecipes!.isNotEmpty) {
      if (mounted) {
        setState(() {
          _allRecipes = widget.initialRecipes!;
          _isLoadingInitial = false;
        });
      }
    } else {
      // Nếu không -> Tải từ API
      await _fetchAllRecipes();
      if (mounted) setState(() => _isLoadingInitial = false);
    }
  }

  Future<void> _handleRefresh() async {
    _aiImageFutures.clear();
    await Future.wait([
      _loadUserProfile(),
      _fetchAllRecipes(),
      _checkUnreadNotifications(),
    ]);
  }

  Future<void> _loadUserProfile() async {
    try {
      final profileData = await _authService.getUserProfile();

      if (mounted && profileData != null) {
        setState(() {
          _currentName = profileData['username'] ?? profileData['name'] ?? "Chef";
          _currentAvatar = _formatImageUrl(profileData['image']);
          
          // Lấy danh sách gợi ý AI (có chứa bữa Sáng/Trưa/Chiều)
          _aiRecommendations = profileData['ai_meal_suggestions'] ?? [];
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_cache_name', _currentName);
        await prefs.setString('user_cache_avatar', _currentAvatar);
      } else {
        _loadFromCache();
      }
    } catch (e) {
      debugPrint("❌ Lỗi Load Profile: $e");
      _loadFromCache();
    }
  }

  Future<void> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _currentName = prefs.getString('user_cache_name') ?? "Chef";
        _currentAvatar = prefs.getString('user_cache_avatar') ?? "";
      });
    }
  }

  Future<void> _fetchAllRecipes() async {
    try {
      final trimmedSearch = _searchQuery.trim();
      final result = await RecipeService.getAllRecipes(
        search: trimmedSearch.isNotEmpty ? trimmedSearch : null,
        mealTimeTags: _currentFilters['mealTimeTags']?.join(','),
        dietTags: _currentFilters['dietTags']?.join(','),
        regionTags: _currentFilters['regionTags']?.join(','),
        dishtypeTags: _currentFilters['dishtypeTags']?.join(','),
      );

      if (mounted && result['success'] == true) {
        setState(() => _allRecipes = result['data'] ?? []);
      }
    } catch (e) {
      debugPrint("❌ Lỗi API Recipes: $e");
    }
  }

  Future<void> _checkUnreadNotifications() async {
    try {
      final result = await RecipeService.getNotifications();
      if (result['success'] == true && mounted) {
        List<dynamic> notis = result['data'] ?? [];
        setState(() =>
            _hasUnreadNotifications = notis.any((n) => n['isRead'] == false));
      }
    } catch (e) {
      debugPrint("Lỗi Notification: $e");
    }
  }

  String _formatImageUrl(String? img) {
    return MediaUrlHelper.resolve(img, domain: baseUrl);
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // ============================================================
  // UI BUILDERS
  // ============================================================

  int get _currentStackIndex {
    switch (_selectedIndex) {
      case 1:
        return 1;
      case 3:
        return 2;
      case 4:
        return 3;
      case 0:
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() => _selectedIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentStackIndex,
          children: [
            _buildHomeTab(),
            const MyRecipeScreen(isTab: true),
            const PantryScreen(isTab: true),
            const SettingsScreen(isTab: true),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHomeTab() {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: primaryBackground,
        appBar: _buildAppBar(),
        endDrawer: _buildAppDrawer(),
        body: _isLoadingInitial
            ? const SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 180,
                        borderRadius: 20,
                      ),
                    ),
                    SizedBox(height: 24),
                    RecipeListSkeleton(count: 3),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _handleRefresh,
                color: primaryColor,
                displacement: 40,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (widget.initialRecipes != null && widget.initialRecipes!.isNotEmpty)
                        _buildSurveyResultBanner(),
                        
                      _buildBanner(), // Banner AI (Đã sửa lại hiển thị bữa)
                      _buildSearchBar(),
                      _buildRecipeList(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSurveyResultBanner() {
    return Container(
      width: double.infinity,
      color: AppColors.accentLight,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.personalizedMenuBanner,
              style: GoogleFonts.nunitoSans(
                  color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          IconButton(
            onPressed: _fetchAllRecipes,
            icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
            visualDensity: VisualDensity.compact,
            tooltip: context.l10n.clearSearch,
          )
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: primaryBackground,
      automaticallyImplyLeading: false,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primaryColor.withValues(alpha: 0.35), width: 1.5),
            ),
            child: AppNetworkAvatar(
              imageUrl: _currentAvatar,
              radius: 20,
              backgroundColor: primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.helloGreeting,
                  style: GoogleFonts.nunitoSans(color: secondaryText, fontSize: 12, fontWeight: FontWeight.w600)),
              Text(_currentName,
                  style: GoogleFonts.varelaRound(
                      color: primaryText,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
            ],
          ),
        ],
      ),
      actions: [
        _buildCircleIconButton(
          icon: _hasUnreadNotifications
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
          iconColor: _hasUnreadNotifications ? primaryColor : primaryText,
          showBadge: _hasUnreadNotifications,
          onTap: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const NotificationsScreen()));
            _checkUnreadNotifications();
          },
        ),
        const SizedBox(width: 8),
        _buildCircleIconButton(
          icon: Icons.menu_rounded,
          onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  // --- PHẦN BANNER AI ---
  Widget _buildBanner() {
    if (_aiRecommendations.isEmpty) return const SizedBox.shrink();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: primaryColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.aiMenuTodayTitle,
                  style: GoogleFonts.varelaRound(
                      fontSize: 19, fontWeight: FontWeight.bold, color: primaryText),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 224,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _aiRecommendations.length,
            onPageChanged: (idx) => setState(() => _activeAiSlide = idx),
            itemBuilder: (context, index) {
              final item = _aiRecommendations[index];
              return _buildAiCard(item);
            },
          ),
        ),
        if (_aiRecommendations.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_aiRecommendations.length, (i) {
                final bool active = i == _activeAiSlide;
                return AnimatedContainer(
                  duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: active ? 20 : 6,
                  decoration: BoxDecoration(
                    color: active ? primaryColor : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildAiCard(dynamic item) {
    String foodName = "";
    String mealTime = "";
    String metaLabel = "";

    if (item is String) {
      foodName = item;
      mealTime = "Gợi ý";
    } else {
      foodName = item['dishName'] ?? item['name'] ?? item['dish'] ?? context.l10n.tastyDish;
      mealTime = item['meal'] ?? item['session'] ?? item['time'] ?? item['buoi'] ?? "Gợi ý";
      final cal = item['calories'];
      if (cal is num && cal > 0) {
        metaLabel = "${cal.round()} kcal";
      }
    }
    final localizedMealTime = DomainLocalizer.tagOrOption(context, mealTime);

    return FutureBuilder<String?>(
      future: _getAiImageFuture(foodName),
      builder: (context, snapshot) {
        final String imgUrl = snapshot.data ?? "";

        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => BlogScreen(recipeData: {
                        ...((item is Map) ? item : {}),
                        'image': imgUrl,
                        'name': foodName,
                        'description': context.l10n.suggestionForMeal(localizedMealTime)
                      }))),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    imageUrl: imgUrl,
                    fit: BoxFit.cover,
                    fallbackBackground: AppColors.primary,
                    fallbackIconColor: Colors.white70,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.45, 1.0],
                        colors: [
                          Colors.black.withValues(alpha: 0.08),
                          Colors.transparent,
                          const Color(0xCC2C1308),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 18,
                    left: 18,
                    right: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          foodName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        if (metaLabel.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              metaLabel,
                              style: GoogleFonts.nunitoSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Text(
                        localizedMealTime.toUpperCase(),
                        style: GoogleFonts.nunitoSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  // --- HẾT PHẦN BANNER AI ---

  Widget _buildSearchBar() {
    final bool isFilterActive = _currentFilters.values.any((l) => l.isNotEmpty);
    final String searchHint =
        context.l10n.homeSearchHint.replaceFirst('...)...', '...)');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) {
                _searchDebounce?.cancel();
                _fetchAllRecipes();
              },
              onChanged: (v) {
                setState(() => _searchQuery = v);
                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 450), () {
                  if (mounted) _fetchAllRecipes();
                });
              },
              decoration: InputDecoration(
                hintText: searchHint,
                filled: true,
                fillColor: secondaryBackground,
                prefixIcon: Icon(Icons.search_rounded, color: primaryColor),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: secondaryText, size: 20),
                        onPressed: () {
                          _searchDebounce?.cancel();
                          _searchController.clear();
                          setState(() => _searchQuery = "");
                          _fetchAllRecipes();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: primaryColor, width: 1.5)),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildSquareBtn(
            icon: Icons.tune_rounded,
            tooltip: context.l10n.searchFilterTitle,
            isActive: isFilterActive,
            onTap: () async {
              final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          FilterScreen(currentFilters: _currentFilters)));
              if (res != null) {
                setState(() => _currentFilters = res);
                _fetchAllRecipes();
              }
            },
          ),
          const SizedBox(width: 8),
          _buildSquareBtn(
            icon: Icons.bookmark_outline_rounded,
            tooltip: context.l10n.savedRecipes,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const MarkdownRecipeScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryColor, orangeAccent],
              ),
            ),
            accountName: Text(_currentName,
                style: GoogleFonts.varelaRound(
                    fontWeight: FontWeight.bold, fontSize: 19)),
            accountEmail: null,
            currentAccountPicture: AppNetworkAvatar(
              imageUrl: _currentAvatar,
              radius: 36,
              backgroundColor: Colors.white24,
            ),
          ),
          _buildDrawerItem(Icons.shopping_bag_outlined, context.l10n.shoppingBagMenu, () {
            Navigator.pop(context);
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ShoppingListScreen()));
          }),
          _buildDrawerItem(Icons.settings_outlined, context.l10n.settings, () {
            Navigator.pop(context); // Đóng Drawer
            setState(() => _selectedIndex = 4); // Chuyển sang Tab Cài đặt
          }),
          _buildDrawerItem(
              Icons.info_outline,
              context.l10n.aboutUs,
              () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AboutUsScreen()))),
          _buildDrawerItem(
              Icons.contact_support_outlined,
              context.l10n.contactUs,
              () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ContactUsScreen()))),
          const Divider(),
          _buildDrawerItem(Icons.logout, context.l10n.logout, _handleLogout,
              color: errorColor),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: secondaryBackground,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: secondaryBackground,
        selectedItemColor: primaryColor,
        unselectedItemColor: secondaryText,
        selectedLabelStyle:
            GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        showUnselectedLabels: true,
        elevation: 0,
        onTap: (i) {
          if (i == 2) {
            // Nút [+] Thêm công thức mở modal độc lập
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
            ).then((res) {
              if (res == true) {
                _fetchAllRecipes();
              }
            });
            return;
          }
          if (_selectedIndex != i) {
            setState(() => _selectedIndex = i);
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_rounded),
            label: context.l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.book_outlined),
            activeIcon: const Icon(Icons.menu_book_rounded),
            label: context.l10n.myRecipesTab,
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.add, size: 26, color: Colors.white),
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.kitchen_outlined),
            activeIcon: const Icon(Icons.kitchen_rounded),
            label: context.l10n.pantry,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings_rounded),
            label: context.l10n.settings,
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIconButton(
      {required IconData icon,
      Color? iconColor,
      bool showBadge = false,
      required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: secondaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Icon(icon, color: iconColor ?? primaryText, size: 22),
            onPressed: onTap,
          ),
          if (showBadge)
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: errorColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSquareBtn(
      {required IconData icon,
      String? tooltip,
      bool isActive = false,
      required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryLight : secondaryBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? primaryColor : AppColors.border,
              width: isActive ? 1.8 : 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: isActive ? primaryColor : primaryText, size: 22),
              if (isActive)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeList() {
    final normalizedQuery = MediaUrlHelper.normalizeSearchText(_searchQuery);
    final filtered = _allRecipes.where((r) {
      if (normalizedQuery.isEmpty) return true;
      final nameNorm = MediaUrlHelper.normalizeSearchText((r['name'] ?? r['title'] ?? "").toString());
      final descNorm = MediaUrlHelper.normalizeSearchText((r['description'] ?? "").toString());
      return nameNorm.contains(normalizedQuery) || descNorm.contains(normalizedQuery);
    }).toList();

    if (filtered.isEmpty) {
      if (_searchQuery.isNotEmpty) {
        return AppEmptyState(
          icon: Icons.search_off_rounded,
          title: context.l10n.dishNotFoundTitle,
          description: context.l10n.dishNotFoundDesc(_searchQuery),
          buttonText: context.l10n.clearSearch,
          onButtonPressed: () {
            _searchController.clear();
            setState(() => _searchQuery = "");
          },
        );
      }
      final bool isFilterActive = _currentFilters.values.any((l) => l.isNotEmpty);
      return AppEmptyState(
        icon: Icons.restaurant_menu_rounded,
        title: context.l10n.noRecipesYetTitle,
        description: isFilterActive
            ? context.l10n.noFilteredRecipesDesc
            : context.l10n.noSharedRecipesDesc,
        buttonText: isFilterActive ? context.l10n.resetFilterBtn : context.l10n.reloadListBtn,
        onButtonPressed: () {
          if (isFilterActive) {
            setState(() => _currentFilters = {});
          }
          _fetchAllRecipes();
        },
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length + 1,
      itemBuilder: (context, i) {
        if (i == 0)
          return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(context.l10n.communitySharedTitle,
                  style: GoogleFonts.interTight(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryText)));
        final recipe = filtered[i - 1];
        String img = _formatImageUrl(recipe['image']);
        final int servingsCount = (recipe['servings'] is num)
            ? (recipe['servings'] as num).toInt()
            : int.tryParse(recipe['servings']?.toString() ?? '2') ?? 2;

        return InkWell(
          onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          BlogScreen(recipeData: {...recipe, 'image': img})))
              .then((_) => _fetchAllRecipes()),
          child: _buildRecipeCard(
            imageUrl: img,
            title: recipe['name'] ?? context.l10n.untitledDish,
            description: (recipe['description'] != null &&
                    recipe['description'].toString().trim().isNotEmpty)
                ? recipe['description']
                : context.l10n.everydayDelicious,
            time: DomainLocalizer.formatCookTime(
                context, recipe['cookTimeMinutes'], recipe['time']),
            servings: context.l10n.servingsCount(servingsCount),
            calories: (recipe['nutritionAnalysis']?['calories'] as num?)?.round(),
            isSaved: recipe['isSaved'] ?? recipe['isFavorite'] ?? false,
            onBookmark: () async {
              String id = recipe['_id'] ?? recipe['id'];
              final result = await RecipeService.toggleSave(id);
              if (mounted && result['success'] == true) {
                bool isSavedNow = result['isSaved'] ?? false;
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      isSavedNow ? context.l10n.savedToast : context.l10n.unsavedToast,
                      style: const TextStyle(color: Colors.white)),
                  backgroundColor: isSavedNow ? primaryColor : secondaryText,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 1),
                ));
                _fetchAllRecipes(); // Refresh để update icon
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
        leading: Icon(icon, color: color ?? secondaryText),
        title: Text(title, style: TextStyle(color: color ?? primaryText)),
        onTap: onTap);
  }

  Widget _buildRecipeCard(
      {required String imageUrl,
      required String title,
      required String description,
      required String time,
      required String servings,
      int? calories,
      required bool isSaved,
      required VoidCallback onBookmark}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      decoration: BoxDecoration(
        color: secondaryBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Stack(
              children: [
                AppNetworkImage(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: 170,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(14),
                ),
                if (calories != null && calories > 0)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0F172A),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        "$calories kcal",
                        style: GoogleFonts.nunitoSans(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.varelaRound(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: primaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunitoSans(color: secondaryText, fontSize: 12.5, height: 1.35),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildMetaPill(
                      icon: Icons.schedule_rounded,
                      label: time,
                      bgColor: AppColors.primaryLight,
                      fgColor: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _buildMetaPill(
                      icon: Icons.people_outline_rounded,
                      label: servings,
                      bgColor: AppColors.accentLight,
                      fgColor: AppColors.accent,
                    ),
                    const Spacer(),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      tooltip: isSaved ? context.l10n.unsavedToast : context.l10n.savedToast,
                      icon: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: isSaved ? primaryColor : secondaryText,
                      ),
                      onPressed: onBookmark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaPill({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color fgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.nunitoSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }
}