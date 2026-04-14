<p align="center">
  <img src="./assets/conceptual_workflow.png" width="100%" alt="Restaurant AI System Banner">
</p>

<h1 align="center">🍽️ Comprehensive AI Restaurant System</h1>

<p align="center">
  <strong>An all-in-one AI ecosystem for modern restaurant management</strong><br>
  Managed Orders | Vector Knowledge Base | Automated Reports | 100% FREE
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Production--Ready-brightgreen?style=for-the-badge" alt="Status">
  <img src="https://img.shields.io/badge/Platform-Telegram-blue?style=for-the-badge" alt="Platform">
  <img src="https://img.shields.io/badge/Database-Supabase-orange?style=for-the-badge" alt="Database">
  <img src="https://img.shields.io/badge/AI-OpenRouter-purple?style=for-the-badge" alt="AI">
</p>

---

## 🌟 Executive Summary

This system isn't just a chatbot; it's a complete **Digital Infrastructure** for restaurants. From the moment a customer opens Telegram to the second their food is delivered, every step is optimized, tracked, and stored in a high-performance cloud database.

> [!IMPORTANT]
> **Built for Profit**: Eliminate subscription fees from 3rd party delivery apps. Own your customer data and manage your business autonomously.

---

## 🏗️ System Visualizations

### 🎨 Conceptual Overview
The AI Router acts as the "Brain", intelligently switching between human-like conversation (FAQ) and structured transaction management (Ordering).

![Conceptual Workflow](./assets/conceptual_workflow.png)

### ⚙️ Production Workflow (n8n Deep Dive)
The underlying n8n logic manages massive data flows across Supabase, Telegram, and Google Drive. It includes automated health checks and background reporting services.

![n8n Workflow Snapshot](./assets/n8n_workflow.png)

---

## 🔥 Power Features

### 1. 🤖 Intelligent AI Router
Using **Semantic Intent Analysis**, the system knows if a customer wants to:
- **Order Food** (Routes to the Menu/Cart Logic)
- **Ask a Question** (Routes to the Vector Knowledge Base)
- **Check Status** (Routes to Order Tracking)

### 2. 🛒 Dynamic Ordering Engine
- **Visual Menu**: Direct listing from Supabase with photos and prices.
- **Smart Cart**: Users can modify quantities, add special instructions, and apply promo codes.
- **7-Stage Tracking**: Real-time notifications for `Confirmed`, `Preparing`, `Ready`, `Delivering`, and etc.

### 3. 💎 Growth & Loyalty
- **Automated Points**: Reward repeat customers automatically.
- **Promo Management**: Create `SAVE20` or `FREEDEL` coupons with custom expiration dates and usage limits.

### 4. 📊 Admin & Analytics
- **Live Admin Control**: Change order status or cancel orders via `/admin` panel.
- **Auto-Reporting**: Receive daily sales performance summaries directly on your mobile device.

---

## 🛠️ Technology Stack (100% Free Tier)

| Component | Technology | Role |
|---|---|---|
| **Orchestrator** | [n8n](https://n8n.io) | Core logic and automation |
| **Database** | [Supabase](https://supabase.com) | PostgreSQL storage & Vector Search |
| **LLM Engine** | [OpenRouter](https://openrouter.ai) | Intent analysis and human response |
| **Interface** | [Telegram](https://telegram.org) | Customer & Admin touchpoints |
| **KB Storage** | [Google Drive](https://google.com/drive) | PDF/Word menu and FAQ sync |

---

## 🚀 Installation Strategy

1. **SQL Schema**: Import `Supabase_Database_Schema.sql` into Supabase.
2. **Workflow Import**: Load `Enhanced_Restaurant_System.json` into n8n.
3. **Environment**: Configure `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `ADMIN_ID`.
4. **Knowledge Base**: Drop your menu PDF into Google Drive to populate the AI's "Brain".

---

<p align="center">
  <strong>Revolutionizing the Dining Experience with AI</strong><br>
  <em>Open Source | High Performance | Zero Cost</em>
</p>
