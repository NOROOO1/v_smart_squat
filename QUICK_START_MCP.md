# 🚀 Quick Start Guide - Supabase MCP

## ⚡ 3-Step Setup

### Step 1: Restart VS Code ✓
**Close and reopen VS Code** to activate the MCP server.

### Step 2: Execute SQL Migration
Open Supabase SQL Editor and run `supabase_migration.sql`:
👉 https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql

### Step 3: Start Developing!
Your database is ready. Test with:
```bash
flutter run
```

---

## 💡 What is MCP?

**Model Context Protocol (MCP)** allows AI assistants to interact directly with your Supabase database.

### What You Can Do:
- ✅ Ask AI to create/modify tables
- ✅ Query your database in natural language
- ✅ Get instant schema information
- ✅ Automate database operations

---

## 🎯 Example Commands (After Restart)

Try asking the AI assistant:

```
"Show me all tables in my Supabase database"
```

```
"Execute the supabase_migration.sql file"
```

```
"Create a new table called 'workout_sessions' with columns: 
id, user_id, date, duration, reps, sets"
```

```
"What's the structure of the profiles table?"
```

```
"Add a column 'avatar_url' to the profiles table"
```

```
"Show me the first 5 rows from the profiles table"
```

---

## 📋 Configuration Files Created

1. **`.vscode/mcp.json`** - Project-level MCP config
2. **`cline_mcp_settings.json`** - Global Cline config
3. **`supabase_migration.sql`** - Database schema (ready to execute)

---

## 🔗 Quick Links

- **SQL Editor**: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql
- **Table Editor**: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/editor
- **Project Dashboard**: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz

---

## ⚠️ Important Notes

1. **Restart Required**: MCP only works after restarting VS Code
2. **SQL Migration**: Must be executed manually in Supabase dashboard (first time)
3. **Authentication**: Your Flutter app uses the anon key (already configured)

---

## 🆘 Need Help?

See the complete guide: `MCP_SUPABASE_SETUP_COMPLETE.md`
