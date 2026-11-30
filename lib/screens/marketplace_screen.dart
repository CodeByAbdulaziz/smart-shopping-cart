import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_session.dart';
import '../widgets/common.dart';

/// A marketplace entry point with no store catalog or cart navigation.
class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F7),
        title: const Text(
          'SmartCart',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFF262B37),
          ),
        ),
        actions: [
          IconButton(
            key: const Key('marketplace-profile'),
            tooltip: context.tr('My profile'),
            icon: Badge(
              isLabelVisible: session.allergies.isNotEmpty,
              label: Text('${session.allergies.length}'),
              child: const Icon(Icons.person_outline_rounded),
            ),
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
          ),
          TextButton(
            key: const Key('marketplace-language'),
            onPressed: () => session.setLanguage(
              session.locale.languageCode == 'ar' ? 'en' : 'ar',
            ),
            child: Text(
              session.locale.languageCode == 'ar' ? 'English' : 'العربية',
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),
              const Eyebrow(
                'THE SMARTCART MARKETPLACE',
                color: Color(0xFF595271),
              ),
              const SizedBox(height: 16),
              LText(
                'One starting point.\nTwo places to shop.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: const Color(0xFF262B37),
                  fontSize: MediaQuery.sizeOf(context).width < 600 ? 34 : 56,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 18),
              const LText(
                'Choose your store and make yourself at home.',
                style: TextStyle(fontSize: 18, color: Color(0xFF596170)),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, box) {
                  final width = box.maxWidth >= 720
                      ? (box.maxWidth - 24) / 2
                      : box.maxWidth;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      _StoreChoice(
                        width: width,
                        store: 'supermarket',
                        title: 'Supermarket',
                        description:
                            'Everyday groceries and familiar favourites.',
                        action: 'Shop supermarket',
                        icon: Icons.local_grocery_store_outlined,
                        accent: const Color(0xFF176344),
                        background: const Color(0xFFE8F0E6),
                      ),
                      _StoreChoice(
                        width: width,
                        store: 'equipment',
                        title: 'Equipment & Electronics',
                        description:
                            'Tools, home equipment and useful devices.',
                        action: 'Explore equipment',
                        icon: Icons.precision_manufacturing_outlined,
                        accent: const Color(0xFF244C72),
                        background: const Color(0xFFE7EDF6),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              const InfoNote(
                'Two independent stores. Separate carts and saved products. No account needed.',
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreChoice extends StatelessWidget {
  const _StoreChoice({
    required this.width,
    required this.store,
    required this.title,
    required this.description,
    required this.action,
    required this.icon,
    required this.accent,
    required this.background,
  });
  final double width;
  final String store, title, description, action;
  final IconData icon;
  final Color accent, background;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 136,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 72, color: accent),
            ),
            const SizedBox(height: 24),
            LText(
              title,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 10),
            LText(
              description,
              style: const TextStyle(fontSize: 16, color: Color(0xFF596170)),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: Key('store-$store'),
              style: FilledButton.styleFrom(backgroundColor: accent),
              onPressed: () => Navigator.of(context).pushNamed(
                store == 'supermarket' && SessionScope.of(context).guidedSetup
                    ? '/supermarket/choose'
                    : '/$store',
              ),
              child: LText(action),
            ),
          ],
        ),
      ),
    ),
  );
}
