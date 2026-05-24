class VendorModel {
  final String id;
  final String name;
  final String category;
  final String bio;
  final String imageUrl;
  final double rating;
  final int totalReviews;
  final bool isLive;

  VendorModel({
    required this.id,
    required this.name,
    required this.category,
    required this.bio,
    required this.imageUrl,
    required this.rating,
    required this.totalReviews,
    this.isLive = false,
  });
}
