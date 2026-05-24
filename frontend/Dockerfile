FROM node:16.20.0-alpine3.18 AS build
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build
FROM nginx:latest
COPY --from=build /usr/src/app/dist/frontend /usr/share/nginx/html
EXPOSE 8080
