import '../../media/domain/media.dart';

sealed class LibraryState {
  const LibraryState();
}

class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

class LibraryLoaded extends LibraryState {
  const LibraryLoaded({required this.items});
  final List<Media> items;
}

class LibraryError extends LibraryState {
  const LibraryError({required this.message});
  final String message;
}
