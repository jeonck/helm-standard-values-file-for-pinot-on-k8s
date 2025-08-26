# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose
This repository contains Helm charts and standard values files for deploying Apache Pinot on Kubernetes.

## Expected Structure
Based on the repository name, this will likely contain:
- Helm chart templates for Pinot components (controller, broker, server, minion)
- Standard values.yaml files for different deployment scenarios
- Kubernetes manifests and configurations
- Documentation for Pinot deployment patterns

## Development Commands
Since this is a Helm-focused repository, common commands will likely include:
- `helm template` - Generate Kubernetes manifests from templates
- `helm lint` - Validate chart syntax and structure
- `helm install` - Deploy charts to Kubernetes
- `kubectl apply` - Apply generated manifests
- `kubectl get pods` - Check deployment status

## Architecture Notes
Apache Pinot typically requires several components:
- Zookeeper for coordination
- Pinot Controller for cluster management
- Pinot Broker for query routing
- Pinot Server for data storage and processing
- Pinot Minion for offline data ingestion

Values files should be organized by environment (dev, staging, production) and deployment scale.