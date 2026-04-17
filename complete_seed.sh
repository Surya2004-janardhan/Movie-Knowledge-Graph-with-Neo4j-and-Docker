#!/bin/bash

AUTH="Authorization: Basic bmVvNGo6c2VjdXJlLXBhc3N3b3JkLTEyMw=="
URL="http://localhost:7474/db/neo4j/tx"

echo "🌱 CREATING CONSTRAINTS..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"CREATE CONSTRAINT person_name IF NOT EXISTS FOR (p:Person) REQUIRE p.name IS UNIQUE"},{"statement":"CREATE CONSTRAINT genre_name IF NOT EXISTS FOR (g:Genre) REQUIRE g.name IS UNIQUE"}]}' > /dev/null

echo "🎬 CREATING GENRES..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MERGE (:Genre {name:'\''Sci-Fi'\''})"}, {"statement":"MERGE (:Genre {name:'\''Action'\''})"}]}' > /dev/null

echo "🎬 CREATING THE MATRIX MOVIE..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MERGE (m:Movie {title:'\''The Matrix'\'',released:1999,tagline:'\''Welcome to the Real World'\''})"}]}' > /dev/null

echo "👥 CREATING PEOPLE..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MERGE (p:Person {name:'\''Keanu Reeves'\'',born:1964})"}, {"statement":"MERGE (p:Person {name:'\''Carrie-Anne Moss'\'',born:1967})"}, {"statement":"MERGE (p:Person {name:'\''Laurence Fishburne'\'',born:1961})"}, {"statement":"MERGE (p:Person {name:'\''Hugo Weaving'\'',born:1960})"}, {"statement":"MERGE (p:Person {name:'\''Lana Wachowski'\'',born:1965})"}, {"statement":"MERGE (p:Person {name:'\''Lilly Wachowski'\'',born:1967})"}, {"statement":"MERGE (p:Person {name:'\''Joel Silver'\'',born:1952})"}]}' > /dev/null

echo "🔗 CREATING RELATIONSHIPS..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MATCH (m:Movie {title:'\''The Matrix'\''}),(g:Genre {name:'\''Sci-Fi'\''})" MERGE (m)-[:HAS_GENRE]->(g)"}, {"statement":"MATCH (k:Person {name:'\''Keanu Reeves'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (k)-[:ACTED_IN {roles:['\''Neo'\'']}]->(m)"}, {"statement":"MATCH (c:Person {name:'\''Carrie-Anne Moss'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (c)-[:ACTED_IN {roles:['\''Trinity'\'']}]->(m)"}, {"statement":"MATCH (l:Person {name:'\''Laurence Fishburne'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (l)-[:ACTED_IN {roles:['\''Morpheus'\'']}]->(m)"}, {"statement":"MATCH (h:Person {name:'\''Hugo Weaving'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (h)-[:ACTED_IN {roles:['\''Agent Smith'\'']}]->(m)"}, {"statement":"MATCH (la:Person {name:'\''Lana Wachowski'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (la)-[:DIRECTED]->(m)"}, {"statement":"MATCH (li:Person {name:'\''Lilly Wachowski'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (li)-[:DIRECTED]->(m)"}, {"statement":"MATCH (j:Person {name:'\''Joel Silver'\''}),(m:Movie {title:'\''The Matrix'\''}) MERGE (j)-[:PRODUCED]->(m)"}]}' > /dev/null

echo "🎬 CREATING JOHN WICK MOVIE..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MERGE (m:Movie {title:'\''John Wick'\'',released:2014,tagline:'\''Don'\''t set him off.'\''})"}]}' > /dev/null

echo "🔗 CONNECTING JOHN WICK..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MATCH (m:Movie {title:'\''John Wick'\''}),(a:Genre {name:'\''Action'\''}) MERGE (m)-[:HAS_GENRE]->(a)"}, {"statement":"MATCH (k:Person {name:'\''Keanu Reeves'\''}),(m:Movie {title:'\''John Wick'\''}) MERGE (k)-[:ACTED_IN {roles:['\''John Wick'\'']}]->(m)"}]}' > /dev/null

echo "🎬 CREATING DELETE TEST MOVIE..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MERGE (:Movie {title:'\''To Be Deleted'\'',released:2024})"}]}' > /dev/null

echo ""
echo "✅ DATABASE SEEDED! Now verifying data..."
echo ""
echo "Checking if data loaded..."
curl -s -X POST "$URL" -H "Content-Type: application/json" -H "$AUTH" \
  -d '{"statements":[{"statement":"MATCH (p:Person) RETURN count(p) as people"},{"statement":"MATCH (m:Movie) RETURN count(m) as movies"},{"statement":"MATCH (g:Genre) RETURN count(g) as genres"}]}' | python3 -m json.tool | grep -E '"people"|"movies"|"genres"' -A 1
