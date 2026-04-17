// Update "The Matrix" with a rating of 8.7
MATCH (m:Movie {title: 'The Matrix'})
SET m.rating = 8.7
RETURN m;
