// Find the top 5 people with the most connections (highest degree centrality)
MATCH (p:Person)
WITH p, size((p)-[]-()) AS degree
RETURN p.name AS name, degree
ORDER BY degree DESC
LIMIT 5;
