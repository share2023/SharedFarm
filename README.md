# SharedFarm

SharedFarm is a Java web application for a shared-farm and farm-product commerce platform. It includes member onboarding, land plot browsing and adoption, farming workflow records, product shopping, coupons, order/payment state handling, refunds, delivery configuration, worker task management, and operator/admin back-office pages.

## Tech Stack

- Java 21
- Maven WAR project
- Jakarta Servlet 6.0
- JSP + JSTL
- SQL Server 2019+
- HikariCP
- jBCrypt
- JUnit 5
- Tomcat 10.1

## Main Modules

- Member: registration, login, profile, real-name approval
- Farming: plot browsing, applications, approvals, records, harvest workflow
- Adoption: adoption resources, applications, approval records, task progress
- Shop: products, cart, orders, payment state, reviews
- Coupon: coupon creation, claiming, usage, rollback
- Refund: member refund requests and operator approval
- Delivery: delivery methods and status management
- Worker: worker profiles, assignment, task processing
- Back office: operator dashboard, approval flow, audit-oriented admin pages

## Repository Layout

```text
src/main/java/        Java source code
src/main/webapp/      JSP views, web.xml, static assets, tag libraries
src/test/java/        JUnit regression tests
sql/                  SQL Server schema and dev-only seed/migration scripts
deploy/               Deployment notes and environment-variable templates
docs/verification/    Verification checklist
pom.xml               Maven build file
```

Generated folders such as `target/`, local Tomcat deployment copies such as `wtpwebapps/`, local logs, and `outputs/` are intentionally not committed.

## Requirements

- JDK 21
- Maven 3.9+ or an IDE-bundled Maven compatible with Java 21
- Tomcat 10.1.x
- SQL Server 2019 or newer

## Database Setup

Production or clean local schema:

```text
sql/init.sql
```

Full schema variant:

```text
sql/init_full.sql
```

Development-only seed and migration scripts are stored under `sql/` and are marked in their file headers. Seed account passwords use the placeholder:

```text
BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN
```

Seed accounts are not directly loginable until a local bootstrap step replaces the placeholder with a real BCrypt hash. Do not commit real passwords to SQL files.

## Configuration

Database credentials must be provided through environment variables, JVM system properties, or deployment-specific configuration. Do not hard-code credentials in source code or `web.xml`.

Supported keys:

```text
DB_URL
DB_USER
DB_PASSWORD
```

Example templates are available in:

```text
deploy/setenv.bat
deploy/setenv.sh
deploy/README.md
```

The checked-in templates use placeholder values only.

## Build

```powershell
mvn clean package
```

The WAR is generated at:

```text
target/SharedFarm.war
```

## Test

```powershell
mvn test
```

Current regression coverage includes:

- `RoleUtilTest`: role and back-office permission helper behavior
- `SeedPlaceholderTest`: seed password placeholder detection
- `StatusWhitelistTest`: business status whitelist validation

## Local Deployment

1. Configure `DB_URL`, `DB_USER`, and `DB_PASSWORD`.
2. Build the WAR with Maven.
3. Deploy `target/SharedFarm.war` to Tomcat 10.1.
4. Start Tomcat and open:

```text
http://localhost:8080/SharedFarm/
```

The root URL redirects to the member login page. Public browsing routes such as `/farming/plots` may still be accessible directly by design.

## Verification

Before publishing or deploying changes, run:

```powershell
mvn clean package
mvn test
```

If using the local verification scripts from the maintainer workspace, also run the static JSP and deploy-sync checks described in:

```text
docs/verification/README.md
```

## Security Notes

- No real database credentials should be committed.
- `.env`, private keys, credentials files, build outputs, logs, local Tomcat deployment folders, and `outputs/` are ignored.
- Development seed scripts must remain synthetic and placeholder-only.
- Production should run behind HTTPS and set the session cookie `secure` flag appropriately for the deployment environment.

## License

No license has been selected yet. Add a `LICENSE` file only after the project owner chooses one.