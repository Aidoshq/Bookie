class Edition {
  final String key;
  final String title;
  const Edition({required this.key, required this.title});
  factory Edition.fromJson(Map<String, dynamic> json) =>
      Edition(key: json['key'] as String, title: json['title'] as String);
  Map<String, dynamic> toJson() => {'key': key, 'title': title};
  Edition copyWith({String? key, String? title}) =>
      Edition(key: key ?? this.key, title: title ?? this.title);
}
