import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/apod_entry.dart';
import '../models/app_message.dart';
import 'apod_service.dart';
import 'service_exception.dart';

/// One entry that comes with the app, for when NASA can't be reached. Its source
/// and terms are in assets/apod/README.md.
class SavedApodService implements ApodService {
  static const picture = 'assets/apod/saved.jpg';

  const SavedApodService();

  @override
  Future<ApodEntry> fetchLatest() async {
    try {
      // The bundle would cache a failed download as well, and never try again.
      final text = await rootBundle.loadString('assets/apod/saved.json', cache: false);
      return ApodEntry.fromJson(jsonDecode(text) as Map<String, Object?>, imageAsset: picture);
    } on Object {
      // On the web the file is downloaded too, so it can be missing while offline.
      throw const ServiceException(AppMessage(MessageCode.savedPictureFailed));
    }
  }
}
