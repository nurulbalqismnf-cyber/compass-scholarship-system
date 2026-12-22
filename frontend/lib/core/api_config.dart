import 'package:flutter/foundation.dart';

int demoStudentId = 3;
int? currentSponsorId;

String get baseUrl =>
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? 'http://10.0.2.2:8001'
        : 'http://127.0.0.1:8001';