#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ENV="${SCRIPT_DIR}/../config/env.sh"

if [ -f "$CONFIG_ENV" ]; then
  source "$CONFIG_ENV"
else
  echo "ERROR: config/env.sh 를 찾을 수 없습니다: $CONFIG_ENV"
  exit 1
fi

echo "============================"
echo "  EKS 클러스터 생성 시작     "
echo "============================"

# 1) EKS 클러스터 생성
eksctl create cluster \
  --name ${EKS_CLUSTER_NAME} \
  --region ${AWS_REGION} \
  --nodegroup-name ${NODE_GROUP_NAME} \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 2 \
  --nodes-max 4 \
  --with-oidc \
  --managed

echo "=== EKS 클러스터 생성 완료 ==="
kubectl get nodes


echo "============================================="
echo "  AWS Load Balancer Controller 설치 준비      "
echo "============================================="

# 2) IAM Policy 파일 다운로드
curl -o iam-policy.json \
https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json

# 3) IAM Policy 생성
aws iam create-policy \
  --policy-name AWSLoadBalancerControllerIAMPolicy \
  --policy-document file://iam-policy.json \
  || echo "IAM Policy already exists. 계속 진행합니다."


echo "====================================="
echo "  ServiceAccount + IAM Role 생성       "
echo "====================================="

eksctl create iamserviceaccount \
  --region ${AWS_REGION} \
  --cluster ${EKS_CLUSTER_NAME} \
  --namespace kube-system \
  --name aws-load-balancer-controller \
  --attach-policy-arn arn:aws:iam::${AWS_ACCOUNT_ID}:policy/AWSLoadBalancerControllerIAMPolicy \
  --override-existing-serviceaccounts \
  --approve


echo "====================================="
echo "  AWS Load Balancer Controller 설치    "
echo "====================================="

helm repo add eks https://aws.github.io/eks-charts
helm repo update

helm upgrade -i aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=${EKS_CLUSTER_NAME} \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set region=${AWS_REGION} \
  --set vpcId=${VPC_ID}

echo "=== Load Balancer Controller 설치 완료 ==="

kubectl get deployment -n kube-system aws-load-balancer-controller
