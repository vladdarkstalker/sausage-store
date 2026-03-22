FROM node:16.20.0-alpine3.18 AS builder
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
FROM nginx:stable-alpine3.17-slim
COPY --from=builder /usr/src/app/dist/frontend /usr/share/nginx/html
COPY default.conf /etc/nginx/conf.d/default.conf
