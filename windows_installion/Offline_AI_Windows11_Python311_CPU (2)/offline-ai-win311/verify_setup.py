"""Basic installed-library verification. Does not download models or access the network."""
import importlib
import os
import struct
import sys
os.environ.setdefault("HF_HUB_OFFLINE", "1")
os.environ.setdefault("HF_DATASETS_OFFLINE", "1")
assert sys.version_info[:2] == (3, 11)
assert struct.calcsize("P") == 8
modules = [
    "numpy", "scipy", "pandas", "sklearn", "matplotlib", "seaborn",
    "torch", "torchvision", "torchaudio", "transformers", "accelerate",
    "datasets", "peft", "diffusers", "sentence_transformers",
    "tokenizers", "safetensors", "sentencepiece", "huggingface_hub",
    "onnx", "onnxruntime", "PIL", "cv2", "librosa", "soundfile",
    "jupyterlab", "IPython", "gguf", "llama_cpp",
]
failures = []
for name in modules:
    try:
        mod = importlib.import_module(name)
        print(f"OK  {name}: {getattr(mod, '__version__', 'imported')}")
    except Exception as exc:
        failures.append(name)
        print(f"FAIL  {name}: {exc!r}")
if failures:
    raise SystemExit("Import failures: " + ", ".join(failures))
import torch
x = torch.tensor([[1.0, 2.0], [3.0, 4.0]], device="cpu")
print("CPU tensor check:", x @ x.T)
assert x.shape == (2, 2)
assert torch.version.cuda is None, "Expected CPU-only PyTorch"
print("All selected import checks passed.")
