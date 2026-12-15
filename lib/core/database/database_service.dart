import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../models/chat_message.dart';
import '../../models/app_user.dart';

/// ---------------------------------------------------------------------------
/// DatabaseService: Local Data Persistence Manager
/// Uses SharedPreferences as a cross-platform JSON-key/value database
/// supporting Web (Chrome), Windows Desktop, Android, and iOS.
/// ---------------------------------------------------------------------------
class DatabaseService {
  static const String _keyBooks = 'db_books';
  static const String _keyWishlist = 'db_wishlist';
  static const String _keySwapRequests = 'db_swap_requests';
  static const String _keyChatMessages = 'db_chat_messages';
  static const String _keyUser = 'db_user';
  static const String _keyAllUsersMap = 'db_all_users_map';
  static const String _keyThemeMode = 'db_theme_dark';
  static const String _keyDbVersion = 'db_version';
  
  static const String _currentDbVersion = 'v2_real_covers'; // Update to wipe local DB

  static DatabaseService? _instance;
  static SharedPreferences? _prefs;

  DatabaseService._();

  /// Singleton Instance Accessor
  static Future<DatabaseService> get instance async {
    _instance ??= DatabaseService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // ---------------------------------------------------------------------------
  // 1. BOOKS DATABASE OPERATIONS (50+ Diverse Book Catalog)
  // ---------------------------------------------------------------------------

  /// Returns a initial catalog of ~60 high-quality books spanning 10+ categories
  /// with professional real book covers via OpenLibrary Cover API.
  static List<Book> getInitialMockBooks() {
    return [
      // --- SELF HELP & PRODUCTIVITY (1-7) ---
      Book(
        id: 'b1',
        ownerId: 'u_ayesha',
        ownerName: 'Ayesha Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=5',
        ownerCity: 'Islamabad',
        ownerRating: 4.8,
        ownerSwaps: 12,
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'An easy & proven way to build good habits & break bad ones. Read once, excellent condition.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
        status: 'Available',
        distance: '2.5 km away',
      ),
      Book(
        id: 'b2',
        ownerId: 'u_hassan',
        ownerName: 'Hassan Malik',
        ownerAvatar: 'https://i.pravatar.cc/150?img=13',
        ownerCity: 'Islamabad',
        ownerRating: 4.6,
        ownerSwaps: 6,
        title: 'Thinking, Fast and Slow',
        author: 'Daniel Kahneman',
        category: 'Self Help',
        condition: BookCondition.good,
        description: 'Explores system 1 and system 2 thinking patterns. Minor highlighting on chapter 3.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780374533557-L.jpg',
        status: 'Available',
        distance: '4.0 km away',
      ),
      Book(
        id: 'b3',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: 'https://i.pravatar.cc/300?img=11',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 25,
        title: 'Deep Work',
        author: 'Cal Newport',
        category: 'Self Help',
        condition: BookCondition.good,
        description: 'Rules for focused success in a distracted world. Clean copy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781455586691-L.jpg',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b4',
        ownerId: 'u_zainab',
        ownerName: 'Zainab Ahmed',
        ownerAvatar: 'https://i.pravatar.cc/150?img=20',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 18,
        title: 'The Psychology of Money',
        author: 'Morgan Housel',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'Timeless lessons on wealth, greed, and financial happiness.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780857197689-L.jpg',
        status: 'Available',
        distance: '1.2 km away',
      ),
      Book(
        id: 'b5',
        ownerId: 'u_farhan',
        ownerName: 'Farhan Shah',
        ownerAvatar: 'https://i.pravatar.cc/150?img=15',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.7,
        ownerSwaps: 9,
        title: 'Can\'t Hurt Me',
        author: 'David Goggins',
        category: 'Self Help',
        condition: BookCondition.newBook,
        description: 'Master your mind and defy the odds. Unread hardcover copy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781544512280-L.jpg',
        status: 'Available',
        distance: '5.4 km away',
      ),
      Book(
        id: 'b6',
        ownerId: 'u_mehak',
        ownerName: 'Mehak Tariq',
        ownerAvatar: 'https://i.pravatar.cc/150?img=24',
        ownerCity: 'Lahore',
        ownerRating: 4.8,
        ownerSwaps: 11,
        title: 'The 7 Habits of Highly Effective People',
        author: 'Stephen R. Covey',
        category: 'Self Help',
        condition: BookCondition.good,
        description: 'Powerful lessons in personal change. Classic self-improvement guidebook.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780671708634-L.jpg',
        status: 'Available',
        distance: '12 km away',
      ),
      Book(
        id: 'b7',
        ownerId: 'u_usman',
        ownerName: 'Usman Chaudhry',
        ownerAvatar: 'https://i.pravatar.cc/150?img=33',
        ownerCity: 'Karachi',
        ownerRating: 4.5,
        ownerSwaps: 7,
        title: 'Make Your Bed',
        author: 'William H. McRaven',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'Little things that can change your life and maybe the world.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781455570249-L.jpg',
        status: 'Available',
        distance: '15 km away',
      ),

      // --- FICTION & LITERATURE (8-16) ---
      Book(
        id: 'b8',
        ownerId: 'u_ali',
        ownerName: 'Ali Raza',
        ownerAvatar: 'https://i.pravatar.cc/150?img=12',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.9,
        ownerSwaps: 8,
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        category: 'Fiction',
        condition: BookCondition.good,
        description: 'A magical story about following your dreams. Clean pages, slight spine wear.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg',
        status: 'Available',
        distance: '4.1 km away',
      ),
      Book(
        id: 'b9',
        ownerId: 'u_bilal',
        ownerName: 'Bilal Chaudhry',
        ownerAvatar: 'https://i.pravatar.cc/150?img=33',
        ownerCity: 'Islamabad',
        ownerRating: 4.7,
        ownerSwaps: 9,
        title: '1984',
        author: 'George Orwell',
        category: 'Fiction',
        condition: BookCondition.good,
        description: 'Classic dystopian social science fiction novel.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg',
        status: 'Available',
        distance: '3.5 km away',
      ),
      Book(
        id: 'b10',
        ownerId: 'u_sara',
        ownerName: 'Sara Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=9',
        ownerCity: 'Islamabad',
        ownerRating: 4.7,
        ownerSwaps: 6,
        title: 'To Kill a Mockingbird',
        author: 'Harper Lee',
        category: 'Fiction',
        condition: BookCondition.likeNew,
        description: 'Pulitzer Prize-winning masterpiece of modern American literature.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780060935467-L.jpg',
        status: 'Available',
        distance: '1.8 km away',
      ),
      Book(
        id: 'b11',
        ownerId: 'u_hamza',
        ownerName: 'Hamza Sheikh',
        ownerAvatar: 'https://i.pravatar.cc/150?img=17',
        ownerCity: 'Peshawar',
        ownerRating: 4.9,
        ownerSwaps: 14,
        title: 'The Great Gatsby',
        author: 'F. Scott Fitzgerald',
        category: 'Fiction',
        condition: BookCondition.newBook,
        description: 'Tragic novel about Jay Gatsby and the American dream in the 1920s.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780743273565-L.jpg',
        status: 'Available',
        distance: '8.0 km away',
      ),
      Book(
        id: 'b12',
        ownerId: 'u_iqra',
        ownerName: 'Iqra Fatima',
        ownerAvatar: 'https://i.pravatar.cc/150?img=26',
        ownerCity: 'Lahore',
        ownerRating: 4.6,
        ownerSwaps: 10,
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        category: 'Fiction',
        condition: BookCondition.good,
        description: 'Classic romantic novel following Elizabeth Bennet and Mr. Darcy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780141439518-L.jpg',
        status: 'Available',
        distance: '14 km away',
      ),
      Book(
        id: 'b13',
        ownerId: 'u_noman',
        ownerName: 'Noman Ali',
        ownerAvatar: 'https://i.pravatar.cc/150?img=36',
        ownerCity: 'Multan',
        ownerRating: 4.8,
        ownerSwaps: 5,
        title: 'The Kite Runner',
        author: 'Khaled Hosseini',
        category: 'Fiction',
        condition: BookCondition.likeNew,
        description: 'Unforgettable story of friendship, betrayal, and redemption in Kabul.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781594631931-L.jpg',
        status: 'Available',
        distance: '9.2 km away',
      ),
      Book(
        id: 'b14',
        ownerId: 'u_sadia',
        ownerName: 'Sadia Pervez',
        ownerAvatar: 'https://i.pravatar.cc/150?img=41',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 20,
        title: 'A Thousand Splendid Suns',
        author: 'Khaled Hosseini',
        category: 'Fiction',
        condition: BookCondition.likeNew,
        description: 'Breathtaking story of two generations of Afghan women brought together.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781594483851-L.jpg',
        status: 'Available',
        distance: '3.1 km away',
      ),
      Book(
        id: 'b15',
        ownerId: 'u_usman',
        ownerName: 'Usman Tariq',
        ownerAvatar: 'https://i.pravatar.cc/150?img=14',
        ownerCity: 'Islamabad',
        ownerRating: 4.5,
        ownerSwaps: 4,
        title: 'Life of Pi',
        author: 'Yann Martel',
        category: 'Fiction',
        condition: BookCondition.likeNew,
        description: 'Philosophical novel about a young Indian boy stranded on a lifeboat.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780156027328-L.jpg',
        status: 'Available',
        distance: '2.8 km away',
      ),

      // --- PROGRAMMING & TECHNOLOGY (16-24) ---
      Book(
        id: 'b16',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: 'https://i.pravatar.cc/300?img=11',
        ownerCity: 'Islamabad',
        ownerRating: 5.0,
        ownerSwaps: 15,
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Programming',
        condition: BookCondition.newBook,
        description: 'A handbook of agile software craftsmanship. Brand new condition, unread copy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b17',
        ownerId: 'u_kamran',
        ownerName: 'Kamran Shah',
        ownerAvatar: 'https://i.pravatar.cc/150?img=60',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 16,
        title: 'The Pragmatic Programmer',
        author: 'Andrew Hunt & David Thomas',
        category: 'Programming',
        condition: BookCondition.likeNew,
        description: 'Your journey to mastery in software development. 20th anniversary edition.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780201616224-L.jpg',
        status: 'Available',
        distance: '1.4 km away',
      ),
      Book(
        id: 'b18',
        ownerId: 'u_danyal',
        ownerName: 'Danyal Ahmed',
        ownerAvatar: 'https://i.pravatar.cc/150?img=53',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.8,
        ownerSwaps: 13,
        title: 'Design Patterns',
        author: 'Erich Gamma et al.',
        category: 'Programming',
        condition: BookCondition.good,
        description: 'Elements of reusable object-oriented software architecture.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780201633610-L.jpg',
        status: 'Available',
        distance: '3.9 km away',
      ),
      Book(
        id: 'b19',
        ownerId: 'u_zohaib',
        ownerName: 'Zohaib Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=68',
        ownerCity: 'Faisalabad',
        ownerRating: 4.7,
        ownerSwaps: 7,
        title: 'Refactoring',
        author: 'Martin Fowler',
        category: 'Programming',
        condition: BookCondition.likeNew,
        description: 'Improving the design of existing code base with tests.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780201485677-L.jpg',
        status: 'Available',
        distance: '11 km away',
      ),
      Book(
        id: 'b20',
        ownerId: 'u_tariq',
        ownerName: 'Tariq Mehmood',
        ownerAvatar: 'https://i.pravatar.cc/150?img=59',
        ownerCity: 'Karachi',
        ownerRating: 4.6,
        ownerSwaps: 9,
        title: 'Grokking Algorithms',
        author: 'Aditya Bhargava',
        category: 'Programming',
        condition: BookCondition.newBook,
        description: 'An illustrated guide for programmers and curious people.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781617292231-L.jpg',
        status: 'Available',
        distance: '16 km away',
      ),
      Book(
        id: 'b21',
        ownerId: 'u_subhan',
        ownerName: 'Subhan Butt',
        ownerAvatar: 'https://i.pravatar.cc/150?img=54',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 19,
        title: 'Flutter in Action',
        author: 'Eric Windmill',
        category: 'Programming',
        condition: BookCondition.likeNew,
        description: 'Build cross-platform mobile apps using Dart and Flutter framework.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781617296147-L.jpg',
        status: 'Available',
        distance: '2.1 km away',
      ),

      // --- SCIENCE FICTION & FANTASY (25-33) ---
      Book(
        id: 'b22',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: 'https://i.pravatar.cc/300?img=11',
        ownerCity: 'Islamabad',
        ownerRating: 4.8,
        ownerSwaps: 25,
        title: 'Dune',
        author: 'Frank Herbert',
        category: 'Science Fiction',
        condition: BookCondition.likeNew,
        description: 'Epic science fiction masterpiece set on the desert planet Arrakis.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b23',
        ownerId: 'u_omer',
        ownerName: 'Omer Farooq',
        ownerAvatar: 'https://i.pravatar.cc/150?img=65',
        ownerCity: 'Islamabad',
        ownerRating: 4.7,
        ownerSwaps: 8,
        title: 'The Hobbit',
        author: 'J.R.R. Tolkien',
        category: 'Fantasy',
        condition: BookCondition.good,
        description: 'Enchanting prelude to The Lord of the Rings. Classic fantasy novel.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780345339683-L.jpg',
        status: 'Available',
        distance: '3.7 km away',
      ),
      Book(
        id: 'b24',
        ownerId: 'u_raheel',
        ownerName: 'Raheel Hassan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=61',
        ownerCity: 'Peshawar',
        ownerRating: 4.8,
        ownerSwaps: 10,
        title: 'Project Hail Mary',
        author: 'Andy Weir',
        category: 'Science Fiction',
        condition: BookCondition.newBook,
        description: 'A lone astronaut must save the earth from disaster in this sci-fi thriller.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780593135204-L.jpg',
        status: 'Available',
        distance: '6.5 km away',
      ),
      Book(
        id: 'b25',
        ownerId: 'u_fatima',
        ownerName: 'Fatima Zahra',
        ownerAvatar: 'https://i.pravatar.cc/150?img=47',
        ownerCity: 'Lahore',
        ownerRating: 4.9,
        ownerSwaps: 15,
        title: 'Harry Potter and the Sorcerer\'s Stone',
        author: 'J.K. Rowling',
        category: 'Fantasy',
        condition: BookCondition.likeNew,
        description: 'First installment in the magical Harry Potter series.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780590353427-L.jpg',
        status: 'Available',
        distance: '10 km away',
      ),

      // --- BUSINESS, FINANCE & HISTORY (34-45) ---
      Book(
        id: 'b26',
        ownerId: 'u_waqas',
        ownerName: 'Waqas Munir',
        ownerAvatar: 'https://i.pravatar.cc/150?img=52',
        ownerCity: 'Islamabad',
        ownerRating: 4.6,
        ownerSwaps: 5,
        title: 'The Lean Startup',
        author: 'Eric Ries',
        category: 'Business',
        condition: BookCondition.good,
        description: 'How today\'s entrepreneurs use continuous innovation to create successful businesses.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg',
        status: 'Available',
        distance: '2.9 km away',
      ),
      Book(
        id: 'b27',
        ownerId: 'u_adeel',
        ownerName: 'Adeel Qureshi',
        ownerAvatar: 'https://i.pravatar.cc/150?img=57',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.8,
        ownerSwaps: 14,
        title: 'Zero to One',
        author: 'Peter Thiel',
        category: 'Business',
        condition: BookCondition.likeNew,
        description: 'Notes on startups, or how to build the future of tech businesses.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780804139298-L.jpg',
        status: 'Available',
        distance: '4.8 km away',
      ),
      Book(
        id: 'b28',
        ownerId: 'u_saad',
        ownerName: 'Saad Rizwan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=58',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 22,
        title: 'Sapiens: A Brief History of Humankind',
        author: 'Yuval Noah Harari',
        category: 'History',
        condition: BookCondition.likeNew,
        description: 'Sweeping narrative of human history from the cognitive revolution to today.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780062316097-L.jpg',
        status: 'Available',
        distance: '1.9 km away',
      ),
      Book(
        id: 'b29',
        ownerId: 'u_asim',
        ownerName: 'Asim Jameel',
        ownerAvatar: 'https://i.pravatar.cc/150?img=69',
        ownerCity: 'Quetta',
        ownerRating: 4.5,
        ownerSwaps: 4,
        title: 'Guns, Germs, and Steel',
        author: 'Jared Diamond',
        category: 'History',
        condition: BookCondition.good,
        description: 'Fates of human societies examined through environmental factors.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780393317558-L.jpg',
        status: 'Available',
        distance: '18 km away',
      ),
      Book(
        id: 'b30',
        ownerId: 'u_nimra',
        ownerName: 'Nimra Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=49',
        ownerCity: 'Islamabad',
        ownerRating: 4.8,
        ownerSwaps: 12,
        title: 'Steve Jobs',
        author: 'Walter Isaacson',
        category: 'Biography',
        condition: BookCondition.likeNew,
        description: 'Exclusive biography of the creative entrepreneur who revolutionized tech.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781451648539-L.jpg',
        status: 'Available',
        distance: '3.0 km away',
      ),

      // --- MYSTERY, THRILLER & PSYCHOLOGY (46-55) ---
      Book(
        id: 'b31',
        ownerId: 'u_shahzaib',
        ownerName: 'Shahzaib Abbasi',
        ownerAvatar: 'https://i.pravatar.cc/150?img=70',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 17,
        title: 'The Silent Patient',
        author: 'Alex Michaelides',
        category: 'Mystery',
        condition: BookCondition.likeNew,
        description: 'Shocking psychological thriller of a woman\'s act of violence against her husband.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781250301697-L.jpg',
        status: 'Available',
        distance: '2.4 km away',
      ),
      Book(
        id: 'b32',
        ownerId: 'u_maryam',
        ownerName: 'Maryam Nawaz',
        ownerAvatar: 'https://i.pravatar.cc/150?img=44',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.7,
        ownerSwaps: 8,
        title: 'Gone Girl',
        author: 'Gillian Flynn',
        category: 'Mystery',
        condition: BookCondition.good,
        description: 'Masterpiece psychological thriller examining marriage gone terribly wrong.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780307588371-L.jpg',
        status: 'Available',
        distance: '5.1 km away',
      ),
      Book(
        id: 'b33',
        ownerId: 'u_subhan',
        ownerName: 'Subhan Butt',
        ownerAvatar: 'https://i.pravatar.cc/150?img=54',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 19,
        title: 'Man\'s Search for Meaning',
        author: 'Viktor E. Frankl',
        category: 'Psychology',
        condition: BookCondition.likeNew,
        description: 'Memoir of Holocaust survivor offering profound lessons on finding purpose.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780807014271-L.jpg',
        status: 'Available',
        distance: '1.6 km away',
      ),
    ];
  }

  /// Fetch all books from local database
  Future<List<Book>> getBooks() async {
    // Force refresh database if upgrading to the new DB version
    final dbVersion = _prefs?.getString(_keyDbVersion);
    if (dbVersion != _currentDbVersion) {
      await _prefs?.remove(_keyBooks);
      await _prefs?.remove(_keySwapRequests);
      await _prefs?.setString(_keyDbVersion, _currentDbVersion);
    }

    final jsonString = _prefs?.getString(_keyBooks);
    final wishlistedIds = await getWishlistIds();

    if (jsonString == null || jsonString.isEmpty) {
      final defaultBooks = getInitialMockBooks();
      await saveBooks(defaultBooks);
      return defaultBooks;
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) {
        final book = Book.fromJson(item as Map<String, dynamic>);
        return book.copyWith(isWishlisted: wishlistedIds.contains(book.id));
      }).toList();
    } catch (_) {
      return getInitialMockBooks();
    }
  }

  /// Persist books list into database
  Future<void> saveBooks(List<Book> books) async {
    final jsonList = books.map((b) => b.toJson()).toList();
    await _prefs?.setString(_keyBooks, jsonEncode(jsonList));
  }

  /// Save new book to database
  Future<void> insertBook(Book book) async {
    final books = await getBooks();
    books.insert(0, book);
    await saveBooks(books);
  }

  // ---------------------------------------------------------------------------
  // 2. WISHLIST DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Fetch list of wishlisted book IDs
  Future<Set<String>> getWishlistIds() async {
    final List<String>? list = _prefs?.getStringList(_keyWishlist);
    return list?.toSet() ?? {};
  }

  /// Save wishlisted book IDs set
  Future<void> saveWishlistIds(Set<String> ids) async {
    await _prefs?.setStringList(_keyWishlist, ids.toList());
  }

  // ---------------------------------------------------------------------------
  // 3. SWAP REQUESTS DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Initial mock swap requests
  static List<SwapRequest> getInitialMockSwapRequests() {
    return [
      SwapRequest(
        id: 'req_1',
        targetBookId: 'b16',
        targetBookTitle: 'Clean Code',
        targetBookAuthor: 'Robert C. Martin',
        targetBookCover: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
        targetOwnerId: 'u_xyz',
        targetOwnerName: 'XYZ',
        requesterId: 'u_ali',
        requesterName: 'Ali Raza',
        requesterAvatar: 'https://i.pravatar.cc/150?img=12',
        offeredBookId: 'b26',
        offeredBookTitle: 'The Lean Startup',
        offeredBookAuthor: 'Eric Ries',
        offeredBookCover: 'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg',
        status: 'Pending',
        message: 'Hi! I would love to trade my Lean Startup for your Clean Code book.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      SwapRequest(
        id: 'req_4',
        targetBookId: 'b1',
        targetBookTitle: 'Atomic Habits',
        targetBookAuthor: 'James Clear',
        targetBookCover: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
        targetOwnerId: 'u_ayesha',
        targetOwnerName: 'Ayesha Khan',
        requesterId: 'u_xyz',
        requesterName: 'XYZ',
        requesterAvatar: 'https://i.pravatar.cc/300?img=11',
        offeredBookId: 'b16',
        offeredBookTitle: 'Clean Code',
        offeredBookAuthor: 'Robert C. Martin',
        offeredBookCover: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
        status: 'Accepted',
        message: 'Hi! I would like to swap this book with you. Let me know if you are interested.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }

  /// Fetch all swap requests from database
  Future<List<SwapRequest>> getSwapRequests() async {
    final jsonString = _prefs?.getString(_keySwapRequests);
    if (jsonString == null || jsonString.isEmpty) {
      final defaultRequests = getInitialMockSwapRequests();
      await saveSwapRequests(defaultRequests);
      return defaultRequests;
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => SwapRequest.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return getInitialMockSwapRequests();
    }
  }

  /// Persist swap requests into database
  Future<void> saveSwapRequests(List<SwapRequest> requests) async {
    final jsonList = requests.map((r) => r.toJson()).toList();
    await _prefs?.setString(_keySwapRequests, jsonEncode(jsonList));
  }

  // ---------------------------------------------------------------------------
  // 4. CHAT MESSAGES DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Fetch messages for a specific swap request ID
  Future<List<ChatMessage>> getChatMessages(String requestId) async {
    final jsonString = _prefs?.getString('${_keyChatMessages}_$requestId');
    if (jsonString == null || jsonString.isEmpty) {
      if (requestId == 'req_4') {
        final mockMsgs = [
          ChatMessage(
            id: 'm1',
            requestId: 'req_4',
            senderId: 'u_ayesha',
            senderName: 'Ayesha Khan',
            text: "Hi! I'm interested in your Atomic Habits book.",
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
            isMe: false,
          ),
          ChatMessage(
            id: 'm2',
            requestId: 'req_4',
            senderId: 'u_xyz',
            senderName: 'XYZ',
            text: "Sure! Which book would you like to offer?",
            timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
            isMe: true,
          ),
        ];
        await saveChatMessages(requestId, mockMsgs);
        return mockMsgs;
      }
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => ChatMessage.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Save chat messages for a specific request ID
  Future<void> saveChatMessages(String requestId, List<ChatMessage> messages) async {
    final jsonList = messages.map((m) => m.toJson()).toList();
    await _prefs?.setString('${_keyChatMessages}_$requestId', jsonEncode(jsonList));
  }

  // ---------------------------------------------------------------------------
  // 5. USER PROFILE, AUTH & THEME PERSISTENCE
  // ---------------------------------------------------------------------------

  /// Register a new user in the local database mock
  Future<bool> registerUserLocally(String email, String password, AppUser user) async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);

    if (authMap.containsKey(email)) {
      return false; // Email already registered
    }

    authMap[email] = {
      'password': password,
      'user': user.toJson(),
    };

    await _prefs?.setString(_keyAllUsersMap, jsonEncode(authMap));
    return true;
  }

  /// Get total registered users count for Admin Panel
  Future<int> getTotalUsersCount() async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);
    return authMap.length;
  }
  
  /// Get all registered users for Admin Panel
  Future<List<AppUser>> getAllRegisteredUsers() async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);
    List<AppUser> users = [];
    authMap.forEach((key, value) {
      users.add(AppUser.fromJson(value['user']));
    });
    return users;
  }

  /// Verify credentials and return the matched user if valid
  Future<AppUser?> loginUserLocally(String email, String password) async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);

    if (!authMap.containsKey(email)) return null;

    final data = authMap[email] as Map<String, dynamic>;
    if (data['password'] == password) {
      return AppUser.fromJson(data['user']);
    }

    return null; // Invalid password
  }

  /// Fetch stored AppUser or return default user
  Future<AppUser> getUser() async {
    final jsonString = _prefs?.getString(_keyUser);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        return AppUser.fromJson(jsonDecode(jsonString));
      } catch (_) {}
    }
    // Return null user or default dummy
    return const AppUser(
      id: 'u_xyz',
      name: 'XYZ',
      email: 'xyz@example.com',
      avatarUrl: 'https://i.pravatar.cc/300?img=11',
      city: 'Islamabad',
      ratingAvg: 4.9,
      swapCount: 15,
      listingCount: 4,
    );
  }

  /// Save currently logged-in user profile
  Future<void> saveUser(AppUser user) async {
    await _prefs?.setString(_keyUser, jsonEncode(user.toJson()));
  }

  /// Remove currently logged-in user (logout)
  Future<void> removeUser() async {
    await _prefs?.remove(_keyUser);
  }

  /// Save Theme Mode (true = Dark, false = Light)
  Future<void> saveThemeMode(bool isDark) async {
    await _prefs?.setBool(_keyThemeMode, isDark);
  }

  /// Get Theme Mode preference
  Future<bool?> getThemeMode() async {
    return _prefs?.getBool(_keyThemeMode);
  }
}
