// ignore_for_file: avoid_print, use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  final String email;
  final String userId;

  const SettingsPage({
    super.key,
    required this.email,
    required this.userId,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _selectedLanguage = 'English';

  final List<Map<String, String>> _languages = [
    {'name': 'English', 'code': 'en'},
    {'name': 'తెలుగు', 'code': 'te'},
  ];

  Map<String, String> get _t {
    return _selectedLanguage == 'తెలుగు' ? _teluguTranslations : _englishTranslations;
  }

  final Map<String, String> _englishTranslations = {
    'language': 'Language',
    'contact_us': 'Contact Us',
    'get_in_touch': 'Get in touch with our team',
    'privacy_policy': 'Privacy Policy',
    'how_we_protect': 'How we protect your data',
    'help': 'Help',
    'faqs_support': 'FAQs and support',
    'about_us': 'About Us',
    'learn_more': 'Learn more about PopBites',
    'visit_website': 'Visit Our Website',
    'explore_online': 'Explore PopBites online',
    'select_language': 'Select Language',
    'cancel': 'Cancel',
    'close': 'Close',
    'language_changed': 'Language changed to',
  };

  final Map<String, String> _teluguTranslations = {
    'language': 'భాష',
    'contact_us': 'మమ్మల్ని సంప్రదించండి',
    'get_in_touch': 'మా టీమ్‌తో సంప్రదించండి',
    'privacy_policy': 'గోప్యతా విధానం',
    'how_we_protect': 'మీ డేటాను మేము ఎలా రక్షిస్తాము',
    'help': 'సహాయం',
    'faqs_support': 'తరచుగా అడిగే ప్రశ్నలు మరియు సహాయం',
    'about_us': 'మా గురించి',
    'learn_more': 'PopBites గురించి మరింత తెలుసుకోండి',
    'visit_website': 'మా వెబ్‌సైట్‌ని సందర్శించండి',
    'explore_online': 'PopBites ఆన్‌లైన్‌లో అన్వేషించండి',
    'select_language': 'భాషను ఎంచుకోండి',
    'cancel': 'రద్దు చేయి',
    'close': 'మూసివేయి',
    'language_changed': 'భాష మార్చబడింది',
  };

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference();
  }

  String _translate(String key) {
    return _t[key] ?? _englishTranslations[key] ?? key;
  }

  Future<void> _loadLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String key = 'selected_language_${widget.userId}';
      final String? savedLanguage = prefs.getString(key);
      
      if (savedLanguage != null) {
        setState(() {
          _selectedLanguage = savedLanguage;
        });
      }
    } catch (e) {
      print('Error loading language preference: $e');
    }
  }

  Future<void> _saveLanguagePreference(String language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String key = 'selected_language_${widget.userId}';
      await prefs.setString(key, language);
      
      setState(() {
        _selectedLanguage = language;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_translate('language_changed')} $language'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error saving language preference: $e');
    }
  }

  Future<void> _openWebsite() async {
    final Uri url = Uri.parse('https://popbites.in');
    try {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      print('Error opening website: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open website'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showLanguageSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          _translate('select_language'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _languages.length,
            itemBuilder: (context, index) {
              final language = _languages[index]['name']!;
              final isSelected = _selectedLanguage == language;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.red.withOpacity(0.2) : Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.red : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ListTile(
                  title: Text(
                    language,
                    style: TextStyle(
                      color: isSelected ? Colors.red : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.red)
                      : null,
                  onTap: () {
                    _saveLanguagePreference(language);
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('cancel'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showContactUs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          _translate('contact_us'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NewsBunch',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                '📍 18-8-520, Kalyani Road\nGuntur, Andhra Pradesh - 522002',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              SizedBox(height: 12),
              Text(
                '📞 Phone: 8341106656',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                '📧 Email: contact@newsbunch.in',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              SizedBox(height: 16),
              Text(
                'Hours of Support',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Mon-Sat: 6 AM – 9 AM',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                'Mon-Sat: 5 PM – 8 PM',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                'Sunday: Closed',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('close'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          _translate('privacy_policy'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last Updated: January 23, 2026',
                style: TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 20),
              
              // Introduction
              Text(
                '1. Introduction and Acceptance',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'PopBites, LLC ("Company," "we," "our," or "us") operates a digital news platform providing real-time news, analysis, and multimedia content through our website, mobile applications, and related services (collectively, the "Services"). This Privacy Policy governs how we collect, use, disclose, and protect your personal information when you access or use our Services.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 12),
              Text(
                'PLEASE READ THIS PRIVACY POLICY CAREFULLY. By accessing or using our Services, you acknowledge that you have read, understood, and agree to be bound by this Privacy Policy. If you do not agree with these practices, you must discontinue use of our Services immediately.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Information We Collect
              Text(
                '2. Information We Collect',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '2.1 Information You Provide Directly',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                '• Account Registration: Full name, email address, phone number, username and password, profile picture, date of birth, country, state, city, preferred language and timezone.\n\n'
                '• Preferences & Settings: News category preferences, breaking news alert settings, notification frequency, reading mode preferences, font size and accessibility settings.\n\n'
                '• Subscription & Payment: Billing name and address, payment method information (encrypted), subscription tier and billing history.\n\n'
                '• User-Generated Content: Comments on articles and videos, poll responses and survey feedback, user-submitted news tips and stories.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // How We Use Your Information
              Text(
                '3. How We Use Your Information',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• Content Delivery and Personalization: AI-powered recommendations, personalized news feed algorithms, location-based services for local news and weather.\n\n'
                '• Communication and Notifications: Breaking news alerts, daily newsletters, account notifications, product updates, marketing communications.\n\n'
                '• Analytics and Performance: Audience analytics, content performance metrics, platform optimization, reader demographics.\n\n'
                '• Security and Fraud Prevention: Account security monitoring, content integrity verification, payment security, platform abuse detection.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Information Sharing
              Text(
                '4. Information Sharing and Disclosure',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Core Principle: We do not sell, rent, or trade your personal information to third parties for their commercial purposes. Any sharing is limited to specific circumstances including service providers, legal requirements, and business transactions with proper safeguards in place.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Data Security
              Text(
                '5. Data Security and Protection',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We implement industry-standard security measures including:\n\n'
                '• Encryption: TLS 1.3 for data transmission, AES-256 for data at rest, end-to-end encryption for sensitive communications.\n\n'
                '• Access Control: Multi-factor authentication (MFA), role-based access control, principle of least privilege.\n\n'
                '• Network Security: Web application firewalls, DDoS protection, intrusion detection systems.\n\n'
                '• Vulnerability Management: Regular security assessments, penetration testing, automated vulnerability scanning.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Your Privacy Rights
              Text(
                '6. Your Privacy Rights and Controls',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• Right to Access: Request access to your personal information.\n\n'
                '• Right to Rectification: Correct or update inaccurate information.\n\n'
                '• Right to Erasure: Request deletion of your information.\n\n'
                '• Right to Restrict Processing: Limit how we process your information.\n\n'
                '• Data Portability: Receive your data in a structured, machine-readable format.\n\n'
                '• Right to Object: Object to processing for direct marketing or profiling.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Cookies and Tracking
              Text(
                '7. Cookies and Tracking Technologies',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We use cookies and similar tracking technologies to enhance your news reading experience, analyze site performance, and deliver personalized content. You can control cookie settings through your browser or our cookie preference center.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Data Retention
              Text(
                '8. Data Retention and Deletion',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We retain personal information only for as long as necessary to fulfill the purposes for which it was collected, comply with legal obligations, and protect our legitimate interests. Retention periods vary by data category, ranging from immediate deletion to 7 years for financial records as required by law.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Children's Privacy
              Text(
                '9. Children\'s Privacy Protection',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'PopBites is not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13 without verifiable parental consent. If you believe a child has provided information, please contact us immediately.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Contact Information
              Text(
                '10. Contact Information',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'For privacy-related inquiries, please contact:\n\n'
                'Email: privacy@PopBites.com\n'
                'Data Subject Requests: rights@PopBites.com\n\n'
                'Privacy Officer\n'
                'PopBites, LLC\n'
                '123 News Plaza, Suite 500\n'
                'Media City, MC 12345\n'
                'United States',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 20),
              
              // Changes to Policy
              Text(
                '11. Changes to This Privacy Policy',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We may update this Privacy Policy periodically to reflect changes in our practices, technology, legal requirements, or other factors. Material changes will be communicated via email notification, prominent website banner, and in-app notification with 30-day advance notice when possible.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 12),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('close'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          _translate('help'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              
              // Question 1 - Removed (was about saving articles)
              
              // Question 2
              Text(
                'Q: How can I change my language preference?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Go to Settings > Language and select your preferred language from the available options. The app interface and content will be updated accordingly.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 3
              Text(
                'Q: How do I customize my news categories?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Navigate to the Categories tab to browse and select topics that interest you. Your home feed will be personalized based on your selections.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 4
              Text(
                'Q: Can I share articles with others?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Yes! Tap on any article and use the share button to send it via messaging apps, email, or social media platforms.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 5
              Text(
                'Q: How do I enable or disable notifications?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Go to your device settings, find PopBites in the apps list, and manage notification preferences. You can customize breaking news alerts and daily updates.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 6
              Text(
                'Q: What should I do if I encounter a bug or issue?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Please contact our support team via the "Contact Us" option in Settings. Provide details about the issue, and we\'ll assist you as soon as possible.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 7
              Text(
                'Q: Is my personal information secure?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: Absolutely! We use industry-standard encryption and security measures to protect your data. Read our Privacy Policy for more details on how we safeguard your information.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 14),
              
              // Question 8
              Text(
                'Q: How can I delete my account?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'A: To delete your account, please contact our support team via email at contact@newsbunch.in. We\'ll process your request within 7-10 business days.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              SizedBox(height: 20),
              
              // Still Need Help
              Text(
                'Still Need Help?',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'If you couldn\'t find the answer to your question, please reach out to us through the Contact Us section. Our support team is available Mon-Sat from 6-9 AM and 5-8 PM.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('close'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAboutUs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          _translate('about_us'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PopBites - Your Daily News Companion',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'PopBites is your trusted source for real-time updates, covering diverse topics from local events to global trends. Stay informed with accurate, timely, and engaging news!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 20),
              
              Text(
                'Our Mission',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'We aim to deliver breaking news and comprehensive coverage that keeps you connected to the world. Whether it\'s politics, technology, sports, entertainment, or health, PopBites brings you the stories that matter most.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 16),
              
              Text(
                'What We Offer',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• Real-time news updates from around the world\n'
                '• Personalized news feed based on your interests\n'
                '• Multi-language support for global accessibility\n'
                '• Breaking news alerts and notifications\n'
                '• Comprehensive coverage across multiple categories\n'
                '• User-friendly interface for seamless navigation',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.6),
              ),
              SizedBox(height: 16),
              
              Text(
                'Our Values',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '✓ Accuracy: We prioritize factual reporting and verify all information before publishing.\n\n'
                '✓ Timeliness: Stay ahead with real-time updates on breaking news and trending topics.\n\n'
                '✓ Diversity: Coverage spans local to global events, ensuring a well-rounded perspective.\n\n'
                '✓ Accessibility: Multi-language support and user-friendly design for everyone.\n\n'
                '✓ Privacy: Your data security and privacy are our top priorities.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 16),
              
              Text(
                'Join Our Community',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Be part of thousands of informed readers who trust PopBites for their daily news. Download the app, customize your preferences, and never miss what matters to you.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              SizedBox(height: 16),
              
              Center(
                child: Text(
                  '🌟 Stay Informed. Stay Connected. 🌟',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_translate('close'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              _buildSettingsTile(
                icon: Icons.language,
                title: _translate('language'),
                subtitle: _selectedLanguage,
                onTap: _showLanguageSelector,
              ),
              
              _buildSettingsTile(
                icon: Icons.contact_mail,
                title: _translate('contact_us'),
                subtitle: _translate('get_in_touch'),
                onTap: _showContactUs,
              ),
              
              _buildSettingsTile(
                icon: Icons.privacy_tip,
                title: _translate('privacy_policy'),
                subtitle: _translate('how_we_protect'),
                onTap: _showPrivacyPolicy,
              ),
              
              _buildSettingsTile(
                icon: Icons.help,
                title: _translate('help'),
                subtitle: _translate('faqs_support'),
                onTap: _showHelp,
              ),
              
              _buildSettingsTile(
                icon: Icons.info,
                title: _translate('about_us'),
                subtitle: _translate('learn_more'),
                onTap: _showAboutUs,
              ),
              
              _buildSettingsTile(
                icon: Icons.language_outlined,
                title: _translate('visit_website'),
                subtitle: _translate('explore_online'),
                onTap: _openWebsite,
              ),
              
              const SizedBox(height: 40),
              
              const Center(
                child: Text(
                  'PopBites v1.0.0',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.red,
          size: 28,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white38,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}