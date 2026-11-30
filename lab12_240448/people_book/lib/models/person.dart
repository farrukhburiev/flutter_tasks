class Person {
  const Person({
    required this.uuid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.country,
    required this.postcode,
    required this.nat,
    required this.age,
    required this.thumbnail,
    required this.picture,
    required this.birthday,
    required this.latitude,
    required this.longitude,
    this.idValue,
    this.note,
  });

  final String uuid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String country;
  final String postcode;
  final String nat;
  final int age;
  final String thumbnail;
  final String picture;
  final DateTime birthday;
  final double latitude;
  final double longitude;
  final String? idValue;
  final String? note;

  String get fullName => '$firstName $lastName';

  static double _toDouble(Object? value) =>
      value is num ? value.toDouble() : double.parse(value.toString());

  factory Person.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    final location = json['location'] as Map<String, dynamic>;
    final coordinates = location['coordinates'] as Map<String, dynamic>;
    final picture = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;
    return Person(
      uuid: (json['login'] as Map<String, dynamic>)['uuid'] as String,
      firstName: name['first'] as String,
      lastName: name['last'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      city: location['city'] as String,
      country: location['country'] as String,
      postcode: location['postcode'].toString(),
      nat: json['nat'] as String,
      age: (dob['age'] as num).toInt(),
      thumbnail: picture['thumbnail'] as String,
      picture: picture['large'] as String,
      birthday: DateTime.parse(dob['date'] as String),
      latitude: _toDouble(coordinates['latitude']),
      longitude: _toDouble(coordinates['longitude']),
      idValue: id?['value']?.toString(),
    );
  }

  Map<String, Object?> toMap() => {
        'uuid': uuid,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'city': city,
        'country': country,
        'postcode': postcode,
        'nat': nat,
        'age': age,
        'thumbnail': thumbnail,
        'picture': picture,
        'birthday': birthday.toUtc().millisecondsSinceEpoch,
        'latitude': latitude,
        'longitude': longitude,
        'id_value': idValue,
      };

  factory Person.fromMap(Map<String, Object?> row) => Person(
        uuid: row['uuid'] as String,
        firstName: row['first_name'] as String,
        lastName: row['last_name'] as String,
        email: row['email'] as String,
        phone: row['phone'] as String,
        city: row['city'] as String,
        country: row['country'] as String,
        postcode: row['postcode'] as String,
        nat: row['nat'] as String,
        age: row['age'] as int,
        thumbnail: row['thumbnail'] as String,
        picture: row['picture'] as String,
        birthday: DateTime.fromMillisecondsSinceEpoch(
          row['birthday'] as int,
          isUtc: true,
        ),
        latitude: (row['latitude'] as num).toDouble(),
        longitude: (row['longitude'] as num).toDouble(),
        idValue: row['id_value'] as String?,
        note: row['note'] as String?,
      );
}
