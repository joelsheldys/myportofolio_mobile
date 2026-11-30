import 'package:json_annotation/json_annotation.dart';

part 'academic.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Academic {
  const Academic({
    this.id,
    required this.institution,
    this.level = 'sd',
    required this.startYear,
    this.endYear,
    this.levelDisplay = '',
    this.period = '',
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Academic.fromJson(Map<String, dynamic> json) =>
      _$AcademicFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String level;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String levelDisplay;
  final int startYear;
  final int? endYear;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String period;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$AcademicToJson(this);
}
