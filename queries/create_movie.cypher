// Create a new movie "V for Vendetta" and connect it to Hugo Weaving
MERGE (vfv:Movie {title: 'V for Vendetta', released: 2005, tagline: 'Remember, remember the fifth of November'})
MERGE (hugo:Person {name: 'Hugo Weaving'})
MERGE (hugo)-[:ACTED_IN {roles: ['Adam Sutler']}]->(vfv);
