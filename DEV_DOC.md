# DEV_DOC.md — Developer Documentation

## Overview

This document provides comprehensive guidance for developers who need to set up, build, deploy, and maintain the Inception project. It covers everything from initial environment configuration to container management and data persistence.

---

## Part 1: Environment Setup from Scratch

### Prerequisites

Before starting, ensure you have the following installed on your system:

**Required Software:**
- Docker (version 20.10 or higher)
  ```bash
  docker --version
  ```
  
- Docker Compose (version 1.29 or higher)
  ```bash
  docker-compose --version
  ```
  
- GNU Make
  ```bash
  make --version
  ```
  
- Git
  ```bash
  git --version
  ```

**System Requirements:**
- At least 2GB free disk space
- Linux, macOS, or Windows (with WSL2)
- Sudo/root access for volume management
- Port 443 available (not in use)

**Optional Development Tools:**
- `curl` or `wget` for testing endpoints
- Text editor or IDE (VS Code, Sublime, Vim, etc.)
- `docker-compose` CLI completion (for convenience)

### Cloning and Initial Setup

```bash
# Clone the repository
git clone <repository-url> inception
cd inception

# Verify the project structure
ls -la
```

Expected structure:
```
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        ├── nginx/
        └── wordpress/
```

### Configuration Files Setup

#### 1. Create Environment File (`.env`)

The `.env` file stores all sensitive configuration. It must be placed in your home directory:

```bash
# Create and edit the environment file
nano ~/.env
```

**Template for `.env` file:**
```bash
# System Configuration
USER=<your_username>
DOMAIN_NAME=<your_domain>.42.fr

# Database Configuration
MYSQL_ROOT_PASSWORD=<strong_root_password>
MYSQL_DATABASE=wordpress
MYSQL_USER=wordpress_user
MYSQL_PASSWORD=<strong_user_password>

# WordPress Configuration
WP_TITLE=My Awesome Site
WP_ADMIN_USER=admin
WP_ADMIN_PASSWORD=<strong_admin_password>
WP_ADMIN_EMAIL=admin@example.com
WP_USER=regular_user
WP_USER_PASSWORD=<strong_user_password>
WP_USER_EMAIL=user@example.com
```

**Security Best Practices:**
- Use strong passwords (minimum 12 characters, mixed case, numbers, symbols)
- Never commit `.env` to version control
- Ensure `.env` permissions are restrictive: `chmod 600 ~/.env`
- Rotate credentials periodically in production
- Use different passwords for root, WordPress, and regular users

#### 2. Prepare Data Directories

The project uses bind mounts to persist data on the host system:

```bash
# Create data directories
mkdir -p ~/data/mariadb
mkdir -p ~/data/wordpress

# Set permissions
chmod 755 ~/data/mariadb
chmod 755 ~/data/wordpress

# Verify creation
ls -la ~/data/
```

These directories are where persistent data will be stored:
- `~/data/mariadb/` — MySQL database files
- `~/data/wordpress/` — WordPress application files

#### 3. Verify Configuration

Before building, verify your setup:

```bash
# Check environment file
cat ~/.env | grep -E "USER|DOMAIN_NAME|MYSQL_ROOT_PASSWORD"

# Check Docker installation
docker info | head -5

# Check compose version
docker-compose --version

# Test connectivity
docker ps
```

---

## Part 2: Building and Launching the Project

### Understanding the Makefile

The project uses a Makefile for convenient management. Key targets:

| Target | Command | Purpose |
|--------|---------|---------|
| `all` | `make all` | Start services (requires existing images) |
| `build` | `make build` | Build images and start services |
| `down` | `make down` | Stop all services |
| `re` | `make re` | Rebuild and restart everything |
| `clean` | `make clean` | Clean up containers and prune images |
| `fclean` | `make fclean` | Full cleanup including all data |

### Building the Project

**First-time build:**
```bash
cd ~/inception
make build
```

This command will:
1. Create data directories if they don't exist
2. Build Docker images for nginx, wordpress, and mariadb
3. Create and start containers
4. Initialize the database
5. Configure WordPress

**Expected output (sample):**
```
Building Inception configuration...
Creating network "inception_inception" with driver "bridge"
Building mariadb ... done
Building wordpress ... done
Building nginx ... done
Creating mariadb ... done
Creating wordpress ... done
Creating nginx ... done
```

**Typical build time:** 2-5 minutes (first run takes longer due to image building)

### Launching Services

**After the project is built, use these commands:**

```bash
# Start services (uses cached images)
make all

# Or use docker-compose directly
docker-compose -f ./srcs/docker-compose.yml up -d

# Start with rebuild
make build

# Start with complete rebuild
make re
```

### Verifying Launch Success

```bash
# Check running containers
docker ps

# Check logs
docker-compose -f ./srcs/docker-compose.yml logs

# Wait for WordPress to be ready (30-60 seconds)
sleep 30

# Test connectivity
curl -k https://localhost 2>/dev/null | head -20
```

---

## Part 3: Container and Volume Management

### Docker Compose Commands

**Basic container management:**

```bash
# View all services
docker-compose -f ./srcs/docker-compose.yml config

# View running containers
docker ps -a

# View container status
docker-compose -f ./srcs/docker-compose.yml ps

# View service logs
docker-compose -f ./srcs/docker-compose.yml logs -f
docker-compose -f ./srcs/docker-compose.yml logs wordpress
docker-compose -f ./srcs/docker-compose.yml logs mariadb
docker-compose -f ./srcs/docker-compose.yml logs nginx

# Stop a specific service
docker-compose -f ./srcs/docker-compose.yml stop wordpress

# Start a specific service
docker-compose -f ./srcs/docker-compose.yml start wordpress

# Restart a service
docker-compose -f ./srcs/docker-compose.yml restart wordpress

# Stop all services
docker-compose -f ./srcs/docker-compose.yml down

# Remove a container (must be stopped first)
docker-compose -f ./srcs/docker-compose.yml rm wordpress
```

### Container Inspection

**Inspect a running container:**

```bash
# Get container details
docker inspect wordpress

# Execute commands inside container
docker-compose -f ./srcs/docker-compose.yml exec wordpress bash
docker-compose -f ./srcs/docker-compose.yml exec mariadb bash
docker-compose -f ./srcs/docker-compose.yml exec nginx bash

# Check container resource usage
docker stats wordpress
docker stats mariadb
docker stats nginx

# View container logs with timestamps
docker-compose -f ./srcs/docker-compose.yml logs --timestamps
```

### Volume Management

**Understanding the volumes:**

```bash
# List all volumes
docker volume ls

# Inspect a volume
docker volume inspect inception_mariadb_data
docker volume inspect inception_wp_data

# View volume location
docker inspect -f '{{ .Mounts }}' wordpress
docker inspect -f '{{ .Mounts }}' mariadb
```

**Direct file access (bind mounts):**

```bash
# List WordPress files
ls -la ~/data/wordpress/
find ~/data/wordpress/ -type f | head -20

# List database files
ls -la ~/data/mariadb/
du -sh ~/data/mariadb/

# Check permissions
stat ~/data/wordpress/
stat ~/data/mariadb/

# Fix permissions if needed
sudo chmod -R 755 ~/data/
```

**Cleaning up volumes:**

```bash
# Remove unused volumes
docker volume prune

# Remove specific volume (containers must be stopped)
docker volume rm inception_mariadb_data

# Remove all volumes
docker volume prune -f
```

---

## Part 4: Data Location and Persistence

### Project Data Structure

**Host filesystem structure:**

```
~/ (home directory)
├── data/                          # Persistent data root
│   ├── mariadb/                   # Database files
│   │   ├── wordpress/             # WordPress database
│   │   ├── mysql/                 # System databases
│   │   └── ...
│   └── wordpress/                 # WordPress application
│       ├── wp-admin/
│       ├── wp-content/
│       │   ├── plugins/
│       │   ├── themes/
│       │   └── uploads/
│       ├── wp-includes/
│       ├── wp-config.php
│       └── index.php
└── .env                           # Configuration file
```

### Database Persistence

**Database files are stored in:**
```
~/data/mariadb/
```

**Key database files:**
- `wordpress/` — WordPress database files
- `mysql/` — System metadata
- `ibdata1` — InnoDB storage
- `ib_logfile0`, `ib_logfile1` — Transaction logs

**Backup database:**
```bash
# Export database to SQL file
docker-compose -f ./srcs/docker-compose.yml exec mariadb mysqldump \
  -u root -p$MYSQL_ROOT_PASSWORD wordpress > ~/backup_wordpress.sql

# Import database from SQL file
docker-compose -f ./srcs/docker-compose.yml exec -T mariadb mysql \
  -u root -p$MYSQL_ROOT_PASSWORD wordpress < ~/backup_wordpress.sql

# Check database size
du -sh ~/data/mariadb/
```

### WordPress Application Persistence

**Application files are stored in:**
```
~/data/wordpress/
```

**Key directories:**
- `wp-content/uploads/` — User-uploaded media
- `wp-content/plugins/` — Installed plugins
- `wp-content/themes/` — Installed themes
- `wp-config.php` — WordPress configuration
- `wp-content/backup*` — Backup files (if created)

**Backup WordPress files:**
```bash
# Compress WordPress directory
tar -czf ~/backup_wordpress_$(date +%Y%m%d).tar.gz ~/data/wordpress/

# Backup specific directories
cp -r ~/data/wordpress/wp-content/uploads ~/backup_uploads_$(date +%Y%m%d)
```

### Volume Mounting Details

From `docker-compose.yml`:

```yaml
volumes:
  mariadb_data:
    driver: local
    driver_opts:
      o: bind
      type: none
      device: /home/${USER}/data/mariadb
  wp_data:
    driver: local
    driver_opts:
      o: bind
      type: none
      device: /home/${USER}/data/wordpress
```

**What this means:**
- **Bind mounts** create a connection between host directory and container directory
- Data is **directly written to the host filesystem** (`~/data/`)
- Changes in the container are **immediately visible on the host**
- Data persists **after container stops** (no data loss)
- Data is **independent of Docker volumes** system

### Data Persistence Workflow

```
┌─────────────────────────────────────────────────────────────┐
│                     Inception Stack                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  WordPress Container ←→ ~/data/wordpress/ (Host)            │
│  (wp-content, plugins, uploads)                             │
│                                                             │
│  MariaDB Container ←→ ~/data/mariadb/ (Host)                │
│  (Database files)                                           │
│                                                             │
│  Nginx Container (Stateless - no persistence)               │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Part 5: Development Workflows

### Making Changes to Configuration

**To modify Nginx configuration:**

1. Edit: `./srcs/requirements/nginx/conf/nginx.conf`
2. Rebuild: `make re`
3. Verify: `curl -k https://localhost -v`

**To modify WordPress setup:**

1. Edit: `./srcs/requirements/wordpress/tools/wordpress.sh`
2. Remove existing data: `make fclean`
3. Rebuild: `make build`

**To modify database initialization:**

1. Edit: `./srcs/requirements/mariadb/tools/init.sh`
2. Clean and rebuild: `make re`

### Debugging Tips

**View detailed logs:**
```bash
# Continuous log output
docker-compose -f ./srcs/docker-compose.yml logs -f

# Logs for specific service with timestamps
docker-compose -f ./srcs/docker-compose.yml logs -f --timestamps mariadb
```

**Interactive debugging:**
```bash
# Access WordPress container shell
docker-compose -f ./srcs/docker-compose.yml exec wordpress bash

# Access MariaDB container shell
docker-compose -f ./srcs/docker-compose.yml exec mariadb bash

# Check network connectivity between containers
docker-compose -f ./srcs/docker-compose.yml exec wordpress \
  ping -c 4 mariadb

# Test database connection from WordPress
docker-compose -f ./srcs/docker-compose.yml exec wordpress \
  mysql -h mariadb -u wordpress_user -p$MYSQL_PASSWORD wordpress
```

**Performance monitoring:**
```bash
# Real-time resource usage
docker stats --no-stream

# Check disk usage
du -sh ~/data/*
```

### Common Development Tasks

**Reset database (keep WordPress files):**
```bash
make down
sudo rm -rf ~/data/mariadb/*
make build
```

**Reset WordPress (keep database):**
```bash
make down
sudo rm -rf ~/data/wordpress/*
make build
```

**Full reset:**
```bash
make fclean
make build
```

**Update environment variables:**
```bash
# Edit .env
nano ~/.env

# Restart affected services
docker-compose -f ./srcs/docker-compose.yml restart wordpress mariadb
```

---

## Part 6: Troubleshooting and Advanced Topics

### Common Issues

**Containers fail to start:**
```bash
docker-compose -f ./srcs/docker-compose.yml logs
# Look for specific error messages
```

**Port 443 already in use:**
```bash
# Find process using port
sudo lsof -i :443

# Kill process or change port mapping
sudo kill -9 <PID>
```

**Permission denied errors:**
```bash
# Fix data directory permissions
sudo chmod -R 755 ~/data/
sudo chown -R $USER:$USER ~/data/
```

**Database connection errors:**
```bash
# Verify database is running
docker-compose -f ./srcs/docker-compose.yml logs mariadb

# Test connection
docker-compose -f ./srcs/docker-compose.yml exec wordpress \
  mysql -h mariadb -u wordpress_user -p$MYSQL_PASSWORD -e "SELECT 1;"
```

### Advanced Docker Commands

```bash
# Build specific service
docker-compose -f ./srcs/docker-compose.yml build mariadb

# Run command without starting service
docker-compose -f ./srcs/docker-compose.yml run --rm wordpress bash

# Execute with no TTY
docker-compose -f ./srcs/docker-compose.yml exec -T wordpress command

# View image layers
docker history inception_wordpress

# Copy files from container
docker cp wordpress:/var/www/html/wp-config.php ./

# Prune all unused Docker resources
docker system prune -a --volumes
```

### Environment Variable Expansion

The project uses `${USER}` in docker-compose.yml. This expands to your username:

```bash
# See expanded version
docker-compose -f ./srcs/docker-compose.yml config
```

---

## Part 7: Project Architecture Reference

### Network Diagram

```
┌─────────────────────────────────────────────────────────┐
│                     Host Machine                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  Port 443 ──→ [Nginx Container]                         │
│               └──→ [WordPress Container]                │
│                   └──→ [MariaDB Container]              │
│                                                         │
│  Network: inception (Docker bridge network)             │
│  - DNS resolution between containers                    │
│  - mariadb:3306 (internal only)                         │
│  - wordpress:9000 (internal only)                       │
│  - nginx:443 (exposed to host)                          │
│                                                         │
│  ┌──────────────────────────────────────────────────┐   │
│  │ Volumes (Bind Mounts)                            │   │
│  ├──────────────────────────────────────────────────┤   │
│  │ ~/data/wordpress/ ←→ /var/www/html (WordPress)   │   │
│  │ ~/data/mariadb/   ←→ /var/lib/mysql (MariaDB)    │   │
│  └──────────────────────────────────────────────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Container Dependencies

```
nginx
  ├─ depends on: wordpress
  └─ ports: 443:443

wordpress
  ├─ depends on: mariadb
  ├─ volumes: wp_data (~/data/wordpress)
  └─ networks: inception

mariadb
  ├─ no dependencies
  ├─ expose: 3306 (internal only)
  ├─ volumes: mariadb_data (~/data/mariadb)
  └─ networks: inception
```

---

## Quick Reference Commands

```bash
# Build and start
make build

# View status
docker ps

# View logs
docker-compose -f ./srcs/docker-compose.yml logs -f

# Access container
docker-compose -f ./srcs/docker-compose.yml exec wordpress bash

# Stop all
make down

# Full rebuild
make re

# Clean up
make clean

# Reset everything
make fclean
```

---

*Last Updated: April 2026*
