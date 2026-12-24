# CivicLens Lite

### Smarter Civic Reporting. Stronger Communities.

CivicLens Lite is a Flutter and Serverpod-powered civic issue reporting platform that connects citizens with authorities through a simple, transparent and location-aware reporting workflow.

## The Problem

Citizens often face difficulties reporting everyday civic issues such as damaged roads, garbage accumulation, drainage problems, water supply interruptions and faulty street lights.

Common challenges include:

- Lack of a centralized reporting platform.
- Difficulty tracking complaint progress.
- Repeated complaints about the same issue.
- Manual identification of urgent problems.
- Limited transparency between citizens and authorities.

## Our Solution

CivicLens Lite provides a centralized digital platform where citizens can report civic problems and authorities can prioritize, manage and resolve them efficiently.

The platform combines location-based reporting, intelligent prioritization, duplicate detection and transparent complaint tracking.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform frontend |
| Dart | Application development |
| Serverpod 4.2.0 | Backend and API |
| PostgreSQL | Persistent database |
| Serverpod Authentication | Secure user authentication |
| OpenStreetMap | Geographic visualization |
| Geolocator | GPS location detection |
| Image Picker | Photo evidence |
| GitHub Codespaces | Development environment |
| Serverpod Cloud | Planned deployment |

## System Architecture

    Citizen / Authority
            |
       Flutter App
            |
       Serverpod API
            |
       PostgreSQL

## User Roles

### Citizen

- Register and securely log in.
- Submit civic complaints.
- Attach photographic evidence.
- Capture GPS coordinates.
- View nearby complaints.
- Track complaint progress.
- Receive duplicate complaint warnings.

### Authority

- Access an administrative dashboard.
- Monitor reported civic issues.
- View priority-based complaint queues.
- Analyze complaint statistics.
- Update complaint resolution status.
- Monitor overall resolution performance.

## Core Features

### 1. Location-Based Civic Reporting

Citizens can submit complaints containing:

- Issue title and description.
- Civic issue category.
- Location information.
- GPS coordinates.
- Photographic evidence.

### 2. Smart Priority Engine

Complaints are automatically prioritized based on category, resolution status and waiting time.

| Category | Initial Priority |
|---|---|
| Electricity | High |
| Water Supply | High |
| Roads | Medium |
| Drainage | Medium |
| Garbage | Medium |
| Street Lights | Medium |
| Other | Low |

Unresolved complaints waiting three or more days receive increased priority, subject to the priority calculation rules. Resolved complaints receive Low priority.

### 3. Duplicate Complaint Detection

The application warns citizens about potentially duplicate complaints when:

- The category matches.
- The existing complaint is unresolved.
- Both complaints have GPS coordinates.
- The distance is within 500 meters.

This helps reduce unnecessary duplicate submissions.

### 4. Complaint Tracking

Citizens can follow complaint progress through four stages:

**Submitted → Pending Review → In Progress → Resolved**

### 5. Interactive Geographic Map

CivicLens Lite uses OpenStreetMap to visualize geographically tagged complaints.

- Category-based markers.
- Geographic issue distribution.
- Location-based complaint discovery.

### 6. Authority Analytics Dashboard

The authority dashboard provides:

- Total complaint statistics.
- Pending and resolved complaint counts.
- Priority-based complaint queues.
- Resolution rate.
- Complaint distribution analytics.
- Frequently reported locations.
- Administrative status management.

### 7. Secure Role-Based Access

The platform separates citizen and authority functionality using backend authorization.

- Authenticated complaint submission.
- Citizen and administrator roles.
- Administrator-only status updates.
- Protected report access.
- Secure password hashing.

### 8. Safe Demo Environment

Dedicated demonstration accounts allow hackathon judges to explore the application without modifying genuine complaint records.

- Separate demonstration reports.
- Isolated demo administrator access.
- Location-based demo citizen experience.
- Backend-enforced demo data protection.

## Supported Civic Issue Categories

- Roads
- Water Supply
- Electricity
- Garbage
- Street Lights
- Drainage
- Other

## Complaint Status Workflow

    Pending
       |
       v
    In Progress
       |
       v
    Resolved

## Project Structure

    ServerPod-Hackathon/
    |
    |-- hello_serverpod_flutter/   Flutter application
    |-- hello_serverpod_server/    Serverpod backend
    |-- hello_serverpod_client/    Generated Dart API client
    |-- README.md

## Getting Started

### Prerequisites

- Git
- Flutter SDK
- Dart SDK
- Serverpod CLI 4.2.0
- A supported Flutter development environment

### 1. Clone the Repository

    git clone https://github.com/Arman-Khan713/ServerPod-Hackathon.git
    cd ServerPod-Hackathon
    git checkout civic-lens-lite

### 2. Install Flutter Dependencies

    cd hello_serverpod_flutter
    flutter pub get

### 3. Start the Backend

From the project root:

    cd hello_serverpod_server
    serverpod runner start

The backend requires a correctly configured Serverpod environment and PostgreSQL database.

### 4. Build the Flutter Web Application

    cd hello_serverpod_flutter
    flutter build web --release

Configure the Flutter application's API URL to point to the running Serverpod backend.

## Testing and Verification

The project includes automated backend authorization and demo isolation tests.

### Verified authorization tests

- Unauthenticated users cannot create reports.
- Citizens cannot access administrator report listings.
- Citizens cannot update complaint statuses.
- Demo administrators cannot modify genuine reports.
- Demo administrators see only demo reports.
- Demo citizens see nearby demo reports.
- Genuine administrators can access genuine and demo reports.

### Run the tests

From the server directory, with the test database running:

    dart test test/integration/report_authorization_test.dart --reporter expanded

### Verified results

- 7 automated authorization tests passed.
- Flutter static analysis passed.
- Flutter web release build completed.
- Citizen and authority demo workflows manually verified.

## Cloud Deployment

Serverpod Cloud is the intended deployment platform for CivicLens Lite.

Deployment requires a valid Serverpod Cloud project and the necessary deployment configuration.

Deployment status: **Pending cloud deployment verification.**

## Future Improvements

- Automated complaint assignment to relevant departments.
- Real-time complaint status notifications.
- More detailed resolution timelines.
- Advanced geographic analytics.
- Enhanced mobile accessibility.

## Project Vision

CivicLens Lite aims to make civic reporting simpler, more transparent and more actionable by connecting citizens and authorities through a shared digital platform.

---

**Built with Flutter, Serverpod and PostgreSQL.**
