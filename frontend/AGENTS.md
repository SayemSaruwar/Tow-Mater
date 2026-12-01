# Tow-Mater: Agent Brief

Read this file fully before doing anything. Follow it exactly. If something here conflicts with the design or is missing, STOP and ask. Do not substitute your own interpretation.

## 1. What we are building
Tow-Mater is a device-recovery app for Bangladesh ("Assess it. Decide. Recover."). A user answers questions about a broken phone, scans it, gets an evidence-based verdict (Repair then sell / Sell as-is / Scrap), publishes it to verified handlers, accepts an offer, and tracks handover.

This is the **Round 1 frontend mockup** for the Aethermind 2026 hackathon: Flutter, runs on **Flutter Web** and mobile, **all data hard-coded**. Only **phones** are built end to end. Laptop / Tablet / Appliance chips exist in the UI but show "Only phone assessments are built in this demo".

Design source: `docs/Tow-Mater.pdf` (Figma export). It contains duplicate and out-of-order screens. Use it for layout, copy, numbers and states. Do not redesign.

## 2. HARD RULES (competition, disqualification risk)
1. **No backend, database, API, networking, or AI/ML code.** Everything runs on seeded in-memory data. No `http`, `dio`, `firebase`, no LLM calls.
2. Repositories are plain Dart interfaces with seeded implementations (`Mock*Repository`). Nothing else.
3. No API keys or secrets anywhere.
4. Every price, offer and handler is simulated. Show the **"Simulated market data"** badge wherever market numbers appear.
5. AI-generated images/videos must be labelled. Keep `README.md` section "AI tools used" and list: Antigravity (agentic coding), and any packages/assets.
6. License: MIT (`LICENSE` file at repo root).

## 3. Assessment flow (7 steps, indicator "Step x of 7")
1. **New assessment**: device type (Phone / Laptop / Tablet / Appliance) + pickup area (default "Mirpur North") + privacy note ("Handlers see the area only. Your exact address stays private until you accept an offer.")
2. **Questions**: extensive questionnaire, two screens (A: Device details, B: Condition). See section 6.
3. **Scan**: 5 guided shots (Front, Back, Side, Label, Damage). Camera / Gallery / "Retake all". Label step shows "Model number read from the label". Damage step may show "Damage is internal. No photo needed for this step" if the questionnaire says no visible damage.
4. **Assessing**: checklist animation: Reading your 5 photos → Matching the model → Checking damage → Cross-checking your symptoms → Estimating value. Uses questionnaire answers AND scan together.
5. **Diagnosis**: evidence list. Each row has a status circle and one of six evidence labels.
6. **Verdict**: recommended route dominant, alternatives secondary, "Why this verdict".
7. **Report**: "Evidence report: every finding, with its source", ID `TM-1043-EV`, "Publish assessment".

Indicator values: New assessment 1/7, Questions 2/7, Scan 3/7, Assessing 4/7, Diagnosis 5/7, Verdict 6/7, Report 7/7. (The design's own numbering is inconsistent; use this one.)

After Report: Publish sheet → **Offers** → Offer detail sheet → **Confirm order** → **Order tracking** → **Recovery receipt**.

Default decision: the design's standalone "Identify / Is this your phone?" screen is NOT a step. The model is asked in the questionnaire and confirmed from the label scan. The **model picker bottom sheet** is kept and opens from the Diagnosis "Model" row ("Choose a different model").

## 4. Navigation
Bottom tab bar, 4 tabs: **Home, Assessments, Marketplace, Profile**. (Brief mentions "Exchange"; follow the design's "Marketplace" until told otherwise.)

- Home: header "TM Tow-Mater", search bar, "Diagnose & assess" card with 1 Scan → 2 Diagnose → 3 Get offers, device chips, recent assessments.
- Assessments: "Your recoveries" list (in-progress shows "Step x of 7", completed shows outcome + ৳ amount).
- Marketplace: "Open near you", filters All / Buy / Repair / Scrap, case rows; tapping opens bid sheet ("Your offer in ৳", Submit offer, submitted state).
- Profile: pickup area, Verified handlers (list + handler sheet), Notifications switch, Your impact card (3 assessments, ৳24.7k recovered, 1.2 kg diverted).

## 5. Design system (already implemented in `lib/core/theme/`)
Use `context.palette` and `Theme.of(context).textTheme`. **Never hard-code colours, font sizes, radii or spacing.** Use `Space`, `Radii`, `Sizes`.
- Font Inter. Light + dark both required.
- Cards: radius 14, **no border, no shadow**. Buttons radius 14, height 52. Pills 99. Sheets top radius 20. Screen margin 20. Icons 24 px, ~1.8 stroke (Material Symbols Rounded).
- Rust `#C2571A` is the only brand colour, used with restraint. Semantic: ok / warn / bad / blue.
- Evidence labels: exactly six (`EvidenceSource` enum): Observed, AI identified, You reported, Model estimate, Uncertain, Market reference. Never add or rename.
- Status circles: ✓ ok, ! warn, × bad, ? unknown, i reported.
- Currency: `৳` with thousands separators, ranges as `৳5,200 – ৳7,300`.
- Tone: concise, serious, trustworthy. No game-like styling.

## 6. Questionnaire (phones)
**Part A, Device details:** brand; model (searchable, with "Not sure"); storage/RAM; age (<1, 1–2, 2–4, 4+); box/charger/accessories (multi); warranty left; previous repairs (none/screen/battery/board/other).
**Part B, Condition:** powers on (yes/sometimes/no); screen cracks (none/hairline/severe); touch (works/partly/no); display issues (dead pixels/lines/flicker/burn-in/none); battery (drains fast/swollen/shuts off/fine); charging (normal/slow/some cables only/not at all); liquid exposure (never/splash/submerged); camera, speaker, microphone, buttons (working/not); fingerprint/face unlock, SIM, Wi-Fi (working/not); body (dents/bends/back cover); free text + "Analyse description" (shows an interpreted category chip, e.g. "Audio › Speaker or microphone").
Each answer is stored with source `youReported`.

## 7. Seed data (single demo case TM-1043)
- Device: Samsung Galaxy A13, SM-A135F, Mirpur North, 5 photos. Reported: Cracked screen, Battery drains fast, Charges slowly.
- Identification 91% (label 94%, camera layout 87%, brand logo matches).
- Findings: Model ✓ AI identified; Display × Severe cracking (Observed, 96%); Body ! Moderate wear (Observed, 82%); Camera ✓ No visible damage (Observed, 68%); USB port ? Photo inconclusive (Uncertain, 78%); Battery i Drains quickly (You reported); Charging i Charges slowly (You reported). Display note: "A photo can't show: touch response, dead pixels or damage under the glass."
- Verdict: Recommended **Repair, then sell ৳5,200 – ৳7,300** (78%, "Uncertain: the USB port needs a physical test", condition score 52 "Fair, scored on display, body and camera"). Sell as-is ৳4,800 – ৳6,200 (74%). Scrap for materials ৳280 – ৳450 (90%) with parts: Battery ৳60–120, Rear camera ৳40–80, Speaker ৳20–40, Charging board ৳50–90, Back cover / Front camera ৳20–35.
- Offers arrive one by one (1 of 4 … 4 of 4, with "Waiting for offers…" first): Dhaka Device Repair Hub repair quote ৳1,700, net ৳6,500, 1.8 km, 84 done (Best overall); Mirpur Mobile Traders buy as-is ৳6,100, 5.1 km, 143; Dhaka Used Device Market buy as-is ৳5,800, 4.2 km, 212; Formal E-Waste Recycler scrap ৳380, 6.7 km, 530. Also handler Uttara Phone Clinic (repair, 9.3 km, 61).
- Order timeline: Offer accepted → Handover scheduled → Device handed over → Repair verified → Device sold → Recovered, with a demo "Advance step" button. Receipt ৳6,500 "Estimated net recovery."
- Pickup windows: Today 4–6 pm, Tomorrow 10 am–12 pm, Tomorrow 3–5 pm.
- Marketplace cases: ThinkPad T480 (Good, Gulshan, 3.2 km, ৳18,500), Redmi Note 10 (Fair, Uttara North, 8.4 km, ৳7,100), Dell Inspiron 15 (Fair, Dhanmondi, 2.7 km, ৳11,200), Ceiling fan (Poor, Mirpur South, 6 km, ৳420), Microwave oven (Poor, Badda, 9.1 km, ৳650).
- History: TM-1042 Galaxy A13 repaired and sold ৳5,800; TM-1041 ThinkPad T480 sold as-is ৳18,500; TM-1039 Ceiling fan scrapped ৳420.
- Ignore any £ prices or "ReLoop Market" / iPhone 13 / MacBook Air in the design's component library. They are template leftovers.

## 8. Architecture
```
lib/
  main.dart
  app/            router.dart (go_router, StatefulShellRoute for the 4 tabs), app.dart
  core/
    theme/        (done)
    models/       evidence.dart (done), assessment, finding, verdict_option, offer, handler, order
    widgets/      shared components (section 9)
    utils/        money.dart (৳ formatting)
  data/
    seed/         seed_data.dart (all fixtures)
    repositories/ assessment_repository.dart, offer_repository.dart, ... (interfaces + Mock implementations)
  features/
    home/ assessments/ marketplace/ profile/
    assess/       new_assessment/, questionnaire/, scan/, assessing/, diagnosis/, verdict/, report/
    exchange/     offers/, order/
```
- State: `provider` (ChangeNotifier per feature). Navigation: `go_router`.
- Packages: go_router, provider, google_fonts, image_picker, material_symbols_icons. Ask before adding anything else.
- Scan on web: `image_picker` (Camera/Gallery). If no photo is captured, allow "Use sample photo" so the demo never blocks.
- Assessing and offers are simulated with `Future.delayed` timers inside Mock repositories.

## 9. Shared components to build first
Buttons (default/pressed/disabled), chips, segmented control, status circle, evidence label pill, list row, toast, "Simulated market data" badge, switch row, card, dark hero card (estimated value + confidence), recent-assessment row, offer row, best-offer card, tab bar, flow header ("Step x of 7"), bottom action bar, bottom sheet scaffold. Create a `/dev/components` gallery route showing all of them in light and dark.

## 10. Working rules for the agent
- One phase per task. Finish, run `flutter analyze` (zero issues) and `flutter run -d chrome`, then stop and summarise.
- Commit after each phase with a clear message, from the developer's own GitHub account.
- Do not touch files outside the phase scope. Do not rename tokens or evidence labels.
- Never invent copy, numbers or screens. If the design is ambiguous, ask.
- Every screen needs loading, empty and error states where relevant, and must work in light and dark at 390 px width and on desktop web (centre the app in a 430 px max-width column).
- Keep `docs/Tow-Mater.pdf`, `docs/tow-mater-brief.docx` and `docs/aethermind-requirements.pdf` in the repo for reference.

## 11. Phases
0. Scaffold: `flutter create`, apply this repo's `lib/core/**` and `main.dart`, add packages, router shell with 4 tabs and placeholder screens, README (with "AI tools used"), LICENSE (MIT).
1. Shared components + `/dev/components` gallery.
2. Models, seed data, mock repositories, money formatter.
3. New assessment + questionnaire.
4. Scan + Assessing.
5. Diagnosis + model picker sheet + Verdict (incl. alternative selection and scrap parts) + Report + Publish sheet.
6. Offers (staggered arrival) + offer detail sheets + Confirm order + Order tracking + Receipt.
7. Home, Assessments, Marketplace (bid sheet), Profile, Handlers list and handler sheet.
8. Polish: dark mode pass, empty/error states, demo reset, `flutter build web`, deploy to Netlify/Vercel/GitHub Pages.
