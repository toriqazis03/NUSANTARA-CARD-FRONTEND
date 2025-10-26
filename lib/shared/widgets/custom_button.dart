import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum ButtonType { primary, secondary, outline, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;
  final bool fullWidth;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = fullWidth ? double.infinity : width;
    
    Widget buttonChild = _buildButtonChild();
    
    switch (type) {
      case ButtonType.primary:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.grey.withOpacity(0.3),
              disabledForegroundColor: AppColors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: isLoading ? 0 : 2,
            ),
            child: buttonChild,
          ),
        );
        
      case ButtonType.secondary:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.grey.withOpacity(0.3),
              disabledForegroundColor: AppColors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: isLoading ? 0 : 2,
            ),
            child: buttonChild,
          ),
        );
        
      case ButtonType.outline:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryBlue,
              disabledForegroundColor: AppColors.grey,
              side: BorderSide(
                color: isLoading ? AppColors.grey : AppColors.primaryBlue,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: buttonChild,
          ),
        );
        
      case ButtonType.text:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: TextButton(
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryOrange,
              disabledForegroundColor: AppColors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: buttonChild,
          ),
        );
    }
  }

  Widget _buildButtonChild() {
    if (isLoading) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                type == ButtonType.outline || type == ButtonType.text
                    ? AppColors.primaryBlue
                    : AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Loading...',
            style: AppTextStyles.buttonLarge.copyWith(
              color: type == ButtonType.outline || type == ButtonType.text
                  ? AppColors.primaryBlue
                  : AppColors.white,
            ),
          ),
        ],
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: type == ButtonType.outline || type == ButtonType.text
                ? AppColors.primaryBlue
                : AppColors.white,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTextStyles.buttonLarge.copyWith(
              color: type == ButtonType.outline || type == ButtonType.text
                  ? AppColors.primaryBlue
                  : AppColors.white,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: AppTextStyles.buttonLarge.copyWith(
        color: type == ButtonType.outline || type == ButtonType.text
            ? AppColors.primaryBlue
            : AppColors.white,
      ),
    );
  }
}