#!/bin/bash

echo "=== Kubernetes 배포 시작 ==="

kubectl apply -f manifests/service-a.yaml
kubectl apply -f manifests/service-b.yaml
kubectl apply -f manifests/service-c.yaml
kubectl apply -f manifests/ingress.yaml

echo "=== 배포 완료 ==="

kubectl get pods -o wide
kubectl get svc
kubectl get ingress
