const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);

targetDb.runCommand({
  createIndexes: "product_catalog",
  indexes: [
  {
    key: { product_id: 1 },
    name: "ux_product_catalog_product_id",
    unique: true,
  },
  {
    key: {
      "category.name": 1,
      "catalog_metrics.avg_review_score": -1,
      "catalog_metrics.avg_price": 1,
    },
    name: "idx_product_catalog_category_score_price",
  },
  {
    key: { seller_ids: 1, "catalog_metrics.order_items_count": -1 },
    name: "idx_product_catalog_seller_items",
  },
  {
    key: { "catalog_metrics.avg_review_score": -1 },
    name: "idx_product_catalog_reviewed_partial",
    partialFilterExpression: { "catalog_metrics.avg_review_score": { $type: "number" } },
  },
  {
    key: { "attributes.$**": 1 },
    name: "idx_product_catalog_attributes_wildcard",
  },
  ],
});

targetDb.runCommand({
  createIndexes: "product_reviews",
  indexes: [
  {
    key: { review_id: 1, order_id: 1, product_id: 1 },
    name: "ux_product_reviews_review_order_product",
    unique: true,
  },
  {
    key: { "timeline.created_at": 1, score: 1 },
    name: "idx_product_reviews_created_score",
  },
  {
    key: { customer_unique_id: 1, "timeline.created_at": -1 },
    name: "idx_product_reviews_customer_created",
  },
  {
    key: { product_id: 1, score: -1, "timeline.created_at": -1 },
    name: "idx_product_reviews_product_text_score_created",
    partialFilterExpression: { "content.has_text": true },
  },
  {
    key: { "content.message": "text", "content.title": "text", tags: "text" },
    name: "idx_product_reviews_text_search",
    default_language: "portuguese",
    language_override: "__mongo_text_language",
  },
  ],
});

targetDb.runCommand({
  createIndexes: "customer_behavior_summary",
  indexes: [
  {
    key: { customer_unique_id: 1 },
    name: "ux_customer_behavior_unique_id",
    unique: true,
  },
  {
    key: { segments: 1, "rfm.last_purchase_at": -1 },
    name: "idx_customer_behavior_segment_recency",
  },
  {
    key: { "preferences.top_categories.category_name": 1 },
    name: "idx_customer_behavior_top_categories",
  },
  {
    key: { "rfm.lifetime_value": -1 },
    name: "idx_customer_behavior_lifetime_value",
    partialFilterExpression: { "rfm.orders_count": { $gte: 2 } },
  },
  ],
});

targetDb.runCommand({
  createIndexes: "search_documents",
  indexes: [
  {
    key: { entity_type: 1, entity_id: 1 },
    name: "ux_search_documents_entity",
    unique: true,
  },
  {
    key: { search_text: "text", title: "text", description: "text" },
    name: "idx_search_documents_text",
    default_language: "portuguese",
    weights: { title: 5, search_text: 3, description: 1 },
  },
  {
    key: { entity_type: 1, "category.name": 1, "ranking_signals.orders_count": -1 },
    name: "idx_search_documents_category_rank",
  },
  {
    key: {
      entity_type: 1,
      "ranking_signals.orders_count": 1,
      "ranking_signals.avg_price": 1,
    },
    name: "idx_search_documents_demand_price",
  },
  {
    key: { "filters.state_available": 1, "filters.price_bucket": 1 },
    name: "idx_search_documents_state_price_bucket",
  },
  {
    key: { "ranking_signals.avg_review_score": -1, "ranking_signals.orders_count": -1 },
    name: "idx_search_documents_quality_rank_partial",
    partialFilterExpression: { "ranking_signals.avg_review_score": { $type: "number" } },
  },
  ],
});

print(`Indexes ready in database: ${databaseName}`);
