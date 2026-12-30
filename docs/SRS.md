# Software Requirements Specification (SRS) — vdiag-telematics

Baseline: v0.1.0 (Phase 0)

| ID | Category | Requirement | Component | Acceptance Criteria |
| :--- | :--- | :--- | :--- | :--- |
| REQ-001 | Functional | Encode/decode CAN signals from JSON config (bit offset, length, Intel/Motorola endianness, signed, factor/offset). | `vdiag_common` | Unit tests pass for unsigned, signed, cross-byte, and boundary values. |
| REQ-002 | Functional | Frame and reassemble multi-frame payloads per ISO 15765-2 (SF, FF, CF, FC, BS, STmin, timeouts). | `vdiag_common` | 50B and 200B payloads reassemble cleanly; bad SN and timeout trigger errors. |
| REQ-003 | Functional | Support UDS (ISO 14229) subset: `0x10`, `0x22`, `0x19`, `0x14`, `0x3E`, `0x7F` NRCs. | `vdiag_common`, `mock_ecu` | Positive (`SID+0x40`) and negative (`0x7F`) responses verified. |
| REQ-004 | Architecture | Abstract diagnostic transport behind `ITransport` for SocketCAN and DoIP. | `vehicle_middleware` | Switching config `"can"` / `"doip"` requires zero change in `DiagnosticClient`. |
| REQ-005 | Functional | Support DoIP (ISO 13400-2) over Ethernet (`veth`/`ecu_ns`): Routing Activation and Diagnostic Message. | `vehicle_middleware`, `mock_ecu` | Handles split/coalesced TCP frames and reads DID/DTC via `10.10.10.2:13400`. |
| REQ-006 | Performance | Non-blocking event loop using `epoll`, `timerfd`, and `signalfd` without Qt dependency. | `vehicle_middleware` | Clean shutdown on `SIGINT`/`SIGTERM`; zero fd leaks. |
| REQ-007 | Functional | Manage vehicle power states (`OFF`, `ACC`, `IGN`, `SLEEP`) via State Machine. | `vehicle_middleware` | Rejects illegal transitions and handles idle sleep timer. |
| REQ-008 | Interface | Expose Car & Diagnostic APIs over `sd-bus` (`com.vdiag.VehicleMiddleware`). | `vehicle_middleware` | Verified via `busctl` and `vdiag_cli`. |
| REQ-009 | Reliability | Support `systemd` lifecycle (`READY=1`, `WATCHDOG=1`). | `vehicle_middleware` | `systemctl` reports active; restarts after `kill -9`. |
| REQ-010 | Functional | Batch telemetry and publish via MQTT over TLS (QoS 1) with exponential backoff + jitter. | `telematics_service` | Broker rejects unencrypted/untrusted clients; auto-reconnects after outage. |
| REQ-011 | Reliability | Persist undelivered telemetry in SQLite (`WAL`, FIFO cap) and drain only after `PUBACK`. | `telematics_service` | Zero lost records during 30s broker downtime; DTC events drain first. |
| REQ-012 | Safety | Validate safety gate (`speed==0`, `door_locked`, `expires_at`, idempotency) for remote commands. | `telematics_service`, `mock_ecu` | Rejects `engine_start` while moving with `NACK: VEHICLE_MOVING`. |
| REQ-013 | Reliability | Survive sudden disconnect/crash of `mock_ecu` or broker without hanging or crashing. | System | Integration tests pass recovery scenarios. |
| REQ-014 | Quality | Zero memory leaks or undefined behavior under ASan/UBSan. | CI / QA | `ctest` passes with `-DENABLE_ASAN=ON`. |
| REQ-015 | Quality | Clean static analysis under `cppcheck` (warning/performance/portability). | CI / QA | CI static analysis job exits 0. |
| REQ-016 | Process | Maintain bidirectional traceability `REQ-xxx` <-> `TC-xxx` in `docs/TestReport.md`. | `docs/` | Every REQ maps to at least one passing test case. |
