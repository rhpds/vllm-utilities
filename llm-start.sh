echo "Ensure HUGGING_FACE_HUB_TOKEN is set"

export="HF_HUB_OFFLINE=0"
export VLLM_IMAGE="registry.redhat.io/rhaiis/vllm-cuda-rhel9:3.2.4"

/usr/bin/podman run --rm -it --device nvidia.com/gpu=all -p 8000:8000 \
    --ipc=host \
    --env "HUGGING_FACE_HUB_TOKEN=${HUGGING_FACE_HUB_TOKEN}" \
    --env "HF_HUB_OFFLINE=${HF_HUB_OFFLINE}" \
    -v /home/dev/.cache/vllm:/home/vllm/.cache \
    --name=rhaiis \
    ${VLLM_IMAGE} \
    --tensor-parallel-size 1 \
    --max-model-len 100000 \
    --tensor-parallel-size 1 \
    --tool-call-parser openai \
    --enable-auto-tool-choice \
    --model ${MODEL:-openai/gpt-oss-20b}   # :latest}

# we've had this set but not clear if it is a good default, so disabling @tok 2025-12-02
# --enforce-eager \
