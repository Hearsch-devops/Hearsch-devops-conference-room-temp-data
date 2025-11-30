#!/bin/bash

API_URL="http://192.168.48.153:30500/api/bookings"

ROOMS=("1" "2" "3")
ROOM_CAPACITY=(12 8 4)

NAMES=("Alice" "Bob" "Charlie" "David" "Eve" "Frank" "Grace" "Hannah" "Ivan" "Judy")
EMAILS=("alice@example.com" "bob@example.com" "charlie@example.com" "david@example.com" "eve@example.com" "frank@example.com" "grace@example.com" "hannah@example.com" "ivan@example.com" "judy@example.com")
DURATIONS=(30 60 90)

declare -A ROOM_TIMES  # Track used times per room to avoid overlaps

for i in {0..9}
do
    while true; do
        ROOM_INDEX=$((RANDOM % 3))
        ROOM_ID=${ROOMS[$ROOM_INDEX]}
        MAX_ATTENDEES=${ROOM_CAPACITY[$ROOM_INDEX]}
        ATTENDEES=$((1 + RANDOM % MAX_ATTENDEES))

        DATE=$(date -d "+$((RANDOM % 7)) days" +"%Y-%m-%d")
        HOUR=$((9 + RANDOM % 8))
        MINUTE=$((RANDOM % 2 * 30))
        TIME=$(printf "%02d:%02d" $HOUR $MINUTE)

        DURATION=${DURATIONS[$((RANDOM % 3))]}

        # Check for overlapping times
        KEY="$ROOM_ID-$DATE-$TIME"
        if [[ -z "${ROOM_TIMES[$KEY]}" ]]; then
            ROOM_TIMES[$KEY]=1
            break
        fi
    done

    NAME=${NAMES[$i]}
    EMAIL=${EMAILS[$i]}
    PURPOSE="Meeting about project $i"

    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST $API_URL \
        -H "Content-Type: application/json" \
        -d "{
            \"room_id\": $ROOM_ID,
            \"name\": \"$NAME\",
            \"email\": \"$EMAIL\",
            \"date\": \"$DATE\",
            \"time\": \"$TIME\",
            \"duration\": $DURATION,
            \"attendees\": $ATTENDEES,
            \"purpose\": \"$PURPOSE\"
        }")

    if [ "$RESPONSE" -eq 201 ] || [ "$RESPONSE" -eq 200 ]; then
        echo "✅ Booking $i created: $NAME in room $ROOM_ID on $DATE at $TIME for $DURATION minutes with $ATTENDEES attendees"
    else
        echo "❌ Booking $i FAILED: $NAME in room $ROOM_ID on $DATE at $TIME (HTTP $RESPONSE)"
    fi
done

