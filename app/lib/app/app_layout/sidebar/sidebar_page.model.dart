import 'package:flutter/material.dart';

const String sidebarNavigationLabel = "Navegação";

class SidebarPage {
  final String title;
  final String route;
  final IconData icon;
  final Color color;
  final String? section;

  SidebarPage(
    this.title,
    this.route,
    this.icon,
    this.color, {
    this.section,
  });
}
