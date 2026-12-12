# Azie AVC

Azie AVC is a mobile-first audiovisual communication and collaboration platform built for real-time calls, meetings, chat, screen sharing, handouts, and low-bandwidth resilience. Kept strictly separate from Physics by Azanaw, it uses provider-independent adapters, strong privacy and access controls, and phased smart presentation and media tools.

---

## Core Capabilities

- **Real-time calls and meetings:** Low-latency audio and video sessions designed for mobile devices.
- **Chat and screen sharing:** In-session messaging and live screen broadcasting.
- **Handouts and collaborative sharing:** Structured distribution of session materials and documents.
- **Low-bandwidth resilience:** Adaptive media quality and graceful fallback under constrained network conditions.
- **Phased smart presentation and media tools:** Modular presentation features rolled out iteratively across development phases.

---

## Architecture & Principles

- **Mobile-first design:** Built around mobile workflows, touch ergonomics, and varying network conditions.
- **Provider-independent adapters:** Decouples core platform behavior from specific underlying media, signaling, or storage providers so backends can be swapped without rewriting core logic.
- **Privacy & access controls:** Enforces strict session boundaries, role-based permissions, and data isolation.
- **Project separation:** Maintained strictly separate from Physics by Azanaw in codebase, infrastructure, and branding.

---

## Planned Repository Structure

```text
Azie-AVC/
├── docs/                  # Architecture notes, specs, and milestone plans
├── lib/                   # Core mobile application source code
│   ├── core/              # Shared utilities, constants, error handling, and theme
│   ├── adapters/          # Provider-independent interfaces (media, signaling, storage)
│   ├── features/          # Modular feature slices
│   │   ├── auth/          # Identity, session tokens, and access boundaries
│   │   ├── meetings/      # Audio/video rooms, participant state, low-bandwidth logic
│   │   ├── chat/          # Real-time messaging and session threads
│   │   ├── sharing/       # Screen sharing and collaborative handouts
│   │   └── presentation/  # Phased smart presentation and media tools
│   └── main.dart          # Application entry point
├── test/                  # Unit, widget, and adapter contract tests
├── .gitignore             # Excludes build artifacts, local env files, and secrets
└── README.md              # Project overview and roadmap
