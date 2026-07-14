# Judge0 CE Docker Service

Standalone Docker service for **Judge0 Community Edition** — ready to deploy on Render or run locally.

This is a separate repository that deploys as an independent microservice, allowing CodeSphere backend to submit code for compilation and execution.

---

## What is This?

This is a containerized **Judge0 CE** service that:
- Runs code safely in sandboxed environments (60+ languages supported)
- Exposes a REST API on port `2358`
- Requires no configuration or API keys
- Scales independently from the main CodeSphere backend

---

## Quick Start (Local Development)

### Prerequisites
- Docker Desktop installed
- Docker Compose (included with Docker Desktop)

### Start Judge0 Locally

```bash
docker-compose up -d
```

This starts:
- **Judge0 API** on `http://localhost:2358`
- **PostgreSQL database** (persisted across restarts)

### Verify It's Running

```bash
curl http://localhost:2358/languages
```

You should see a JSON array of 60+ supported languages.

### Stop Judge0

```bash
docker-compose down
```

---

## Deployment on Render

### Option 1: Using render.yaml (Recommended)

#### Step 1: Fork/Clone This Repository

```bash
git clone https://github.com/YOUR_USERNAME/judge0-docker.git
cd judge0-docker
```

#### Step 2: Connect to Render

1. Go to [Render Dashboard](https://dashboard.render.com)
2. Click **"New +" → "Web Service"**
3. Select **"Deploy an existing repository"**
4. Connect your GitHub account and select this repo
5. Configure:
   - **Name:** `judge0-ce`
   - **Root Directory:** `judge0-ce/` (if this repo has multiple services)
   - **Runtime:** `Docker`
   - **Region:** Your preference
   - **Instance Type:** `Free` (for testing) or `Starter` (for production)

#### Step 3: Deploy

Render will automatically detect `render.yaml` and deploy with the correct settings.

Once deployed, you'll get a public URL like: `https://judge0-ce.onrender.com`

---

### Option 2: Manual Render Setup

If render.yaml isn't detected:

1. Go to **Environment** in Render dashboard
2. Add environment variables:
   ```
   JUDGE0_HEALTHCHECK_WORKERS_COUNT=1
   JUDGE0_MAX_WORKERS=1
   JUDGE0_RUN_WORKERS_COUNT=1
   ```
3. Set **Port:** `2358`
4. Deploy

---

## Configuration

### Environment Variables

| Variable | Default | Description |
|---|---|---|
| `JUDGE0_HEALTHCHECK_WORKERS_COUNT` | `1` | Workers for health checks (keep low on free tier) |
| `JUDGE0_MAX_WORKERS` | `1` | Maximum worker processes |
| `JUDGE0_RUN_WORKERS_COUNT` | `1` | Workers for code execution |

For **production**, consider increasing workers if scaling:
```
JUDGE0_HEALTHCHECK_WORKERS_COUNT=4
JUDGE0_MAX_WORKERS=8
JUDGE0_RUN_WORKERS_COUNT=8
```

But keep in mind this requires more memory allocation.

---

## Integration with CodeSphere Backend

Once deployed on Render, update your backend `.env`:

```bash
JUDGE0_HOST=https://judge0-ce.onrender.com
```

Restart the backend service, and it will automatically connect.

### Verify Connection

```bash
curl https://codesphere-backend.onrender.com/code/status
```

Response should show:
```json
{
  "success": true,
  "platform": "Judge0 CE (Self-Hosted)",
  "judge0_host": "https://judge0-ce.onrender.com",
  "supported": {
    "c": true,
    "cpp": true,
    "python": true,
    "java": true,
    "javascript": true,
    "go": true,
    "rust": true
  },
  "available_languages": 60
}
```

---

## Testing

### Local Test: Run Python Code

```bash
curl -X POST http://localhost:2358/submissions \
  -H "Content-Type: application/json" \
  -d '{
    "language_id": 71,
    "source_code": "print(\"Hello, Judge0!\")",
    "stdin": "",
    "wait": true
  }'
```

Expected response:
```json
{
  "token": "abc123...",
  "status": {"id": 3, "description": "Accepted"},
  "stdout": "Hello, Judge0!\n",
  "stderr": null,
  "compile_output": null
}
```

### Test All Core Languages

```bash
# C (ID: 50)
curl -X POST http://localhost:2358/submissions \
  -H "Content-Type: application/json" \
  -d '{"language_id": 50, "source_code": "#include<stdio.h>\nint main(){printf(\"C\");}", "stdin": "", "wait": true}'

# C++ (ID: 54)
curl -X POST http://localhost:2358/submissions \
  -H "Content-Type: application/json" \
  -d '{"language_id": 54, "source_code": "#include<iostream>\nint main(){std::cout<<\"C++\";}","stdin":"","wait":true}'

# Java (ID: 62)
curl -X POST http://localhost:2358/submissions \
  -H "Content-Type: application/json" \
  -d '{"language_id": 62, "source_code": "public class Main{public static void main(String[] a){System.out.println(\"Java\");}}","stdin":"","wait":true}'

# Go (ID: 60)
curl -X POST http://localhost:2358/submissions \
  -H "Content-Type: application/json" \
  -d '{"language_id": 60, "source_code": "package main\nimport \"fmt\"\nfunc main(){fmt.Println(\"Go\")}","stdin":"","wait":true}'
```

---

## Supported Languages

Judge0 CE supports 60+ languages. Here are the most common:

| Language | ID | Version |
|---|---|---|
| C | 50 | gcc 9 |
| C++ | 54 | g++ 9 |
| Python | 71 | 3.11 |
| Java | 62 | 14 |
| JavaScript | 63 | Node.js 16 |
| Go | 60 | 1.16 |
| Rust | 73 | 1.70 |
| TypeScript | 74 | 4.x |
| Kotlin | 48 | 1.6 |
| C# | 51 | .NET 5 |
| PHP | 68 | 8.x |
| Ruby | 72 | 3.x |

View all supported languages:

```bash
curl http://localhost:2358/languages
```

---

## Troubleshooting

### Judge0 Won't Start

**Problem:** Container exits immediately or won't respond

**Solutions:**

```bash
# Check logs
docker logs judge0_api

# Ensure port 2358 is not in use
lsof -i :2358

# Try with more memory
docker-compose down
docker-compose up -d -m 2g
```

---

### Render Deployment: Service Crashes

**Problem:** Service deployed but crashes after a few seconds

**Causes & Solutions:**

1. **Out of Memory:**
   - Upgrade from Free → Starter tier
   - Reduce worker count in environment variables

2. **Port Conflict:**
   - Ensure port `2358` is correctly exposed in render.yaml
   - Check Render logs: **Logs** tab in dashboard

3. **Startup Timeout:**
   - Judge0 initialization may take 1-2 minutes
   - Check logs for PostgreSQL connection errors

### View Render Logs

1. Go to Render Dashboard → Judge0 Service
2. Click **"Logs"** tab
3. Look for error messages

---

### Backend Can't Connect

**Problem:** Backend error: `Failed to execute code on Judge0`

**Checks:**

```bash
# 1. Verify Judge0 is running (on Render dashboard)
# 2. Check JUDGE0_HOST is correct
#    Should be: https://judge0-ce.onrender.com (HTTPS, not HTTP)
# 3. Restart backend service
# 4. Check backend logs for connection details
```

---

## Monitoring

### Health Check

```bash
curl https://judge0-ce.onrender.com/languages
```

If you get a 200 response with language list, Judge0 is healthy.

### Resource Usage (on Render)

1. Go to Render Dashboard
2. Select Judge0 service
3. Click **"Metrics"** tab to see CPU/memory usage

For **free tier**, keep worker counts low (1 each) to avoid hitting memory limits.

---

## Scaling

### For Production (Higher Load)

Upgrade to **Starter** or higher tier on Render, then adjust:

```yaml
# In render.yaml or environment variables
JUDGE0_HEALTHCHECK_WORKERS_COUNT: 4
JUDGE0_MAX_WORKERS: 8
JUDGE0_RUN_WORKERS_COUNT: 8
```

Also consider:
- Enabling **Auto-scaling** in Render (if available)
- Adding a **database replica** for PostgreSQL persistence
- Using a **CDN** if deploying globally

---

## Security Best Practices

1. **Don't Expose Directly:** Keep Judge0 private; route requests through backend only
2. **Rate Limiting:** Your backend should implement rate limits before calling Judge0
3. **Input Validation:** Backend validates code length and language IDs
4. **Timeout:** All submissions are limited to 30 seconds (configurable in backend)
5. **Sandboxing:** Judge0 runs code in isolated containers by default

---

## Architecture

```
┌─────────────────────────┐
│   CodeSphere Frontend    │ (React)
└──────────────┬──────────┘
               │ HTTP
┌──────────────▼──────────┐
│  CodeSphere Backend     │ (Node.js/Express)
└──────────────┬──────────┘
               │ HTTP
┌──────────────▼──────────┐
│  Judge0 CE Service      │ (This repo)
└──────────────┬──────────┘
               │
┌──────────────▼──────────┐
│   PostgreSQL Database   │
└─────────────────────────┘
```

---

## Next Steps

1. **Push to GitHub:**
   ```bash
   git init
   git add .
   git commit -m "Initial Judge0 Docker service"
   git push origin main
   ```

2. **Deploy to Render:**
   - Connect repository to Render
   - Render detects `render.yaml` and deploys automatically

3. **Update CodeSphere Backend:**
   - Set `JUDGE0_HOST=https://judge0-ce.onrender.com` in Render env vars
   - Redeploy backend

4. **Test End-to-End:**
   - Open CodeSphere frontend
   - Write code in editor
   - Click "Run"
   - Verify output appears

---

## Support & Resources

- **Judge0 Official Docs:** https://ce.judge0.com/
- **Judge0 GitHub:** https://github.com/judge0/judge0
- **Render Docs:** https://render.com/docs
- **Docker Docs:** https://docs.docker.com/

---

## License

Judge0 Community Edition is open-source. See [LICENSE](https://github.com/judge0/judge0/blob/master/LICENSE.txt)

---

**Status:** ✅ Production Ready  
**Last Updated:** 2025  
**Maintained by:** CodeSphere Team
