import '../datasources/checkin_remote_data_source.dart';
import '../models/checkin_request.dart';
import '../models/checkin_response.dart';

class CheckInRepository {
  final CheckInRemoteDataSource remoteDataSource;

  CheckInRepository({required this.remoteDataSource});

  Future<CheckInResponse> checkIn(String qrToken) {
    return remoteDataSource.checkIn(CheckInRequest(qrToken: qrToken));
  }
}
