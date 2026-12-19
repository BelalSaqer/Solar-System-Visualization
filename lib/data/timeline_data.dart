import '../models/historical_event.dart';

const List<HistoricalEvent> historicalEvents = [
  HistoricalEvent(id: 'heliocentrism', date: '1543', type: HistoricalEventType.theory),
  HistoricalEvent(id: 'galileo', date: '1610', type: HistoricalEventType.discovery, relatedPlanet: 'Jupiter'),
  HistoricalEvent(id: 'newton', date: '1687', type: HistoricalEventType.theory),
  HistoricalEvent(id: 'uranus', date: '1781', type: HistoricalEventType.discovery, relatedPlanet: 'Uranus'),
  HistoricalEvent(id: 'neptune', date: '1846', type: HistoricalEventType.discovery, relatedPlanet: 'Neptune'),
  HistoricalEvent(id: 'sputnik', date: '1957', type: HistoricalEventType.mission, relatedPlanet: 'Earth'),
  HistoricalEvent(id: 'gagarin', date: '1961', type: HistoricalEventType.mission, relatedPlanet: 'Earth'),
  HistoricalEvent(id: 'moonLanding', date: '1969', type: HistoricalEventType.mission, relatedPlanet: 'Earth'),
  HistoricalEvent(id: 'voyager', date: '1977', type: HistoricalEventType.mission, relatedPlanet: 'Jupiter'),
  HistoricalEvent(id: 'hubble', date: '1990', type: HistoricalEventType.mission, relatedPlanet: 'Earth'),
  HistoricalEvent(id: 'plutoReclassified', date: '2006', type: HistoricalEventType.discovery, relatedPlanet: 'Pluto'),
  HistoricalEvent(id: 'plutoFlyby', date: '2015', type: HistoricalEventType.mission, relatedPlanet: 'Pluto'),
  HistoricalEvent(id: 'blackHole', date: '2019', type: HistoricalEventType.observation),
];
