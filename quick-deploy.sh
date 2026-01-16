#!/bin/bash

# Google Cloud Run Quick Start Script
# Project: aistiri

echo "=========================================="
echo "Google Cloud Run Deployment - Quick Start"
echo "=========================================="
echo ""

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo "❌ ERROR: gcloud is not in PATH"
    echo ""
    echo "Please run one of these commands first:"
    echo ""
    echo "Option 1 - Reload shell:"
    echo "  source ~/.zshrc"
    echo ""
    echo "Option 2 - Add to PATH temporarily:"
    echo "  export PATH=\"\$HOME/google-cloud-sdk/bin:$PATH\""
    echo "  export PATH=\"/tmp/google-cloud-sdk/bin:$PATH\""
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "✅ gcloud found: $(which gcloud)"
echo "📦 gcloud version: $(gcloud version --format='value(version)')"
echo ""

# Check if authenticated
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q "@"; then
    echo "⚠️  Not authenticated with Google Cloud"
    echo ""
    echo "Please run:"
    echo "  gcloud auth login"
    echo ""
    read -p "Press Enter after authenticating, or Ctrl+C to exit..."
fi

# Set project
echo "🔧 Setting project to: aistiri"
gcloud config set project aistiri

# Confirm project
CURRENT_PROJECT=$(gcloud config get-value project)
echo "📋 Current project: $CURRENT_PROJECT"
echo ""

if [ "$CURRENT_PROJECT" != "aistiri" ]; then
    echo "❌ ERROR: Project not set correctly"
    exit 1
fi

# Ask user to confirm
echo "Ready to deploy to Google Cloud Run with the following settings:"
echo "  Project ID: aistiri"
echo "  Region: europe-west1"
echo "  Service: proiectdaw-service"
echo "  Memory: 1 GB"
echo "  Port: 8080"
echo ""
echo "⚠️  WARNING: SQLite database will NOT persist across restarts!"
echo ""
read -p "Continue with deployment? (y/n): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled."
    exit 0
fi

# Run the full deployment script
echo ""
echo "Starting deployment..."
echo ""

cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
./deploy-to-cloud-run.sh

