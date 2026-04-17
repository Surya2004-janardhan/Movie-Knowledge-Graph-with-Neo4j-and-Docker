#!/bin/bash

AUTH="Authorization: Basic bmVvNGo6c2VjdXJlLXBhc3N3b3JkLTEyMw=="
URL="http://localhost:7474/db/neo4j/tx"

echo "🌱 SEEDING DATABASE WITH INITIAL DATA..."
echo ""

# Read seed.cypher file
SEED_CONTENT=$(cat init/seed.cypher)

# Execute the entire seed script
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH" \
  -d "{\"statements\":[{\"statement\":\"$SEED_CONTENT\"}]}" \
  | python3 -m json.tool 2>/dev/null

echo ""
echo "✅ SEEDING COMPLETE!"
