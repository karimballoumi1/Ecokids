import re
from typing import Annotated, TypedDict, Union
from langchain_core.messages import HumanMessage, AIMessage, SystemMessage
from langgraph.graph import StateGraph, END
import operator
from browser_tools import browser_tools

# --- State Definition ---
class AgentState(TypedDict):
    messages: Annotated[list, operator.add]
    last_tool_output: str

# --- Tool Definitions ---
TOOLS = {
    "search": browser_tools.google_search,
    "open": browser_tools.navigate,
    "read": browser_tools.read_page_content,
    "click": browser_tools.click,
    "type": browser_tools.type_text,
    "scroll": browser_tools.scroll,
}

SYSTEM_PROMPT = """You are a browser control agent. DO NOT EXPLAIN. Just output actions.

FORMAT:
ACTION: [tool]
INPUT: [value]

TOOLS: open, search, click, type, scroll, read

EXAMPLES:
User: open youtube
ACTION: open
INPUT: youtube

User: search flutter
ACTION: search
INPUT: flutter

User: click login
ACTION: click
INPUT: login

User: scroll down
ACTION: scroll
INPUT: down

IMPORTANT: Output ONLY "ACTION:" and "INPUT:" lines. Never explain or translate.
"""



async def agent_node(state: AgentState):
    """The Brain: Decides what to do using the LLM."""
    messages = state['messages']
    last_message = messages[-1]
    
    # Simple Heuristic/LLM Simulation (Since integrating local LLM deeply with LangGraph takes more setup)
    # Ideally, here we call: response = await llm.ainvoke(messages)
    # For now, we'll parse the user input directly or pass to AceGPT if accessible
    
    # We will assume 'llm_generate' generic function is passed or global
    # For this file, we return a PLACEHOLDER that the main server will fill using the real LLM
    # But to make this graph work standalone, we need the logic.
    
    # Let's return a "CONTINUE" signal so the main loop handles LLM generation? 
    # Or simplified: We just process the tools here if the LLM output indicated it.
    
    return {} # Pass through

async def tool_executor(state: AgentState):
    """The Hands: Executes the tool."""
    messages = state['messages']
    last_ai_msg = messages[-1]
    
    if not isinstance(last_ai_msg, AIMessage):
        return {"last_tool_output": "Error: Not an AI message"}

    content = last_ai_msg.content
    
    # Regex to find ALL actions (Robust multi-step execution)
    actions = re.findall(r"ACTION:\s*(\w+)\s*INPUT:\s*(.*?)(?=\s*ACTION:|$)", content, re.DOTALL)
    
    # Fallback to single match if the robust regex fails on simple single-line inputs
    if not actions:
         single_action = re.search(r"ACTION:\s*(\w+)", content)
         single_input = re.search(r"INPUT:\s*(.+)", content)
         if single_action and single_input:
             actions = [(single_action.group(1), single_input.group(1))]

    if actions:
        results = []
        for tool_name, tool_input in actions:
            tool_name = tool_name.strip().lower()
            tool_input = tool_input.strip()
            
            # Clean quotes if strictly wrapped
            if (tool_input.startswith('"') and tool_input.endswith('"')) or \
               (tool_input.startswith("'") and tool_input.endswith("'")):
                tool_input = tool_input[1:-1]
            
            if tool_name in TOOLS:
                print(f"🛠️ Executing: {tool_name} -> {tool_input}")
                try:
                    if tool_name == "read":
                        res = await TOOLS[tool_name]()
                    else:
                        res = await TOOLS[tool_name](tool_input)
                    results.append(f"[{tool_name}]: {res}")
                except Exception as e:
                    results.append(f"[{tool_name} ERROR]: {str(e)}")
        
        combined_result = "\n".join(results)
        return {
            "last_tool_output": combined_result,
            "messages": [SystemMessage(content=f"TOOL_OUTPUTS:\n{combined_result}")]
        }
    
    return {"last_tool_output": "No tool action found"}

# --- Graph Construction ---
workflow = StateGraph(AgentState)

# Nodes
workflow.add_node("agent", agent_node) # Needs real LLM
workflow.add_node("tools", tool_executor)

# Edges
def should_continue(state: AgentState):
    last_msg = state['messages'][-1]
    if "ACTION:" in last_msg.content:
        return "tools"
    return END

workflow.add_conditional_edges("agent", should_continue)
workflow.add_edge("tools", "agent") # Loop back to agent to summarize result
workflow.set_entry_point("agent")

browser_agent = workflow.compile()
