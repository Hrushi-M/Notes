An **AI model** is a computer program trained on large datasets to recognise patterns, make predictions, or generate content without explicit human intervention for every scenario. ⁠

An AI agent is an artificial intelligence system that can autonomously pursue goals, make decisions and take actions. Agentic AI contrasts with tool-like AI, which performs narrow, specific tasks.

---

### **AI Models vs AI Agents**

|   |   |
|---|---|
|AI Models|AI Agents|
|Process inputs and generate outputs.|Plan and execute tasks to achieve goals.|
|Respond to user prompts.|Can take actions autonomously.|
|Mainly generate, predict, or analyze.|Make decisions and perform tasks.|
|Do not inherently use external tools.|Can use tools, APIs, and external systems.|
|**Example:** GPT, Claude, Gemini.|**Example:** AI research agent, coding agent.|

**In simple words:** An AI Model thinks and responds; an AI Agent uses AI models to think, plan, and act.

---

# The Agent Loop

An AI Agent follows a continuous cycle to achieve a given goal.

1. Input and context
    
    - system prompt
        
    - user prompt
        
    - Memories
        
2. Reasoning -> Tool selection -> Tool Execution (loop)
    
3. Response
    

## Agent Workflow

```mermaid
flowchart TD
    A["1. Input & Context"] --> B["2. Reasoning(LLM)"]
    B --> C["Tool Selection"]
    C --> D["Tool Execution"]
    D --> E{"Task Complete?"}
    E -->|No| B
    E -->|Yes| F["3. Final Response"]

    A --- A1["System Prompt"]
    A --- A2["User Prompt"]
    A --- A3["Memories"]
```

Agent Loop does not run itself so inorder to manage it we have agent harness Ex: Coding assistants

AI Agent simply is The Model + The Harness

Example:

```py
from strands import Agent

Agent = Agent();
agent("Explain what an AI agent in two sentence.")
```

1. import
    
2. create instance
    
3. prompt