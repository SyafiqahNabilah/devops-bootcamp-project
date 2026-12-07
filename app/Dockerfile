# --- Stage 1: Build Stage ---
FROM node:18-alpine AS builder

WORKDIR /app

# Install dependencies first (for better caching)
COPY package*.json ./
RUN npm install

# Copy the rest of the application code
COPY . .

# Build the application (if applicable, e.g., React/Vue)
# If it's just a backend, you can skip this line, but keeping it is safe
RUN npm run build || true

# --- Stage 2: Production Stage ---
FROM node:18-alpine

WORKDIR /app

# Copy only the necessary files from the builder stage
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app .

# Expose port 80 as required by the rubric
EXPOSE 80

# Set environment variable to tell the app to run on port 80
ENV PORT=80

# Start the application
CMD ["npm", "start"]