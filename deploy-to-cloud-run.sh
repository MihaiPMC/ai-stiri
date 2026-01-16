#!/bin/bash

# Google Cloud Run Deployment Script for ProiectDAW
# Project ID: aistiri

set -e  # Exit on error

echo "================================================"
echo "Google Cloud Run Deployment Script"
echo "================================================"

# Step 1: Set environment variables
export PROJECT_ID=aistiri
export REGION=europe-west1
export REPO_NAME=webapp-repo
export IMAGE_NAME=proiectdaw

echo ""
echo "Configuration:"
echo "  PROJECT_ID: $PROJECT_ID"
echo "  REGION: $REGION"
echo "  REPO_NAME: $REPO_NAME"
echo "  IMAGE_NAME: $IMAGE_NAME"
echo ""

# Step 2: Configure gcloud
echo "Step 1: Configuring gcloud..."
gcloud config set project $PROJECT_ID

# Step 3: Enable required APIs
echo ""
echo "Step 2: Enabling required Google Cloud APIs..."
echo "  - Cloud Run API"
echo "  - Artifact Registry API"
echo "  - Cloud Build API"
gcloud services enable run.googleapis.com
gcloud services enable artifactregistry.googleapis.com
gcloud services enable cloudbuild.googleapis.com

# Step 4: Create Artifact Registry repository (if it doesn't exist)
echo ""
echo "Step 3: Creating Artifact Registry repository..."
if gcloud artifacts repositories describe $REPO_NAME --location=$REGION &>/dev/null; then
    echo "  Repository $REPO_NAME already exists."
else
    gcloud artifacts repositories create $REPO_NAME \
        --repository-format=docker \
        --location=$REGION \
        --description="Docker repository for ProiectDAW"
    echo "  Repository created successfully."
fi

# Step 5: Build and push the Docker image
echo ""
echo "Step 4: Building and pushing Docker image..."
echo "  This may take several minutes..."
echo "  Using Dockerfile for .NET 9.0 support..."
gcloud builds submit --tag $REGION-docker.pkg.dev/$PROJECT_ID/cloud-run-source-deploy/$IMAGE_NAME:latest .

# Step 6: Deploy to Cloud Run
echo ""
echo "Step 5: Deploying to Cloud Run..."
gcloud run deploy proiectdaw-service \
    --image=$REGION-docker.pkg.dev/$PROJECT_ID/cloud-run-source-deploy/$IMAGE_NAME:latest \
    --platform=managed \
    --region=$REGION \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --cpu=1

echo ""
echo "================================================"
echo "Deployment Complete!"
echo "================================================"
echo ""
echo "Your application is now deployed to Google Cloud Run."
echo "You can access it at the URL shown above."
echo ""
echo "⚠️  IMPORTANT NOTES:"
echo "1. SQLite database (app.db) will NOT persist across restarts."
echo "2. For production, consider using Cloud SQL (PostgreSQL/SQL Server)."
echo "3. Uploaded files in wwwroot/uploads will also be lost on restart."
echo "4. Consider using Google Cloud Storage for file uploads."
echo ""

