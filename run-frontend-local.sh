#!/bin/bash

# Script to run the frontend locally while backend runs in Docker

echo "🚀 Starting QoreBit Frontend Development Server..."
echo "📡 Backend API is running at: http://localhost:8000"
echo "🌐 Frontend will be available at: http://localhost:3000"
echo "🗄️  Database Admin (Adminer): http://localhost:8080"
echo "📧 Email Testing (Mailcatcher): http://localhost:1080"
echo ""

cd qorebit-frontend

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
fi

# Set environment variables for local development
export VITE_API_URL=http://localhost:8000
export NODE_ENV=development
export NEXT_TELEMETRY_DISABLED=1

echo "✨ Starting Next.js development server..."
echo "💡 Visit http://localhost:3000 to access your frontend"
echo "📖 API docs available at http://localhost:8000/docs"
echo ""

# Start the development server
npm run dev
