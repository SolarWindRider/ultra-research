# HuggingFace Dataset Download Skill

## Core Method

Use `datasets` library's `load_dataset` with `cache_dir` parameter to download and cache datasets locally.

```python
from datasets import load_dataset

# Download dataset to specified cache directory
load_dataset('org/repo-name', split='test', cache_dir='/path/to/local/dataset')
```

## Key Parameters

| Parameter | Purpose |
|-----------|---------|
| `cache_dir` | Local directory to cache downloaded dataset (required for custom location) |
| `split` | Which split to download: `'train'`, `'test'`, `'validation'`, etc. |
| `download_mode` | Set to `'force_redownload'` to bypass cache and re-download |
| `local_files_only` | Set to `False` to force remote download |

## Common Mistakes to Avoid

### ❌ Wrong: Using snapshot_download from huggingface_hub
```python
# This is for downloading raw files, not for datasets
from huggingface_hub import snapshot_download
snapshot_download(repo_id='org/repo', local_dir='/path')  # WRONG approach
```

### ✅ Correct: Using load_dataset from datasets
```python
# This properly downloads and indexes the dataset
from datasets import load_dataset
load_dataset('org/repo', split='test', cache_dir='/path/to/data')
```

### ❌ Wrong: Using save_to_disk unnecessarily
```python
# save_to_disk is for already-loaded datasets, not needed for download
ds = load_dataset('org/repo', cache_dir='/path')
ds.save_to_disk('/path')  # UNNECESSARY - cache_dir already saves locally
```

### ✅ Correct: Just use cache_dir
```python
# cache_dir saves directly to the specified path
load_dataset('org/repo', split='test', cache_dir='/path/to/data')
```

## For Multi-Config Datasets

Some datasets (like MMMU) have multiple configurations. Use `get_dataset_config_names` first:

```python
from datasets import load_dataset, get_dataset_config_names

# Get all available configs
configs = get_dataset_config_names('MMMU/MMMU')
print('Available configs:', configs)

# Download each config separately
for config in configs:
    load_dataset('MMMU/MMMU', config, split='test', cache_dir=f'/path/MMMU/{config}')
```

## Environment Setup

### China Environment (No HF_ENDPOINT needed)
```bash
# DON'T set HF_ENDPOINT - use official HuggingFace directly
# Mirrors may be out of sync

# Just activate your conda environment
conda activate your_env
```

### Proxy (if needed)
```bash
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890
```

## Verified Dataset Repo IDs (for example)

| Dataset | Repo ID | Split |
|---------|---------|-------|
| AI2D | `lmms-lab/ai2d` | `test` |
| RealWorldQA | `xai-org/RealworldQA` | `test` |
| GQA | `lmms-lab/GQA` | `test_balanced` |
| VQAv2 | `TIGER-Lab/VQAv2` | (full dataset) |
| MMMU | `MMMU/MMMU` | `test` (per config) |

## Loading Downloaded Data

After downloading with `cache_dir`, load the data directly from local path:

```python
from datasets import load_from_disk

# Load from local cache
dataset = load_from_disk('/path/to/cached/dataset')

# Or specify cache_dir when loading
dataset = load_dataset('/path/to/cached/dataset', split='test')
```

## Troubleshooting

### "LocalEntryNotFoundError"
- Clear the local cache: `rm -rf ~/.cache/huggingface/`
- Or use `download_mode='force_redownload'`

### "401 Unauthorized" or "Repository Not Found"
- Check if repo ID is correct (see table above)
- Repo ID may have changed - verify on huggingface.co/datasets

### Network Issues
- Don't use `HF_ENDPOINT` mirror if it may be out of sync
- Use official HuggingFace Hub directly when possible
- Set proxy if behind firewall
