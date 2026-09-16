# This Dockerfile is intentionally flawed. It builds, but the container
# fails on the first database request, the image is oversized, and it
# copies files that must never enter an image. Repair it as part of the
# assignment. Do not just patch one line; trace every problem.

FROM node:latest

WORKDIR /app

COPY . .

# Ignore lifecycle scripts so the host-generated Prisma engine is not rebuilt
# for Linux. This is intentionally wrong and causes the database request failure.
RUN npm install --ignore-scripts

EXPOSE 3000

CMD npm start
