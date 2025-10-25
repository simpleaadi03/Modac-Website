#!/bin/bash

# Modac Website Deployment Script
# Usage: ./deploy.sh

set -e

echo "Starting Modac website deployment..."

# Update system
echo "Updating system packages..."
sudo yum update -y

# Install Nginx
echo "Installing Nginx..."
sudo yum install nginx -y

# Install Node.js (for potential future backend)
sudo yum install -y nodejs

# Create website directory
echo "Setting up website directory..."
sudo mkdir -p /var/www/modac
sudo chown -R nginx:nginx /var/www/modac
sudo chmod -R 755 /var/www/modac

# Copy website files
echo "Copying website files..."
sudo cp -r files/* /var/www/modac/

# Configure Nginx
echo "Configuring Nginx..."
sudo cp nginx/modac-website.conf /etc/nginx/conf.d/modac-website.conf

# Remove default nginx configuration
sudo rm -f /etc/nginx/conf.d/default.conf

# Test nginx configuration
echo "Testing Nginx configuration..."
sudo nginx -t

# Start and enable Nginx
echo "Starting Nginx service..."
sudo systemctl start nginx
sudo systemctl enable nginx

# Configure firewall
echo "Configuring firewall..."
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload

# Set SELinux permissions (if enabled)
sudo setsebool -P httpd_can_network_connect 1

echo "Deployment completed successfully!"
echo "Your website should be available at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)"