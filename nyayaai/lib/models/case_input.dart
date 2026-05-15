class CaseInput {
  final String firNumber;
  final int    age;
  final String gender;
  final List<String> ipcSections;
  final String crimeType;
  final String severity;
  final int    priorCases;
  final bool   criminalHistory;
  final String evidenceStrength;
  final bool   flightRisk;
  final String socioeconomicStatus;
  final String state;

  const CaseInput({
    required this.firNumber,
    required this.age,
    required this.gender,
    required this.ipcSections,
    required this.crimeType,
    required this.severity,
    required this.priorCases,
    required this.criminalHistory,
    required this.evidenceStrength,
    required this.flightRisk,
    required this.socioeconomicStatus,
    required this.state,
  });

  Map<String, dynamic> toJson() => {
    'age':                   age,
    'gender':                gender,
    'ipc_sections':          ipcSections,
    'crime_type':            crimeType,
    'severity':              severity,
    'prior_cases':           priorCases,
    'criminal_history':      criminalHistory,
    'evidence_strength':     evidenceStrength,
    'flight_risk':           flightRisk,
    'socioeconomic_status':  socioeconomicStatus,
  };
}
