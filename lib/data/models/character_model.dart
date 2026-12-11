class Character {
  final int id;
  final String fullBodyPath;
  final String avatarPath;

  Character({
    required this.id,
    required this.fullBodyPath,
    required this.avatarPath,
  });
}

List<Character> appCharacters = [
  Character(
    id: 0,
    fullBodyPath: 'assets/images/Boy(1).png',
    avatarPath: 'assets/images/H1.png',
  ),
  Character(
    id: 1,
    fullBodyPath: 'assets/images/Girl(1).png',
    avatarPath: 'assets/images/H2.png',
  ),
  Character(
    id: 2,
    fullBodyPath: 'assets/images/Boy(2).png',
    avatarPath: 'assets/images/H3.png',
  ),
  Character(
    id: 3,
    fullBodyPath: 'assets/images/Girl(2).png',
    avatarPath: 'assets/images/H4.png',
  ),
  Character(
    id: 4,
    fullBodyPath: 'assets/images/Boy(3).png',
    avatarPath: 'assets/images/H5.png',
  ),
  Character(
    id: 5,
    fullBodyPath: 'assets/images/Girl(3).png',
    avatarPath: 'assets/images/H6.png',
  ),
  Character(
    id: 6,
    fullBodyPath: 'assets/images/Boy(4).png',
    avatarPath: 'assets/images/H7.png',
  ),
  Character(
    id: 7,
    fullBodyPath: 'assets/images/Girl(4).png',
    avatarPath: 'assets/images/H8.png',
  ),
];
