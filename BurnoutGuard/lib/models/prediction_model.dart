// lib/models/prediction_model.dart

class PredictionModel {
  // ── Result fields ────────────────────────────────────────────────────────
  final String id;
  final String predictedStressLevel;
  final double stressScore;
  final DateTime checkedInAt;
  final double lowProbability;
  final double moderateProbability;
  final double highProbability;
  final String riskMessage;
  final List<String> recommendations;

  // ── Input fields (all 20 questions) ──────────────────────────────────────
  final double anxiety;
  final double selfEsteem;
  final int mentalHealthHistory; // 0 or 1
  final double depression;
  final double headache;
  final double bloodPressure;
  final double sleepQuality;
  final double breathingProblem;
  final double noiseLevel;
  final double livingConditions;
  final double safety;
  final double basicNeeds;
  final double academicPerformance;
  final double studyLoad;
  final double teacherStudentRelationship;
  final double futureCareerConcerns;
  final double socialSupport;
  final double peerPressure;
  final double extracurricularActivities;
  final double bullying;

  const PredictionModel({
    required this.id,
    required this.predictedStressLevel,
    required this.stressScore,
    required this.checkedInAt,
    required this.lowProbability,
    required this.moderateProbability,
    required this.highProbability,
    required this.riskMessage,
    required this.recommendations,
    required this.anxiety,
    required this.selfEsteem,
    required this.mentalHealthHistory,
    required this.depression,
    required this.headache,
    required this.bloodPressure,
    required this.sleepQuality,
    required this.breathingProblem,
    required this.noiseLevel,
    required this.livingConditions,
    required this.safety,
    required this.basicNeeds,
    required this.academicPerformance,
    required this.studyLoad,
    required this.teacherStudentRelationship,
    required this.futureCareerConcerns,
    required this.socialSupport,
    required this.peerPressure,
    required this.extracurricularActivities,
    required this.bullying,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) =>
      PredictionModel(
        id: json['id']?.toString() ?? '',
        predictedStressLevel:
            json['predicted_stress_level'] as String? ?? 'Moderate',
        stressScore: (json['stress_score'] as num?)?.toDouble() ?? 50.0,
        checkedInAt: json['checked_in_at'] != null
            ? DateTime.parse(json['checked_in_at'].toString())
            : DateTime.now(),
        lowProbability: (json['low_probability'] as num?)?.toDouble() ?? 0.0,
        moderateProbability:
            (json['moderate_probability'] as num?)?.toDouble() ?? 0.0,
        highProbability:
            (json['high_probability'] as num?)?.toDouble() ?? 0.0,
        riskMessage: json['risk_message'] as String? ?? '',
        recommendations: (json['recommendations'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        anxiety: (json['anxiety'] as num?)?.toDouble() ?? 0,
        selfEsteem: (json['self_esteem'] as num?)?.toDouble() ?? 0,
        mentalHealthHistory: (json['mental_health_history'] as num?)?.toInt() ?? 0,
        depression: (json['depression'] as num?)?.toDouble() ?? 0,
        headache: (json['headache'] as num?)?.toDouble() ?? 0,
        bloodPressure: (json['blood_pressure'] as num?)?.toDouble() ?? 1,
        sleepQuality: (json['sleep_quality'] as num?)?.toDouble() ?? 0,
        breathingProblem: (json['breathing_problem'] as num?)?.toDouble() ?? 0,
        noiseLevel: (json['noise_level'] as num?)?.toDouble() ?? 0,
        livingConditions: (json['living_conditions'] as num?)?.toDouble() ?? 0,
        safety: (json['safety'] as num?)?.toDouble() ?? 0,
        basicNeeds: (json['basic_needs'] as num?)?.toDouble() ?? 0,
        academicPerformance:
            (json['academic_performance'] as num?)?.toDouble() ?? 0,
        studyLoad: (json['study_load'] as num?)?.toDouble() ?? 0,
        teacherStudentRelationship:
            (json['teacher_student_relationship'] as num?)?.toDouble() ?? 0,
        futureCareerConcerns:
            (json['future_career_concerns'] as num?)?.toDouble() ?? 0,
        socialSupport: (json['social_support'] as num?)?.toDouble() ?? 0,
        peerPressure: (json['peer_pressure'] as num?)?.toDouble() ?? 0,
        extracurricularActivities:
            (json['extracurricular_activities'] as num?)?.toDouble() ?? 0,
        bullying: (json['bullying'] as num?)?.toDouble() ?? 0,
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
        'anxiety': anxiety,
        'self_esteem': selfEsteem,
        'mental_health_history': mentalHealthHistory,
        'depression': depression,
        'headache': headache,
        'blood_pressure': bloodPressure,
        'sleep_quality': sleepQuality,
        'breathing_problem': breathingProblem,
        'noise_level': noiseLevel,
        'living_conditions': livingConditions,
        'safety': safety,
        'basic_needs': basicNeeds,
        'academic_performance': academicPerformance,
        'study_load': studyLoad,
        'teacher_student_relationship': teacherStudentRelationship,
        'future_career_concerns': futureCareerConcerns,
        'social_support': socialSupport,
        'peer_pressure': peerPressure,
        'extracurricular_activities': extracurricularActivities,
        'bullying': bullying,
      };

  /// Map of category → list of (label, value) for "Your Responses" display.
  Map<String, List<Map<String, dynamic>>> get groupedResponses => {
        'Mental Health': [
          {'label': 'Anxiety Level', 'value': anxiety, 'max': 21.0, 'reverse': false},
          {'label': 'Self Esteem', 'value': selfEsteem, 'max': 30.0, 'reverse': true},
          {'label': 'Mental Health History', 'value': mentalHealthHistory.toDouble(), 'max': 1.0, 'reverse': false},
          {'label': 'Depression', 'value': depression, 'max': 27.0, 'reverse': false},
          {'label': 'Headache Frequency', 'value': headache, 'max': 5.0, 'reverse': false},
        ],
        'Physical Health': [
          {'label': 'Blood Pressure', 'value': bloodPressure, 'max': 3.0, 'reverse': false},
          {'label': 'Sleep Quality', 'value': sleepQuality, 'max': 5.0, 'reverse': true},
          {'label': 'Breathing Problem', 'value': breathingProblem, 'max': 5.0, 'reverse': false},
          {'label': 'Noise Level', 'value': noiseLevel, 'max': 5.0, 'reverse': false},
          {'label': 'Living Conditions', 'value': livingConditions, 'max': 5.0, 'reverse': true},
        ],
        'Academic Factors': [
          {'label': 'Safety', 'value': safety, 'max': 5.0, 'reverse': true},
          {'label': 'Basic Needs', 'value': basicNeeds, 'max': 5.0, 'reverse': true},
          {'label': 'Academic Performance', 'value': academicPerformance, 'max': 5.0, 'reverse': true},
          {'label': 'Study Load', 'value': studyLoad, 'max': 5.0, 'reverse': false},
          {'label': 'Teacher-Student Relationship', 'value': teacherStudentRelationship, 'max': 5.0, 'reverse': true},
        ],
        'Social & Environment': [
          {'label': 'Future Career Concerns', 'value': futureCareerConcerns, 'max': 5.0, 'reverse': false},
          {'label': 'Social Support', 'value': socialSupport, 'max': 5.0, 'reverse': true},
          {'label': 'Peer Pressure', 'value': peerPressure, 'max': 5.0, 'reverse': false},
          {'label': 'Extracurricular Activities', 'value': extracurricularActivities, 'max': 5.0, 'reverse': true},
          {'label': 'Bullying', 'value': bullying, 'max': 5.0, 'reverse': false},
        ],
      };
}
