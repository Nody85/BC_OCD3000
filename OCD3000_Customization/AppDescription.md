# App Context: OCD3000 Extension

## 1. Application Overview
This application is a specific extension for the main framework **OCD3000 (Generic BC Quality Test Framework)** for Microsoft Dynamics 365 Business Central. 
Its main purpose is to adapt the universal test routines of the main framework to specific projects or customers without modifying the core code.

## 2. Core Capabilities
- **Subscribing to Publishers (Event Subscribers):** 
  The app hooks into the integration events (e.g., `OnBefore...`, `OnAfter...`) provided by the OCD3000 framework via event subscribers.
  
- **Overriding Default Settings:** 
  Custom rules, deviating publisher specifications (prefixes), or ignore lists (e.g., for specific pages or actions) are dynamically injected to control and override the validation logic of the main app.
  
- **Additional Test Routines:** 
  Extension of the *Structural Quality Checks* with individual architectural guidelines applicable to the respective project.

## 3. Architecture Guidelines
- **Dependency:** This app has a direct dependency on the OCD3000 main app.
- **No Redundancy:** No core functions from the main app are duplicated. Instead, only the designated events (hooks) are used.
- **Maintainability:** All app-specific exceptions and prefix rules are managed centrally in this app.