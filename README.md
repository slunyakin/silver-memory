# Silver Memory

Shared persistent memory for AI agents via Neo4j + MCP.

Multiple Claude Code sessions (and other AI tools) all read from and write to the same Neo4j graph, eliminating the need to re-paste your profile or context into every new session.

---

## Problem

Each AI agent subscription starts blank. You have to repeat your profile, preferences, and project context in every new session.

## Solution

A Neo4j knowledge graph stores your memory. The official Neo4j MCP server exposes it to every agent. Any session can:
- Load your profile on start
- Record decisions and lessons
- Search past context semantically
- Build up project knowledge over time

---

## Why Neo4j over Marketplace Alternatives

| Option | Setup | Cost | Cross-device | Graph? | Notes |
|--------|-------|------|-------------|--------|-------|
| **Neo4j AuraDB** *(this project)* | ~30 min | Free tier | Yes | Native | Full control, richest relational model |
| `@modelcontextprotocol/server-memory` | Zero | Free | No (local SQLite) | Yes | Great for single-machine; no cloud sync |
| Mem0 free tier | 5 min | Free (10K/mo) | Yes | Pro only | Fastest start; flat storage on free tier |
| OpenMemory MCP (Mem0 local) | ~15 min | Free | No | No | Privacy-first, Docker-based |

**Neo4j was chosen** for full ownership of the data and schema, native graph relationships (not just vector similarity), and no vendor dependency on a third-party memory service.

---

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                  AI Agent Sessions                   │
│  [Claude Code A] [Claude Code B] [Other Agent C]    │
└────────────────────┬────────────────────────────────┘
                     │ MCP (STDIO)
┌────────────────────▼────────────────────────────────┐
│           @neo4j/mcp-neo4j-memory                    │
│  (official Neo4j MCP server, npx-spawned per session)│
└────────────────────┬────────────────────────────────┘
                     │ Bolt+TLS
┌────────────────────▼────────────────────────────────┐
│              Neo4j AuraDB (cloud)                    │
│  Single user graph: profile, sessions, projects,     │
│  decisions, lessons, entities, observations          │
└─────────────────────────────────────────────────────┘
```

---

## Memory Model

| Layer | What it stores | Examples |
|-------|---------------|---------|
| **Semantic** | Facts about the user | Preferred language, code style, tools |
| **Episodic** | What happened in past sessions | Summaries, problem→solution pairs |
| **Procedural** | How work gets done | Preferred workflows, recurring patterns |

---

## Graph Schema

### Nodes

| Label | Key Properties |
|-------|----------------|
| `User` | `id`, `name`, `created_at` |
| `Profile` | `key`, `value`, `category` |
| `Session` | `id`, `agent`, `started_at`, `summary` |
| `Project` | `name`, `description`, `tech_stack[]` |
| `Decision` | `description`, `rationale`, `made_at` |
| `Lesson` | `description`, `context`, `learned_at` |
| `Entity` | `name`, `type`, `description` |
| `Observation` | `content`, `source`, `confidence`, `created_at` |

### Relationships

| Relationship | From → To |
|-------------|-----------|
| `HAS_PROFILE` | User → Profile |
| `HAD_SESSION` | User → Session |
| `WORKED_ON` | Session → Project |
| `MADE_DECISION` | Session → Decision |
| `LEARNED` | Session → Lesson |
| `MENTIONS` | Session → Entity |
| `RELATED_TO` | Entity → Entity |
| `HAS_OBSERVATION` | Entity → Observation |
| `PART_OF` | Project → Project |

---

## Setup

### 1. Create a Neo4j AuraDB instance

1. Go to [console.neo4j.io](https://console.neo4j.io)
2. Create a free AuraDB instance
3. Download the credentials file — note `NEO4J_URI`, `NEO4J_USERNAME`, `NEO4J_PASSWORD`

### 2. Apply the schema

In the Neo4j AuraDB browser or via `cypher-shell`:

```bash
cypher-shell -u neo4j -p <password> \
  -a neo4j+s://<instance>.databases.neo4j.io \
  --file cypher/schema.cypher
```

### 3. Seed your profile

Edit `cypher/seed_profile_template.cypher` to fill in your actual profile facts, then run it:

```bash
cypher-shell -u neo4j -p <password> \
  -a neo4j+s://<instance>.databases.neo4j.io \
  --file cypher/seed_profile.cypher
```

### 4. Configure Claude Code

Add to `~/.claude/settings.json` (global — applies to all sessions):

```json
{
  "mcpServers": {
    "neo4j-memory": {
      "command": "npx",
      "args": ["-y", "@neo4j/mcp-neo4j-memory"],
      "env": {
        "NEO4J_URI": "neo4j+s://<your-instance>.databases.neo4j.io",
        "NEO4J_USERNAME": "neo4j",
        "NEO4J_PASSWORD": "<your-password>"
      }
    }
  }
}
```

See `config/mcp_settings_example.json` for the full example.

### 5. Verify

In any Claude Code session, run `/mcp` — you should see `neo4j-memory` listed as an active server.

---

## Agent Workflow

### Session Start (agent does this automatically)
```
1. get_profile_summary()       → load user context into system prompt
2. get_recent_sessions(3)      → see what was worked on recently
3. get_project_context(name)   → if a project is mentioned, load its context
```

### During Session
```
- User expresses a preference  → set_profile_fact(key, value, category)
- Referencing past work        → search_memory(query)
- New concept or entity noted  → add_observation(entity, type, content)
```

### Session End
```
1. record_session(summary, project, decisions[], lessons[])
2. add_decision(description, rationale)   → for any key choices made
3. add_lesson(description, context)       → for any failures or insights
```

---

## MCP Tool Reference

### Profile
| Tool | Description |
|------|-------------|
| `get_user_profile(user_id?)` | All profile facts for the user |
| `set_profile_fact(key, value, category)` | Store/update a preference |
| `get_profile_summary()` | Natural-language summary for system prompt injection |

### Read
| Tool | Description |
|------|-------------|
| `search_memory(query, memory_type?, limit?)` | Semantic search across all memory |
| `get_recent_sessions(limit?)` | N most recent session summaries |
| `get_project_context(project_name)` | Full context: decisions, tech stack, lessons |
| `find_related(entity_name, depth?)` | Graph traversal from a named entity |

### Write
| Tool | Description |
|------|-------------|
| `record_session(summary, project?, decisions[], lessons[])` | Persist a session |
| `add_observation(entity_name, entity_type, observation)` | Fact about an entity |
| `add_lesson(description, context)` | Lesson learned |
| `add_decision(description, rationale, project?)` | Architectural decision |
| `link_entities(from, to, relationship_type, properties?)` | Relate two entities |

### Utility
| Tool | Description |
|------|-------------|
| `list_projects()` | All known projects |
| `get_schema()` | Current graph labels and relationship types |

---

## Files

```
silver-memory/
├── cypher/
│   ├── schema.cypher                  # Constraints and indexes (run once)
│   └── seed_profile_template.cypher   # Template: fill with your profile, run once
├── config/
│   └── mcp_settings_example.json      # Example ~/.claude/settings.json snippet
└── README.md
```

---

## Acceptance Criteria

| # | Criterion |
|---|-----------|
| AC1 | Fresh session calls `get_profile_summary()` and receives non-empty summary with name, language, style |
| AC2 | Decision recorded in session A is retrievable via `search_memory()` in session B |
| AC3 | `get_project_context(name)` returns decisions, lessons, and tech stack for a known project |
| AC4 | After `set_profile_fact(key, new_value)`, next `get_profile_summary()` reflects the update |
| AC5 | `search_memory("how did I solve X")` returns related past context even with different wording |
| AC6 | Seed import populates `Profile` nodes matching all sections of the source profile document |
| AC7 | `/mcp` in Claude Code shows `neo4j-memory` active; tools respond without errors on 2+ devices |
