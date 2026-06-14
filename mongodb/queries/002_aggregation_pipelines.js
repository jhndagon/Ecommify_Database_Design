const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);
const benchmarkSampleSize = 5000;
const benchmarkMaxTimeMs = 120000;

const reviewCategoryPipeline = [
  {
    $match: {
      "timeline.created_at": {
        $gte: ISODate("2018-01-01T00:00:00Z"),
        $lt: ISODate("2019-01-01T00:00:00Z"),
      },
      score: { $gte: 1 },
    },
  },
  { $limit: benchmarkSampleSize },
  {
    $lookup: {
      from: "product_catalog",
      localField: "product_id",
      foreignField: "product_id",
      as: "product",
    },
  },
  { $unwind: "$product" },
  {
    $group: {
      _id: "$product.category.name_english",
      reviews_count: { $sum: 1 },
      avg_score: { $avg: "$score" },
      text_reviews_count: { $sum: { $cond: ["$content.has_text", 1, 0] } },
      products: { $addToSet: "$product_id" },
    },
  },
  {
    $addFields: {
      category_name: { $ifNull: ["$_id", "uncategorized"] },
      products_count: { $size: "$products" },
      text_review_ratio: {
        $cond: [
          { $eq: ["$reviews_count", 0] },
          0,
          { $divide: ["$text_reviews_count", "$reviews_count"] },
        ],
      },
    },
  },
  {
    $project: {
      _id: 0,
      category_name: 1,
      reviews_count: 1,
      products_count: 1,
      avg_score: { $round: ["$avg_score", 2] },
      text_review_ratio: { $round: ["$text_review_ratio", 4] },
    },
  },
  { $sort: { avg_score: -1, reviews_count: -1 } },
  { $limit: 15 },
];

print("Review sentiment proxy by product category");
printjson(
  targetDb.product_reviews
    .explain("executionStats")
    .aggregate(reviewCategoryPipeline, {
      allowDiskUse: true,
      maxTimeMS: benchmarkMaxTimeMs,
    }),
);

const searchQualityPipeline = [
  {
    $match: {
      entity_type: "product",
      "ranking_signals.orders_count": { $gte: 1 },
    },
  },
  {
    $bucket: {
      groupBy: "$ranking_signals.avg_price",
      boundaries: [0, 25, 50, 100, 250, 500, 1000, 5000],
      default: "outlier_or_missing",
      output: {
        products_count: { $sum: 1 },
        avg_orders: { $avg: "$ranking_signals.orders_count" },
        avg_review_score: { $avg: "$ranking_signals.avg_review_score" },
      },
    },
  },
  {
    $addFields: {
      avg_orders: { $round: ["$avg_orders", 2] },
      avg_review_score: { $round: ["$avg_review_score", 2] },
    },
  },
  { $sort: { products_count: -1 } },
];

print("Search document quality by price bucket");
printjson(
  targetDb.search_documents
    .explain("executionStats")
    .aggregate(searchQualityPipeline, {
      allowDiskUse: true,
      maxTimeMS: benchmarkMaxTimeMs,
    }),
);
