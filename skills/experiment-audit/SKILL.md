---
name: experiment-audit
description: Audit trail and compliance tracking for ARIS experiments. Records all experiment creation, state transitions, resource usage, and results. Provides traceability for reproduceability and analysis. Integrates with all other ARIS experiment skills.
allowed_tools: Bash, Read, Write, Grep, Glob, Agent, Skill
version: 1.0.0
tags: [aris, experiment, audit, compliance, traceability]
context:
  - Logs all experiment lifecycle events
  - Tracks resource consumption and cost attribution
  - Records data lineage and artifact origins
  - Provides tamper-evident audit trail
  - Supports compliance reporting and experiment reproduction
---

# Experiment Audit

The experiment-audit skill provides comprehensive audit logging for all ARIS experiment activities. It creates an immutable record of experiment creation, state transitions, resource usage, and results to support reproduceability, compliance, and post-hoc analysis.

## Usage

Load this skill when you need to:
- Create an audit trail for experiment activities
- Trace the full history of an experiment
- Generate compliance reports
- Reproduce past experiment conditions
- Investigate experiment failures or anomalies

## Audit Event Types

| Event Type | Description |
|------------|-------------|
| `experiment_created` | New experiment registered |
| `state_transition` | Experiment moved between states |
| `resource_allocated` | Compute resources assigned |
| `resource_released` | Compute resources returned |
| `checkpoint_created` | Recovery point saved |
| `checkpoint_restored` | Recovery point loaded |
| `metrics_recorded` | Periodic metrics snapshot |
| `alert_triggered` | Anomaly or threshold breach |
| `results_captured` | Final experiment output stored |
| `experiment_terminated` | Final state reached |

## Commands

### log_event

Record an audit event.

```bash
experiment-audit log_event --event_type state_transition \
  --experiment_id exp_20250513_001 \
  --from_state planned \
  --to_state running \
  --actor ablation-planner \
  --reason "Manual start"
```

### trace

Get full audit trace for an experiment.

```bash
experiment-audit trace --experiment_id exp_20250513_001
```

### query

Query audit logs with filters.

```bash
experiment-audit query --event_type alert_triggered --severity warning
experiment-audit query --actor ablation-planner --from "2025-05-01T00:00:00Z"
experiment-audit query --experiment_id exp_20250513_001 --event_type results_captured
```

### report

Generate an audit report for an experiment or time range.

```bash
experiment-audit report --experiment_id exp_20250513_001 --output /tmp/audit_report.md
experiment-audit report --from "2025-05-01T00:00:00Z" --to "2025-05-13T23:59:59Z" --output /tmp/monthly_audit.md
```

### verify

Verify integrity of audit trail (tamper detection).

```bash
experiment-audit verify --experiment_id exp_20250513_001
```

## Audit Log Format

Logs are stored in `~/.cache/aris/audit/` as append-only JSONL files, rotated daily.

```json
{
  "timestamp": "2025-05-13T10:00:00.123Z",
  "event_id": "evt_abc123def456",
  "event_type": "experiment_created",
  "experiment_id": "exp_20250513_001",
  "actor": "ablation-planner",
  "details": {
    "name": "ablation-study-layers",
    "spec_version": "1.0",
    "parameters": {
      "num_layers": [2, 4, 6, 8],
      "batch_size": 32
    }
  },
  "checksum": "sha256:abc123..."
}
```

## Compliance Features

- **Immutability**: Append-only logs with write-once storage
- **Checksum integrity**: Each event includes SHA-256 of previous event (chain)
- **Actor tracking**: All actions attributed to specific agents/skills
- **Time verification**: NTP-synced timestamps
- **Data lineage**: Full traceability of datasets, models, artifacts

## Graceful Degradation

If primary audit storage is unavailable:
- Buffer events in `~/.cache/aris/audit/pending/`
- Sync when primary storage restored
- Never drop events - they are critical for compliance

## Integration Points

- experiment-bridge: logs all state transitions
- run-experiment: logs resource allocation/release and results capture
- monitor-experiment: logs alerts and metrics recordings
- analyze-results: logs analysis completion and findings