import '../models/animal.dart';

typedef AnimalGroupMemberships = Map<int, Set<String>>;

/// Normalized group names used throughout the app.
class _Groups {
  static const sold = 'sold';
  static const dead = 'dead';
}

/// Returns true if the animal is active (not sold, not dead).
bool isActiveAnimal(
  Animal a,
  AnimalGroupMemberships memberships,
) {
  final groups = _getGroupsForAnimal(a, memberships);
  final notes = _normalizedNotes(a);

  final inDeadNotes = notes.contains('[DEAD]');
  final isSold = groups.contains(_Groups.sold);
  final isDead = groups.contains(_Groups.dead);

  return !(isSold || isDead || inDeadNotes);
}

/// Returns true if the animal is sold.
bool isSoldAnimal(
  Animal a,
  AnimalGroupMemberships memberships,
) {
  final groups = _getGroupsForAnimal(a, memberships);
  final notes = _normalizedNotes(a);

  final inSoldNotes = notes.contains('[SOLD]');
  final isSold = groups.contains(_Groups.sold);

  return isSold || inSoldNotes;
}

/// Returns true if the animal is dead.
bool isDeadAnimal(
  Animal a,
  AnimalGroupMemberships memberships,
) {
  final groups = _getGroupsForAnimal(a, memberships);
  final notes = _normalizedNotes(a);

  final inDeadNotes = notes.contains('[DEAD]');
  final isDead = groups.contains(_Groups.dead);

  return isDead || inDeadNotes;
}

/// Extracts normalized group names for an animal.
Set<String> _getGroupsForAnimal(
  Animal a,
  AnimalGroupMemberships memberships,
) {
  if (a.id == null) return <String>{};

  final raw = memberships[a.id] ?? <String>{};
  return raw.map((g) => g.trim().toLowerCase()).toSet();
}

/// Normalizes notes for consistent tag detection.
String _normalizedNotes(Animal a) {
  return (a.notes ?? '').trim().toUpperCase();
}