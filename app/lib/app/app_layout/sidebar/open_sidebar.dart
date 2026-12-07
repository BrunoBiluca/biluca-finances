import 'package:biluca_financas/app/app_layout/sidebar/sidebar_page.model.dart';
import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

class OpenSidebar extends StatelessWidget {
  final String appVersion;
  final List<SidebarPage> pages;
  final int selectedPage;
  final ValueChanged<int> onSelectPage;

  const OpenSidebar({
    super.key,
    required this.appVersion,
    required this.pages,
    required this.selectedPage,
    required this.onSelectPage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 20,
      children: [
        Row(spacing: 8, mainAxisAlignment: MainAxisAlignment.center, children: [
          Expanded(
            child: Image(
              image: AssetImage('assets/logo-full.png'),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
              child: Text(
                appVersion,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ]),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(width: 16),
            Text(
              sidebarNavigationLabel.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
        Expanded(
          child: ListView(
            shrinkWrap: true,
            children: buildNavigationItems(context),
          ),
        ),
      ],
    );
  }

  List<Widget> buildNavigationItems(BuildContext context) {
    final items = <Widget>[];
    for (var index = 0; index < pages.length; index++) {
      final page = pages[index];
      final previousSection = index == 0 ? null : pages[index - 1].section;
      final startsSection =
          page.section != null && page.section != previousSection;

      if (items.isNotEmpty) {
        items.add(
          startsSection ? const Divider(height: 16) : const SizedBox(height: 8),
        );
      }

      if (startsSection) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: Semantics(
              container: true,
              header: true,
              child: Text(
                page.section!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        );
        items.add(const SizedBox(height: 4));
      }
      items.add(
        OpenSidebarItem(
          page: page,
          isSelected: index == selectedPage,
          onTap: () => onSelectPage(index),
        ),
      );
    }
    return items;
  }
}

class OpenSidebarItem extends StatelessWidget {
  final SidebarPage page;
  final bool isSelected;
  final VoidCallback onTap;

  const OpenSidebarItem({
    super.key,
    required this.page,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: page.title,
      button: true,
      selected: isSelected,
      onTap: onTap,
      child: ExcludeSemantics(
        child: ListTile(
          selected: isSelected,
          selectedColor: Theme.of(context).textTheme.bodyLarge?.color,
          selectedTileColor: context.appColors.sidebarHighlightBackground,
          minTileHeight: 56,
          leading: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appColors.sidebarHighlightBackground,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                page.icon,
                color: page.color,
              ),
            ),
          ),
          title: Text(page.title),
          titleTextStyle: Theme.of(context).textTheme.bodyLarge,
          onTap: onTap,
        ),
      ),
    );
  }
}
