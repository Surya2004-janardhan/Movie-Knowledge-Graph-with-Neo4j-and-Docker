// Delete the movie "To Be Deleted" and all its relationships
MATCH (m:Movie {title: 'To Be Deleted'})
DETACH DELETE m;
