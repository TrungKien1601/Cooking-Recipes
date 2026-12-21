import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/services/recipe_service.dart';
import '../../../recipe/presentation/screens/blog_screen.dart';

// --- THEME CONSTANTS ---
const Color kPrimaryBackground = Color(0xFFF4F7F5);
const Color kPrimaryColor = Color(0xFF9A3412);
const Color kPrimaryText = Color(0xFF0F172A);
const Color kSecondaryText = Color(0xFF475569);
const Color kCardBackground = Colors.white;
const Color kBorderColor = Color(0xFFF2E6E2);
const Color kErrorColor = Color(0xFFDC2626);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _allNotifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchNotifications() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final result = await RecipeService.getNotifications();
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (result['success'] == true && result['data'] != null) {
            _allNotifications = result['data'];
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("❌ Lỗi lấy thông báo: $e");
    }
  }

  // Đánh dấu tất cả là đã đọc
  Future<void> _markAllAsRead() async {
    final unread = _allNotifications.where((n) => n['isRead'] == false).toList();
    if (unread.isEmpty) return;

    setState(() {
      for (var n in _allNotifications) {
        n['isRead'] = true;
      }
    });

    for (var n in unread) {
      if (n['_id'] != null) {
        RecipeService.markNotificationAsRead(n['_id']);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.allNotificationsMarkedRead),
        backgroundColor: kPrimaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _onNotificationTap(Map<String, dynamic> notification) async {
    if (notification['isRead'] == false) {
      setState(() {
        notification['isRead'] = true;
      });
      if (notification['_id'] != null) {
        RecipeService.markNotificationAsRead(notification['_id']);
      }
    }

    final String? targetId = notification['targetId'];
    if (targetId == null || targetId.isEmpty) return;

    try {
      final result = await RecipeService.getRecipeDetail(targetId);
      if (!mounted) return;

      if (result['success'] == true && result['data'] != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlogScreen(recipeData: result['data']),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.recipeDetailNotFound),
            backgroundColor: kErrorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Lỗi mở bài viết từ thông báo: $e");
    }
  }

  String _formatTime(BuildContext context, String? dateString) {
    if (dateString == null || dateString.isEmpty) return "";
    try {
      final l10n = context.l10n;
      final date = DateTime.parse(dateString).toLocal();
      final diff = DateTime.now().difference(date);

      if (diff.inMinutes < 1) return l10n.justNow;
      if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
      if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
      if (diff.inDays < 7) return l10n.daysAgo(diff.inDays);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (_) {
      return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadNotifications =
        _allNotifications.where((n) => n['isRead'] == false).toList();

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.l10n.notificationsTitle,
          style: GoogleFonts.interTight(
            color: kPrimaryText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          if (unreadNotifications.isNotEmpty)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                context.l10n.markAllRead,
                style: GoogleFonts.inter(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: kSecondaryText),
            tooltip: context.l10n.refresh,
            onPressed: _fetchNotifications,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TabBar(
              controller: _tabController,
              indicatorColor: kPrimaryColor,
              indicatorWeight: 3,
              labelColor: kPrimaryColor,
              unselectedLabelColor: kSecondaryText,
              labelStyle: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context.l10n.all),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_allNotifications.length}',
                          style: const TextStyle(fontSize: 11, color: kSecondaryText),
                        ),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context.l10n.unreadTab),
                      if (unreadNotifications.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${unreadNotifications.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildNotificationList(_allNotifications, isAllTab: true),
                _buildNotificationList(unreadNotifications, isAllTab: false),
              ],
            ),
    );
  }

  Widget _buildNotificationList(List<dynamic> notifications, {required bool isAllTab}) {
    if (notifications.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_none_rounded,
        title: isAllTab
            ? context.l10n.noNotificationsTitle
            : context.l10n.noUnreadNotificationsTitle,
        description: isAllTab
            ? context.l10n.noNotificationsDesc
            : context.l10n.noUnreadNotificationsDesc,
        buttonText: context.l10n.refresh,
        onButtonPressed: _fetchNotifications,
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchNotifications,
      color: kPrimaryColor,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(notifications[index]);
          final bool isRead = item['isRead'] == true;

          return _buildNotificationCard(item, isRead);
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item, bool isRead) {
    final title = item['title'] ?? context.l10n.newNotificationTitle;
    final message = item['message'] ?? '';
    final timeStr = _formatTime(context, item['createdAt']);

    // Xác định icon và màu theo nội dung
    IconData icon = Icons.notifications_outlined;
    Color iconColor = kPrimaryColor;
    final lowerTitle = title.toString().toLowerCase();
    final lowerMsg = message.toString().toLowerCase();

    if (lowerTitle.contains('món') || lowerMsg.contains('công thức')) {
      icon = Icons.restaurant_menu_rounded;
      iconColor = Colors.orange;
    } else if (lowerTitle.contains('hạn') || lowerTitle.contains('tủ lạnh')) {
      icon = Icons.kitchen_rounded;
      iconColor = Colors.deepOrange;
    } else if (lowerTitle.contains('ai') || lowerMsg.contains('gợi ý')) {
      icon = Icons.auto_awesome;
      iconColor = Colors.purple;
    }

    return InkWell(
      onTap: () => _onNotificationTap(item),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFF7FCF6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRead ? kBorderColor : kPrimaryColor.withValues(alpha: 0.3),
            width: isRead ? 1 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isRead ? 0.02 : 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon tròn đại diện
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),

            // Nội dung thông báo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.interTight(
                            fontSize: 15,
                            fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                            color: kPrimaryText,
                          ),
                        ),
                      ),
                      if (!isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: kPrimaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: isRead ? kSecondaryText : const Color(0xFF333333),
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    timeStr,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
