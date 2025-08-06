#!/bin/bash

# Convert time input to seconds
parse_duration() {
    local input="$1"
    local total=0

    [[ $input =~ ([0-9]+)[[:space:]]*h ]] && total=$((total + ${BASH_REMATCH[1]} * 3600))
    [[ $input =~ ([0-9]+)[[:space:]]*m ]] && total=$((total + ${BASH_REMATCH[1]} * 60))
    [[ $input =~ ([0-9]+)[[:space:]]*s ]] && total=$((total + ${BASH_REMATCH[1]}))

    if [ $total -eq 0 ]; then
        if [[ $input =~ ^[0-9]+$ ]]; then
            total=$((input * 60))
        else
            echo "❌ Invalid time format."
            exit 1
        fi
    fi

    echo $total
}

# Welcome
echo "🕒 Welcome to the Smart Timer"

# Ask for time
read -p "⏱️  Enter time (e.g., 25m, 1h 15m, 45s): " TIME_INPUT
DURATION=$(parse_duration "$TIME_INPUT")

# Ask for message
read -p "📛 What should the timer say when done? " TIMER_NAME
TIMER_NAME=${TIMER_NAME:-"Your timer is complete"}

# Notify start
DURATION_STR=$(printf "%02d:%02d:%02d" $((DURATION/3600)) $(((DURATION%3600)/60)) $((DURATION%60)))
notify-send "⏳ Timer Started" "$TIMER_NAME will be ready in $DURATION_STR"
echo "⏳ Timer started for $DURATION_STR..."

# Show real progress bar with whiptail
(
  for ((i = 0; i <= DURATION; i++)); do
    PERCENT=$(( i * 100 / DURATION ))
    echo $PERCENT
    sleep 1
  done
) | whiptail --gauge "Timer: $TIMER_NAME" 8 50 0

# Completion
spd-say "$TIMER_NAME"
notify-send "✅ Timer Complete" "$TIMER_NAME"
echo "✅ Done! $TIMER_NAME"

# Ask to repeat
read -p "🔁 Would you like to set another timer? (y/n): " AGAIN
if [[ "$AGAIN" =~ ^[Yy]$ ]]; then
  exec "$0"
else
  echo "👋 Done. Take care!"
fi

