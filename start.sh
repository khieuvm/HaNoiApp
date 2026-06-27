#!/bin/zsh
# Start all HaNoiApp services

cd "$(dirname "$0")"

echo "🚀 Starting HaNoiApp services..."

# 1. Backend (NestJS :3001)
echo "▶ Starting backend..."
cd backend && npm run start:dev &
BACKEND_PID=$!
cd ..

# 2. Admin (Next.js :3000)
echo "▶ Starting admin..."
cd admin && npm run dev -- -p 3000 &
ADMIN_PID=$!
cd ..

# 3. Flutter app
echo "▶ Starting Flutter app..."
cd mobile && flutter run -d C0F1AC5B-350C-4801-9B81-40EEFD47F5A6 &
FLUTTER_PID=$!
cd ..

echo ""
echo "✅ All services started!"
echo "   Backend  → http://localhost:3001  (PID: $BACKEND_PID)"
echo "   Admin    → http://localhost:3000  (PID: $ADMIN_PID)"
echo "   Flutter  → running on simulator   (PID: $FLUTTER_PID)"
echo ""
echo "Run ./stop.sh to stop all services."

wait
