// =====================================================
// 0) (Optional) Clean database — use ONLY in test envs
// =====================================================
// MATCH (n) DETACH DELETE n;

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
