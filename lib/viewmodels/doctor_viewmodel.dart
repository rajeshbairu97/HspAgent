import '../api/token_api.dart';
import '../models/token_details.dart';

class DoctorViewModel {
  final TokenApi _api = TokenApi();

  Future<List<TokenDetails>> getTokenDetails(
      int shiftId, int doctorId, String date) {
    return _api.getTokenDetails(shiftId, doctorId, date);
  }

  Future<List<TokenDetails>> getBookedTokenDetails(
      int shiftId, int doctorId, String date) {
    return _api.getBookedTokenDetails(shiftId, doctorId, date);
  }
}
