import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';

class ProPaywallScreen extends StatefulWidget {
  final bool triggeredByQuota;

  const ProPaywallScreen({
    super.key,
    this.triggeredByQuota = false,
  });

  static Future<void> show(
    BuildContext context, {
    bool triggeredByQuota = false,
  }) async {
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProPaywallScreen(triggeredByQuota: triggeredByQuota),
      ),
    );
  }

  /// Inspects either a [ServerException] or an adapter error [Map] returned by
  /// [ScanService] / [RecipeService]. When an `AI_QUOTA_EXCEEDED` (HTTP 402)
  /// error is detected, syncs quota state into [AuthProvider] and opens the
  /// paywall. Returns `true` if handled so the caller can skip generic errors.
  static Future<bool> showIfQuotaExceeded(
    BuildContext context,
    dynamic errorOrResult,
  ) async {
    bool isQuota = false;
    Map<String, dynamic>? quotaMap;

    if (errorOrResult is ServerException && errorOrResult.isQuotaExceeded) {
      isQuota = true;
      quotaMap = errorOrResult.details;
    } else if (errorOrResult is Map) {
      final code = errorOrResult['code']?.toString();
      final status = errorOrResult['statusCode'];
      if (errorOrResult['quotaExceeded'] == true ||
          code == 'AI_QUOTA_EXCEEDED' ||
          status == 402 ||
          status?.toString() == '402') {
        isQuota = true;
        if (errorOrResult['quota'] is Map) {
          quotaMap = Map<String, dynamic>.from(errorOrResult['quota'] as Map);
        }
      }
    }

    if (!isQuota || !context.mounted) return false;

    try {
      context.read<AuthProvider>().syncQuotaMap(quotaMap);
    } catch (_) {}

    await show(context, triggeredByQuota: true);
    return true;
  }

  @override
  State<ProPaywallScreen> createState() => _ProPaywallScreenState();
}

class _ProPaywallScreenState extends State<ProPaywallScreen> {
  bool _upgrading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().fetchAiQuota();
      }
    });
  }

  Future<void> _handleUpgrade(AuthProvider auth, AppLocalizations? l10n) async {
    if (_upgrading || auth.isPro) return;
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.paywallLoginRequired ?? 'Vui lòng đăng nhập để nâng cấp tài khoản.',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _upgrading = true);
    final ok = await auth.upgradeToProDemo();
    if (!mounted) return;
    setState(() => _upgrading = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.paywallUpgradeSuccess ??
                'Chúc mừng! Tài khoản của bạn đã được nâng cấp lên Pro.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      if (widget.triggeredByQuota) {
        Navigator.of(context).pop(true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? context.l10n.genericError,
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(
          l10n?.proPlanTitle ?? 'Gói Thành Viên & AI',
          style: GoogleFonts.interTight(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final isPro = auth.isPro;
          final used = auth.aiUsedToday;
          final limit = auth.aiDailyLimit;
          final progress = limit > 0 ? (used / limit).clamp(0.0, 1.0) : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.triggeredByQuota && !isPro) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bolt_rounded, color: AppColors.warning, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n?.paywallQuotaReachedBanner ??
                                'Bạn đã dùng hết lượt AI miễn phí hôm nay. Nâng cấp Pro hoặc quay lại vào ngày mai!',
                            style: GoogleFonts.inter(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isPro ? Icons.verified_rounded : Icons.auto_awesome,
                                  color: Colors.amberAccent,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isPro ? 'CHEF PRO' : 'FREE PLAN',
                                  style: GoogleFonts.interTight(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isPro
                            ? (l10n?.paywallAlreadyPro ?? 'Bạn đang sử dụng gói Chef Pro')
                            : (l10n?.paywallHeadline ?? 'Nâng cấp Chef Pro'),
                        style: GoogleFonts.interTight(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n?.paywallSubtitle ??
                            'Mở khóa trợ lý AI không giới hạn mỗi ngày cho căn bếp thông minh của bạn.',
                        style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n?.paywallTodayUsage ?? 'Hạn mức AI hôm nay',
                                  style: GoogleFonts.inter(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  isPro
                                      ? (l10n?.paywallUnlimitedLabel ?? 'Không giới hạn')
                                      : '$used / $limit',
                                  style: GoogleFonts.interTight(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            if (!isPro) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 7,
                                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    used >= limit ? Colors.amberAccent : Colors.white,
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
                const SizedBox(height: 24),
                _buildFeatureCard(
                  icon: Icons.camera_alt_outlined,
                  title: l10n?.paywallFeatureUnlimitedAi ??
                      'Quét nguyên liệu, mã vạch & gợi ý món AI không giới hạn',
                ),
                const SizedBox(height: 10),
                _buildFeatureCard(
                  icon: Icons.pie_chart_outline_rounded,
                  title: l10n?.paywallFeatureNutrition ??
                      'Phân tích dinh dưỡng chuyên sâu cho mọi công thức',
                ),
                const SizedBox(height: 10),
                _buildFeatureCard(
                  icon: Icons.calendar_month_outlined,
                  title: l10n?.paywallFeatureMealPlan ??
                      'Lập thực đơn cá nhân hóa bằng AI bất cứ lúc nào',
                ),
                const SizedBox(height: 10),
                _buildFeatureCard(
                  icon: Icons.speed_rounded,
                  title: l10n?.paywallFeaturePriority ??
                      'Hỗ trợ ưu tiên & trải nghiệm không giới hạn tốc độ',
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: (isPro || _upgrading)
                        ? null
                        : () => _handleUpgrade(auth, l10n),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPro ? AppColors.success : AppColors.primary,
                      disabledBackgroundColor: isPro
                          ? AppColors.success.withValues(alpha: 0.85)
                          : AppColors.primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _upgrading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            isPro
                                ? (l10n?.proBadge ?? 'PRO • Không giới hạn AI')
                                : (l10n?.paywallUpgradeCta ?? 'Nâng cấp lên Pro ngay (Demo)'),
                            style: GoogleFonts.interTight(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatureCard({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryDark, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
        ],
      ),
    );
  }
}
