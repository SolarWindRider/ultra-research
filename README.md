# Ultra Research

Research skill suite for OpenCode — idea discovery, literature survey, experiment management, and paper writing.

## Quick Start

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/ultra-research/main/install.sh | bash

git clone https://github.com/YOUR_USERNAME/ultra-research ~/.config/ultra-research
cd ~/.config/ultra-research && ./install.sh --full
```

Restart OpenCode after installation.

## Skills

### Orchestrators

| Skill | Description |
|-------|-------------|
| `/idea-discovery` | Full pipeline: research-lit → idea-creator → novelty-check → research-review → research-refine |
| `/paper-writing` | Full pipeline: paper-plan → paper-figure → paper-write → paper-compile → auto-improve |
| `/auto-review-loop` | Iterative improvement until submission-ready |

### Core Research

| Skill | Description |
|-------|-------------|
| `/research-lit` | Literature survey with arXiv, Google Scholar, Semantic Scholar |
| `/idea-creator` | Generate and rank research ideas |
| `/novelty-check` | Verify idea novelty against recent literature |
| `/research-review` | Critical review from senior researcher perspective |
| `/research-refine` | Refine vague idea into concrete method proposal |

### Experiment

| Skill | Description |
|-------|-------------|
| `/experiment-plan` | Detailed claim-driven experiment roadmap |
| `/experiment-bridge` | Implement experiments from plan |
| `/run-experiment` | Deploy experiments to GPU |
| `/monitor-experiment` | Check progress and collect results |
| `/experiment-audit` | Audit trail and compliance tracking |
| `/ablation-planner` | Plan ablation studies |
| `/analyze-results` | Analyze and synthesize experiment results |

### Paper Writing

| Skill | Description |
|-------|-------------|
| `/paper-plan` | Generate structured paper outline |
| `/paper-figure` | Generate publication-quality figures |
| `/paper-write` | Draft LaTeX sections |
| `/paper-compile` | Compile LaTeX to PDF |
| `/auto-paper-improvement-loop` | Iterative paper polishing |

## Installation

```bash
./install.sh --full       # Full install
./install.sh --update     # Pull latest + reinstall
./install.sh --skills     # Skills only
./install.sh --templates  # Templates only
./install.sh --dry-run    # Preview
```

## Directory Structure

```
ultra-research/
├── install.sh
├── skills/
├── templates/
└── shared-references/
```

## Requirements

- bash 4.0+, rsync, git
- OpenCode with skill support