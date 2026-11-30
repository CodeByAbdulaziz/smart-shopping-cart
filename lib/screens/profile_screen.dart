import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/allergy.dart';
import '../services/app_session.dart';
import '../widgets/common.dart';

/// The shopper's allergy profile. Shown first for new shoppers and
/// editable later from the marketplace and settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.firstRun = false});
  final bool firstRun;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Set<Allergen>? _selected;

  Future<void> _save(AppSession session) async {
    await session.saveAllergies(_selected ?? session.allergies);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    // On first run the entry route swaps itself to the marketplace.
    if (!widget.firstRun && navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final selected = _selected ??= Set.of(session.allergies);
    const accent = Color(0xFFAA3737);
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F7),
        automaticallyImplyLeading: !widget.firstRun,
        title: const LText('My profile'),
        actions: [
          TextButton(
            key: const Key('profile-language'),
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
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.firstRun) ...[
                const Eyebrow('WELCOME TO SMARTCART', color: accent),
                const SizedBox(height: 12),
              ],
              LText(
                'Do you have any food allergies?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              const LText(
                'Select everything you are allergic to. We will warn you when a product mentions it.',
                style: TextStyle(fontSize: 16, color: Color(0xFF596170)),
              ),
              const SizedBox(height: 24),
              SurfaceCard(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final allergen in Allergen.values)
                      FilterChip(
                        key: Key('allergy-${allergen.name}'),
                        label: LText(allergen.label),
                        selected: selected.contains(allergen),
                        selectedColor: const Color(0xFFF8E1E1),
                        checkmarkColor: accent,
                        onSelected: (value) => setState(
                          () => value
                              ? selected.add(allergen)
                              : selected.remove(allergen),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('profile-save'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => _save(session),
                icon: const Icon(Icons.check_rounded),
                label: LText(
                  selected.isEmpty ? 'I have no allergies' : 'Save my profile',
                ),
              ),
              const SizedBox(height: 18),
              const InfoNote(
                'Warnings are a reminder only. Always read the allergen information on the package.',
                icon: Icons.health_and_safety_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets the shopper pick which supermarket chain they are shopping at.
class SupermarketPickerScreen extends StatelessWidget {
  const SupermarketPickerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F7),
        title: const LText('Choose your supermarket'),
      ),
      body: SafeArea(
        child: PageBody(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LText(
                'Where are you shopping today?',
                style: TextStyle(fontSize: 18, color: Color(0xFF596170)),
              ),
              const SizedBox(height: 20),
              for (final chain in SupermarketChain.values) ...[
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('chain-${chain.name}'),
                    onTap: () {
                      session.chooseSupermarket(chain);
                      Navigator.of(context).pushReplacementNamed('/supermarket');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: session.supermarketChain == chain
                              ? Color(chain.color)
                              : const Color(0xFFE3E6EC),
                          width: session.supermarketChain == chain ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Color(chain.color),
                            child: const Icon(
                              Icons.local_grocery_store_outlined,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: LText(
                              chain.label,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(chain.color),
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Short reusable warning shown on product details.
class AllergyBanner extends StatelessWidget {
  const AllergyBanner(this.allergens, {super.key});
  final List<Allergen> allergens;
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('allergy-banner'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFF8E1E1),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFAA3737)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: Color(0xFFAA3737)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            allergyMessage(context, allergens),
            style: const TextStyle(
              color: Color(0xFF7A1F1F),
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

String allergyMessage(BuildContext context, List<Allergen> allergens) {
  final names = allergens.map((a) => context.tr(a.label)).join('، ');
  return AppStrings.of(context).isArabic
      ? 'تنبيه حساسية: هذا المنتج يذكر $names وهي موجودة في ملفك الشخصي.'
      : 'Allergy warning: this product mentions ${names.replaceAll('، ', ', ')}, which is in your profile.';
}
