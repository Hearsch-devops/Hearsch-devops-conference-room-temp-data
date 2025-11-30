#!/bin/bash

# --- Configuration ---
API_URL="http://192.168.48.153:30500/api/bookings"
ID_RANGE_START=1
ID_RANGE_END=50 # We will attempt to delete IDs from 1 up to 50

echo "🚀 Starting brute-force deletion of IDs $ID_RANGE_START through $ID_RANGE_END at $API_URL"
echo "------------------------------------------------------"

SUCCESS_COUNT=0
TOTAL_ATTEMPTS=0

for ID in $(seq $ID_RANGE_START $ID_RANGE_END); do
    TOTAL_ATTEMPTS=$((TOTAL_ATTEMPTS + 1))
    
    DELETE_URL="$API_URL/$ID"
    
    # Send DELETE request
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE "$DELETE_URL")
    
    # Check for successful deletion (any 2xx status code)
    if [ "$RESPONSE" -ge 200 ] && [ "$RESPONSE" -lt 300 ]; then
        echo "✅ SUCCESS: Deleted booking ID: $ID (HTTP $RESPONSE)"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    elif [ "$RESPONSE" -eq 404 ]; then
        # This is expected for IDs that don't exist
        echo "   Skipped ID: $ID (Not Found/HTTP 404)"
    else
        # Log any other unexpected failures
        echo "❌ FAILURE: ID $ID returned unexpected status code: $RESPONSE"
    fi
done

echo "------------------------------------------------------"
echo "Deletion Summary: Total Attempts=$TOTAL_ATTEMPTS"
echo "Successful Deletions: $SUCCESS_COUNT"
echo "🎉 Clean-up attempt complete. Please verify the database."

