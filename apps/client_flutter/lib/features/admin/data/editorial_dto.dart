class EditorialSource {
  final String id;
  final String title;
  final String publisher;
  final String? url;
  final String kind;

  const EditorialSource({
    required this.id,
    required this.title,
    required this.publisher,
    required this.url,
    required this.kind,
  });

  factory EditorialSource.fromJson(Map<String, dynamic> json) =>
      EditorialSource(
        id: json['id'] as String,
        title: json['title'] as String,
        publisher: json['publisher'] as String,
        url: json['url'] as String?,
        kind: json['kind'] as String,
      );
}

class EditorialCategory {
  final String code;
  final String label;

  const EditorialCategory({required this.code, required this.label});

  factory EditorialCategory.fromJson(Map<String, dynamic> json) =>
      EditorialCategory(
        code: json['code'] as String,
        label: json['label'] as String,
      );
}

abstract class EditorialRecord {
  final String id;
  final String status;
  final DateTime updatedAt;
  final DateTime? nextRevisionDate;
  final List<String> sourceIds;
  final String category;

  const EditorialRecord({
    required this.id,
    required this.status,
    required this.updatedAt,
    required this.nextRevisionDate,
    required this.sourceIds,
    required this.category,
  });

  String get title;
}

class HealthEditorialRecord extends EditorialRecord {
  final String slug;
  final String summary;
  final List<String> symptoms;
  final List<String> warningSigns;
  final List<String> prevention;
  final String? nutrition;
  final DateTime? reviewedAt;

  const HealthEditorialRecord({
    required super.id,
    required super.status,
    required super.updatedAt,
    required super.nextRevisionDate,
    required super.sourceIds,
    required this.slug,
    required this.title,
    required super.category,
    required this.summary,
    required this.symptoms,
    required this.warningSigns,
    required this.prevention,
    required this.nutrition,
    required this.reviewedAt,
  });

  @override
  final String title;

  factory HealthEditorialRecord.fromJson(Map<String, dynamic> json) =>
      HealthEditorialRecord(
        id: json['id'] as String,
        slug: json['slug'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        summary: json['summary'] as String,
        symptoms: (json['symptoms'] as List).cast<String>(),
        warningSigns: (json['warning_signs'] as List).cast<String>(),
        prevention: (json['prevention'] as List).cast<String>(),
        nutrition: json['nutrition'] as String?,
        sourceIds: (json['source_ids'] as List).cast<String>(),
        status: json['status'] as String,
        reviewedAt: json['reviewed_at'] == null
            ? null
            : DateTime.parse(json['reviewed_at'] as String),
        nextRevisionDate: json['next_revision_date'] == null
            ? null
            : DateTime.parse(json['next_revision_date'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}

class EditorialBenefit {
  final String label;
  final String level;

  const EditorialBenefit({required this.label, required this.level});

  factory EditorialBenefit.fromJson(Map<String, dynamic> json) =>
      EditorialBenefit(
        label: json['label'] as String,
        level: json['level'] as String,
      );
}

class EditorialPreparation {
  final String name;
  final String kind;
  final List<String> ingredients;
  final List<String> steps;

  const EditorialPreparation({
    required this.name,
    required this.kind,
    required this.ingredients,
    required this.steps,
  });

  factory EditorialPreparation.fromJson(Map<String, dynamic> json) =>
      EditorialPreparation(
        name: json['name'] as String,
        kind: json['kind'] as String,
        ingredients: (json['ingredients'] as List).cast<String>(),
        steps: (json['steps'] as List).cast<String>(),
      );
}

class BotanyEditorialRecord extends EditorialRecord {
  final String slug;
  final String scientificName;
  final String? commonName;
  final String? family;
  final String? nameWolof;
  final String? namePulaar;
  final String? region;
  final String description;
  final String? habitat;
  final List<EditorialBenefit> benefits;
  final List<String> traditionalUsages;
  final List<String> precautions;
  final bool safetyEstablished;
  final List<EditorialPreparation> preparations;
  final DateTime? reviewedAt;

  const BotanyEditorialRecord({
    required super.id,
    required super.status,
    required super.updatedAt,
    required super.nextRevisionDate,
    required super.sourceIds,
    required this.slug,
    required this.scientificName,
    required this.commonName,
    required this.family,
    required this.nameWolof,
    required this.namePulaar,
    required super.category,
    required this.region,
    required this.description,
    required this.habitat,
    required this.benefits,
    required this.traditionalUsages,
    required this.precautions,
    required this.safetyEstablished,
    required this.preparations,
    required this.reviewedAt,
  });

  @override
  String get title =>
      commonName?.trim().isNotEmpty == true ? commonName! : scientificName;

  factory BotanyEditorialRecord.fromJson(
    Map<String, dynamic> json,
  ) => BotanyEditorialRecord(
    id: json['id'] as String,
    slug: json['slug'] as String,
    scientificName: json['scientific_name'] as String,
    commonName: json['common_name'] as String?,
    family: json['family'] as String?,
    nameWolof: json['name_wolof'] as String?,
    namePulaar: json['name_pulaar'] as String?,
    category: json['category'] as String,
    region: json['region'] as String?,
    description: json['description'] as String,
    habitat: json['habitat'] as String?,
    benefits: (json['benefits'] as List)
        .map(
          (item) =>
              EditorialBenefit.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false),
    traditionalUsages: (json['traditional_usages'] as List).cast<String>(),
    precautions: (json['precautions'] as List).cast<String>(),
    safetyEstablished: json['safety_established'] as bool,
    preparations: (json['preparations'] as List)
        .map(
          (item) => EditorialPreparation.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList(growable: false),
    sourceIds: (json['source_ids'] as List).cast<String>(),
    status: json['status'] as String,
    reviewedAt: json['reviewed_at'] == null
        ? null
        : DateTime.parse(json['reviewed_at'] as String),
    nextRevisionDate: json['next_revision_date'] == null
        ? null
        : DateTime.parse(json['next_revision_date'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );
}

class EditorialWorkspace {
  final List<HealthEditorialRecord> healthDiseases;
  final List<BotanyEditorialRecord> plants;
  final List<EditorialSource> sources;
  final List<EditorialCategory> healthCategories;
  final List<EditorialCategory> plantCategories;

  const EditorialWorkspace({
    required this.healthDiseases,
    required this.plants,
    required this.sources,
    required this.healthCategories,
    required this.plantCategories,
  });
}

enum EditorialDomain { health, botany }
