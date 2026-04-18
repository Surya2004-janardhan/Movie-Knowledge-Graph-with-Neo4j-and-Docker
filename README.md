# Movie Knowledge Graph with Neo4j and Docker

This project builds a containerized Neo4j movie knowledge graph with seeded data and query scripts for CRUD and analytics.

## Project Structure

.
|- docker-compose.yml
|- .env.example
|- .env
|- init/
|  \- seed.cypher
\- queries/
	|- create_movie.cypher
	|- find_actor_movies.cypher
	|- find_co_actors.cypher
	|- update_movie_rating.cypher
	|- delete_movie.cypher
	\- analytics_degree.cypher

## Prerequisites

- Docker
- Docker Compose

## Environment

Copy `.env.example` to `.env` and set credentials:

`NEO4J_AUTH=neo4j/<your-password>`

Default used in local testing:

`NEO4J_AUTH=neo4j/secure-password-123`

## Run

Start Neo4j:

`docker-compose up -d`

Check health:

`docker ps`

Open browser:

`http://localhost:7474`

Login:

- Username: `neo4j`
- Password: value from `.env`

## Seed Data

The graph seed is defined in `init/seed.cypher` and includes:

- Labels: `Movie`, `Person`, `Genre`
- Relationships: `ACTED_IN`, `DIRECTED`, `PRODUCED`, `HAS_GENRE`
- Constraints including unique `Movie.title`
- Required data such as `The Matrix`, `Keanu Reeves`, `Hugo Weaving`, and `To Be Deleted`

## Query Files

Each file in `queries/` targets one requirement:

- `create_movie.cypher`: create `V for Vendetta` and connect to existing nodes
- `find_actor_movies.cypher`: list movies for `Keanu Reeves`
- `find_co_actors.cypher`: co-actors in `The Matrix` excluding `Hugo Weaving`
- `update_movie_rating.cypher`: set `The Matrix` rating to `8.7`
- `delete_movie.cypher`: `DETACH DELETE` for `To Be Deleted`
- `analytics_degree.cypher`: top 5 people by connection count

## Verification Queries

Run these in Neo4j Browser:

1. Required relationship exists:

`MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie {title: 'The Matrix'}) RETURN p, m;`

2. Create movie requirement:

`MATCH (p:Person {name: 'Hugo Weaving'})-[:ACTED_IN]->(m:Movie {title: 'V for Vendetta'}) RETURN p, m;`

3. Rating requirement:

`MATCH (m:Movie {title: 'The Matrix'}) RETURN m.rating AS rating;`

4. Delete requirement:

`MATCH (m:Movie {title: 'To Be Deleted'}) RETURN m;`

5. Degree analytics:

`MATCH (p:Person) WITH p, size((p)-[]-()) AS degree RETURN p.name, degree ORDER BY degree DESC LIMIT 5;`

## Notes

- `.env` is ignored and not committed.
- Neo4j runtime data (`data/`, `logs/`) are ignored to prevent large-file git issues.
