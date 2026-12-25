# Small web server image
FROM nginx:alpine

# Server settings: port 80 and the /health endpoint
COPY nginx.conf /etc/nginx/conf.d/default.conf

# The web page
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
