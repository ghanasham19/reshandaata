import '../../domain/entities/beneficiary.dart';

class BeneficiaryOcrParser {
  /// Scans raw tabular register text and extracts a LIST of possible beneficiaries.
  static List<Map<String, dynamic>> parseBulkRegisterText(String rawText, String shopId) {
    // 1. Find ALL 12-digit Ration Card Numbers on the page
    // Note: Adjusting regex slightly to handle the "MH" prefix in your image
    final cardRegex = RegExp(r'\b(?:MH)?\d{10,12}\b', caseSensitive: false);
    final cardMatches = cardRegex.allMatches(rawText).map((m) => m.group(0)!).toList();

    // 2. Find ALL 10-digit Phone Numbers on the page
    final phoneRegex = RegExp(r'\b[6-9]\d{9}\b');
    final phoneMatches = phoneRegex.allMatches(rawText).map((m) => m.group(0)!).toList();

    // 3. Match Categories if they exist
    final categoryRegex = RegExp(r'\b(AAY|PHH|APL|NPHH)\b', caseSensitive: false);
    final categoryMatches = categoryRegex.allMatches(rawText).map((m) => m.group(0)!.toUpperCase()).toList();

    List<Map<String, dynamic>> extractedRecords = [];
    
    // We loop based on however many ration cards we found (as that is the primary key)
    for (int i = 0; i < cardMatches.length; i++) {
      
      // Attempt to align the phone number and category with the row
      String phone = i < phoneMatches.length ? phoneMatches[i] : '';
      
      RationCategory cat = RationCategory.unspecified;
      if (i < categoryMatches.length) {
        if (categoryMatches[i] == 'AAY') cat = RationCategory.aay;
        if (categoryMatches[i] == 'PHH') cat = RationCategory.phh;
        // APL is often mapped to NPHH (White card) in standard PDS logic
        if (categoryMatches[i] == 'APL' || categoryMatches[i] == 'NPHH') cat = RationCategory.nphh; 
      }

      extractedRecords.add({
        'shopId': shopId,
        'name': '', // Names in tables are too scrambled by OCR, leave blank for manual rapid-entry
        'rationCardNumber': cardMatches[i].toUpperCase(),
        'phoneNumber': phone,
        'familySize': 1,
        'category': cat,
      });
    }

    return extractedRecords;
  }
}