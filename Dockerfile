
# Use Nginx base image
FROM nginx:latest

# Remove default Nginx HTML content
RUN rm -rf /usr/share/nginx/html/*

# Copy custom application HTML
COPY index.html /usr/share/nginx/html/index.html

# Expose application port
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]
