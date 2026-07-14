#!/bin/bash

# CodeSphere Judge0 Quick Deployment Script
# This script helps you deploy Judge0 CE to Render

set -e

echo "🚀 CodeSphere Judge0 CE - Quick Deployment Helper"
echo "=================================================="
echo ""

# Check if we're in the right directory
if [ ! -f "render.yaml" ]; then
    echo "❌ Error: render.yaml not found"
    echo "Please run this script from the judge0-ce directory:"
    echo "  cd judge0-ce && bash deploy.sh"
    exit 1
fi

echo "📝 Steps to deploy to Render:"
echo ""
echo "1. Create GitHub Repository:"
echo "   - Go to https://github.com/new"
echo "   - Name: codesphere-judge0-docker"
echo "   - Initialize with .gitignore for Docker"
echo "   - Copy repository URL"
echo ""

echo "2. Push this code:"
echo "   git init"
echo "   git add ."
echo "   git commit -m 'Initial Judge0 CE service'"
echo "   git remote add origin https://github.com/YOUR_USERNAME/codesphere-judge0-docker.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""

echo "3. Deploy on Render:"
echo "   - Go to https://dashboard.render.com"
echo "   - Click 'New +' → 'Web Service'"
echo "   - Select 'Deploy an existing repository'"
echo "   - Connect your GitHub account"
echo "   - Select 'codesphere-judge0-docker' repository"
echo "   - Render will auto-detect render.yaml"
echo "   - Click 'Create Web Service'"
echo ""

echo "4. Get Service URL:"
echo "   - Wait 2-5 minutes for deployment"
echo "   - Go to Service Settings"
echo "   - Copy the URL (e.g., https://judge0-ce.onrender.com)"
echo ""

echo "5. Update CodeSphere Backend:"
echo "   - Go to main CodeSphere backend Render service"
echo "   - Settings → Environment Variables"
echo "   - Set: JUDGE0_HOST=<paste_judge0_url_here>"
echo "   - Click 'Save Changes'"
echo "   - Redeploy backend"
echo ""

echo "6. Test:"
echo "   curl https://your-backend.onrender.com/code/status"
echo ""

echo "✅ That's it! Judge0 is now deployed and integrated."
echo ""
echo "📚 For more details, see README.md"
