import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';

FailureCode codeOf(Failure f) => f.when(
  validation: (c, _) => c,
  unauthorized: (c, _) => c,
  badRequest: (c, _) => c,
  alreadyExists: (c, _) => c,
  server: (c, _) => c,
  notFound: (c) => c,
  insufficientStock: (c, _) => c,
);