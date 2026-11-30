import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_cart/app.dart';
import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/models/allergy.dart';
import 'package:smart_shopping_cart/services/app_session.dart';
import 'package:smart_shopping_cart/services/local_store.dart';

import 'support/fake_auth.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  final byId = {for (final p in demoProducts) p.id: p};

  test('allergen matching reads the product label text', () {
    expect(allergensInProduct(byId['P001']!, Allergen.values), [
      Allergen.milk,
    ]);
    expect(
      allergensInProduct(byId['P004']!, {Allergen.gluten, Allergen.soy}),
      [Allergen.gluten, Allergen.soy],
    );
    expect(allergensInProduct(byId['P004']!, {Allergen.treeNuts}), [
      Allergen.treeNuts,
    ]);
    expect(allergensInProduct(byId['P003']!, Allergen.values), isEmpty);
    // "nutrition" must not count as nuts.
    expect(allergensInProduct(byId['P002']!, {Allergen.treeNuts}), isEmpty);
  });

  testWidgets('profile first, then chain choice, then allergy warning', (
    tester,
  ) async {
    final store = MemoryStore();
    final session = AppSession(
      store: store,
      auth: FakeAuth(),
      guidedSetup: true,
    );
    await tester.pumpWidget(SmartShoppingApp(session: session));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-save')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('allergy-milk')));
    await tapVisible(tester, find.byKey(const Key('profile-save')));
    expect(store.read('smartcart.profile.allergies'), 'milk');

    await tapVisible(tester, find.byKey(const Key('store-supermarket')));
    await tapVisible(tester, find.byKey(const Key('chain-panda')));
    expect(session.supermarketChain, SupermarketChain.panda);
    expect(find.text('Panda'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('nav-products')));
    expect(find.byKey(const Key('allergy-chip-P001')), findsOneWidget);
    expect(find.byKey(const Key('allergy-chip-P003')), findsNothing);

    await tapVisible(tester, find.byKey(Key('add-${byId['P001']!.barcode}')));
    expect(find.byKey(const Key('allergy-dialog')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('allergy-remove')));
    expect(find.byKey(const Key('allergy-dialog')), findsNothing);
  });
}
