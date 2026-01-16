# Google Cloud Run Deployment - Manual Steps

## Project Information
- **Project ID**: aistiri
- **Region**: europe-west1 (Belgium)
- **Repository Name**: webapp-repo
- **Image Name**: proiectdaw
- **Service Name**: proiectdaw-service

---

## Prerequisites

Before starting, ensure you have:
1. ✅ Google Cloud SDK installed (completed)
2. ⚠️ Need to authenticate with Google Cloud
3. ⚠️ Need to enable billing for project "aistiri"

---

## Step-by-Step Deployment Instructions

### Step 1: Authenticate with Google Cloud

Open your terminal and run:

```bash
gcloud auth login
```

This will open a browser window. Log in with your Google account that has access to the "aistiri" project.

### Step 2: Set the Active Project

```bash
gcloud config set project aistiri
```

### Step 3: Verify Authentication and Project

```bash
gcloud config list
```

You should see your email and project ID: aistiri

### Step 4: Run the Automated Deployment Script

Navigate to your project directory and run the deployment script:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
./deploy-to-cloud-run.sh
```

**OR** follow the manual steps below if the script doesn't work:

---

## Manual Deployment Steps (Alternative)

### Step 1: Enable Required APIs

```bash
gcloud services enable run.googleapis.com
gcloud services enable artifactregistry.googleapis.com
gcloud services enable cloudbuild.googleapis.com
```

### Step 2: Create Artifact Registry Repository

```bash
export PROJECT_ID=aistiri
export REGION=europe-west1
export REPO_NAME=webapp-repo
export IMAGE_NAME=proiectdaw

gcloud artifacts repositories create $REPO_NAME \
    --repository-format=docker \
    --location=$REGION \
    --description="Docker repository for ProiectDAW"
```

### Step 3: Build and Push Docker Image

From the project root directory (where ProiectDAW.sln is located):

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

gcloud builds submit --tag $REGION-docker.pkg.dev/$PROJECT_ID/$REPO_NAME/$IMAGE_NAME:latest .
```

⏰ **This step takes 5-10 minutes** as it uploads your code and builds the Docker image.

### Step 4: Deploy to Cloud Run

```bash
gcloud run deploy proiectdaw-service \
    --image=$REGION-docker.pkg.dev/$PROJECT_ID/$REPO_NAME/$IMAGE_NAME:latest \
    --platform=managed \
    --region=$REGION \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --cpu=1
```

### Step 5: Get Your Service URL

After deployment completes, you'll see output like:

```
Service [proiectdaw-service] revision [proiectdaw-service-00001-xxx] has been deployed and is serving 100 percent of traffic.
Service URL: https://proiectdaw-service-xxxxx-ew.a.run.app
```

Visit this URL in your browser to access your deployed application!

---

## Troubleshooting

### Issue: "gcloud: command not found"

**Solution**: Reload your shell configuration:

```bash
source ~/.zshrc
```

Or add to PATH manually:

```bash
export PATH="/tmp/google-cloud-sdk/bin:$PATH"
```

Or install to home directory:

```bash
~/google-cloud-sdk/bin/gcloud version
```

### Issue: "Permission denied" or "Billing not enabled"

**Solution**: 
1. Go to https://console.cloud.google.com/billing
2. Enable billing for project "aistiri"
3. Make sure you have Owner or Editor role on the project

### Issue: Build fails with "Cannot find ProiectDAW.csproj"

**Solution**: Make sure you're running the build command from the solution root:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
# You should see ProiectDAW.sln here
ls -la ProiectDAW.sln
```

### Issue: Application crashes with "Port not listening"

**Solution**: The Dockerfile is already configured correctly (port 8080), but verify:

```dockerfile
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
```

---

## ⚠️ CRITICAL WARNINGS

### 1. SQLite Database Will NOT Persist

Your `app.db` database file is stored in the container filesystem, which is **ephemeral**. When Cloud Run scales down or restarts:
- All user registrations will be lost
- All news articles will be lost
- All comments and votes will be lost

**Solutions**:
- **Best**: Migrate to Cloud SQL (PostgreSQL or SQL Server)
- **Good**: Use Cloud Storage FUSE to mount persistent storage
- **Testing Only**: Accept that data will be lost

### 2. File Uploads Will NOT Persist

Files uploaded to `wwwroot/uploads/` will also disappear on restart.

**Solution**: Use Google Cloud Storage for file uploads.

### 3. .env File with API Keys

If you have a `.env` file with API keys (for AI fact-checking), you need to:
- Add environment variables to Cloud Run service
- Or use Google Secret Manager

---

## Using Google Cloud Console (Web Interface)

If you prefer using the web interface instead of command line:

1. **Build Image**: Still need to use `gcloud builds submit` from terminal
2. **Deploy Service**: 
   - Go to https://console.cloud.google.com/run
   - Click "CREATE SERVICE"
   - Select "Deploy one revision from an existing container image"
   - Click "SELECT" and browse to: `europe-west1-docker.pkg.dev/aistiri/webapp-repo/proiectdaw:latest`
   - Service name: `proiectdaw-service`
   - Region: `europe-west1`
   - Authentication: "Allow unauthenticated invocations"
   - Container port: `8080`
   - Memory: `1 GB`
   - CPU: `1`
   - Click "CREATE"

---

## Updating Your Deployment

When you make code changes, rebuild and redeploy:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

# Build and push new image
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/webapp-repo/proiectdaw:latest .

# Deploy update (will use new image automatically)
gcloud run deploy proiectdaw-service \
    --image=europe-west1-docker.pkg.dev/aistiri/webapp-repo/proiectdaw:latest \
    --region=europe-west1
```

---

## Monitoring and Logs

View logs in real-time:

```bash
gcloud run services logs tail proiectdaw-service --region=europe-west1
```

Or view in web console:
https://console.cloud.google.com/run/detail/europe-west1/proiectdaw-service/logs

---

## Cost Estimation

Cloud Run pricing (as of 2026):
- **Free tier**: 2 million requests/month
- **Your likely usage** (testing): Free or < $1/month
- **Memory**: 1GB RAM @ $0.0000025/GB-second
- **CPU**: 1 vCPU @ $0.000024/vCPU-second
- **Requests**: $0.40 per million requests

Cloud Run only charges when your app is actively handling requests (idle = free).

---

## Next Steps After Deployment

1. ✅ Verify the app loads at the service URL
2. ✅ Test user registration and login
3. ✅ Test creating news articles
4. ⚠️ Set up Cloud SQL for persistent database
5. ⚠️ Set up Cloud Storage for file uploads
6. ⚠️ Configure custom domain (optional)
7. ⚠️ Set up CI/CD with GitHub Actions (optional)

---

## Support Resources

- Cloud Run Documentation: https://cloud.google.com/run/docs
- ASP.NET Core on Cloud Run: https://cloud.google.com/run/docs/quickstarts/build-and-deploy/deploy-dotnet-service
- Artifact Registry: https://cloud.google.com/artifact-registry/docs
- Cloud SQL: https://cloud.google.com/sql/docs


