# 🌐 Control Your PC Browser with AI Voice & LangGraph

This guide will help you transform your Voice Chat setup into a powerful **Browser Agent** that can control your PC's browser (Chrome/Edge) to search the web, read pages, and more.

## 🛠️ Architecture

1.  **Frontend (Flutter)**: Sends voice commands to the PC.
2.  **Backend (Python)**: Uses **LangGraph** to manage the AI Agent.
    *   **Agent**: Decides what to do (Open Browser, Search, Read).
    *   **Tools**: Playwright scripts that physically control the browser.
    *   **Model**: Your local AceGPT-7B/Llama-2 model.

---

## ✅ Step 1: Install Python Dependencies

Open your terminal in the project folder and run:

```bash
pip install langgraph langchain langchain-community playwright beautifulsoup4
playwright install
```

---

## 💻 Step 2: Implementation Files

We will create three new files in your backend:

1.  **`browser_tools.py`**: The "Hands" of the AI (Controls Playwright).
2.  **`agent_graph.py`**: The "Brain" (LangGraph logic).
3.  **`main_agent.py`**: The API Server (Updates your existing `main.py`).

### 1. The Tools (`browser_tools.py`)

This handles opening the browser and performing actions.

### 2. The Agent (`agent_graph.py`)

This defines the conversational flow:
*   User Input -> **LLM Decides** -> **Tool Execution** -> **Response**

### 3. Server Integration (`main.py`)

We will add a `/agent_chat` endpoint.

---

## 🚀 Step 3: Usage from Flutter

You simply need to point your Voice Chat to hit the new endpoint or update the `LocalModelService` to use the agent.

---

## ⚠️ Important Note on Local Models

Local models like **AceGPT-7B** are sometimes "lazy" with tool calling. We will use a **ReAct (Reasoning + Acting)** style prompt to force it to behave correctly.
