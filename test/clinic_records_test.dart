import 'package:digital_platform_for_telemedicine/services/appointment_api.dart';
import 'package:digital_platform_for_telemedicine/services/meeting_api.dart';
import 'package:digital_platform_for_telemedicine/services/meeting_ice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a hosted meeting stays on the list before the patient can enter', () {
    final meeting = MeetingRecord.fromJson({
      'appointmentId': 'demo-appointment',
      'scheduledAt': DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
      'patientName': 'Patient',
      'doctorName': 'Doctor',
      'roomCode': '482910',
      'status': 'live',
      'waiting': false,
      'admitted': false,
      'canEnter': false,
    });

    expect(meeting.isOpen, isTrue);
    expect(meeting.canEnter, isFalse);
    expect(meeting.callGeneration, 0);
  });

  test('a meeting signal keeps the other person\'s connection note', () {
    final signal = MeetingSignal.fromJson({
      'generation': 2,
      'offer': 'v=0',
      'answer': '',
      'candidates': [
        {'role': 'doctor', 'candidate': 'candidate:1 1 udp 1 127.0.0.1 9 typ host', 'sdpMid': '0', 'sdpMLineIndex': 0},
      ],
    });

    expect(signal.generation, 2);
    expect(signal.candidates.single.role, 'doctor');
  });

  test('a same-computer connection note uses the local address', () {
    const hidden = 'candidate:1 1 udp 100 8f1c.local 54000 typ host generation 0';
    final local = loopbackCandidate(hidden);

    expect(local, contains('127.0.0.1 54000 typ host'));
    expect(loopbackCandidate('candidate:1 1 udp 100 127.0.0.1 54000 typ host'), isNull);
  });

  test('a visit note can carry a stomach-medicine warning', () {
    final visit = AppointmentRecord.fromJson({
      'id': 'visit-1',
      'scheduledAt': '2026-11-03T02:00:00.000Z',
      'status': 'completed',
      'reason': 'Sore throat',
      'visitNote': 'ibuprofen',
      'medicineWarning': true,
      'patientRating': null,
      'doctor': {
        'fullName': 'Doctor',
        'ratingAverage': 4.5,
      },
      'patient': {'fullName': 'Patient'},
    });

    expect(visit.status, 'completed');
    expect(visit.medicineWarning, isTrue);
    expect(visit.doctorRatingAverage, 4.5);
  });
}
