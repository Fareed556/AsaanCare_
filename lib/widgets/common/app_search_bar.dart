import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../utils/debouncer.dart';

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onDebouncedChanged,
    this.readOnly = false,
    this.onTap,
    this.showClearButton = false,
    this.debounceDuration = const Duration(milliseconds: 300),
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onDebouncedChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool showClearButton;
  final Duration debounceDuration;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  late final Debouncer _debouncer;
  final _hasText = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _debouncer = Debouncer(duration: widget.debounceDuration);
    _hasText.value = _controller.text.isNotEmpty;
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _debouncer.dispose();
    _hasText.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleTextChanged() {
    final hasText = _controller.text.isNotEmpty;
    if (_hasText.value != hasText) {
      _hasText.value = hasText;
    }
    final value = _controller.text;
    widget.onChanged?.call(value);
    if (widget.onDebouncedChanged != null) {
      _debouncer.run(() => widget.onDebouncedChanged!(value));
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onDebouncedChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: AppColors.dark,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.grey.withValues(alpha: 0.7),
        ),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey),
        suffixIcon: widget.showClearButton && !widget.readOnly
            ? ValueListenableBuilder<bool>(
                valueListenable: _hasText,
                builder: (context, hasText, _) {
                  if (!hasText) return const SizedBox.shrink();
                  return IconButton(
                    onPressed: _clear,
                    icon: const Icon(Icons.close_rounded, color: AppColors.grey),
                    tooltip: 'Clear search',
                  );
                },
              )
            : null,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBlue),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBlue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
