# WiseMapping Helm Chart

This Helm chart deploys WiseMapping, a web-based mind mapping application, along with a PostgreSQL database using the CloudNativePG (CNPG) operator.

## Prerequisites

- Kubernetes 1.19+
- Helm 3.2.0+
- CloudNativePG operator installed in the cluster

## Installing the CloudNativePG Operator

Before installing this chart, you need to install the CloudNativePG operator:

```bash
helm repo add cnpg https://cloudnative-pg.github.io/charts
helm upgrade --install cnpg \
  --namespace cnpg-system \
  --create-namespace \
  cnpg/cloudnative-pg
```

## Installing the Chart

To install the chart with the release name `wisemapping`:

```bash
helm install wisemapping ./wisemapping-helm --namespace wisemapping --create-namespace
```

The command deploys WiseMapping on the Kubernetes cluster with the default configuration. The [Parameters](#parameters) section lists the parameters that can be configured during installation.

## Uninstalling the Chart

To uninstall/delete the `wisemapping` deployment:

```bash
helm delete wisemapping --namespace wisemapping
```

The command removes all the Kubernetes components associated with the chart and deletes the release.

## Configuration Examples

This chart includes several configuration examples for different deployment scenarios:

- [`examples/mail-values.yaml`](examples/mail-values.yaml) - Configuration with email functionality and proxy settings
- [`examples/oauth2-values.yaml`](examples/oauth2-values.yaml) - OAuth2 authentication with various providers (Google, GitHub, Azure)
- [`examples/production-values.yaml`](examples/production-values.yaml) - Production-ready configuration with high availability

To use an example configuration:

```bash
helm install wisemapping ./wisemapping-helm \
  --namespace wisemapping \
  --create-namespace \
  -f examples/production-values.yaml
```

## Parameters

### Global parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `replicaCount`           | Number of WiseMapping replicas to deploy       | `1`   |
| `namespace`              | Namespace where the application will be deployed | `""` |

### Image parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `image.repository`       | WiseMapping image repository                    | `wisemapping/wisemapping` |
| `image.pullPolicy`       | WiseMapping image pull policy                   | `IfNotPresent` |
| `image.tag`              | WiseMapping image tag                           | `"6.0.6"` |
| `imagePullSecrets`       | Docker registry secret names as an array       | `[]` |

### Service Account parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `serviceAccount.create`  | Specifies whether a service account should be created | `true` |
| `serviceAccount.annotations` | Annotations to add to the service account   | `{}` |
| `serviceAccount.name`    | The name of the service account to use         | `""` |

### Pod parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `podAnnotations`         | Annotations to add to the pod                   | `{}` |
| `podSecurityContext`     | Pod security context                           | `{}` |
| `securityContext`        | Container security context                     | `{}` |

### Service parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `service.type`           | Kubernetes service type                        | `ClusterIP` |
| `service.port`           | Kubernetes service port                        | `80` |

### Ingress parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `ingress.enabled`        | Enable ingress record generation               | `false` |
| `ingress.className`      | IngressClass that will be used                 | `""` |
| `ingress.annotations`    | Additional annotations for the Ingress resource | `{}` |
| `ingress.hosts`          | An array with hosts and paths                  | `[{"host": "wisemapping.local", "paths": [{"path": "/", "pathType": "Prefix"}]}]` |
| `ingress.tls`            | TLS configuration for ingress                  | `[]` |



### Resource parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `resources.limits.cpu`   | CPU resource limits                            | `1000m` |
| `resources.limits.memory` | Memory resource limits                         | `1Gi` |
| `resources.requests.cpu` | CPU resource requests                          | `250m` |
| `resources.requests.memory` | Memory resource requests                    | `512Mi` |

### Autoscaling parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `autoscaling.enabled`    | Enable Horizontal Pod Autoscaler               | `false` |
| `autoscaling.minReplicas` | Minimum number of WiseMapping replicas        | `1` |
| `autoscaling.maxReplicas` | Maximum number of WiseMapping replicas        | `100` |
| `autoscaling.targetCPUUtilizationPercentage` | Target CPU utilization percentage | `80` |

### WiseMapping specific parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `wisemapping.javaOpts`   | Java options for the application               | `"-Xmx1024m -Xms512m"` |
| `wisemapping.dataDir`    | Data directory for logs                        | `"/var/log/supervisor"` |
| `wisemapping.config.app.admin.user` | Admin user email                    | `"admin@wisemapping.org"` |
| `wisemapping.config.app.mail.enabled` | Enable mail functionality           | `false` |
| `wisemapping.config.app.mail.senderEmail` | Sender email address            | `"noreply@wisemapping.org"` |
| `wisemapping.config.app.site.ui-base-url` | UI base URL                     | `"http://wisemapping.local"` |
| `wisemapping.config.app.site.api-base-url` | API base URL                   | `"http://wisemapping.local"` |

### PostgreSQL parameters

| Name                      | Description                                     | Value |
| ------------------------- | ----------------------------------------------- | ----- |
| `postgresql.enabled`     | Enable PostgreSQL deployment                   | `true` |
| `postgresql.name`        | PostgreSQL cluster name                        | `"wisemapping-postgresql"` |
| `postgresql.instances`   | Number of PostgreSQL instances                 | `1` |
| `postgresql.database`    | PostgreSQL database name                       | `"wisemapping"` |
| `postgresql.username`    | PostgreSQL username                            | `"wisemapping"` |
| `postgresql.storage.size` | PostgreSQL storage size                        | `"8Gi"` |

## Advanced Configuration

### OAuth2 Authentication

WiseMapping supports OAuth2 authentication with various providers. See [`examples/oauth2-values.yaml`](examples/oauth2-values.yaml) for configuration examples with:

- Google OAuth2
- GitHub OAuth2
- Microsoft Azure AD
- Custom OAuth2 providers

### Email Configuration

To enable email functionality, configure SMTP settings in your values file. See [`examples/mail-values.yaml`](examples/mail-values.yaml) for a complete example.

### Proxy Configuration

For enterprise environments behind corporate proxies, you can configure HTTP/HTTPS proxy settings. See the examples directory for configuration details.

### Production Deployment

For production deployments, consider:

- High availability with multiple replicas
- Resource limits and requests
- Horizontal Pod Autoscaling
- TLS/SSL configuration
- Security contexts
- Network policies
- Monitoring and logging
- Backup strategies

See [`examples/production-values.yaml`](examples/production-values.yaml) for a comprehensive production configuration.

## Security Considerations

### Secrets Management

For production deployments, use Kubernetes secrets instead of storing sensitive values directly in values files:

```bash
# Create secret for database password
kubectl create secret generic wisemapping-db-secret \
  --from-literal=password=your-secure-password

# Create secret for mail configuration
kubectl create secret generic wisemapping-mail-secret \
  --from-literal=password=your-smtp-password

# Create secret for OAuth2 client secrets
kubectl create secret generic wisemapping-oauth2-secrets \
  --from-literal=google-client-secret=your-google-secret \
  --from-literal=github-client-secret=your-github-secret
```

### Network Security

Consider implementing:

- Network policies to restrict traffic
- Pod security policies/Pod Security Standards
- Service mesh for advanced traffic management
- Regular security scanning

## Troubleshooting

### Common Issues

1. **PostgreSQL connection issues**: Ensure the CloudNativePG operator is installed and running
2. **Ingress not working**: Check your ingress controller configuration and DNS settings
3. **OAuth2 authentication failures**: Verify client IDs, secrets, and redirect URIs
4. **Email not working**: Check SMTP configuration and network connectivity

### Debugging

To debug issues:

```bash
# Check pod status
kubectl get pods -n wisemapping

# Check pod logs
kubectl logs -n wisemapping deployment/wisemapping

# Check PostgreSQL cluster status
kubectl get cluster -n wisemapping

# Check ingress status
kubectl get ingress -n wisemapping
```

## Contributing

Contributions are welcome! Please read the contributing guidelines and submit pull requests to the repository.

## License

This Helm chart is licensed under the Apache License 2.0. See [LICENSE](LICENSE) for the full license text.

## Support

For support and questions:

- Visit the [WiseMapping website](https://www.wisemapping.com/)
- Check the [GitHub repository](https://github.com/wisemapping/wisemapping)
- Review the [documentation](https://www.wisemapping.com/docs/)

## Changelog

### Version 1.0.0

- Initial open source release
- Generic configuration without vendor-specific settings
- Comprehensive examples for different deployment scenarios
- Production-ready configuration options
- Apache 2.0 license