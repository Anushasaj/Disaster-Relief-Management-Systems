# Deploying to the Cloud

This project is a Spring Boot 3.2 / Java 21 app with a MySQL database.
The repo now includes:

- `Dockerfile` — multi-stage build, runs the packaged jar on Java 21
- `.dockerignore`
- `src/main/resources/application-cloud.properties` — cloud profile; reads DB settings from environment variables

The local `src/main/resources/application.properties` is intentionally gitignored,
so no local credentials are published. In the cloud, config comes from environment variables.

---

## Option A — Railway (easiest, app + MySQL in one place)

1. **Push the current code to GitHub** (see "Before you deploy" below).
2. Go to <https://railway.app> → **New Project** → **Deploy from GitHub repo** → pick the repo.
   Railway reads `railway.json` and builds with the `Dockerfile` automatically.
3. In the same project click **+ New** → **Database** → **Add MySQL**.
4. Open the web service → **Variables** and add (if you renamed the MySQL service, replace `MySQL` in the references with that name):

   | Variable | Value |
   |---|---|
   | `SPRING_DATASOURCE_URL` | `jdbc:mysql://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC` |
   | `SPRING_DATASOURCE_USERNAME` | `${{MySQL.MYSQLUSER}}` |
   | `SPRING_DATASOURCE_PASSWORD` | `${{MySQL.MYSQLPASSWORD}}` |
   | `SPRING_PROFILES_ACTIVE` | `cloud` |

5. Open the web service → **Settings** → **Networking** → **Generate Domain**.
6. Open the generated URL. First boot may take a minute; the app creates tables and seeds demo data.

The `application-cloud.properties` already sets `server.port=${PORT:8080}`, so Railway's assigned port is used.

> Railway's trial/Hobby plan may require billing details. It is the least fiddly option.

---

## Option B — Render (free web service) + Aiven (free MySQL)

### 1. Create the database (Aiven)

1. Sign up at <https://aiven.io> → **Create service** → **MySQL** → free plan.
2. Wait for the service to start, then copy:
   - Host, port, database name, user, password
3. Under **Allowed IP addresses**, allow Render's outbound IPs, or `0.0.0.0/0` (traffic is still TLS-encrypted).

### 2. Deploy the app (Render)

1. Push the repo to GitHub.
2. <https://render.com> → **New** → **Web Service** → connect the repo.
3. Runtime: **Docker** (Render detects the `Dockerfile` automatically).
4. Add environment variables:

   | Variable | Value |
   |---|---|
   | `SPRING_DATASOURCE_URL` | `jdbc:mysql://<AIVEN_HOST>:<AIVEN_PORT>/<AIVEN_DB>?ssl-mode=REQUIRED&serverTimezone=UTC` |
   | `SPRING_DATASOURCE_USERNAME` | `<AIVEN_USER>` |
   | `SPRING_DATASOURCE_PASSWORD` | `<AIVEN_PASSWORD>` |
   | `SPRING_PROFILES_ACTIVE` | `cloud` |

5. Health check path: `/users/login`.
6. Deploy. The free instance sleeps after ~15 minutes of inactivity, so the first request after idle is slow.

---

## Option C — Your own VPS (DigitalOcean / AWS EC2 / Azure VM)

1. Create an Ubuntu 22.04/24.04 VM and open ports 80 and 443 only.
2. Install Java 21, MySQL 8, Nginx, and Certbot.
3. Create the database and a dedicated MySQL user.
4. Build locally (`mvn -B -DskipTests package`) or on the VM, then copy the jar.
5. Run it as a systemd service with environment variables:

   ```ini
   [Service]
   Environment=SPRING_PROFILES_ACTIVE=cloud
   Environment=SPRING_DATASOURCE_URL=jdbc:mysql://127.0.0.1:3306/disaster_management?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
   Environment=SPRING_DATASOURCE_USERNAME=disaster_app
   Environment=SPRING_DATASOURCE_PASSWORD=change-me
   ExecStart=/usr/bin/java -jar /opt/disaster/disaster-management-1.0.0.jar
   ```

6. Put Nginx in front of `http://127.0.0.1:8080` and enable HTTPS with Certbot.

---

## Before you deploy

The working tree has uncommitted changes. Push them first:

```powershell
git add .
git commit -m "Prepare cloud deployment"
git push origin main
```

Check that `src/main/resources/application.properties` is **not** committed:

```powershell
git status --short
git ls-files src/main/resources/application.properties
```

The second command should print nothing. Only the `.template` and `application-cloud.properties` should be in Git.

---

## Test the Docker image locally (optional)

```powershell
docker build -t disaster-app .
docker run --rm -p 8080:8080 `
  -e SPRING_DATASOURCE_URL="jdbc:mysql://host.docker.internal:3306/disaster_management?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC" `
  -e SPRING_DATASOURCE_USERNAME=root `
  -e SPRING_DATASOURCE_PASSWORD=faith `
  disaster-app
```

Then open <http://localhost:8080>.

---

## Important notes

- **First run seeds demo data.** `DataLoader` inserts sample users when the `users` table is empty. Change the admin password after the first login.
- **Schema updates:** `ddl-auto=update` is convenient for a demo. For a real production system, switch to `validate` and manage schema changes with Flyway or Liquibase.
- **Database persistence:** use a managed MySQL service (Railway, Aiven, etc.). Do not rely on a database inside the app container.
- **No local file storage:** the app does not write uploads to disk, so ephemeral containers are fine.
- **Secrets:** only ever put DB credentials in the platform's environment variables, never in `application.properties` or Git.
- **Free tiers:** they sleep/restart, so expect slow cold starts. That is normal.

---

## Environment variable reference

| Variable | Required | Example |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | yes (Docker sets it) | `cloud` |
| `SPRING_DATASOURCE_URL` | yes | `jdbc:mysql://host:3306/disaster_management?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC` |
| `SPRING_DATASOURCE_USERNAME` | yes | `disaster_app` |
| `SPRING_DATASOURCE_PASSWORD` | yes | `********` |
| `PORT` | platform-provided | `8080` |
| `JAVA_TOOL_OPTIONS` | optional | `-XX:MaxRAMPercentage=70` |
