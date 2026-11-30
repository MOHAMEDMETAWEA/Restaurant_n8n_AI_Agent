# 🍽️ Complete Restaurant Management AI Agent

An AI-powered restaurant management system built with **n8n**, **Supabase**, and **LangChain**. This system provides a seamless experience for both customers and restaurant administrators through a sophisticated Telegram interface.

![Project Preview](assets/Screenshot%202026-04-24%20065955.png)

## 🌟 Executive Summary

This system goes beyond a chatbot: it covers ordering, order tracking and admin reporting for a restaurant. Status: working prototype; no live restaurant deployment is documented. From the moment a customer opens Telegram to the second their food is delivered, every step is optimized, tracked, and stored in a high-performance cloud database.

> [!IMPORTANT]
> **Goal**: Eliminate high commission fees from 3rd party delivery apps. Own your customer data and manage your business autonomously with a professional, automated solution.

---

## ✨ Key Features

### 👤 Customer Experience
- **🤖 Smart AI Assistant**: Natural language ordering and FAQ support powered by a RAG system using `MENU.pdf` and `Restaurant Info.pdf`.
- **📋 Interactive Menu**: Dynamic menu browsing with categories, images, and one-click "Add to Cart".
- **📦 7-Stage Order Tracking**: Real-time notifications for `Confirmed`, `Preparing`, `Ready`, `Delivering`, and more.
- **💎 Loyalty & Growth**: Automated points system and promo code management (e.g., `SAVE20`, `FREEDEL`).
- **📍 Branch Locator**: GPS-integrated branch info and delivery zone validation.
- **⭐ Feedback System**: Integrated review and rating system for continuous improvement.

### 👨‍💼 Admin & Management
- **🎛️ Admin Control Panel**: Full management suite accessible directly via Telegram `/admin`.
- **📊 Auto-Reporting**: Receive daily sales performance, top-selling items, and revenue analytics on your mobile.
- **🛠️ Menu Management**: Update items, prices, and availability instantly via Supabase.
- **🛡️ Secure Architecture**: Robust schema with Row Level Security (RLS) to protect customer data.

---

## 🛠️ Technology Stack (100% Free Tier Compatible)

| Component | Technology | Role |
| :--- | :--- | :--- |
| **Orchestrator** | [n8n](https://n8n.io) | Core logic, API routing, and automation |
| **Database** | [Supabase](https://supabase.com) | PostgreSQL storage, Vector Search (RAG), and Auth |
| **LLM Engine** | [OpenRouter](https://openrouter.ai) | Intent analysis and human-like interaction |
| **Interface** | [Telegram Bot](https://telegram.org) | Primary Customer & Admin touchpoint |
| **KB Storage** | [Google Drive](https://google.com/drive) | PDF/Doc synchronization for AI Knowledge Base |

---

## 📁 Project Structure

```text
├── MENU.pdf                                        # Source Menu for AI Knowledge Base
├── Restaurant Info.pdf                             # Restaurant details for AI Knowledge Base
├── 🍽️ Complete Restaurant Management System.json  # n8n Workflow Export
├── Supabase_Database_Schema.sql                    # Full PostgreSQL Schema
├── assets/                                         # Project Media & Screenshots
└── README.md                                       # Documentation
```

---

## ⚙️ Setup & Installation

### 1. Database Setup (Supabase)
1. Create a new project on [Supabase](https://app.supabase.com/).
2. Open the **SQL Editor**.
3. Run the contents of `Supabase_Database_Schema.sql`. This initializes tables, indexes, triggers, and sample data.

### 2. n8n Workflow Import
1. Open your n8n instance and create a new workflow.
2. **Import** the `🍽️ Complete Restaurant Management System.json` file.
3. Configure your Credentials:
   - **Telegram API**: Bot Token from [@BotFather](https://t.me/botfather).
   - **Supabase API**: Your Project URL and Service Role Key.
   - **OpenRouter API**: Your API key (select models like GPT-4o or Claude 3).
   - **Google Drive**: OAuth2 credentials to sync your `MENU.pdf`.

### 3. Environment Configuration
Ensure the following variables are set within your n8n environment or **Set** nodes:
- `ADMIN_TELEGRAM_ID`: Your Telegram ID (to authorize the Admin Panel).

---

## 📊 Database Architecture

The system leverages a sophisticated relational schema designed for scale:
- **`users`**: Manages loyalty tiers, total spend, and contact preferences.
- **`menu_items`**: Rich metadata including allergens and preparation times.
- **`orders`**: Complex state machine for the entire order lifecycle.
- **`daily_stats`**: Automatically aggregated business intelligence for the admin.

---

## 📄 License

This project is licensed under the MIT License.

---
*Developed with ❤️ for the Restaurant Industry.*
