# Workshop Organizer Web API

Welcome to the Workshop Organizer Web API! This application is designed to facilitate workshops open to the public. Whether you’re organizing coding bootcamps, art classes, or any other type of workshop, this API will help manage registrations, schedules, and resources.

## Table of Contents

1. Context
2. Technical Overview
3. Building and Running
4. Testing
5. Packaging
6. Publishing to GitLab Registry

## Context

Workshops play a crucial role in fostering learning and collaboration. Our application aims to streamline the workshop organization process, making it easier for organizers to manage participants, sessions, and materials. Whether you're a seasoned workshop host or just starting out, this API has got you covered!

## Technical Overview

- **Java Development Kit (JDK):** We use **JDK 21**, tested with **Adoptium**, to power our application.
- **Database:** Our backend relies on a **PostgreSQL 13** database for data storage.
- **Build Tool:** We leverage **Gradle 8.7** for managing dependencies and building the project.
- **Spring Boot:** Our application is based on **Spring Boot 3.2.4**, which provides a robust framework for creating RESTful APIs.
- **Application Server:** Our application can run on Tomcat server that require version 10.1.24.

## Building and Running

To compile and run the application locally, follow these steps:

1. Ensure you have JDK 21 installed.
2. Clone this repository.
3. Navigate to the project root directory.
4. Execute the following command to compile the Java code :
   ```bash
   ./gradlew clean compileJava
   ```
5. To run the application locally, either:
   Execute the main method in the Application class from your IDE.
   Use the Spring Boot Gradle Plugin :
   ```bash
   ./gradlew bootRun
   ```
   For production, package the application as WAR and use a tomcat server

## Run with Docker

The `Dockerfile` uses a multi-stage build: a JDK 21 stage packages the executable WAR with the Gradle wrapper and extracts its Spring Boot layers, then a Temurin JRE 21 stage runs the application as the non-root `spring` user. Tests are not run during the image build: the CI pipeline runs them.

`docker-compose.yml` starts the API and a PostgreSQL 13 database. The API waits for the database health check before starting, and the data is kept in the `db-data` volume.

```bash
cp .env.example .env   # optional: the defaults match application.properties
docker compose up -d --build
```

The API is then available on http://localhost:8080 (Swagger UI) and http://localhost:8080/api/workshops. Check the health of both containers with `docker compose ps`. `docker compose down` stops them and keeps the data; `docker compose down -v` also deletes the database volume.

## Local development

Prerequisites:

- JDK 21 (Gradle 8.7 cannot run on a newer JDK). If several JDKs are installed, point `JAVA_HOME` to JDK 21 before running Gradle.
- Docker, to run the PostgreSQL 13 database.
- Port `8080` (API) and port `5432` (PostgreSQL) must be free.

Start a local database matching `application.properties`:

```bash
docker run -d --name workshops-db -p 5432:5432 \
  -e POSTGRES_USER=workshops_user -e POSTGRES_PASSWORD=oc2024 -e POSTGRES_DB=workshopsdb \
  postgres:13
```

Then run `./gradlew bootRun`. Hibernate creates the tables on startup (`ddl-auto=update`).

- Swagger UI: http://localhost:8080/
- API endpoints are prefixed with `/api` (for example `GET http://localhost:8080/api/workshops`).

## Configuration

You can configure the application with these environment variables

- SPRING_DATASOURCE_URL: JDBC URI for DB access (ex. jdbc:postgresql://db:5432/mydatabase)
- SPRING_DATASOURCE_USERNAME: Database user name used by the application
- SPRING_DATASOURCE_PASSWORD: Database user password used by the application

## Testing

We take testing seriously! To verify the correctness of our application, run the following command:

```bash
./gradlew clean test
```

During execution junit reports are generated in the `build/test-results/test` folder.

### Unified test script

`run-tests.sh` is the same file in the back-end and front-end repositories. It detects the project type (Gradle or npm), checks the required tools, runs the unit tests and collects the JUnit XML reports in `test-results/`. The CI workflow uses it too.

```bash
./run-tests.sh
```

On Windows, run it from Git Bash. `JAVA_HOME` must point to a JDK 21, the version declared in `system.properties`.

| Exit code | Meaning |
|-----------|---------|
| `0` | All tests passed |
| `1` | At least one test failed |
| `2` | The tests could not run (missing tool, wrong JDK, compilation error...) |

## Continuous integration

The GitHub Actions workflow `.github/workflows/ci.yml` runs on every pull request and on every push to `main`. It is the same file in the back-end and front-end repositories. In this one, it:

1. sets up Java 21 and the Gradle cache;
2. runs `./run-tests.sh`;
3. publishes the JUnit report, visible in the "Test report" check and in the run summary.

The `Tests` job must pass before a pull request can be merged into `main`.

### Docker image

When the tests pass, the `Docker image` job builds the `Dockerfile` and pushes the image to the GitHub Container Registry. The tag is the branch name followed by the short commit SHA (a `/` in the branch name becomes `-`), for example `ghcr.io/wn59/projet6_back:main-a1b2c3d`. Pull requests from forks only build the image.

```bash
docker pull ghcr.io/wn59/projet6_back:<tag>
```

The API needs a PostgreSQL database: `docker-compose.yml` shows the required `SPRING_DATASOURCE_*` variables.

### Releases

On every push to `main`, once the image is published, the `Release` job runs [semantic-release](https://semantic-release.gitbook.io/). It reads the [Conventional Commits](https://www.conventionalcommits.org/) since the last version and decides the next one:

| Commit on `main` | Release |
|---|---|
| `fix: ...` | patch (`1.0.1`) |
| `feat: ...` | minor (`1.1.0`) |
| `feat!: ...` or `BREAKING CHANGE:` in the footer | major (`2.0.0`) |
| `docs:`, `test:`, `ci:`, `chore:`... | none |

Pull requests are squashed, so the pull request title is the commit message that counts.

For each release, `set-version.sh` writes the version in `build.gradle`, the image `ghcr.io/wn59/projet6_back:<version>` is pushed, then the `v<version>` tag and the GitHub release with its changelog are created. The updated file is not committed: `main` is protected, and the Git tag is the source of truth. The settings are in `.releaserc.yml`.

## Packaging

When you’re ready to package the application for deployment, create a deployable WAR file:

```bash
./gradlew bootWar
```

The generated war file can be used with many application servers such as Tomcat, Wildfly...

## Publishing to GitLab Registry

To publish your application to a GitLab registry, follow these steps:

1. Set up your GitLab project.
2. Ensure you have the following environment variables configured:

   - GITLAB_PROJECT_ID: The ID of your GitLab project.
   - GITLAB_TOKEN_NAME: The name of the GitLab access token.
   - GITLAB_TOKEN: Your GitLab access token.

3. Execute the following command to publish your application:
   ```bash
   ./gradlew publish
   ```
   Remember to replace placeholders with actual values specific to your project.

Feel free to enhance this README with additional details, such as API endpoints, security considerations, and deployment instructions. Happy organizing! 🚀
