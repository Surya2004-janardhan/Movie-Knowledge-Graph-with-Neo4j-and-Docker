# Movie Knowledge Graph Database - Deep Explanation

## 📌 Table of Contents
1. [Project Overview](#project-overview)
2. [Architecture & System Design](#architecture--system-design)
3. [Graph Database Fundamentals](#graph-database-fundamentals)
4. [Data Model & Schema](#data-model--schema)
5. [File-by-File Explanation](#file-by-file-explanation)
6. [Cypher Query Deep Dive](#cypher-query-deep-dive)
7. [Data Flow & Operations](#data-flow--operations)
8. [How Everything Works Together](#how-everything-works-together)

---

## Project Overview

This project implements a **containerized Movie Knowledge Graph using Neo4j**, a leading graph database technology. Unlike traditional relational databases that organize data in rigid table structures with primary keys and foreign keys, a graph database represents data as a network of interconnected nodes and relationships.

**Why This Matters:**
- **Movies, People, and Genres are interconnected** - An actor acts in multiple movies, directors direct multiple films, and movies belong to multiple genres
- **Finding patterns is intuitive** - Questions like "Who are all co-actors of Keanu Reeves?" are naturally expressed as graph traversals
- **Real-world data is graphs** - Social networks, recommendation engines, fraud detection, and supply chains all depend on understanding relationships

**Key Technologies:**
- **Neo4j 5.18.0**: A native graph database optimized for storing and querying connected data
- **Cypher**: Neo4j's declarative query language designed specifically for graph patterns
- **Docker/Docker Compose**: Containerization technology for reproducible, isolated environments
- **Neo4j Browser**: Web-based UI for visualization and interactive querying

---

## Architecture & System Design

### System Components

```
┌─────────────────────────────────────────────────────┐
│          Docker Container (Isolation)               │
│  ┌──────────────────────────────────────────────┐   │
│  │     Neo4j Database Engine (5.18.0)          │   │
│  │  - Cypher Query Parser                      │   │
│  │  - Graph Storage Engine                     │   │
│  │  - Transaction Manager                      │   │
│  │  - HTTP & Bolt Protocol Handlers            │   │
│  └──────────────────────────────────────────────┘   │
│         ↓              ↓              ↓              │
│   /data (DB Files) /logs (Logs) /import (Init)      │
│         ↓              ↓              ↓              │
│    Volumes (Persistent Storage)                     │
└─────────────────────────────────────────────────────┘
         ↓                            ↓
   localhost:7474               localhost:7687
   (HTTP/Browser)               (Bolt/Drivers)
         ↓                            ↓
   ┌─────────────────────────────────────────┐
   │   Client Applications                   │
   │   - Neo4j Browser (Web)                 │
   │   - Python/Node.js Drivers              │
   │   - Query Tools                         │
   └─────────────────────────────────────────┘
```

### Data Persistence Strategy

**Volumes Mounting:**
- `./data:/data` - Stores actual Neo4j database files (graph structure, indexes, properties)
- `./logs:/logs` - Stores query logs, debug information, error traces
- `./init:/var/lib/neo4j/import` - Scripts auto-executed on first database startup

**Why Volume Mounting?**
- **Persistence**: Data survives container shutdown/restart
- **Development Workflow**: Can inspect database files locally
- **Backup & Recovery**: Easy to backup by copying volume directories
- **Reproducibility**: Same volumes can be mounted to spin up identical databases

---

## Graph Database Fundamentals

### Traditional Relational vs. Graph Database

**Relational Database Approach:**
```sql
-- Find co-actors of Keanu Reeves in The Matrix
SELECT DISTINCT p2.name 
FROM actors p1
JOIN acted_in a1 ON p1.id = a1.actor_id
JOIN movies m ON a1.movie_id = m.id
JOIN acted_in a2 ON m.id = a2.movie_id
JOIN actors p2 ON a2.actor_id = p2.id
WHERE p1.name = 'Keanu Reeves' AND m.title = 'The Matrix' AND p2.name != 'Keanu Reeves';
```

**Graph Database Approach (Cypher):**
```cypher
MATCH (movie:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(co_actor:Person)
WHERE co_actor.name <> 'Keanu Reeves'
RETURN co_actor.name
```

**Advantages of Graph:**
- **Clearer Intent**: The visual pattern `(person)-[:ACTED_IN]->(movie)` is intuitive
- **Better Performance**: No expensive table joins; graph engines traverse edges directly
- **Flexible Schema**: Easy to add new relationships without schema migrations

### Core Graph Concepts

**Nodes (Entities):**
- Represent entities in your domain
- Have labels (types): Movie, Person, Genre
- Contain properties: {title: "The Matrix", released: 1999}

**Relationships (Connections):**
- Connect two nodes
- Are directional (have a source and target)
- Have types: ACTED_IN, DIRECTED, PRODUCED, HAS_GENRE
- Can have properties: {roles: ['Neo', 'John Wick']}

**Properties (Attributes):**
- Key-value pairs attached to nodes/relationships
- Data types: String, Integer, Float, Boolean, Date, List

---

## Data Model & Schema

### Node Labels & Properties

| Label  | Description | Properties | Example |
|--------|-------------|-----------|---------|
| **Movie** | Represents a film | `title` (string, unique), `released` (integer), `tagline` (string), `rating` (float, optional) | {title: "The Matrix", released: 1999, tagline: "Welcome to the Real World"} |
| **Person** | Actor, Director, Producer | `name` (string, unique), `born` (integer) | {name: "Keanu Reeves", born: 1964} |
| **Genre** | Film category | `name` (string, unique) | {name: "Sci-Fi"} |

### Relationship Types & Direction

| Type | Source → Target | Properties | Meaning |
|------|---------|-----------|---------|
| **ACTED_IN** | Person → Movie | `roles` (list of strings) | An actor performed specific roles in a movie |
| **DIRECTED** | Person → Movie | (none) | A director helmed a film |
| **PRODUCED** | Person → Movie | (none) | A producer financed/oversaw a film |
| **HAS_GENRE** | Movie → Genre | (none) | A movie belongs to a genre category |

### Constraints & Integrity

Three **uniqueness constraints** are created:
```cypher
CREATE CONSTRAINT movie_title FOR (m:Movie) REQUIRE m.title IS UNIQUE;
CREATE CONSTRAINT person_name FOR (p:Person) REQUIRE p.name IS UNIQUE;
CREATE CONSTRAINT genre_name FOR (g:Genre) REQUIRE g.name IS UNIQUE;
```

**Why Constraints Matter:**
- **Prevent Duplicates**: Can't create two "Keanu Reeves" nodes
- **Support Index Creation**: Neo4j automatically indexes constrained properties
- **Enable Faster Lookups**: `MATCH (p:Person {name: 'Keanu Reeves'})` uses index
- **Data Integrity**: Enforces business rules at the database level

---

## File-by-File Explanation

### 1. **docker-compose.yml** - Container Orchestration

```yaml
version: "3.8"  # Docker Compose format version

services:
  neo4j:  # Service name
    image: neo4j:5.18.0  # Specific Neo4j version for reproducibility
    container_name: movie_knowledge_graph_db  # Human-readable container name
    
    ports:
      - "7474:7474"  # HTTP: Host:Container (Neo4j Browser UI)
      - "7687:7687"  # Bolt: Host:Container (Binary protocol for drivers)
    
    volumes:
      - ./data:/data  # Database files persistence
      - ./logs:/logs  # Log files for debugging
      - ./init:/var/lib/neo4j/import  # Initialization scripts
    
    environment:
      - NEO4J_AUTH=${NEO4J_AUTH}  # auth='neo4j/password'
      - NEO4J_ACCEPT_LICENSE_AGREEMENT=yes  # Required for Neo4j licensure
    
    healthcheck:
      test: ["CMD-SHELL", "wget ..."]  # Verify service is responsive
      interval: 5s    # Check every 5 seconds
      timeout: 10s    # Wait max 10s for response
      retries: 10     # Fail after 10 consecutive failures (50s total)
```

**Port Explanations:**
- **7474 (HTTP)**: Neo4j Browser (web interface) - `http://localhost:7474`
- **7687 (Bolt)**: Binary protocol for programmatic clients (drivers)

**Why These Specific Settings?**
- **Pinned Version**: `5.18.0` ensures consistency across deployments
- **Volume Mounting**: Enables data persistence without container loss
- **Healthcheck**: Docker waits for Neo4j to be ready before marking container "healthy"
- **Environment Variables**: Flexible authentication without hardcoding secrets

### 2. **.env.example** - Environment Template

```
# Neo4j authentication. Format: neo4j/<password>
NEO4J_AUTH=neo4j/your-secure-password
```

**Purpose:**
- **Documentation**: Shows developers what environment variables are needed
- **Security**: Real `.env` (with actual password) is in `.gitignore` and never committed
- **Consistency**: Teams can copy this file and customize it locally

**Authentication Format:** `username/password`
- **Default Username**: `neo4j` (superuser)
- **Default Port**: 7474/7687
- **Password**: User-defined; change from default for production

### 3. **/.env** - Actual Environment File

```
NEO4J_AUTH=neo4j/secure-password-123
```

**Critical Security Notes:**
- ✅ This file is in `.gitignore` - never committed to version control
- ✅ Each developer/environment has their own `.env` file
- ✅ Passwords are environment-specific, not hardcoded in code
- ⚠️ In production, use secrets management (AWS Secrets Manager, Vault, etc.)

### 4. **.gitignore** - Git Exclusion Rules

```
.env
task-requirements.txt
```

**Why These Are Excluded:**
- `.env`: Contains actual passwords and secrets
- `task-requirements.txt`: Project specifications (not needed in deployed code)

**Files NOT ignored (intentionally committed):**
- `.env.example`: Safe template
- `docker-compose.yml`: Infrastructure definition
- All query files: Part of application code

### 5. **init/seed.cypher** - Database Initialization Script

#### Purpose
Executed **automatically on first container startup** to populate initial data. Uses MERGE (idempotent) instead of CREATE to prevent duplicates if script runs multiple times.

#### Section 1: Constraints & Indexes
```cypher
CREATE CONSTRAINT movie_title IF NOT EXISTS FOR (m:Movie) REQUIRE m.title IS UNIQUE;
CREATE CONSTRAINT person_name IF NOT EXISTS FOR (p:Person) REQUIRE p.name IS UNIQUE;
CREATE CONSTRAINT genre_name IF NOT EXISTS FOR (g:Genre) REQUIRE g.name IS UNIQUE;
```

**What This Does:**
1. Creates unique indexes on title, name, and genre name
2. Prevents duplicate entities (same person can't exist twice)
3. Speeds up lookups - `MATCH (p:Person {name: 'Keanu Reeves'})` is O(1) instead of O(n)
4. `IF NOT EXISTS` prevents errors if constraints already exist

#### Section 2: Genre Creation
```cypher
MERGE (:Genre {name: 'Sci-Fi'});
MERGE (:Genre {name: 'Action'});
```

**MERGE Explained:**
- Checks if Genre node with `name: 'Sci-Fi'` exists
- If YES: Does nothing (idempotent)
- If NO: Creates the node
- Advantage: Safe to run multiple times without creating duplicates

#### Section 3: Movie & People Creation
```cypher
MERGE (matrix:Movie {title: 'The Matrix', released: 1999, tagline: 'Welcome to the Real World'});
MERGE (keanu:Person {name: 'Keanu Reeves', born: 1964});
MERGE (carrie:Person {name: 'Carrie-Anne Moss', born: 1967});
-- ... more people ...
```

**Variable Assignment:**
- `matrix:Movie {...}` - Creates variable `matrix` pointing to Movie node
- `keanu:Person {...}` - Creates variable `keanu` pointing to Person node
- These variables enable relationship creation in next section

#### Section 4: Relationship Creation
```cypher
MERGE (matrix)-[:HAS_GENRE]->(:Genre {name: 'Sci-Fi'});
MERGE (keanu)-[:ACTED_IN {roles: ['Neo']}]->(matrix);
MERGE (carrie)-[:ACTED_IN {roles: ['Trinity']}]->(matrix);
MERGE (laurence)-[:ACTED_IN {roles: ['Morpheus']}]->(matrix);
MERGE (hugo)-[:ACTED_IN {roles: ['Agent Smith']}]->(matrix);
MERGE (lana)-[:DIRECTED]->(matrix);
MERGE (lilly)-[:DIRECTED]->(matrix);
MERGE (joel)-[:PRODUCED]->(matrix);
```

**Relationship Syntax:** `(source)-[TYPE {properties}]->(target)`
- **Direction**: Arrow always points from source to target
- **Properties**: Attached to relationship, not node (e.g., roles for acting)
- **Reading**: "matrix HAS_GENRE Sci-Fi", "keanu ACTED_IN matrix"

**Visual Graph Created:**
```
        Joel Silver ──PRODUCED──→
             ↓                     ↓
       Lana Wachowski ──DIRECTED──→ The Matrix ──HAS_GENRE──→ Sci-Fi
             ↓                     ↑
       Lilly Wachowski ──DIRECTED──┤
                                    ├── Keanu ──ACTED_IN {roles:['Neo']}
                                    ├── Carrie ──ACTED_IN {roles:['Trinity']}
                                    ├── Laurence ──ACTED_IN {roles:['Morpheus']}
                                    └── Hugo ──ACTED_IN {roles:['Agent Smith']}
```

#### Section 5: Additional Test Data
```cypher
MERGE (jwick:Movie {title: 'John Wick', released: 2014, tagline: 'Don\'t set him off.'});
MERGE (jwick)-[:HAS_GENRE]->(:Genre {name: 'Action'});
MERGE (keanu)-[:ACTED_IN {roles: ['John Wick']}]->(jwick);

MERGE (:Movie {title: 'To Be Deleted', released: 2024});
```

**Functions:**
1. **John Wick**: Tests multi-movie actors; Keanu now connects to 2 movies
2. **To Be Deleted**: Placeholder movie for deletion testing in queries

---

### 6. **queries/create_movie.cypher** - Create & Connect New Data

```cypher
// Create a new movie "V for Vendetta" and connect it to Hugo Weaving and the Wachowskis
MERGE (vfv:Movie {title: 'V for Vendetta', released: 2005, tagline: 'Remember, remember the fifth of November'})
MERGE (hugo:Person {name: 'Hugo Weaving'})
MERGE (lana:Person {name: 'Lana Wachowski'})
MERGE (lilly:Person {name: 'Lilly Wachowski'})
MERGE (hugo)-[:ACTED_IN {roles: ['Adam Sutler']}]->(vfv)
MERGE (lana)-[:DIRECTED]->(vfv)
MERGE (lilly)-[:DIRECTED]->(vfv);
```

**What This Does:**
1. **Creates** "V for Vendetta" movie node (or finds if exists)
2. **Finds** pre-existing Hugo, Lana, Lilly nodes (already in database from seed)
3. **Creates relationships** connecting them to new movie
4. Uses `MERGE` (not `CREATE`) - safe to run multiple times

**Use Case:** Adding new movies to the knowledge graph without duplication

---

### 7. **queries/find_actor_movies.cypher** - Read/Traverse Data

```cypher
// Find all movies that Keanu Reeves has acted in
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)
RETURN m.title AS title;
```

**Execution Steps:**
1. `MATCH` - Find all patterns matching the graph pattern
   - `(p:Person {name: 'Keanu Reeves'})` - Find Person node with name property
   - `-[:ACTED_IN]->` - Follow outgoing ACTED_IN relationships
   - `(m:Movie)` - To Movie nodes; assign to variable `m`
2. `RETURN` - Format results
   - `m.title AS title` - Extract title property, alias as "title" in results

**Expected Results:**
```
| title        |
|--------------|
| The Matrix   |
| John Wick    |
```

**Performance Note:** This query uses index on `Person.name` created by constraint, making it O(1) lookup + relationship traversal

---

### 8. **queries/find_co_actors.cypher** - Complex Traversal

```cypher
// Find all actors who acted in "The Matrix" alongside Hugo Weaving (excluding Hugo Weaving)
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WHERE p.name <> 'Hugo Weaving'
RETURN p.name AS co_actor;
```

**Advanced Concepts:**

**Reverse Traversal:** `<-[:ACTED_IN]-`
- Arrow points LEFT (relationship incoming to movie)
- Reads: "Find Person nodes that ACTED_IN this movie"
- Equivalent to: Start at Movie, follow ACTED_IN relationships backward to Persons

**WHERE Filtering:**
- `WHERE p.name <> 'Hugo Weaving'` - Exclude Hugo from results
- `<>` operator means "not equal"
- Post-match filtering (MATCH first, then filter)

**Graph Pattern Visualization:**
```
Movie {title: 'The Matrix'}
    ↑ ← ← ← ← (ACTED_IN)
    ├─── Keanu Reeves ✓ (included)
    ├─── Carrie-Anne Moss ✓ (included)
    ├─── Laurence Fishburne ✓ (included)
    ├─── Hugo Weaving ✗ (excluded by WHERE)
```

**Expected Results:**
```
| co_actor               |
|------------------------|
| Keanu Reeves           |
| Carrie-Anne Moss       |
| Laurence Fishburne     |
```

---

### 9. **queries/update_movie_rating.cypher** - Modify Data

```cypher
// Update "The Matrix" with a rating of 8.7
MATCH (m:Movie {title: 'The Matrix'})
SET m.rating = 8.7
RETURN m;
```

**SET Clause Explained:**
- `SET` - Modify/add properties to matched nodes
- `m.rating = 8.7` - Add (or overwrite) rating property
- Can set multiple properties: `SET m.rating = 8.7, m.revenue = 467222728`
- Properties don't need to exist beforehand (flexible schema)

**Return Types:**
- `RETURN m` - Returns full node with all properties
- Result includes: {title: "The Matrix", released: 1999, rating: 8.7, ...}

**Verification Query (Not In File):**
```cypher
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.rating AS rating;  -- Should return: 8.7
```

---

### 10. **queries/delete_movie.cypher** - Remove Data Safely

```cypher
// Delete the movie "To Be Deleted" and all its relationships
MATCH (m:Movie {title: 'To Be Deleted'})
DETACH DELETE m;
```

**Why DETACH DELETE (Not Just DELETE)?**

**Without DETACH:**
```cypher
DELETE m;  -- ERROR! Cannot delete node with relationships
```
- Neo4j has referential integrity constraints
- A node connected to other nodes cannot be orphaned
- Prevents accidental data corruption

**With DETACH:**
```cypher
DETACH DELETE m;  -- OK!
```
- First: Delete all relationships connected to node
- Then: Delete the node itself
- Ensures graph consistency

**Steps:**
1. Find Movie node with title "To Be Deleted"
2. Remove all relationships (ACTED_IN, HAS_GENRE, etc.)
3. Delete the now-isolated node

**Verification Query:**
```cypher
MATCH (m:Movie {title: 'To Be Deleted'})
RETURN m;  -- Should return: (empty result set)
```

---

### 11. **queries/analytics_degree.cypher** - Analytical Query

```cypher
// Find the top 5 people with the most connections (highest degree centrality)
MATCH (p:Person)
WITH p, size((p)-[]-()) AS degree
RETURN p.name AS name, degree
ORDER BY degree DESC
LIMIT 5;
```

**Advanced Concepts:**

**WITH Clause (Intermediate Processing):**
- Allows multi-step processing within single query
- `MATCH` → `WITH` → `RETURN`
- Can aggregate, filter, or transform between steps

**Degree Calculation:**
- `(p)-[]-()`
  - `(p)` - Current Person node
  - `-[]-` - Any relationship, any direction
  - `()` - To any other node
- `size(...)` - Count matching relationships
- Result: Total degree (in + out relationships)

**ORDER BY DESC:**
- Sort results by degree in descending order (highest first)
- DESC = Descending; DESC = ascending

**LIMIT 5:**
- Return only top 5 results
- Equivalent to SQL's LIMIT or OFFSET

**Expected Results (Based on Seed Data):**
```
| name                  | degree |
|----------------------|--------|
| Keanu Reeves         | 4      | (ACTED_IN Matrix, John Wick; + others)
| Lana Wachowski       | 3      | (DIRECTED Matrix, V for Vendetta; + ??)
| Lilly Wachowski      | 3      | (DIRECTED Matrix, V for Vendetta; + ??)
| Hugo Weaving         | 3      | (ACTED_IN Matrix, V for Vendetta; + ??)
| Carrie-Anne Moss     | 1      | (ACTED_IN Matrix only)
```

**Centrality Concept:**
- **Degree Centrality**: How many direct connections
- **Betweenness Centrality**: How often node appears on shortest paths
- **Closeness Centrality**: Average distance to all other nodes
- **Eigenvector Centrality**: Importance based on connected nodes' importance

---

## Cypher Query Deep Dive

### Query Language Structure

**Basic Pattern:** `MATCH ... WHERE ... RETURN`

```cypher
MATCH pattern(s)      -- Find nodes/relationships matching patterns
WHERE condition(s)    -- Filter matched results
WITH intermediate ... -- Transform/aggregate intermediate results
RETURN result(s)      -- Format final output
ORDER BY expression   -- Sort results
LIMIT number          -- Restrict result count
```

### Common Cypher Patterns

**Pattern Syntax:**
```
(node)              -- A node
(node:Label)        -- Node with specific label
(node {prop: val})  -- Node with property constraint
(node1)-[rel]->(node2)     -- Directed relationship
(node1)<-[rel]-(node2)     -- Reverse direction
(node1)-[rel]-(node2)      -- Undirected (both directions)
(node)-[rel*1..3]-(other)  -- Variable length paths (1-3 hops)
```

### Query Execution Order (Important!)

```
1. MATCH   - Find data
2. WHERE   - Filter matches
3. WITH    - Intermediate processing
4. RETURN  - Format results
5. ORDER BY - Sort
6. LIMIT   - Restrict count
```

**Example:**
```cypher
MATCH (movie:Movie)<-[:ACTED_IN]-(actor:Person)
WHERE movie.released > 2000
WITH actor, COUNT(movie) AS film_count
ORDER BY film_count DESC
LIMIT 3
RETURN actor.name, film_count;
```

Execution:
1. Find all Persons acting in Movies
2. Keep only movies released after 2000
3. Group actors, count their movies
4. Sort by count (highest first)
5. Keep only first 3
6. Return actor name and count

---

## Data Flow & Operations

### Startup Sequence (docker-compose up -d)

```
1. Docker reads docker-compose.yml
   ↓
2. Creates container from neo4j:5.18.0 image
   ↓
3. Mounts volumes:
   - ./data:/data (empty initially)
   - ./logs:/logs (empty)
   - ./init:/var/lib/neo4j/import (contains seed.cypher)
   ↓
4. Sets environment variables (NEO4J_AUTH, LICENSE_AGREEMENT)
   ↓
5. Starts Neo4j daemon process
   ↓
6. Automatically executes all .cypher files in /var/lib/neo4j/import
   - seed.cypher runs
   - Creates constraints
   - Creates initial nodes and relationships
   ↓
7. Neo4j starts listening on ports 7474 & 7687
   ↓
8. Healthcheck monitors responsiveness
   ↓
9. Container marked HEALTHY when Neo4j responds to HTTP
```

### Query Execution Flow

**Scenario: User runs find_actor_movies.cypher**

```
User Action: Execute query in Neo4j Browser
    ↓
Query: MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)
       RETURN m.title AS title;
    ↓
Neo4j Query Parser: Parse Cypher syntax
    ↓
Planner: Create optimal execution plan
    └─ Use index on Person.name (from constraint)
    └─ Traverse ACTED_IN relationships
    └─ Collect Movie nodes
    ↓
Executor: Execute plan
    └─ Lookup: Person node where name = 'Keanu Reeves' (O(1) via index)
    └─ Traverse: Follow all outgoing ACTED_IN edges
    └─ Access: Get targets (Movie nodes)
    ├─ Movie 1: {title: 'The Matrix', released: 1999, ...}
    └─ Movie 2: {title: 'John Wick', released: 2014, ...}
    ↓
Formatter: Extract m.title
    ├─ 'The Matrix'
    └─ 'John Wick'
    ↓
Return Results to Browser/Client
    ↓
Display in Table/Graph View
```

### CRUD Operations

**CREATE (insert):**
```cypher
CREATE (person:Person {name: 'Tom Cruise', born: 1962});
-- Always creates new node, may create duplicates!
```

**READ (select):**
```cypher
MATCH (p:Person {name: 'Tom Cruise'})
RETURN p;
-- Finds existing data
```

**UPDATE (modify):**
```cypher
MATCH (p:Person {name: 'Tom Cruise'})
SET p.born = 1962;
-- Modifies existing properties
```

**DELETE (remove):**
```cypher
MATCH (p:Person {name: 'Tom Cruise'})
DETACH DELETE p;
-- Removes node and all relationships
```

---

## How Everything Works Together

### Complete Workflow Example

**Scenario: Add new actor to existing movie and query results**

#### Step 1: Initial State (After seed.cypher)
```
Database contains:
├── Persons: Keanu, Carrie, Laurence, Hugo, Lana, Lilly, Joel
├── Movies: The Matrix, John Wick, To Be Deleted
├── Genres: Sci-Fi, Action
└── Relationships: All connected per seed.cypher
```

#### Step 2: Run create_movie.cypher
```cypher
MERGE (vfv:Movie {title: 'V for Vendetta', ...})
MERGE (hugo:Person {name: 'Hugo Weaving'})  -- Already exists!
MERGE (hugo)-[:ACTED_IN {roles: ['Adam Sutler']}]->(vfv)
```

**Result:**
- New Movie node: "V for Vendetta"
- Hugo reused (MERGE returns existing)
- New relationships: Hugo → ACTED_IN → V for Vendetta

#### Step 3: Query with find_co_actors.cypher
```cypher
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WHERE p.name <> 'Hugo Weaving'
RETURN p.name AS co_actor;
```

**Execution:**
1. Find Movie: "The Matrix"
2. Follow ACTED_IN relationships backward
3. Get: Keanu, Carrie, Laurence, Hugo
4. Filter WHERE: Remove Hugo
5. Return: Keanu, Carrie, Laurence

#### Step 4: Update and Analyze

```cypher
-- Update rating
MATCH (m:Movie {title: 'The Matrix'})
SET m.rating = 8.7;

-- Find most connected people
MATCH (p:Person)
WITH p, size((p)-[]-()) AS degree
RETURN p.name, degree
ORDER BY degree DESC
LIMIT 5;
```

**Results Change:**
- The Matrix now has `rating: 8.7` property
- Degree counts reflect all relationships (acting, directing, producing)

---

### Data Relationships Visualization

```
                   ┌─── Lana Wachowski
                   │
                ╔══╩══╗
                ║DIRECTED
                ║  ↓
  Joel Silver ──PRODUCED→ The Matrix ──HAS_GENRE──→ Sci-Fi
                ║  ↑
                ║DIRECTED
                ╚═╤══╝
                   │
                   └─── Lilly Wachowski

                   ACTED_IN: {roles: ['Neo']}
                   ├─ Keanu Reeves ────────────→
                   │
                   ACTED_IN: {roles: ['Trinity']}
                   ├─ Carrie-Anne Moss ───────→
                   │
                   ACTED_IN: {roles: ['Morpheus']}
                   ├─ Laurence Fishburne ────→
                   │
                   ACTED_IN: {roles: ['Agent Smith']}
                   └─ Hugo Weaving ──────────→


  Keanu Reeves ──ACTED_IN──→ John Wick ──HAS_GENRE──→ Action


  Hugo Weaving ──ACTED_IN──→ V for Vendetta ←──DIRECTED── Lana/Lilly
```

---

## Performance & Optimization Insights

### Index Usage
```cypher
-- Fast (uses index):
MATCH (p:Person {name: 'Keanu Reeves'}) ...
-- O(1) lookup using unique index from constraint

-- Slower (table scan):
MATCH (p:Person) WHERE p.born = 1964 ...
-- O(n) scan unless index on born property exists
```

### Relationship Efficiency
```cypher
-- Efficient (direct traversal):
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)
RETURN COUNT(*);
-- Uses relationship pointers

-- Less efficient (nodes only):
MATCH (a:Person), (m:Movie) WHERE /* matching logic */
RETURN COUNT(*);
-- Requires Cartesian product exploration
```

### Constraint Benefits
1. **Uniqueness**: Prevents semantic duplicates
2. **Indexing**: Automatic index on constrained properties
3. **Integrity**: Database enforces rules, not application code
4. **Performance**: Fast lookups, instant duplicate detection

---

## Conclusion

This Movie Knowledge Graph demonstrates:
- ✅ **Graph Database Concepts**: Nodes, relationships, and properties
- ✅ **Containerization**: Docker reproducibility and isolation
- ✅ **Data Modeling**: Schema design for interconnected data
- ✅ **Query Language**: Cypher for intuitive graph traversal
- ✅ **CRUD Operations**: Create, read, update, delete in context
- ✅ **Persistence**: Volume mounting for data durability
- ✅ **Scalability**: Foundation for complex analytical queries

**Real-World Applications:**
- **Recommendations**: "Users like X also liked Y"
- **Fraud Detection**: "These accounts have suspicious connection patterns"
- **Social Networks**: "Find mutual friends", "Suggest connections"
- **Supply Chain**: "Find bottlenecks and dependencies"
- **Knowledge Management**: Connect facts, entities, and relationships

All components work together - Docker provides isolation, Neo4j stores the graph, Cypher queries traverse patterns, and volumes ensure persistence across restarts.
