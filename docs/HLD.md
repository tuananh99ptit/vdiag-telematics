# High-Level Design (HLD) — vdiag-telematics

## 1. System Architecture

```mermaid
flowchart LR
    subgraph ECU["Virtual ECU Layer"]
        MOCK[mock_ecu]
    end

    subgraph NET["Virtual Vehicle Networks"]
        VCAN[vcan0 - SocketCAN]
        VETH[veth0/veth1 - ecu_ns DoIP TCP:13400]
    end

    subgraph MID["Middleware Layer"]
        MW[vehicle_middleware<br/>epoll + PowerSM + Observer + ITransport]
    end

    subgraph IPC["Local IPC"]
        DBUS["sd-bus<br/>com.vdiag.VehicleMiddleware"]
    end

    subgraph APP["Application & Telematics Layer"]
        CLI[vdiag_cli]
        TEL[telematics_service<br/>Batcher + SafetyGate + MQTT/TLS]
        SQL[(SQLite WAL<br/>OfflineQueue)]
    end

    subgraph CLOUD["Local Backend"]
        MQTT[Mosquitto Broker<br/>TLS TCP:8883]
    end

    MOCK <--> VCAN
    MOCK <--> VETH
    VCAN <--> MW
    VETH <--> MW
    MW <--> DBUS
    DBUS <--> CLI
    DBUS <--> TEL
    TEL <--> SQL
    TEL <--> MQTT
```

## 2. Process & Interface Allocation

| Process | Role | Interfaces |
| :--- | :--- | :--- |
| `mock_ecu` | Simulates ECU signals, DIDs, DTCs, UDS responses, safety checks | `vcan0`, or TCP `10.10.10.2:13400` in `ecu_ns` |
| `vehicle_middleware` | Headless C++17 daemon (PowerSM, ISO-TP/UDS/DoIP client, Car Interface) | `ITransport`, `sd-bus` (`/com/vdiag/Vehicle`), `systemd` notify |
| `telematics_service` | Telemetry batching, Store-and-Forward, Remote Start/Charging gateway | `sd-bus` client, SQLite WAL, MQTT/TLS `localhost:8883` |
| `vdiag_cli` | Lightweight diagnostic/control CLI | `sd-bus` client |

## 3. MQTT Topic Plan (Phase 3)

| Topic | Direction | QoS | Notes |
| :--- | :--- | :--- | :--- |
| `vdiag/{vin}/telemetry` | Vehicle -> Broker | 1 | Batched periodic signals |
| `vdiag/{vin}/events` | Vehicle -> Broker | 1 | Priority DTC & power transitions |
| `vdiag/{vin}/cmd/engine_start` | Broker -> Vehicle | 1 | JSON with `cmd_id`, `action`, `expires_at` |
| `vdiag/{vin}/cmd/charging` | Broker -> Vehicle | 1 | JSON with `cmd_id`, `action`, `expires_at` |
| `vdiag/{vin}/cmd_ack` | Vehicle -> Broker | 1 | `ACK`/`NACK` + reason code |

## 4. Error & Recovery Strategy

- **ECU unreachable:** `DiagnosticClient` enforces `P2`/`N_Bs`/`N_Cr` timeouts and surfaces errors without blocking the `epoll` loop.
- **Broker outage:** `telematics_service` buffers QoS 1 messages in SQLite WAL (FIFO capped) and retries with exponential backoff + jitter; rows are deleted only after `PUBACK`.
- **Middleware hang/crash:** `systemd` restarts `vehicle_middleware` when `WATCHDOG=1` stops arriving or process exits unexpectedly.
