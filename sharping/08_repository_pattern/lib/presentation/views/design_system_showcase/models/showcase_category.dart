import 'package:flutter/material.dart';

/// 7 architectural layers representing all 54 Design System components.
enum ShowcaseCategory {
  foundations(
    id: 'foundations',
    label: 'Foundations & Layout',
    shortLabel: 'Foundations',
    icon: Icons.grid_view_rounded,
    componentCount: 8,
    description: 'Core structural, layout, grid, and spacing primitives.',
  ),
  atoms(
    id: 'atoms',
    label: 'Atoms & Elements',
    shortLabel: 'Atoms',
    icon: Icons.smart_button_rounded,
    componentCount: 8,
    description: 'Fundamental UI building blocks, buttons, chips, and typography.',
  ),
  inputs(
    id: 'inputs',
    label: 'Inputs & Forms',
    shortLabel: 'Inputs',
    icon: Icons.edit_note_rounded,
    componentCount: 10,
    description: 'Interactive form controls, text fields, pickers, and selectors.',
  ),
  navigation(
    id: 'navigation',
    label: 'Navigation',
    shortLabel: 'Nav',
    icon: Icons.navigation_rounded,
    componentCount: 7,
    description: 'Bars, rails, tabs, breadcrumbs, and pagination controls.',
  ),
  feedback(
    id: 'feedback',
    label: 'Feedback & Status',
    shortLabel: 'Feedback',
    icon: Icons.notifications_active_rounded,
    componentCount: 8,
    description: 'Loaders, banners, toasts, error views, and pulse indicators.',
  ),
  surfaces(
    id: 'surfaces',
    label: 'Surfaces & Overlays',
    shortLabel: 'Surfaces',
    icon: Icons.layers_rounded,
    componentCount: 7,
    description: 'Cards, dialogs, bottom sheets, accordions, and drawers.',
  ),
  dataDisplay(
    id: 'data_display',
    label: 'Data Display & Metrics',
    shortLabel: 'Data',
    icon: Icons.table_chart_rounded,
    componentCount: 6,
    description: 'Data tables, virtual lists, tooltips, trees, and KPI cards.',
  );

  const ShowcaseCategory({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.componentCount,
    required this.description,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final int componentCount;
  final String description;

  static const int totalComponents = 54;
}
