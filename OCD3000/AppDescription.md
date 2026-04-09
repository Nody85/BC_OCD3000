# App Context: Generic BC Quality Test Framework

## 1. Application Overview
This application serves as a **Universal and Generic Test Framework** for Microsoft Dynamics 365 Business Central. Its primary objective is to automatically validate the architectural quality, structural compliance, and code hygiene of Business Central extensions across different projects and publishers.

## 2. Core Components

- **Test Codeunits:** 
  A comprehensive suite of automated tests designed to validate the structural integrity of AL objects and enforce architectural rules.
  
- **Test Libraries:** 
  Reusable helper functions, assertion modules, and mock data generators. These libraries are designed to streamline the creation of reliable, maintainable AL tests without duplicating logic.
  
- **Structural Quality Checks:** 
  Specialized validation routines that analyze the Business Central object structure. Core capabilities include:
  - **Naming Convention Enforcement:** Automatically scanning all extension objects to ensure strict adherence to publisher prefixes (e.g., mandatory "RIB" prefix).
  - **UI Consistency Validation:** Comparing List pages and their corresponding Card pages to ensure actions are perfectly synchronized (matching Captions, RunObjectIDs, Promoted states, and relative display order).
  - **Property Enforcement:** Checking proper usage of standard properties for a clean code architecture.

## 3. Guidelines for the Gemini Agent
When assisting with this codebase, the Gemini Agent must:

- **Prioritize Structural Quality:** Always consider how code modifications impact the overall architecture and maintainability of the Business Central structure.
- **Leverage Existing Libraries:** Utilize the generic test libraries provided within this framework for any new test implementations instead of creating isolated, redundant code.
- **Enforce AL Best Practices:** Ensure that all generated AL objects, fields, and procedures strictly follow official Microsoft guidelines and the project's specific quality standards.
- **Maintain Reusability:** Keep test codeunits and libraries highly generic and universal so they can be easily applied to various Business Central projects.
- **Design for Extensibility:** Ensure the framework can be easily extended from the outside. Use event publishers (e.g., `OnBefore...`, `OnAfter...`) strategically to allow other apps to inject their own specific rules, publisher requirements, ignore lists, or custom validation logic without modifying the core framework.