# SEMAN API Specification

> Backend integration contract for the SEMAN Women's Personal Safety mobile app.  
> Base URL: `https://api.seman.app/api/v1`  
> All responses wrap data in `{ "data": ... }` unless noted. Auth: Bearer JWT in `Authorization` header.

---

## Table of Contents

1. [Authentication](#1-authentication)
2. [Map Layers — Safety Zones, Corridors & Havens](#2-map-layers)
3. [Safe Route Calculation](#3-safe-route-calculation)
4. [Place / Destination Search](#4-place--destination-search)
5. [Safety Reports](#5-safety-reports)
6. [Server Alerts — Push & Poll](#6-server-alerts)
7. [SOS Trigger](#7-sos-trigger)
8. [Reverse Geocoding](#8-reverse-geocoding)
9. [Error Format](#9-error-format)

---

## 1. Authentication

### `POST /auth/token`
Exchange Firebase ID token for a SEMAN JWT.

**Request**
```json
{ "firebase_id_token": "eyJhb..." }
```
**Response**
```json
{
  "data": {
    "access_token": "eyJhb...",
    "expires_in": 3600,
    "user_id": "usr_8f3a"
  }
}
```

---

## 2. Map Layers

### `GET /map/layers`

Returns safety zones (polygons), corridor lighting data (polylines), and verified safe havens (points) for the visible map region.

**Query params**

| Param | Type | Description |
|---|---|---|
| `lat` | float | Center latitude |
| `lng` | float | Center longitude |
| `radius_km` | float | Radius in km (default: 2.5) |

**Response** — consumed by `MapNotifier.applyBackendMapLayers(json)`

```json
{
  "data": {
    "zones": [
      {
        "id": "zone_001",
        "zone_type": "safe",
        "label": "University District",
        "polygon_points": [
          { "lat": 9.0210, "lng": 38.7650 },
          { "lat": 9.0230, "lng": 38.7680 },
          { "lat": 9.0200, "lng": 38.7700 },
          { "lat": 9.0185, "lng": 38.7660 }
        ]
      },
      {
        "id": "zone_002",
        "zone_type": "caution",
        "label": "South Market Alley",
        "polygon_points": [
          { "lat": 9.0100, "lng": 38.7580 },
          { "lat": 9.0115, "lng": 38.7610 },
          { "lat": 9.0095, "lng": 38.7620 }
        ]
      },
      {
        "id": "zone_003",
        "zone_type": "danger",
        "label": "East Rail Underpass",
        "polygon_points": [
          { "lat": 9.0050, "lng": 38.7720 },
          { "lat": 9.0065, "lng": 38.7745 },
          { "lat": 9.0045, "lng": 38.7755 }
        ]
      }
    ],
    "corridors": [
      {
        "id": "corr_001",
        "lighting_status": "well_lit",
        "safety_score": 92,
        "label": "Bole Road Main",
        "warning_reason": null,
        "polyline": [
          { "lat": 9.0155, "lng": 38.7658 },
          { "lat": 9.0165, "lng": 38.7670 },
          { "lat": 9.0180, "lng": 38.7680 }
        ]
      },
      {
        "id": "corr_002",
        "lighting_status": "dim_path",
        "safety_score": 41,
        "label": "Kebena Alley Side Street",
        "warning_reason": "Broken streetlamps reported — 3 incidents last 7 days",
        "polyline": [
          { "lat": 9.0130, "lng": 38.7620 },
          { "lat": 9.0140, "lng": 38.7635 }
        ]
      }
    ],
    "havens": [
      {
        "id": "haven_001",
        "code": "MKT-H1",
        "name": "Merkato Haven Hub",
        "latitude": 9.0130,
        "longitude": 38.7500,
        "is_open_24_7": true,
        "verified": true
      },
      {
        "id": "haven_002",
        "code": "BOLE-PS",
        "name": "Bole Road Police Station",
        "latitude": 9.0050,
        "longitude": 38.7800,
        "is_open_24_7": true,
        "verified": true
      }
    ]
  }
}
```

**Zone `zone_type` values:** `"safe"` | `"caution"` | `"danger"`  
**Corridor `lighting_status` values:** `"well_lit"` | `"dim_path"` | `"unverified"`

---

## 3. Safe Route Calculation

### `POST /routes/safe`

Calculates the safest walking route between two coordinates, honoring user preferences.

**Request**
```json
{
  "origin": { "lat": 9.0155, "lng": 38.7658 },
  "destination": { "lat": 9.0208, "lng": 38.7678 },
  "preferences": {
    "prefer_well_lit": true,
    "avoid_dim_corridors": true,
    "include_verified_havens": true,
    "share_live_telemetry": false
  }
}
```

**Response** — consumed by `MapNotifier.applyBackendRoute(json)`

```json
{
  "data": {
    "route_id": "route_a93f",
    "destination_name": "Central Station",
    "safety_score_percent": 94,
    "eta_minutes": 11,
    "distance_meters": 820,
    "is_live_corridor_healthy": true,
    "polyline": [
      { "lat": 9.0155, "lng": 38.7658 },
      { "lat": 9.0170, "lng": 38.7662 },
      { "lat": 9.0185, "lng": 38.7668 },
      { "lat": 9.0208, "lng": 38.7678 }
    ]
  }
}
```

> **Note:** `polyline` is an ordered list of `{lat, lng}` waypoints. The last point is treated as the destination marker on the map. The app renders a 10px chocolate base stroke + 4px dashed overlay on the `FlutterMap` `PolylineLayer`.

---

## 4. Place / Destination Search

### `GET /places/search`

**Query params**

| Param | Type | Description |
|---|---|---|
| `q` | string | Search query |
| `lat` | float | User's current latitude |
| `lng` | float | User's current longitude |
| `limit` | int | Max results (default: 5) |

**Response**
```json
{
  "data": [
    {
      "id": "place_001",
      "name": "Central Station",
      "subtitle": "0.8 km • 94% Safe Corridor",
      "safety_percent": 94,
      "eta_minutes": 11,
      "is_haven": false,
      "location": { "lat": 9.0208, "lng": 38.7678 }
    },
    {
      "id": "place_002",
      "name": "Merkato Haven Hub",
      "subtitle": "24/7 Verified Safe Point",
      "safety_percent": 98,
      "eta_minutes": 7,
      "is_haven": true,
      "location": { "lat": 9.0130, "lng": 38.7500 }
    }
  ]
}
```

---

## 5. Safety Reports

### `POST /reports`

Submit a community safety report from the Report screen.

**Request**
```json
{
  "latitude": 9.0108,
  "longitude": 38.7613,
  "area_label": "4th St & Oak Ave • Current Location",
  "status": "unsafe",
  "hazard_tags": ["poor_lighting", "isolated_area"],
  "note": "Broken lamp post at corner. Very dark.",
  "submitted_at": "2026-11-28T18:00:00Z"
}
```

**`status` values:** `"safe"` | `"caution"` | `"unsafe"`  
**`hazard_tags` values:** `"poor_lighting"` | `"isolated_area"` | `"suspicious_activity"` | `"road_hazard"` | `"high_foot_traffic"`

**Response**
```json
{
  "data": {
    "report_id": "rep_7a2b",
    "accepted": true,
    "community_impact": "Your report has been validated and will update the safety map within 15 minutes."
  }
}
```

### `GET /reports/nearby`

**Query params:** `lat`, `lng`, `radius_km` (default 1.0), `limit` (default 10)

---

## 6. Server Alerts

The app supports two delivery modes for server alerts:

### Mode A — Firebase Cloud Messaging (FCM / APNs) Push

Backend sends a data-only FCM message. The app's `ServerAlertsNotifier.receiveServerAlert(alert)` processes it and shows a `flutter_local_notifications` local notification + in-app `ServerAlertBanner`.

**FCM data payload** (all string values):
```json
{
  "type": "seman_alert",
  "id": "srv_alert_001",
  "title": "Safety Alert — High-Risk Area",
  "body": "High-risk corridor reported near Kebena Alley. Avoid if possible.",
  "severity": "critical",
  "area_label": "Kebena Alley Side Street",
  "received_at": "2026-11-28T18:05:00Z",
  "latitude": "9.0135",
  "longitude": "38.7625"
}
```

**`severity` values:** `"info"` | `"warning"` | `"critical"`

### Mode B — HTTP Polling (fallback)

### `GET /alerts/active`

Returns the latest unacknowledged alert for the user, if any.

**Response**
```json
{
  "data": {
    "id": "srv_alert_001",
    "title": "Safety Alert — High-Risk Area",
    "body": "High-risk corridor reported near Kebena Alley. Avoid if possible.",
    "severity": "critical",
    "area_label": "Kebena Alley Side Street",
    "received_at": "2026-11-28T18:05:00Z",
    "latitude": 9.0135,
    "longitude": 38.7625
  }
}
```

Returns `{ "data": null }` if no active alert.

### `POST /alerts/{id}/ack`

Acknowledge (dismiss) an alert.

**Request:** empty body or `{}`  
**Response:** `{ "data": { "acknowledged": true } }`

---

## 7. SOS Trigger

### `POST /sos/trigger`

Notifies the backend that an SOS has been dispatched. Backend may store the event and stream GPS.

**Request**
```json
{
  "user_id": "usr_8f3a",
  "latitude": 9.0108,
  "longitude": 38.7613,
  "area_label": "4th St & Oak Ave • Current Location",
  "battery_level": "84%",
  "contacts_notified": [
    { "name": "Mom", "phone": "+1 (555) 914-2201" }
  ],
  "triggered_at": "2026-11-28T18:10:00Z"
}
```

**Response**
```json
{
  "data": {
    "sos_id": "sos_x91c",
    "tracking_url": "https://seman.live/loc/8492",
    "acknowledged": true
  }
}
```

> **Important:** SMS dispatch is handled natively on-device (Android: `SmsManager` direct send; iOS: `MFMessageComposeViewController` pre-fill). The backend SOS trigger is an async audit log — it does **not** send the SMS.

---

## 8. Reverse Geocoding

### `GET /geocoding/reverse`

**Query params:** `lat`, `lng`

**Response**
```json
{
  "data": {
    "area_label": "4th St & Oak Ave • Central District",
    "city": "Addis Ababa",
    "country": "Ethiopia"
  }
}
```

---

## 9. Error Format

All errors follow:
```json
{
  "error": {
    "code": "UNAUTHORIZED",
    "message": "JWT token expired or invalid.",
    "status": 401
  }
}
```

**Common error codes:** `UNAUTHORIZED` · `FORBIDDEN` · `NOT_FOUND` · `VALIDATION_ERROR` · `SERVER_ERROR`

---

## App-Side Integration Notes

| Feature | App Call | Trigger |
|---|---|---|
| Map layers | `mapNotifier.applyBackendMapLayers(json)` | On map load, every 5 min |
| Safe route | `mapNotifier.applyBackendRoute(json)` | After destination selected |
| Place search | Replaces static `_suggestions` list | On search query change (debounced 400ms) |
| Server alert push | `serverAlertsNotifier.receiveServerAlert(ServerAlert.fromJson(fcmData))` | FCM `onMessage` / `onBackgroundMessage` |
| Server alert poll | `GET /alerts/active` → same call | Every 60s fallback |
| Alert ack | `POST /alerts/{id}/ack` | On "I'm Safe" or "Send SOS" tap |
| SOS audit | `POST /sos/trigger` | After SMS dispatch completes |
| GPS sync | `mapNotifier.syncUserGpsLocation()` | On recenter button tap |
