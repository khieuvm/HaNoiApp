#!/bin/zsh
# Stop all HaNoiApp services

echo "🛑 Stopping HaNoiApp services..."

# Kill backend (port 3001)
PIDS_3001=$(lsof -ti:3001 2>/dev/null)
if [ -n "$PIDS_3001" ]; then
  echo "$PIDS_3001" | xargs kill -9 2>/dev/null
  echo "✓ Backend (port 3001) stopped"
else
  echo "- Backend not running"
fi

# Kill admin (port 3000)
PIDS_3000=$(lsof -ti:3000 2>/dev/null)
if [ -n "$PIDS_3000" ]; then
  echo "$PIDS_3000" | xargs kill -9 2>/dev/null
  echo "✓ Admin (port 3000) stopped"
else
  echo "- Admin not running"
fi

# Kill Flutter (dart processes for this project)
FLUTTER_PIDS=$(pgrep -f "flutter_tools.*run" 2>/dev/null)
if [ -n "$FLUTTER_PIDS" ]; then
  echo "$FLUTTER_PIDS" | xargs kill -9 2>/dev/null
  echo "✓ Flutter stopped"
else
  echo "- Flutter not running"
fi

echo ""
echo "✅ All services stopped."
