import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/network/api_data.dart';

void main() {
  group('API response parsing', () {
    test('parses a raw collection', () {
      expect(recordsFrom([{'id': 1}, {'id': 2}]), hasLength(2));
    });
    test('parses items envelope', () {
      expect(recordsFrom({'items': [{'id': 'a'}]}).single['id'], 'a');
    });
    test('parses data envelope', () {
      expect(recordsFrom({'data': [{'id': 'b'}]}).single['id'], 'b');
    });
    test('returns empty list for unsupported response', () {
      expect(recordsFrom({'message': 'ok'}), isEmpty);
    });
    test('uses first non-empty field alias', () {
      expect(fieldValue({'label': '', 'name': 'Employee'}, ['label', 'name']), 'Employee');
    });
  });
}
