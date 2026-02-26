# Streaming Knowledge Graph Architecture (Neo4j + Cypher)

## Executive Overview

This repository models a recommendation-oriented streaming platform using Neo4j.

The objective is not merely to represent users and media entities, but to design a relationship-first architecture capable of powering:

- Actor-based recommendations
- Collaborative filtering
- Genre affinity analysis
- Director preference scoring
- Cross-content similarity traversal

This implementation reflects production-grade modeling patterns:

- Idempotent data bootstrapping
- Deterministic identity management
- Traversal-optimized relationships
- Explicit architectural trade-offs

The schema is intentionally designed to scale toward real-world recommendation engines.

---

## Architectural Principles

### 1) Traversal-First Design

The system is modeled around a core assumption:

> Recommendations emerge from relationships, not tables.

All modeling decisions prioritize:

- Path traversal efficiency
- Relationship semantics
- Query-driven structure

The graph enables multi-hop queries without exponential join complexity.

---

### 2) Deterministic Identity Strategy

Each node label enforces a unique constraint on `id`.

Rationale:

- Stable identity across environments
- Deterministic `MERGE` behavior
- Index-backed lookups
- Safe re-imports
- No reliance on Neo4j internal IDs

This is essential for production-grade ingestion pipelines.

---

### 3) Idempotent Initialization

The entire script is re-runnable.

Key mechanisms:

- `IF NOT EXISTS` constraints
- `MERGE` instead of `CREATE`
- ID-based matching

This ensures:

- No duplicate nodes
- No duplicate relationships
- Stable graph state
- CI/CD compatibility

This pattern supports test environments and repeatable seeding.

---

### 4) Bulk Insert Pattern

All dataset creation follows the canonical Neo4j bulk pattern:

```cypher
UNWIND $rows AS row
MERGE (:Label {id: row.id})
```

Why this approach?

- Declarative
- Extensible
- Avoids row-by-row execution
- Easily convertible to parameterized imports
- Consistent structure across entities

---

## Graph Model (Node Definitions)

### `User`
Represents a subscriber.
**Properties**
- `id` (unique)
- `name`

### `Movie`
Represents a movie.
**Properties**
- `id` (unique)
- `title`
- `year`

### `Series`
Represents a TV series.
**Properties**
- `id` (unique)
- `title`
- `year`
- `seasons`

### `Genre`
Represents a genre category (Sci-Fi, Drama, etc.)
**Properties**
- `id` (unique)
- `name`

### `Actor`
Represents an actor/actress.
**Properties**
- `id` (unique)
- `name`

### `Director`
Represents a director.
**Properties**
- `id` (unique)
- `name`

---

## Full Cypher Script (Constraints + Data Load)

This is the **exact** script used in this repository (same content as `streaming_graph.cypher`):

```cypher

// =====================================================
// 1) Constraints (Neo4j 5+): enforce unique IDs per label
// =====================================================
CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User) REQUIRE u.id IS UNIQUE;

CREATE CONSTRAINT movie_id_unique IF NOT EXISTS
FOR (m:Movie) REQUIRE m.id IS UNIQUE;

CREATE CONSTRAINT series_id_unique IF NOT EXISTS
FOR (s:Series) REQUIRE s.id IS UNIQUE;

CREATE CONSTRAINT genre_id_unique IF NOT EXISTS
FOR (g:Genre) REQUIRE g.id IS UNIQUE;

CREATE CONSTRAINT actor_id_unique IF NOT EXISTS
FOR (a:Actor) REQUIRE a.id IS UNIQUE;

CREATE CONSTRAINT director_id_unique IF NOT EXISTS
FOR (d:Director) REQUIRE d.id IS UNIQUE;


// =====================================================
// 2) Nodes: Users (10)
// =====================================================
UNWIND [
  {id:'u01', name:'Ana'}, {id:'u02', name:'Bruno'}, {id:'u03', name:'Carla'},
  {id:'u04', name:'Diego'}, {id:'u05', name:'Elisa'}, {id:'u06', name:'Fábio'},
  {id:'u07', name:'Gabi'}, {id:'u08', name:'Hugo'}, {id:'u09', name:'Iara'},
  {id:'u10', name:'João'}
] AS row
MERGE (:User {id: row.id, name: row.name});


// =====================================================
// 3) Nodes: Genres
// =====================================================
UNWIND [
  {id:'g01', name:'Sci-Fi'},
  {id:'g02', name:'Drama'},
  {id:'g03', name:'Crime'},
  {id:'g04', name:'Action'},
  {id:'g05', name:'Comedy'},
  {id:'g06', name:'Fantasy'}
] AS row
MERGE (:Genre {id: row.id, name: row.name});


// =====================================================
// 4) Nodes: Directors
// =====================================================
UNWIND [
  {id:'d01', name:'Nolan'},
  {id:'d02', name:'Denis Villeneuve'},
  {id:'d03', name:'Greta Gerwig'},
  {id:'d04', name:'Vince Gilligan'},
  {id:'d05', name:'David Fincher'}
] AS row
MERGE (:Director {id: row.id, name: row.name});


// =====================================================
// 5) Nodes: Actors
// =====================================================
UNWIND [
  {id:'a01', name:'Leonardo DiCaprio'},
  {id:'a02', name:'Matthew McConaughey'},
  {id:'a03', name:'Margot Robbie'},
  {id:'a04', name:'Bryan Cranston'},
  {id:'a05', name:'Aaron Paul'},
  {id:'a06', name:'Jodie Foster'},
  {id:'a07', name:'Ryan Gosling'},
  {id:'a08', name:'Timothée Chalamet'},
  {id:'a09', name:'Millie Bobby Brown'},
  {id:'a10', name:'David Harbour'}
] AS row
MERGE (:Actor {id: row.id, name: row.name});


// =====================================================
// 6) Nodes: Movies (6)
// =====================================================
UNWIND [
  {id:'m01', title:'Inception', year:2010},
  {id:'m02', title:'Interstellar', year:2014},
  {id:'m03', title:'Dune', year:2021},
  {id:'m04', title:'Barbie', year:2023},
  {id:'m05', title:'Se7en', year:1995},
  {id:'m06', title:'Taxi Driver', year:1976}
] AS row
MERGE (:Movie {id: row.id, title: row.title, year: row.year});


// =====================================================
// 7) Nodes: Series (4)
// =====================================================
UNWIND [
  {id:'s01', title:'Breaking Bad', year:2008, seasons:5},
  {id:'s02', title:'Better Call Saul', year:2015, seasons:6},
  {id:'s03', title:'Stranger Things', year:2016, seasons:4},
  {id:'s04', title:'Mindhunter', year:2017, seasons:2}
] AS row
MERGE (:Series {id: row.id, title: row.title, year: row.year, seasons: row.seasons});


// =====================================================
// 8) Relationship: IN_GENRE (Content -> Genre)
// =====================================================
UNWIND [
  {contentId:'m01', genreId:'g01'},
  {contentId:'m02', genreId:'g01'},
  {contentId:'m03', genreId:'g06'},
  {contentId:'m04', genreId:'g05'},
  {contentId:'m05', genreId:'g03'},
  {contentId:'m06', genreId:'g02'},
  {contentId:'s01', genreId:'g03'},
  {contentId:'s02', genreId:'g03'},
  {contentId:'s03', genreId:'g06'},
  {contentId:'s04', genreId:'g03'}
] AS row
MATCH (g:Genre {id: row.genreId})
OPTIONAL MATCH (m:Movie {id: row.contentId})
OPTIONAL MATCH (s:Series {id: row.contentId})
WITH g, coalesce(m,s) AS c
WHERE c IS NOT NULL
MERGE (c)-[:IN_GENRE]->(g);


// =====================================================
// 9) Relationship: DIRECTED (Director -> Content)
// =====================================================
UNWIND [
  {directorId:'d01', contentId:'m01'},
  {directorId:'d01', contentId:'m02'},
  {directorId:'d02', contentId:'m03'},
  {directorId:'d03', contentId:'m04'},
  {directorId:'d05', contentId:'m05'},
  {directorId:'d05', contentId:'s04'},
  {directorId:'d04', contentId:'s01'},
  {directorId:'d04', contentId:'s02'},
  {directorId:'d02', contentId:'s03'},
  {directorId:'d05', contentId:'m06'}
] AS row
MATCH (d:Director {id: row.directorId})
OPTIONAL MATCH (m:Movie {id: row.contentId})
OPTIONAL MATCH (s:Series {id: row.contentId})
WITH d, coalesce(m,s) AS c
WHERE c IS NOT NULL
MERGE (d)-[:DIRECTED]->(c);


// =====================================================
// 10) Relationship: ACTED_IN (Actor -> Content)
// =====================================================
UNWIND [
  {actorId:'a01', contentId:'m01'},
  {actorId:'a02', contentId:'m02'},
  {actorId:'a08', contentId:'m03'},
  {actorId:'a03', contentId:'m04'},
  {actorId:'a06', contentId:'m06'},
  {actorId:'a04', contentId:'s01'},
  {actorId:'a05', contentId:'s01'},
  {actorId:'a04', contentId:'s02'},
  {actorId:'a09', contentId:'s03'},
  {actorId:'a10', contentId:'s03'},
  {actorId:'a07', contentId:'m05'}
] AS row
MATCH (a:Actor {id: row.actorId})
OPTIONAL MATCH (m:Movie {id: row.contentId})
OPTIONAL MATCH (s:Series {id: row.contentId})
WITH a, coalesce(m,s) AS c
WHERE c IS NOT NULL
MERGE (a)-[:ACTED_IN]->(c);


// =====================================================
// 11) Relationship: WATCHED (User -> Content) with rating
// =====================================================
UNWIND [
  {userId:'u01', contentId:'m01', rating:5},
  {userId:'u01', contentId:'m02', rating:5},
  {userId:'u01', contentId:'s01', rating:4},

  {userId:'u02', contentId:'m03', rating:4},
  {userId:'u02', contentId:'s03', rating:5},
  {userId:'u02', contentId:'m02', rating:4},

  {userId:'u03', contentId:'m04', rating:4},
  {userId:'u03', contentId:'m01', rating:5},
  {userId:'u03', contentId:'s02', rating:4},

  {userId:'u04', contentId:'s01', rating:5},
  {userId:'u04', contentId:'s02', rating:5},
  {userId:'u04', contentId:'m05', rating:4},

  {userId:'u05', contentId:'m06', rating:4},
  {userId:'u05', contentId:'m05', rating:4},
  {userId:'u05', contentId:'s04', rating:5},

  {userId:'u06', contentId:'s03', rating:4},
  {userId:'u06', contentId:'m03', rating:5},
  {userId:'u06', contentId:'m01', rating:4},

  {userId:'u07', contentId:'m04', rating:5},
  {userId:'u07', contentId:'s03', rating:4},
  {userId:'u07', contentId:'m02', rating:4},

  {userId:'u08', contentId:'m05', rating:5},
  {userId:'u08', contentId:'s04', rating:4},
  {userId:'u08', contentId:'m01', rating:4},

  {userId:'u09', contentId:'m02', rating:5},
  {userId:'u09', contentId:'m03', rating:4},
  {userId:'u09', contentId:'s01', rating:4},

  {userId:'u10', contentId:'s02', rating:4},
  {userId:'u10', contentId:'m06', rating:4},
  {userId:'u10', contentId:'m04', rating:5}
] AS row
MATCH (u:User {id: row.userId})
OPTIONAL MATCH (m:Movie {id: row.contentId})
OPTIONAL MATCH (s:Series {id: row.contentId})
WITH u, row, coalesce(m,s) AS c
WHERE c IS NOT NULL
MERGE (u)-[w:WATCHED]->(c)
SET w.rating = row.rating;


// =====================================================
// 12) Quick sanity checks
// =====================================================
MATCH (u:User) RETURN count(u) AS users;
MATCH (m:Movie) RETURN count(m) AS movies;
MATCH (s:Series) RETURN count(s) AS series;
MATCH ()-[w:WATCHED]->() RETURN count(w) AS watched_rels;
```

---

## Polymorphic Content Modeling (Movie | Series)

The system intentionally does not introduce a generic `Content` label.

Instead, it preserves:

- `Movie`
- `Series`

Movies and series differ structurally (for example, `seasons`). A shared label would dilute semantic precision.

To handle polymorphic relationships, the script resolves content using:

```cypher
OPTIONAL MATCH (m:Movie {id: row.contentId})
OPTIONAL MATCH (s:Series {id: row.contentId})
WITH coalesce(m, s) AS c
```

### Trade-off Analysis

| Approach | Pros | Cons |
|---|---|---|
| Generic `Content` label | Simpler relationship creation | Reduced semantic clarity |
| Separate labels (chosen) | Strong modeling integrity | Slightly more verbose resolution |

This design favors structural correctness over minimalism.

---

## Relationship Strategy

The graph is relationship-centric by design.

### `WATCHED` (User → Content)

```cypher
(:User)-[:WATCHED {rating}]->(:Movie|:Series)
```

Why `rating` is on the relationship:

- User-specific
- Contextual
- Non-global

Properties that depend on two entities belong on the relationship.

---

### `ACTED_IN` (Actor → Content)

Supports:

- Filmography traversal
- Actor-based recommendation

---

### `DIRECTED` (Director → Content)

Supports:

- Director affinity scoring
- Style-based recommendation

---

### `IN_GENRE` (Content → Genre)

Supports:

- Genre aggregation
- Preference modeling
- Platform analytics

---

## Relationship Creation Pattern

Each relationship block follows the same deterministic structure:

1. `UNWIND` dataset
2. `MATCH` indexed entities
3. `OPTIONAL MATCH` for polymorphic resolution
4. `coalesce()` collapse
5. `MERGE` relationship

This guarantees:

- Re-runnability
- No duplicate edges
- Stable graph topology

---

## Example Queries (Recommendations + Analytics)

All queries below work with this dataset (users `u01..u10`, movies `m01..m06`, series `s01..s04`).

### 1) Recommend content by shared actors from what a user rated highly
**Goal:** “If the user liked something, recommend other titles with the same actors.”

```cypher
MATCH (u:User {id: 'u01'})-[w:WATCHED]->(c1)
WHERE w.rating >= 4
MATCH (c1)<-[:ACTED_IN]-(a:Actor)-[:ACTED_IN]->(c2)
WHERE NOT (u)-[:WATCHED]->(c2) AND c1 <> c2
RETURN DISTINCT c2.title AS recommendation, collect(DISTINCT a.name)[0..5] AS because_actors
ORDER BY recommendation;
```

### 2) User’s top genres by average rating
```cypher
MATCH (u:User {id: 'u01'})-[w:WATCHED]->(c)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, round(avg(w.rating)*100)/100 AS avg_rating, count(*) AS watched_count
ORDER BY avg_rating DESC, watched_count DESC;
```

### 3) Highest-rated titles overall (movies + series)
```cypher
MATCH (:User)-[w:WATCHED]->(c)
RETURN c.title AS title,
       labels(c) AS type,
       round(avg(w.rating)*100)/100 AS avg_rating,
       count(w) AS ratings
ORDER BY avg_rating DESC, ratings DESC;
```

### 4) “People like you also watched” (user-user similarity)
**Goal:** Find users with similar watch history and recommend unseen titles.

```cypher
MATCH (me:User {id:'u01'})-[:WATCHED]->(c)<-[:WATCHED]-(other:User)
WHERE me <> other
WITH me, other, count(DISTINCT c) AS common_titles
ORDER BY common_titles DESC
LIMIT 3
MATCH (other)-[:WATCHED]->(rec)
WHERE NOT (me)-[:WATCHED]->(rec)
RETURN DISTINCT rec.title AS recommendation, common_titles, other.name AS similar_user
ORDER BY common_titles DESC, recommendation;
```

### 5) Director affinity (which directors the user tends to rate higher)
```cypher
MATCH (u:User {id:'u01'})-[w:WATCHED]->(c)<-[:DIRECTED]-(d:Director)
RETURN d.name AS director, round(avg(w.rating)*100)/100 AS avg_rating, count(*) AS watched_count
ORDER BY avg_rating DESC, watched_count DESC;
```

### 6) Most watched genres (platform analytics)
```cypher
MATCH (:User)-[:WATCHED]->(c)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, count(*) AS total_views
ORDER BY total_views DESC;
```

---

## Scalability & Extension Strategy

The schema is modular and extensible.

It supports future expansion such as:

- `Episode` nodes
- `ProductionCompany`
- Social graph (`FRIEND_OF`)
- Graph Data Science projections
- Hybrid graph + vector search pipelines

The model can evolve toward:

- Real-time recommendation engines
- GDS-based similarity scoring
- Event-based engagement modeling (watch time, completion rate)

---

## Repository Structure

- `streaming_graph.cypher` — Full dataset + constraints
- `README.md` — Architectural documentation (this file)

---

## Architectural Philosophy

This graph is designed with a Staff/Principal mindset:

- Intentional modeling
- Deterministic ingestion
- Relationship semantics over simplicity
- Query-driven structure
- Extension-ready foundation

The focus is not merely correctness, but clarity of architectural reasoning.

This is a recommendation-ready graph structure — not a toy example.
