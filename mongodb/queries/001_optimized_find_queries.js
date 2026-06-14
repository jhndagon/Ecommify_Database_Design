const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);

print("product_catalog category/rating query");
printjson(
  targetDb.product_catalog
    .find(
      {
        "category.name": "beleza_saude",
        "catalog_metrics.avg_price": { $gte: 25, $lte: 250 },
      },
      {
        _id: 0,
        product_id: 1,
        "category.name": 1,
        "catalog_metrics.avg_price": 1,
        "catalog_metrics.avg_review_score": 1,
      },
    )
    .sort({ "catalog_metrics.avg_review_score": -1, "catalog_metrics.avg_price": 1 })
    .limit(20)
    .explain("executionStats"),
);

print("product_reviews text-bearing reviews by product");
printjson(
  targetDb.product_reviews
    .find(
      {
        product_id: "99a4788cb24856965c36a24e339b6058",
        "content.has_text": true,
      },
      {
        _id: 0,
        review_id: 1,
        order_id: 1,
        product_id: 1,
        score: 1,
        "timeline.created_at": 1,
      },
    )
    .sort({ score: -1, "timeline.created_at": -1 })
    .limit(25)
    .explain("executionStats"),
);

print("search_documents category rank query");
printjson(
  targetDb.search_documents
    .find(
      {
        entity_type: "product",
        "category.name": "moveis_decoracao",
      },
      {
        _id: 0,
        entity_id: 1,
        title: 1,
        "ranking_signals.orders_count": 1,
        "ranking_signals.avg_review_score": 1,
      },
    )
    .sort({ "ranking_signals.orders_count": -1 })
    .limit(20)
    .explain("executionStats"),
);

print("customer segment and recency query");
printjson(
  targetDb.customer_behavior_summary
    .find(
      {
        segments: "repeat",
        "rfm.last_purchase_at": { $gte: ISODate("2018-01-01T00:00:00Z") },
      },
      {
        _id: 0,
        customer_unique_id: 1,
        "rfm.last_purchase_at": 1,
        "rfm.orders_count": 1,
        "rfm.lifetime_value": 1,
      },
    )
    .sort({ "rfm.last_purchase_at": -1 })
    .limit(25)
    .explain("executionStats"),
);
