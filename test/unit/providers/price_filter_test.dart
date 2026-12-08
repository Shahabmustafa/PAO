import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pao/core/realtime/realtime_event.dart';
import 'package:pao/features/add_item/data/model/post_model.dart';
import 'package:pao/features/auth/data/model/user_model.dart';
import 'package:pao/features/home/data/product_store.dart';
import 'package:pao/features/home/domain/filter_options.dart';
import 'package:pao/features/home/domain/price_filter.dart';
import 'package:pao/features/home/presentation/provider/home_provider.dart';
import 'package:pao/features/home/presentation/provider/home_sections_provider.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_app.dart';

/// A post with an asking price (for sale).
PostModel sale(String id, {String category = 'Electronics'}) => makePost(
  id: id,
  title: 'Sale $id',
  category: category,
  price: 1500,
);

/// A post without a price (free).
PostModel free(String id, {String category = 'Electronics'}) =>
    makePost(id: id, title: 'Free $id', category: category);

void main() {
  late FakeAuthRepository auth;
  late FakePostRepository posts;
  HomeProvider? provider;
  HomeSectionsProvider? sections;
  // The realtime channel ProductStore listens to; tests push events into it.
  final realtime = FakePostRepository();

  setUpAll(() async {
    await initFakeSupabase();
    ProductStore.startRealtimeSync(repository: realtime);
  });

  tearDownAll(ProductStore.stopRealtimeSync);

  setUp(() {
    auth = FakeAuthRepository(user: const UserModel(id: 'me'));
    posts = FakePostRepository();
    ProductStore.items.value = []; // nothing cached from an earlier test
  });

  tearDown(() {
    provider?.dispose();
    sections?.dispose();
    provider = null;
    sections = null;
  });

  void push(RealtimeEvent<PostModel> event) =>
      realtime.postsController!.add(event);

  Future<HomeProvider> createFeed({
    PriceFilter priceFilter = PriceFilter.all,
  }) async {
    provider = HomeProvider(
      authRepository: auth,
      postRepository: posts,
      priceFilter: priceFilter,
      searchDebounce: Duration.zero,
    );
    await pumpEventQueue();
    return provider!;
  }

  Future<HomeSectionsProvider> createSections({
    PriceFilter priceFilter = PriceFilter.all,
  }) async {
    sections = HomeSectionsProvider(
      authRepository: auth,
      postRepository: posts,
      priceFilter: priceFilter,
    );
    await pumpEventQueue();
    return sections!;
  }

  List<String> names() => provider!.products.map((p) => p.name).toList();

  List<String> ids(String category) =>
      sections!.productsOf(category).map((p) => p.id).toList();

  group('PriceFilter', () {
    test('asks the server for both kinds, free only, or for sale only', () {
      expect(PriceFilter.all.forSaleQuery, isNull);
      expect(PriceFilter.free.forSaleQuery, isFalse);
      expect(PriceFilter.forSale.forSaleQuery, isTrue);
    });

    test('a free item has no price, a for-sale item has one', () {
      expect(PriceFilter.all.matches(null), isTrue);
      expect(PriceFilter.all.matches(1500), isTrue);
      expect(PriceFilter.free.matches(null), isTrue);
      expect(PriceFilter.free.matches(1500), isFalse);
      expect(PriceFilter.forSale.matches(1500), isTrue);
      expect(PriceFilter.forSale.matches(null), isFalse);
    });
  });

  group('HomeProvider price filter', () {
    test('the default is All and sends no forSale flag', () async {
      await createFeed();

      expect(provider!.priceFilter, PriceFilter.all);
      expect(posts.pageCalls.first.forSale, isNull);
    });

    test('Free fetches only free posts', () async {
      posts.available = [sale('s1'), free('f1'), free('f2')];

      await createFeed(priceFilter: PriceFilter.free);

      expect(posts.pageCalls.first.forSale, isFalse);
      expect(names(), ['Free f1', 'Free f2']);
    });

    test('For Sale fetches only posts with a price', () async {
      posts.available = [sale('s1'), free('f1'), sale('s2')];

      await createFeed(priceFilter: PriceFilter.forSale);

      expect(posts.pageCalls.first.forSale, isTrue);
      expect(names(), ['Sale s1', 'Sale s2']);
    });

    test('setPriceFilter reloads the first page with the new flag', () async {
      posts.available = [sale('s1'), free('f1')];
      await createFeed();
      final before = posts.pageCalls.length;

      provider!.setPriceFilter(PriceFilter.forSale);
      await pumpEventQueue();

      expect(posts.pageCalls.length, greaterThan(before));
      expect(posts.pageCalls.last.forSale, isTrue);
      expect(posts.pageCalls.last.afterId, isNull);
      expect(names(), ['Sale s1']);
    });

    test('choosing the same filter again does not refetch', () async {
      await createFeed(priceFilter: PriceFilter.free);
      final calls = posts.pageCalls.length;

      provider!.setPriceFilter(PriceFilter.free);
      await pumpEventQueue();

      expect(posts.pageCalls, hasLength(calls));
    });

    test('the flag combines with the category filter', () async {
      posts.available = [
        sale('s1', category: 'Books'),
        free('f1', category: 'Books'),
        sale('s2'),
      ];
      await createFeed();
      provider!.applyFilters(const FilterOptions(category: 'Books'));
      await pumpEventQueue();

      provider!.setPriceFilter(PriceFilter.forSale);
      await pumpEventQueue();

      expect(posts.pageCalls.last.category, 'Books');
      expect(posts.pageCalls.last.forSale, isTrue);
      expect(names(), ['Sale s1']);
    });

    test('paging keeps the filter', () async {
      posts.available = [
        for (var i = 1; i <= 25; i++) sale('s$i'),
        for (var i = 1; i <= 5; i++) free('f$i'),
      ];
      await createFeed(priceFilter: PriceFilter.forSale);
      expect(provider!.products, hasLength(20));

      await provider!.loadMore();

      expect(posts.pageCalls.last.forSale, isTrue);
      expect(posts.pageCalls.last.afterId, 's20');
      expect(provider!.products, hasLength(25));
      expect(names().every((n) => n.startsWith('Sale')), isTrue);
    });

    test('cached posts are not shown under a price filter', () async {
      ProductStore.items.value = [
        ProductStore.productFromPost(free('c1')),
      ];
      posts.pageGate = Completer<void>();
      posts.available = [sale('s1')];

      await createFeed(priceFilter: PriceFilter.forSale);

      expect(provider!.products, isEmpty, reason: 'waits for the server');
      expect(provider!.isLoading, isTrue);

      posts.pageGate!.complete();
      await pumpEventQueue();

      expect(names(), ['Sale s1']);
    });

    test('a late first page for the old filter is dropped', () async {
      posts.available = [sale('s1'), free('f1')];
      posts.pageGate = Completer<void>();
      await createFeed();
      final held = posts.pageGate!;
      posts.pageGate = null;

      provider!.setPriceFilter(PriceFilter.forSale);
      await pumpEventQueue();
      expect(names(), ['Sale s1']);

      held.complete(); // the All answer arrives late
      await pumpEventQueue();

      expect(names(), ['Sale s1']);
      expect(provider!.isLoading, isFalse);
    });

    test('a late next page for the old filter is dropped', () async {
      posts.available = [
        for (var i = 1; i <= 25; i++) sale('s$i'),
        for (var i = 1; i <= 5; i++) free('f$i'),
      ];
      await createFeed();
      posts.pageGate = Completer<void>();
      provider!.loadMore(); // All, next page, held
      await pumpEventQueue();
      final held = posts.pageGate!;
      posts.pageGate = null;

      provider!.setPriceFilter(PriceFilter.free);
      await pumpEventQueue();
      expect(names(), ['Free f1', 'Free f2', 'Free f3', 'Free f4', 'Free f5']);

      held.complete();
      await pumpEventQueue();

      expect(names(), ['Free f1', 'Free f2', 'Free f3', 'Free f4', 'Free f5']);
    });

    test('hasActiveSearch is true under a price filter; clearSearch resets',
        () async {
      await createFeed();
      expect(provider!.hasActiveSearch, isFalse);

      provider!.setPriceFilter(PriceFilter.free);
      expect(provider!.hasActiveSearch, isTrue);

      provider!.clearSearch();
      await pumpEventQueue();

      expect(provider!.priceFilter, PriceFilter.all);
      expect(posts.pageCalls.last.forSale, isNull);
    });

    group('live posts', () {
      test('a free post posted live is hidden under For Sale', () async {
        posts.available = [sale('s1')];
        await createFeed(priceFilter: PriceFilter.forSale);

        push(insertEvent('f9', free('f9')));
        await pumpEventQueue();

        expect(names(), ['Sale s1']);
      });

      test('a priced post posted live is added under For Sale', () async {
        posts.available = [sale('s1')];
        await createFeed(priceFilter: PriceFilter.forSale);

        push(insertEvent('s9', sale('s9')));
        await pumpEventQueue();

        expect(names(), ['Sale s9', 'Sale s1']);
      });

      test('a free post edited to a price leaves the Free feed', () async {
        posts.available = [free('f1')];
        await createFeed(priceFilter: PriceFilter.free);

        // Edited: now has a price, so it no longer belongs under Free.
        push(updateEvent('f1', sale('f1')));
        await pumpEventQueue();

        expect(names(), isEmpty);
      });

      test('a sale post edited to free leaves the For Sale feed', () async {
        posts.available = [sale('s1'), sale('s2')];
        await createFeed(priceFilter: PriceFilter.forSale);

        push(updateEvent('s1', free('s1')));
        await pumpEventQueue();

        expect(names(), ['Sale s2']);
      });

      test('a free post edited to a price joins the For Sale feed', () async {
        // Not loaded yet: the edit is the first time the feed sees it.
        posts.available = [];
        await createFeed(priceFilter: PriceFilter.forSale);

        push(updateEvent('f1', sale('f1')));
        await pumpEventQueue();

        expect(names(), ['Sale f1'], reason: 'an edit that starts matching');
      });

      test('a priced post edited to free joins the Free feed', () async {
        posts.available = [];
        await createFeed(priceFilter: PriceFilter.free);

        push(updateEvent('s1', free('s1')));
        await pumpEventQueue();

        expect(names(), ['Free s1'], reason: 'an edit that starts matching');
      });
    });
  });

  group('HomeSectionsProvider price filter', () {
    test('every row request carries the filter', () async {
      await createSections(priceFilter: PriceFilter.free);

      expect(posts.pageCalls, isNotEmpty);
      expect(posts.pageCalls.every((call) => call.forSale == false), isTrue);
    });

    test('the default All sends no forSale flag', () async {
      await createSections();

      expect(posts.pageCalls, isNotEmpty);
      expect(posts.pageCalls.every((call) => call.forSale == null), isTrue);
    });

    test('rows show only products of the filter', () async {
      posts.available = [
        sale('s1'),
        free('f1'),
        sale('b1', category: 'Books'),
        free('b2', category: 'Books'),
      ];

      await createSections(priceFilter: PriceFilter.forSale);

      expect(ids('Electronics'), ['s1']);
      expect(ids('Books'), ['b1']);
    });

    test('switching empties the rows at once, then refetches', () async {
      posts.available = [sale('s1'), free('f1')];
      await createSections();
      expect(ids('Electronics'), ['s1', 'f1']);

      sections!.setPriceFilter(PriceFilter.free);
      expect(ids('Electronics'), isEmpty,
          reason: 'old products never show under the new filter');

      await pumpEventQueue();
      expect(ids('Electronics'), ['f1']);
      expect(posts.pageCalls.last.forSale, isFalse);
    });

    test('setting the same filter does nothing', () async {
      await createSections(priceFilter: PriceFilter.free);
      final calls = posts.pageCalls.length;

      sections!.setPriceFilter(PriceFilter.free);
      await pumpEventQueue();

      expect(posts.pageCalls, hasLength(calls));
    });

    test('a late answer for the old filter is dropped', () async {
      posts.available = [sale('s1'), free('f1')];
      posts.pageGate = Completer<void>();
      await createSections();
      final held = posts.pageGate!;
      posts.pageGate = null;

      sections!.setPriceFilter(PriceFilter.forSale);
      await pumpEventQueue();
      expect(ids('Electronics'), ['s1']);

      held.complete(); // the All answers arrive late
      await pumpEventQueue();

      expect(ids('Electronics'), ['s1']);
      expect(sections!.isLoading, isFalse);
    });

    test('cached products are not shown under a price filter', () async {
      ProductStore.items.value = [ProductStore.productFromPost(free('c1'))];
      posts.pageGate = Completer<void>();
      posts.available = [sale('s1')];

      await createSections(priceFilter: PriceFilter.forSale);

      expect(ids('Electronics'), isEmpty, reason: 'waits for the server');
      expect(sections!.isLoading, isTrue);

      posts.pageGate!.complete();
      await pumpEventQueue();

      expect(ids('Electronics'), ['s1']);
    });

    test('cached products are shown right away under All', () async {
      ProductStore.items.value = [ProductStore.productFromPost(free('c1'))];
      posts.pageGate = Completer<void>();

      await createSections();

      expect(ids('Electronics'), ['c1']);
      posts.pageGate!.complete();
      await pumpEventQueue();
    });

    group('live posts', () {
      test('a free post posted live is not added to a For Sale row', () async {
        posts.available = [sale('s1')];
        await createSections(priceFilter: PriceFilter.forSale);

        push(insertEvent('f9', free('f9')));
        await pumpEventQueue();

        expect(ids('Electronics'), ['s1']);
      });

      test('a priced post posted live goes first in its For Sale row',
          () async {
        posts.available = [sale('s1')];
        await createSections(priceFilter: PriceFilter.forSale);

        push(insertEvent('s9', sale('s9')));
        await pumpEventQueue();

        expect(ids('Electronics'), ['s9', 's1']);
      });

      test('a sale post edited to free leaves the For Sale row', () async {
        posts.available = [sale('s1'), sale('s2')];
        await createSections(priceFilter: PriceFilter.forSale);

        push(updateEvent('s1', free('s1')));
        await pumpEventQueue();

        expect(ids('Electronics'), ['s2']);
      });

      test('a free post edited to a price joins the For Sale row', () async {
        posts.available = [];
        await createSections(priceFilter: PriceFilter.forSale);

        push(updateEvent('f1', sale('f1')));
        await pumpEventQueue();

        expect(ids('Electronics'), ['f1'],
            reason: 'an edit that starts matching');
      });
    });
  });
}
