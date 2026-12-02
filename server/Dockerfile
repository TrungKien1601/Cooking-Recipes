FROM node:22-alpine

WORKDIR /app

# Install production dependencies first for optimal Docker layer caching
COPY package*.json ./
RUN npm ci --omit=dev

# Copy application source
COPY . .

# Ensure local fallback media directories exist
RUN mkdir -p public/uploads public/videos

EXPOSE 3000

CMD ["node", "index.js"]
