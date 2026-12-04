/// ---------------------------------------------------------------------------
/// Book Condition Enum: Categorizes physical condition of listed books
/// ---------------------------------------------------------------------------
enum BookCondition {
  likeNew, // Mint condition with zero wear
  good,    // Slightly used but well taken care of
  fair,    // Noticeable wear or markings
  newBook, // Brand new copy
}

/// Extension to get a readable string representation of book conditions
extension BookConditionExtension on BookCondition {
  String get displayName {
    switch (this) {
      case BookCondition.newBook:
        return 'Brand New';
      case BookCondition.likeNew:
        return 'Like New';
      case BookCondition.good:
        return 'Good Condition';
      case BookCondition.fair:
        return 'Fair Condition';
    }
  }

  static BookCondition fromString(String val) {
    switch (val.toLowerCase()) {
      case 'new':
      case 'brand new':
      case 'newbook':
        return BookCondition.newBook;
      case 'good':
      case 'good condition':
        return BookCondition.good;
      case 'fair':
      case 'fair condition':
        return BookCondition.fair;
      case 'like new':
      default:
        return BookCondition.likeNew;
    }
  }
}

/// ---------------------------------------------------------------------------
/// Book Model: Represents a single book listing on the platform
/// ---------------------------------------------------------------------------
class Book {
  final String id;             // Unique book ID
  final String ownerId;        // ID of the user listing the book
  final String ownerName;      // Name of the book owner
  final String ownerAvatar;    // Profile image URL of owner
  final String ownerCity;      // City location of owner
  final double ownerRating;    // Owner rating score
  final int ownerSwaps;        // Number of successful swaps by owner
  final String title;          // Book title
  final String author;         // Author name
  final String category;       // Category (Fiction, Self Help, Programming, etc.)
  final BookCondition condition;// Physical condition
  final String description;    // Detailed description of the book
  final String imageUrl;       // Cover image URL
  final String status;         // Status: Available, Requested, Accepted, Swapped
  final bool isWishlisted;     // Whether current user saved this book to wishlist
  final String distance;       // Distance string (e.g. 2 km away)

  Book({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerAvatar,
    required this.ownerCity,
    required this.ownerRating,
    this.ownerSwaps = 12,
    required this.title,
    required this.author,
    required this.category,
    required this.condition,
    required this.description,
    required this.imageUrl,
    this.status = 'Available',
    this.isWishlisted = false,
    required this.distance,
  });

  /// Convert Book instance to JSON Map for Database Storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatar': ownerAvatar,
      'ownerCity': ownerCity,
      'ownerRating': ownerRating,
      'ownerSwaps': ownerSwaps,
      'title': title,
      'author': author,
      'category': category,
      'condition': condition.name,
      'description': description,
      'imageUrl': imageUrl,
      'status': status,
      'isWishlisted': isWishlisted,
      'distance': distance,
    };
  }

  /// Construct Book instance from Database JSON Map
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      ownerId: json['ownerId'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerAvatar: json['ownerAvatar'] ?? '',
      ownerCity: json['ownerCity'] ?? '',
      ownerRating: (json['ownerRating'] as num?)?.toDouble() ?? 5.0,
      ownerSwaps: json['ownerSwaps'] ?? 10,
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      category: json['category'] ?? 'General',
      condition: BookConditionExtension.fromString(json['condition'] ?? 'likeNew'),
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      status: json['status'] ?? 'Available',
      isWishlisted: json['isWishlisted'] ?? false,
      distance: json['distance'] ?? 'Near you',
    );
  }

  /// Utility method to create a updated copy of Book with modified properties
  Book copyWith({
    String? id,
    String? ownerId,
    String? ownerName,
    String? ownerAvatar,
    String? ownerCity,
    double? ownerRating,
    int? ownerSwaps,
    String? title,
    String? author,
    String? category,
    BookCondition? condition,
    String? description,
    String? imageUrl,
    String? status,
    bool? isWishlisted,
    String? distance,
  }) {
    return Book(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerAvatar: ownerAvatar ?? this.ownerAvatar,
      ownerCity: ownerCity ?? this.ownerCity,
      ownerRating: ownerRating ?? this.ownerRating,
      ownerSwaps: ownerSwaps ?? this.ownerSwaps,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      distance: distance ?? this.distance,
    );
  }
}
