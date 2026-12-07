# --- Stage 1: Build Stage ---
FROM node:18-alpine AS builder
WORKDIR /app

# Copy package.json and install dependencies (if any)
COPY package*.json ./
RUN npm install || true

# Copy the rest of the application code
COPY . .

# If it's a React/Vue app, it will build to a /dist or /build folder.
# If not, it just uses the raw HTML files. We try to build, but won't fail if there's no build script.
RUN npm run build || true

# --- Stage 2: Production Stage (Nginx) ---
FROM nginx:alpine

# Nginx default serves from /usr/share/nginx/html
# We copy the built app from the builder stage
COPY --from=builder /app /usr/share/nginx/html

# Clean up node_modules so the final image is small
RUN rm -rf /usr/share/nginx/html/node_modules

# Expose port 80
EXPOSE 80

# Nginx runs automatically, no CMD needed!