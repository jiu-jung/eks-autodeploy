#!/bin/bash
source ./00-common-env.sh

echo "=== ECR 로그인 ==="
aws ecr get-login-password --region $AWS_REGION \
 | docker login --username AWS --password-stdin \
   ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com

echo "=== Docker Pull ==="
docker pull $SRC_IMAGE_A
docker pull $SRC_IMAGE_B
docker pull $SRC_IMAGE_C

echo "=== Tagging ==="
docker tag $SRC_IMAGE_A "${SERVICE_A_URI}:latest"
docker tag $SRC_IMAGE_B "${SERVICE_B_URI}:latest"
docker tag $SRC_IMAGE_C "${SERVICE_C_URI}:latest"

echo "=== Pushing to ECR ==="
docker push "${SERVICE_A_URI}:latest"
docker push "${SERVICE_B_URI}:latest"
docker push "${SERVICE_C_URI}:latest"

echo "=== Docker → ECR 업로드 완료 ==="
