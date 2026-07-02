import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_colors.dart';

enum _OverlayPhase { loading, success }

/// Reusable loading → success checkmark → callback sequence for auth flows.
class AuthSuccessOverlay extends StatefulWidget {
  const AuthSuccessOverlay({
    super.key,
    required this.task,
    required this.onComplete,
    this.loadingLabel = 'Please wait...',
    this.successLabel = 'Success!',
  });

  final Future<void> Function() task;
  final VoidCallback onComplete;
  final String loadingLabel;
  final String successLabel;

  /// Shows a modal overlay, runs [task], animates success, then calls
  /// [onComplete]. Throws if [task] fails (caller should catch).
  static Future<void> run({
    required BuildContext context,
    required Future<void> Function() task,
    required VoidCallback onComplete,
    String loadingLabel = 'Please wait...',
    String successLabel = 'Success!',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return AuthSuccessOverlay(
          task: task,
          loadingLabel: loadingLabel,
          successLabel: successLabel,
          onComplete: () {
            Navigator.of(dialogContext).pop();
            onComplete();
          },
        );
      },
    );
  }

  @override
  State<AuthSuccessOverlay> createState() => _AuthSuccessOverlayState();
}

class _AuthSuccessOverlayState extends State<AuthSuccessOverlay>
    with SingleTickerProviderStateMixin {
  _OverlayPhase _phase = _OverlayPhase.loading;
  late final AnimationController _checkController;
  late final Animation<double> _checkScale;
  late final Animation<double> _successOpacity;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _checkScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
    _successOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.easeOutCubic),
    );
    _runSequence();
  }

  Future<void> _runSequence() async {
    try {
      await widget.task();
      if (!mounted) return;
      setState(() => _phase = _OverlayPhase.success);
      await _checkController.forward();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) widget.onComplete();
    } catch (_) {
      if (mounted) Navigator.of(context).pop();
      rethrow;
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 200,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.dark.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _phase == _OverlayPhase.loading
                ? Column(
                    key: const ValueKey('loading'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.loadingLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  )
                : FadeTransition(
                    key: const ValueKey('success'),
                    opacity: _successOpacity,
                    child: ScaleTransition(
                      scale: _checkScale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Iconsax.tick_circle5,
                                color: AppColors.green,
                                size: 48,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.successLabel,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
