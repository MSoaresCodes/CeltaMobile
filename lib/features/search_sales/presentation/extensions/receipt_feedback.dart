import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/localization/localization.dart';

extension ReceiptFeedback on AppLocalizations {
  String receiptMethodMismatch(ReceiptMethod method) => switch (method) {
    ReceiptMethod.unknown => receiptIssueUnknownMethod,
    ReceiptMethod.pix ||
    ReceiptMethod.debitCard ||
    ReceiptMethod.creditCard ||
    ReceiptMethod.bankTransfer => receiptNoMatch(method.name),
  };

  String receiptFeedback(ReceiptIssue issue) => switch (issue) {
    ReceiptIssue.unknownDocument => receiptIssueUnknownDocument,
    ReceiptIssue.unsupportedDocument => receiptIssueUnsupportedDocument,
    ReceiptIssue.unknownMethod => receiptIssueUnknownMethod,
    ReceiptIssue.missingAmount => receiptIssueMissingAmount,
    ReceiptIssue.missingDate => receiptIssueMissingDate,
    ReceiptIssue.unknownStatus => receiptIssueUnknownStatus,
    ReceiptIssue.scheduled => receiptIssueScheduled,
    ReceiptIssue.pending => receiptIssuePending,
    ReceiptIssue.cancelled => receiptIssueCancelled,
    ReceiptIssue.reversed => receiptIssueReversed,
    ReceiptIssue.futureDate => receiptIssueFutureDate,
    ReceiptIssue.differentDate => receiptIssueDifferentDate,
    ReceiptIssue.partialPayment => receiptIssuePartialPayment,
    ReceiptIssue.excessiveAmount => receiptExcess,
    ReceiptIssue.wrongCurrency => receiptWrongCurrency,
    ReceiptIssue.recipientMismatch => receiptWrongRecipient,
    ReceiptIssue.recipientUnverified => receiptUnverified,
  };
}
