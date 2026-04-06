# Library API

Rails 8 JSON API for a small library: books, borrows, role-based access (librarian / member), and dashboards.

## Requirements

- Ruby 3.x (see `.ruby-version` if present)
- PostgreSQL
- Bundler

## Setup

```bash
bundle install
# Ensure PostgreSQL is running and `config/database.yml` matches your environment.
bin/rails db:create db:migrate db:seed
bin/rails server
```

The API listens on the default Puma port (`3000`) unless configured otherwise.

## Demo credentials (from seeds)

| Role      | Email                  | Password    |
|-----------|------------------------|------------|
| Librarian | `librarian@library.demo` | `password123` |
| Member    | `member@library.demo`    | `password123` |

## Authentication (JWT)

The app uses [Devise](https://github.com/heartcombo/devise) with [devise-jwt](https://github.com/waiting-for-dev/devise-jwt). After sign-in or registration, the JWT is returned in the **`Authorization`** response header as `Bearer <token>`. Send the same header on protected routes.

### Register

`POST /users` with JSON body:

```json
{
  "user": {
    "email": "reader@example.com",
    "password": "secret123",
    "password_confirmation": "secret123"
  }
}
```

New users are **members** by default. Librarians should be promoted in the database or created in seeds.

### Log in

`POST /users/sign_in` with JSON body:

```json
{
  "user": {
    "email": "member@library.demo",
    "password": "password123"
  }
}
```

### Log out

`DELETE /users/sign_out` with header `Authorization: Bearer <token>`.

### JWT secret

By default the JWT signing secret is `Rails.application.secret_key_base`. Override with the `DEVISE_JWT_SECRET_KEY` environment variable in production.

## API overview

All `/api/*` endpoints require `Authorization: Bearer <token>` unless noted.

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/books` | List books. Optional `?query=` searches **title**, **author**, and **genre** (case-insensitive). |
| GET | `/api/books/:id` | Show one book. |
| POST | `/api/books` | Create book (**librarian** only). |
| PATCH/PUT | `/api/books/:id` | Update book (**librarian** only). |
| DELETE | `/api/books/:id` | Delete book (**librarian** only). |
| GET | `/api/borrows` | List borrows (members see only their own; librarians see all). |
| GET | `/api/borrows/:id` | Show one borrow (member: own only). |
| POST | `/api/borrows` | Create borrow (`book_id` in JSON body — **member** only). |
| POST | `/api/borrows/:id/return` | Mark returned (**librarian** only). |
| DELETE | `/api/borrows/:id` | Delete borrow record (**librarian** only). |
| GET | `/api/dashboard` | Role-specific dashboard JSON. |

### Borrow request body

```json
{ "book_id": 1 }
```

## Dashboard payloads

**Librarian:** `total_books`, `total_borrowed_books`, `books_due_today`, `overdue_borrows`, `members_with_overdue` (each member includes `overdue_borrows` with book details).

**Member:** `borrowed_books`, `overdue_books` (active borrows only).

## Tests

```bash
bin/rspec
```

## Lint / security (optional)

```bash
bin/rubocop
bin/brakeman
```
