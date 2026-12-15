import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppNotification Model
/// Represents persistent user notifications for swap requests, message updates,
/// and book activity feeds.
/// ---------------------------------------------------------------------------
class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String timeAgo;
  final IconData iconData;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.iconData = Icons.notifications_rounded,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'timeAgo': timeAgo,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final title = json['title'] as String? ?? '';
    IconData icon = Icons.notifications_rounded;
    if (title.contains('Swap Request') || title.contains('swap')) {
      icon = Icons.swap_horiz_rounded;
    } else if (title.contains('Accepted') || title.contains('Accepted!')) {
      icon = Icons.check_circle_outline_rounded;
    } else if (title.contains('Rejected') || title.contains('Rejected!')) {
      icon = Icons.cancel_outlined;
    }

    return AppNotification(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: title,
      body: json['body'] as String? ?? '',
      timeAgo: json['timeAgo'] as String? ?? 'Just now',
      iconData: icon,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
