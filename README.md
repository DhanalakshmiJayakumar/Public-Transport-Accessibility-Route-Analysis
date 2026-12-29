# Public Transport Accessibility & Route Analysis in Kerala


## Project Overview

This project analyses the public transport network of **Kochi, Kerala**, using General Transit Feed Specification (GTFS) data.

The objective is to explore the bus and ferry network, understand route distribution, examine scheduled trips, identify frequently served stops, and visualize the transport network using data analytics and GIS tools.

The project follows an end-to-end data analytics workflow, from data collection and cleaning to SQL analysis, geospatial visualization, and interactive dashboard development.

## Tech Stack

- **Programming:** Python
- **Database:** PostgreSQL
- **SQL:** Data querying and analysis
- **GIS:** QGIS
- **Data Visualization:** Power BI
- **Data Format:** GTFS (General Transit Feed Specification)
- **Tools:** VS Code, pgAdmin 4

## Project Workflow

1. **Data Collection:** Collected Kochi public transport GTFS datasets.
2. **Data Cleaning:** Cleaned and validated GTFS files using Python.
3. **Database Management:** Imported the cleaned datasets into PostgreSQL.
4. **SQL Analysis:** Analysed routes, trips, stops, and transport schedules.
5. **GIS Analysis:** Visualized bus and ferry routes using QGIS.
6. **Dashboard Development:** Created an interactive Power BI dashboard to present key findings.

## Dataset Overview

The project uses GTFS data representing the Kochi public transport network.

| Dataset | Records |
|---|---:|
| Stops | 3,258 |
| Routes | 473 |
| Trips | 933 |
| Stop Times | 46,648 |
| Shapes | 550,480 |

### Transport Modes

- **Bus:** 465 routes
- **Ferry:** 8 routes

## Key Findings

- The dataset contains 473 public transport routes, including 465 bus routes and 8 ferry routes.
- A total of 933 scheduled trips were identified.
- The network contains 3,258 recorded stops.
- Bus services account for the majority of scheduled trips.
- Direction 0 and Direction 1 have a nearly balanced distribution of scheduled trips.
- The analysis identified stops with higher scheduled trip frequency.
- QGIS was used to visualize the spatial distribution of the transport network.

**Note:** These findings are based on scheduled GTFS data, not actual passenger ridership.

## Project Limitations

- The analysis is based on scheduled GTFS data and does not represent actual passenger ridership.
- The dataset reflects a specific service period and may not represent the current transport network.
- Passenger demand, ticketing information, and real-time vehicle movements are not included.
- The analysis focuses on the available bus and ferry route information for Kochi.

## Project Structure

```text
Public Transport Accessibility & Route Analysis in Kerala/
│
├── 1- Dataset/
├── 2- Python/
├── 3- SQL/
├── 4- GIS/
├── 5- Power BI/
│
├── README.md
└── Project Documentation

```
## Project Limitations

- The analysis is based on scheduled GTFS data and does not represent actual passenger ridership.
- The dataset reflects a specific service period and may not represent the current transport network.
- Passenger demand, ticketing information, and real-time vehicle movements are not included.
- The analysis focuses on the available bus and ferry route information for Kochi.

## Dashboard Preview
<img width="1037" height="636" alt="Kochi_Public_Transport_Analysis png" src="https://github.com/user-attachments/assets/cdbad750-a2ea-4ed5-bc67-93d186293677" />




