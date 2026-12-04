# AI Model Learning — Living README

**Owner:** Piyush Kumar  
**Started:** 4 December 2026  
**Last updated:** 4 December 2026  
**Status:** Learning roadmap established; lessons not yet completed.

## 1. Purpose

Learn how AI models actually work, understand the terminology used in model repositories on Hugging Face, and gain the practical ability to load, inspect, run, and evaluate models using Python.

The goal is understanding rather than merely memorising library commands. We will focus initially on local text-generation models, then extend the same foundations to embedding, image-generation and multimodal models.

## 2. How we will learn

For every new concept:
1. Define it in simple language.
2. Explain what happens internally and why the concept matters.
3. Identify where it appears in a Hugging Face model card, configuration or Python API.
4. Use a small, reproducible example when useful.
5. Explain resource requirements (RAM, VRAM, compute) and trade-offs.
6. Check understanding with a question or experiment.
7. Append the confirmed learning to this README; update AGENT.md with a concise checkpoint.

Progress labels: **Not started**, **Introduced**, **Practised**, **Understood**. A topic is not marked Understood until we have actually discussed it and checked understanding.

## 3. Learning roadmap

| Module | Topics | Status |
|---|---|---|
| 1. AI fundamentals | AI, ML, deep learning, neural networks, tensors, parameters, weights, biases, training, inference | Not started |
| 2. Text models | Tokens, tokenizers, vocabulary, embeddings, attention, transformers, context window | Not started |
| 3. Model architectures | Layers, hidden size, attention heads, positional encoding, encoder, decoder, dense models, mixture of experts (MoE) | Not started |
| 4. Hugging Face | Model ID, model card, files and versions, tasks, licenses, model families, base vs instruct models | Not started |
| 5. Python ecosystem | PyTorch, Transformers, huggingface_hub, tokenizers, Accelerate, NumPy, safetensors | Not started |
| 6. Loading models | Config, tokenizer, model weights, input preparation, devices, dtype, inference and output decoding | Not started |
| 7. Precision and formats | FP32, FP16, BF16, INT8, 4-bit quantization, GGUF, safetensors, AWQ and GPTQ | Not started |
| 8. Generation | Logits, sampling, temperature, top-k, top-p, repetition penalty, max_new_tokens, stopping and chat templates | Not started |
| 9. Hardware | CPU, GPU, dedicated VRAM, shared memory, CUDA, device placement, offloading, KV cache, tokens/sec and memory estimation | Not started |
| 10. Model evaluation | Accuracy, task-specific metrics, latency, throughput, perplexity, benchmark limitations, reproducible tests | Not started |
| 11. Training and adaptation | Pretraining, supervised fine-tuning, datasets, inference vs training, LoRA, PEFT, evaluation | Not started |
| 12. Beyond text | Embedding models, diffusion, text/image encoders, VAE, multimodal architectures and applications | Not started |
| 13. Practical integration | Local model applications, structured outputs, RAG, serving, memory, privacy and safe deployment | Not started |

## 4. Starter glossary (preview; not completed lessons)

| Term | Basic meaning |
|---|---|
| Model | A learned mathematical function that maps inputs to outputs. |
| Architecture | The organisation of the model's operations and layers. |
| Parameter | A learned numerical value, commonly a weight or bias. A 7B model has roughly seven billion parameters. |
| Checkpoint | Saved model state, usually containing trained weights and sometimes additional training state. |
| Tensor | A multidimensional array of numbers used in model computation. |
| Training | Updating parameters using data and an optimisation objective. |
| Inference | Using a trained model to compute a prediction or generate an output. |
| Token | A unit of model text representation; it may be a whole word, a word fragment, punctuation or another encoded unit. |
| Tokenizer | Converts text into token IDs and token IDs back into text. |
| Context window | The number of tokens a model/runtime can accommodate in a sequence under its supported context constraints. |
| Precision | The numerical representation used to store or compute values. |
| Quantization | Representing model values with reduced precision to lower resource use, often with accuracy/speed trade-offs. |
| VRAM | GPU memory used for model values, temporary computation and runtime caches. |
| Model card | Documentation describing a model's intended use, training, limitations and other metadata when provided. |

## 5. A Hugging Face repository: what we will inspect

Not every model repository contains all these files. Exact meaning depends on the model architecture and framework. File names, packaging and supported options can change.

| Common file | What it generally represents |
|---|---|
| README.md | Model card: description, supported tasks, usage, limitations and licensing information. |
| config.json | Architecture configuration, including model type and dimensions; describes how the model is constructed. |
| generation_config.json | Default text-generation settings, where provided. |
| tokenizer.json | Serialized tokenizer definition, where provided. |
| tokenizer_config.json | Tokenizer-related settings; may include chat template configuration. |
| special_tokens_map.json | Mapping of special tokens such as beginning/end-of-sequence and padding tokens, where supplied. |
| vocab.json / merges.txt / tokenizer.model | Tokenizer-specific vocabulary or segmentation data. The required files depend on the tokenizer algorithm. |
| model.safetensors | Model tensor weights in Safetensors format. |
| model-00001-of-00004.safetensors | One shard of a split weight checkpoint; all required shards must be available. |
| model.safetensors.index.json | Maps tensor names to weight shards in a sharded checkpoint. |
| pytorch_model.bin | A model checkpoint in a PyTorch serialization format; use only trusted sources. |
| *.gguf | A model file format often used by llama.cpp-compatible runtimes; may include quantized weights and metadata. |
| adapter_config.json | Configuration for a parameter-efficient adapter (when applicable). |
| adapter_model.safetensors | Learned adapter weights rather than necessarily a full standalone model. |

We will learn to inspect the model card, license, task, architecture, parameter counts (total vs active for MoE), weight format, tokenizer and supported runtime before selecting a model. Prefer trusted repositories and safe weight serialization; inspect custom code before allowing it to execute.

## 6. Python libraries and runtimes: roles

| Tool | Role |
|---|---|
| PyTorch | Tensor computation, neural-network operations, training and inference. |
| Transformers | Model/tokenizer abstractions, architectures and generation utilities for supported models. |
| huggingface_hub | Interacting with the Hugging Face Hub and model files. |
| tokenizers | Efficient tokenisation implementations. |
| safetensors | Loading/saving tensors in a format that does not require arbitrary Python object deserialization. |
| Accelerate | Utilities for model device placement and distributed execution. |
| NumPy | Numerical array operations. |
| PEFT | Parameter-efficient model adaptation methods. |
| Diffusers | Components and pipelines for diffusion models. |
| llama.cpp / llama-cpp-python / Ollama | Distinct tools for running supported models, including many GGUF models. Ollama is a runtime/service rather than a Python ML framework. |

## 7. How a typical text-generation model works

```text
User text
    -> Tokenizer -> Token IDs
    -> Token embeddings
    -> Transformer layers
    -> Logits (scores for candidate next tokens)
    -> Decoding/sampling -> Next token
    -> Repeat using the sequence so far
    -> Tokenizer decoding -> Output text
```

This is a simplified preview. We will break down each step, trace tensor shapes, and compare model architecture to actual configuration fields.

## 8. Practical exercises (planned)

- [ ] Inspect a small public model repository and explain its files.
- [ ] Load a tokenizer; inspect token IDs, tokens and special tokens.
- [ ] Load a small text-generation model in Python and inspect its configuration and parameter count.
- [ ] Print model tensor shapes, data types and devices.
- [ ] Generate text and compare generation settings.
- [ ] Measure inference latency, tokens/sec and memory use on available hardware.
- [ ] Compare precision and quantization on the same task.
- [ ] Investigate CPU vs GPU placement and runtime memory.
- [ ] Evaluate model output quality with repeatable tests.
- [ ] Compare a text model with an embedding or diffusion model.

Examples will use small, appropriately licensed, trusted models where possible. Exact package versions, model revision and hardware will be recorded in exercises so behaviour is reproducible. Check official documentation when a lesson depends on a particular current model or library API.

## 9. Lesson notes

No formal lesson has been completed yet. The preceding sections are a roadmap and introductory reference, not a claim of mastery.

For each completed lesson record:
- Date and topic
- Explanation and new terminology
- Hugging Face files/configuration fields covered
- Python examples and experiment outcomes (clearly distinguish run results from estimates)
- Misconceptions corrected
- Understanding check and status
- Unanswered questions and next topic

## 10. Change log

| Date | Change |
|---|---|
| 2026-12-04 | Created learning roadmap, preview glossary, repository file guide and session tracking structure. |
"# Offline-model-" 
