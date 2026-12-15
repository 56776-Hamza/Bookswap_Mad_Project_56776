import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_button.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/auth_provider.dart';

/// ---------------------------------------------------------------------------
/// Screen 6: Add / List New Book Screen
/// Input form allowing users to manually publish new books for exchange.
/// Includes cover photo picker, custom image URL, title, author, category,
/// condition chips, and description input.
/// ---------------------------------------------------------------------------
class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Fiction';
  BookCondition _selectedCondition = BookCondition.good;
  bool _isPublishing = false;

  final List<String> _categories = [
    'Fiction',
    'Self Help',
    'Programming',
    'Science Fiction',
    'Business',
    'History',
    'Psychology',
    'Mystery',
    'Fantasy',
    'Biography',
  ];

  final List<String> _sampleCovers = [
    'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg', // Atomic Habits
    'https://covers.openlibrary.org/b/isbn/9780374533557-L.jpg', // Thinking Fast & Slow
    'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg', // Clean Code
    'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg', // Dune
    'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg', // The Alchemist
    'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg', // The Lean Startup
  ];

  @override
  void initState() {
    super.initState();
    _imageUrlController.text = _sampleCovers[0];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _imageUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Form submission logic: validates input fields and adds book to BookProvider inventory & DatabaseService
  void _submitBook() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isPublishing = true;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final bookProvider = Provider.of<BookProvider>(context, listen: false);

      final newBook = Book(
        id: 'b_${DateTime.now().millisecondsSinceEpoch}',
        ownerId: authProvider.currentUser.id,
        ownerName: authProvider.currentUser.name,
        ownerAvatar: authProvider.currentUser.avatarUrl,
        ownerCity: authProvider.currentUser.city,
        ownerRating: authProvider.currentUser.ratingAvg,
        ownerSwaps: authProvider.currentUser.swapCount,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        category: _selectedCategory,
        condition: _selectedCondition,
        description: _descriptionController.text.trim().isEmpty
            ? 'No description provided.'
            : _descriptionController.text.trim(),
        imageUrl: _imageUrlController.text.trim().isEmpty
            ? _sampleCovers[0]
            : _imageUrlController.text.trim(),
        status: 'Available',
        distance: '0 km away',
      );

      bookProvider.addBook(newBook);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Book listed successfully in database catalog!'),
          backgroundColor: AppColors.primary,
        ),
      );

      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Add / List New Book'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cover Image Preview & Sample Selector
                const Text(
                  'Book Cover Image',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 140,
                    height: 180,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        _imageUrlController.text.trim(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 40),
                                SizedBox(height: 8),
                                Text('Cover Preview', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Select a preset cover or enter an image URL:',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _sampleCovers.length,
                    itemBuilder: (context, index) {
                      final url = _sampleCovers[index];
                      final isSelected = _imageUrlController.text == url;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _imageUrlController.text = url;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 45,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(url, fit: BoxFit.cover),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlController,
                  onChanged: (val) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Or paste image URL...',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 24),

                // Book Title Form Field
                const Text(
                  'Book Title',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Please enter book title' : null,
                  decoration: const InputDecoration(
                    labelText: 'Book Title (e.g. Atomic Habits)',
                    prefixIcon: Icon(Icons.book_rounded),
                  ),
                ),
                const SizedBox(height: 18),

                // Author Name Form Field
                const Text(
                  'Author Name',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _authorController,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Please enter author name' : null,
                  decoration: const InputDecoration(
                    labelText: 'Author (e.g. James Clear)',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 18),

                // Category Selection Dropdown
                const Text(
                  'Category',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 18),

                // Book Physical Condition Choice Chips
                const Text(
                  'Book Condition',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: BookCondition.values.map((cond) {
                    final isSelected = _selectedCondition == cond;
                    return ChoiceChip(
                      label: Text(cond.displayName),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCondition = cond;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Detailed Description Form Field
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the book condition, edition, or exchange preference...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 30),

                // Publish Action Button
                PrimaryButton(
                  text: 'Publish Listing',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isPublishing,
                  onPressed: _submitBook,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
