# AsaanCare — Patient-Side Telemedicine Flow

This document describes the **patient-side** telemedicine consultation flow in AsaanCare. It mirrors real apps like Oladoc/Marham: book a slot, wait until the join window opens, enter a waiting room, connect when the doctor joins, end the call, submit feedback, and return to Home.

> **Scope:** This is the **patient app only**. A separate doctor-facing app or dashboard (queue, accept session, join call) is **out of scope** for the current build and is a distinct future project.

---

## End-to-End Flow

```
Home (MainShell)
  → Find Doctor / Doctor Profile
  → Book Appointment (slot + consultation type)
  → Appointment Confirmed → Appointment Detail
  → [10 min before slot] Join Call enabled
  → Pre-Call (mic/camera check)
  → Waiting Room (patient waits for doctor)
  → Call Screen (simulated doctor join after 4s)
  → End Call → Call Summary (rating + feedback)
  → Submit & Done → Home (MainShell, bottom nav intact)
```

### Join window rules

| Condition | UI |
|-----------|-----|
| More than 10 minutes before `scheduledDateTime` | Disabled “Available 10 min before appointment” |
| Within 10 minutes before slot until slot end | Enabled pulsing “Join Call” |
| After slot end (and not completed) | “Missed” status |
| **Debug only** (`kDebugMode`) | Long-press appointment card/button bypasses time gate |

---

## Navigation Architecture

The stack must always keep **MainShell (`/home`)** at the base during consultation:

```
MainShell (/home)
  → DoctorProfile (push)
  → BookAppointment (push)
  → AppointmentDetail (push)
  → PreCall (push)
  → WaitingRoom (push)
  → CallScreen (push)
  → CallSummary (push)
  → exitToHome: popUntil(/home)
```

**Only** login success uses `pushReplacementNamed` to `/home` (clears auth screens).  
**Never** use `pushNamedAndRemoveUntil` during booking or consultation — that was the root cause of the “End Call → login/onboarding” bug.

`ConsultationNavigation.exitToHome()` in `lib/utils/consultation_navigation.dart` is the single exit from the consultation flow.

---

## Patient vs Doctor Responsibilities

| Step | Patient app (built) | Doctor side (future) |
|------|---------------------|----------------------|
| Book slot | ✅ | — |
| See join window | ✅ | — |
| Enter waiting room | ✅ | Doctor sees queue |
| Doctor joins session | Simulated 4s delay | Real join via signaling |
| Video/audio call | Placeholder UI | Real media streams |
| End call + feedback | ✅ | — |

---

## BACKEND INTEGRATION TODOs

These are marked in code with `TODO: BACKEND INTEGRATION` or `BACKEND SWAP` comments. Use this list when wiring NestJS / signaling / WebRTC.

| File | Context |
|------|---------|
| `lib/screens/consultation/call_screen.dart` | Replace placeholder video views with real WebRTC/Agora/Twilio streams when signaling server is ready |
| `lib/screens/consultation/waiting_room_screen.dart` | Replace `Future.delayed` / timer simulation with socket/signaling listener; navigate to `CallScreen` only when doctor's app joins |
| `lib/screens/doctors/book_appointment_screen.dart` | Replace `Future.delayed` in `_confirmBooking` with real booking API |
| `lib/repositories/local_appointments_repository.dart` | Swap for `ApiAppointmentsRepository` when backend is ready |
| `lib/repositories/appointments_repository.dart` | Abstract contract for API implementation |
| `lib/repositories/local_schedule_repository.dart` | Swap for API schedule source (related to booking) |
| `lib/repositories/local_chat_repository.dart` | Swap for API chat (related to consultation messaging) |
| `lib/repositories/local_records_repository.dart` | Swap for API medical records |

### Waiting room (critical path)

```dart
// lib/screens/consultation/waiting_room_screen.dart
// TODO: BACKEND INTEGRATION — replace simulated delay with real
// socket/signaling listener that navigates to CallScreen only when
// the doctor's app actually joins the session.
```

### Call screen media

```dart
// lib/screens/consultation/call_screen.dart
// TODO: BACKEND INTEGRATION — replace placeholder video views with real
// WebRTC/Agora/Twilio video streams when backend signaling server is ready.
```

### Booking API

```dart
// lib/screens/doctors/book_appointment_screen.dart
// TODO: Replace Future.delayed with real booking API when backend connected.
```

---

## Key Files

| File | Role |
|------|------|
| `lib/models/appointment.dart` | `scheduledDateTime`, `consultationType`, `ConsultationSessionArgs` |
| `lib/utils/appointment_join_utils.dart` | 10-minute join window logic |
| `lib/widgets/consultation/join_call_button.dart` | Join button states + debug bypass |
| `lib/screens/consultation/pre_call_screen.dart` | Pre-call checks before waiting room |
| `lib/screens/consultation/waiting_room_screen.dart` | Patient waits for doctor |
| `lib/screens/consultation/call_screen.dart` | Active consultation UI |
| `lib/screens/consultation/call_summary_screen.dart` | Post-call feedback + exit to home |
| `lib/utils/consultation_navigation.dart` | `exitToHome()` helper |

---

## Testing the Flow (Development)

1. Log in → land on MainShell Home.
2. Open upcoming video appointment (or book a new online consultation).
3. **Long-press** the Join button/card in debug mode to bypass the 10-minute window.
4. Complete Pre-Call → Waiting Room (4s) → Call → End Call → Call Summary → Submit.
5. Confirm you return to **Home with bottom nav**, not login/onboarding.
