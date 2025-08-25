import 'package:flutter/material.dart';
import '../models/artwork.dart';
import 'artwork_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";
  int _selectedIndex = 0;

  final List<String> categories = [
    'All',
    'Modern',
    'Renaissance',
    'Surrealism'
  ];

  late List<Artwork> artworks;
  List<Artwork> filteredArtworks = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
    artworks = getAllArtworks();
    filteredArtworks = artworks;

    _tabController.addListener(() {
      _filterByTab();
    });
  }

  void _filterByTab() {
    final selected = categories[_tabController.index];
    setState(() {
      filteredArtworks = artworks.where((art) {
        final matchesSearch =
            art.title.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory = selected == 'All' || art.category == selected;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _searchQuery = "";
      filteredArtworks = artworks;
    });

    if (index == 0) {
      _filterByTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        backgroundColor: const Color(0xFFdeecdd),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.indigo),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: const Text(
            "Art Gallery",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.indigo,
            ),
          ),
          bottom: _selectedIndex == 0
              ? TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: Colors.indigo,
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  indicatorColor: Colors.indigo,
                  tabs: categories.map((cat) => Tab(text: cat)).toList(),
                )
              : null,
        ),
        body: _buildBody(),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onBottomNavTapped,
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
            // BottomNavigationBarItem(
            //     icon: Icon(Icons.favorite), label: 'Favorites'),
            // BottomNavigationBarItem(
            //     icon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildSearchTab();
      // case 2:
      //   return const Center(child: Text("Favorites Page"));
      // case 3:
      //   return const Center(child: Text("Settings Page"));
      default:
        return const Center(child: Text("Page not found"));
    }
  }

  Widget _buildHomeTab() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          itemCount: filteredArtworks.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (context, index) {
            final artwork = filteredArtworks[index];
            return _buildArtworkCard(artwork);
          },
        ),
      ),
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
                filteredArtworks = artworks.where((art) {
                  return art.title
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());
                }).toList();
              });
            },
            decoration: InputDecoration(
              hintText: 'Search artworks...',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              itemCount: filteredArtworks.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65,
              ),
              itemBuilder: (context, index) {
                final artwork = filteredArtworks[index];
                return _buildArtworkCard(artwork);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArtworkCard(Artwork artwork) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(_createRoute(artwork));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFc1dfc4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0ba360).withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: Hero(
                  tag: artwork.title,
                  child: Image.asset(
                    artwork.imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Text(
                artwork.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2575fc),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Text(
                artwork.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF72afd3),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Route _createRoute(Artwork artwork) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          ArtworkDetailScreen(artwork: artwork),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 0.1);
        const end = Offset.zero;
        const curve = Curves.ease;

        var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var fadeTween = Tween<double>(begin: 0.0, end: 1.0);

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
    );
  }

  List<Artwork> getAllArtworks() {
    return [
      Artwork(
        title: 'Starry Night',
        imagePath: 'assets/images/art6.jpg',
        description:
            'A painting by Vincent van Gogh, one of his most famous works.',
        history:
            'Painted in June 1889, Starry Night is based on Van Gogh\'s view from his asylum room in Saint-Rémy-de-Provence. It showcases swirling skies, cypress trees, and a sleepy village.',
        category: 'Modern',
      ),
      Artwork(
        title: 'Mona Lisa',
        imagePath: 'assets/images/art4.jpg',
        description: 'Leonardo da Vinci\'s iconic portrait of Lisa Gherardini.',
        history:
            'Painted between 1503 and 1506, the Mona Lisa is renowned for her mysterious smile and is housed in the Louvre, Paris. It is considered a masterpiece of the Italian Renaissance.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'The Persistence of Memory',
        imagePath: 'assets/images/art3.jpg',
        description: 'Salvador Dalí\'s famous melting clocks painting.',
        history:
            'Completed in 1931, this surrealist work reflects Dalí\'s theory of "softness and hardness", representing the relativity of time and space. It’s displayed at MoMA, New York.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'Girl with a Pearl Earring',
        imagePath: 'assets/images/art7.jpg',
        description: 'A classic portrait by Dutch painter Johannes Vermeer.',
        history:
            'Painted around 1665, this masterpiece is often referred to as the "Mona Lisa of the North". It is celebrated for the girl’s enigmatic gaze and the soft, glowing light. Currently housed in the Mauritshuis, The Hague.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'The Scream',
        imagePath: 'assets/images/art8.jpg',
        description: 'An iconic expressionist painting by Edvard Munch.',
        history:
            'Created in 1893, The Scream represents existential angst and emotional turmoil. Munch described the inspiration as a moment when he felt "a vast infinite scream pass through nature".',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Last Supper',
        imagePath: 'assets/images/art9.jpg',
        description:
            'Leonardo da Vinci\'s famous mural of Jesus and his disciples.',
        history:
            'Painted between 1495 and 1498, this mural depicts the moment Jesus announces one disciple will betray him. Located in the Convent of Santa Maria delle Grazie in Milan.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'The Birth of Venus',
        imagePath: 'assets/images/art10.jpg',
        description: 'A Renaissance painting by Sandro Botticelli.',
        history:
            'Completed in the mid-1480s, it portrays the goddess Venus emerging from the sea. It’s renowned for its beauty, flowing composition, and classical themes. Displayed in the Uffizi Gallery in Florence.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'Guernica',
        imagePath: 'assets/images/art11.jpg',
        description: 'A powerful anti-war painting by Pablo Picasso.',
        history:
            'Painted in 1937, Guernica captures the horror of the Nazi bombing of the Spanish town of the same name. The monochromatic palette and distorted figures evoke pain and chaos.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Kiss',
        imagePath: 'assets/images/art12.jpg',
        description: 'A romantic painting by Gustav Klimt.',
        history:
            'Painted between 1907 and 1908 during Klimt\'s "Golden Period", it symbolizes love and intimacy through rich patterns and golden tones.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Creation of Adam',
        imagePath: 'assets/images/art13.jpg',
        description: 'A fresco by Michelangelo on the Sistine Chapel ceiling.',
        history:
            'Painted around 1512, this work depicts the Biblical story of God giving life to Adam. The almost-touching hands have become iconic in art and popular culture.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'Whistler\'s Mother',
        imagePath: 'assets/images/art14.jpg',
        description: 'A portrait by James McNeill Whistler.',
        history:
            'Officially titled "Arrangement in Grey and Black No.1", this 1871 painting is a symbol of motherhood and Victorian values.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Great Wave off Kanagawa',
        imagePath: 'assets/images/art15.jpg',
        description: 'A woodblock print by Japanese artist Hokusai.',
        history:
            'Published in the early 1830s, this iconic print is part of Hokusai’s "Thirty-six Views of Mount Fuji" and symbolizes both the beauty and power of nature.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Hay Wain',
        imagePath: 'assets/images/art16.jpg',
        description: 'A landscape painting by John Constable.',
        history:
            'Painted in 1821, this work depicts a rural scene in Suffolk, England, with a cart crossing a river. It represents the English countryside and Constable\'s romantic view of nature.',
        category: 'Modern',
      ),
      Artwork(
        title: 'Liberty Leading the People',
        imagePath: 'assets/images/art17.jpg',
        description: 'A revolutionary painting by Eugène Delacroix.',
        history:
            'Painted in 1830, it commemorates the July Revolution in France. The allegorical figure of Liberty holds the French flag as she leads the people over barricades.',
        category: 'Modern',
      ),
      Artwork(
        title: 'Nighthawks',
        imagePath: 'assets/images/art18.jpg',
        description: 'A painting by Edward Hopper showing a late-night diner.',
        history:
            'Painted in 1942, it captures the loneliness and quiet tension of urban life. Its use of light and isolation is characteristic of Hopper’s work.',
        category: 'Modern',
      ),
      Artwork(
        title: 'Water Lilies',
        imagePath: 'assets/images/art19.jpg',
        description:
            'A series by Claude Monet depicting his garden in Giverny.',
        history:
            'Painted from the late 1890s until his death, these works focus on the play of light, water, and reflections, central to Impressionism.',
        category: 'Modern',
      ),
      Artwork(
        title: 'Las Meninas',
        imagePath: 'assets/images/art20.jpg',
        description: 'A complex group portrait by Diego Velázquez.',
        history:
            'Painted in 1656, this artwork explores the nature of perception, reality, and art. It features the Spanish royal family, Velázquez himself, and a mirror reflection of the king and queen.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'The Arnolfini Portrait',
        imagePath: 'assets/images/art21.jpg',
        description: 'A detailed painting by Jan van Eyck.',
        history:
            'Completed in 1434, this double portrait is full of symbolic details. It’s considered a masterpiece of Northern Renaissance art.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'Impression, Sunrise',
        imagePath: 'assets/images/art22.jpg',
        description:
            'The painting that gave Impressionism its name, by Claude Monet.',
        history:
            'Painted in 1872, it depicts a hazy morning at the port of Le Havre. Critics used "Impression" pejoratively, but the name stuck and defined a movement.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Swing',
        imagePath: 'assets/images/art23.jpg',
        description: 'A Rococo painting by Jean-Honoré Fragonard.',
        history:
            'Created in 1767, this playful and romantic painting features a young woman on a swing, surrounded by nature and flirtation.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'Campbell\'s Soup Cans',
        imagePath: 'assets/images/art24.jpg',
        description: 'A series by Andy Warhol.',
        history:
            'Produced in 1962, this pop art series highlights consumerism and mass production, turning everyday objects into iconic art.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Treachery of Images',
        imagePath: 'assets/images/art25.jpg',
        description: 'René Magritte’s surrealist painting of a pipe.',
        history:
            'Painted in 1929, it features the text "Ceci n\'est pas une pipe" ("This is not a pipe"), challenging the viewer’s perception of reality and representation.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'Ophelia',
        imagePath: 'assets/images/art26.jpg',
        description: 'A romantic tragedy painting by John Everett Millais.',
        history:
            'Painted in 1851-52, it depicts Shakespeare’s Ophelia floating in a river, surrounded by flowers, symbolizing her descent into madness.',
        category: 'Renaissance',
      ),
      Artwork(
        title: 'A Sunday Afternoon on the Island of La Grande Jatte',
        imagePath: 'assets/images/art27.jpg',
        description: 'A pointillist masterpiece by Georges Seurat.',
        history:
            'Completed in 1886, this large-scale painting uses tiny dots of color to depict Parisians enjoying leisure on the banks of the Seine.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Dance',
        imagePath: 'assets/images/art28.jpg',
        description: 'A bold, colorful painting by Henri Matisse.',
        history:
            'Painted in 1910, this artwork celebrates rhythm, movement, and harmony through five dancing figures in a circle.',
        category: 'Modern',
      ),
      Artwork(
        title: 'The Sleeping Gypsy',
        imagePath: 'assets/images/art29.jpg',
        description: 'A mysterious dreamlike scene by Henri Rousseau.',
        history:
            'Painted in 1897, it shows a gypsy sleeping in the desert while a lion sniffs at her. The work combines innocence, fantasy, and surreal stillness.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'The Garden of Earthly Delights',
        imagePath: 'assets/images/art30.jpg',
        description: 'A fantastical triptych by Hieronymus Bosch.',
        history:
            'Created around 1490–1510, this surreal and symbolic painting explores themes of sin, paradise, and damnation through vivid, otherworldly imagery.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'Swans Reflecting Elephants',
        imagePath: 'assets/images/surreal4.jpg',
        description:
            'Dalí’s double-image painting showing elephants reflected in swans.',
        history:
            'Painted in 1937, this visual illusion captures Dalí’s fascination with psychoanalysis and mirrored duality.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'The Great Masturbator',
        imagePath: 'assets/images/surreal5.jpg',
        description: 'Dalí’s abstract self-portrait full of sexual symbolism.',
        history:
            'Painted in 1929, this complex surrealist painting reflects Dalí’s fears, desires, and subconscious turmoil.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'The Lovers',
        imagePath: 'assets/images/surreal6.jpg',
        description: 'Two figures kissing, their heads covered by cloth.',
        history:
            'Created by René Magritte in 1928, this painting represents the barriers to true intimacy.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'The Harlequin’s Carnival',
        imagePath: 'assets/images/surreal8.jpg',
        description: 'Joan Miró’s colorful, playful vision of chaos.',
        history:
            'Painted in 1924–25, it visualizes subconscious thoughts through whimsical and abstract figures.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'Self‑Portrait (Inn of the Dawn Horse)',
        imagePath: 'assets/images/surreal13.jpg',
        description: 'Leonora Carrington’s visionary self-representation.',
        history:
            'Painted in 1937–38, it merges spiritual elements and personal mythology with fantastical visuals.',
        category: 'Surrealism',
      ),
      Artwork(
        title: 'Temptation of Saint Anthony',
        imagePath: 'assets/images/surreal17.jpg',
        description:
            'Dalí’s surreal take on the temptations faced by Saint Anthony.',
        history:
            'Painted in 1946, it features towering animals and distorted figures symbolizing spiritual challenges.',
        category: 'Surrealism',
      ),
    ];
  }
}
