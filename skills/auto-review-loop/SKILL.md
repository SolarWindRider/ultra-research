---
name: auto-review-loop
description: Continuous automated review loop for ARIS experiments. Monitors running experiments, detects issues, triggers analysis, and queues follow-up actions. Provides self-healing experimentation with minimal human intervention.
allowed_tools: Bash, Read, Write, Grep, Glob, Agent, Skill
version: 1.0.0
tags: [aris, experiment, automation, review, loop]
context:
  - Orchestrates the experiment lifecycle as a continuous loop
  - Monitors experiment health via monitor-experiment
  - Triggers analyze-results on completion or anomaly
  - Coordinates with experiment-bridge for state management
  - Logs all loop activities to experiment-audit
  - Supports graceful degradation when components unavailable
---

# Auto Review Loop

The auto-review-loop skill implements a continuous self-healing experimentation workflow. It orchestrates the interaction between experiment-bridge, run-experiment, monitor-experiment, analyze-results, and experiment-audit to create an autonomous experimentation pipeline.

## Loop Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      Auto Review Loop                           │
│                                                                 │
│  ┌─────────────┐    ┌──────────────┐    ┌──────────────────┐  │
│  │ experiment-  │───▶│ run-         │───▶│ monitor-         │  │
│  │ bridge      │    │ experiment   │    │ experiment       │  │
│  └─────────────┘    └──────────────┘    └──────────────────┘  │
│         ▲                                          │          │
│         │                                          ▼          │
│         │              ┌──────────────┐    ┌──────────────────┐  │
│         └──────────────│ experiment-  │◀───│ analyze-results  │  │
│                        │ audit       │    │                  │  │
│                        └──────────────┘    └──────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Loop States

| State | Description |
|-------|-------------|
| `idle` | No active experiments, waiting for work |
| `monitoring` | Actively watching running experiments |
| `analyzing` | Processing completed experiment results |
| `planning` | Triggering follow-up experiments based on findings |
| `error` | Loop encountered an error (self-healing mode) |

## Commands

### start

Start the auto-review loop.

```bash
auto-review-loop start --mode continuous
```

### status

Check loop status and active experiments.

```bash
auto-review-loop status
```

### enqueue

Add an experiment to the loop queue.

```bash
auto-review-loop enqueue --spec /path/to/experiment_spec.yaml
```

### trigger_analysis

Manually trigger analysis for a specific experiment.

```bash
auto-review-loop trigger_analysis --experiment_id exp_20250513_001
```

### pause

Pause the loop (experiments continue, monitoring pauses).

```bash
auto-review-loop pause --reason "Resource constraints"
```

### resume

Resume a paused loop.

```bash
auto-review-loop resume
```

### stop

Stop the loop entirely.

```bash
auto-review-loop stop --graceful true
```

## Loop Behavior

### On Experiment Completion

1. Monitor-experiment reports completion to auto-review-loop
2. Auto-review-loop transitions to `analyzing` state
3. Triggers analyze-results for the completed experiment
4. Logs analysis completion to experiment-audit
5. Checks if follow-up experiments are needed
6. If ablation study, enqueues next configuration
7. Returns to `monitoring` or `idle` state

### On Anomaly Detection

1. Monitor-experiment detects anomaly, alerts auto-review-loop
2. Auto-review-loop logs alert to experiment-audit
3. Evaluates anomaly severity:
   - **Low**: Log and continue monitoring
   - **Medium**: Pause experiment, wait for manual review
   - **High**: Terminate experiment, trigger failure analysis
4. Records decision and outcome to experiment-audit

### On Experiment Failure

1. Run-experiment reports failure to auto-review-loop
2. Auto-review-loop logs failure to experiment-audit
3. Triggers analyze-results with `failure_analysis` mode
4. If retriable, enqueues retry with adjusted parameters
5. If non-retriable, marks experiment as failed and notifies

## Self-Healing Capabilities

- **Automatic retry** with exponential backoff for transient failures
- **Resource rebalancing** if GPU becomes unavailable
- **Checkpoint recovery** for long-running experiments
- **Graceful degradation** when components are unavailable

### Retry Policy

```yaml
max_retries: 3
backoff_multiplier: 2
initial_delay_seconds: 30
retry_on_errors:
  - OOM
  - GPU_UNAVAILABLE
  - NETWORK_TIMEOUT
do_not_retry_on_errors:
  - INVALID_CONFIG
  - DATA_NOT_FOUND
```

## Configuration

```yaml
loop:
  mode: continuous  # continuous, batch, manual
  check_interval_seconds: 30
  max_concurrent_experiments: 4
  auto_enqueue_ablation: true

monitoring:
  heartbeat_timeout_seconds: 60
  anomaly_severity_threshold: high

analysis:
  auto_trigger_on_completion: true
  auto_trigger_on_anomaly: true
  report_format: markdown

notifications:
  on_failure: true
  on_completion: false
  on_anomaly: true
```

## Integration with experiment-audit

All loop activities are logged:

```bash
# Log loop state transition
experiment-audit log_event --event_type loop_state_transition \
  --actor auto-review-loop \
  --details '{"from_state": "monitoring", "to_state": "analyzing", "reason": "experiment completed"}'

# Log decision
experiment-audit log_event --event_type loop_decision \
  --actor auto-review-loop \
  --details '{"decision": "retry_experiment", "experiment_id": "exp_001", "reason": "transient failure", "attempt": 2}'
```

## Graceful Degradation

If experiment-bridge unavailable:
- Continue monitoring running experiments
- Queue experiment creations for when bridge restores

If monitor-experiment unavailable:
- Run-experiment writes local heartbeats
- Auto-review-loop reads heartbeats directly
- Sync state when monitor restores

If analyze-results unavailable:
- Queue analysis tasks
- Store raw results for later analysis
- Notify when analysis is pending

## Usage Examples

### Continuous Experimentation

```bash
# Start loop and enqueue initial experiments
auto-review-loop start --mode continuous
auto-review-loop enqueue --spec /path/to/grid_search_spec.yaml

# Loop will automatically run, monitor, analyze, and enqueue follow-ups
```

### Batch Processing

```bash
# Run a set of experiments and analyze together
auto-review-loop start --mode batch
auto-review-loop enqueue --spec experiment_001.yaml
auto-review-loop enqueue --spec experiment_002.yaml
auto-review-loop enqueue --spec experiment_003.yaml
# Loop completes when all experiments finish and analysis is done
```