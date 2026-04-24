<<<<<<< HEAD

# 🍽️ Complete Restaurant Management AI Agent

A state-of-the-art, AI-powered restaurant management system built with **n8n**, **Supabase**, and **LangChain**. This system provides a seamless experience for both customers and restaurant administrators through a sophisticated Telegram interface.

![Project Preview](assets/Screenshot%202026-04-24%20065955.png)

## 🚀 Overview

This project transforms a traditional restaurant workflow into a fully automated, AI-driven ecosystem. It leverages an AI Agent to handle customer inquiries, process orders, and manage loyalty points, all while providing real-time analytics and an admin control panel.

## ✨ Key Features

### 👤 Customer Experience

- **🤖 Smart AI Assistant**: Order food, ask about ingredients, or check prices using natural language. Powered by a RAG system using `MENU.pdf` and `Restaurant Info.pdf`.
- **📋 Interactive Menu**: Dynamic menu browsing with categories, images, and "Add to Cart" functionality.
- **📦 Order Tracking**: Real-time status updates from "Pending" to "Delivered".
- **💎 Loyalty Program**: Earn points with every purchase and redeem them for rewards.
- **📍 Branch Locator**: Find the nearest branch with location details.
- **⭐ Feedback System**: Rate meals and service directly through the bot.

### 👨‍💼 Admin & Management

- **🎛️ Admin Control Panel**: Manage the entire restaurant from Telegram.
- **📊 Real-time Analytics**: Daily reports on revenue, top-selling items, and customer retention.
- **🛠️ Menu Management**: Update items, prices, and availability on the fly.
- **🚗 Delivery Management**: Assign drivers and track delivery times.
- **🛡️ Secure Database**: Robust Supabase schema with Row Level Security (RLS).

## 🛠️ Tech Stack

- **Automation**: [n8n](https://n8n.io/)
- **Database**: [Supabase](https://supabase.com/) (PostgreSQL + Vector + pg_trgm)
- **AI Engine**: [LangChain](https://js.langchain.com/) with [OpenRouter](https://openrouter.ai/) (GPT-4/GPT-3.5)
- **Interface**: [Telegram Bot API](https://core.telegram.org/bots)
- **Secondary Storage**: Google Sheets (for backup order logging)

## 📁 Project Structure

```text
├── MENU.pdf                                        # Source Menu for AI Knowledge Base
├── Restaurant Info.pdf                             # Restaurant details for AI Knowledge Base
├── 🍽️ Complete Restaurant Management System.json  # n8n Workflow Export
├── Supabase_Database_Schema.sql                    # Full PostgreSQL Schema
├── assets/                                         # Project Media & Screenshots
└── README.md                                       # Documentation
```

## ⚙️ Setup & Installation

### 1. Database Setup (Supabase)

1. Create a new project on [Supabase](https://app.supabase.com/).
2. Open the **SQL Editor**.
3. Copy the contents of `Supabase_Database_Schema.sql` and run it. This will create all tables, indexes, triggers, and sample data.

### 2. n8n Workflow Import

1. Open your n8n instance.
2. Click **Add Workflow** > **Import from File**.
3. Select `🍽️ Complete Restaurant Management System.json`.
4. Configure the following credentials:
   - **Telegram API**: Your Bot Token from [@BotFather](https://t.me/botfather).
   - **Supabase API**: Your project URL and Service Role Key.
   - **OpenRouter API**: Your API key for LLM access.
   - **Google Sheets**: OAuth2 credentials if using the backup logging feature.

### 3. Environment Variables

Ensure the following variables are set in your n8n environment or via the **Set** nodes:

- `ADMIN_TELEGRAM_ID`: Your Telegram ID (to access the Admin Panel).

## 📊 Database Highlights

The system uses a sophisticated relational schema:

- **`users`**: Tracks loyalty points, preferences, and order history.
- **`menu_items`**: Rich metadata including calories, allergens, and preparation time.
- **`orders`**: Complex state management for the entire order lifecycle.
- **`daily_stats`**: Automatically aggregated analytics for business intelligence.

## 🤝 Contributing

Contributions are welcome! If you'd like to improve the AI prompts, add new features, or optimize the workflow, feel free to fork the repo and submit a PR.

## 📄 License

This project is licensed under the MIT License.

---

*Developed with ❤️ for the Restaurant Industry.*
================================================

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

| Component              | Technology                            | Role                               |
| ---------------------- | ------------------------------------- | ---------------------------------- |
| **Orchestrator** | [n8n](https://n8n.io)                    | Core logic and automation          |
| **Database**     | [Supabase](https://supabase.com)         | PostgreSQL storage & Vector Search |
| **LLM Engine**   | [OpenRouter](https://openrouter.ai)      | Intent analysis and human response |
| **Interface**    | [Telegram](https://telegram.org)         | Customer & Admin touchpoints       |
| **KB Storage**   | [Google Drive](https://google.com/drive) | PDF/Word menu and FAQ sync         |

---

## 🚀 Installation Strategy

1. **SQL Schema**: Import `Supabase_Database_Schema.sql` into Supabase.
2. **Workflow Import**: Load `Enhanced_Restaurant_System.json` into n8n.
3. **Environment**: Configure `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `ADMIN_ID`.
4. **Knowledge Base**: Drop your menu PDF into Google Drive to populate the AI's "Brain".
