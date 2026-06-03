# Silver Memory — Agent Context

## Project Goal

Shared persistent memory for AI agents via Neo4j AuraDB + official Neo4j MCP server.
Eliminates the need to re-paste user profile/context into every new agent session.

## Architecture

- **Database:** Neo4j AuraDB (cloud, free tier)
- **MCP Server:** `@neo4j/mcp-neo4j-memory` (official, STDIO transport)
- **Schema files:** `cypher/schema.cypher` (constraints + indexes), `cypher/seed_profile_template.cypher`
- **Config example:** `config/mcp_settings_example.json` → goes into `~/.claude/settings.json`
- **Scope:** Single user, multi-session, multi-agent

## Graph Schema (Node Labels)

`User` → `Profile` (HAS_PROFILE)
`User` → `Session` (HAD_SESSION) → `Project` (WORKED_ON), `Decision` (MADE_DECISION), `Lesson` (LEARNED), `Entity` (MENTIONS)
`Entity` → `Observation` (HAS_OBSERVATION)
`Entity` → `Entity` (RELATED_TO)
`Project` → `Project` (PART_OF)

## Implementation Phases

- **Phase 0:** Seed user profile from existing document → `cypher/seed_profile.cypher` (git-ignored)
- **Phase 1:** AuraDB setup + MCP config + verify `get_profile_summary()` works
- **Phase 2:** Session memory — `record_session`, `get_recent_sessions`
- **Phase 3:** Project context — `get_project_context`, `find_related`
- **Phase 4:** Custom Python MCP extensions (only if official server has gaps)

## Prior Art: GBrain (https://github.com/garrytan/gbrain)

**What it is:** Full-scale institutional knowledge brain by Garry Tan (YC). 20k+ stars.
PostgreSQL + pgvector + Git/Markdown as system of record. 30+ MCP tools.

**Key ideas worth borrowing:**

### 1. Background enrichment loops
GBrain runs cron jobs that autonomously deduplicate entities, fix citations, and detect
contradictions. Silver-memory could adopt a similar pattern:
- Periodic job to merge duplicate `Entity` nodes (same person/tool referenced differently)
- Auto-link `Observation` nodes that contradict each other
- Consolidate multiple short `Lesson` nodes into a single synthesized one

### 2. Hybrid search (BM25 + vector + graph)
GBrain combines keyword search (BM25), vector similarity (pgvector HNSW), and graph
traversal — called Reciprocal Rank Fusion. Gains +31.4 P@5 over vector-only.
Neo4j supports all three natively. Worth wiring up the full-text index + future vector
index + Cypher traversal into a single `search_memory()` implementation.

### 3. Typed relationship extraction without LLM calls
GBrain parses wikilink syntax (`[[wiki/people/bob]]`) to extract entities and typed edges
at zero LLM cost. Silver-memory could adopt a lightweight convention: when agents write
observations or decisions, embed structured tags that get parsed into graph edges
(e.g., `#uses:Python`, `#decides:use-neo4j`) — auto-creating `RELATED_TO` edges.

### 4. Schema packs / versioned schema
GBrain ships multiple schema packs (`gbrain-base`, `gbrain-base-v2`) and supports
migrations. As silver-memory's node types evolve, version the schema via numbered
`cypher/migrations/v001_*.cypher` files rather than editing `schema.cypher` in place.

### 5. Soft-delete via git
GBrain treats git deletions as soft-deletes in the DB. Silver-memory equivalent:
never hard-delete `Session`, `Decision`, or `Lesson` nodes — add a `deleted_at` property
and filter in queries. Preserves full audit trail.

### 6. Synthesis tool (not just retrieval)
GBrain's `query` tools return synthesized answers with citations, not raw nodes.
Silver-memory's `search_memory()` could include a synthesis layer:
call Neo4j → retrieve N relevant nodes → pass to Claude → return a paragraph answer
with node references. More useful than raw graph output for agents.

## What GBrain Does NOT Cover (Silver-Memory's Differentiation)

- Dedicated `Session` node model (start/end, agent type, project link)
- Explicit `Decision` and `Lesson` capture optimized for agent workflows
- Profile summary injection pattern for system prompts
- Lightweight single-user setup — GBrain is significantly heavier (Bun runtime, git brain, schema packs)
