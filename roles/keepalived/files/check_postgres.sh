#!/bin/bash
# Health check script for Keepalived
# Returns 0 (success) if this node is the PostgreSQL PRIMARY
# Returns 1 (failure) if this node is in recovery (replica) or PG is down

result=$(psql -U postgres -tAc "SELECT pg_is_in_recovery();" 2>/dev/null)

if [ "$result" = "f" ]; then
  # pg_is_in_recovery() = false means this IS the primary
  exit 0
else
  # Either in recovery or psql failed
  exit 1
fi
