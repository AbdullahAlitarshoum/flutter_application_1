import 'package:flutter/material.dart';

void main() => runApp(Searchpage());

class Searchpage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book List',
      home: BookListScreen(),
    );  }}

class BookListScreen extends StatefulWidget {
  @override
  _BookListScreenState createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  List<Book> books = [
    Book('Flutter for Beginners', 'John Doe', 'A comprehensive guide to Flutter.'),
    Book('Advanced Flutter', 'Jane Smith', 'Deep dive into Flutter and Dart.'),
    Book('Mobile UI Design', 'Tom Brown', 'Principles of designing mobile UIs.'),
    Book('Programming Patterns', 'Alice White', 'A book on popular programming patterns.'),
    Book('Dart Apprentice', 'Jonathan Sande', 'Learning the Dart programming from scratch to proficiency'),
    Book('Flutter Cookbook', 'Simone Alessandria', 'Quick solutions for common problems in Flutter development'),
    Book('Flutter in Action', 'Eric Windmill', 'A practical guide to builing complete Flutter applications with practical examples'),
    Book('Clean Architecture', 'Robert C.Martin', 'principles of software architectur for creating maintainable and scalable systems')
  ];

  List<Book> displayedBooks = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    displayedBooks = books;
    _searchController.addListener(_filterBooks);
  }

  void _filterBooks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      displayedBooks = books
          .where((book) => book.title.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBar: AppBar(title: Text('Book List')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Books',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: displayedBooks.length,
              itemBuilder: (context, index) {
                final book = displayedBooks[index];
                return ListTile(
                  title: Text(book.title),
                  subtitle: Text(book.author),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDetailsScreen(book: book),
                      ),                    );                  },                );
              },            ),          ),        ],      ),    );  }}

class BookDetailsScreen extends StatelessWidget {
  final Book book;

  BookDetailsScreen({required this.book});

  @override
  Widget
  build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:
      Text(book.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title,style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
            SizedBox(height: 10),
            Text('Author: ${book.author}',style: TextStyle(fontSize: 18),),
            SizedBox(height: 20),
            Text(book.description,style: TextStyle(fontSize: 16),),
          ],        ),      ),    );  }}

class Book {
  final String title;
  final String author;
  final String description;

  Book(this.title, this.author, this.description);
}
