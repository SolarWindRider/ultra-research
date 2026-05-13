---
name: research-review
description: Get a deep critical review of research. Use when user says "review my research", "help me review", "get external review", or wants critical feedback on research ideas, papers, or experimental results.
argument-hint: [topic-or-scope]
allowed-tools: Bash(*), Read, Grep, Glob, Write, Edit, Agent
---

# Research Review via External LLM (xhigh reasoning)

Get a multi-round critical review of research work from an external LLM with maximum reasoning depth.

**Note:** This skill supports two modes:
1. **Codex MCP mode** (preferred): Uses GPT-5.4 via Codex MCP for deep adversarial review
2. **Local mode** (fallback): Uses WebSearch + Read + Write to simulate review without external LLM

## Runtime Availability Check

```bash
# Check if Codex MCP is available
if [ -f ~/.config/opencode/skills/research-review/check_codex.sh ] && bash ~/.config/opencode/skills/research-review/check_codex.sh 2>/dev/null; then
  CODEX_AVAILABLE=true
else
  CODEX_AVAILABLE=false
  echo "INFO: Codex MCP not available — running in local review mode" >&2
fi
```

## Context: $ARGUMENTS

## Workflow

### Step 1: Gather Research Context
Before calling the external reviewer, compile a comprehensive briefing:
1. Read project narrative documents (e.g., STORY.md, README.md, paper drafts)
2. Read any memory/notes files for key findings and experiment history
3. Identify: core claims, methodology, key results, known weaknesses

### Step 2: Initial Review (Round 1)

**If Codex MCP is available**, send a detailed prompt with xhigh reasoning:

```
:
  config: {"model_reasoning_effort": "xhigh"}
  prompt: |
    [Full research context + specific questions]
    Please act as a senior ML reviewer (NeurIPS/ICML level). Identify:
    1. Logical gaps or unjustified claims
    2. Missing experiments that would strengthen the story
    3. Narrative weaknesses
    4. Whether the contribution is sufficient for a top venue
    Please be brutally honest.
```

**If Codex MCP is NOT available**, perform local review:

1. Use WebSearch to find the 5-10 most relevant recent papers on the topic
2. Read their related work and limitations sections
3. Compare against the user's research claims
4. Identify: logical gaps, missing evidence, weaknesses, potential improvements
5. Present findings as a structured review document

### Step 3: Iterative Dialogue (Rounds 2-N, Codex MCP mode only)

**If Codex is available**, use `-reply` with the returned `threadId` to continue the conversation:

For each round:
1. **Respond** to criticisms with evidence/counterarguments
2. **Ask targeted follow-ups** on the most actionable points
3. **Request specific deliverables**: experiment designs, paper outlines, claims matrices

Key follow-up patterns:
- "If we reframe X as Y, does that change your assessment?"
- "What's the minimum experiment to satisfy concern Z?"
- "Please design the minimal additional experiment package (highest acceptance lift per GPU week)"
- "Please write a mock NeurIPS/ICML review with scores"
- "Give me a results-to-claims matrix for possible experimental outcomes"

### Step 4: Convergence
Stop iterating when:
- Both sides agree on the core claims and their evidence requirements (Codex mode)
- Or: local review has identified all major weaknesses (local mode)

### Step 5: Document Everything
Save the full interaction and conclusions to a review document in the project root:
- Round-by-round summary of criticisms and responses (Codex mode)
- Final consensus on claims, narrative, and experiments
- Claims matrix (what claims are allowed under each possible outcome)
- Prioritized TODO list with estimated compute costs
- Paper outline if discussed

Update project memory/notes with key review conclusions.

## Key Rules

- **ALWAYS use `config: {"model_reasoning_effort": "xhigh"}`** for Codex review calls (Codex mode)
- Send comprehensive context in Round 1 — the external model cannot read your files
- Be honest about weaknesses — hiding them leads to worse feedback
- Push back on criticisms you disagree with, but accept valid ones
- Focus on ACTIONABLE feedback — "what experiment would fix this?"
- Document the threadId for potential future resumption (Codex mode)
- The review document should be self-contained (readable without the conversation)
- **Local mode confidence**: When Codex is not available, review quality is lower. Flag all findings as "needs validation" and note specific areas where external review would help most.

## Prompt Templates

### For initial review (Codex mode):
"I'm going to present a complete ML research project for your critical review. Please act as a senior ML reviewer (NeurIPS/ICML level)..."

### For experiment design (Codex mode):
"Please design the minimal additional experiment package that gives the highest acceptance lift per GPU week. Our compute: [describe]. Be very specific about configurations."

### For paper structure (Codex mode):
"Please turn this into a concrete paper outline with section-by-section claims and figure plan."

### For claims matrix (Codex mode):
"Please give me a results-to-claims matrix: what claim is allowed under each possible outcome of experiments X and Y?"

### For mock review (Codex mode):
"Please write a mock NeurIPS review with: Summary, Strengths, Weaknesses, Questions for Authors, Score, Confidence, and What Would Move Toward Accept."

## Review Tracing

**When Codex MCP is used**, after each `` or `-reply` reviewer call, save the trace following `shared-references/review-tracing.md`. Use `tools/save_trace.sh` or write files directly to `.aris/traces/<skill>/<date>_run<NN>/`. Respect the `--- trace:` parameter (default: `full`).

When running in local-only mode, no tracing is performed.