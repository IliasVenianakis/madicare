/// Remembers a record deleted while offline, so the next sync deletes it in
/// Firestore too instead of downloading it again.
class Tombstone {
  const Tombstone({required this.owner, required this.id});

  final String owner;
  final int id;

  Map<String, dynamic> toJson() => {'owner': owner, 'id': id};

  factory Tombstone.fromJson(Map<String, dynamic> json) => Tombstone(
        owner: json['owner'] as String,
        id: (json['id'] as num).toInt(),
      );
}
