/// Mock keyword lookup for free-text symptom descriptions.
///
/// NOTE: This is a local placeholder and will be replaced by the AI service in
/// a future phase. No AI or network calls are made here.
String? analyzeDescriptionMock(String rawText) {
  final text = rawText.trim().toLowerCase();
  if (text.isEmpty) return null;

  const rules = <List<String>>[
    [
      'Audio › Speaker or microphone',
      'speaker',
      'mic',
      'microphone',
      'audio',
      'sound',
      'volume',
      'earpiece',
      'hear',
    ],
    [
      'Display › Screen or touch',
      'screen',
      'crack',
      'cracked',
      'glass',
      'touch',
      'display',
      'pixel',
      'flicker',
      'line',
    ],
    [
      'Power › Battery or charging',
      'battery',
      'drain',
      'swollen',
      'swell',
      'charge',
      'charging',
      'usb',
      'port',
      'cable',
      'power',
    ],
    [
      'Liquid › Water exposure',
      'water',
      'liquid',
      'wet',
      'rain',
      'splash',
      'submerged',
    ],
    [
      'Camera › Rear or front',
      'camera',
      'lens',
      'blur',
      'focus',
      'photo',
    ],
    [
      'Hardware › Buttons or sensors',
      'button',
      'fingerprint',
      'face',
      'sensor',
      'sim',
      'wifi',
    ],
  ];

  for (final rule in rules) {
    final category = rule.first;
    for (var i = 1; i < rule.length; i++) {
      if (text.contains(rule[i])) {
        return category;
      }
    }
  }

  return 'General › Other issue';
}
