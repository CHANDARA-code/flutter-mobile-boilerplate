import 'package:flutter/material.dart';

/// Supported preview viewport modes for the showcase canvas frame simulator.
enum ViewportMode {
  responsive(
    label: 'Responsive (Auto)',
    shortLabel: 'Auto',
    icon: Icons.aspect_ratio_rounded,
    width: null,
    height: null,
  ),
  mobile(
    label: 'Mobile (390×844)',
    shortLabel: '390px',
    icon: Icons.phone_android_rounded,
    width: 390.0,
    height: 844.0,
  ),
  tablet(
    label: 'Tablet (834×1194)',
    shortLabel: '834px',
    icon: Icons.tablet_android_rounded,
    width: 834.0,
    height: 1194.0,
  ),
  desktop(
    label: 'Desktop (1440×900)',
    shortLabel: '1440px',
    icon: Icons.desktop_windows_rounded,
    width: 1440.0,
    height: 900.0,
  );

  const ViewportMode({
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.width,
    required this.height,
  });

  final String label;
  final String shortLabel;
  final IconData icon;
  final double? width;
  final double? height;

  bool get isConstrained => width != null && height != null;
}
