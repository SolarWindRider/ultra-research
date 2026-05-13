---
name: analyze-results
description: Analyze and synthesize results from ARIS experiments. Computes aggregate statistics, generates visualizations, identifies significant patterns, and produces interpretable reports. Works with experiment-audit for traceable conclusions.
allowed_tools: Bash, Read, Write, Grep, Glob, Agent, Skill
version: 1.0.0
tags: [aris, experiment, analysis, statistics, visualization]
context:
  - Receives completed experiment results from run-experiment
  - Computes descriptive statistics and significance tests
  - Generates comparison tables and visualizations
  - Identifies optimal configurations and key findings
  - Produces structured reports for human review
  - Integrates with experiment-audit for traceable conclusions
---

# Analyze Results

The analyze-results skill transforms raw experiment output into interpretable insights. It performs statistical analysis, generates visualizations, identifies significant patterns, and produces structured reports for decision-making.

## Usage

Load this skill when you need to:
- Analyze completed experiment results
- Compare performance across configurations
- Identify significant factors and optimal settings
- Generate interpretable reports and visualizations
- Summarize findings for presentation or publication

## Analysis Types

### Descriptive Statistics

Compute mean, median, std, min, max for all metrics.

```bash
analyze-results descriptive --experiment_ids exp_001,exp_002,exp_003 --metrics accuracy,latency
```

### Comparative Analysis

Compare performance across different configurations.

```bash
analyze-results compare --group_by num_layers --metrics accuracy,f1_score
```

### Correlation Analysis

Find relationships between parameters and outcomes.

```bash
analyze-results correlate --params num_layers,hidden_size,dropout --metrics accuracy
```

### Trend Analysis

Analyze how metrics evolve over training epochs.

```bash
analyze-results trend --experiment_id exp_001 --metrics accuracy,loss --granularity epoch
```

## Commands

### analyze

Perform comprehensive analysis of experiment results.

```bash
analyze-results analyze --experiment_id exp_20250513_001 --output /tmp/analysis/
```

### compare

Compare multiple experiments side-by-side.

```bash
analyze-results compare --experiment_ids exp_001,exp_002,exp_003,exp_004 --group_by learning_rate --metrics accuracy,latency
```

### synthesize

Synthesize results across an ablation study.

```bash
analyze-results synthesize --study_id study_001 --output /tmp/synthesis.md
```

### visualize

Generate visualizations.

```bash
analyze-results visualize --experiment_id exp_001 --type convergence_curve --output /tmp/fig.png
analyze-results visualize --study_id study_001 --type parameter_heatmap --metric accuracy --output /tmp/heatmap.png
```

### report

Generate a formatted report.

```bash
analyze-results report --experiment_ids exp_001,exp_002,exp_003 --format markdown --output /tmp/report.md
analyze-results report --study_id study_001 --format json --output /tmp/report.json
```

## Output Format

### Analysis Results JSON

```json
{
  "experiment_id": "exp_20250513_001",
  "analysis_timestamp": "2025-05-13T12:00:00Z",
  "metrics": {
    "accuracy": {
      "mean": 0.873,
      "std": 0.024,
      "min": 0.821,
      "max": 0.912,
      "final": 0.898
    },
    "latency_ms": {
      "mean": 87.3,
      "std": 12.1,
      "min": 62.5,
      "max": 142.0,
      "final": 78.2
    }
  },
  "significant_factors": [
    {"factor": "num_layers", "impact": 0.42, "direction": "positive"},
    {"factor": "dropout", "impact": -0.18, "direction": "negative"}
  ],
  "optimal_config": {
    "num_layers": 8,
    "hidden_size": 512,
    "dropout": 0.2,
    "expected_accuracy": 0.901
  }
}
```

### Synthesis Report

Generates markdown report with:
- Executive summary
- Key findings
- Statistical evidence
- Configuration rankings
- Recommendations
- Appendix with raw data

## Visualization Types

| Type | Description | Use Case |
|------|-------------|----------|
| `convergence_curve` | Metric vs epoch | Training progress |
| `parameter_heatmap` | Metric by params | Ablation overview |
| `box_plot` | Distribution comparison | Config comparison |
| `scatter` | Param vs metric | Correlation check |
| `pareto_front` | Trade-off visualization | Multi-objective |

## Integration with experiment-audit

All analysis conclusions are logged to experiment-audit for traceability:

```bash
# Log analysis completion
experiment-audit log_event --event_type analysis_completed \
  --experiment_id exp_001 \
  --actor analyze-results \
  --details '{"key_finding": "num_layers=8 optimal", "confidence": 0.95}'
```

## Graceful Degradation

If some experiments are missing results:
- Analyze available data, flag incomplete experiments
- Report partial findings with appropriate caveats
- Never fail entirely - provide what insights are possible

If visualization generation fails:
- Fall back to text-based tables
- Log error but continue analysis
- Provide raw data for manual visualization if needed