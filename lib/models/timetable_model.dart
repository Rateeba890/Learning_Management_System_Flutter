class TimetableItem {
  String time = "";
  String subject = "";
  String room = "";

  TimetableItem();

  String get getTime => time;
  String get getSubject => subject;
  String get getRoom => room;

  set setTime(String value) => time = value;
  set setSubject(String value) => subject = value;
  set setRoom(String value) => room = value;
}