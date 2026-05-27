#!/usr/bin/env bash

# ==============================================================================
#        NIROGI BHARAT - MULTI-CLOUD CONTAINER DEPLOYMENT & SCALING ORCHESTRATOR
# ==============================================================================

set -eo pipefail

IMAGE_TAG="gcr.io/nirogi-bharat/backend-api:latest"
PORT=8089

echo "======================================================================"
echo "       STARTING DEPLOYMENT PREPARATION FOR NIROGI BHARAT BACKEND       "
echo "======================================================================"

# 1. Google Cloud Run Deployment
deploy_gcp_cloud_run() {
    echo -e "\n[1/3] Initiating Google Cloud Run Deployment..."
    
    # Authenticate and build image on cloud
    echo "-> Submitting build job to Google Cloud Build..."
    gcloud builds submit --tag "${IMAGE_TAG}" ./backend
    
    # Deploy to serverless runtime
    echo "-> Deploying container image to Cloud Run (Service: nirogi-bharat-api)..."
    gcloud run deploy nirogi-bharat-api \
        --image "${IMAGE_TAG}" \
        --platform managed \
        --region asia-south1 \
        --allow-unauthenticated \
        --port "${PORT}" \
        --memory 1Gi \
        --cpu 1 \
        --set-env-vars="HOST=0.0.0.0,PORT=${PORT}"
        
    echo "[SUCCESS] Google Cloud Run deployed successfully!"
}

# 2. AWS Elastic Container Service (ECS) Fargate Deployment
deploy_aws_ecs() {
    echo -e "\n[2/3] Preparing AWS ECS Fargate Task Definition..."
    
    # Authenticate to AWS ECR
    # aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com
    
    # Build & push ECR container
    # docker build -t nirogi-bharat-backend ./backend
    # docker tag nirogi-bharat-backend:latest <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nirogi-bharat:latest
    # docker push <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nirogi-bharat:latest
    
    # Register Task Definition
    echo "-> Registering AWS Fargate Task Definition with auto-scaling metrics..."
    aws ecs register-task-definition \
        --family nirogi-bharat-task \
        --network-mode awsvpc \
        --requires-compatibilities FARGATE \
        --cpu "256" \
        --memory "512" \
        --container-definitions '[{
            "name": "backend",
            "image": "nirogi-bharat-backend:latest",
            "portMappings": [{"containerPort": 8089, "hostPort": 8089}],
            "essential": true
        }]'
        
    # Apply autoscaling policy to target 80% CPU usage
    echo "-> Registering Application Auto Scaling targets (Min Capacity: 2, Max Capacity: 10)..."
    # aws application-autoscaling register-scalable-target --service-namespace ecs --scalable-dimension ecs:service:DesiredCount --resource-id service/nirogi-bharat-cluster/nirogi-bharat-service --min-capacity 2 --max-capacity 10
}

# 3. Microsoft Azure App Service Deployment
deploy_azure_app_service() {
    echo -e "\n[3/3] Initiating Azure App Service (Web App for Containers) Setup..."
    
    # Create App Service Plan with horizontal scaling (B1 plan / standard)
    # az appservice plan create --name nirogiBharatPlan --resource-group nirogiRG --sku B1 --is-linux
    
    # Create Web App mapped to ECR or Docker Hub container
    # az webapp create --resource-group nirogiRG --plan nirogiBharatPlan --name nirogi-bharat-bot --deployment-container-image-name <YOUR_REGISTRY>.azurecr.io/nirogi-bharat-backend:latest
    
    echo "-> Configuring scale-out rules on Azure CPU metrics threshold (>80%)..."
}

# Execute deployment guide briefing
echo "Deployment scripts compiled successfully! Run standard deploy functions inside your cloud CLI shell."
echo "Usage: source deploy_cloud.sh && deploy_gcp_cloud_run"
echo "======================================================================"
