#!/bin/bash

AUTH="bmVvNGo6c2VjdXJlLXBhc3N3b3JkLTEyMw=="
BASE_URL="http://localhost:7474/db/neo4j/tx"

echo "🎬 QUERY 1: Keanu Reeves Movies"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person {name: '\''Keanu Reeves'\''})-[:ACTED_IN]->(m:Movie) RETURN p.name AS actor, m.title AS movie"}]}' | grep -o '"row":\[\[[^]]*\]\]' | head -3

echo ""
echo "👥 QUERY 2: Co-actors (not Hugo Weaving)"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie {title: '\''The Matrix'\''})<-[:ACTED_IN]-(p:Person) WHERE p.name <> '\''Hugo Weaving'\'' RETURN p.name"}]}' | grep -o '"row":\[\[[^]]*\]\]' 

echo ""
echo "🎞️  QUERY 3: All Movies"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie) RETURN m.title"}]}' | grep -o '"row":\[\[[^]]*\]\]'

echo ""
echo "🎭 QUERY 4: All People"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person) RETURN p.name"}]}' | grep -o '"row":\[\[[^]]*\]\]'

echo ""
echo "⭐ QUERY 5: Matrix Cast with Roles"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (m:Movie {title: '\''The Matrix'\''})<-[r:ACTED_IN]-(p:Person) RETURN p.name, r.roles"}]}' | grep -o '"row":\[\[[^\]]*\]\]' | head -5

echo ""
echo "📊 QUERY 6: Degree Centrality"
curl -s -X POST "$BASE_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Basic $AUTH" \
  -d '{"statements": [{"statement": "MATCH (p:Person) WITH p, size((p)-[]-()) AS degree RETURN p.name, degree ORDER BY degree DESC LIMIT 5"}]}' | grep -o '"row":\[\[[^\]]*\]\]'
