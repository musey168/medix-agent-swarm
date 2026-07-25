# LLM API config (OpenAI-compatible endpoint)
# 复制为同目录或上级目录的 config.py 并填入真实密钥：
#   cp config.example.py config.py
LLM_CONFIG = {
    "api_key": "your-llm-api-key",
    "model_name": "your-model-name",
    "base_url": "https://api.openai.com/v1",
    "temperature": 0.7,
    "max_tokens": 8192,
}

# Mem0 API config (Long-term memory)
MEM0_CONFIG = {
    "api_key": "m0-your-api-key-here",
}
