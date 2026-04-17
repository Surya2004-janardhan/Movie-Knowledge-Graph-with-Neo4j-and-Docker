// Create a new movie "V for Vendetta" and connect it to Hugo Weaving and the Wachowskis
MERGE (vfv:Movie {title: 'V for Vendetta', released: 2005, tagline: 'Remember, remember the fifth of November'})
MERGE (hugo:Person {name: 'Hugo Weaving'})
MERGE (lana:Person {name: 'Lana Wachowski'})
MERGE (lilly:Person {name: 'Lilly Wachowski'})
MERGE (hugo)-[:ACTED_IN {roles: ['Adam Sutler']}]->(vfv)
MERGE (lana)-[:DIRECTED]->(vfv)
MERGE (lilly)-[:DIRECTED]->(vfv);
