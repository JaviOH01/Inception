*This project has been created as part of the 42 curriculum by frorella.*

## Description

**Inception** is a Docker-based infrastructure project that demonstrates containerization and orchestration concepts. The project sets up a complete WordPress environment using Docker containers for Nginx, WordPress, and MariaDB, all coordinated through Docker Compose.

### Project Goal

The objective of Inception is to understand and implement:
- Docker containerization and best practices
- Multi-container orchestration with Docker Compose
- Networking between containers
- Volume management for persistent data
- SSL/TLS configuration with Nginx
- Environment-based configuration management

This project provides a real-world example of how to deploy a web application stack in a containerized environment, making it reproducible across different machines and environments.

## Instructions

### Prerequisites

- Docker installed (version 20.10+)
- Docker Compose installed (version 1.29+)
- Make command available
- A `.env` file with required environment variables (see Configuration section)

### Configuration

Create a `.env` file in your home directory (`~/.env`) with the following variables:

```
USER=<your_username>
DOMAIN_NAME=<your_domain>.42.fr
MYSQL_ROOT_PASSWORD=<secure_password>
MYSQL_DATABASE=<database_name>
MYSQL_USER=<mysql_user>
MYSQL_PASSWORD=<secure_password>
WP_TITLE=<site_title>
WP_ADMIN_USER=<admin_username>
WP_ADMIN_PASSWORD=<secure_password>
WP_ADMIN_EMAIL=<admin_email>
WP_USER=<regular_user>
WP_USER_PASSWORD=<secure_password>
WP_USER_EMAIL=<user_email>
```

### Build and Run

**Start the infrastructure:**
```bash
make build
```

**Start without rebuilding:**
```bash
make all
```

**Stop the infrastructure:**
```bash
make down
```

**Rebuild from scratch:**
```bash
make re
```

**Clean up containers and images:**
```bash
make clean
```

**Full cleanup (including all data):**
```bash
make fclean
```

### Access

Once running, access the services at:
- **WordPress**: `https://<domain_name>` (HTTPS only, port 443)
- **Nginx**: Listens on port 443 with self-signed SSL certificate

## Project Description

### Docker Architecture Overview

The Inception project consists of three main containerized services:

1. **Nginx** (Web Server)
   - Serves as the entry point for all traffic
   - Handles SSL/TLS encryption
   - Reverse proxy to WordPress
   - Uses a self-signed certificate for HTTPS

2. **WordPress** (Application)
   - PHP-based content management system
   - Connected to MariaDB for data persistence
   - Configured with WP-CLI for automated setup

3. **MariaDB** (Database)
   - Relational database for WordPress
   - Persistent data storage via Docker volumes
   - Internal network communication only (not exposed to host)

### Design Choices

#### 1. Virtual Machines vs Docker

| Aspect | Virtual Machines | Docker |
|--------|------------------|--------|
| **Overhead** | Heavy (full OS for each VM) | Lightweight (shared kernel) |
| **Startup Time** | Minutes | Seconds |
| **Resource Usage** | High (GB per VM) | Low (MB per container) |
| **Isolation** | Complete isolation | Process-level isolation |
| **Use Case** | Full OS environments | Microservices, rapid deployment |

**Choice**: Docker is used because it provides efficient containerization for microservices, rapid deployment, and resource efficiency. The overhead of virtual machines would be unnecessary for this application stack.

#### 2. Secrets vs Environment Variables

| Aspect | Secrets | Environment Variables |
|--------|---------|----------------------|
| **Security** | Encrypted, secure storage | Plain text, visible in processes |
| **Use Case** | Sensitive data (passwords, keys) | Configuration, non-sensitive settings |
| **Scope** | Limited to authorized services | Accessible to all processes |
| **Rotation** | Easier to manage and update | Requires container restart |

**Choice**: Environment variables (via `.env` file) are used for simplicity in development. In production, Docker Secrets or external secret management systems (HashiCorp Vault, AWS Secrets Manager) should be implemented. The `.env` file should never be committed to version control and must be gitignored.

#### 3. Docker Network vs Host Network

| Aspect | Docker Network | Host Network |
|--------|----------------|--------------|
| **Isolation** | Services are isolated | Services share host network |
| **Internal Communication** | Via container names on custom network | Via localhost/host IP |
| **Port Binding** | Explicit mapping required | Direct port access |
| **Security** | Better isolation by default | Less secure, all ports exposed |
| **Performance** | Minimal overhead | Slightly faster (no NAT) |

**Choice**: Custom Docker network (bridge network named "inception") is used to provide:
- Service isolation
- Container name resolution (DNS)
- Internal communication without port mapping
- Only Nginx exposes port 443 to the host
- MariaDB remains internal, accessible only to WordPress

#### 4. Docker Volumes vs Bind Mounts

| Aspect | Docker Volumes | Bind Mounts |
|--------|----------------|------------|
| **Management** | Docker-managed | Host filesystem path |
| **Performance** | Optimized for Docker | Direct filesystem access |
| **Portability** | More portable across hosts | Path-dependent |
| **Permissions** | Managed by Docker | Host filesystem permissions |
| **Data Location** | `/var/lib/docker/volumes/` | Any host path |

**Choice**: Bind mounts are used for persistent data:
- `mariadb_data`: Bind mounted to `~/data/mariadb`
- `wp_data`: Bind mounted to `~/data/wordpress`

**Rationale**:
- Easy access to data on the host system
- Simple backup and restore procedures
- Clear visibility of data storage location
- Facilitates development and debugging

### Service Dependencies and Communication

```
User (HTTPS on 443)
    ↓
[Nginx Container]
    ↓
[WordPress Container] ← [MariaDB Container]
```

- **Nginx** → **WordPress**: Via custom bridge network
- **WordPress** → **MariaDB**: Via custom bridge network
- **Host** → **Nginx**: Port 443 (only exposed port)

## Resources

### Docker Documentation
- [Docker Official Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

### Container Security
- [OWASP Container Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)
- [Docker Security Official Guide](https://docs.docker.com/engine/security/)

### Web Server Configuration
- [Nginx Official Documentation](https://nginx.org/en/docs/)
- [SSL/TLS Best Practices](https://wiki.mozilla.org/Security/Guidelines/Web_Security)

### WordPress and Databases
- [WordPress Hosting Setup Guide](https://wordpress.org/support/article/how-to-install-wordpress/)
- [MariaDB Official Documentation](https://mariadb.com/docs/)
- [WP-CLI Commands](https://developer.wordpress.org/cli/commands/)

### Related Concepts
- [Microservices Architecture](https://microservices.io/)
- [Infrastructure as Code (IaC)](https://www.terraform.io/use-cases/infrastructure-as-code)
- [DevOps Best Practices](https://www.atlassian.com/devops)

### AI Usage

AI was used to assist with the following aspects of this project:

**Tasks and Project Parts**:
1. **Dockerfile Optimization**: AI provided guidance on multi-stage builds and layer optimization for minimal image sizes
2. **Docker Compose Configuration**: AI assisted in structuring the compose file with proper service dependencies and volume configurations
3. **Nginx Configuration**: AI helped create an efficient SSL/TLS configuration and reverse proxy setup
4. **WordPress Setup Automation**: AI provided shell script solutions for automated WordPress installation via WP-CLI
5. **Environment Configuration**: AI suggested best practices for managing environment variables and secrets
6. **Documentation**: AI assisted in structuring this README with comprehensive explanations of Docker concepts and design choices

**Specific Parts**:
- Configuration templates and examples
- Makefile targets and best practices
- Docker network and volume strategy documentation
- Comparison tables for architectural decisions
- Troubleshooting guidance and optimization tips

---

## Troubleshooting

### Port 443 Already in Use
```bash
sudo lsof -i :443
# Kill the process occupying the port or change port mapping in docker-compose.yml
```

### Permission Denied on Data Directories
```bash
sudo chmod -R 777 ~/data/
```

### Container Won't Start
```bash
docker-compose -f ./srcs/docker-compose.yml logs <service_name>
```

### SSL Certificate Issues
The self-signed certificate is generated automatically. Accept the security warning in your browser to proceed.

---

*Last Updated: April 2026*
