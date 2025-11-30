#!/bin/bash
source ./00-common-env.sh

mkdir -p manifests

#############################################
# service-a.yaml
#############################################
cat > manifests/service-a.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: service-a
spec:
  replicas: 1
  selector:
    matchLabels:
      app: service-a
  template:
    metadata:
      labels:
        app: service-a
    spec:
      containers:
        - name: service-a
          image: ${SERVICE_A_URI}:latest
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: service-a
spec:
  type: ClusterIP
  selector:
    app: service-a
  ports:
    - port: 80
      targetPort: 80
EOF


#############################################
# service-b.yaml
#############################################
cat > manifests/service-b.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: service-b
spec:
  replicas: 1
  selector:
    matchLabels:
      app: service-b
  template:
    metadata:
      labels:
        app: service-b
    spec:
      containers:
        - name: service-b
          image: ${SERVICE_B_URI}:latest
          args:
            - "-text=Hello from Service B"
          ports:
            - containerPort: 5678
---
apiVersion: v1
kind: Service
metadata:
  name: service-b
spec:
  type: ClusterIP
  selector:
    app: service-b
  ports:
    - port: 80
      targetPort: 5678
EOF


#############################################
# service-c.yaml
#############################################
cat > manifests/service-c.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: service-c
spec:
  replicas: 1
  selector:
    matchLabels:
      app: service-c
  template:
    metadata:
      labels:
        app: service-c
    spec:
      containers:
        - name: service-c
          image: ${SERVICE_C_URI}:latest
          args:
            - "-text=Hello from Service C"
          ports:
            - containerPort: 5678
---
apiVersion: v1
kind: Service
metadata:
  name: service-c
spec:
  type: ClusterIP
  selector:
    app: service-c
  ports:
    - port: 80
      targetPort: 5678
EOF


#############################################
# ingress.yaml
#############################################
cat > manifests/ingress.yaml <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: test-path-routing
  annotations:
    kubernetes.io/ingress.class: alb
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
spec:
  rules:
    - http:
        paths:
          - path: /a
            pathType: Prefix
            backend:
              service:
                name: service-a
                port:
                  number: 80
          - path: /b
            pathType: Prefix
            backend:
              service:
                name: service-b
                port:
                  number: 80
          - path: /c
            pathType: Prefix
            backend:
              service:
                name: service-c
                port:
                  number: 80
EOF

echo "=== YAML manifest 생성 완료 === (manifests/ 폴더)"
