import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../localization/l10n_helper.dart';
import '../utils/cooking_time_helper.dart';

class CookingTimerSheet extends StatefulWidget {
  final int initialSeconds;
  final String? title;

  const CookingTimerSheet({
    super.key,
    required this.initialSeconds,
    this.title,
  });

  static Future<void> show(
    BuildContext context, {
    required int initialSeconds,
    String? title,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CookingTimerSheet(
        initialSeconds: initialSeconds,
        title: title,
      ),
    );
  }

  @override
  State<CookingTimerSheet> createState() => _CookingTimerSheetState();
}

class _CookingTimerSheetState extends State<CookingTimerSheet> {
  late int _totalSeconds;
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _timer;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.initialSeconds > 0 ? widget.initialSeconds : 300;
    _remainingSeconds = _totalSeconds;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isFinished = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isFinished = true;
        });
        HapticFeedback.heavyImpact();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isRunning = false;
      _isFinished = false;
    });
  }

  void _addSeconds(int seconds) {
    setState(() {
      _remainingSeconds += seconds;
      if (_remainingSeconds > _totalSeconds) {
        _totalSeconds = _remainingSeconds;
      }
      if (_remainingSeconds < 0) _remainingSeconds = 0;
      _isFinished = _remainingSeconds == 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _totalSeconds > 0
        ? (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0)
        : 0.0;
    const Color primaryColor = Color(0xFF9A3412);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.timer_outlined,
                        color: primaryColor, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    context.l10n.kitchenTimerTitle,
                    style: GoogleFonts.interTight(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          if (widget.title != null && widget.title!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.title!,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],

          const SizedBox(height: 28),

          // Countdown Circle
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: const Color(0xFFF2E6E2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _isFinished ? Colors.redAccent : primaryColor,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CookingTimeHelper.formatSeconds(_remainingSeconds),
                      style: GoogleFonts.interTight(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: _isFinished ? Colors.redAccent : const Color(0xFF0F172A),
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isFinished
                          ? context.l10n.timerFinished
                          : (_isRunning ? context.l10n.timerRunning : context.l10n.timerPaused),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _isFinished ? Colors.redAccent : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Quick adjust buttons (+1p, +5p)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAdjustChip(context.l10n.minusOneMin, () => _addSeconds(-60)),
              const SizedBox(width: 8),
              _buildAdjustChip(context.l10n.plusOneMin, () => _addSeconds(60)),
              const SizedBox(width: 8),
              _buildAdjustChip(context.l10n.plusFiveMin, () => _addSeconds(300)),
            ],
          ),

          const SizedBox(height: 24),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Reset
              IconButton.filledTonal(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh_rounded),
                iconSize: 26,
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  backgroundColor: const Color(0xFFFFFBEB),
                  foregroundColor: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 24),

              // Play / Pause
              ElevatedButton(
                onPressed: _isRunning ? _pauseTimer : _startTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(22),
                  elevation: 4,
                ),
                child: Icon(
                  _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 36,
                ),
              ),
              const SizedBox(width: 24),

              // Done
              IconButton.filledTonal(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_rounded),
                iconSize: 26,
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  backgroundColor: const Color(0xFFFFF1EB),
                  foregroundColor: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2E6E2)),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }
}

