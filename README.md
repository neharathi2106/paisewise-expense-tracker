# Paisewise — Smart Expense Tracker

A beginner-friendly smart personal finance dashboard built with HTML, CSS and JavaScript, a C HTTP server, and SQLite. Transactions and budgets are persisted in `database/paisewise.db`; the charts, summary cards and rule-based insights load from the C API.

## Requirements (macOS)

- Xcode Command Line Tools (`xcode-select --install`) for `clang`
- SQLite (`sqlite3` CLI and development library). macOS commonly includes SQLite. If needed, install with Homebrew: `brew install sqlite`
- `make`, `curl`, and `lsof` (provided on macOS)
- Internet access for Google Fonts and Chart.js CDN assets; the data API and app server run locally.

## Start and stop

From the project root in Terminal:

```sh
./run.sh
```

The script compiles the C server, creates the SQLite schema if needed, starts the service on port 8080, checks its dashboard API, then opens Safari at `http://localhost:8080` when Safari is available. If port 8080 is busy, start on another port with `PAISEWISE_PORT=8081 ./run.sh`; the script opens that address in Safari. Stop it with:

```sh
./stop.sh
```

For a non-default port, stop that instance with `PAISEWISE_PORT=8081 ./stop.sh`. The app uses a relative SQLite path. Run the scripts from any directory; each script changes to the project root. Server output goes to `paisewise.log` and its PID is stored in `paisewise.pid`.

### Windows

Run the same C server through WSL (Ubuntu) so the POSIX socket code behaves consistently with macOS. Install WSL once from an Administrator PowerShell if needed:

```powershell
wsl --install -d Ubuntu
```

Restart Windows if prompted, then open Ubuntu and install the build requirements once:

```bash
sudo apt update
sudo apt install -y clang make sqlite3 libsqlite3-dev curl lsof
```

Clone this repository in Windows or WSL. In PowerShell, run `run-windows.ps1` from the project folder; it starts Paisewise in WSL and opens the printed local URL in your browser. To stop it, run `stop-windows.ps1`. If PowerShell blocks local scripts, use `powershell -ExecutionPolicy Bypass -File .\run-windows.ps1` for that one launch.

Both macOS and Windows run their own local copy. `http://localhost:8080` is reachable from the same computer while its server is running; it is not a shared public app URL.

## Compile manually

```sh
make -C backend
```

Start without opening Safari:

```sh
./backend/paisewise-server 8080
```

The server expects to be launched from the project root so it can find `database/paisewise.db` and `frontend/`.

## Features

- Dashboard with live balance, current-month income/expenses/savings, a six-month cash-flow chart, category chart, recent transactions and budget progress.
- Transaction add, edit, delete, search, category/type/date filters. Records are validated in C and stored through SQLite prepared statements.
- Monthly category budgets with progress and near/over-limit states.
- Current-month analytics and category breakdown, computed from stored records.
- A 0/1 knapsack expense reducer on the Dashboard and Budgets pages that selects recorded monthly expenses to reduce while maximizing savings under a rupee cap.
- A greedy insight that identifies the category with the largest amount over its monthly budget.
- Rule-based spending insights calculated from actual SQLite records. No machine-learning model or external AI service is used.
- Responsive lavender interface and a persistent light/dark preference.

All amounts display as INR. Dashboard monthly totals use the computer's local calendar month via SQLite `localtime`.

## API

- `GET /api/dashboard`
- `GET /api/transactions`
- `POST /api/transactions`
- `PUT /api/transactions/{id}`
- `DELETE /api/transactions/{id}`
- `GET /api/budgets`
- `POST /api/budgets` (upserts one monthly category budget)
- `GET /api/analytics`
- `GET /api/insights`
- `POST /api/plan` (JSON body: `{ "savings_cap": 500, "items": [{"name":"Food","cost":300,"savings":300}] }`; candidates are the current-month expense transactions, and amounts use whole rupees)

Transaction JSON fields: `title`, positive `amount`, `type` (`income` or `expense`), `category`, ISO `date`, `payment`, optional `description`. API is intended for local single-user demonstration; it does not include authentication or multi-user isolation.

## Database

`database/schema.sql` defines `transactions` and `budgets`. The C application also creates the same tables on startup. Sample transactions are not seeded; the app starts empty so you can enter, edit and remove your own demo data. The SQLite file is created on first run.

## DAA algorithms

The application calls these implementations in `algorithms/`:

- **Merge sort** (`merge_sort.c`): orders API transaction results by date in O(n log n) time and O(n) auxiliary space.
- **Binary search** (`search.c`): checks for an existing ID in the ID list before deletion. The ordered SQLite scan loads IDs in O(n) time and space; the subsequent search is O(log n).
- **Greedy budget priority** (`greedy_budget.c`): chooses the category with the largest positive budget overrun for the next spending review, O(k) time and O(1) space.
- **0/1 knapsack** (`knapsack.c`): chooses recorded expenses to reduce while maximizing total savings without exceeding the savings cap. Each transaction amount is its weight and savings value. It uses O(nW) time and O(nW) space, where `n` is the number of current-month expenses and `W` is the cap in whole rupees. The app considers up to 40 expenses and caps `W` at ₹50,000.

The algorithms appear in the transaction list, delete operation, insights and expense reduction planner.

## Project layout

```text
backend/       C HTTP server, SQLite access, Makefile
algorithms/    Four DAA algorithms used by backend
frontend/      HTML, CSS and JavaScript app
 database/     SQL schema and runtime SQLite database
scripts/       Mac start and stop scripts
```

## Notes

The server is a compact sequential HTTP implementation for local coursework demos. Do not expose it to the public internet. If port 8080 is busy, run `PAISEWISE_PORT=8081 ./run.sh` (or choose another available port). The chart library and fonts are loaded from CDNs; without internet, core data entry still works, while those decorative assets may not load.
