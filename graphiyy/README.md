# Graphiyy by Team Yodha

A responsive company website and Supabase-backed buddy assignment platform built with HTML5, CSS3 and vanilla JavaScript.

## Folder structure

```text
graphiyy/
  index.html
  style.css
  script.js
  supabase.js
  supabase.sql
  README.md
  assets/
    GRAPHIYY white (1).png
```

## Supabase setup

1. Create a new project at <https://supabase.com>.
2. Open the Supabase SQL Editor.
3. Paste the complete contents of `supabase.sql` and run it.
4. Confirm that `employees` contains 50 rows: 10 in each department.
5. In Project Settings > API, copy the Project URL and the public `anon`/publishable key.
6. Open `supabase.js` and replace:
   - `YOUR_SUPABASE_PROJECT_URL`
   - `YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY`

Never put the `service_role` key or any private credential in `supabase.js` or any committed frontend file.

The SQL creates:

- `employees` and `new_joiners`
- A unique normalized name-and-department registration rule
- Department and lookup indexes
- A secure `assign_buddy` RPC function using row locks
- RLS enabled on both tables
- Public execute access only to the registration RPC

No public table policy grants direct access to employee or joiner data.

## Run locally

Because the page uses JavaScript modules and browser security rules, serve it through a local HTTP server rather than opening `index.html` directly.

From the project folder:

```powershell
python -m http.server 8080
```

Then open <http://localhost:8080>.

Alternatively use the Live Server extension in VS Code.

## Deployment

Upload the `graphiyy` folder to any static host.

For GitHub Pages:

1. Commit and push the project repository.
2. Open repository Settings > Pages.
3. Choose the branch and `/ (root)` folder, or deploy the `graphiyy` folder as the site root.
4. Add the Supabase public URL and public key to `supabase.js` before deployment.

No server-side runtime is required.
