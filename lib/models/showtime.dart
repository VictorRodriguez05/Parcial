/// Represents a movie showtime option, with a label and a list of available times.
class ShowtimeOption {
  /// The label for the showtime option (e.g., '2D', '3D', 'Subtitled').
  final String label;

  /// A list of strings representing the available showtimes.
  /// (e.g., ['15:30', '17:40', '18:45']).
  final List<String> times;

  /// Creates a new [ShowtimeOption] instance.
  const ShowtimeOption({required this.label, required this.times});
}