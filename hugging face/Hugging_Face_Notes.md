# Hugging Face — Revision Notes

**Lesson 1 | 4 December 2026**  
**Status:** Introduced, understanding check and practical experiments pending.  
**Companion:** [Hugging_Face_Commands.md](Hugging_Face_Commands.md) — syntax-only reference.

## 1. Mental model

Hugging Face is a platform for finding, hosting, versioning and sharing AI artifacts, and an ecosystem of tools for using them. It is not itself a single AI model.

| Component | Meaning |
|---|---|
| Hub | Online service containing repositories of models, datasets and applications. |
| Model repository | A versioned directory of model-related files. |
| Model card | Human-readable description of the model, its usage, limitations, training and licensing information if supplied. |
| Datasets | Hosted collections of data; also a Python library named `datasets`. |
| Spaces | Hosted interactive applications, often built with Gradio or other frameworks. |
| Inference Providers / Endpoints | Remote model execution services; requests may be sent off-device and charges may apply. |
| huggingface_hub | Python client for repository operations, downloads, metadata, authentication and uploads. |
| hf | Hub CLI provided by the huggingface_hub package. |
| transformers | Model architecture implementations, tokenizer abstractions and inference/training interfaces. |
| PyTorch (torch) | Tensor computation and neural-network execution backend. |
| Accelerate | Device placement and distributed execution helpers. |
| safetensors | Weight serialization format designed to store tensors without arbitrary Python object loading. |

Analogy for a Java developer:
- Hugging Face repository ≈ versioned dependency/project repository.
- huggingface_hub ≈ client that retrieves and manages artifacts.
- Transformers ≈ framework that understands supported model architectures.
- PyTorch ≈ engine that performs numerical calculations.

Do not confuse retrieval with execution. Downloading a model does not start it; running a model requires a compatible runtime and sufficient system resources.

## 2. Navigating a model page

Open the model page and examine:

1. **Repository ID:** typically `owner/model-name`, e.g. `openai-community/gpt2`. It is an identifier, not the direct path to a particular file.
2. **Model card:** purpose, usage, architecture, intended inputs/outputs, quality and known limitations.
3. **Files and versions:** exact filenames, file sizes, commit history, branch/tag and revision identifiers.
4. **Task / pipeline tag:** text-generation, text-classification, feature-extraction, image-text-to-text, text-to-image, etc. Pick a task appropriate to your problem.
5. **Library / format:** Transformers, Diffusers, GGUF or another compatible runtime/format.
6. **Model size:** number of parameters or storage size. Those are different quantities. A 7B model has roughly 7 billion parameters; storage depends on representation and packaging.
7. **Licensing and access:** open, private or gated. Public access does not by itself mean unrestricted use, redistribution or commercial rights.
8. **Downloads, likes and trending:** discovery signals, not reliable indicators of correctness or safety.
9. **Model tree:** relationships to base models, fine-tunes, adapters, quantizations and merges when declared by the uploader. Counts can refer to related repositories, not parameters.
10. **Inference availability:** tells you whether a provider supports remote execution. It is not a requirement for local use.

Common model-name conventions:
- Base: generally pretrained model before instruction/chat adaptation; it often continues text rather than following instructions.
- Instruct / Chat: adapted to instructions or conversational inputs.
- B: billion parameters (verify exact size in model card/config; MoE can have separate total and active parameters).
- FP16/BF16, INT8, Q4 and similar: storage/computation precision or quantization naming conventions, not model architectures.
- GGUF: file container format used by compatible runtimes. A GGUF repository can contain multiple quantization alternatives; choose the needed file, not every alternative.
- Adapter/LoRA: may only contain learned updates that need a compatible base model.

## 3. CLI: how commands are organised

Install the Hub package in the Python environment where you will use it. On Windows use a virtual environment and `python -m pip` so pip matches the interpreter.

The modern CLI is `hf`. Older tutorials use `huggingface-cli`, and commands have evolved across releases. Use `hf --help`, `hf version`, and the specific subcommand's help instead of assuming old and new syntax are identical. For example, current documentation uses `hf repos` for repository operations; older versions may use `hf repo`. The cheat sheet targets the current documented commands and may need adjustments for your installed version.

- `hf auth`: authentication and stored credentials.
- `hf models`: search models, list repo files, inspect metadata and cards (availability is version-dependent).
- `hf download`: copy model/dataset/Space files to your machine.
- `hf cache`: inspect, verify and selectively remove local cached data.
- `hf repos`: create or manage repositories that you own or may administer.
- `hf upload`: transfer your authorised files to the Hub.
- `hf env`: inspect the client environment; redact sensitive data before sharing diagnostics.
- `hf datasets` / `hf spaces`: inspect or operate on those repository types.
- `hf endpoints` and `hf jobs`: cloud deployment or compute work; check billing and permissions before using.

Do not run every command in the cheat sheet as one script. Commands show independent alternatives and some operations (uploads, cache deletion) deliberately modify state.

## 4. Authentication and account settings

An account is generally unnecessary for public downloads. A private or gated model requires authorised access. Gated models frequently require accepting terms or obtaining approval on the model page, then authenticating with the same account.

Token settings: https://huggingface.co/settings/tokens

| Concept | Meaning |
|---|---|
| Access token | Secret credential that identifies/authenticates your requests. |
| Read permission | Retrieve content that the account is entitled to read. |
| Write permission | Modify repositories within permitted scope. |
| Fine-grained token | Narrow a token to permitted resources/actions; preferred when practical. |
| `hf auth login` | Save credentials via the supported interactive login flow. |
| `hf auth whoami` | Verify the account being used. |
| `hf auth list` / switch | Inspect stored token names and select the active credential. |
| Logout | Removes local stored credential(s) as selected; it does not necessarily revoke server-side token access or remove an environment variable. |
| Revoke | Invalidate a compromised token in account settings. |

Use the least privilege required. Do not place a token in source code, README, screenshots, command history or logs. `HF_TOKEN` overrides the locally stored token when set. If copied to an offline PC, transfer model data only; do not share credential/cache-home files containing tokens.

## 5. Downloading: cache vs local folder

Typical flow:
1. Read model card and licence.
2. Inspect filenames, tree, format, revision and estimated download size.
3. Dry-run the download if supported.
4. Download exactly the files needed by the selected runtime.
5. Verify required files and load using a compatible library.

| Option | Use |
|---|---|
| `REPO_ID` | Repository identifier. Without filenames the command targets the repository snapshot (subject to filters). |
| Positional filename(s) | Select exact files; remote subdirectory paths use forward slashes. |
| `--local-dir` | Materialize files in an ordinary chosen folder, suitable for copying to an offline PC. |
| `--cache-dir` | Change the Hub cache location for that call. Not interchangeable with local-dir. |
| `--revision` | Branch, tag or commit identifying model version. A commit hash pins the exact revision. |
| `--include` | Include files whose paths match the glob pattern(s). |
| `--exclude` | Exclude files whose paths match the glob pattern(s). Quote patterns in the shell. |
| `--repo-type` | Model (default), dataset or Space, as applicable. |
| `--dry-run` | Inspect what would be downloaded without fetching file contents, on supported versions. |
| `--force-download` | Re-fetch already cached files; use when needed, not as a default. |
| `--max-workers` | Control parallel file-download workers. Does not increase GPU model inference speed. |

A complete repo sometimes contains the same weights in several formats (or multiple quantizations), so downloading the whole repo can waste disk space. For a standard Transformers checkpoint, ensure all required configuration, tokenizer, weight shards and shard index files are present. Do not use a generic include pattern blindly for every architecture.

Downloading a GGUF file does not make it a standard Safetensors checkpoint. Check the specific runtime's compatibility and any accompanying required metadata or split files.

## 6. Typical repository files

| File | Meaning |
|---|---|
| README.md | Model card, including metadata when provided. |
| LICENSE | License terms if distributed in a separate file. |
| config.json | Architecture and model configuration; describes the network's structure, not its learned weights. |
| model.safetensors | Serialized trained weight tensors. |
| model-00001-of-00004.safetensors | One of four pieces of a sharded checkpoint; all required parts are needed. |
| model.safetensors.index.json | Tensor-name-to-shard mapping. |
| pytorch_model.bin | Another weight serialization format; prefer Safetensors for untrusted sources and never execute untrusted pickle code. |
| tokenizer.json | Serialized tokenizer pipeline, when present. |
| tokenizer_config.json | Tokenizer settings; may identify special tokens, max length and chat template. |
| special_tokens_map.json | Special-token mapping, where supplied. |
| vocab.json / merges.txt / tokenizer.model | Tokenizer-dependent vocabulary and segmentation data. |
| chat_template.jinja | May contain structured conversation formatting. |
| generation_config.json | Default runtime generation parameters, not trained weights. |
| *.gguf | Compatible-runtime model container that may contain quantized weights and tokenizer metadata. |
| adapter_config.json / adapter_model.safetensors | Adapter settings and learned adapter values, often requiring a base checkpoint. |
| preprocessor_config.json / processor_config.json | Input preprocessing for compatible image/audio/multimodal architectures. |
| model_index.json | Often the component/pipeline description for Diffusers repositories. |
| *.py | Optional model-specific implementation files; inspect before running. |

Not every repository contains all these filenames. A model may use different files, multiple components or custom code.

## 7. Configuration settings that matter

### A. Architecture settings (usually config.json)

| Field | Meaning |
|---|---|
| model_type | Model family recognized by the library. |
| architectures | Architecture class name(s), useful for choosing the appropriate model API. |
| vocab_size | Number of model vocabulary entries; not the number of words the model understands. |
| hidden_size | Width of internal vector representations. |
| num_hidden_layers | Count of layer blocks. |
| num_attention_heads | Number of query-attention heads. |
| num_key_value_heads | Key/value heads, if defined; may be fewer than query heads in grouped-query attention. |
| intermediate_size | Feed-forward hidden width (architecture-dependent meaning). |
| max_position_embeddings | Model-declared positional limit; effective context may depend on architecture/runtime/scaling. |
| rope_theta / rope_scaling | Position-encoding settings for architectures that use rotary embeddings. |
| dtype / torch_dtype | Declared/recorded numerical type; may not reflect actual runtime dtype or quantization. |
| bos_token_id / eos_token_id / pad_token_id | Special token IDs for start/end/padding, if defined. |
| tie_word_embeddings | Whether input and output embeddings share weights, if the architecture supports it. |
| quantization_config | Metadata/configuration for a supported quantized checkpoint. |
| auto_map | May point Auto classes at custom implementations; review before trusting. |

Some architectures use alternative names (GPT-2, for example, has n_embd, n_layer, n_head and n_positions). These values describe the pretrained architecture. Changing arbitrary dimensions does not magically upgrade a model and will usually conflict with its saved weight shapes.

### B. Model loading arguments (Transformers)

| Argument | Meaning |
|---|---|
| pretrained_model_name_or_path | Model ID on the Hub or local directory. |
| revision | Choose a known checkpoint version. |
| cache_dir | Cache override for retrieval. |
| local_files_only=True | Avoid downloading missing files during this load. |
| trust_remote_code=False | Do not enable arbitrary custom repository code by default. Use trusted built-in architecture implementations when possible. |
| use_safetensors=True | Require compatible Safetensors weights rather than falling back to another format. |
| dtype | Loading/computation tensor dtype request, e.g. float32, float16, bfloat16 or auto. Older Transformers releases often use torch_dtype. |
| device_map | Placement strategy or explicit device mapping; auto may use multiple GPUs and/or CPU/disk. Requires compatible dependencies/runtime. |
| max_memory | Placement budgets by device for supported automatic mapping; not a guarantee that all later execution fits. |
| quantization_config | Runtime-specific settings for supported quantized loading methods. |

For a small model it is easier to start on CPU or one supported GPU. Do not assume shared graphics memory is CUDA VRAM. CUDA needs a compatible NVIDIA GPU, driver and PyTorch build. If a runtime dispatches model layers automatically, do not call .to(device) on the entire dispatched model blindly.

### C. Tokenizer settings

- `return_tensors="pt"`: produce PyTorch tensors.
- `padding`: pad sequences for batching as needed; requires an appropriate padding token.
- `truncation`: deliberately limit input size; pay attention to which input is removed.
- `max_length`: explicit length limit when used with tokenization options such as truncation.
- `add_special_tokens`: controls adding tokenizer-defined special tokens.
- `skip_special_tokens=True`: omits special tokens when decoding.
- Chat template: formats structured chat roles into the input representation expected by an instruct/chat model. Use its documented template rather than guessing or applying it to a base model indiscriminately.

### D. Generation settings

| Setting | Meaning |
|---|---|
| max_new_tokens | Maximum number of newly generated tokens; not a word count. |
| max_length | Usually total sequence length for decoder-only generation; prefer max_new_tokens to communicate an output budget. |
| do_sample | Enables probabilistic token sampling; False with num_beams=1 uses greedy next-token selection. |
| temperature | With sampling, changes the sharpness of candidate probabilities; lower tends to be more focused, higher more varied. |
| top_k | With sampling, limits candidates to the specified highest-scoring tokens. |
| top_p | With sampling, limits to a set of high-probability tokens with enough cumulative probability. |
| repetition_penalty | 1.0 is neutral; values above 1.0 penalize repeated tokens in this implementation. |
| num_beams | Number of beams when using beam search; can increase memory/computation. |
| eos_token_id | Token ID(s) that end generation. |
| pad_token_id | Padding ID, important for padded batches. |
| use_cache | KV caching when supported; generally speeds autoregressive decoding at the cost of memory. |

Greedy and sampled generation are different modes; do not tune temperature/top_p as if they change a greedy result. Changes to sampling cannot guarantee factuality, competence or safe behaviour. Model-specific defaults may differ.

## 8. Cache and environment configuration

Default Hugging Face Hub directory on Windows is typically `C:\Users\<name>\.cache\huggingface\hub` (unless configured otherwise).

Conceptually the cache stores:
- blobs: actual cached content
- snapshots: version-associated file views
- refs: branch/tag to revision mappings where retained
- incomplete downloads: partial transfer state

This may use filesystem links; copying a partial cache structure to another PC can break references. A deliberate local-dir snapshot is often simpler to transfer.

| Environment variable | Purpose |
|---|---|
| HF_HOME | Root directory for Hub-related data, including credentials and cache. |
| HF_HUB_CACHE | Hub repository cache root; explicitly overrides its default under HF_HOME. |
| HF_XET_CACHE | Xet client cache/staging location. |
| HF_ASSETS_CACHE | Assets cache used by downstream Hub-integrated libraries. |
| HF_TOKEN_PATH | Location of saved token. |
| HF_TOKEN | Environment credential; overrides saved token. Treat as secret. |
| HF_HUB_OFFLINE | Set 1 to suppress Hub HTTP access; cached files must already exist. |
| HF_HUB_DOWNLOAD_TIMEOUT | Seconds allowed for the download response/read timeout; adjust for slow connections. |
| HF_HUB_ETAG_TIMEOUT | Timeout on remote file metadata checks. |
| HF_HUB_VERBOSITY | Logging level, e.g. info or debug for diagnosis. |
| HF_HUB_DISABLE_PROGRESS_BARS | Disable Hub progress bars when set to 1. |

Current Hub libraries read environment settings at import time: set them in the terminal before starting Python, or at the start of a script before importing the relevant libraries. Windows CMD `set` lasts in the shell/session; PowerShell uses `$env:NAME`; Linux uses `export`. A persistent OS setting affects future processes, not necessarily an existing one.

Cache verification checks available files against remote metadata/checksums. It does not prove a model is accurate or safe. Cache deletion can remove a model needed offline; preview with dry-run and verify the selected target before confirming.

## 9. Python: download is not load is not inference

```text
Hugging Face repo -> metadata / downloads (huggingface_hub)
                 -> local files / cache
                 -> tokenizer + model loader (Transformers)
                 -> tensor operations (PyTorch)
                 -> text output
```

API roles:
- `HfApi().model_info(repo_id)`: inspect metadata.
- `HfApi().list_repo_files(repo_id)`: get paths within a repo.
- `hf_hub_download`: download one requested file.
- `snapshot_download`: fetch a chosen revision/snapshot; may filter files.
- `AutoConfig.from_pretrained`: read supported configuration without loading all large weight tensors.
- `AutoTokenizer.from_pretrained`: reconstruct text encoder/decoder.
- `AutoModelForCausalLM.from_pretrained`: load a supported causal text-generation model and its weights.
- `model.eval()`: select evaluation behaviour for modules such as dropout.
- `torch.inference_mode()`: disable autograd tracking in inference block.
- `model.generate()`: autoregressively produce tokens under generation settings.
- `tokenizer.decode()`: convert token IDs to text.

Tiny experiment with GPT-2 (a base completion model, not a chat/instruction assistant):
1. Download config only and inspect its JSON.
2. Use the tokenizer to turn a sample sentence into IDs, tokens and back into text.
3. Load the compatible Safetensors model, using the CPU if no usable CUDA GPU is available.
4. Generate a short continuation, then inspect a parameter's dtype/device.
5. Repeat using the already-downloaded local folder with offline mode.

Python examples are included in the companion file. They are documented examples, not measured execution results on your Windows PC.

## 10. Offline transfer checklist

1. Select a model that your offline machine and runtime support; verify licence.
2. On the connected PC download the required files into a dedicated local folder.
3. Include tokenizer, config, all weight pieces and index (where applicable).
4. Prepare Python dependencies compatible with the target operating system, Python version, CPU architecture and GPU/backend; Python wheel files are a separate concern from model files.
5. Transfer the model directory and necessary dependency files through an authorised method. Exclude tokens, secrets and unrelated cache contents.
6. Set HF_HUB_OFFLINE=1 before import and local_files_only=True while loading from the transferred local path.
7. First run a small benign test; missing-file errors usually mean the runtime expects files that were not transferred.

## 11. Common errors and corrections

| Symptom | Likely cause / what to check |
|---|---|
| 'hf' is not recognised | Wrong interpreter/venv or Scripts directory not on PATH. Check where hf and python -m pip show huggingface_hub. |
| Unknown command | CLI version differs from tutorial. Check hf --help and command --help. |
| 401/403 | Authentication, account access, gated approval, token permissions or other authorisation issue. |
| Repository/file not found | Wrong repo ID, filename, revision or repository type; access restrictions may resemble not-found errors. |
| Download unexpectedly huge | Whole repo contains several formats/quantizations; inspect tree and dry run. |
| Model exists online but not offline | Incomplete local snapshot or unresolved revision/cache mapping. |
| CUDA unavailable | No compatible CUDA device, driver or matching PyTorch build. Check torch.cuda.is_available() and nvidia-smi when applicable. |
| CUDA out of memory | Weights + KV cache + activations + runtime overhead exceed available device memory; try a smaller suitable model or context. |
| Config mismatch/unknown architecture | Wrong model class, library version, checkpoint combination or unsupported architecture. Review docs and model card. |
| Error about remote code | Built-in runtime may not support this architecture; inspect repository and prefer trusted supported alternatives rather than blindly enabling execution. |
| Error downloading due to certificate/proxy | Use trusted certificates and authorised network settings; do not disable TLS verification. |
| Ollama manifest not found | HF repo ID is not necessarily a valid Ollama library model identifier; follow the runtime's documented model-import instructions separately. |

## 12. Understanding check (not yet answered)

1. What is the difference between huggingface_hub, Transformers and PyTorch?
2. What is the difference between a repo ID, a filename and a revision?
3. Why might downloading an entire GGUF repo use much more space than needed?
4. If config.json is downloaded, can the model necessarily generate text?
5. Why cannot changing hidden_size or num_hidden_layers arbitrarily improve pretrained weights?
6. How does HF_HOME differ from HF_HUB_CACHE and --local-dir?
7. What does local_files_only=True do? Does it make missing files appear?
8. Which settings are architecture settings versus generation settings?
9. What do do_sample=False and max_new_tokens=40 mean?
10. Why prefer trusted Safetensors weights and avoid arbitrary repository code execution?

## 13. Official references (checked 4 December 2026)

- [Hub CLI guide](https://huggingface.co/docs/huggingface_hub/en/guides/cli)
- [Full CLI command reference](https://huggingface.co/docs/huggingface_hub/en/package_reference/cli)
- [Hub environment variables](https://huggingface.co/docs/huggingface_hub/en/package_reference/environment_variables)
- [Hub Python API](https://huggingface.co/docs/huggingface_hub/en/package_reference/hf_api)
- [Model cards](https://huggingface.co/docs/hub/model-cards)
- [Transformers installation and offline use](https://huggingface.co/docs/transformers/en/installation)
- [Transformers loading models](https://huggingface.co/docs/transformers/en/models)
- [Generation parameters](https://huggingface.co/docs/transformers/en/main_classes/text_generation)

Remember: revisit official docs and installed help when package versions change. Deeper attention, tensor shapes, quantization, CUDA, KV cache and training will be explored separately.
