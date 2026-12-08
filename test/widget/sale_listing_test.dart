import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao/core/theme/app_colors.dart';
import 'package:pao/features/add_item/data/model/post_model.dart';
import 'package:pao/features/add_item/presentation/screens/add_item_screen.dart';
import 'package:pao/features/home/data/product_store.dart';
import 'package:pao/features/home/domain/product.dart';
import 'package:pao/features/home/presentation/widgets/product_card.dart';

import '../helpers/fakes.dart';
import '../helpers/test_app.dart';

const _sofa = Product(
  id: 'p1',
  name: 'Sofa',
  category: 'Home & Living',
  color: AppColors.primary,
  price: 15000,
);

void main() {
  setUpAll(initFakeSupabase);

  test('price survives the post -> product mapping and JSON', () {
    final post = PostModel.fromJson({...postJson(), 'price': 1500});

    expect(post.price, 1500);
    expect(post.toJson()['price'], 1500);
    expect(ProductStore.productFromPost(post).price, 1500);
    expect(PostModel.fromJson(postJson()).price, isNull);
  });

  testWidgets('a card shows the price, or Free', (tester) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: SizedBox(width: 200, child: ProductCard(product: _sofa)),
        ),
      ),
    );
    expect(find.text('Rs 15,000'), findsOneWidget);
    expect(find.text('Free'), findsNothing);
  });

  testWidgets('the price field appears only for a sale and is required', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AddItemScreen()));
    expect(find.text('Price (Rs)'), findsNothing);

    await tester.ensureVisible(find.text('For Sale'));
    await tester.tap(find.text('For Sale'));
    await tester.pump();
    expect(find.text('Price (Rs)'), findsOneWidget);

    await tester.ensureVisible(find.text('Post for Sale'));
    await tester.tap(find.text('Post for Sale'));
    await tester.pump();
    expect(find.text('Enter a price greater than 0'), findsOneWidget);
  });

  testWidgets('editing a sale post is pre-filled with its price', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AddItemScreen(product: _sofa)));

    expect(find.text('15000'), findsOneWidget);
  });
}
