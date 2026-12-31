// SPDX-FileCopyrightText: 2026 luminescq
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
import 'package:flutter/material.dart';

import '../../l10n/app_locale.dart';
import '../modals/mobile_settings_dialogs.dart';
import '../widgets/v2_hero_card.dart';
import '../widgets/v2_tokens.dart';
import '../widgets/v2_top_bar.dart';
import '../widgets/v2_top_blur.dart';

class MobileAboutScreen extends StatelessWidget {
  const MobileAboutScreen({
    super.key,
    required this.version,
    required this.onBack,
  });

  final String version;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = V2ThemeScope.of(context);
    return V2ScrollHeaderScaffold(
      topBar: V2TopBar(onBack: onBack, title: S.mobAboutTitle),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          V2Sizes.screenPadding,
          V2Sizes.topBarHeight + 8,
          V2Sizes.screenPadding,
          V2Spacing.xxl,
        ),
        children: [
          V2HeroCard(
            title: S.mobAppName,
            version: version,
            onBadgeClick: () => showMobileVersionSheet(context, version),
          ),
          const SizedBox(height: V2Spacing.xl),
          Text(
            S.mobDesignBy,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: V2Fonts.accent,
              color: c.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
