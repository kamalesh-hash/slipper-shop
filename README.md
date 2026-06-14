# ÉLÉGANCE — Luxury Slipper Shop

A PHP e-commerce storefront with an admin panel, powered by **SQLite** and ready to deploy on **Railway**.

## Features

- Product catalog with categories, search, and filters
- Shopping cart and checkout (Cash on Delivery)
- User registration and login
- Admin dashboard for products, categories, orders, and users

## Default Admin Login

| Field    | Value                    |
|----------|--------------------------|
| Email    | `admin@slippershop.com`  |
| Password | `admin123`               |

## Deploy to Railway (One Click)

After pushing this repo to GitHub, click the button below to deploy:

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/new/template?template=https://github.com/YOUR_GITHUB_USERNAME/slipper-shop)

> Replace `YOUR_GITHUB_USERNAME` in the link above with your actual GitHub username after you push the repo.

Railway will:

1. Build the Docker image with PHP + SQLite
2. Mount a persistent volume at `/data` for the database
3. Start the app and expose it on a public URL

### After Deploy

1. Open your Railway project → **Settings** → **Networking** → **Generate Domain**
2. Visit the URL — the SQLite database is created automatically with sample products

## Push to GitHub

```bash
cd "slipper shop"
git init
git add .
git commit -m "Add SQLite support and Railway deployment"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/slipper-shop.git
git push -u origin main
```

Then update the Deploy button URL in this README with your GitHub username.

## Run Locally

Requires PHP 8.1+ with SQLite enabled.

```bash
cd "slipper shop"
php -S localhost:8000 router.php
```

Open [http://localhost:8000](http://localhost:8000). The database file is created at `database/store.db`.

## Environment Variables

| Variable      | Default              | Description                          |
|---------------|----------------------|--------------------------------------|
| `SQLITE_PATH` | `database/store.db`  | Path to the SQLite database file     |
| `PORT`        | `8080`               | Port (set automatically on Railway)  |

On Railway, `SQLITE_PATH` is set to `/data/store.db` inside a persistent volume so your data survives redeploys.

## Project Structure

```
├── api/           # REST API endpoints (auth, cart, products, orders)
├── admin/         # Admin panel pages
├── css/           # Stylesheets
├── database/      # SQLite schema (store.sql)
├── includes/      # Database connection and helpers
├── js/            # Frontend JavaScript
├── Dockerfile     # Railway / Docker deployment
├── railway.toml   # Railway configuration
└── router.php     # PHP built-in server router
```

## Tech Stack

- **Frontend:** HTML, CSS, JavaScript (jQuery)
- **Backend:** PHP 8.2
- **Database:** SQLite
- **Hosting:** Railway (Docker)
