import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

int demoStudentId = 0; // no one logged in yet
int? currentSponsorId;

const _studentKey = 'logged_in_student_id';
const _sponsorKey = 'logged_in_sponsor_id';

String get baseUrl =>
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? 'http://10.0.2.2:8001'
        : 'http://127.0.0.1:8001';

Future<void> loadSession() async {
  final prefs = await SharedPreferences.getInstance();
  final savedStudentId = prefs.getInt(_studentKey);
  final savedSponsorId = prefs.getInt(_sponsorKey);
  if (savedStudentId != null) {
    demoStudentId = savedStudentId;
  }
  currentSponsorId = savedSponsorId;
}

Future<void> saveStudentSession(int studentId) async {
  demoStudentId = studentId;
  currentSponsorId = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_studentKey, studentId);
  await prefs.remove(_sponsorKey);
}

Future<void> saveSponsorSession(int sponsorId) async {
  currentSponsorId = sponsorId;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_sponsorKey, sponsorId);
  await prefs.remove(_studentKey);
}

Future<void> clearSession() async {
  demoStudentId = 0;
  currentSponsorId = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_studentKey);
  await prefs.remove(_sponsorKey);
}