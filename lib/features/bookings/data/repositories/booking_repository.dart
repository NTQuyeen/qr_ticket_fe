import '../datasources/booking_remote_data_source.dart';
import '../models/booking_request.dart';
import '../models/booking_response.dart';

class BookingRepository {
  final BookingRemoteDataSource remoteDataSource;

  BookingRepository({required this.remoteDataSource});

  Future<BookingResponse> createBooking(BookingRequest request) {
    return remoteDataSource.createBooking(request);
  }

  Future<List<BookingResponse>> getMyBookings() {
    return remoteDataSource.getMyBookings();
  }

  Future<BookingResponse> getBookingById(int id) {
    return remoteDataSource.getBookingById(id);
  }

  Future<void> cancelBooking(int bookingId) {
    return remoteDataSource.cancelBooking(bookingId);
  }
}
