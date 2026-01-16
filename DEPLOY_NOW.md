# 🚀 Deploy to Google Cloud Run NOW

## Your Project ID: `aistiri`

---

## ⚡ TWO-STEP DEPLOYMENT (After gcloud setup)

**IMPORTANT**: Your project uses .NET 9.0, so we need to use the Dockerfile instead of buildpacks.

### Step 1: Build the Docker image

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest
```

### Step 2: Deploy to Cloud Run

```bash
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

This will:
- ✅ Build your Docker image with .NET 9.0
- ✅ Push it to Artifact Registry
- ✅ Deploy to Cloud Run
- ✅ Make it publicly accessible

---

## 📋 First Time Setup (Do Once)

### 1. Check if gcloud is installed

```bash
gcloud version
```

**If you get "command not found"**, run:

```bash
source ~/.zshrc
```

**Still not working?** Install gcloud:

```bash
# Download and install
curl https://sdk.cloud.google.com | bash

# Restart shell
exec -l $SHELL
```

### 2. Login to Google Cloud

```bash
gcloud auth login
```

A browser will open. Sign in with your Google account.

### 3. Set your project

```bash
gcloud config set project aistiri
```

### 4. Enable required APIs

```bash
gcloud services enable run.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com
```

---

## 🎯 DEPLOY NOW

Once setup is complete, run the ONE-LINE command from above, or use the step-by-step approach:

### Option A: Use the automated script

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
./deploy-to-cloud-run.sh
```

### Option B: Build and deploy separately (Recommended for .NET 9.0)

```bash
# 1. Go to project directory
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

# 2. Build the Docker image
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest

# 3. Deploy the image
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

### Option C: Build then deploy separately

```bash
# 1. Build and push image
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/webapp-repo/proiectdaw:latest .

# 2. Deploy the image
gcloud run deploy proiectdaw-service \
    --image=europe-west1-docker.pkg.dev/aistiri/webapp-repo/proiectdaw:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

---

## ⏱️ How Long?

- **First deployment**: 10-15 minutes
- **Updates**: 5-8 minutes

---

## ✅ Success!

When done, you'll see:

```
Service URL: https://proiectdaw-service-xxxxx-ew.a.run.app
```

**Click that link** to see your app live! 🎉

---

## 🔍 Check Status

```bash
# List all Cloud Run services
gcloud run services list --region=europe-west1

# View logs
gcloud run services logs tail proiectdaw-service --region=europe-west1

# Get service URL
gcloud run services describe proiectdaw-service --region=europe-west1 --format='value(status.url)'
```

---

## 🔄 Update Your App

After making code changes:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

# Redeploy (this rebuilds automatically)
gcloud run deploy proiectdaw-service \
    --source . \
    --region=europe-west1 \
    --project=aistiri
```

---

## ⚠️ CRITICAL: Database Warning

Your SQLite database (`app.db`) **DOES NOT PERSIST** on Cloud Run!

When the container restarts (happens automatically):
- ❌ All users are lost
- ❌ All articles are lost
- ❌ All comments are lost

**This is ONLY for testing/demo purposes.**

### Production Solution: Use Cloud SQL

To make data persist, migrate to Cloud SQL PostgreSQL:

```bash
# 1. Create Cloud SQL instance
gcloud sql instances create proiectdaw-db \
    --database-version=POSTGRES_15 \
    --tier=db-f1-micro \
    --region=europe-west1

# 2. Create database
gcloud sql databases create proiectdaw --instance=proiectdaw-db

# 3. Update connection string in Cloud Run
gcloud run services update proiectdaw-service \
    --add-cloudsql-instances=aistiri:europe-west1:proiectdaw-db \
    --set-env-vars="ConnectionStrings__DefaultConnection=Host=/cloudsql/aistiri:europe-west1:proiectdaw-db;Database=proiectdaw;Username=postgres;Password=YOUR_PASSWORD" \
    --region=europe-west1
```

See `DEPLOYMENT_STEPS.md` for detailed Cloud SQL setup.

---

## 💰 Cost Estimate

**Free Tier (should cover testing):**
- 2M requests/month
- 180K GB-seconds memory
- 360K vCPU-seconds

**Paid Usage (if you exceed free tier):**
- ~$0.40 per million requests
- ~$0.0000025 per GB-second
- ~$0.000024 per vCPU-second

**Your likely cost for testing: $0-2/month** 💚

---

## 🆘 Quick Troubleshooting

### "Project not found"
```bash
gcloud config set project aistiri
```

### "Billing not enabled"
Go to: https://console.cloud.google.com/billing/linkedaccount?project=aistiri

### "Permission denied"
Make sure you're logged in with the correct account:
```bash
gcloud auth list
gcloud config set account YOUR_EMAIL@gmail.com
```

### "Build fails"
Check that you're in the right directory:
```bash
pwd  # Should be /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
ls ProiectDAW.sln  # Should exist
```

### "Container port not listening"
The Dockerfile already has `EXPOSE 8080` and `ENV ASPNETCORE_URLS=http://+:8080`, so this should work. If not, check logs:
```bash
gcloud run services logs tail proiectdaw-service --region=europe-west1
```

---

## 📱 Mobile Testing

Once deployed, you can access your app from:
- ✅ Your phone
- ✅ Any computer
- ✅ Share with friends (it's public!)

---

## 🎓 What This Does

1. **Google Cloud Build** takes your code and Dockerfile
2. Builds a Docker image with .NET 9.0 and your app
3. Pushes it to **Artifact Registry** (like Docker Hub but private)
4. **Cloud Run** pulls the image and runs it
5. Gives you a public HTTPS URL
6. Auto-scales from 0 to 1000+ instances based on traffic
7. Only charges when requests are being handled

---

## 🔗 Useful Links

- **Cloud Console**: https://console.cloud.google.com
- **Cloud Run Dashboard**: https://console.cloud.google.com/run?project=aistiri
- **Artifact Registry**: https://console.cloud.google.com/artifacts?project=aistiri
- **Logs**: https://console.cloud.google.com/logs/query?project=aistiri
- **Billing**: https://console.cloud.google.com/billing?project=aistiri

---

## ✨ Pro Tips

1. **Environment Variables**: Set them with `--set-env-vars`
   ```bash
   gcloud run services update proiectdaw-service \
       --set-env-vars="ASPNETCORE_ENVIRONMENT=Production,MY_API_KEY=xxx" \
       --region=europe-west1
   ```

2. **View Metrics**: Check requests, latency, errors in Cloud Console

3. **Custom Domain**: Map your own domain (e.g., myapp.com)

4. **CI/CD**: Set up GitHub Actions to auto-deploy on push

5. **Health Checks**: Cloud Run automatically checks if your app is healthy

---

## 🚀 Ready? Let's Deploy!

```bash
# Copy and paste these commands:

cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

gcloud auth login

gcloud config set project aistiri

# Build the image (takes 5-10 minutes)
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest

# Deploy to Cloud Run (takes 2-3 minutes)
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

**That's it!** ✅

Wait 10-15 minutes and you'll have a live URL! 🎉

