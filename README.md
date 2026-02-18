# Solar Quote – Website Prototype

## 1. App Summary

Homeowners and small businesses often want to explore solar without committing to a sales call. This application helps them understand whether solar might work for their property, what incentives apply, and what a theoretical system could cost. The **primary user** is someone considering solar—either for a residence or a business—who wants a quick, no-pressure estimate and a list of local installers to contact later. The product provides a landing page with information on local providers, tax incentives, and eligibility; a flow to choose Home or Business and enter property and usage details; and a theoretical quote (system size, cost, federal credit, savings, payback) plus sample local installers. A **vertical slice** of backend functionality is implemented for **user accounts**: users can sign up and log in, and their credentials are stored in the database so they can return and (in a future iteration) save quotes or preferences.

---

## 2. Tech Stack

| Layer | Technologies |
|-------|--------------|
| **Frontend** | HTML5, CSS3, vanilla JavaScript. Static pages with `localStorage` for quote data and `fetch` for auth API calls. No framework. |
| **Backend** | Node.js, Express. REST API for auth (register, login, “me” endpoint). |
| **Database** | SQLite via `better-sqlite3`. Single file at `db/solar-quote.db`. Schema and seed data are in `db/schema.sql` and `db/seed.sql` (7 tables: Users, Properties, Providers, SolarPlans, TaxIncentives, InstallmentOptions, PlanIncentives). |
| **Authentication** | bcrypt (password hashing), JWT (jsonwebtoken) for session tokens. Frontend stores the token in `localStorage` and sends it in the `Authorization: Bearer` header. |
| **External services / APIs** | None. All logic and data are local. |

---

## 3. Architecture Diagram

The diagram below shows how the user, frontend, backend, and database communicate. Arrows indicate the flow of requests and responses for the login/signup vertical slice.

```mermaid
flowchart LR
    subgraph User
        U[User / Browser]
    end

    subgraph Frontend
        F[Static HTML/CSS/JS\nfrontend/]
    end

    subgraph Backend
        API[Express API\n/auth routes]
    end

    subgraph Data
        DB[(SQLite\ndb/solar-quote.db)]
    end

    U -->|"1. Request pages\n2. Submit login/signup"| F
    F -->|"3. POST /api/auth/login\n   or /api/auth/register"| API
    API -->|"4. INSERT/SELECT Users\n   (bcrypt, JWT)"| DB
    API -->|"5. JSON (user, token)"| F
    F -->|"6. Store token,\n   redirect"| U
```

**Communication flow:**

1. **User → Frontend:** User requests pages and submits login or signup forms.
2. **Frontend → Backend:** Frontend sends `POST /api/auth/login` or `POST /api/auth/register` with email and password.
3. **Backend → Database:** Backend reads or inserts into the `Users` table (password hashing with bcrypt, JWT creation).
4. **Backend → Frontend:** Backend returns JSON with user info and JWT token.
5. **Frontend → User:** Frontend stores the token and redirects (e.g. to home).

The database schema (see `db/schema.sql`) follows the project ERD: Users, Properties, Providers, SolarPlans, TaxIncentives, InstallmentOptions, PlanIncentives.

---

## 4. Prerequisites

Install the following and ensure they are available in your system PATH:

| Software | Purpose | Official install | Verify installation |
|----------|---------|------------------|----------------------|
| **Node.js** (LTS, e.g. 18 or 20) | Run backend and npm | [https://nodejs.org/](https://nodejs.org/) | `node --version` |
| **npm** | Install dependencies | Bundled with Node.js | `npm --version` |
| **SQLite3** (command-line) | Create DB and run `schema.sql` / `seed.sql` | [https://www.sqlite.org/download.html](https://www.sqlite.org/download.html) (or OS package manager) | `sqlite3 --version` |

- **Node.js:** Download the LTS installer for your OS from the link above; run it and ensure `node` and `npm` are on your PATH.
- **SQLite3:** On macOS with Homebrew: `brew install sqlite`. On Windows: use the precompiled binaries from the SQLite download page or install via a package manager.

---

## 5. Installation and Setup

Follow these steps from the **project root** (`solar-quote-prototype/`).

**Step 1: Clone and enter the project**
```bash
cd solar-quote-prototype
```

**Step 2: Install backend dependencies**
```bash
cd backend
npm install
cd ..
```

**Step 3: Create the database and apply schema**

From the project root, create the SQLite database and create all tables using `db/schema.sql`:

```bash
sqlite3 db/solar-quote.db < db/schema.sql
```

**Step 4: Load sample data (seed)**

Populate the database with sample data using `db/seed.sql`:

```bash
sqlite3 db/solar-quote.db < db/seed.sql
```

This inserts sample users (e.g. `demo@example.com` / `password123`), properties, providers, tax incentives, solar plans, installment options, and plan incentives.

**Step 5: Environment variables (optional)**

For production, set a secure JWT secret. From the project root:

```bash
cp backend/.env.example backend/.env
```

Edit `backend/.env` and set `JWT_SECRET` (and optionally `PORT`). If you skip this, the app uses default values suitable only for local development.

---

## 6. Running the Application

1. **Start the backend** (from project root):
   ```bash
   cd backend
   npm start
   ```
   You should see: `Solar Quote API running at http://localhost:3001`.

2. **Open the app in your browser:**  
   **[http://localhost:3001](http://localhost:3001)**  
   The backend serves the frontend, so the full site (landing, quote flow, login, signup) is at this URL. There is no separate frontend server.

3. Stop the server with `Ctrl+C` in the terminal.

---

## 7. Verifying the Vertical Slice

The vertical slice is **user signup and login**: the frontend calls the backend API, and the backend reads/writes the `Users` table in SQLite. Follow these steps to verify.

### Step 1: Trigger the feature

1. With the backend running, open **http://localhost:3001**.
2. Click **Sign up** in the navigation.
3. Enter an email (e.g. `test@example.com`) and a password (at least 6 characters). Click **Create account**.
4. You should be redirected to the home page (signup succeeded; JWT stored).
5. Optionally log out or open an incognito window, then click **Log in**, enter the same email and password, and click **Log in**. You should again be redirected to the home page.

You can also log in with a seed user: **demo@example.com** / **password123**.

### Step 2: Confirm the database was updated

From the project root, run:

```bash
sqlite3 db/solar-quote.db "SELECT user_id, email, created_at FROM Users;"
```

You should see existing seed users plus the new row for the email you used (e.g. `test@example.com`) with a `created_at` timestamp. This confirms the backend inserted into the `Users` table.

### Step 3: Verify persistence after refresh

1. While on the site after logging in, refresh the page (F5 or Cmd+R). You should remain on the app without being forced to the login page, because the JWT is stored in `localStorage`.
2. Close the tab, open a new tab, and go to **http://localhost:3001**. Click **Log in** and sign in with the same email and password. Login should succeed because the user is stored in the database; the backend finds the user and verifies the password hash.

This demonstrates the full path: **Browser → Frontend → Backend API → Database**, with the new user persisted in SQLite and login working across refreshes and new sessions.
