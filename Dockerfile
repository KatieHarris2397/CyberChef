#####################################
# Build the app to a static website #
#####################################
FROM --platform=$BUILDPLATFORM mirror.gcr.io/library/node:22-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./

# Install dependencies
# --ignore-scripts prevents postinstall script (which runs grunt) as it depends on files other than package.json
RUN npm ci --ignore-scripts

# Copy files needed for postinstall and build
COPY . .

# npm postinstall runs grunt, which depends on files other than package.json
RUN npm run postinstall

# Build the app
RUN NODE_OPTIONS="--max-old-space-size=8192" npm run build

#########################################
# Package static build files into nginx #
#########################################
FROM mirror.gcr.io/library/nginx:alpine AS cyberchef

# Copy the build output to the nginx html directory
COPY --from=builder /app/build/prod /usr/share/nginx/html/

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]