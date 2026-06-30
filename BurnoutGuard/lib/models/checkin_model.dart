// lib/models/checkin_model.dart

class CheckInModel {
  final String id;
  final String predictedStressLevel; // 'Low' | 'Moderate' | 'High'
  final double stressScore; // 0–100
  final DateTime checkedInAt;
  final double lowProbability;
  final double moderateProbability;
  final double highProbability;
  final String riskMessage;
  final List<String> recommendations;

  const CheckInModel({
    required this.id,
    required this.predictedStressLevel,
    required this.stressScore,
    required this.checkedInAt,
    required this.lowProbability,
    required this.moderateProbability,
    required this.highProbability,
    required this.riskMessage,
    required this.recommendations,
  });

  factory CheckInModel.fromJson(Map<String, dynamic> json) => CheckInModel(
        id: json['id']?.toString() ?? '',
        predictedStressLevel:
            json['predicted_stress_level'] as String? ?? 'Moderate',
        stressScore:
            (json['stress_score'] as num?)?.toDouble() ?? 50.0,
        checkedInAt: json['checked_in_at'] != null
            ? DateTime.parse(json['checked_in_at'].toString())
            : DateTime.now(),
        lowProbability:
            (json['low_probability'] as num?)?.toDouble() ?? 0.0,
        moderateProbability:
            (json['moderate_probability'] as num?)?.toDouble() ?? 0.0,
        highProbability:
            (json['high_probability'] as num?)?.toDouble() ?? 0.0,
        riskMessage: json['risk_message'] as String? ?? '',
        recommendations: (json['recommendations'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'predicted_stress_level': predictedStressLevel,
        'stress_score': stressScore,
        'checked_in_at': checkedInAt.toIso8601String(),
        'low_probability': lowProbability,
        'moderate_probability': moderateProbability,
        'high_probability': highProbability,
        'risk_message': riskMessage,
        'recommendations': recommendations,
      };
}
