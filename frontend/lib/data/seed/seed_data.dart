import '../../core/models/models.dart';

class SeedData {
  static const int profileAssessmentsCount = 3;
  static const int profileRecoveredBdt = 24700;
  static const double profileDivertedKg = 1.2;

  static const List<String> pickupAreas = [
    'Mirpur North',
    'Mirpur South',
    'Gulshan',
    'Dhanmondi',
    'Uttara North',
    'Badda',
  ];

  static const List<String> pickupWindows = [
    'Today, 4–6 pm',
    'Tomorrow, 10 am–12 pm',
    'Tomorrow, 3–5 pm',
  ];

  static const List<String> processingSteps = [
    'Reading your 5 photos',
    'Matching the model',
    'Checking damage',
    'Cross-checking your symptoms',
    'Estimating value',
  ];

  static const List<Finding> demoFindings = [
    Finding(
      id: 'f_model',
      label: 'Model',
      title: 'Samsung Galaxy A13',
      detailNote: 'SM-A135F · 91% match',
      status: FindingStatus.ok,
      source: EvidenceSource.aiIdentified,
      confidence: 0.91,
    ),
    Finding(
      id: 'f_display',
      label: 'Display',
      title: 'Severe cracking across the panel',
      detailNote:
          'A fracture network radiates from the upper right and spans most of the glass.\n'
          'A photo can\'t show: touch response, dead pixels or damage under the glass.',
      status: FindingStatus.bad,
      source: EvidenceSource.observed,
      confidence: 0.96,
    ),
    Finding(
      id: 'f_body',
      label: 'Body',
      title: 'Moderate wear',
      detailNote: 'Minor scuffs on the frame and back cover.',
      status: FindingStatus.warn,
      source: EvidenceSource.observed,
      confidence: 0.82,
    ),
    Finding(
      id: 'f_camera',
      label: 'Camera',
      title: 'No visible damage',
      detailNote: 'Lenses appear clear with no visible scratches.',
      status: FindingStatus.ok,
      source: EvidenceSource.observed,
      confidence: 0.68,
    ),
    Finding(
      id: 'f_usb',
      label: 'USB port',
      title: 'Photo inconclusive',
      detailNote:
          'The photo doesn\'t show the port clearly. A physical test is needed.',
      status: FindingStatus.unknown,
      source: EvidenceSource.uncertain,
      confidence: 0.78,
    ),
    Finding(
      id: 'f_battery',
      label: 'Battery',
      title: 'Drains quickly',
      detailNote: 'Reported in questionnaire: battery drains quickly.',
      status: FindingStatus.reported,
      source: EvidenceSource.youReported,
    ),
    Finding(
      id: 'f_charging',
      label: 'Charging',
      title: 'Charges slowly',
      detailNote: 'Reported in questionnaire: charges slowly.',
      status: FindingStatus.reported,
      source: EvidenceSource.youReported,
    ),
  ];

  static const List<SalvagePart> scrapParts = [
    SalvagePart(name: 'Battery', minBdt: 60, maxBdt: 120),
    SalvagePart(name: 'Rear camera', minBdt: 40, maxBdt: 80),
    SalvagePart(name: 'Speaker', minBdt: 20, maxBdt: 40),
    SalvagePart(name: 'Charging board', minBdt: 50, maxBdt: 90),
    SalvagePart(name: 'Back cover', minBdt: 20, maxBdt: 35),
    SalvagePart(name: 'Front camera', minBdt: 25, maxBdt: 45),
  ];

  static const Verdict demoVerdict = Verdict(
    uncertaintyNote: 'Uncertain: the USB port needs a physical test',
    conditionScore: 52,
    conditionSummary: 'Condition: Fair. Scored on display, body and camera.',
    recommendedExplanation:
        'Repairing the cracked screen and worn battery before selling gives the highest expected net recovery.',
    options: [
      VerdictOption(
        routeType: RouteType.repairThenSell,
        minBdt: 5200,
        maxBdt: 7300,
        confidence: 0.78,
        recommended: true,
        description: 'Expected recovery',
      ),
      VerdictOption(
        routeType: RouteType.sellAsIs,
        minBdt: 4800,
        maxBdt: 6200,
        confidence: 0.74,
        recommended: false,
        description: 'Fastest, no repair needed',
      ),
      VerdictOption(
        routeType: RouteType.scrap,
        minBdt: 280,
        maxBdt: 450,
        confidence: 0.90,
        recommended: false,
        description: 'Lowest effort, formal recycling',
        parts: scrapParts,
      ),
    ],
  );

  static const Assessment demoAssessment = Assessment(
    id: 'TM-1043',
    deviceType: DeviceType.phone,
    deviceName: 'Samsung Galaxy A13',
    modelNumber: 'SM-A135F',
    pickupArea: 'Mirpur North',
    photoCount: 5,
    answers: [
      QuestionAnswer(questionId: 'a_brand', value: 'Samsung'),
      QuestionAnswer(questionId: 'a_model', value: 'Samsung Galaxy A13'),
      QuestionAnswer(questionId: 'b_cracks', value: 'Severe'),
      QuestionAnswer(questionId: 'b_battery', value: 'Drains fast'),
      QuestionAnswer(questionId: 'b_charging', value: 'Slow'),
    ],
    findings: demoFindings,
    verdict: demoVerdict,
    status: AssessmentStatus.reviewRequired,
    currentStep: 5,
  );

  static const List<Assessment> pastAssessments = [
    Assessment(
      id: 'TM-1042',
      deviceType: DeviceType.phone,
      deviceName: 'Samsung Galaxy A13',
      modelNumber: 'SM-A135F',
      pickupArea: 'Mirpur North',
      photoCount: 5,
      status: AssessmentStatus.completed,
      currentStep: 7,
      outcomeText: 'Repaired and sold',
      recoveredBdt: 5800,
      published: true,
    ),
    Assessment(
      id: 'TM-1041',
      deviceType: DeviceType.laptop,
      deviceName: 'ThinkPad T480',
      modelNumber: '20L5',
      pickupArea: 'Gulshan',
      photoCount: 5,
      status: AssessmentStatus.completed,
      currentStep: 7,
      outcomeText: 'Sold as-is',
      recoveredBdt: 18500,
      published: true,
    ),
    Assessment(
      id: 'TM-1039',
      deviceType: DeviceType.appliance,
      deviceName: 'Ceiling fan',
      modelNumber: 'N/A',
      pickupArea: 'Mirpur South',
      photoCount: 3,
      status: AssessmentStatus.completed,
      currentStep: 7,
      outcomeText: 'Scrapped',
      recoveredBdt: 420,
      published: true,
    ),
  ];

  static const List<Handler> handlers = [
    Handler(
      id: 'h_dhaka_repair',
      name: 'Dhaka Device Repair Hub',
      type: HandlerType.repair,
      distanceKm: 1.8,
      casesDone: 84,
      verified: true,
      specialty: 'Galaxy A-series, display and battery',
      turnaround: '1–2 days',
    ),
    Handler(
      id: 'h_mirpur_traders',
      name: 'Mirpur Mobile Traders',
      type: HandlerType.buy,
      distanceKm: 5.1,
      casesDone: 143,
      verified: true,
      specialty: 'Used smartphones',
      turnaround: 'Same day',
    ),
    Handler(
      id: 'h_dhaka_market',
      name: 'Dhaka Used Device Market',
      type: HandlerType.buy,
      distanceKm: 4.2,
      casesDone: 212,
      verified: true,
      specialty: 'Used smartphones and laptops',
      turnaround: 'Same day',
    ),
    Handler(
      id: 'h_formal_ewaste',
      name: 'Formal E-Waste Recycler',
      type: HandlerType.scrap,
      distanceKm: 6.7,
      casesDone: 530,
      verified: true,
      specialty: 'Formal material recovery',
      turnaround: '1–3 days',
    ),
    Handler(
      id: 'h_uttara_clinic',
      name: 'Uttara Phone Clinic',
      type: HandlerType.repair,
      distanceKm: 9.3,
      casesDone: 61,
      verified: true,
      specialty: 'Display and charging repairs',
      turnaround: '1–2 days',
    ),
  ];

  static const List<Offer> demoOffers = [
    Offer(
      handlerId: 'h_dhaka_repair',
      kind: OfferKind.repairQuote,
      amountBdt: 1700,
      netToUserBdt: 6500,
      label: 'Best overall',
    ),
    Offer(
      handlerId: 'h_mirpur_traders',
      kind: OfferKind.buyAsIs,
      amountBdt: 6100,
      netToUserBdt: 6100,
      label: 'Buy as-is',
    ),
    Offer(
      handlerId: 'h_dhaka_market',
      kind: OfferKind.buyAsIs,
      amountBdt: 5800,
      netToUserBdt: 5800,
      label: 'Buy as-is',
    ),
    Offer(
      handlerId: 'h_formal_ewaste',
      kind: OfferKind.scrap,
      amountBdt: 380,
      netToUserBdt: 380,
      label: 'Scrap recovery',
    ),
  ];

  static Order get demoOrder => Order(
        id: 'TM-1043',
        handler: handlers.first,
        offer: demoOffers.first,
        pickupWindow: pickupWindows.first,
        currentStep: OrderStep.offerAccepted,
      );

  static const List<MarketplaceCase> marketplaceCases = [
    MarketplaceCase(
      id: 'TM-1044',
      deviceName: 'ThinkPad T480',
      condition: 'Good',
      area: 'Gulshan',
      distanceKm: 3.2,
      expectedBdt: 18500,
      type: DeviceType.laptop,
    ),
    MarketplaceCase(
      id: 'TM-1045',
      deviceName: 'Redmi Note 10',
      condition: 'Fair',
      area: 'Uttara North',
      distanceKm: 8.4,
      expectedBdt: 7100,
      type: DeviceType.phone,
    ),
    MarketplaceCase(
      id: 'TM-1046',
      deviceName: 'Dell Inspiron 15',
      condition: 'Fair',
      area: 'Dhanmondi',
      distanceKm: 2.7,
      expectedBdt: 11200,
      type: DeviceType.laptop,
    ),
    MarketplaceCase(
      id: 'TM-1047',
      deviceName: 'Ceiling fan',
      condition: 'Poor',
      area: 'Mirpur South',
      distanceKm: 6.0,
      expectedBdt: 420,
      type: DeviceType.appliance,
    ),
    MarketplaceCase(
      id: 'TM-1048',
      deviceName: 'Microwave oven',
      condition: 'Poor',
      area: 'Badda',
      distanceKm: 9.1,
      expectedBdt: 650,
      type: DeviceType.appliance,
    ),
  ];

  static const List<QuestionDef> phoneQuestions = [
    // Part A: Device details
    QuestionDef(
      id: 'a_brand',
      section: QuestionSection.a,
      prompt: 'Brand',
      type: QuestionType.single,
      options: ['Samsung', 'Xiaomi', 'Realme', 'Apple', 'Oppo', 'Vivo', 'Other'],
    ),
    QuestionDef(
      id: 'a_model',
      section: QuestionSection.a,
      prompt: 'Model',
      type: QuestionType.single,
      options: [
        'Samsung Galaxy A13',
        'Samsung Galaxy A12',
        'Samsung Galaxy A23',
        'Redmi Note 10',
        'iPhone 11',
        'Not sure',
      ],
    ),
    QuestionDef(
      id: 'a_storage_ram',
      section: QuestionSection.a,
      prompt: 'Storage / RAM',
      type: QuestionType.single,
      options: ['64 GB / 4 GB', '128 GB / 4 GB', '128 GB / 6 GB', '256 GB / 8 GB', 'Not sure'],
    ),
    QuestionDef(
      id: 'a_age',
      section: QuestionSection.a,
      prompt: 'Device age',
      type: QuestionType.single,
      options: ['< 1 year', '1–2 years', '2–4 years', '4+ years'],
    ),
    QuestionDef(
      id: 'a_accessories',
      section: QuestionSection.a,
      prompt: 'Box / charger / accessories',
      type: QuestionType.multi,
      options: ['Original box', 'Original charger', 'Cable', 'Receipt', 'None'],
    ),
    QuestionDef(
      id: 'a_warranty',
      section: QuestionSection.a,
      prompt: 'Warranty left',
      type: QuestionType.single,
      options: ['Yes', 'No', 'Not sure'],
    ),
    QuestionDef(
      id: 'a_previous_repairs',
      section: QuestionSection.a,
      prompt: 'Previous repairs',
      type: QuestionType.multi,
      options: ['None', 'Screen', 'Battery', 'Board', 'Other'],
    ),

    // Part B: Condition
    QuestionDef(
      id: 'b_powers_on',
      section: QuestionSection.b,
      prompt: 'Powers on',
      type: QuestionType.single,
      options: ['Yes', 'Sometimes', 'No'],
    ),
    QuestionDef(
      id: 'b_cracks',
      section: QuestionSection.b,
      prompt: 'Screen cracks',
      type: QuestionType.single,
      options: ['None', 'Hairline', 'Severe'],
    ),
    QuestionDef(
      id: 'b_touch',
      section: QuestionSection.b,
      prompt: 'Touch response',
      type: QuestionType.single,
      options: ['Works', 'Partly', 'No'],
    ),
    QuestionDef(
      id: 'b_display_issues',
      section: QuestionSection.b,
      prompt: 'Display issues',
      type: QuestionType.multi,
      options: ['Dead pixels', 'Lines', 'Flicker', 'Burn-in', 'None'],
    ),
    QuestionDef(
      id: 'b_battery',
      section: QuestionSection.b,
      prompt: 'Battery',
      type: QuestionType.single,
      options: ['Drains fast', 'Swollen', 'Shuts off', 'Fine'],
    ),
    QuestionDef(
      id: 'b_charging',
      section: QuestionSection.b,
      prompt: 'Charging',
      type: QuestionType.single,
      options: ['Normal', 'Slow', 'Some cables only', 'Not at all'],
    ),
    QuestionDef(
      id: 'b_liquid',
      section: QuestionSection.b,
      prompt: 'Liquid exposure',
      type: QuestionType.single,
      options: ['Never', 'Splash', 'Submerged'],
    ),
    QuestionDef(
      id: 'b_camera',
      section: QuestionSection.b,
      prompt: 'Camera',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_speaker',
      section: QuestionSection.b,
      prompt: 'Speaker',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_microphone',
      section: QuestionSection.b,
      prompt: 'Microphone',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_buttons',
      section: QuestionSection.b,
      prompt: 'Buttons',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_biometrics',
      section: QuestionSection.b,
      prompt: 'Fingerprint / face unlock',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_sim',
      section: QuestionSection.b,
      prompt: 'SIM / mobile network',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_wifi',
      section: QuestionSection.b,
      prompt: 'Wi-Fi',
      type: QuestionType.single,
      options: ['Working', 'Not working'],
    ),
    QuestionDef(
      id: 'b_body',
      section: QuestionSection.b,
      prompt: 'Body condition',
      type: QuestionType.multi,
      options: ['Dents', 'Bends', 'Back cover damage', 'Clean'],
    ),
    QuestionDef(
      id: 'b_notes',
      section: QuestionSection.b,
      prompt: 'Anything else? (optional)',
      type: QuestionType.text,
    ),
  ];
}
