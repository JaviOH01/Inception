# USER_DOC.md — User Documentation

## Overview

This document is intended for end users and system administrators who need to manage the Inception WordPress infrastructure. It provides practical guidance on running the services, accessing the platform, and managing credentials without requiring deep technical knowledge.

## Services Provided by the Stack

The Inception project provides a complete, production-ready WordPress hosting environment consisting of three integrated services:

### 1. **Nginx Web Server**
- Acts as the secure entry point to your website
- Handles all incoming HTTPS connections on port 443
- Provides SSL/TLS encryption for secure communication
- Routes traffic to your WordPress application

### 2. **WordPress**
- Content Management System (CMS) for creating and managing your website
- Provides an intuitive administration panel for non-technical users
- Allows management of pages, posts, media, and user accounts
- Supports plugins and themes for customization

### 3. **MariaDB Database**
- Securely stores all WordPress data (posts, users, settings, etc.)
- Operates internally and is not directly accessible from the internet
- Automatically backs up data to persistent storage on your host system

---

## Starting and Stopping the Project

### Starting the Services

**First time setup (builds and starts):**
```bash
make build
```

**Subsequent starts (uses existing images):**
```bash
make all
```

The startup process will:
1. Create necessary data directories on your system
2. Initialize Docker containers
3. Set up the database
4. Configure WordPress
5. Display access information

This typically takes 30-60 seconds on the first run.

### Stopping the Services

**Stop all services (data is preserved):**
```bash
make down
```

Your data will remain on your system and services can be restarted later.

**Rebuild everything from scratch:**
```bash
make re
```

**Remove all containers and temporary images (keeps data):**
```bash
make clean
```

**Complete cleanup (removes all data and containers):**
```bash
make fclean
```

⚠️ **Warning**: `make fclean` will permanently delete all website data. Use only when you want to completely reset.

---

## Accessing Your Website

### Accessing the Website

1. Open your web browser
2. Navigate to: `https://<your_domain>`
   - Replace `<your_domain>` with the value in your configuration (e.g., `mysite.42.fr`)
3. You may see a security warning about the SSL certificate — this is normal for self-signed certificates
4. Click "Advanced" and proceed to the website

### Accessing the WordPress Administration Panel

1. Go to: `https://<your_domain>/wp-admin`
2. Log in with your **admin credentials**:
   - Username: (provided during setup)
   - Password: (provided during setup)
3. The admin panel allows you to:
   - Create and edit pages/posts
   - Manage users
   - Upload media
   - Configure site settings
   - Install plugins and themes

---

## Managing Credentials

### Where Credentials Are Stored

Credentials are stored in the `.env` file in your home directory:

```
~/.env
```

### Important Credentials

| Credential | Purpose | Location |
|------------|---------|----------|
| **WordPress Admin Username** | Log into admin panel | `.env` as `WP_ADMIN_USER` |
| **WordPress Admin Password** | Log into admin panel | `.env` as `WP_ADMIN_PASSWORD` |
| **WordPress Regular User** | Regular user account | `.env` as `WP_USER` |
| **Database Root Password** | Database administration | `.env` as `MYSQL_ROOT_PASSWORD` |
| **Domain Name** | Your website URL | `.env` as `DOMAIN_NAME` |

### Viewing Your Credentials

To see your credentials:
```bash
cat ~/.env
```

### Changing Credentials

To change WordPress admin password:
1. Log into the admin panel
2. Navigate to Users → Your Profile
3. Click "Generate Password" or enter a new one
4. Save changes

To change database credentials, you must:
1. Stop the services: `make down`
2. Update credentials in `~/.env`
3. Remove database data: `make fclean`
4. Restart: `make build`

⚠️ **Important**: Keep your `.env` file secure and never share it. Never commit it to version control.

---

## Verifying Services Are Running Correctly

### Quick Status Check

```bash
docker ps
```

You should see three containers running:
- `nginx` — Web server
- `wordpress` — Application
- `mariadb` — Database

All containers should have status `Up` with a green indicator.

### Check Specific Service Health

**Check Nginx (web server):**
```bash
curl -k https://localhost
```
Should return HTML content (ignore SSL warnings).

**Check WordPress is responding:**
```bash
curl -k https://localhost/wp-admin
```
Should return the WordPress login page HTML.

**View Service Logs:**
```bash
# All services
docker-compose -f ./srcs/docker-compose.yml logs

# Specific service
docker-compose -f ./srcs/docker-compose.yml logs wordpress
docker-compose -f ./srcs/docker-compose.yml logs mariadb
docker-compose -f ./srcs/docker-compose.yml logs nginx
```

### Troubleshooting Services

**Service won't start:**
1. Check logs: `docker-compose -f ./srcs/docker-compose.yml logs`
2. Verify `~/.env` file exists and is readable
3. Ensure port 443 is not in use: `sudo lsof -i :443`

**Can't access website:**
1. Verify containers are running: `docker ps`
2. Check your domain name in `~/.env`
3. Wait 10-15 seconds for WordPress to fully initialize
4. Try accessing via IP: `https://localhost` (in a terminal on the host)

**Database issues:**
1. Check database container logs: `docker-compose -f ./srcs/docker-compose.yml logs mariadb`
2. Verify database credentials in `~/.env`
3. Ensure `/home/$USER/data/mariadb` directory exists and is writable

**Permission issues:**
```bash
sudo chmod -R 777 ~/data/
```

### Verifying Data Persistence

Your website data is safely stored in:
- **WordPress files**: `~/data/wordpress/`
- **Database**: `~/data/mariadb/`

These directories persist even when services are stopped, ensuring your data is safe.

---

## Common Administrative Tasks

### Backing Up Your Website

Manual backup:
```bash
# Backup WordPress files
cp -r ~/data/wordpress ~/backups/wordpress_backup_$(date +%Y%m%d)

# Backup database
docker-compose -f ./srcs/docker-compose.yml exec mariadb mysqldump \
  -u root -p$MYSQL_ROOT_PASSWORD wordpress > ~/backups/wordpress_$(date +%Y%m%d).sql
```

### Restarting a Specific Service

```bash
docker-compose -f ./srcs/docker-compose.yml restart wordpress
docker-compose -f ./srcs/docker-compose.yml restart mariadb
docker-compose -f ./srcs/docker-compose.yml restart nginx
```

### Monitoring Resource Usage

```bash
docker stats
```

Shows CPU, memory, and network usage for each container in real-time.

### Accessing the Database Directly (Advanced)

```bash
docker-compose -f ./srcs/docker-compose.yml exec mariadb mysql -u root -p$MYSQL_ROOT_PASSWORD
```

Then use standard SQL commands to query the database.

---

## Support and Additional Resources

- **WordPress Support**: https://wordpress.org/support/
- **Docker Documentation**: https://docs.docker.com/
- **Nginx Documentation**: https://nginx.org/en/docs/
- **MariaDB Documentation**: https://mariadb.com/docs/

---

*Last Updated: April 2026*
