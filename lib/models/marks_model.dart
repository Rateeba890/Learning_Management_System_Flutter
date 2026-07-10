class MarksModel {
  String studentId = "";
  String courseCode = "";
  int marks = 0;

  MarksModel();

  String get getStudentId => studentId;
  String get getCourseCode => courseCode;
  int get getMarks => marks;

  set setStudentId(String value) => studentId = value;
  set setCourseCode(String value) => courseCode = value;
  set setMarks(int value) => marks = value;
}