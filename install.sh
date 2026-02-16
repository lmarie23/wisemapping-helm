#!/bin/bash

# WiseMapping Helm Chart Installation Script for Orange Infrastructure
# This script installs the CloudNativePG operator and then deploys WiseMapping
# Configured for Orange's infrastructure with Traefik and exposition operator

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values for Orange infrastructure
NAMESPACE="ospotools-integration"
RELEASE_NAME="wisemapping"
CNPG_NAMESPACE="cnpg-system"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
print_status "Checking prerequisites..."

if ! command_exists helm; then
    print_error "Helm is not installed. Please install Helm first."
    exit 1
fi

if ! command_exists kubectl; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if kubectl can connect to cluster
if ! kubectl cluster-info >/dev/null 2>&1; then
    print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    exit 1
fi

print_status "Prerequisites check passed."

# Install CloudNativePG operator
print_status "Installing CloudNativePG operator..."

# Add CNPG Helm repository
helm repo add cnpg https://cloudnative-pg.github.io/charts >/dev/null 2>&1 || true
helm repo update >/dev/null 2>&1

# Check if CNPG operator is already installed
if kubectl get namespace "$CNPG_NAMESPACE" >/dev/null 2>&1; then
    print_warning "CloudNativePG namespace already exists. Checking if operator is installed..."
    if kubectl get deployment -n "$CNPG_NAMESPACE" cnpg-cloudnative-pg >/dev/null 2>&1; then
        print_status "CloudNativePG operator is already installed."
    else
        print_status "Installing CloudNativePG operator in existing namespace..."
        helm upgrade --install cnpg \
            --namespace "$CNPG_NAMESPACE" \
            cnpg/cloudnative-pg
    fi
else
    print_status "Installing CloudNativePG operator..."
    helm upgrade --install cnpg \
        --namespace "$CNPG_NAMESPACE" \
        --create-namespace \
        cnpg/cloudnative-pg
fi

# Wait for CNPG operator to be ready
print_status "Waiting for CloudNativePG operator to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/cnpg-cloudnative-pg -n "$CNPG_NAMESPACE"

# Create namespace for WiseMapping if it doesn't exist
if ! kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
    print_status "Creating namespace: $NAMESPACE"
    kubectl create namespace "$NAMESPACE"
fi

# Install WiseMapping
print_status "Installing WiseMapping..."
helm upgrade --install "$RELEASE_NAME" . \
    --namespace "$NAMESPACE" \
    --wait \
    --timeout=600s

print_status "WiseMapping installation completed!"

# Display access information
print_status "Getting access information..."
echo ""
echo "=== WiseMapping Installation Summary (Orange Infrastructure) ==="
echo "Namespace: $NAMESPACE"
echo "Release: $RELEASE_NAME"
echo "Infrastructure: Orange DI-DOS"
echo ""

# Check if ingress is enabled
if kubectl get ingress -n "$NAMESPACE" "$RELEASE_NAME" >/dev/null 2>&1; then
    echo "Ingress is configured with Traefik:"
    kubectl get ingress -n "$NAMESPACE" "$RELEASE_NAME"
    echo ""
    echo "Application URL: https://wisemapping.di-dos.tech.orange"
else
    echo "To access WiseMapping, use port-forward:"
    echo "kubectl port-forward -n $NAMESPACE svc/$RELEASE_NAME 8080:80"
    echo "Then visit: http://localhost:8080"
fi

# Check exposition status
if kubectl get exposition -n "$NAMESPACE" "$RELEASE_NAME-cav-gin" >/dev/null 2>&1; then
    echo ""
    echo "Orange Exposition is configured:"
    kubectl get exposition -n "$NAMESPACE" "$RELEASE_NAME-cav-gin"
fi

echo ""
echo "Default credentials:"
echo "  User: test@wisemapping.org / password"
echo "  Admin: admin@wisemapping.org / testAdmin123"
echo ""
echo "Orange Infrastructure Components:"
echo "  - Docker Registry: dockerproxy.repos.tech.orange"
echo "  - Ingress Controller: Traefik"
echo "  - Load Balancer: Orange Exposition Operator"
echo "  - Domain: di-dos.tech.orange"
echo ""

print_status "Installation completed successfully!"