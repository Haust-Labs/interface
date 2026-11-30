FROM node:22 AS build

WORKDIR /app

# devnet or mainnet; the build fails without it
ARG REACT_APP_NETWORK
ENV REACT_APP_NETWORK=$REACT_APP_NETWORK

COPY ./apps/haust-dex ./

RUN yarn install

RUN yarn postinstall

ARG GITHUB_TOKEN
RUN yarn add @uniswap/smart-order-router@git+https://$GITHUB_TOKEN@github.com/Haust-Labs/deprecated-haust-smart-order-router

RUN yarn build

FROM nginx:alpine

# The image entrypoint renders /etc/nginx/templates/*.template into conf.d on
# start, substituting only DEX_* variables so nginx variables stay untouched.
# DEX_MAINTENANCE=on serves the maintenance page instead of the app.
ENV NGINX_ENVSUBST_FILTER=^DEX_
ENV DEX_MAINTENANCE=off

RUN rm /etc/nginx/conf.d/default.conf

COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template

COPY nginx/maintenance.html nginx/service-worker.js /usr/share/nginx/maintenance/

COPY --from=build /app/build /usr/share/nginx/html

CMD ["nginx", "-g", "daemon off;"]


