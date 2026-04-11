FROM ruby:3.4.2-slim

WORKDIR /app

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential libpq-dev postgresql-client git && \
    rm -rf /var/lib/apt/lists/*

COPY Gemfile Gemfile.lock ./
COPY vendor ./vendor

RUN bundle install

COPY . .

EXPOSE 3001

CMD ["bash", "-lc", "bundle exec rails db:prepare && bundle exec rails server -b 0.0.0.0 -p 3001"]