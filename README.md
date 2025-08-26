# Apache Pinot Helm Chart

This Helm chart deploys Apache Pinot on Kubernetes with best practices and production-ready configurations.

## Overview

Apache Pinot is a real-time distributed OLAP datastore designed to answer OLAP queries with low latency. This chart provides a complete deployment solution for Pinot on Kubernetes including:

- Pinot Controller
- Pinot Broker  
- Pinot Server
- Zookeeper (optional, can use external)

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- Persistent Volume provisioner support in the underlying infrastructure

## Installation

### Add Helm Repository

```bash
# Add the repository (when published)
helm repo add pinot-helm https://your-repo-url.com
helm repo update
```

### Install Chart

```bash
# Install with default values
helm install my-pinot pinot-helm/pinot

# Install with custom values
helm install my-pinot pinot-helm/pinot -f custom-values.yaml

# Install in specific namespace
helm install my-pinot pinot-helm/pinot --namespace pinot --create-namespace
```

## Configuration

### Basic Configuration

The following table lists commonly configured parameters:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `controller.enabled` | Enable Pinot Controller | `true` |
| `broker.enabled` | Enable Pinot Broker | `true` |
| `server.enabled` | Enable Pinot Server | `true` |
| `minion.enabled` | Enable Pinot Minion | `false` |
| `zookeeper.enabled` | Enable built-in Zookeeper | `true` |
| `cluster.name` | Pinot cluster name | `pinot-cluster` |

### Resource Configuration

Configure resources for each component:

```yaml
controller:
  resources:
    requests:
      memory: 1Gi
      cpu: 500m
    limits:
      memory: 2Gi
      cpu: 1000m

broker:
  resources:
    requests:
      memory: 2Gi
      cpu: 1000m
    limits:
      memory: 4Gi
      cpu: 2000m

server:
  resources:
    requests:
      memory: 4Gi
      cpu: 2000m
    limits:
      memory: 8Gi
      cpu: 4000m
```

### Persistence Configuration

Configure persistent storage:

```yaml
controller:
  persistence:
    enabled: true
    size: 10Gi
    storageClass: "fast-ssd"

server:
  persistence:
    enabled: true
    size: 50Gi
    storageClass: "fast-ssd"
```

### External Zookeeper

To use an external Zookeeper cluster:

```yaml
zookeeper:
  enabled: false
  external:
    servers: "zk1:2181,zk2:2181,zk3:2181"
```

### Ingress Configuration

Enable ingress for web UI access:

```yaml
controller:
  ingress:
    enabled: true
    className: "nginx"
    hosts:
      - host: pinot-controller.example.com
        paths:
          - path: /
            pathType: Prefix

broker:
  ingress:
    enabled: true
    className: "nginx"
    hosts:
      - host: pinot-broker.example.com
        paths:
          - path: /
            pathType: Prefix
```

## Scaling

### Horizontal Scaling

Scale components by adjusting replica counts:

```yaml
controller:
  replicaCount: 1  # Usually keep at 1

broker:
  replicaCount: 3  # Scale based on query load

server:
  replicaCount: 6  # Scale based on data volume
```

### Vertical Scaling

Adjust resources based on your workload:

```bash
# Update resources via helm upgrade
helm upgrade my-pinot pinot-helm/pinot --set server.resources.requests.memory=8Gi
```

## Monitoring

Enable Prometheus monitoring:

```yaml
serviceMonitor:
  enabled: true
  interval: 30s
  namespace: monitoring
```

## Production Considerations

### Security

- Enable security contexts for all pods
- Use network policies to restrict traffic
- Configure RBAC appropriately

### High Availability

- Run multiple broker replicas
- Use pod anti-affinity for servers
- Configure appropriate resource requests/limits

### Storage

- Use fast SSD storage classes
- Size volumes appropriately for your data
- Consider backup strategies

## Troubleshooting

### Common Issues

1. **Pods stuck in Pending state**
   - Check resource requests vs cluster capacity
   - Verify storage class availability
   - Check node selectors and taints

2. **Connection issues between components**
   - Verify Zookeeper connectivity
   - Check service DNS resolution
   - Review network policies

3. **Performance issues**
   - Monitor JVM heap usage
   - Adjust JVM settings via `jvmOpts`
   - Scale broker/server replicas

### Useful Commands

```bash
# Check pod status
kubectl get pods -n pinot

# View logs
kubectl logs -n pinot deployment/my-pinot-controller
kubectl logs -n pinot deployment/my-pinot-broker
kubectl logs -n pinot statefulset/my-pinot-server

# Port forward to access UI
kubectl port-forward -n pinot svc/my-pinot-controller 9000:9000

# Check Pinot cluster status
curl http://localhost:9000/health
```

## Upgrading

### Helm Chart Upgrades

```bash
# Upgrade to latest version
helm repo update
helm upgrade my-pinot pinot-helm/pinot

# Upgrade with new values
helm upgrade my-pinot pinot-helm/pinot -f new-values.yaml
```

### Pinot Version Upgrades

Update the image tag in your values:

```yaml
image:
  tag: "0.13.0"  # New version
```

Then upgrade:

```bash
helm upgrade my-pinot pinot-helm/pinot --set image.tag=0.13.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall my-pinot -n pinot

# Clean up persistent volumes (if needed)
kubectl delete pvc -n pinot -l app.kubernetes.io/name=pinot
```

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests to our repository.

## License

This Helm chart is licensed under the Apache License 2.0.

## Support

For issues related to this Helm chart, please open an issue in our GitHub repository.

For Apache Pinot specific questions, refer to the [official documentation](https://docs.pinot.apache.org/).