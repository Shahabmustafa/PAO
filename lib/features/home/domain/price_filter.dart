/// Which items the feed shows. Free items have no price.
enum PriceFilter {
  all,
  free,
  forSale;

  /// The `forSale` argument of the posts query; null asks for both.
  bool? get forSaleQuery => switch (this) {
    PriceFilter.all => null,
    PriceFilter.free => false,
    PriceFilter.forSale => true,
  };

  /// Whether an item with this [price] belongs under the filter.
  bool matches(int? price) =>
      forSaleQuery == null || forSaleQuery == (price != null);
}
