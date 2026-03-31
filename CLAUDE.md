# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

RoleSync Go is a MySQL database table exporter written in Go. It creates transactional snapshots of specified tables with DELETE+INSERT patterns for easy synchronization, tracks row count changes between exports, and generates comparison reports.

## Build & Run Commands

```bash
# Build native binary
go build -o rolebak .

# Run with default config (wms.ini)
./rolebak

# Run with specific config
./rolebak --conf shipla.ini
./rolebak -c shipla       # .ini suffix auto-added

# Docker
docker compose up --build
```

## Architecture

**Single-file CLI application** (`main.go`, ~246 lines):

- **Config loading**: INI files with `[database]` and `[export]` sections
- **Row counting**: Direct SQL queries to track table sizes
- **Export**: Shells out to `mysqldump` with transaction wrapping
- **History tracking**: JSON files in `dump/.history_{dbname}.json` for delta comparison

**Export flow**:
1. Parse INI config for DB credentials and table list
2. Query current row counts via SQL
3. Load previous counts from history JSON
4. Generate SQL file with: `SET FOREIGN_KEY_CHECKS=0` → `START TRANSACTION` → `DELETE FROM` each table → mysqldump output → `COMMIT`
5. Print comparison report showing deltas
6. Save counts for next run

**Key functions in main.go**:
- `exportWithTransaction()` - Core export with temp MySQL auth file
- `getCurrentCounts()` - SQL COUNT(*) queries
- `loadConfig()` / `loadHistory()` / `saveHistory()` - Persistence

## Configuration

INI file structure:
```ini
[database]
host = 192.168.5.60
port = 3306
user = root
pass = root
db   = wms_common

[export]
tables = table1,table2,table3
mode = 2
```

## Dependencies

- `github.com/go-sql-driver/mysql` - MySQL driver
- `gopkg.in/ini.v1` - INI file parsing
- External: `mysqldump` must be available in PATH

## Output

Files are written to `./dump/`:
- `dump_{dbname}_{timestamp}.sql` - SQL export with DELETE+INSERT
- `.history_{dbname}.json` - Row counts for delta tracking
