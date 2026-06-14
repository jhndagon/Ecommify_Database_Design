const databaseName = process.env.MONGODB_DATABASE || db.getName();
const targetDb = db.getSiblingDB(databaseName);

const collections = [
  "product_catalog",
  "product_reviews",
  "customer_behavior_summary",
  "search_documents",
];

print("DATABASE STATS");
printjson(targetDb.stats());

print("INDEX USAGE");
for (const collectionName of collections) {
  const indexUsage = targetDb
    .getCollection(collectionName)
    .aggregate([
      { $indexStats: {} },
      {
        $project: {
          _id: 0,
          collection: { $literal: collectionName },
          index: "$name",
          accesses: "$accesses.ops",
          since: "$accesses.since",
        },
      },
      { $sort: { accesses: -1, index: 1 } },
    ])
    .toArray();

  printjson(indexUsage);
}

print("SERVER OPERATION COUNTERS");
try {
  const status = targetDb.adminCommand({ serverStatus: 1 });
  printjson({
    opcounters: status.opcounters,
    network: status.network,
    connections: status.connections,
  });
} catch (error) {
  printjson({
    status: "unavailable_on_current_tier",
    message: error.message,
  });
}
