OFFLINE AI LEARNING PACK — WINDOWS 11 x64, PYTHON 3.11
===================================================

This is a wheelhouse, not a copied virtual environment. A copied venv
can break because Windows launchers and pyvenv.cfg contain paths to the
original Python installation. This pack creates the venv on YOUR PC.

1. Extract this ZIP onto your offline desktop computer (not into a ZIP viewer).
   Allow several GB of free disk space for extracted wheels, Python and .venv.
2. Open Command Prompt and check:
      py -3.11 --version
      py -3.11 -m pip --version
   Alternatively use python --version and python -m pip --version.
   A standard 64-bit Python 3.11 installation is recommended.
   If your current Python is an embeddable ZIP distribution (often contains
   python311._pth), or it lacks pip/venv, run the included official installer:
      installers\python-3.11.9-amd64.exe
   Use your existing full Python 3.11 if it works. This included installer
   is a 3.11.9 full offline installer, not the latest security patch.
   Do not uninstall your other Python versions.
   If PyTorch/imports complain about missing Microsoft runtime DLLs, run
   installers\vc_redist.x64.exe and restart if requested.
3. Double-click install-offline.cmd. It detects Python 3.11, creates .venv,
   installs all the exact bundled wheels WITHOUT using the internet,
   checks dependency consistency, and runs a basic import/tensor smoke test.
   If Python is only accessible by its full path, run:
      install-offline.cmd "C:\path\to\python.exe"
4. Double-click open-ai-terminal.cmd whenever you want to work.
   You can also open cmd in this folder and type:
      .venv\Scripts\activate.bat
   For PowerShell:
      .\.venv\Scripts\Activate.ps1
   Or run scripts without activation:
      .venv\Scripts\python.exe your_script.py
5. For VS Code select .venv\Scripts\python.exe as your Python interpreter.
   JupyterLab is optional: in the activated terminal run jupyter lab.

What is included?
- NumPy/SciPy/Pandas/scikit-learn: numerical computing and core ML
- CPU PyTorch, torchvision and torchaudio: tensors, learning, vision, audio
- Transformers, Hugging Face Hub, tokenizers, SentencePiece, Safetensors:
  mainstream Hugging Face language models, local model file loading
- Diffusers/Pillow/OpenCV: image-processing and diffusion model APIs
- Datasets/Accelerate/PEFT: data processing and ordinary fine-tuning
- Sentence Transformers: embeddings
- ONNX and ONNX Runtime: compatible ONNX models
- GGUF metadata tooling and llama-cpp-python: compatible GGUF CPU models
- Librosa/SoundFile: basic audio processing
- Matplotlib/Seaborn/IPython/JupyterLab: learning and experimentation
- All dependencies selected by the package resolver for Windows x64,
  CPython 3.11, with compatible prebuilt wheels.

IMPORTANT
- The pack contains libraries, NOT pretrained model weights.
- Transfer the full model repository files separately when needed (weights,
  tokenizer, configuration, etc.). Models may require specific library
  versions, custom code, optional packages, or a supported GPU. This pack
  cannot guarantee every Hugging Face model works on a CPU.
- Start with small supported language models and basic PyTorch experiments.
  Large language/diffusion/video models and large training runs can be slow
  or impractical on CPU even if the libraries are installed.
- This bundle does not include CUDA, proprietary GPU drivers, Linux-only
  hardware kernels, or every specialized ML library.
- Keep the wheels and this folder if you want to rebuild your environment.
  If you move to another computer, create its own .venv using this pack.
- Treat model repository custom Python code as untrusted. Use standard
  architectures and locally downloaded files unless you have reviewed code.

Package sources:
  https://pypi.org/simple/
  https://download.pytorch.org/whl/cpu/
  https://abetlen.github.io/llama-cpp-python/whl/cpu/
  https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe
  https://aka.ms/vs/17/release/vc_redist.x64.exe
  All wheel versions/hashes are in requirements-lock.txt.

Validation: Cross-target dependency resolution and archive verification are
performed on a non-Windows build system. Actual Windows import execution
is verified by verify_setup.py when you install the pack on your computer.
