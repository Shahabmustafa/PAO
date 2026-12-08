import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao/core/theme/app_colors.dart';
import 'package:pao/features/home/data/product_store.dart';
import 'package:pao/features/home/domain/price_filter.dart';
import 'package:pao/features/home/domain/product.dart';
import 'package:pao/features/home/presentation/screens/category_products_screen.dart';
import 'package:pao/features/home/presentation/screens/home_screen.dart';
import 'package:pao/features/home/presentation/screens/product_detail_screen.dart';
import 'package:pao/features/home/presentation/widgets/price_badge.dart';
import 'package:pao/features/home/presentation/widgets/price_filter_switch.dart';
import 'package:pao/features/home/presentation/widgets/product_card.dart';

import '../helpers/fakes.dart';
import '../helpers/test_app.dart';

/// A product for the card and detail screens; null [price] means free.
Product item(
  String id,
  String name, {
  int? price,
  String category = 'Electronics',
}) => Product(
  id: id,
  name: name,
  category: category,
  color: AppColors.primary,
  price: price,
);

void main() {
  late FakePostRepository repo;

  setUpAll(() async {
    await initFakeSupabase();
    // HomeSectionsProvider starts the realtime sync; keep it off the network.
    ProductStore.startRealtimeSync(repository: FakePostRepository());
  });

  setUp(() {
    repo = FakePostRepository();
    ProductStore.items.value = []; // nothing cached from an earlier test
  });

  /// Lets the grids load and the cards finish their fade-in.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> pumpHome(WidgetTester tester) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(HomeScreen(postRepository: repo)));
    await settle(tester);
  }

  Future<void> tapFilter(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey('price-filter-$key')));
    await settle(tester);
  }

  group('HomeScreen price switch', () {
    testWidgets('shows All, Free and For Sale above the rows', (tester) async {
      repo.available = [makePost(id: '1', title: 'Headphones')];

      await pumpHome(tester);

      final switcher = find.byType(PriceFilterSwitch);
      expect(switcher, findsOneWidget);
      expect(
        find.descendant(of: switcher, matching: find.text('All')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: switcher, matching: find.text('Free')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: switcher, matching: find.text('For Sale')),
        findsOneWidget,
      );
    });

    testWidgets('For Sale shows priced items only, and All brings both back', (
      tester,
    ) async {
      repo.available = [
        makePost(id: '1', title: 'Headphones', price: 500),
        makePost(id: '2', title: 'Old Chair'),
      ];
      await pumpHome(tester);
      expect(find.text('Old Chair'), findsOneWidget);

      await tapFilter(tester, 'forSale');

      expect(repo.pageCalls.last.forSale, isTrue);
      expect(find.text('Old Chair'), findsNothing);
      expect(find.text('Headphones'), findsOneWidget);

      await tapFilter(tester, 'all');

      expect(repo.pageCalls.last.forSale, isNull);
      expect(find.text('Old Chair'), findsOneWidget);
      expect(find.text('Headphones'), findsOneWidget);
    });

    testWidgets('Free shows free items only', (tester) async {
      repo.available = [
        makePost(id: '1', title: 'Headphones', price: 500),
        makePost(id: '2', title: 'Old Chair'),
      ];
      await pumpHome(tester);

      await tapFilter(tester, 'free');

      expect(repo.pageCalls.last.forSale, isFalse);
      expect(find.text('Headphones'), findsNothing);
      expect(find.text('Old Chair'), findsOneWidget);
    });

    testWidgets('an empty result keeps the switch and says no products', (
      tester,
    ) async {
      repo.available = [makePost(id: '2', title: 'Old Chair')];
      await pumpHome(tester);

      await tapFilter(tester, 'forSale');

      expect(find.text('No products found'), findsOneWidget);
      expect(find.byType(PriceFilterSwitch), findsOneWidget);
      expect(
        tester.widget<PriceFilterSwitch>(find.byType(PriceFilterSwitch)).selected,
        PriceFilter.forSale,
      );
    });

    testWidgets('"View all" carries the selection to the category screen', (
      tester,
    ) async {
      repo.available = [
        makePost(id: '1', title: 'Headphones', price: 500),
        makePost(id: '2', title: 'Novel', category: 'Books', price: 300),
        makePost(id: '3', title: 'Free Book', category: 'Books'),
      ];
      await pumpHome(tester);
      await tapFilter(tester, 'forSale');

      final booksRow = find.ancestor(
        of: find.text('Books'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: booksRow.first, matching: find.text('View all')),
      );
      // Not pumpAndSettle: the cards' fade-in keeps frames coming.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }

      final categoryScreen = find.byType(CategoryProductsScreen);
      expect(categoryScreen, findsOneWidget);
      expect(repo.pageCalls.last.category, 'Books');
      expect(repo.pageCalls.last.forSale, isTrue);
      expect(
        tester
            .widget<PriceFilterSwitch>(
              find.descendant(
                of: categoryScreen,
                matching: find.byType(PriceFilterSwitch),
              ),
            )
            .selected,
        PriceFilter.forSale,
      );
      expect(
        find.descendant(of: categoryScreen, matching: find.text('Novel')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryScreen, matching: find.text('Free Book')),
        findsNothing,
      );
    });

    testWidgets('the category screen switch changes its own grid', (
      tester,
    ) async {
      repo.available = [
        makePost(id: '2', title: 'Novel', category: 'Books', price: 300),
        makePost(id: '3', title: 'Free Book', category: 'Books'),
      ];
      await pumpHome(tester);
      await tapFilter(tester, 'forSale');
      final booksRow = find.ancestor(
        of: find.text('Books'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: booksRow.first, matching: find.text('View all')),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      final categoryScreen = find.byType(CategoryProductsScreen);

      await tester.tap(
        find.descendant(
          of: categoryScreen,
          matching: find.byKey(const ValueKey('price-filter-free')),
        ),
      );
      await settle(tester);

      expect(repo.pageCalls.last.category, 'Books');
      expect(repo.pageCalls.last.forSale, isFalse);
      expect(
        find.descendant(of: categoryScreen, matching: find.text('Free Book')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryScreen, matching: find.text('Novel')),
        findsNothing,
      );
    });
  });

  group('ProductCard price badge', () {
    Future<void> pumpCard(WidgetTester tester, Product product) async {
      usePhoneSurface(tester);
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 260,
                child: ProductCard(product: product),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
    }

    testWidgets('a free item shows a green Free badge', (tester) async {
      await pumpCard(tester, item('1', 'Headphones'));

      expect(find.byType(PriceBadge), findsOneWidget);
      final badge = tester.widget<PriceBadge>(find.byType(PriceBadge));
      expect(badge.label, 'Free');
      expect(badge.color, AppColors.freeBadge);
      expect(find.text('Electronics'), findsOneWidget);
    });

    testWidgets('a priced item shows its price in a blue badge', (
      tester,
    ) async {
      await pumpCard(tester, item('1', 'Headphones', price: 1500));

      final badge = tester.widget<PriceBadge>(find.byType(PriceBadge));
      expect(badge.label, 'Rs 1,500');
      expect(badge.color, AppColors.saleBadge);
    });
  });

  group('ProductDetailScreen price chip', () {
    Future<void> pumpDetail(WidgetTester tester, Product product) async {
      usePhoneSurface(tester);
      await tester.pumpWidget(testApp(ProductDetailScreen(product: product)));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a free item shows only a green Free chip', (tester) async {
      await pumpDetail(tester, item('1', 'Headphones'));

      expect(find.byType(PriceBadge), findsOneWidget);
      final badge = tester.widget<PriceBadge>(find.byType(PriceBadge));
      expect(badge.label, 'Free');
      expect(badge.color, AppColors.freeBadge);
      expect(find.text('For Sale'), findsNothing);
    });

    testWidgets('a for-sale item shows its price and a blue For Sale chip', (
      tester,
    ) async {
      await pumpDetail(tester, item('1', 'Headphones', price: 1500));

      expect(find.text('Rs 1,500'), findsOneWidget);
      expect(find.byType(PriceBadge), findsOneWidget);
      final badge = tester.widget<PriceBadge>(find.byType(PriceBadge));
      expect(badge.label, 'For Sale');
      expect(badge.color, AppColors.saleBadge);
    });
  });
}
