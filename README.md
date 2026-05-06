# 🏠 AI Property Assistant

> A smart real estate chatbot powered by **n8n**, **PostgreSQL (via Docker)**, and **Groq AI**; featuring stateful conversations, intelligent property search, real-time weather updates, and custom caching logic.

---

![Workflow Overview](Workflow.png)

---

## 📌 Project Overview

The AI Property Assistant is a conversational chatbot that helps users find properties by maintaining context across multiple messages. It remembers what the user has said earlier in the conversation, searches a real estate database intelligently, fetches live weather data for any city, and caches results to avoid redundant database calls.

Built as part of an internship project to demonstrate real-world AI workflow automation using n8n as the logic engine.

---

## ✨ Features

- **Stateful Conversations** -> remembers property type, city, budget, and bedrooms across multiple messages using `getWorkflowStaticData`
- **AI-Powered Entity Extraction** -> Groq AI (Llama 3.3) extracts search parameters from natural language
- **Smart Property Search** -> queries a PostgreSQL database and returns the top 3 matching properties
- **Weather Integration** -> fetches real-time weather for any city using the free Open-Meteo API
- **Intent Routing** -> automatically distinguishes between a property search query and a weather query
- **Custom Caching** -> caches property results by city to avoid repeat database hits
- **Friendly Responses** -> all results are formatted into warm, conversational messages

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Workflow Engine | [n8n](https://n8n.io) (self-hosted via Docker) |
| Database | PostgreSQL 15 (Alpine) via Docker |
| DB Admin UI | pgAdmin 4 |
| AI Model | Groq API (Llama 3.3 70B Versatile) |
| Weather API | [Open-Meteo](https://open-meteo.com) (free, no key needed) |
| Geocoding | Open-Meteo Geocoding API |
| State Management | n8n `getWorkflowStaticData` |

---

## 📁 Project Structure

```
ai-property-assistant/
├── AI_Property_Assistant_n8n_Workflow.json   # Full n8n workflow export
├── docker-compose.yml                         # Docker setup for PostgreSQL + pgAdmin
├── sample_properties_data.sql                 # Properties table schema + seed data
├── Workflow.png                               # n8n workflow screenshot
└── README.md                                  # This file
```

---

## 🗄️ Database Schema

The `properties` table is defined as follows:

| Column | Type | Description |
|---|---|---|
| `id` | UUID | Primary key (auto-generated) |
| `property_type` | VARCHAR(50) | e.g. Apartment, Villa, Studio (**required**) |
| `price` | NUMERIC(12,2) | Listing price |
| `city` | VARCHAR(100) | City location |
| `state` | VARCHAR(100) | State / Province |
| `availability` | BOOLEAN | Whether currently for lease/sale |
| `bedrooms` | INTEGER | Number of bedrooms |
| `amenities` | TEXT[] | Array of features e.g. {Gym, Pool} |

Seed data includes 29 sample properties across New York, Miami, Los Angeles, and Chicago.

---

## ⚙️ Setup & Installation

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- [n8n Desktop](https://n8n.io/get-started/) or n8n running via Docker on port `5678`
- A [Groq API key](https://console.groq.com) (free)

---

### Step 1 (Start the Database)

Place `docker-compose.yml` in a folder and run:

```bash
docker-compose up -d
```

This starts three containers:
- **PostgreSQL** on port `5432`
- **pgAdmin** on port `5050`
- **PostgREST** on port `3001`

Verify all containers are healthy:
```bash
docker ps
```

---

### Step 2 (Create the Properties Table)

1. Open pgAdmin at **http://localhost:5050**
2. Login with `admin@admin.com` / `admin`
3. Register a new server:
   - **Host:** `db`
   - **Port:** `5432`
   - **Username:** `postgres`
   - **Password:** `property123`
4. Go to **Tools → Query Tool**
5. Paste the contents of `sample_properties_data.sql` and press **F5**
6. You should see `INSERT 0 29` confirming all seed data is loaded

---

### Step 3 (Import the n8n Workflow)

1. Open n8n at **http://localhost:5678**
2. Click **"+"** → **"Import from file"**
3. Select `AI_Property_Assistant_n8n_Workflow.json`
4. The full workflow will appear on the canvas

---

### Step 4 (Configure Credentials)

#### Groq API (for AI nodes)
1. Go to **Settings → Credentials → New → Groq**
2. Paste your Groq API key from [console.groq.com](https://console.groq.com)
3. Assign it to the **AI Agent**, **AI Agent1**, and **AI Agent2** nodes
4. Set the model to `llama-3.3-70b-versatile` in each Groq Chat Model sub-node

#### PostgreSQL (for DB query node)
1. Go to **Settings → Credentials → New → Postgres**
2. Fill in:

| Field | Value |
|---|---|
| Host | `host.docker.internal` |
| Port | `5432` |
| Database | `postgres` |
| Username | `postgres` |
| Password | `property123` |
| SSL | Disabled |

3. Assign to the **Query Supabase DB** node

---

### Step 5 (Activate & Test)

Click the **Activate** toggle in n8n, then test with the 5-step conversation scenario below.

---

## 🧪 Test Scenario "The Fragmented Lead"

Run these curl commands **in order** to validate the full workflow:

```bash
# Step 1 — Property type only (should ask for more info)
curl -X POST "http://localhost:5678/webhook/property-chat" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"I'm looking for an Apartment.\"}"

# Step 2 — Add city (should trigger DB search)
curl -X POST "http://localhost:5678/webhook/property-chat" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"I want to live in New York.\"}"

# Step 3 — Weather query (must NOT lose Apartment preference)
curl -X POST "http://localhost:5678/webhook/property-chat" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"Actually, what is the weather like there today?\"}"

# Step 4 — Add budget (should use CACHE, not re-query DB)
curl -X POST "http://localhost:5678/webhook/property-chat" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"My budget is between $2000 and $4000.\"}"

# Step 5 — Change property type (must trigger NEW DB search)
curl -X POST "http://localhost:5678/webhook/property-chat" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"Show me Studios instead.\"}"
```

> **Note:** Use `webhook-test` instead of `webhook` when testing inside the n8n editor.

---

## ✅ Validation Checkpoints

| Checkpoint | What to Verify |
|---|---|
| **State Persistence** | After Step 4, `city: "New York"` is still in state |
| **Property Type Enforcement** | Bot asks for clarification if `property_type` is missing |
| **Cache Efficiency** | Step 4 does NOT hit the database again (check n8n execution log) |
| **Tool Accuracy** | "warm apartment" → Property Search / "is it warm outside?" → Weather API |

---

## 🔄 Workflow Architecture

```
Webhook Trigger
  └── Load Static Data & State
        └── AI Agent (Groq) — extracts entities, detects intent
              └── Parse AI & Update Static State
                    ├── [WEATHER] → Prep City → Geocode → Fetch Weather → AI Agent1 → Format Response
                    └── [PROPERTY] → Ready to Search?
                                        ├── NO  → Ask for More Info
                                        └── YES → Cache Check
                                                    ├── HIT  → Filter by Price → Merge Results
                                                    └── MISS → Build Query → PostgreSQL → Store Cache → Merge Results
                                                                └── AI Agent2 → Format Property Response
                    └── Final Response Formatter → Webhook Response
```

---

## 🗃️ State JSON Structure

The conversation state is persisted across messages using `getWorkflowStaticData`:

```json
{
  "conversationState": {
    "property_type": "Apartment",
    "min_price": 2000,
    "max_price": 4000,
    "city": "New York",
    "state": "NY",
    "availability": true,
    "bedrooms": null
  },
  "cityCache": {
    "new_york__apartment": {
      "results": [...],
      "timestamp": 1700000000000
    }
  }
}
```

Cache TTL is **5 minutes**. Results are keyed by `city + property_type`.

---

## 🌤️ Weather API

Uses the completely free [Open-Meteo API](https://open-meteo.com); no API key required.

- Geocoding: `https://geocoding-api.open-meteo.com/v1/search`
- Weather: `https://api.open-meteo.com/v1/forecast`

---

## 📄 License

This project was built for educational/internship purposes.

---

## 🙌 Acknowledgements

- [n8n](https://n8n.io); workflow automation platform
- [Groq](https://groq.com); ultra-fast LLM inference
- [Open-Meteo](https://open-meteo.com); free weather API
- [pgAdmin](https://www.pgadmin.org); PostgreSQL management tool
