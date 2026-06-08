const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);

function ensureCollection(name, validator) {
  const exists = targetDb.getCollectionNames().includes(name);
  const options = {
    validator,
    validationLevel: "moderate",
    validationAction: "error",
  };

  if (exists) {
    targetDb.runCommand({ collMod: name, ...options });
    return;
  }

  targetDb.createCollection(name, options);
}

ensureCollection("product_catalog", {
  $jsonSchema: {
    bsonType: "object",
    required: ["product_id", "category", "dimensions", "seller_ids", "catalog_metrics", "source"],
    properties: {
      product_id: { bsonType: "string" },
      category: {
        bsonType: "object",
        required: ["name"],
        properties: {
          name: { bsonType: ["string", "null"] },
          name_english: { bsonType: ["string", "null"] },
        },
      },
      dimensions: {
        bsonType: "object",
        properties: {
          weight_g: { bsonType: ["int", "long", "double", "null"] },
          length_cm: { bsonType: ["int", "long", "double", "null"] },
          height_cm: { bsonType: ["int", "long", "double", "null"] },
          width_cm: { bsonType: ["int", "long", "double", "null"] },
        },
      },
      content_profile: { bsonType: "object" },
      attributes: { bsonType: "object" },
      seller_ids: { bsonType: "array", items: { bsonType: "string" } },
      catalog_metrics: { bsonType: "object" },
      quality_flags: { bsonType: "object" },
      source: { bsonType: "object" },
    },
  },
});

ensureCollection("product_reviews", {
  $jsonSchema: {
    bsonType: "object",
    required: ["review_id", "order_id", "product_id", "score", "content", "timeline", "source"],
    properties: {
      review_id: { bsonType: "string" },
      order_id: { bsonType: "string" },
      product_id: { bsonType: "string" },
      customer_unique_id: { bsonType: ["string", "null"] },
      score: { bsonType: ["int", "long"], minimum: 1, maximum: 5 },
      content: {
        bsonType: "object",
        required: ["has_text"],
        properties: {
          title: { bsonType: ["string", "null"] },
          message: { bsonType: ["string", "null"] },
          language: { bsonType: ["string", "null"] },
          has_text: { bsonType: "bool" },
        },
      },
      timeline: { bsonType: "object" },
      tags: { bsonType: "array", items: { bsonType: "string" } },
      sentiment: { bsonType: "object" },
      moderation: { bsonType: "object" },
      source: { bsonType: "object" },
    },
  },
});

ensureCollection("customer_behavior_summary", {
  $jsonSchema: {
    bsonType: "object",
    required: ["customer_unique_id", "profile", "rfm", "preferences", "segments", "source"],
    properties: {
      customer_unique_id: { bsonType: "string" },
      profile: { bsonType: "object" },
      rfm: {
        bsonType: "object",
        required: ["orders_count", "lifetime_value", "avg_order_value"],
        properties: {
          orders_count: { bsonType: ["int", "long"] },
          lifetime_value: { bsonType: ["int", "long", "double", "decimal"] },
          avg_order_value: { bsonType: ["int", "long", "double", "decimal"] },
        },
      },
      preferences: { bsonType: "object" },
      logistics: { bsonType: "object" },
      segments: { bsonType: "array", items: { bsonType: "string" } },
      source: { bsonType: "object" },
    },
  },
});

ensureCollection("search_documents", {
  $jsonSchema: {
    bsonType: "object",
    required: ["entity_type", "entity_id", "title", "search_text", "filters", "ranking_signals", "source"],
    properties: {
      entity_type: { enum: ["product"] },
      entity_id: { bsonType: "string" },
      title: { bsonType: "string" },
      description: { bsonType: ["string", "null"] },
      search_text: { bsonType: "string" },
      tokens: { bsonType: "array", items: { bsonType: "string" } },
      category: { bsonType: "object" },
      seller_ids: { bsonType: "array", items: { bsonType: "string" } },
      filters: { bsonType: "object" },
      ranking_signals: { bsonType: "object" },
      source: { bsonType: "object" },
    },
  },
});

print(`Collections ready in database: ${databaseName}`);
