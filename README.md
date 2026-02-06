# Popmenu - Restaurant Menu API

A JSON API built with Ruby on Rails for managing restaurants, menus and menu items. Includes a bulk import feature for loading restaurant data from JSON files.

Built on top of [docker-rails-example](https://github.com/nickjj/docker-rails-example) as a boilerplate for Docker + Rails setup.

## Tech Stack

- Ruby on Rails 8.1 (API mode)
- PostgreSQL 16
- Redis 7
- Docker & Docker Compose
- RSpec + FactoryBot

## Data Model

```
Restaurant
  |-- has_many :menus
        |-- has_many :menu_items (through :menu_menu_items)
              |-- price lives on the join table (menu_menu_items)
```

Menu items can belong to mutiple menus across different restaurants, with each menu having its own price for the item via the join table.

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/restaurants` | List all restaurants |
| GET | `/api/v1/restaurants/:id` | Show a restaurant |
| POST | `/api/v1/restaurants` | Create a restaurant |
| PUT | `/api/v1/restaurants/:id` | Update a restaurant |
| DELETE | `/api/v1/restaurants/:id` | Delete a restaurant |
| GET | `/api/v1/restaurants/:restaurant_id/menus` | List menus for a restaurant |
| GET | `/api/v1/restaurants/:restaurant_id/menus/:id` | Show a menu |
| POST | `/api/v1/restaurants/:restaurant_id/menus` | Create a menu |
| PUT | `/api/v1/restaurants/:restaurant_id/menus/:id` | Update a menu |
| DELETE | `/api/v1/restaurants/:restaurant_id/menus/:id` | Delete a menu |
| POST | `/api/v1/restaurants/:restaurant_id/menus/:menu_id/menu_items` | Add item to menu |
| DELETE | `/api/v1/restaurants/:restaurant_id/menus/:menu_id/menu_items/:id` | Remove item from menu |
| POST | `/api/v1/imports` | Bulk import from JSON |

## Setup

You'll need [Docker](https://docs.docker.com/get-docker/) installed on your machine.

```sh
# Clone the repo
git clone <repo-url> popmenu
cd popmenu

# Copy the env file
cp .env.example .env

# Build and start everthing
docker compose up --build

# In a second terminal, setup the database
docker compose exec web rails db:setup

# Run the test suite
docker compose exec web rspec
```

The API will be availabe at `http://localhost:8000`.

## Importing Data

You can import restaurant data via the API endpoint or a rake task.

### Via API

```sh
curl -X POST http://localhost:8000/api/v1/imports \
  -H "Content-Type: application/json" \
  -d @path/to/data.json
```

### Via Rake Task

```sh
docker compose exec web rails import:restaurant_data[path/to/data.json]
```

### Expected JSON Format

```json
{
  "restaurants": [
    {
      "name": "Restaurant Name",
      "menus": [
        {
          "name": "Lunch Menu",
          "menu_items": [
            { "name": "Burger", "price": 12.50 }
          ]
        }
      ]
    }
  ]
}
```

The import service handles duplicates gracefully using `find_or_create_by` and wraps each restaurant import in a transaction for data consistency. It also returns a detailed log of what was imported and what failed.

## API Client (Bruno)

A [Bruno](https://www.usebruno.com/) collection is included in the `bruno/` directory for manual API testing. Bruno is a fast, open-source API client that stores collections as plain files, making it easy to version control alongside the project.

To use it:

1. Install Bruno from [usebruno.com](https://www.usebruno.com/)
2. Open the `bruno/` folder as a collection
3. Select the **local** environment
4. Update the environment variables (`restaurantId`, `menuId`, etc.) as needed

The collection covers all endpoints: restaurants CRUD, menus CRUD, menu items, and the bulk import.

## Running Tests

```sh
docker compose exec web rspec
```

The test suite covers model validations, associations, and full request specs for all CRUD endpoints plus the import feature.

## What I'd Do Differently With More Time

- **Pagination and filtering** - The index endpoints currently return all records. I'd add cursor-based pagination with Pagy or Kaminari and allow filtering by name or other attributes.
- **Authentication & authorization** - The API is currently open. I'd add token-based authentication (likely with Devise + JWT or a simple API key strategy) and scope endpoints so that restaurants can only be managed by their owners.
- **Background processing for imports** - The import currently runs synchronously in the request cycle. For large datasets, I'd move it to a Sidekiq job and return a job ID so the client can poll for progress. The infrastrucutre for Sidekiq is already in place from the boilerplate.
- **API versioning strategy** - While the endpoints are namespaced under `v1`, I'd formalize a versioning strategy with proper content negotiation or header-based versioning for long-term maintainability.
- **Better error responses** - Standardize error payloads across all endpoints following something like the JSON:API spec or Problem Details (RFC 7807).
