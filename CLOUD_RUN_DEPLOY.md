# Google Cloud Run Deployment Guide for ASP.NET Core MVC

This guide details how to deploy your **ProiectDAW** application to **Google Cloud Run** using Docker.

## 0. Prerequisites Checklist
- [ ] Google Cloud SDK (`gcloud`) installed and authenticated (`gcloud auth login`).
- [ ] A Google Cloud Project created.
- [ ] Billing enabled for the project.
- [ ] APIs enabled: **Cloud Run API** and **Artifact Registry API**.

---

## 1. Verify Dockerfile
Your `Dockerfile` located at `ProiectDAW/Dockerfile` is already configured for Cloud Run. 
**Key configuration:** `ENV ASPNETCORE_URLS=http://+:8080` ensures the app listens on port 8080, which allows Cloud Run to route traffic correctly.

```dockerfile
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY ["ProiectDAW/ProiectDAW.csproj", "ProiectDAW/"]
RUN dotnet restore "ProiectDAW/ProiectDAW.csproj"
COPY . .
WORKDIR "/src/ProiectDAW"
RUN dotnet build "ProiectDAW.csproj" -c $BUILD_CONFIGURATION -o /app/build

FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "ProiectDAW.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "ProiectDAW.dll"]
```

---

## 2. Build and Push to Google Artifact Registry

Cloud Run requires your image to be hosted in a registry. We will use **Artifact Registry**.

### Step 2.1: specific variables
Run these in your terminal to set up variables (replace `[PROJECT_ID]` with your actual Project ID):

```bash
export PROJECT_ID=[PROJECT_ID]
export REGION=europe-west1
export REPO_NAME=webapp-repo
export IMAGE_NAME=proiectdaw
```

### Step 2.2: Configure gcloud
```bash
gcloud config set project $PROJECT_ID
```

### Step 2.3: Create the Artifact Registry Repository
This only needs to be done once.
```bash
gcloud artifacts repositories create $REPO_NAME \
    --repository-format=docker \
    --location=$REGION \
    --description="Docker repository for ProiectDAW"
```

### Step 2.4: Build and Push the Image
This command zips your code, uploads it to Google Cloud Build, builds the Docker image, and pushes it to Artifact Registry.

**Run this from the solution root folder** (`/Users/mihai/Desktop/Proiectdotnet/ProiectDAW`):

```bash
gcloud builds submit --tag $REGION-docker.pkg.dev/$PROJECT_ID/$REPO_NAME/$IMAGE_NAME:latest .
```

**Final Container Image URL Format:**
`europe-west1-docker.pkg.dev/[PROJECT_ID]/webapp-repo/proiectdaw:latest`

---

## 3. Create Cloud Run Service

1.  Go to the **[Google Cloud Console > Cloud Run](https://console.cloud.google.com/run)**.
2.  Click **CREATE SERVICE**.
3.  **Deploy one revision from an existing container image**:
    *   Click **SELECT** inside the *Container image URL* field.
    *   Navigate the right-hand panel: **Artifact Registry** > `webapp-repo` > `proiectdaw` > `latest`.
    *   Click **Select**.
4.  **Service Name**: `proiectdaw-service` (or your preference).
5.  **Region**: `europe-west1` (Belgium).
6.  **Authentication**:
    *   Select **Allow unauthenticated invocations**. (This makes it publicly accessible).
7.  **Container, Networking, Security** (Expand the arrow):
    *   **Container port**: Ensure it is `8080`.
    *   **Resources**: Default (1 CPU, 512MiB RAM) is usually fine for testing, but 1GB RAM is safer for .NET apps.
8.  Click **CREATE**.

Wait for the green checkmark. Your URL will look like: `https://proiectdaw-service-xyz-ew.a.run.app`.

---

## 4. Common Pitfalls & Solutions

### ⚠️ CRITICAL: SQLite Database Persistence
**Problem**: Cloud Run filesystems are **ephemeral**. When the service stops or scales down (which happens frequently), **YOUR SQLITE DATABASE (app.db) WILL BE DELETED/RESET.**
*   **Result**: Registered users, new articles, and comments will disappear.
*   **Solution**:
    1.  **Use Cloud SQL (PostgreSQL/SQL Server)**: This is the production-grade solution.
    2.  **Use Cloud Storage FUSE**: Mount a Google Cloud Storage bucket as a file system (slower, but works for simple file-based DBs).
    3.  **Volume Mounts**: Cloud Run now supports Network File System (NFS) volume mounts, but it's complex to set up.
    *   *For now, your app will run, but data won't persist across restarts.*

### ⚠️ Port 8080 Issues
**Problem**: The container crashes with "Process exited unexpectedly" or "Port not listening".
**Cause**: The app is listening on port 5000/5001 (default Kestrel ports) but Cloud Run expects 8080.
**Fix**: Verify `ENV ASPNETCORE_URLS=http://+:8080` is in the Dockerfile (we already did this).

### ⚠️ HTTPS Redirection Loop
**Problem**: The app enters an infinite redirect loop.
**Cause**: Cloud Run terminates SSL at the load balancer. The app thinks it's running on HTTP and tries to redirect to HTTPS.
**Fix**: Ensure your `Program.cs` has correct Forwarded Headers middleware configured, or simply disable `app.UseHttpsRedirection()` in the `Production` environment if Cloud Run handles it (Cloud Run sends traffic to the container via HTTP).

**Quick Fix in Program.cs (already in your code context):**
In `Production` environment (which Cloud Run uses):
```csharp
if (!app.Environment.IsDevelopment())
{
    // Cloud Run handles HTTPS, so standard HttpsRedirection is usually fine, 
    // but if you get loops, you might need to trust the load balancer.
    app.UseForwardedHeaders(new ForwardedHeadersOptions
    {
        ForwardedHeaders = ForwardedHeaders.XForwardedProto
    });
}
```
