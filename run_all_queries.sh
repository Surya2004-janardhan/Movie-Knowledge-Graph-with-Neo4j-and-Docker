#!/bin/bash

AUTH_HEADER="Authorization: Basic bmVvNGo6c2VjdXJlLXBhc3N3b3JkLTEyMw=="
URL="http://localhost:7474/db/neo4j/tx"

echo "════════════════════════════════════════════════════════════════"
echo "             RUNNING ALL QUERIES FROM TERMINAL"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Query 1: Find Keanu Reeves movies
echo "QUERY 1: Find Keanu Reeves Movies"
echo "CYPHER: MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie) RETURN m.title"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (p:Person {name: '\''Keanu Reeves'\''})-[:ACTED_IN]->(m:Movie) RETURN m.title"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -20
echo ""
echo ""

# Query 2: Find co-actors
echo "QUERY 2: Find Co-actors in The Matrix (excluding Hugo Weaving)"
echo "CYPHER: MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person) WHERE p.name <> 'Hugo Weaving' RETURN p.name"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (m:Movie {title: '\''The Matrix'\''})<-[:ACTED_IN]-(p:Person) WHERE p.name <> '\''Hugo Weaving'\'' RETURN p.name"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -20
echo ""
echo ""

# Query 3: All movies
echo "QUERY 3: All Movies in Database"
echo "CYPHER: MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -20
echo ""
echo ""

# Query 4: All people
echo "QUERY 4: All People in Database"
echo "CYPHER: MATCH (p:Person) RETURN p.name, p.born ORDER BY p.name"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (p:Person) RETURN p.name, p.born ORDER BY p.name"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -30
echo ""
echo ""

# Query 5: The Matrix cast with roles
echo "QUERY 5: The Matrix Cast with Roles"
echo "CYPHER: MATCH (m:Movie {title: 'The Matrix'})<-[r:ACTED_IN]-(p:Person) RETURN p.name, r.roles"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (m:Movie {title: '\''The Matrix'\''})<-[r:ACTED_IN]-(p:Person) RETURN p.name, r.roles"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -25
echo ""
echo ""

# Query 6: Degree centrality
echo "QUERY 6: Top 5 People by Connections (Degree Centrality)"
echo "CYPHER: MATCH (p:Person) WITH p, size((p)-[]-()) AS degree RETURN p.name, degree ORDER BY degree DESC LIMIT 5"
echo "────────────────────────────────────────────────────────────────"
curl -s -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "$AUTH_HEADER" \
  -d '{"statements":[{"statement":"MATCH (p:Person) WITH p, size((p)-[]-()) AS degree RETURN p.name, degree ORDER BY degree DESC LIMIT 5"}]}' \
  | python3 -m json.tool 2>/dev/null | grep -A 100 '"data"' | head -20
echo ""
echo ""

echo "════════════════════════════════════════════════════════════════"
echo "                    ALL QUERIES COMPLETE"
echo "════════════════════════════════════════════════════════════════"
