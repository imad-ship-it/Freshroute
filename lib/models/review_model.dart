class ReviewModel {
  final String id;
  final String userName;
  final String targetId;
  final double rating;
  final String comment;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.targetId,
    required this.rating,
    required this.comment,
  });
}
