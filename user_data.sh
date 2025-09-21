#!/bin/bash

# Update system
yum update -y

# Install AWS CLI and jq
yum install -y aws-cli jq

# Retrieve database credentials from Secrets Manager
SECRET_VALUE=$(aws secretsmanager get-secret-value --secret-id ${secret_arn} --region ${aws_region} --query SecretString --output text)
DB_USERNAME=$(echo $SECRET_VALUE | jq -r .username)
DB_PASSWORD=$(echo $SECRET_VALUE | jq -r .password)

# Install Docker
yum install -y docker
systemctl start docker
systemctl enable docker

# Add ec2-user to docker group
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create WordPress directory
mkdir -p /opt/wordpress
cd /opt/wordpress

# Create docker-compose.yml with credentials from Secrets Manager
cat > docker-compose.yml << EOF
version: '3.8'

services:
  wordpress:
    image: wordpress:php8.3-fpm
    container_name: wordpress
    restart: always
    environment:
      WORDPRESS_DB_HOST: ${db_host}
      WORDPRESS_DB_USER: $DB_USERNAME
      WORDPRESS_DB_PASSWORD: $DB_PASSWORD
      WORDPRESS_DB_NAME: wordpress
      WORDPRESS_CONFIG_EXTRA: |
        define('WP_HOME', 'https://dev.infraadvancesolutions.site');
        define('WP_SITEURL', 'https://dev.infraadvancesolutions.site');
    volumes:
      - wordpress_data:/var/www/html

  nginx:
    image: nginx:alpine
    container_name: nginx
    restart: always
    ports:
      - "80:80"
    volumes:
      - wordpress_data:/var/www/html
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - wordpress

volumes:
  wordpress_data:

EOF

# Create Nginx configuration
cat > nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server {
        listen 80;
        server_name _;
        root /var/www/html;
        index index.php index.html;

        location / {
            try_files $uri $uri/ /index.php?$args;
        }

        location ~ \.php$ {
            fastcgi_pass wordpress:9000;
            fastcgi_index index.php;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            include fastcgi_params;
        }

        location /test.php {
            return 200 'WordPress Nginx is running!';
            add_header Content-Type text/plain;
        }
    }
}
EOF

# Start WordPress with Docker Compose
docker-compose up -d

# Wait for WordPress to be ready
sleep 30

# Create must-use plugin directory and fix for WordPress behind CloudFront
docker exec wordpress mkdir -p /var/www/html/wp-content/mu-plugins
docker exec wordpress bash -c 'cat > /var/www/html/wp-content/mu-plugins/cloudfront-fix.php << "PLUGIN_EOF"
<?php
// Must-use plugin to fix WordPress behind CloudFront
add_filter("option_home", function($value) {
    return "https://dev.infraadvancesolutions.site";
});

add_filter("option_siteurl", function($value) {
    return "https://dev.infraadvancesolutions.site";
});

// Disable canonical redirects that cause loops
remove_action("template_redirect", "redirect_canonical");

// Fix HTTPS detection behind CloudFront
if (isset($_SERVER["HTTP_CLOUDFRONT_FORWARDED_PROTO"]) && $_SERVER["HTTP_CLOUDFRONT_FORWARDED_PROTO"] === "https") {
    $_SERVER["HTTPS"] = "on";
}
PLUGIN_EOF'

# Create health check endpoint
echo "<?php echo 'WordPress Docker is running!'; ?>" > /tmp/health.php
docker cp /tmp/health.php wordpress:/var/www/html/test.php

# Log completion
echo "WordPress Docker installation completed with Secrets Manager" >> /var/log/user-data.log
echo "DB Username: $DB_USERNAME" >> /var/log/user-data.log
docker ps >> /var/log/user-data.log
