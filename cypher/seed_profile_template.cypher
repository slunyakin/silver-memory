// =============================================================================
// Silver Memory — Profile Seed Template
//
// HOW TO USE:
//   1. Copy this file to cypher/seed_profile.cypher  (git-ignored)
//   2. Replace every <PLACEHOLDER> with your actual values
//   3. Run:
//        cypher-shell -u neo4j -p <password> \
//          -a neo4j+s://<instance>.databases.neo4j.io \
//          --file cypher/seed_profile.cypher
//
// This file is safe to commit — it contains no real data.
// seed_profile.cypher (your filled copy) is git-ignored.
// =============================================================================

// -----------------------------------------------------------------------------
// 1. Create the User root node (idempotent)
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})   // e.g., 'serhiy' or a UUID
ON CREATE SET
  u.name       = '<YOUR_NAME>',          // e.g., 'Serhiy Lunyakin'
  u.created_at = datetime()
ON MATCH SET
  u.name       = '<YOUR_NAME>';

// -----------------------------------------------------------------------------
// 2. Semantic Memory — Identity & Role
// Category: "identity"
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p1:Profile {user_id: '<YOUR_USER_ID>', key: 'full_name'})
SET p1.value = '<YOUR_NAME>', p1.category = 'identity'
MERGE (u)-[:HAS_PROFILE]->(p1)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'role'})
SET p2.value = '<YOUR_ROLE>',             // e.g., 'Senior Software Engineer'
    p2.category = 'identity'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'timezone'})
SET p3.value = '<YOUR_TIMEZONE>',         // e.g., 'Europe/Kyiv'
    p3.category = 'identity'
MERGE (u)-[:HAS_PROFILE]->(p3);

// -----------------------------------------------------------------------------
// 3. Semantic Memory — Coding Preferences
// Category: "coding"
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p:Profile {user_id: '<YOUR_USER_ID>', key: 'preferred_language'})
SET p.value = '<LANGUAGE>',               // e.g., 'Python'
    p.category = 'coding'
MERGE (u)-[:HAS_PROFILE]->(p)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'secondary_languages'})
SET p2.value = '<LANGUAGES>',             // e.g., 'TypeScript, SQL, Bash'
    p2.category = 'coding'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'code_style'})
SET p3.value = '<STYLE>',                 // e.g., 'concise, no over-engineering, no unnecessary comments'
    p3.category = 'coding'
MERGE (u)-[:HAS_PROFILE]->(p3)

MERGE (p4:Profile {user_id: '<YOUR_USER_ID>', key: 'test_approach'})
SET p4.value = '<TEST_APPROACH>',         // e.g., 'pytest, unit + integration, no mocking overkill'
    p4.category = 'coding'
MERGE (u)-[:HAS_PROFILE]->(p4)

MERGE (p5:Profile {user_id: '<YOUR_USER_ID>', key: 'version_control'})
SET p5.value = '<VC_PREFERENCES>',        // e.g., 'Git, conventional commits, feature branches'
    p5.category = 'coding'
MERGE (u)-[:HAS_PROFILE]->(p5);

// -----------------------------------------------------------------------------
// 4. Semantic Memory — AI & Agent Preferences
// Category: "ai_tools"
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p:Profile {user_id: '<YOUR_USER_ID>', key: 'preferred_ai_model'})
SET p.value = '<MODEL>',                  // e.g., 'claude-sonnet-4-6'
    p.category = 'ai_tools'
MERGE (u)-[:HAS_PROFILE]->(p)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'ai_interaction_style'})
SET p2.value = '<STYLE>',                 // e.g., 'direct and concise, no preamble, no emoji'
    p2.category = 'ai_tools'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'agent_tools_used'})
SET p3.value = '<TOOLS>',                 // e.g., 'Claude Code, Cursor, GitHub Copilot'
    p3.category = 'ai_tools'
MERGE (u)-[:HAS_PROFILE]->(p3);

// -----------------------------------------------------------------------------
// 5. Semantic Memory — Infrastructure & Stack
// Category: "infrastructure"
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p:Profile {user_id: '<YOUR_USER_ID>', key: 'cloud_provider'})
SET p.value = '<CLOUD>',                  // e.g., 'AWS'
    p.category = 'infrastructure'
MERGE (u)-[:HAS_PROFILE]->(p)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'container_tooling'})
SET p2.value = '<CONTAINERS>',            // e.g., 'Docker, Docker Compose, no K8s for personal projects'
    p2.category = 'infrastructure'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'databases'})
SET p3.value = '<DATABASES>',             // e.g., 'PostgreSQL, Neo4j, Redis'
    p3.category = 'infrastructure'
MERGE (u)-[:HAS_PROFILE]->(p3);

// -----------------------------------------------------------------------------
// 6. Semantic Memory — Communication & Work Style
// Category: "work_style"
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p:Profile {user_id: '<YOUR_USER_ID>', key: 'communication_style'})
SET p.value = '<COMM_STYLE>',             // e.g., 'direct, prefer written async over meetings'
    p.category = 'work_style'
MERGE (u)-[:HAS_PROFILE]->(p)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'documentation_preference'})
SET p2.value = '<DOC_PREF>',              // e.g., 'minimal inline comments, prefer self-documenting code'
    p2.category = 'work_style'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'review_style'})
SET p3.value = '<REVIEW_STYLE>',          // e.g., 'focus on correctness and simplicity, not style nits'
    p3.category = 'work_style'
MERGE (u)-[:HAS_PROFILE]->(p3);

// -----------------------------------------------------------------------------
// 7. Standing Instructions for Agents
// Category: "agent_instructions"
// These are rules agents should follow in every session.
// -----------------------------------------------------------------------------
MERGE (u:User {id: '<YOUR_USER_ID>'})

MERGE (p:Profile {user_id: '<YOUR_USER_ID>', key: 'instruction_response_style'})
SET p.value = '<INSTRUCTION>',            // e.g., 'Be concise. No preamble. No filler words.'
    p.category = 'agent_instructions'
MERGE (u)-[:HAS_PROFILE]->(p)

MERGE (p2:Profile {user_id: '<YOUR_USER_ID>', key: 'instruction_code_changes'})
SET p2.value = '<INSTRUCTION>',           // e.g., 'Only change what was asked. Do not refactor surrounding code.'
    p2.category = 'agent_instructions'
MERGE (u)-[:HAS_PROFILE]->(p2)

MERGE (p3:Profile {user_id: '<YOUR_USER_ID>', key: 'instruction_commits'})
SET p3.value = '<INSTRUCTION>',           // e.g., 'Use conventional commits. Never commit secrets.'
    p3.category = 'agent_instructions'
MERGE (u)-[:HAS_PROFILE]->(p3);

// -----------------------------------------------------------------------------
// 8. Verification — after running, check the counts
// -----------------------------------------------------------------------------
// MATCH (u:User)-[:HAS_PROFILE]->(p:Profile)
// RETURN u.name AS user, p.category AS category, count(p) AS facts
// ORDER BY category;
