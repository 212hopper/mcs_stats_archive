-- ============================================================================
-- Clear All Data from MCS Stats Archive Tables
-- Target: TAG.dbo. Do NOT run against master.
-- WARNING: This will delete ALL historical data in TAG!
-- ============================================================================

USE [TAG];
GO

IF DB_NAME() <> N'TAG'
BEGIN
    RAISERROR(N'This script must run in TAG. Do not modify master.', 16, 1);
    RETURN;
END
GO

-- Delete all data (foreign keys will cascade)
DELETE FROM dbo.mcs_stats_ChannelSnapshots;

-- Reset identity seeds to start from 1 again
DBCC CHECKIDENT ('dbo.mcs_stats_ChannelSnapshots', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_ReceiverInfo', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_NetworkInfo', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_VideoComponents', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_AudioComponents', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_OtherComponents', RESEED, 0);
DBCC CHECKIDENT ('dbo.mcs_stats_FormatChangeLog', RESEED, 0);

-- Verify all tables are empty
SELECT 'mcs_stats_ChannelSnapshots' AS TableName, COUNT(*) AS [RowCount] FROM dbo.mcs_stats_ChannelSnapshots
UNION ALL
SELECT 'mcs_stats_ReceiverInfo', COUNT(*) FROM dbo.mcs_stats_ReceiverInfo
UNION ALL
SELECT 'mcs_stats_NetworkInfo', COUNT(*) FROM dbo.mcs_stats_NetworkInfo
UNION ALL
SELECT 'mcs_stats_VideoComponents', COUNT(*) FROM dbo.mcs_stats_VideoComponents
UNION ALL
SELECT 'mcs_stats_AudioComponents', COUNT(*) FROM dbo.mcs_stats_AudioComponents
UNION ALL
SELECT 'mcs_stats_OtherComponents', COUNT(*) FROM dbo.mcs_stats_OtherComponents
UNION ALL
SELECT 'mcs_stats_FormatChangeLog', COUNT(*) FROM dbo.mcs_stats_FormatChangeLog;

-- Success message
-- All TAG.dbo tables cleared and identity seeds reset to start fresh
