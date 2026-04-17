#!/bin/bash

# Base64 encoded credentials: neo4j:secure-password-123
AUTH="bmVvNGo6c2VjdXJlLXBhc3N3b3JkLTEyMw=="
BASE_URL="http://localhost:7474/db/neo4j/tx"

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║            RUNNING ALL TEST QUERIES - ACTUAL RESULTS           ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Query 1: Check Keanu Reeves movies
echo "1️⃣  QUERY: Find Keanu Reeves Movies"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person {name: '\''Keanu Reeves'\''})-[:ACTED_IN]->(m:Movie) RETURN p.name AS actor, m.title AS movie"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

# Query 2: Find co-actors
echo "2️⃣  QUERY: Find Co-actors of Hugo Weaving in The Matrix"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie {title: '\''The Matrix'\''})<-[:ACTED_IN]-(p:Person) WHERE p.name <> '\''Hugo Weaving'\'' RETURN p.name AS co_actor ORDER BY p.name"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

# Query 3: All movies
echo "3️⃣  QUERY: All Movies"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie) RETURN m.title AS title, m.released AS year ORDER BY m.released"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

# Query 4: All people
echo "4️⃣  QUERY: All People (Actors/Directors/Producers)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person) RETURN p.name AS name, p.born AS born ORDER BY p.name"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

# Query 5: The Matrix cast
echo "5️⃣  QUERY: The Matrix Cast with Roles"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie {title: '\''The Matrix'\''})<-[r:ACTED_IN]-(p:Person) RETURN p.name AS actor, r.roles AS roles"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

# Query 6: Degree centrality
echo "6️⃣  QUERY: Top People by Connections (Degree Centrality)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person) WITH p, size((p)-[]-()) AS degree RETURN p.name AS name, degree ORDER BY degree DESC LIMIT 5"}]}' | jq '.results[0].data[] | .row' 2>/dev/null || echo "Error"
echo ""

echo "✅ All Queries Complete!"
