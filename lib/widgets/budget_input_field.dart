import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

/// Professional budget input field with multiple states
/// States: default, active/focus, error, success
class BudgetInputField extends StatefulWidget {
  final String category;
  final IconData icon;
  final Color categoryColor;
  final TextEditingController controller;
  final String? errorText;
  final double? suggestedAmount;
  final ValueChanged<String>? onChanged;

  const BudgetInputField({
    super.key,
    required this.category,
    required this.icon,
    required this.categoryColor,
    required this.controller,
    this.errorText,
    this.suggestedAmount,
    this.onChanged,
  });

  @override
  State<BudgetInputField> createState() => _BudgetInputFieldState();
}

class _BudgetInputFieldState extends State<BudgetInputField> {
  bool _isFocused = false;
  bool _hasValue = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _hasValue = widget.controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasValue = widget.controller.text.isNotEmpty;
    });
    if (widget.onChanged != null) {
      widget.onChanged!(widget.controller.text);
    }
  }

  Color get _borderColor {
    if (widget.errorText != null) {
      return AppColors.dining; // Red for error
    }
    if (_isFocused) {
      return AppColors.primary;
    }
    if (_hasValue) {
      return AppColors.groceries; // Green for success
    }
    return AppColors.primary;
  }

  double get _borderWidth => _isFocused || widget.errorText != null ? 2.0 : 1.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Label
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.categoryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.categoryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.category,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        ),
        // Input Field
        Focus(
          onFocusChange: (hasFocus) {
            setState(() {
              _isFocused = hasFocus;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: widget.errorText != null
                  ? AppColors.dining.withOpacity(0.05)
                  : AppColors.inputBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _borderColor,
                width: _borderWidth,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 8,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: TextField(
              controller: widget.controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                hintText: widget.suggestedAmount != null
                    ? '₱ ${widget.suggestedAmount!.toStringAsFixed(0)}'
                    : '₱ 0.00',
                hintStyle: TextStyle(
                  color: AppColors.black.withOpacity(0.4),
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Text(
                    '₱',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _isFocused
                          ? AppColors.primary
                          : AppColors.black.withOpacity(0.6),
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                suffixIcon: _hasValue && widget.errorText == null
                    ? Icon(
                        Icons.check_circle,
                        color: AppColors.groceries,
                        size: 20,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        // Error or Helper Text
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 14,
                  color: AppColors.dining,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.errorText!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.dining,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

