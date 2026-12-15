import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// ---------------------------------------------------------------------------
/// Reusable UserAvatar Widget
/// Displays a user profile picture from network URL if available.
/// Fallbacks gracefully to user initials on a styled color background
/// if the image URL is empty, missing, or fails to load.
/// ---------------------------------------------------------------------------
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;

  const UserAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.radius = 20,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
  });

  /// Extracts up to 2 uppercase initials from user name (e.g., "Ali Raza" -> "AR")
  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length > 2 ? 2 : parts.first.length).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.primary;
    final txtColor = textColor ?? Colors.white;
    final fontSz = fontSize ?? (radius * 0.85);

    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: hasImage
          ? ClipOval(
              child: Image.network(
                imageUrl!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildInitialsFallback(txtColor, fontSz),
              ),
            )
          : _buildInitialsFallback(txtColor, fontSz),
    );
  }

  Widget _buildInitialsFallback(Color txtColor, double fontSz) {
    return Text(
      _initials,
      style: TextStyle(
        color: txtColor,
        fontWeight: FontWeight.bold,
        fontSize: fontSz,
      ),
    );
  }
}
