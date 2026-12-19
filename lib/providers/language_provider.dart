import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _locale = 'en'; // default English
  bool _isLoaded = false;

  String get locale => _locale;
  bool get isLoaded => _isLoaded;
  bool get isHindi => _locale == 'hi';

  LanguageProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _locale = prefs.getString('app_locale') ?? '';
    _isLoaded = true;
    notifyListeners();
  }

  /// Returns true if language has been previously selected
  bool get hasSelectedLanguage => _locale.isNotEmpty;

  Future<void> setLanguage(String locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', locale);
    notifyListeners();
  }

  /// Get translated string
  String t(String key) {
    final map = _locale == 'hi' ? _hiStrings : _enStrings;
    return map[key] ?? _enStrings[key] ?? key;
  }

  // ─── English Strings ───
  static const _enStrings = <String, String>{
    // Home Screen
    'kids_workshop': 'Kids Workshop',
    'location': 'Sant Nirankari Satsang Bhawan, Shalimar Bagh',
    'what_to_do': 'Dhan Nirankar Ji! What would you like to do?',
    'event_details': 'Event Details',
    'event_details_subtitle': 'Kids Workshop schedule, venue & value-based activities',
    'register_child': 'Register Child',
    'register_subtitle': 'Enroll your child for the Kids Workshop',
    'find_qr': "Find My Child's QR",
    'find_qr_subtitle': "Retrieve your child's Satsang Bhawan QR pass",
    'volunteer_login': 'Sewadal / Volunteer Login',
    'volunteer_subtitle': 'For authorised Bhawan volunteers & Sewadars',

    // Registration Screen
    'register_title': 'Kids Workshop Registration',
    'register_header': "Dhan Nirankar Ji! Fill in your child's details to get a unique QR pass for entry at the Satsang Bhawan.",
    'child_info': 'Child Details',
    'child_name': "Child's Full Name",
    'child_name_hint': 'e.g. Rahul Sharma',
    'age': 'Age',
    'age_hint': 'e.g. 10',
    'gender': 'Gender',
    'male': 'Male',
    'female': 'Female',
    'branch_name': 'Satsang Branch',
    'select_branch': 'Select Branch',
    'branch_Inderlok': 'Inderlok',
    'branch_Tri Nagar': 'Tri Nagar',
    'branch_Ashok Vihar': 'Ashok Vihar',
    'branch_Lawrence Road': 'Lawrence Road',
    'branch_Nehru Nagar': 'Nehru Nagar',
    'branch_Azad Colony': 'Azad Colony',
    'branch_Pitampura': 'Pitampura',
    'branch_Shakurpur': 'Shakurpur',
    'branch_Rani Bagh': 'Rani Bagh',
    'branch_Shalimar Bagh': 'Shalimar Bagh',
    'parent_guardian': 'Parent / Guardian Details',
    'parent_name': "Parent's Name",
    'parent_name_hint': 'e.g. Amit Kumar',
    'phone': 'Phone Number',
    'phone_hint': 'e.g. 9876543210',
    'address': 'Address',
    'address_hint': 'e.g. Delhi',
    'register_btn': 'Complete Registration',
    'required': 'Required',
    'valid_age': 'Enter a valid age (5–16)',
    'age_limit_note': 'Age should be between 5–16 years (Kids Workshop)',
    'valid_phone': 'Enter a valid phone number',
    'duplicate_registration': 'This child is already registered with this phone number.',

    // Registration Success
    'reg_success_title': 'Registration Complete',
    'reg_success': 'Dhan Nirankar Ji! Registration Successful!',
    'reg_complete': 'Dhan Nirankar Ji! Registration Complete',
    'show_qr': 'Kindly show this QR pass at the Satsang Bhawan entry desk',
    'entry_pass_badge': 'ENTRY PASS',
    'pass_date_time': '25 Dec 2026 • 11:00 AM onwards',
    'pass_footer_note': 'Dhan Nirankar Ji • Show this pass at the Satsang Bhawan gate',
    'branch_label': 'Branch',
    'child_name_label': 'Child Name',
    'workshop_id': 'Workshop ID',
    'age_label': 'Age',
    'parent_label': 'Parent',
    'save_gallery': 'Save QR to Gallery',
    'share_qr': 'Share QR Pass',
    'back_home': 'Return to Home',

    // Parent Access
    'find_your_qr': "Find Child's QR Pass",
    'find_registration': 'Retrieve Workshop QR',
    'find_desc': 'Enter the phone number used during Kids Workshop registration.',
    'find_btn': "Find My Child's QR",
    'no_registration': 'No Kids Workshop registrations found for this phone number.',

    // Children List
    'my_children': 'Registered Children',
    'tap_child': 'Tap on a child to view their Satsang Bhawan QR pass.',
    'already_entered': 'Entered Satsang Bhawan',
    'not_entered': 'Awaiting Entry',

    // Admin Login
    'login_title': 'Sewadal / Volunteer Login',
    'vol_login': 'Sewadal / Volunteer Login',
    'vol_login_desc': 'Dhan Nirankar Ji! Sign in to serve at the Kids Workshop entry desk',
    'login_restricted': 'This area is reserved for authorised Sant Nirankari Mission volunteers & Sewadars.',
    'workshop_password': 'Sewa Passcode',
    'login_btn': 'Login',
    'login': 'Login',
    'no_account': "Don't have an account? ",
    'signup_volunteer': 'Sign up for Sewa',
    'vol_signup': 'Sign up',
    'login_failed': 'Login failed. Please check your credentials.',

    // Entry Success
    'entry_success': 'Dhan Nirankar Ji! Entry Marked',
    'entered_workshop': 'has been welcomed into the Kids Workshop 🙏',
    'scan_next': 'Scan Next Pass',

    // Child Verification
    'child_details': 'Kids Workshop Participant',
    'entered_at': 'Entered at:',
    'camp_id': 'Workshop ID',
    'gender_label': 'Gender',
    'parent_info': 'Parent',
    'phone_label': 'Phone',
    'not_specified': 'Not specified',
    'allow_entry': 'Welcome & Allow Entry',
    'no_reentry': '⚠️  This child has already entered the Satsang Bhawan. Please do not allow re-entry.',
    'years': 'years',

    // Volunteer Signup
    'volunteer_signup': 'Volunteer Sewa Signup',
    'volunteer_header': 'Dhan Nirankar Ji! Join our Sewa team for the Kids Workshop. The common passcode will be shared by the coordinators.',
    'personal_info': 'Personal Information',
    'full_name': 'Full Name',
    'full_name_hint': 'e.g. Rahul Sharma',
    'age_16': 'Must be 16+',
    'email': 'Email',
    'email_hint': 'e.g. rahul@email.com',
    'invalid_email': 'Invalid email',
    'residential_address': 'Residential Address',
    'residential_hint': 'e.g. Block A, Rohini, Delhi',
    'phone_verification': 'Phone Verification',
    'signup_btn': 'Join Sewa',

    // QR Scanner
    'scan_qr': 'Scan QR Pass',
    'align_qr': 'Align the QR pass within the frame',
    'child_not_found': '❌ Registration not found. Invalid QR pass.',

    // OTP
    'verify_phone': 'Verify Phone',
    'enter_otp': 'Enter OTP',
    'otp_sent': 'We sent a 6-digit code to',
    'otp_label': '6-digit Code',
    'otp_hint': '123456',
    'enter_6_digits': 'Enter 6 digits',
    'verify_continue': 'Verify & Continue',

    // Admin Dashboard
    'volunteer_dashboard': 'Sewa Dashboard',
    'welcome_back': 'Dhan Nirankar Ji,',
    'what_today': 'How would you like to serve today?',
    'quick_actions': 'Sewa Actions',
    'recent_scans': 'Recent Entries Marked',
    'entered_badge': 'Entered',
    'scan_qr_title': 'Scan QR Pass',
    'scan_qr_subtitle': "Scan a child's QR pass at the Satsang Bhawan gate",
    'logout': 'Sign Out',
    'logout_subtitle': 'End your Sewa session securely',
    'no_scans_yet': 'No entries marked yet.',

    // Language Selection
    'choose_language': 'Choose Language',
    'language_subtitle': 'Select your preferred language',
    'continue_btn': 'Continue',

    // Event Details Screen
    'event_details_title': 'Event Details',
    'event_hero_title': 'Kids Workshop 2026',
    'event_hero_subtitle': 'Dhan Nirankar Ji! A joyful Kids Workshop gathering to nurture human values, universal brotherhood, humility, and creative expression in young minds.',
    'event_schedule_venue': 'Date, Timing & Satsang Bhawan',
    'event_date_label': 'Date',
    'event_date_value': '25th December 2026',
    'event_time_label': 'Timing',
    'event_time_value': '11:00 AM onwards',
    'event_venue_label': 'Venue',
    'event_venue_value': 'Sant Nirankari Satsang Bhawan, Shalimar Bagh, Delhi',
    'event_age_label': 'Kids Workshop Age Group',
    'event_age_value': '5 – 16 years',
    'event_open_invite_label': 'Open Invitation',
    'event_open_invite_value': 'Children of friends & relatives are also warmly welcome to participate!',
    'event_activities_title': 'What Will Happen',
    'event_act_writing_title': 'Writing',
    'event_act_writing_desc': 'Expressing thoughts on human values, love, and universal brotherhood through neat handwriting.',
    'event_act_colouring_title': 'Colouring',
    'event_act_colouring_desc': 'Filling vibrant colours into value-based sketches of nature, harmony, and peace.',
    'event_act_drawing_title': 'Drawing',
    'event_act_drawing_desc': 'Creative drawing competition on themes of Oneness (Ekta), kindness, and humanity.',
    'event_act_yoga_title': 'Yoga',
    'event_act_yoga_desc': 'Mindful breathing, simple postures, and concentration exercises for a healthy body and calm mind.',
    'event_act_antakshari_title': 'Antakshari',
    'event_act_antakshari_desc': 'Joyful devotional & inspirational song Antakshari celebrating togetherness and team spirit.',
    'event_act_games_title': 'Games',
    'event_act_games_desc': 'Fun group games and interactive activities teaching sharing, caring, and harmony.',
    'event_age_groups_title': 'Kids Workshop Age Groups',
  };

  // ─── Hindi Strings ───
  static const _hiStrings = <String, String>{
    // Home Screen
    'kids_workshop': 'बच्चों की कार्यशाला',
    'location': 'संत निरंकारी सत्संग भवन, शालीमार बाग',
    'what_to_do': 'धन निरंकार जी! कृपया विकल्प चुनें',
    'event_details': 'कार्यक्रम विवरण',
    'event_details_subtitle': 'कार्यशाला समय, स्थान व मानवीय मूल्यों की गतिविधियाँ',
    'register_child': 'बच्चे का पंजीकरण',
    'register_subtitle': 'बच्चों की कार्यशाला के लिए बच्चे का पंजीकरण करें',
    'find_qr': 'अपने बच्चे का QR खोजें',
    'find_qr_subtitle': 'सत्संग भवन प्रवेश के लिए बच्चे का QR पास प्राप्त करें',
    'volunteer_login': 'सेवादल / वॉलंटियर लॉगिन',
    'volunteer_subtitle': 'केवल अधिकृत भवन सेवादल व वॉलंटियर्स के लिए',

    // Registration Screen
    'register_title': 'कार्यशाला पंजीकरण',
    'register_header': 'धन निरंकार जी! सत्संग भवन में प्रवेश हेतु अनूठा QR पास प्राप्त करने के लिए बच्चे का विवरण भरें।',
    'child_info': 'बच्चे का विवरण',
    'child_name': 'बच्चे का पूरा नाम',
    'child_name_hint': 'जैसे: राहुल शर्मा',
    'age': 'उम्र',
    'age_hint': 'जैसे: 10',
    'gender': 'लिंग',
    'male': 'लड़का',
    'female': 'लड़की',
    'branch_name': 'सत्संग ब्रांच',
    'select_branch': 'ब्रांच चुनें',
    'branch_Inderlok': 'इंद्रलोक',
    'branch_Tri Nagar': 'त्री नगर',
    'branch_Ashok Vihar': 'अशोक विहार',
    'branch_Lawrence Road': 'लॉरेंस रोड',
    'branch_Nehru Nagar': 'नेहरू नगर',
    'branch_Azad Colony': 'आज़ाद कॉलोनी',
    'branch_Pitampura': 'पीतमपुरा',
    'branch_Shakurpur': 'शकूरपुर',
    'branch_Rani Bagh': 'रानी बाग',
    'branch_Shalimar Bagh': 'शालीमार बाग',
    'parent_guardian': 'माता-पिता / अभिभावक विवरण',
    'parent_name': 'माता-पिता का नाम',
    'parent_name_hint': 'जैसे: अमित कुमार',
    'phone': 'फोन नंबर',
    'phone_hint': 'जैसे: 9876543210',
    'address': 'पता',
    'address_hint': 'जैसे: दिल्ली',
    'register_btn': 'पंजीकरण पूर्ण करें',
    'required': 'आवश्यक',
    'valid_age': 'सही उम्र दर्ज करें (5–16)',
    'age_limit_note': 'आयु 5 से 16 वर्ष के बीच होनी चाहिए (बच्चों की कार्यशाला)',
    'valid_phone': 'सही फोन नंबर दर्ज करें',
    'duplicate_registration': 'यह बच्चा इस फोन नंबर से पहले से पंजीकृत है।',

    // Registration Success
    'reg_success_title': 'पंजीकरण पूर्ण',
    'reg_success': 'धन निरंकार जी! पंजीकरण सफल रहा!',
    'reg_complete': 'धन निरंकार जी! पंजीकरण पूर्ण',
    'show_qr': 'कृपया सत्संग भवन प्रवेश द्वार पर यह QR पास दिखाएं',
    'entry_pass_badge': 'प्रवेश पास',
    'pass_date_time': '25 दिसंबर 2026 • सुबह 11:00 बजे से',
    'pass_footer_note': 'धन निरंकार जी • सत्संग भवन प्रवेश द्वार पर यह पास दिखाएं',
    'branch_label': 'ब्रांच',
    'child_name_label': 'बच्चे का नाम',
    'workshop_id': 'कार्यशाला ID',
    'age_label': 'उम्र',
    'parent_label': 'माता-पिता',
    'save_gallery': 'गैलरी में सेव करें',
    'share_qr': 'QR पास शेयर करें',
    'back_home': 'मुख्य पृष्ठ पर जाएं',

    // Parent Access
    'find_your_qr': 'बच्चे का QR पास खोजें',
    'find_registration': 'कार्यशाला पंजीकरण खोजें',
    'find_desc': 'पंजीकरण के समय दर्ज किया गया फोन नंबर लिखें।',
    'find_btn': 'QR पास खोजें',
    'no_registration': 'इस फोन नंबर पर कोई कार्यशाला पंजीकरण नहीं मिला।',

    // Children List
    'my_children': 'पंजीकृत बच्चे',
    'tap_child': 'सत्संग भवन QR पास देखने के लिए बच्चे के नाम पर टैप करें।',
    'already_entered': 'सत्संग भवन में प्रवेश पूर्ण',
    'not_entered': 'प्रवेश शेष',

    // Admin Login
    'login_title': 'सेवादल / वॉलंटियर लॉगिन',
    'vol_login': 'सेवादल / वॉलंटियर लॉगिन',
    'vol_login_desc': 'धन निरंकार जी! कार्यशाला प्रवेश सेवा हेतु लॉगिन करें',
    'login_restricted': 'यह भाग केवल अधिकृत संत निरंकारी मिशन सेवादल व वॉलंटियर्स के लिए है।',
    'workshop_password': 'सेवा पासकोड',
    'login_btn': 'लॉगिन',
    'login': 'लॉगिन',
    'no_account': 'खाता नहीं है? ',
    'signup_volunteer': 'सेवा के लिए साइन अप करें',
    'vol_signup': 'साइन अप करें',
    'login_failed': 'लॉगिन विफल रहा। कृपया अपने विवरण की जाँच करें।',

    // Entry Success
    'entry_success': 'धन निरंकार जी! प्रवेश सफल',
    'entered_workshop': 'का बच्चों की कार्यशाला में स्वागत है 🙏',
    'scan_next': 'अगला पास स्कैन करें',

    // Child Verification
    'child_details': 'कार्यशाला प्रतिभागी विवरण',
    'entered_at': 'प्रवेश समय:',
    'camp_id': 'कार्यशाला ID',
    'gender_label': 'लिंग',
    'parent_info': 'माता-पिता',
    'phone_label': 'फोन',
    'not_specified': 'निर्दिष्ट नहीं',
    'allow_entry': 'स्वागत व प्रवेश की अनुमति दें',
    'no_reentry': '⚠️  यह बच्चा पहले ही सत्संग भवन में प्रवेश कर चुका है। पुनः प्रवेश की अनुमति न दें।',
    'years': 'वर्ष',

    // Volunteer Signup
    'volunteer_signup': 'वॉलंटियर सेवा पंजीकरण',
    'volunteer_header': 'धन निरंकार जी! बच्चों की कार्यशाला की सेवा में जुड़ें। पासकोड संचालकों द्वारा प्रदान किया जाएगा।',
    'personal_info': 'व्यक्तिगत जानकारी',
    'full_name': 'पूरा नाम',
    'full_name_hint': 'जैसे: राहुल शर्मा',
    'age_16': '16+ होना चाहिए',
    'email': 'ईमेल',
    'email_hint': 'जैसे: rahul@email.com',
    'invalid_email': 'अमान्य ईमेल',
    'residential_address': 'आवासीय पता',
    'residential_hint': 'जैसे: ब्लॉक A, रोहिणी, दिल्ली',
    'phone_verification': 'फोन सत्यापन',
    'signup_btn': 'सेवा में जुड़ें',

    // QR Scanner
    'scan_qr': 'QR पास स्कैन करें',
    'align_qr': 'QR पास को फ्रेम के भीतर रखें',
    'child_not_found': '❌ पंजीकरण नहीं मिला। अमान्य QR पास।',

    // OTP
    'verify_phone': 'फोन सत्यापित करें',
    'enter_otp': 'OTP दर्ज करें',
    'otp_sent': 'हमने 6 अंकों का कोड भेजा है',
    'otp_label': '6 अंकों का कोड',
    'otp_hint': '123456',
    'enter_6_digits': '6 अंक दर्ज करें',
    'verify_continue': 'सत्यापित करें और जारी रखें',

    // Admin Dashboard
    'volunteer_dashboard': 'सेवा डैशबोर्ड',
    'welcome_back': 'धन निरंकार जी,',
    'what_today': 'आज आप कैसे सेवा करना चाहेंगे?',
    'quick_actions': 'सेवा कार्य',
    'recent_scans': 'हाल ही में किए गए प्रवेश',
    'entered_badge': 'प्रवेशित',
    'scan_qr_title': 'QR पास स्कैन करें',
    'scan_qr_subtitle': 'सत्संग भवन प्रवेश द्वार पर बच्चे का QR स्कैन करें',
    'logout': 'लॉग आउट',
    'logout_subtitle': 'अपना सेवा सत्र सुरक्षित रूप से समाप्त करें',
    'no_scans_yet': 'अभी तक कोई प्रवेश अंकित नहीं किया गया है।',

    // Language Selection
    'choose_language': 'भाषा चुनें',
    'language_subtitle': 'अपनी पसंदीदा भाषा चुनें',
    'continue_btn': 'जारी रखें',

    // Event Details Screen
    'event_details_title': 'कार्यक्रम विवरण',
    'event_hero_title': 'बच्चों की कार्यशाला 2026',
    'event_hero_subtitle': 'धन निरंकार जी! बच्चों की कार्यशाला का एक पावन व आनंदमय आयोजन, जहाँ बच्चों में मानवीय मूल्य, विश्व बंधुत्व, नम्रता और रचनात्मकता का विकास होगा।',
    'event_schedule_venue': 'दिनांक, समय एवं सत्संग भवन',
    'event_date_label': 'दिनांक',
    'event_date_value': '25 दिसंबर 2026',
    'event_time_label': 'समय',
    'event_time_value': 'सुबह 11:00 बजे से',
    'event_venue_label': 'स्थान',
    'event_venue_value': 'संत निरंकारी सत्संग भवन, शालीमार बाग, दिल्ली',
    'event_age_label': 'कार्यशाला आयु वर्ग',
    'event_age_value': '5 – 16 वर्ष',
    'event_open_invite_label': 'सभी के लिए आमंत्रण',
    'event_open_invite_value': 'मित्रों एवं रिश्तेदारों के बच्चे भी सहभागिता के लिए सादर आमंत्रित हैं!',
    'event_activities_title': 'कार्यक्रम की मुख्य गतिविधियाँ',
    'event_act_writing_title': 'लेखन (Writing)',
    'event_act_writing_desc': 'सुंदर लेखन के माध्यम से मानवीय मूल्यों, प्रेम और विश्व बंधुत्व के विचारों की अभिव्यक्ति।',
    'event_act_colouring_title': 'रंग भरना (Colouring)',
    'event_act_colouring_desc': 'प्रकृति, शांति और सद्भाव से जुड़े चित्रों में सुंदर रंग भरने की गतिविधि।',
    'event_act_drawing_title': 'चित्रकला (Drawing)',
    'event_act_drawing_desc': 'एकता, दया और मानवता के विषयों पर रचनात्मक चित्रकला प्रतियोगिता।',
    'event_act_yoga_title': 'योग (Yoga)',
    'event_act_yoga_desc': 'स्वस्थ शरीर और शांत मन के लिए सरल योगासन, प्राणायाम और एकाग्रता अभ्यास।',
    'event_act_antakshari_title': 'अंताक्षरी (Antakshari)',
    'event_act_antakshari_desc': 'भक्ति एवं प्रेरणादायक गीतों की आनंदमय अंताक्षरी, जो आपसी प्रेम और सहयोग बढ़ाए।',
    'event_act_games_title': 'खेल (Games)',
    'event_act_games_desc': 'रोचक समूह खेल व गतिविधियाँ जो मिल-जुलकर रहने, सहयोग और सद्भाव की सीख देंगी।',
    'event_age_groups_title': 'कार्यशाला आयु वर्ग',
  };
}
