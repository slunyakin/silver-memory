// =============================================================================
// Silver Memory — Neo4j Schema
// Run once against your AuraDB instance to set up constraints and indexes.
//
// Usage:
//   cypher-shell -u neo4j -p <password> \
//     -a neo4j+s://<instance>.databases.neo4j.io \
//     --file cypher/schema.cypher
// =============================================================================

// -----------------------------------------------------------------------------
// Uniqueness Constraints
// These also create an index automatically.
// -----------------------------------------------------------------------------

CREATE CONSTRAINT user_id_unique IF NOT EXISTS
  FOR (u:User) REQUIRE u.id IS UNIQUE;

CREATE CONSTRAINT profile_key_unique IF NOT EXISTS
  FOR (p:Profile) REQUIRE (p.user_id, p.key) IS UNIQUE;

CREATE CONSTRAINT session_id_unique IF NOT EXISTS
  FOR (s:Session) REQUIRE s.id IS UNIQUE;

CREATE CONSTRAINT project_name_unique IF NOT EXISTS
  FOR (p:Project) REQUIRE p.name IS UNIQUE;

CREATE CONSTRAINT entity_name_unique IF NOT EXISTS
  FOR (e:Entity) REQUIRE e.name IS UNIQUE;

// -----------------------------------------------------------------------------
// Existence Constraints (required fields)
// -----------------------------------------------------------------------------

CREATE CONSTRAINT user_name_exists IF NOT EXISTS
  FOR (u:User) REQUIRE u.name IS NOT NULL;

CREATE CONSTRAINT profile_value_exists IF NOT EXISTS
  FOR (p:Profile) REQUIRE p.value IS NOT NULL;

CREATE CONSTRAINT session_summary_exists IF NOT EXISTS
  FOR (s:Session) REQUIRE s.summary IS NOT NULL;

// -----------------------------------------------------------------------------
// Indexes for frequent query patterns
// -----------------------------------------------------------------------------

// Profile lookup by category (e.g., "coding", "tools", "communication")
CREATE INDEX profile_category IF NOT EXISTS
  FOR (p:Profile) ON (p.category);

// Session lookup by agent type and time
CREATE INDEX session_agent IF NOT EXISTS
  FOR (s:Session) ON (s.agent);

CREATE INDEX session_started_at IF NOT EXISTS
  FOR (s:Session) ON (s.started_at);

// Entity lookup by type (e.g., "tool", "framework", "person", "concept")
CREATE INDEX entity_type IF NOT EXISTS
  FOR (e:Entity) ON (e.type);

// Observation lookup by source and confidence
CREATE INDEX observation_source IF NOT EXISTS
  FOR (o:Observation) ON (o.source);

CREATE INDEX observation_created_at IF NOT EXISTS
  FOR (o:Observation) ON (o.created_at);

// Decision and Lesson time-based retrieval
CREATE INDEX decision_made_at IF NOT EXISTS
  FOR (d:Decision) ON (d.made_at);

CREATE INDEX lesson_learned_at IF NOT EXISTS
  FOR (l:Lesson) ON (l.learned_at);

// Project tech stack (array property — requires full-text or individual index)
CREATE INDEX project_description IF NOT EXISTS
  FOR (p:Project) ON (p.description);

// -----------------------------------------------------------------------------
// Full-Text Search Index (for semantic search fallback without vector support)
// Covers the main text fields agents will search across.
// -----------------------------------------------------------------------------

CREATE FULLTEXT INDEX memory_fulltext IF NOT EXISTS
  FOR (n:Profile|Session|Decision|Lesson|Observation|Entity)
  ON EACH [
    n.value,
    n.summary,
    n.description,
    n.content,
    n.rationale,
    n.context,
    n.name
  ];

// -----------------------------------------------------------------------------
// Vector Index (for semantic similarity search via embeddings)
// Requires Neo4j 5.11+ and a vector-enabled AuraDB tier.
// Set dimensions to match your embedding model (e.g., 1536 for text-embedding-3-small).
// Uncomment and adjust when you enable embedding generation.
// -----------------------------------------------------------------------------

// CREATE VECTOR INDEX memory_embeddings IF NOT EXISTS
//   FOR (n:Observation) ON n.embedding
//   OPTIONS {
//     indexConfig: {
//       `vector.dimensions`: 1536,
//       `vector.similarity_function`: 'cosine'
//     }
//   };

// =============================================================================
// Verification — run after applying schema:
//
//   SHOW CONSTRAINTS;
//   SHOW INDEXES;
// =============================================================================
