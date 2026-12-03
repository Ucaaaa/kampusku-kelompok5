class HolidayModel {
  final String date, localName, name;
  const HolidayModel({required this.date, required this.localName, required this.name});
  factory HolidayModel.fromJson(Map<String, dynamic> json) => HolidayModel(date: json['date']?.toString() ?? '', localName: json['localName']?.toString() ?? '', name: json['name']?.toString() ?? '');
}
