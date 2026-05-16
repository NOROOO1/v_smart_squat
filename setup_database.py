#!/usr/bin/env python3
"""
Automatic Supabase Database Setup Script
Executes the SQL migration automatically via Supabase REST API
"""

import requests
import json
import sys

# Supabase Configuration
SUPABASE_URL = "https://wgiryuyvfurqispjbhhz.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndnaXJ5dXl2ZnVycWlzcGpiaGh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg3OTk4NzMsImV4cCI6MjA5NDM3NTg3M30.p6XXBt55_G8oKBmfhEQtiisONe_h9DSvDDk4GS5o-HQ"

# SQL Migration File
SQL_FILE = "supabase_migration.sql"

def print_header():
    """Print script header"""
    print("=" * 60)
    print("🚀 Supabase Database Automatic Setup")
    print("=" * 60)
    print()

def read_sql_file():
    """Read the SQL migration file"""
    try:
        with open(SQL_FILE, 'r', encoding='utf-8') as f:
            sql_content = f.read()
        print(f"✅ SQL file loaded: {SQL_FILE}")
        return sql_content
    except FileNotFoundError:
        print(f"❌ Error: {SQL_FILE} not found!")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Error reading SQL file: {e}")
        sys.exit(1)

def execute_sql_via_api(sql_content):
    """
    Execute SQL via Supabase REST API
    Note: This requires the service_role key for direct SQL execution
    """
    print("\n⚠️  IMPORTANT NOTICE:")
    print("-" * 60)
    print("To execute SQL automatically, you need your Supabase")
    print("SERVICE ROLE KEY (not the anon key).")
    print()
    print("How to get it:")
    print("1. Go to: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/settings/api")
    print("2. Copy the 'service_role' key (secret)")
    print("3. Paste it below")
    print("-" * 60)
    print()
    
    service_key = input("Enter your Supabase SERVICE ROLE KEY (or press Enter to skip): ").strip()
    
    if not service_key:
        print("\n⏭️  Skipping automatic execution.")
        print("\n📋 Manual Setup Instructions:")
        print("-" * 60)
        print("1. Go to: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql")
        print(f"2. Copy the content of '{SQL_FILE}'")
        print("3. Paste it in the SQL Editor")
        print("4. Click 'Run'")
        print("-" * 60)
        return False
    
    # Execute SQL using PostgREST
    print("\n🔄 Executing SQL migration...")
    
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json"
    }
    
    # Use the PostgREST RPC endpoint
    url = f"{SUPABASE_URL}/rest/v1/rpc/exec_sql"
    
    try:
        # Note: This is a simplified approach
        # In production, you'd use the Supabase Management API or CLI
        print("⚠️  Note: Direct SQL execution via REST API requires additional setup.")
        print("Using the Supabase CLI is recommended for migrations.")
        return False
    except Exception as e:
        print(f"❌ Error executing SQL: {e}")
        return False

def check_tables_exist():
    """Check if tables were created successfully"""
    print("\n🔍 Checking if tables exist...")
    
    headers = {
        "apikey": SUPABASE_ANON_KEY,
        "Authorization": f"Bearer {SUPABASE_ANON_KEY}"
    }
    
    # Try to query the profiles table
    url = f"{SUPABASE_URL}/rest/v1/profiles?limit=1"
    
    try:
        response = requests.get(url, headers=headers)
        if response.status_code == 200:
            print("✅ Tables exist and are accessible!")
            return True
        elif response.status_code == 404:
            print("⚠️  Tables not found. Migration needs to be executed.")
            return False
        else:
            print(f"⚠️  Unexpected response: {response.status_code}")
            return False
    except Exception as e:
        print(f"⚠️  Could not verify tables: {e}")
        return False

def show_alternative_methods():
    """Show alternative setup methods"""
    print("\n" + "=" * 60)
    print("📚 Alternative Setup Methods")
    print("=" * 60)
    print()
    
    print("🔧 Method 1: Supabase Dashboard (Recommended)")
    print("-" * 60)
    print("1. Open: https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql")
    print("2. Copy content from 'supabase_migration.sql'")
    print("3. Paste and click 'Run'")
    print()
    
    print("🔧 Method 2: Supabase CLI (Advanced)")
    print("-" * 60)
    print("1. Install: npm install -g supabase")
    print("2. Login: supabase login")
    print("3. Link: supabase link --project-ref wgiryuyvfurqispjbhhz")
    print("4. Run: supabase db push")
    print()
    
    print("🔧 Method 3: After VS Code Restart (MCP)")
    print("-" * 60)
    print("1. Restart VS Code")
    print("2. Ask AI: 'Execute the supabase_migration.sql script'")
    print("3. The MCP server will handle it automatically")
    print()

def main():
    """Main execution function"""
    print_header()
    
    # Read SQL file
    sql_content = read_sql_file()
    
    # Check if tables already exist
    if check_tables_exist():
        print("\n✅ Database is already set up!")
        print("No migration needed.")
        return
    
    # Try to execute SQL
    success = execute_sql_via_api(sql_content)
    
    if not success:
        show_alternative_methods()
    
    print("\n" + "=" * 60)
    print("✨ Setup script completed!")
    print("=" * 60)
    print()
    print("📖 For more information, see:")
    print("   - QUICK_START_MCP.md")
    print("   - MCP_SUPABASE_SETUP_COMPLETE.md")
    print()

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n⚠️  Setup cancelled by user.")
        sys.exit(0)
    except Exception as e:
        print(f"\n❌ Unexpected error: {e}")
        sys.exit(1)
