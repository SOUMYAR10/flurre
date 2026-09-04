/// Base sealed class for all application errors.
///
/// Extend this in domain/data layers to add typed error cases.
/// Prefer [NetworkError], [DatabaseError], or [UnknownError] for
/// errors that do not warrant a dedicated subtype.
sealed class AppError {
  final String message;
  const AppError(this.message);

  @override
  String toString() => message;
}

/// Raised when a network request fails or cannot be attempted.
final class NetworkError extends AppError {
  const NetworkError([super.message = 'A network error occurred.']);
}

/// Raised when a local database operation fails.
final class DatabaseError extends AppError {
  const DatabaseError([super.message = 'A database error occurred.']);
}

/// Fallback for errors that do not fit a specific category.
final class UnknownError extends AppError {
  const UnknownError([super.message = 'An unknown error occurred.']);
}
