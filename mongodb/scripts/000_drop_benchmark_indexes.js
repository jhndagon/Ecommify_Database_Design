const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);

const benchmarkCollections = [
  "product_catalog",
  "product_reviews",
  "customer_behavior_summary",
  "search_documents",
];

for (const collectionName of benchmarkCollections) {
  const collection = targetDb.getCollection(collectionName);
  const existingIndexes = collection.getIndexes();

  for (const index of existingIndexes) {
    if (index.name !== "_id_") {
      collection.dropIndex(index.name);
    }
  }

  printjson({
    collection: collectionName,
    remainingIndexes: collection.getIndexes().map((index) => index.name),
  });
}
