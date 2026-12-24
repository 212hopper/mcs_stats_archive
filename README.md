# MCS Stats Archive

Automated hourly archival system for MCS channel monitoring statistics.

Writes to the **TAG** SQL Server user database (`TAG.dbo`), login `tag_sql`. Do not use `master`. Do not use `sa`.

## Database

| Setting | Value |
| --- | --- |
| Host | `10.30.34.1,30001` (comma before port) |
| Database | `TAG` |
| Login | `tag_sql` |
| Password | `SQL_PASSWORD` env var (Portainer / local `.env`, not in git) |
| Encrypt | `Encrypt=yes;TrustServerCertificate=yes` |

Tables live in `TAG.dbo`:

- `mcs_stats_ChannelSnapshots` - Main fact table with channel info
- `mcs_stats_ReceiverInfo` - Stream receiver details
- `mcs_stats_NetworkInfo` - Network connection details
- `mcs_stats_VideoComponents` - Video stream parameters
- `mcs_stats_AudioComponents` - Audio stream parameters (includes Dolby-E support)
- `mcs_stats_OtherComponents` - PAT, PMT, SDT, etc.
- `mcs_stats_FormatChangeLog` - Change detection audit log
- `vw_mcs_stats_ChannelSummary` - PowerBI summary view

Named PKs, FKs, and IDENTITY IDs are preserved.

## Setup Instructions

### 1. Create Database Tables (fresh TAG only)

These objects already exist on dest TAG. Re-run only on a new empty TAG database, connected as `tag_sql`:

```sql
-- Create all tables in TAG.dbo
create_tables.sql

-- Create PowerBI view
create_view.sql
```

### 2. Deploy to Portainer

1. Push this repo to your Git repository
2. In Portainer, create a new stack from Git
3. Set environment variables (cut over from the old master dump):

| Variable | Example |
| --- | --- |
| `MCS_IP_PRIMARY` | MCS primary IP |
| `MCS_IP_SECONDARY` | MCS secondary IP |
| `MCS_PORT` | `443` |
| `MCS_USERNAME` | MCS user |
| `MCS_PASSWORD` | MCS password |
| `SQL_SERVER` | `10.30.34.1,30001` |
| `SQL_DATABASE` | `TAG` |
| `SQL_USERNAME` | `tag_sql` |
| `SQL_PASSWORD` | from secrets / `.env` |
| `POLL_INTERVAL` | `3600` |
| `RETENTION_DAYS` | `30` |

Do **not** set `SQL_DATABASE=master`, `SQL_USERNAME=sa`, or the old host `10.145.148.30`. The process refuses system databases and `sa`.

See `.env.example` for a local compose template.

### 3. Monitor

The container will:

- Poll MCS API at configured interval
- Store complete channel snapshots in `TAG.dbo`
- Log progress to container logs
- Auto-restart on failure

## Maintenance Scripts

### Clear All Data
```sql
clear_all_data.sql
```
⚠️ **WARNING**: Deletes all historical data in TAG and resets identity counters. Run against TAG only.

## Features

✅ Continuous polling service (runs forever)
✅ Primary/secondary MCS server failover
✅ Token caching and auto-refresh
✅ Dolby-E audio support (AES3 with Dolby-E codec)
✅ Cascade deletes (removing snapshot removes all related data)
✅ PowerBI-optimized summary view
✅ Change detection audit logging table

## PowerBI Integration

Use `TAG.dbo.vw_mcs_stats_ChannelSummary` as your main data source for dashboards.

Relationship model:
```
ChannelSnapshots (1) → (∞) ReceiverInfo → (∞) NetworkInfo
ChannelSnapshots (1) → (∞) VideoComponents
ChannelSnapshots (1) → (∞) AudioComponents
ChannelSnapshots (1) → (∞) OtherComponents
```

## Logs

View logs in Portainer:

- Shows each poll cycle
- Lists channels archived
- Reports errors (continues on next cycle)
- Displays next poll time
