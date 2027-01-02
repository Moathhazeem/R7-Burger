R7 Burger | AI-Powered Food Ordering & Delivery App

R7 Burger is an AI-powered food ordering and delivery application designed to provide customers with a seamless digital ordering experience. The platform combines a modern Flutter mobile application, a structured REST API backend, a relational PostgreSQL database, and Google Gemini AI integration.

The project focuses on building a complete food ordering ecosystem with menu management, shopping cart, order processing, delivery tracking, and AI-assisted interactions.

---

Project Overview

R7 Burger is developed as a mobile-first food ordering platform with an Arabic-first interface and full Right-to-Left (RTL) support.

The system follows a client-server architecture, separating the Flutter mobile application, Express.js backend, and PostgreSQL database to maintain clear responsibilities and scalable data management.

Key Features

- Food Menu & Product Browsing: Browse available food products and menu categories.
- Shopping Cart: Manage selected products before placing an order.
- Checkout & Order Processing: Handle the ordering workflow.
- Order Tracking: Follow order progress and delivery status.
- Coupons & Discounts: Support promotional codes and discount workflows.
- Favorites: Save preferred food items for convenient access.
- Map-Based Delivery: Integrate interactive maps into delivery-related workflows.
- AI Ordering Assistant: Integrate Google Gemini AI to support conversational food ordering interactions.
- Arabic & RTL Support: Provide an Arabic-first mobile experience with appropriate right-to-left layouts.

---

Technology Stack

Mobile Application

- Flutter & Dart – Cross-platform mobile application development.
- Riverpod – State management.
- GoRouter – Declarative navigation and routing.
- Dio – HTTP client for REST API communication.
- flutter_map – Interactive map integration.

Backend Development

- Node.js – Backend runtime environment.
- Express.js – REST API development.
- TypeScript – Type-safe backend development.

Database & Data Management

- PostgreSQL – Relational database management system.
- SQL – Database schema design, queries, constraints, and data management.

The application uses PostgreSQL directly rather than relying on Supabase as its database layer.

Artificial Intelligence

- Google Gemini API – AI-powered conversational ordering assistant and intelligent interactions.

---

System Architecture

The project follows a three-layer client-server architecture:

             R7 BURGER PLATFORM
                     |
          Flutter Mobile Application
                     |
       --------------------------------
       |              |               |
    Riverpod       GoRouter          Dio
   State Mgmt      Navigation      HTTP Client
       |                              |
       |                         REST API
       |                              |
       |                       Express.js
       |                        TypeScript
       |                              |
       |                 -----------------------
       |                 |                     |
       |             PostgreSQL           Gemini API
       |              Database           AI Integration
       |                 |
       |            Data Management
       |
       --------------------------------

Architecture Responsibilities

Layer| Responsibility
Mobile| User interface, navigation, state management, and customer interactions
Backend| API endpoints, business logic, and request handling
Database| Relational data storage, integrity, and access control
AI Integration| Gemini-powered conversational interactions

---

Database Architecture

The database is designed using PostgreSQL with a relational approach, focusing on data integrity, consistency, and controlled access.

Database Statistics

Component| Implementation
Database Tables| 18
Foreign Key References| 26
CHECK Constraints| 19
Custom Types| 4
Row-Level Security Policies| 20

Database Design Highlights

- Relational database modeling.
- Foreign key relationships between entities.
- Data validation through CHECK constraints.
- Custom PostgreSQL types for structured data.
- Row-Level Security (RLS) policies for access control.
- SQL-based database operations.

---

Backend Development

The backend is built using Express.js and TypeScript, providing RESTful communication between the mobile application and the database layer.

API Implementation

The backend includes 15 REST API endpoints covering key application operations, including:

- Menu and product management.
- Coupon operations.
- Product recommendations.
- Order management.
- Order tracking.
- AI chat interactions.

The API layer acts as the communication bridge between the Flutter application, PostgreSQL database, and AI integration.

---

Mobile Application Structure

The Flutter application is developed using a modular approach with dedicated state management, navigation, networking, and map integration.

Implementation Statistics

Component| Count
Dart Source Files| 43
GoRouter Routes| 15

Main Technologies

- Riverpod for application state management.
- GoRouter for structured navigation.
- Dio for backend communication.
- flutter_map for map-based functionality.

---

Project Repository

GitHub Repository:
https://github.com/Moathhazeem/R7-Burger

---

Project Information

Detail| Information
Project Name| R7 Burger
Category| Food Ordering & Delivery
Platform| Flutter Mobile Application
Architecture| Client-Server
Backend| Express.js & TypeScript
Database| PostgreSQL
AI Integration| Google Gemini API
Development Period| December 2026 – Present
Development Status| In Development

---

## Author

**Moath Hazeem**

MIS Student | Full-Stack & Mobile Developer | AI Agents & Automation

- GitHub: https://github.com/Moathhazeem
- LinkedIn: https://linkedin.com/in/moathhazeem
- Behance: https://www.behance.net/moathhazeem

---

R7 Burger — Combining mobile development, relational database engineering, and artificial intelligence to build a modern food ordering experience.
