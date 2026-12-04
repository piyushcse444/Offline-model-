# Hugging Face — Commands Cheat Sheet

## 1. Windows CMD — setup and diagnostics

```bat
cd /d D:\piyush\model_learning
python --version
python -m venv .venv
.venv\Scripts\activate.bat
python -m pip install -U pip huggingface_hub
python -m pip install transformers torch accelerate safetensors
python -m pip show huggingface_hub transformers torch
python -m pip list
python -m pip check
where hf
hf version
hf --help
hf env
hf download --help
hf models --help
hf cache --help
```

## 2. Authentication

```bat
hf auth login
hf auth whoami
hf auth list
hf auth switch
hf auth logout
```

## 3. Search / inspect repositories (current hf CLI)

```bat
hf models list --search "gpt2" --limit 10
hf models list --pipeline-tag text-generation --no-gated --limit 10
hf models list --author openai-community --limit 10
hf models info openai-community/gpt2
hf models card openai-community/gpt2
hf models list openai-community/gpt2 --tree --human-readable
hf models list openai-community/gpt2 --recursive
```

## 4. Download — model, files and revisions

```bat
hf download OWNER/GGUF_REPO EXACT_FILENAME.gguf --local-dir "D:\models\gguf"
hf download openai-community/gpt2 --dry-run
hf download openai-community/gpt2 config.json
hf download openai-community/gpt2 config.json tokenizer.json --local-dir ".\models\gpt2"
hf download openai-community/gpt2
hf download openai-community/gpt2 --include "*.json" --include "*.txt" --include "*.safetensors" --local-dir "D:\piyush\model_learning\models\gpt2"
hf download openai-community/gpt2 --revision main config.json
hf download openai-community/gpt2 config.json --revision COMMIT_HASH
hf download openai-community/gpt2 config.json --cache-dir "D:\hf_cache\hub"
hf download openai-community/gpt2 config.json --force-download
hf download openai-community/gpt2 --max-workers 2 --dry-run
```

## 5. Dataset / Space downloads

```bat
hf download OWNER/DATASET --repo-type dataset --dry-run
hf download OWNER/DATASET EXACT_FILE --repo-type dataset --local-dir ".\data"
hf download OWNER/SPACE --repo-type space --dry-run
hf datasets list --help
hf spaces list --help
```

## 6. Cache — inspect, verify, preview deletion

```bat
hf cache ls
hf cache ls --revisions
hf cache ls --sort size:desc
hf cache ls --cache-dir "D:\hf_cache\hub"
hf cache verify openai-community/gpt2
hf cache verify openai-community/gpt2 --local-dir ".\models\gpt2"
hf cache rm model/openai-community/gpt2 --dry-run
hf cache prune --dry-run
```

### Cache deletion (requires confirmation)

```bat
hf cache rm model/openai-community/gpt2
hf cache prune
```

## 7. Environment settings — Windows CMD (current shell only)

```bat
set "HF_HOME=D:\hf_cache"
set "HF_HUB_CACHE=D:\hf_cache\hub"
set "HF_XET_CACHE=D:\hf_cache\xet"
set "HF_HUB_DOWNLOAD_TIMEOUT=60"
set "HF_HUB_ETAG_TIMEOUT=15"
set "HF_HUB_VERBOSITY=info"
set "HF_HUB_OFFLINE=1"
set "HF_HUB_OFFLINE="
set "HF_TOKEN="
hf env
```

## 8. Environment settings — Windows PowerShell (current shell only)

```powershell
$env:HF_HOME = "D:\hf_cache"
$env:HF_HUB_CACHE = "D:\hf_cache\hub"
$env:HF_HUB_DOWNLOAD_TIMEOUT = "60"
$env:HF_HUB_OFFLINE = "1"
Remove-Item Env:HF_HUB_OFFLINE -ErrorAction SilentlyContinue
Remove-Item Env:HF_TOKEN -ErrorAction SilentlyContinue
hf env
```

## 9. Environment settings — Linux shell

```bash
export HF_HOME="$HOME/hf_cache"
export HF_HUB_CACHE="$HF_HOME/hub"
export HF_HUB_DOWNLOAD_TIMEOUT=60
export HF_HUB_OFFLINE=1
unset HF_HUB_OFFLINE
unset HF_TOKEN
hf env
```

## 10. Python Hub API — inspection and downloads

```python
from huggingface_hub import HfApi, hf_hub_download, snapshot_download

repo = "openai-community/gpt2"
api = HfApi()

print(api.model_info(repo))
print(api.model_info(repo).sha)
print(api.list_repo_files(repo))
for model in api.list_models(search="gpt2", limit=10):
    print(model.id)

path = hf_hub_download(repo_id=repo, filename="config.json")
print(path)

snapshot = snapshot_download(
    repo_id=repo,
    local_dir=r"D:\piyush\model_learning\models\gpt2",
    allow_patterns=["*.json", "*.txt", "*.safetensors"],
)
print(snapshot)
```

## 11. Python — inspect configuration and tokenizer

```python
from transformers import AutoConfig, AutoTokenizer

repo = "openai-community/gpt2"
config = AutoConfig.from_pretrained(repo, trust_remote_code=False)
tokenizer = AutoTokenizer.from_pretrained(repo, trust_remote_code=False)

print(config.to_dict())
print(tokenizer.vocab_size)
print(tokenizer.special_tokens_map)
print(tokenizer.model_max_length)
ids = tokenizer.encode("Hello world!")
print(ids)
print(tokenizer.convert_ids_to_tokens(ids))
print(tokenizer.decode(ids))
```

## 12. Python — CPU or CUDA inference (standard Transformers model)

```python
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM

repo = "openai-community/gpt2"
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
tokenizer = AutoTokenizer.from_pretrained(repo, trust_remote_code=False)
model = AutoModelForCausalLM.from_pretrained(
    repo, use_safetensors=True, trust_remote_code=False
).to(device).eval()

print("Device:", device)
print("Parameters:", sum(p.numel() for p in model.parameters()))
print("Dtype:", next(model.parameters()).dtype)

inputs = tokenizer("The purpose of machine learning is", return_tensors="pt").to(device)
with torch.inference_mode():
    output = model.generate(
        **inputs,
        max_new_tokens=40,
        do_sample=False,
        pad_token_id=tokenizer.eos_token_id,
    )
print(tokenizer.decode(output[0, inputs.input_ids.shape[1]:], skip_special_tokens=True))
```

## 13. Python — offline local folder

```python
import os
os.environ["HF_HUB_OFFLINE"] = "1"

from transformers import AutoTokenizer, AutoModelForCausalLM

path = r"D:\piyush\model_learning\models\gpt2"
tokenizer = AutoTokenizer.from_pretrained(path, local_files_only=True, trust_remote_code=False)
model = AutoModelForCausalLM.from_pretrained(
    path, local_files_only=True, use_safetensors=True, trust_remote_code=False
).eval()
```

## 14. Python — GPU diagnostic / package versions

```bat
python -c "import torch; print(torch.__version__); print(torch.version.cuda); print(torch.cuda.is_available()); print(torch.cuda.device_count())"
python -c "import torch; print(torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'No CUDA device')"
python -c "import huggingface_hub, transformers; print(huggingface_hub.__version__); print(transformers.__version__)"
nvidia-smi
python -m pip freeze > requirements.txt
```

## 15. Own private repository — create / upload (replace YOUR_USERNAME)

```bat
hf repos create YOUR_USERNAME/learning-demo --private
hf repos settings YOUR_USERNAME/learning-demo --private
hf upload YOUR_USERNAME/learning-demo ".\README.md" README.md
```

## 16. Python API equivalent — own private repository

```python
from huggingface_hub import HfApi

api = HfApi()
api.create_repo("YOUR_USERNAME/learning-demo", private=True, exist_ok=True)
api.upload_file(
    path_or_fileobj="README.md",
    path_in_repo="README.md",
    repo_id="YOUR_USERNAME/learning-demo",
)
```
