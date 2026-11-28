# SEMAN Backend API Specification (`api.md`)

This document defines the exact HTTP/JSON contract that the **SEMAN** Flutter mobile app (`mobile/`) expects from the backend service. All endpoints, field names, enum values, validation constraints, and response structures are aligned with the UI and models in `mobile/lib/core/`.

---

## 1. Base URL, Versioning & Headers

- **Base URL:** `https://<your-domain>/api/v1` (configured in `SemanApiEndpoints.baseUrl`)
- **Content-Type:** `application/json; charset=utf-8`
- **Authentication:** `Authorization: Bearer <access_token>`
- **Recommended Client Headers:**
  - `X-Client-Platform: android | ios`
  - `X-App-Version: 1.0.0+1`
  - `Idempotency-Key: <uuid>` (required on `POST /reports` and `POST /sos/trigger` for safe offline queue retries)

### Standard Response Envelope

**Success:**
```json
{
  "data": {},
  "meta": {
    "request_id": "req_01J...",
    "timestamp": "2026-11-28T14:30:00Z"
  }
}
```

**Error:**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Human-readable error description",
    "details": {
      "field": "reason"
    }
  }
}
```

Common HTTP Status Codes: `200 OK`, `201 Created`, `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`, `429 Too Many Requests`, `500 Internal Server Error`.

---

## 2. Authentication & Session

### `POST /auth/register`
Creates a user account (or promotes an anonymous device session).
- **Request:** `{ "email": "string", "password": "string", "display_name": "string" }`
- **Response (`201`):** `{ "data": { "user": { "id": "uuid", "display_name": "string" }, "access_token": "jwt", "refresh_token": "jwt", "expires_in": 3600 } }`

### `POST /auth/login`
- **Request:** `{ "email": "string", "password": "string" }`
- **Response (`200`):** Same token payload as `/auth/register`.

### `POST /auth/refresh`
- **Request:** `{ "refresh_token": "jwt" }`
- **Response (`200`):** `{ "data": { "access_token": "jwt", "refresh_token": "jwt", "expires_in": 3600 } }`

### `GET /auth/me`
- **Response (`200`):** `{ "data": { "id": "uuid", "display_name": "string", "active_shield": true } }`

---

## 3. Map, Safe Routes & Spatial Safety Layers (`MapScreen`)

### `GET /map/layers`
Fetches nearby verified Safe Havens, street illumination corridors (`well_lit` vs `dim_path`), and active caution/hazard alerts for the visible map viewport.

- **Query Parameters:**
  - `lat` (double, required)
  - `lng` (double, required)
  - `radius_m` (int, optional, default `1500`)
  - `include_lighting` (bool, optional, default `true`)
  - `include_havens` (bool, optional, default `true`)

- **Response (`200`):**
```json
{
  "data": {
    "havens": [
      {
        "id": "haven_04",
        "code": "Haven 04",
        "name": "Oak St Pharmacy",
        "latitude": 9.0119,
        "longitude": 38.7624,
        "is_open_24_7": true,
        "verified": true,
        "distance_m": 180
      }
    ],
    "corridors": [
      {
        "id": "corr_well_lit_1",
        "lighting_status": "well_lit",
        "safety_score": 95,
        "label": "Well-Lit",
        "polyline": [
          { "lat": 9.0108, "lng": 38.7613 },
          { "lat": 9.0124, "lng": 38.7631 }
        ]
      },
      {
        "id": "corr_dim_1",
        "lighting_status": "dim_path",
        "safety_score": 42,
        "label": "Dim Path",
        "warning_reason": "Low streetlamp coverage reported",
        "polyline": [
          { "lat": 9.0121, "lng": 38.7634 },
          { "lat": 9.0135, "lng": 38.7641 }
        ]
      }
    ],
    "radar_status": "ACTIVE"
  }
}
```

### `GET /places/search`
Powers the floating pill search bar on `MapScreen` (`"Search destination, havens, or addresses..."`).

- **Query Parameters:** `q` (string, required), `lat` (double, required), `lng` (double, required), `limit` (int, optional, default `8`)
- **Response (`200`):**
```json
{
  "data": [
    {
      "id": "dest_central_station",
      "name": "Central Station",
      "subtitle": "Transit Hub • Well-Lit Corridor",
      "latitude": 9.0155,
      "longitude": 38.7662,
      "is_haven": false,
      "estimated_safety_percent": 94,
      "estimated_eta_minutes": 28
    }
  ]
}
```

### `POST /routes/safe`
Computes the safest walking corridor between origin and destination using user preferences (`RoutePreferences`).

- **Request:**
```json
{
  "origin": { "lat": 9.0108, "lng": 38.7613 },
  "destination": { "place_id": "dest_central_station", "lat": 9.0155, "lng": 38.7662 },
  "preferences": {
    "prefer_well_lit": true,
    "avoid_dim_corridors": true,
    "include_verified_havens": true,
    "share_live_telemetry": false
  }
}
```
- **Response (`200`):**
```json
{
  "data": {
    "route_id": "route_central_station",
    "destination_name": "Central Station",
    "safety_score_percent": 94,
    "eta_minutes": 28,
    "distance_meters": 2100,
    "is_live_corridor_healthy": true,
    "polyline": [
      { "lat": 9.0108, "lng": 38.7613 },
      { "lat": 9.0121, "lng": 38.7622 },
      { "lat": 9.0155, "lng": 38.7662 }
    ],
    "waypoints": [
      {
        "type": "haven",
        "label": "Haven 04",
        "lat": 9.0121,
        "lng": 38.7622
      },
      {
        "type": "well_lit",
        "label": "Well-Lit",
        "lat": 9.0132,
        "lng": 38.7635
      }
    ],
    "caution_corridors": [
      {
        "label": "Dim Path",
        "lat": 9.0138,
        "lng": 38.7646,
        "note": "Bypassed by active route"
      }
    ]
  }
}
```

---

## 4. Community Safety Reports (`ReportScreen`)

### `GET /geocoding/reverse`
Resolves the user's current GPS coordinates into the short intersection label displayed in the **Detected Area** card (e.g. `"4th St & Oak Ave • Current Location"`).

- **Query Parameters:** `lat` (double, required), `lng` (double, required)
- **Response (`200`):**
```json
{
  "data": {
    "area_label": "4th St & Oak Ave",
    "neighborhood": "Downtown",
    "city": "Springfield"
  }
}
```

### `POST /reports`
Submits an area safety status report. Supports offline-first idempotency via `client_report_id` so queued `sqflite` reports are never duplicated on retry.

- **Validation Rules:**
  - `status`: required, one of `"safe" | "caution" | "unsafe"`
  - `hazard_tags`: optional array of `"poor_lighting" | "isolated_area" | "suspicious_activity" | "road_hazard" | "high_foot_traffic"`
  - `note`: optional string, max **200 characters**
  - `client_report_id`: required string (unique per client report)

- **Request:**
```json
{
  "client_report_id": "cli_1764341400123",
  "area_label": "4th St & Oak Ave • Current Location",
  "latitude": 9.0108,
  "longitude": 38.7613,
  "status": "caution",
  "hazard_tags": ["poor_lighting", "isolated_area"],
  "note": "Streetlamp near the corner is out.",
  "created_at": "2026-11-28T14:30:00Z"
}
```

- **Response (`201`):**
```json
{
  "data": {
    "id": "rep_98123",
    "client_report_id": "cli_1764341400123",
    "status": "caution",
    "synced": true,
    "created_at": "2026-11-28T14:30:01Z"
  }
}
```

### `GET /reports/nearby`
Fetches recent community reports to display on the map and inform corridor scores.
- **Query Parameters:** `lat`, `lng`, `radius_m` (default `1500`), `since` (ISO-8601 UTC timestamp, optional)
- **Response (`200`):** `{ "data": [ ...SafetyReport[] ] }`

---

## 5. Emergency Contacts & SOS Protocol Config (`ConfigScreen`)

### `GET /config`
Fetches the user's priority emergency contacts, custom SOS payload template, and Active Shield status.

- **Response (`200`):**
```json
{
  "data": {
    "active_shield": true,
    "sos_template": "EMERGENCY: I need immediate assistance! Here is my live SEMAN GPS location: {Current_Address} | Battery: {Battery_Level}",
    "contacts": [
      {
        "id": "contact_1",
        "name": "Mom",
        "phone": "+1 (555) 914-2201",
        "priority_rank": 1,
        "role_label": "Primary"
      },
      {
        "id": "contact_2",
        "name": "Mark (Brother)",
        "phone": "+1 (555) 438-7719",
        "priority_rank": 2,
        "role_label": "Secondary"
      }
    ]
  }
}
```

### `PUT /config/sos-template`
Saves the custom SOS payload template.
- **Validation Rules:**
  - `sos_template`: non-empty string, max **320 characters**
  - Supported dynamic telemetry tokens: `{Current_Address}`, `{Battery_Level}`, `{Map_Link}`
- **Request:** `{ "sos_template": "string", "active_shield": true }`
- **Response (`200`):** `{ "data": { "sos_template": "string", "valid_beacon_format": true, "updated_at": "2026-11-28T14:35:00Z" } }`

### Emergency Contacts CRUD
- **`GET /contacts`** → returns `{ "data": [ ...EmergencyContact[] ] }` ordered by `priority_rank` ascending.
- **`POST /contacts`** → Request: `{ "name": "string", "phone": "string", "role_label": "string" }` → `201` with created contact and assigned `priority_rank`.
- **`PATCH /contacts/{id}`** → Request: `{ "name"?: "string", "phone"?: "string", "role_label"?: "string" }` → `200`.
- **`DELETE /contacts/{id}`** → `200` (backend re-normalizes remaining `priority_rank` values `1, 2, 3...`).
- **`PUT /contacts/reorder`** → Request: `{ "ordered_ids": ["contact_2", "contact_1"] }` → `200`.

---

## 6. Level 4 SOS Dispatch & Live Telemetry (`SOS` Action)

### `POST /sos/trigger`
Triggered from the floating Route Summary Card `SOS` button. Generates a shareable live tracking URL (`{Map_Link}`), resolves the payload, and dispatches alerts (SMS / Push / Automated Call) to all configured emergency contacts in priority order.

- **Request:**
```json
{
  "client_sos_id": "sos_cli_1764341600",
  "latitude": 9.0108,
  "longitude": 38.7613,
  "address": "4th St & Oak Ave",
  "battery_level": 84,
  "route_id": "route_central_station",
  "message_override": "EMERGENCY: I need immediate assistance! Here is my live SEMAN GPS location: 4th St & Oak Ave | Battery: 84%"
}
```
- **Response (`201`):**
```json
{
  "data": {
    "sos_id": "sos_live_8492",
    "status": "dispatched",
    "tracking_url": "https://seman.live/loc/8492",
    "dispatched_at": "2026-11-28T14:40:00Z",
    "dispatches": [
      { "contact_id": "contact_1", "name": "Mom", "channel": "sms", "status": "sent" },
      { "contact_id": "contact_2", "name": "Mark (Brother)", "channel": "sms", "status": "sent" }
    ]
  }
}
```

### `POST /sos/{sos_id}/telemetry`
Streams periodic GPS + battery breadcrumbs while an SOS alert is active.
- **Request:** `{ "latitude": 9.0112, "longitude": 38.7618, "battery_level": 83, "speed_mps": 1.4, "recorded_at": "2026-11-28T14:40:15Z" }`
- **Response (`202`):** `{ "data": { "accepted": true } }`

### `POST /sos/{sos_id}/resolve`
Ends the active SOS beacon when the user taps **"I Am Safe — End SOS Beacon"**.
- **Request:** `{ "resolution": "user_safe", "resolved_at": "2026-11-28T14:45:00Z" }`
- **Response (`200`):** `{ "data": { "sos_id": "sos_live_8492", "status": "resolved" } }`
