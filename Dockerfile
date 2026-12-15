FROM nginxinc/nginx-unprivileged:stable-alpine
COPY target/site/index.html /usr/share/nginx/html/index.html
EXPOSE 8080
