# Steps to setup the code to start the hackathon

Steps to setup the code to start the hackathon.

This project deploys the Serverpod API and its PostgreSQL database to Serverpod Cloud. Flutter is not required for the deployment steps below.

## Prerequisites

- Git and access to this private GitHub repository.
- A Serverpod Cloud personal access token.
- A globally unique Serverpod Cloud project name.
- Billing configured on the Serverpod Cloud account when required for a Starter project.

## macOS

Run these commands in Terminal:

```bash
# Install Dart.
brew tap dart-lang/dart
brew trust dart-lang/dart
brew install dart

# Install the Serverpod Cloud CLI.
dart install serverpod_cloud_cli
export PATH="$HOME/Library/Application Support/Dart/install/bin:$PATH"

# Verify the tools.
dart --version
scloud --version

# Clone the repository.
git clone https://github.com/CodArtist/random-ideas-api.git
cd random-ideas-api/hello_serverpod_server

# Set your Cloud token and a globally unique project ID.
export SERVERPOD_CLOUD_TOKEN='your-serverpod-token'
PROJECT_NAME='your-unique-app-name'

# Create a database-enabled project and deploy the API and migrations.
scloud --token "$SERVERPOD_CLOUD_TOKEN" --yes --non-interactive \
  project create "$PROJECT_NAME" --enable-db

scloud --token "$SERVERPOD_CLOUD_TOKEN" --yes --non-interactive \
  deploy "$PROJECT_NAME"
```

## Windows

Run these commands in PowerShell:

```powershell
# Install Dart.
winget install --id=Google.DartSDK -e

# Close and reopen PowerShell, then install the Serverpod Cloud CLI.
dart install serverpod_cloud_cli
$env:Path += ";$env:LOCALAPPDATA\Dart\install\bin"

# Verify the tools.
dart --version
scloud --version

# Clone the repository.
git clone https://github.com/CodArtist/random-ideas-api.git
cd random-ideas-api\hello_serverpod_server

# Set your Cloud token and a globally unique project ID.
$env:SERVERPOD_CLOUD_TOKEN = "your-serverpod-token"
$projectName = "your-unique-app-name"

# Create a database-enabled project and deploy the API and migrations.
scloud --token $env:SERVERPOD_CLOUD_TOKEN --yes --non-interactive `
  project create $projectName --enable-db

scloud --token $env:SERVERPOD_CLOUD_TOKEN --yes --non-interactive `
  deploy $projectName
```

If Serverpod Cloud says the project ID already exists, choose a different name, such as `your-unique-app-name-2`. Cloud applies the committed database migrations during deployment.
