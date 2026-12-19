enum HistoricalEventType { discovery, mission, observation, theory }

class HistoricalEvent {
  /// Finds the event's texts in `AppContent`.
  final String id;

  /// The year.
  final String date;
  final HistoricalEventType type;

  /// Name of the [Planet] this event is about, if any. When set, selecting
  /// this event in the timeline focuses the 3D view on that planet.
  final String? relatedPlanet;

  const HistoricalEvent({required this.id, required this.date, required this.type, this.relatedPlanet});
}
