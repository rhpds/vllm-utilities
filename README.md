# vLLM-Utils

Utilities for running and testing vLLM LLM runtime on both local servers and remote machines. This repository provides clean, modular, and well-documented scripts for deploying, testing, and managing vLLM instances.

## Quick Start

### Prerequisites

- **Hardware**: NVIDIA GPU with CUDA support
- **Software**:
  - Podman or Docker
  - NVIDIA GPU drivers
  - NVIDIA Container Toolkit
- **Access**: Hugging Face account with API token

### Clone and Run

```bash
# Clone the repository on your remote host
git clone <repository-url> vllm-utils
cd vllm-utils

# Set your Hugging Face token
export HUGGING_FACE_HUB_TOKEN="your_token_here"

# Start vLLM server (uses default model: openai/gpt-oss-20b)
bash llm-start.sh

# Or specify a different model
MODEL="meta-llama/Llama-2-7b-chat-hf" bash llm-start.sh
```

The vLLM server will start and be accessible at `http://localhost:8000`

## Usage

### Starting the Server

The `llm-start.sh` script launches a vLLM server using Podman with the following features:

**Default Configuration:**
- **Port**: 8000 (OpenAI-compatible API)
- **Model**: `openai/gpt-oss-20b` (override with `MODEL` environment variable)
- **Container Image**: `registry.redhat.io/rhaiis/vllm-cuda-rhel9:3.2.4`
- **GPU**: All available NVIDIA GPUs
- **Model Length**: Up to 100,000 tokens
- **Tool Calling**: OpenAI-compatible tool/function calling enabled

**Environment Variables:**

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `HUGGING_FACE_HUB_TOKEN` | Yes | - | Your Hugging Face API token for model downloads |
| `MODEL` | No | `openai/gpt-oss-20b` | Hugging Face model ID to run |
| `VLLM_IMAGE` | No | `registry.redhat.io/rhaiis/vllm-cuda-rhel9:3.2.4` | vLLM container image |
| `HF_HUB_OFFLINE` | No | `0` | Set to `1` to use cached models only |

**Examples:**

```bash
# Use a different model
export HUGGING_FACE_HUB_TOKEN="hf_xxx"
MODEL="mistralai/Mistral-7B-Instruct-v0.2" bash llm-start.sh

# Use cached models (offline mode)
export HUGGING_FACE_HUB_TOKEN="hf_xxx"
export HF_HUB_OFFLINE=1
bash llm-start.sh

# Run with a specific Llama model
export HUGGING_FACE_HUB_TOKEN="hf_xxx"
MODEL="meta-llama/Meta-Llama-3-8B-Instruct" bash llm-start.sh
```

### Cache Directory

Models are cached at `/home/dev/.cache/vllm` on the host and mounted to the container. This ensures:
- Models are downloaded once and reused across container restarts
- Faster subsequent startups
- Reduced bandwidth usage

To change the cache location, edit line 10 in `llm-start.sh`:
```bash
-v /your/custom/path:/home/vllm/.cache \
```

### Testing the Server

Once the server is running, test it with:

```bash
# Health check
curl http://localhost:8000/health

# List models
curl http://localhost:8000/v1/models

# Simple completion (OpenAI-compatible API)
curl http://localhost:8000/v1/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "openai/gpt-oss-20b",
    "prompt": "Once upon a time",
    "max_tokens": 50
  }'

# Chat completion
curl http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "openai/gpt-oss-20b",
    "messages": [
      {"role": "user", "content": "Hello, how are you?"}
    ]
  }'
```

## Getting Your Hugging Face Token

1. Create a free account at [huggingface.co](https://huggingface.co)
2. Go to Settings → Access Tokens
3. Create a new token with `read` permissions
4. Copy the token (starts with `hf_`)
5. Export it: `export HUGGING_FACE_HUB_TOKEN="hf_your_token_here"`

**For gated models** (like Llama), you must also:
1. Visit the model page on Hugging Face
2. Accept the model's license agreement
3. Wait for approval (usually instant for Meta models)

## Supported Models

Any Hugging Face model compatible with vLLM can be used. Popular options:

| Model | Hugging Face ID | Size | Notes |
|-------|----------------|------|-------|
| GPT-OSS 20B | `openai/gpt-oss-20b` | 20B | Default model |
| Llama 3 8B | `meta-llama/Meta-Llama-3-8B-Instruct` | 8B | Requires license acceptance |
| Mistral 7B | `mistralai/Mistral-7B-Instruct-v0.2` | 7B | Good for general use |
| Qwen 2.5 | `Qwen/Qwen2.5-7B-Instruct` | 7B | Strong multilingual |
| Phi-3 | `microsoft/Phi-3-mini-4k-instruct` | 3.8B | Small, fast |

## Container Details

**Container Name**: `rhaiis`

**GPU Configuration**:
- Uses `--device nvidia.com/gpu=all` to access all GPUs
- Requires NVIDIA Container Toolkit installed
- Single GPU tensor parallelism (change `--tensor-parallel-size` for multi-GPU)

**Networking**:
- Port 8000 exposed for API access
- Use `--ipc=host` for shared memory between processes

**Stopping the Server**:
```bash
podman stop rhaiis
# Container is removed automatically (--rm flag)
```

## Troubleshooting

### "HUGGING_FACE_HUB_TOKEN is not set"
```bash
export HUGGING_FACE_HUB_TOKEN="your_token_here"
```

### "NVIDIA GPU not found"
Check GPU availability:
```bash
nvidia-smi
podman run --rm --device nvidia.com/gpu=all nvidia/cuda:12.0-base nvidia-smi
```

### "Model download fails"
1. Verify your token is valid: `echo $HUGGING_FACE_HUB_TOKEN`
2. Check you've accepted the model license (for gated models)
3. Verify internet connectivity
4. Check disk space in `/home/dev/.cache/vllm`

### "Out of memory"
Reduce `--max-model-len` or use a smaller model:
```bash
# Edit llm-start.sh line 14
--max-model-len 50000 \  # Reduced from 100000
```

### "Port 8000 already in use"
Change the port mapping in `llm-start.sh`:
```bash
-p 8080:8000 \  # Host:Container
```
Then access at `http://localhost:8080`

## Configuration Reference

**vLLM Arguments** (in `llm-start.sh`):

| Argument | Value | Description |
|----------|-------|-------------|
| `--tensor-parallel-size` | 1 | Number of GPUs to use (set to GPU count for multi-GPU) |
| `--max-model-len` | 100000 | Maximum context length in tokens |
| `--tool-call-parser` | openai | Enable OpenAI function/tool calling |
| `--enable-auto-tool-choice` | - | Auto-detect when tools should be used |
| `--model` | `${MODEL}` | Hugging Face model ID |

## Project Structure

```
vllm-utils/
├── llm-start.sh              # Main startup script
├── README.md                 # This file
└── .specify/                 # Project governance
    └── memory/
        └── constitution.md   # Development principles
```

## Development

This project follows the [vLLM-Utils Constitution](.specify/memory/constitution.md), which defines:

- **Script-First Development**: Standalone, documented, executable scripts
- **Infrastructure as Code**: Ansible for remote deployments
- **Testing First**: Built-in health checks and validation
- **Modularity**: Clean, reusable components

## Roadmap

Planned utilities (see constitution for development standards):

- [ ] Ansible playbooks for multi-host deployment
- [ ] Health check and monitoring scripts
- [ ] Benchmark and load testing tools
- [ ] Model switching and management scripts
- [ ] Client connectivity testing utilities
- [ ] Automated GPU driver setup

## Contributing

All contributions must comply with the [project constitution](.specify/memory/constitution.md). Key requirements:

- Scripts must include `--help` documentation
- No hardcoded secrets
- Proper error handling (`set -euo pipefail`)
- Self-documenting code with header comments

## License

[Add your license here]

## Support

For issues or questions:
1. Check the Troubleshooting section above
2. Review vLLM documentation: https://docs.vllm.ai
3. Open an issue in this repository

---

**Quick Reference Commands**:

```bash
# Start server
export HUGGING_FACE_HUB_TOKEN="hf_xxx"
bash llm-start.sh

# Test health
curl http://localhost:8000/health

# Stop server
podman stop rhaiis

# View logs
podman logs -f rhaiis

# Check GPU usage
nvidia-smi
```
