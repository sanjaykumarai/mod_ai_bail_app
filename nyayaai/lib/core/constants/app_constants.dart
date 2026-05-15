class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl      = 'http://172.16.162.182:5000'; // Correct hotspot IP
  // For physical device: use your machine's LAN IP, e.g. 'http://192.168.1.100:5000'
  static const String predictPath  = '/predict';
  static const String trainPath    = '/train';
  static const String healthPath   = '/health';

  // Hive boxes
  static const String predictionsBox = 'predictions';
  static const String settingsBox    = 'settings';
  static const String authBox        = 'auth';

  // Auth keys
  static const String keyLoggedIn  = 'is_logged_in';
  static const String keyUserName  = 'user_name';
  static const String keyUserEmail = 'user_email';

  // App info
  static const String appName     = 'NyayaAI';
  static const String appTagline  = 'AI-Powered Bail Prediction System';
  static const String appVersion  = '1.0.0';

  // Dropdowns
  static const List<String> genders = ['Male', 'Female', 'Other'];

  static const List<String> crimeTypes = [
    'Murder', 'Rape', 'Terrorism', 'Drug Trafficking', 'Dacoity',
    'Kidnapping', 'Robbery', 'Domestic Violence', 'Extortion',
    'Corruption', 'Cybercrime', 'Fraud', 'Assault', 'Cheating',
    'Theft', 'Other',
  ];

  static const List<String> severities = ['Low', 'Medium', 'High', 'Critical'];

  static const List<String> evidenceStrengths = ['Weak', 'Moderate', 'Strong'];

  static const List<String> socioeconomicStatuses = ['Low', 'Middle', 'High'];

  static const List<String> ipcSections = [
    '120B', '147', '148', '149', '302', '304', '304A',
    '307', '308', '323', '324', '325', '326', '354',
    '363', '364', '376', '379', '380', '384', '392',
    '395', '396', '406', '409', '420', '435', '436',
    '468', '471', '489A', '498A', '504', '506',
  ];

  static const List<String> states = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
    'Delhi', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh',
    'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra',
    'Manipur', 'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha',
    'Punjab', 'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana',
    'Tripura', 'Uttar Pradesh', 'Uttarakhand', 'West Bengal', 'Other',
  ];
}
