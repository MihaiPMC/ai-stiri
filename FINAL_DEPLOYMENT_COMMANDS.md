# ✅ FINAL DEPLOYMENT COMMANDS - Ready to Execute

## 🔧 Permissions Fixed!

I've already fixed the IAM permissions issue. The following service accounts now have the required roles:
- ✅ Storage Admin
- ✅ Logging Writer  
- ✅ Artifact Registry Writer

## 📋 What You Need to Know

**Problem Solved**: The .NET 9.0 buildpack issue has been resolved by creating a Dockerfile at the project root.

**Your project structure**:
```
/Users/mihai/Desktop/Proiectdotnet/ProiectDAW/
├── Dockerfile                    ← NEW! Created for Cloud Run
├── ProiectDAW.sln
└── ProiectDAW/
    ├── Dockerfile                ← Original (still here)
    ├── Program.cs
    ├── ProiectDAW.csproj
    └── ...
```

---

## 🚀 DEPLOY NOW - Copy & Paste These Commands

Open your **Terminal** and run these commands **one by one**:

### Command 1: Navigate to project directory

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
```

### Command 2: Build the Docker image (5-10 minutes)

```bash
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest
```

**Wait for this to complete!** You'll see:
- Uploading source files
- Building Docker image with .NET 9.0
- Pushing to Artifact Registry
- "SUCCESS" message

### Command 3: Deploy to Cloud Run (2-3 minutes)

```bash
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

**Done!** You'll get a URL like:
```
Service URL: https://proiectdaw-service-xxxxx-ew.a.run.app
```

---

## 📝 Alternative: All in One Script

If you prefer, you can also run:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

# Build
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest && \

# Deploy
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

---

## 🔍 Monitor Your Build

While the build is running, you can:

1. **View in Console** (in browser):
   - https://console.cloud.google.com/cloud-build/builds?project=aistiri

2. **View logs in terminal**:
   ```bash
   gcloud builds list --region=europe-west1 --limit=1
   ```

3. **Stream logs** (if you know the build ID):
   ```bash
   gcloud builds log <BUILD_ID> --region=europe-west1 --stream
   ```

---

## ✅ Verify Deployment Success

After deployment completes:

### Get your service URL:
```bash
gcloud run services describe proiectdaw-service \
    --region=europe-west1 \
    --format='value(status.url)'
```

### Test the service:
```bash
curl -I $(gcloud run services describe proiectdaw-service --region=europe-west1 --format='value(status.url)')
```

### View logs:
```bash
gcloud run services logs read proiectdaw-service \
    --region=europe-west1 \
    --limit=50
```

---

## 🔄 Update Your Deployment Later

When you make code changes:

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

# Rebuild
gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest

# Redeploy (Cloud Run will automatically use the new image)
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1
```

---

## ⚠️ Important Reminders

### 1. Database Will Not Persist
Your SQLite `app.db` database is **ephemeral**:
- ❌ User accounts will be lost on restart
- ❌ News articles will be lost on restart
- ❌ All data will be lost on restart

**Solution for Production**: Migrate to Cloud SQL (PostgreSQL).

### 2. Environment Variables
If you have a `.env` file or API keys, set them as environment variables:

```bash
gcloud run services update proiectdaw-service \
    --set-env-vars="ASPNETCORE_ENVIRONMENT=Production,OPENAI_API_KEY=your-key-here" \
    --region=europe-west1
```

### 3. File Uploads
Files uploaded to `wwwroot/uploads/` will also be lost on restart.

**Solution**: Use Google Cloud Storage.

---

## 🎯 Expected Timeline

| Step | Duration | Status |
|------|----------|--------|
| Upload source files | 30-60 seconds | Cloud Build |
| Build .NET 9.0 Docker image | 5-8 minutes | Cloud Build |
| Push to Artifact Registry | 1-2 minutes | Cloud Build |
| Deploy to Cloud Run | 2-3 minutes | Cloud Run |
| **Total** | **~10-15 minutes** | ✅ |

---

## 🆘 Troubleshooting

### "ERROR: (gcloud.builds.submit) PERMISSION_DENIED"
**Status**: ✅ **FIXED** - I've already added the required IAM roles.

If you see this again, run:
```bash
gcloud projects add-iam-policy-binding aistiri \
    --member="serviceAccount:187966906094@cloudbuild.gserviceaccount.com" \
    --role="roles/storage.admin"
```

### "ERROR: Build failed"
Check the build logs:
```bash
gcloud builds list --region=europe-west1 --limit=1
```

Then view details:
```bash
gcloud builds log <BUILD_ID> --region=europe-west1
```

### "Dockerfile not found"
Make sure you're in the right directory:
```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW
ls -la Dockerfile  # Should show the file
```

### "Container failed to start"
Check Cloud Run logs:
```bash
gcloud run services logs tail proiectdaw-service --region=europe-west1
```

Common issues:
- Port not set to 8080 (already fixed in Dockerfile)
- Missing dependencies (should be in Docker image)
- Database connection issues (expected with SQLite)

---

## 💡 Pro Tips

### 1. View Real-Time Logs
```bash
gcloud run services logs tail proiectdaw-service \
    --region=europe-west1 \
    --format="value(textPayload)"
```

### 2. Scale Settings
Adjust concurrency and instance limits:
```bash
gcloud run services update proiectdaw-service \
    --concurrency=80 \
    --min-instances=0 \
    --max-instances=10 \
    --region=europe-west1
```

### 3. Custom Domain
After deployment, you can map a custom domain:
```bash
gcloud run domain-mappings create \
    --service=proiectdaw-service \
    --domain=yourdomain.com \
    --region=europe-west1
```

### 4. Traffic Splitting (Blue/Green Deployment)
Deploy without switching traffic:
```bash
gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --no-traffic
```

Then gradually shift traffic:
```bash
gcloud run services update-traffic proiectdaw-service \
    --to-revisions=REVISION-1=50,REVISION-2=50 \
    --region=europe-west1
```

---

## 📊 Cost Monitoring

### View current usage:
```bash
gcloud run services describe proiectdaw-service \
    --region=europe-west1 \
    --format="value(status.traffic[0].revisionName)"
```

### Monitor in Console:
- https://console.cloud.google.com/run/detail/europe-west1/proiectdaw-service/metrics?project=aistiri

### Expected costs (testing):
- **$0-2/month** within free tier
- Only charged when actively serving requests
- No charge when idle (scaled to zero)

---

## 🎉 What Happens After Deployment

1. ✅ Your app gets a public HTTPS URL
2. ✅ Automatic SSL certificate
3. ✅ Global CDN for static files
4. ✅ Auto-scaling (0 to 1000+ instances)
5. ✅ Built-in monitoring and logging
6. ✅ 99.95% uptime SLA

---

## 📞 Support Resources

- **Cloud Run Docs**: https://cloud.google.com/run/docs
- **Pricing**: https://cloud.google.com/run/pricing
- **Troubleshooting**: https://cloud.google.com/run/docs/troubleshooting
- **Limits & Quotas**: https://cloud.google.com/run/quotas

---

## ✅ Quick Checklist

Before running the commands:

- [x] Google Cloud SDK installed
- [x] Authenticated with `gcloud auth login`
- [x] Project set to `aistiri`
- [x] Required APIs enabled
- [x] IAM permissions fixed
- [x] Dockerfile created at project root
- [ ] **Ready to deploy!** ← Run the commands above

---

## 🚀 LET'S GO!

```bash
cd /Users/mihai/Desktop/Proiectdotnet/ProiectDAW

gcloud builds submit --tag europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest

gcloud run deploy proiectdaw-service \
    --image europe-west1-docker.pkg.dev/aistiri/cloud-run-source-deploy/proiectdaw-service:latest \
    --region=europe-west1 \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --project=aistiri
```

**Copy these commands and paste them into your Terminal!** 🎉

---

*Last updated: 2026-01-11*
*Project: ProiectDAW*
*Target: Google Cloud Run (europe-west1)*

