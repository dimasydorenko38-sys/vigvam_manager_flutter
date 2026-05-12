import 'package:json_annotation/json_annotation.dart';

part 'source_client_response_dto.g.dart';

@JsonSerializable()
class SourceClientResponseDto {
  final String apiName;
  final String displayName;

  SourceClientResponseDto({
    required this.apiName,
    required this.displayName,
  });

  factory SourceClientResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SourceClientResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SourceClientResponseDtoToJson(this);
}