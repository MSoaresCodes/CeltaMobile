import 'package:celta_inventario/features/reports/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ExecutionsEntity extends Equatable {
  final DateTime? ExecutionDate;
  final List<AttachmentsEntity> Attachments;
  final bool ContainsData;

  const ExecutionsEntity({
    required this.ExecutionDate,
    required this.Attachments,
    required this.ContainsData,
  });

  @override
  List<Object?> get props => [ExecutionDate, Attachments, ContainsData];
}
