# Tow-Mater

**Assess it. Decide. Recover.**

Tow-Mater is a mobile-first device recovery application for Bangladesh. It guides owners of broken or unused phones through structured symptom questions, a 5-photo guided scan, an evidence-based diagnosis and valuation verdict, and verified local handler offers for repair, resale, or formal material recovery.

Live demo: `https://tow-mater.netlify.app`

## The problem

Broken electronics in Bangladesh are often left idle in drawers or sold informally at steep discounts because owners lack transparent repair-versus-resale pricing, trustworthy local handlers, and formal e-waste recycling options. Tow-Mater replaces guesswork with an evidence-backed decision and transparent offers.

## The demo flow

1. **New assessment**: choose device type (phones are built end-to-end) and pickup area (defaults to `Mirpur North`; exact address stays hidden until an offer is accepted).
2. **Questionnaire (2 parts)**: device details and condition symptoms, with a `"Use demo answers"` shortcut and a local mock description analyzer.
3. **Guided scan**: 5 shots (`Front`, `Back`, `Side`, `Label`, `Damage`), with `"Use sample photo"` / `"Use demo photos"` shortcuts for web and camera-free testing.
4. **Assessing & Diagnosis**: 5-step progress checklist leading to 7 evidence findings (`Observed`, `AI identified`, `You reported`, `Uncertain`, `Model estimate`, `Market reference`).
5. **Verdict & Evidence report**: compares `Repair, then sell`, `Sell as-is`, and `Scrap for materials`, then builds a shareable report (`TM-1043-EV`).
6. **Offers, Confirm, Tracking & Receipt**: staggered handler offers, pickup window confirmation, step-by-step handover tracking, and recovery receipt.
7. **Tabs & Handlers**: Home (with search and horizontal recent assessments carousel), Assessments (filterable recoveries, read-only detail, reopen/refresh validity), Marketplace (open cases with evidence reports and offer submission), and Profile (impact stats, pickup area, verified handlers list, and `"Reset demo"`).

## How to run

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

To build for web release:

```bash
cd frontend
flutter build web --release
```

## Simulated data

All prices (`৳`), valuation ranges, condition scores, handler quotes, marketplace cases, and impact figures in this repository are simulated demo fixtures (`SeedData` and `Mock*Repository` implementations). Market figures are labelled with the **Simulated market data** badge in the UI.

## What is a mockup in this repository

This is the **Round 1 frontend mockup** for the Aethermind 2026 hackathon:
- No backend, database, authentication, or network/HTTP calls are used.
- No live AI/ML or OCR inference runs; label reading (`MockLabelReader`), description categorization (`analyzeDescriptionMock`), and assessment processing (`MockAssessmentRepository.runAssessment`) are deterministic local mocks.
- Camera/gallery photos picked via `image_picker` stay in memory only and are never uploaded.

## AI tools used

- **Antigravity** — agentic coding assistant used to scaffold, implement, and test the Flutter frontend.

## Open-source packages & font

- [`go_router`](https://pub.dev/packages/go_router) — BSD-3-Clause License
- [`provider`](https://pub.dev/packages/provider) — MIT License
- [`image_picker`](https://pub.dev/packages/image_picker) — Apache-2.0 / BSD-3-Clause License
- [`material_symbols_icons`](https://pub.dev/packages/material_symbols_icons) — MIT License
- [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) — MIT License
- **Inter** font (`frontend/assets/fonts/Inter.ttf`) — SIL Open Font License 1.1 (`frontend/assets/fonts/OFL.txt`)

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).
