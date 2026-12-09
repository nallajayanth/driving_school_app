import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../../l10n/l10n_extension.dart';

/// Search input bar allowing students to look up a question by question number.
/// Supports both standard light cards and dark-glass Learning Studio hero surfaces.
class QuestionSearchBar extends StatefulWidget {
  const QuestionSearchBar({
    super.key,
    required this.onSearch,
    this.isLoading = false,
    this.darkSurface = false,
  });

  final Future<void> Function(int questionNumber) onSearch;
  final bool isLoading;
  final bool darkSurface;

  @override
  State<QuestionSearchBar> createState() => _QuestionSearchBarState();
}

class _QuestionSearchBarState extends State<QuestionSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _emptyError = false;
  bool _invalidNumberError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() {
        _emptyError = true;
        _invalidNumberError = false;
      });
      return;
    }

    final parsedNumber = int.tryParse(text);
    if (parsedNumber == null || parsedNumber <= 0) {
      setState(() {
        _emptyError = false;
        _invalidNumberError = true;
      });
      return;
    }

    setState(() {
      _emptyError = false;
      _invalidNumberError = false;
    });

    widget.onSearch(parsedNumber);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = widget.darkSurface;
    final String? errorMessage = _emptyError
        ? l10n.learningEnterQuestionNumberError
        : (_invalidNumberError ? l10n.learningValidNumberError : null);

    final borderColor = dark
        ? Colors.white.withValues(alpha: 0.18)
        : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          l10n.learningQuestionNumberLabel,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: dark ? const Color(0xFFBFDBFE) : AppColors.textSecondary,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: 5),

        // Input field and Call button row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submit(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: dark ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                  cursorColor: dark ? const Color(0xFF38BDF8) : AppColors.primary,
                  decoration: InputDecoration(
                    hintText: l10n.learningSearchHint,
                    hintStyle: AppTextStyles.bodySmall.copyWith(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.55)
                          : AppColors.textMuted,
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: dark
                          ? const Color(0xFF7DD3FC)
                          : AppColors.textMuted,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: dark
                        ? Colors.white.withValues(alpha: 0.10)
                        : AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(
                        color: dark ? const Color(0xFF38BDF8) : AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TactileScaleTap(
              onTap: widget.isLoading ? null : _submit,
              pressedScale: 0.96,
              enableHaptics: true,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  gradient: dark
                      ? const LinearGradient(
                          colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
                        )
                      : AppColors.primaryActionGradient,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: (dark
                              ? const Color(0xFF38BDF8)
                              : AppColors.primary)
                          .withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: widget.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: widget.isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.arrow_forward_rounded, size: 15),
                            const SizedBox(width: 4),
                            Text(
                              l10n.learningCallButton,
                              style: AppTextStyles.button.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),

        // Inline validation error message
        if (errorMessage != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: dark ? const Color(0xFFFCA5A5) : AppColors.error,
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  errorMessage,
                  style: AppTextStyles.caption.copyWith(
                    color: dark ? const Color(0xFFFEE2E2) : AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
