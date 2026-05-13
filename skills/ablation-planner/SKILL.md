---
name: ablation-planner
description: Plan and configure ablation studies for ARIS experiments. Defines parameter spaces, selects ablation dimensions, generates experiment configurations, and coordinates with experiment-bridge for execution. Supports grid, random, and intelligent sampling strategies.
allowed_tools: Bash, Read, Write, Grep, Glob, Agent, Skill
version: 1.0.0
tags: [aris, experiment, ablation, planning, hyperparameter]
context:
  - Takes high-level ablation objectives
  - Defines parameter space to explore
  - Selects sampling strategy (grid, random, bayesian)
  - Generates experiment configs for experiment-bridge
  - Tracks ablation progress across multiple runs
  - Interfaces with analyze-results for insight extraction
---

# Ablation Planner

The ablation-planner skill helps design and execute ablation studies for ARIS experiments. It translates research objectives into concrete experiment configurations, manages the parameter space, and coordinates execution across multiple experiment runs.

## Usage

Load this skill when you need to:
- Design an ablation study with specific objectives
- Define and validate the parameter space
- Generate experiment configurations from a template
- Track progress across multiple ablation runs
- Optimize the ablation strategy based on intermediate results

## Ablation Strategies

### Grid Search

Systematically explore all combinations of parameters.

```yaml
strategy: grid
parameters:
  num_layers: [2, 4, 6, 8]
  hidden_size: [256, 512, 1024]
  dropout: [0.0, 0.2, 0.5]
# Generates 3 * 3 * 3 = 27 configurations
```

### Random Sampling

Randomly sample from the parameter space (useful for large spaces).

```yaml
strategy: random
parameters:
  learning_rate: {"range": [0.0001, 0.1], "distribution": log_uniform}
  weight_decay: {"range": [0.0, 0.01], "distribution": uniform}
num_samples: 50
```

### Bayesian Optimization

Intelligently select next configurations based on previous results.

```yaml
strategy: bayesian
parameters:
  num_layers: {"range": [2, 16], "type": integer}
  learning_rate: {"range": [0.0001, 0.1], "type": float}
objective: maximize_accuracy
surrogate_model: gaussian_process
```

## Commands

### define

Define a new ablation study.

```bash
ablation-planner define --name "layer-ablation-study" --objective "Measure impact of transformer layers" --strategy grid
```

### add_dimension

Add an ablation dimension (parameter to vary).

```bash
ablation-planner add_dimension --study_id study_001 --param_name num_layers --values 2,4,6,8,12
ablation-planner add_dimension --study_id study_001 --param_name attention_heads --values 4,8,16
```

### generate

Generate experiment configurations for the ablation study.

```bash
ablation-planner generate --study_id study_001 --base_config /path/to/base.yaml --output /tmp/experiments/
```

### status

Check progress of an ablation study.

```bash
ablation-planner status --study_id study_001
```

### suggest

Suggest next configuration to run based on completed results.

```bash
ablation-planner suggest --study_id study_001 --based_on completed
```

### report

Generate an ablation study report.

```bash
ablation-planner report --study_id study_001 --output /tmp/ablation_report.md
```

## Ablation Study Schema

```yaml
study_id: "study_001"
name: "transformer-layer-ablation"
objective: "Determine optimal number of transformer layers for NMT task"
created_at: "2025-05-13T10:00:00Z"
creator: "ablation-planner"
strategy: grid
dimensions:
  - name: num_layers
    type: integer
    values: [2, 4, 6, 8, 12]
  - name: hidden_size
    type: integer
    values: [256, 512, 1024]
  - name: dropout
    type: float
    values: [0.0, 0.2, 0.5]
total_configurations: 45
completed_configurations: 12
pending_configurations: 33
base_config: "/path/to/base_train.yaml"
```

## Integration with experiment-bridge

The ablation-planner creates experiment configurations and passes them to experiment-bridge:

```bash
# Generate and immediately dispatch
ablation-planner generate --study_id study_001 | experiment-bridge create_experiment --stdin
```

## Progress Tracking

Progress is tracked in `~/.cache/aris/ablation/{study_id}/`:

- `study.yaml` - Study definition
- `configurations/` - Generated experiment configs
- `results/` - Synthesized results from analyze-results
- `progress.json` - Completion status

## Graceful Degradation

If experiment-bridge is unavailable:
- Save generated configurations to `~/.cache/aris/ablation/{study_id}/pending/`
- Queue for dispatch when bridge becomes available
- Never lose configurations - they represent significant planning effort