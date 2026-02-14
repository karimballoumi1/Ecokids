import asyncio
import json
import logging
import os
import threading
from pathlib import Path
from typing import AsyncGenerator

from llama_cpp import Llama
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
import uvicorn


logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("acegpt-server")

app = FastAPI(title="API du Modèle IA Local (Optimisée)")

# Configuration CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class ChatRequest(BaseModel):
    prompt: str
    stream: bool = False
    max_tokens: int = 1024
    temperature: float = 0.7

MODEL_PATH = Path(
    r"C:\Users\karim\OneDrive\Desktop\dev_mobile_flutter\projet\models\abdullah\AceGPT-7B-chat-GGUF\ggml-model-q5_k_m.gguf"
).resolve()

# Paramètres d'optimisation
OPTIMIZATION_CONFIG = {
    "n_ctx": 2048,               # Taille du contexte
    "n_threads": 4,              # Nombre de cœurs physiques (établi à 4 pour votre CPU)
    "n_gpu_layers": 15,          # Offload partiel sur NVIDIA MX350 (2GB VRAM)
    "n_batch": 512,              # Taille du batch pour le prompt initial
    "f16_kv": True,              # Utilisation de FP16 pour les clés/valeurs (gain de mémoire)
    "use_mlock": False,          # Verrouillage en RAM (désactivé pour éviter les erreurs de privilèges)
}

def _load_model() -> Llama:
    if not MODEL_PATH.exists():
        raise FileNotFoundError(f"Modèle introuvable: {MODEL_PATH}")

    logger.info("Chargement ultra-rapide du modèle : %s", MODEL_PATH.name)
    try:
        model = Llama(
            model_path=str(MODEL_PATH),
            **OPTIMIZATION_CONFIG,
            verbose=False
        )
        logger.info("Modèle chargé avec succès avec support GPU (partiel)")
        return model
    except Exception as e:
        logger.error("Erreur chargement GPU, repli sur CPU : %s", e)
        # Repli sur CPU si le GPU échoue
        config = OPTIMIZATION_CONFIG.copy()
        config["n_gpu_layers"] = 0
        return Llama(model_path=str(MODEL_PATH), **config, verbose=False)

llm = _load_model()

@app.get("/")
async def root():
    return {
        "message": "API AceGPT-7B Optimisée",
        "status": "online",
        "acceleration": "GPU (Partial)" if OPTIMIZATION_CONFIG["n_gpu_layers"] > 0 else "CPU",
        "threads": OPTIMIZATION_CONFIG["n_threads"]
    }

import queue

# System prompt pour formater les réponses en Markdown
SYSTEM_PROMPT = """You are a helpful AI assistant. Always format your responses using Markdown for better readability:
- Use **bold** for important terms and key concepts
- Use bullet points (- or *) for unordered lists
- Use numbered lists (1. 2. 3.) for sequential steps or ordered items
- Use `code` for technical terms, commands, or code snippets
- Use tables with | Header1 | Header2 | format when comparing items or presenting structured data
- Use ### for section headers when organizing long responses
- Use > for quotes, notes, or important highlights
- Use --- for horizontal separators between major sections
- Always structure your responses clearly with proper line breaks between paragraphs

Respond in the same language as the user's question (French, English, Arabic, etc.)."""

def _format_prompt(user_message: str) -> str:
    """Format the prompt with system instruction for Markdown formatting."""
    return f"""System: {SYSTEM_PROMPT}

User: {user_message}
Assistant:"""

async def _generate_stream(prompt: str, max_tokens: int, temperature: float) -> AsyncGenerator[str, None]:
    q = queue.Queue()
    loop = asyncio.get_event_loop()
    
    def generator_thread():
        try:
            formatted_prompt = _format_prompt(prompt)
            output = llm(
                formatted_prompt,
                max_tokens=max_tokens,
                temperature=temperature,
                stream=True,
                stop=["User:", "\n\nUser:", "\n\nSystem:"]
            )
            for chunk in output:
                token = chunk['choices'][0]['text']
                q.put(token)
            q.put(None) # Sentinel for end of stream
        except Exception as e:
            logger.exception("Error in generation thread")
            q.put(e)

    # Start generation in a separate thread
    threading.Thread(target=generator_thread, daemon=True).start()

    while True:
        # Await the next token from the queue without blocking the event loop
        token = await loop.run_in_executor(None, q.get)
        
        if token is None:
            yield "data: {\"done\": true}\n\n"
            break
            
        if isinstance(token, Exception):
            yield f"data: {json.dumps({'error': str(token)})}\n\n"
            break
            
        yield f"data: {json.dumps({'token': token})}\n\n"

@app.post("/chat")
async def chat(chat_request: ChatRequest):
    prompt = chat_request.prompt.strip()
    if not prompt:
        raise HTTPException(status_code=400, detail="Prompt vide")

    if chat_request.stream:
        return StreamingResponse(
            _generate_stream(prompt, chat_request.max_tokens, chat_request.temperature),
            media_type="text/event-stream"
        )

    try:
        # Génération synchrone optimisée via thread-pool
        loop = asyncio.get_event_loop()
        response = await loop.run_in_executor(
            None, 
            lambda: llm(
                _format_prompt(prompt), 
                max_tokens=chat_request.max_tokens,
                temperature=chat_request.temperature,
                stop=["User:", "\n\nUser:", "\n\nSystem:"]
            )
        )
        return {"response": response['choices'][0]['text'].strip()}
    except Exception as exc:
        logger.exception("Erreur génération: %s", exc)
        raise HTTPException(status_code=500, detail=str(exc))

# --- Professional Agent Integration ---
from command_parser import get_controller
from browser_tools import browser_tools

@app.post("/agent_chat")
async def agent_chat(chat_request: ChatRequest):
    """
    Professional Voice-to-Browser Controller.
    Uses pattern matching for reliability instead of LLM parsing.
    """
    prompt = chat_request.prompt.strip()
    
    try:
        # Get the browser controller (singleton)
        controller = get_controller(browser_tools)
        
        # Execute the voice command
        result = await controller.execute_voice_command(prompt)
        
        print(f"✅ Agent Result: {result}")
        return {"response": result}
        
    except Exception as e:
        logger.exception("Agent Error")
        return {"response": f"Error: {str(e)}"}

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
