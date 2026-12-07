# --- Stage 1: Build Stage ---
FROM node:18-alpine AS builder
WORKDIR /app

# Copy package.json and install dependencies
COPY package*.json ./
RUN npm install

# Copy the rest of the application code
COPY . .

# Run the build command! (This creates the /dist folder)
RUN npm run build

# --- Stage 2: Production Stage (Nginx) ---
FROM nginx:alpine

# Copy the BUILT files from the dist folder to Nginx
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80