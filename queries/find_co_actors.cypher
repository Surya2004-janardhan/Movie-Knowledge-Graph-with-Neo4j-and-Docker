// Find all actors who acted in "The Matrix" alongside Hugo Weaving (excluding Hugo Weaving)
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WHERE p.name <> 'Hugo Weaving'
RETURN p.name AS co_actor;
