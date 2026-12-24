# llamacpp-embed

An embeddings-only llama.cpp server for Silo's recommendations. It serves the OpenAI-compatible `/v1/embeddings` on port 8080 with the model `qwen3-embedding-0.6b` (Qwen3-Embedding-0.6B, 1024 dimensions), and needs the API key in the 1Password item `llamacpp-embed` (field `API_KEY`).

It runs on the CPU (the `server` image, not `server-cuda`): the GPU does not have room for it next to `llamacpp` and Immich machine learning.

The model file is not in the repository. Put it next to the chat models on the NAS before the first deploy:

```sh
cd /mnt/apps/appdata/llamacpp/models
wget https://huggingface.co/Qwen/Qwen3-Embedding-0.6B-GGUF/resolve/main/Qwen3-Embedding-0.6B-Q8_0.gguf
```

In Silo (Admin, AI services) add a custom provider with the embeddings capability: base URL `http://llamacpp-embed.docker.internal:8080/v1`, the key above, and the model `qwen3-embedding-0.6b`. Silo ties its stored vectors to the model name: switching model later needs its embeddings reset.
