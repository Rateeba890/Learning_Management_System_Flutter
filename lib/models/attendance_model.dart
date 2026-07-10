class AttendanceModel {
  String studentId = "";
  String courseCode = "";
  bool isPresent = false;
  String date = "";

  AttendanceModel();

  String get getStudentId => studentId;
  String get getCourseCode => courseCode;
  bool get getIsPresent => isPresent;
  String get getDate => date;

  set setStudentId(String value) => studentId = value;
  set setCourseCode(String value) => courseCode = value;
  set setIsPresent(bool value) => isPresent = value;
  set setDate(String value) => date = value;
}