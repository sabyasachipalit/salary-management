FROM node:20-alpine

WORKDIR /app

COPY package.json yarn.lock ./
COPY frontend/package.json frontend/package.json

RUN yarn install --frozen-lockfile

COPY frontend ./frontend

WORKDIR /app/frontend

RUN yarn build

EXPOSE 3000

CMD ["yarn", "start", "-H", "0.0.0.0", "-p", "3000"]