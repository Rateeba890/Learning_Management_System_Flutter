class CourseModel {
  String code = "";
  String title = "";
  String teacherId = "";

  CourseModel();

  String get getCode => code;
  String get getTitle => title;
  String get getTeacherId => teacherId;

  set setCode(String value) => code = value;
  set setTitle(String value) => title = value;
  set setTeacherId(String value) => teacherId = value;
}