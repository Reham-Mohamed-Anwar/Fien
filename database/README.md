# F!en Database

## Overview
This directory contains the database schema and documentation for the F!en Lost & Found Platform.

## Database Information
- **DBMS:** PostgreSQL 19
- **Database Name:** fien_db
- **Administration Tool:** pgAdmin 4

## Database Components
- 14 Database Tables
- Primary Keys and Foreign Keys
- Relationships and Constraints
- Performance Indexes
- Database Functions and Triggers

## Project Files
| File | Description |
|---|---|
| `schema.sql` | Database creation script |
| `ERD.png` | Entity Relationship Diagram |
| `DATA_DICTIONARY.md` | Detailed table and column documentation |

## Setup Instructions
1. Install PostgreSQL.
2. Create a database named `fien_db`.
3. Execute `schema.sql` using pgAdmin 4 or the PostgreSQL command line.
4. Configure the Backend connection using your local database credentials.

## Important Notes
- Never commit database passwords or private credentials.
- The schema script should be executed on an empty database.
- The Backend is responsible for application-level workflows and authorization.

## Status
Core database schema and validation rules have been implemented and tested.