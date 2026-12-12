# Use a lean Alpine-based Node.js image
FROM node:20-alpine

# Set the working directory inside the container
WORKDIR /app

# Copy package.json first for layer caching
COPY package.json ./
RUN npm install --production

# Copy the application code
COPY server.js ./

# Document the port the server listens on
EXPOSE 3000

# Run as a non-root user for security
USER node

# Start the server
CMD ["npm", "start"]