// SPDX-FileCopyrightText: 2026 luminescq
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
import 'package:flutter/material.dart';

import '../../l10n/app_locale.dart';
import 'v2_icons.dart';
import 'v2_tokens.dart';

enum MobileTab { connection, logs, deploy, routing }

class V2BottomBar extends StatelessWidget {
  const V2BottomBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final MobileTab selected;
  final ValueChanged<MobileTab> onSelect;

  // Дизайн Saubol: белая pill-панель, выбранный пункт — тёмно-зелёный.
  static const Color _pillColor = Color(0xFFFFFFFF);
  static const Color _selectedColor = Color(0xFF1E7B36);
  static const Color _selectedFg = Color(0xFFFFFFFF);
  static const Color _idleFg = Color(0xFF8E9499);

  static String _svgFor(MobileTab tab) {
    switch (tab) {
      case MobileTab.connection:
        return V2Icons.house;
      case MobileTab.logs:
        return V2Icons.terminal;
      case MobileTab.deploy:
        return V2Icons.cloud;
      case MobileTab.routing:
        return V2Icons.routing;
    }
  }

  static String _labelFor(MobileTab tab) {
    switch (tab) {
      case MobileTab.connection:
        return S.mobTabConnection;
      case MobileTab.logs:
        return S.mobTabLogs;
      case MobileTab.deploy:
        return S.mobTabDeploy;
      case MobileTab.routing:
        return S.mobTabRouting;
    }
  }

  static String _shortLabelFor(MobileTab tab) {
    switch (tab) {
      case MobileTab.connection:
        return S.mobTabConnectionShort;
      case MobileTab.logs:
        return S.mobTabLogsShort;
      case MobileTab.deploy:
        return S.mobTabDeployShort;
      case MobileTab.routing:
        return S.mobTabRoutingShort;
    }
  }

  @override
  Widget build(BuildContext context) {
    const tabs = MobileTab.values;
    final selectedIndex = tabs.indexOf(selected).clamp(0, tabs.length - 1);

    return RepaintBoundary(
      child: Container(
        height: V2Sizes.bottomBarHeight,
        decoration: BoxDecoration(
          color: _pillColor,
          borderRadius: BorderRadius.circular(V2Radii.pill),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / tabs.length;
            final indicatorWidth =
                (tabWidth * 0.94).clamp(0.0, 90.0).toDouble();
            final indicatorLeft =
                (tabWidth * selectedIndex + (tabWidth - indicatorWidth) / 2)
                    .toDouble();

            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: indicatorLeft,
                  top: 0,
                  bottom: 0,
                  width: indicatorWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _selectedColor,
                      borderRadius: BorderRadius.circular(V2Radii.pill),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final tab in tabs)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(tab),
                          child: Semantics(
                            container: true,
                            label: _labelFor(tab),
                            selected: tab == selected,
                            button: true,
                            child: ExcludeSemantics(
                              child: Center(
                                child: AnimatedScale(
                                  scale: tab == selected ? 1.05 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOut,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      V2SvgIcon(
                                        svg: _svgFor(tab),
                                        size: 22,
                                        color: tab == selected
                                            ? _selectedFg
                                            : _idleFg,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _shortLabelFor(tab),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: V2Fonts.display,
                                          fontSize: 10.5,
                                          height: 1.1,
                                          fontWeight: FontWeight.w700,
                                          color: tab == selected
                                              ? _selectedFg
                                              : _idleFg,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
