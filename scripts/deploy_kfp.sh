#!/bin/bash

# Script to deploy Kubeflow Pipelines (KFP) v2 in standalone mode.
# Run this script from the repository root directory

set -e

echo "Starting KFP v2 standalone deployment..."

# Set the pipeline version
export PIPELINE_VERSION=2.15.0

echo "Deploying cluster-scoped resources..."
kubectl apply -k "github.com/kubeflow/pipelines/manifests/kustomize/cluster-scoped-resources?ref=$PIPELINE_VERSION"
kubectl wait --for condition=established --timeout=60s crd/applications.app.k8s.io

echo "Deploying KFP platform-agnostic environment..."
kubectl apply -k "github.com/kubeflow/pipelines/manifests/kustomize/env/platform-agnostic?ref=$PIPELINE_VERSION"

echo "Waiting for deployment to complete..."
kubectl wait --for=condition=available --timeout=300s deployment/ml-pipeline -n kubeflow

echo "Verifying pods..."
kubectl get pods -n kubeflow
kubectl get pods -n argo

echo "KFP deployment completed successfully!"
echo "To access the UI, run: kubectl port-forward -n kubeflow svc/ml-pipeline-ui 8080:80"
echo "Then open http://localhost:8080 in your browser."