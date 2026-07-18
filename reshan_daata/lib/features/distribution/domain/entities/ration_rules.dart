import '../../../beneficiary/domain/entities/beneficiary.dart';

/// Represents the calculated allotment for a specific family for the month.
class RationAllotment {
  final double riceKg;
  final double wheatKg;
  final double sugarKg;

  const RationAllotment({
    this.riceKg = 0.0,
    this.wheatKg = 0.0,
    this.sugarKg = 0.0,
  });

  double get totalKg => riceKg + wheatKg + sugarKg;
}

/// The central Rules Engine for Maharashtra PDS calculations.
class RationRules {
  
  /// Calculates the exact allotment based on card category and family size.
  static RationAllotment calculateMonthlyAllotment(RationCategory category, int familySize) {
    switch (category) {
      
      case RationCategory.aay:
        // AAY gets a fixed 35 KG per family, plus 1 KG sugar
        return const RationAllotment(
          riceKg: 20.0,
          wheatKg: 15.0,
          sugarKg: 1.0,
        );
        
      case RationCategory.phh:
        // PHH gets 5 KG per person (3kg Rice, 2kg Wheat)
        return RationAllotment(
          riceKg: 3.0 * familySize,
          wheatKg: 2.0 * familySize,
          sugarKg: 0.0, // Usually only AAY gets subsidized sugar, modify if needed
        );
        
      case RationCategory.nphh:
      case RationCategory.unspecified:
        // White cards / unspecified get zero default subsidized allocation
        return const RationAllotment(
          riceKg: 0.0,
          wheatKg: 0.0,
          sugarKg: 0.0,
        );
    }
  }
}