import 'dart:convert';
import 'package:flutter/services.dart';

class FFDevEnvironmentValues {
  static const String currentEnvironment = 'Production';
  static const String environmentValuesPath =
      'assets/environment_values/environment.json';

  static final FFDevEnvironmentValues _instance =
      FFDevEnvironmentValues._internal();

  factory FFDevEnvironmentValues() {
    return _instance;
  }

  FFDevEnvironmentValues._internal();

  Future<void> initialize() async {
    try {
      final String response =
          await rootBundle.loadString(environmentValuesPath);
      final data = await json.decode(response);
      _fbUser = data['fbUser'];
      _fbPass = data['fbPass'];
      _companyName = data['companyName'];
      _place = data['place'];
    } catch (e) {
      print('Error loading environment values: $e');
    }
  }

  String _fbUser = '';
  String get fbUser => _fbUser;

  String _fbPass = '';
  String get fbPass => _fbPass;

  String _companyName = '';
  String get companyName => _companyName;

  String _place = '';
  String get place => _place;
}
