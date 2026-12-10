#!/bin/bash

set -e

AWS_REGION=ap-south-1
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

# Login to ECR
aws ecr get-login-password --region "$AWS_REGION" | \
docker login --username AWS --password-stdin "$REGISTRY"

# Find and push all your Ticket Booking application images
docker images --format '{{.Repository}}:{{.Tag}}' |
grep '^tciketbooking-appilciation-' |
while read IMAGE
do
    LOCAL_REPO="${IMAGE%:*}"
    TAG="${IMAGE##*:}"

    # Extract microservice name
    REPO="${LOCAL_REPO#tciketbooking-appilciation-}"

    echo "Processing: $REPO"

    # Create ECR repository if it doesn't exist
    if ! aws ecr describe-repositories \
        --repository-names "$REPO" \
        --region "$AWS_REGION" >/dev/null 2>&1
    then
        aws ecr create-repository \
            --repository-name "$REPO" \
            --region "$AWS_REGION"
    fi

    # Tag image for ECR
    docker tag "$IMAGE" "$REGISTRY/$REPO:$TAG"

    # Push image
    docker push "$REGISTRY/$REPO:$TAG"

    echo "Successfully pushed: $REPO"
done

echo "All matching application images pushed successfully!"
