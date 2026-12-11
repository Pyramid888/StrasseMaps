import 'package:flutter_test/flutter_test.dart';
import 'package:strasse/core/core.dart';
import 'package:strasse/domain/domain.dart';
import 'package:strasse/features/map/strasse_map.dart';

void main() {
  group('Rendered map feature selection', () {
    const tap = GeoPoint(45.9, 4.4);

    test('resolves a Shortbread school campus polygon for long-press selection', () {
      final place = StrasseMapController.placeFromRenderedFeature({
        'id': 42,
        'sourceLayer': 'sites',
        'geometry': {'type': 'Polygon', 'coordinates': []},
        'properties': {'kind': 'school'},
      }, tappedPoint: tap);
      expect(place, isNotNull);
      expect(place!.name, '');
      expect(place.category, 'École');
      expect(place.point, tap);
    });

    test('opens a named OSM school point with its proper title', () {
      final place = StrasseMapController.placeFromRenderedFeature({
        'id': 17,
        'sourceLayer': 'poi',
        'geometry': {'type': 'Point', 'coordinates': [4.401, 45.901]},
        'properties': {'class': 'amenity', 'subclass': 'school', 'name:fr': 'École Jean Moulin'},
      }, tappedPoint: tap);
      expect(place, isNotNull);
      expect(place!.name, 'École Jean Moulin');
      expect(place.category, 'École');
      expect(place.point, const GeoPoint(45.901, 4.401));
    });

    test('resolves a Shortbread park surface and labels its category', () {
      final place = StrasseMapController.placeFromRenderedFeature({
        'id': 99,
        'sourceLayer': 'land',
        'geometry': {'type': 'MultiPolygon', 'coordinates': []},
        'properties': {'kind': 'park'},
      }, tappedPoint: tap);
      expect(place, isNotNull);
      expect(place!.name, '');
      expect(place.category, 'Parc');
      expect(place.point, tap);
    });

    test('opens a named road label at the touched position', () {
      final place = StrasseMapController.placeFromRenderedFeature({
        'id': 123,
        'sourceLayer': 'street_labels',
        'geometry': {'type': 'LineString', 'coordinates': []},
        'properties': {'kind': 'residential', 'name': 'Rue des Écoles'},
      }, tappedPoint: tap);
      expect(place, isNotNull);
      expect(place!.name, 'Rue des Écoles');
      expect(place.category, 'Rue résidentielle');
      expect(place.point, tap);
    });

    test('opens a generic named building instead of ignoring its polygon', () {
      final place = StrasseMapController.placeFromRenderedFeature({
        'id': 6,
        'sourceLayer': 'buildings',
        'geometry': {'type': 'Polygon', 'coordinates': []},
        'properties': {'name': 'Bâtiment communal'},
      }, tappedPoint: tap);
      expect(place, isNotNull);
      expect(place!.name, 'Bâtiment communal');
      expect(place.category, 'Bâtiment');
    });
    test('uses the reverse-geocoded address as the title when a place has no name', () {
      const place = Place(
        id: 'map:unnamed',
        name: '',
        point: tap,
        address: '13 rue des Lilas, 69170 Tarare',
        category: 'École',
        source: 'map',
      );
      expect(place.title, '13 rue des Lilas, 69170 Tarare');
    });

    test('uses human-readable labels for common OSM values', () {
      expect(Place.categoryLabel('highway', 'minor'), 'Route secondaire');
      expect(Place.categoryLabel('highway', 'residential'), 'Rue résidentielle');
      expect(Place.categoryLabel('leisure', 'swimming_pool'), 'Piscine');
      expect(Place.categoryLabel('shop', 'unknown_shop'), 'Commerce');
    });
  });
}
