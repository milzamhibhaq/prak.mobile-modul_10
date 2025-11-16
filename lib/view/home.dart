import 'package:flutter/material.dart';
import 'package:game_app/model/game.dart';
import 'package:game_app/viewmodel/fetchgame.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<Game>> gameList;
  String query = ''; // untuk pencarian

  @override
  void initState() {
    super.initState();
    gameList = fetchGames(); // ambil data sekali
  }

  // Widget Search Bar
  Widget _searchBar() {
    return TextField(
      onChanged: (value) {
        setState(() {
          query = value;
        });
      },
      cursorColor: Colors.blue,
      decoration: InputDecoration(
        fillColor: Colors.blue.shade50,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
        prefixIcon: const Icon(
          Icons.search_outlined,
          color: Colors.blue,
          size: 30,
        ),
        hintText: 'Cari game',
        hintStyle: TextStyle(fontSize: 14, color: Colors.grey.withOpacity(0.7)),
      ),
    );
  }

  // Widget item list
  Card _listItem(String urlCover, String judul, String genre) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        tileColor: Colors.blue.shade50,
        leading: SizedBox(
          width: 75,
          height: 75,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              urlCover,
              fit: BoxFit.cover,
              errorBuilder: (context, _, __) => const Icon(Icons.broken_image),
            ),
          ),
        ),
        title: Text(judul),
        subtitle: Text(genre),
        trailing: const Icon(Icons.more_vert),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amberAccent.shade400,
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Column(
            children: [
              _searchBar(),
              const SizedBox(height: 10),
              FutureBuilder<List<Game>>(
                future: gameList,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (snapshot.hasError) {
                    return Expanded(
                      child: Center(child: Text('Error: ${snapshot.error}')),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Expanded(
                      child: Center(child: Text('Tidak ada data game.')),
                    );
                  } else {
                    // Filter pencarian berdasarkan judul
                    final games = snapshot.data!
                        .where(
                          (g) => g.title.toLowerCase().contains(
                            query.toLowerCase(),
                          ),
                        )
                        .take(25)
                        .toList();

                    return Expanded(
                      child: ListView.builder(
                        itemCount: games.length,
                        itemBuilder: (context, index) {
                          final game = games[index];
                          return GestureDetector(
                            onTap: () {
                              // aktifkan jika halaman detail sudah dibuat
                              Navigator.pushNamed(
                                context,
                                '/detail',
                                arguments: game.id,
                              );
                            },
                            child: _listItem(
                              game.thumbnail,
                              game.title,
                              game.genre,
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
