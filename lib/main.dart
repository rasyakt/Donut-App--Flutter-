import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DonutBottomBarSelectionService()),
        ChangeNotifierProvider(create: (_) => DonutService()),
        ChangeNotifierProvider(create: (_) => DonutShoppingCartService()),
        // Tambah provider untuk favorites
        ChangeNotifierProvider(create: (_) => DonutFavoritesService()),
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        navigatorKey: Utils.mainAppNav,
        routes: {
          '/': (context) => SplashPage(),
          '/main': (context) => DonutShopMain(),
          '/details': (context) => DonutShopDetails(),
        },
      ),
    ),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  SplashPageState createState() => SplashPageState();
}

class SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  AnimationController? donutController;
  Animation<double>? rotationAnimation;

  @override
  void initState() {
    super.initState();
    donutController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: donutController!, curve: Curves.linear));
  }

  @override
  void dispose() {
    donutController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Utils.mainAppNav.currentState!.pushReplacementNamed('/main');
    });

    return Scaffold(
      backgroundColor: Utils.mainColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RotationTransition(
              turns: rotationAnimation!,
              child: Image.network(
                Utils.donutLogoWhiteNoText,
                width: 100,
                height: 100,
              ),
            ),
            Image.network(Utils.donutLogoWhiteText, width: 150, height: 150),
          ],
        ),
      ),
    );
  }
}

class DonutShopMain extends StatelessWidget {
  const DonutShopMain({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(child: DonutSideMenu()),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Utils.mainDark),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Image.network(Utils.donutLogoRedText, width: 120),
      ),
      body: SafeArea(
        // Tambah SafeArea untuk hindari notch/status bar
        child: Column(
          children: [
            Expanded(
              child: Navigator(
                key: Utils.mainListNav,
                initialRoute: '/main',

                onGenerateRoute: (RouteSettings settings) {
                  Widget page;
                  switch (settings.name) {
                    case '/main':
                      page = DonutMainPage();
                      break;
                    case '/favorites':
                      page =
                          DonutFavoritesPage(); // Ganti dengan halaman favorites yang proper
                      break;
                    case '/shoppingcart':
                      page = DonutShoppingCartPage();
                      break;
                    default:
                      page = Center(child: Text('main'));
                      break;
                  }

                  return PageRouteBuilder(
                    pageBuilder: (_, __, ___) => page,
                    transitionDuration: const Duration(seconds: 0),
                  );
                },
              ),
            ),
            DonutBottomBar(),
          ],
        ),
      ),
    );
  }
}

class DonutMainPage extends StatelessWidget {
  const DonutMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // Tambah SingleChildScrollView untuk handle overflow jika heights melebihi
      child: Column(
        children: [
          SizedBox(
            height: 350, // Kurangi height Pager dari 350 ke 250
            child: DonutPager(),
          ),
          DonutFilterBar(),
          SizedBox(
            height: 180, // Kurangi height List dari 220 ke 180
            child: Consumer<DonutService>(
              builder: (context, donutService, child) {
                return DonutList(donuts: donutService.filteredDonuts);
              },
            ),
          ),
          SizedBox(height: 20), // Tambah spacing bawah
        ],
      ),
    );
  }
}

// Tambah halaman favorites baru
class DonutFavoritesPage extends StatefulWidget {
  const DonutFavoritesPage({super.key});

  @override
  State<DonutFavoritesPage> createState() => _DonutFavoritesPageState();
}

class _DonutFavoritesPageState extends State<DonutFavoritesPage>
    with SingleTickerProviderStateMixin {
  AnimationController? titleAnimation;

  @override
  void initState() {
    super.initState();

    titleAnimation = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    titleAnimation!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: Tween(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: titleAnimation!,
                  curve: Curves.easeInOut,
                ),
              ),
              child: Image.network(Utils.donutTitleFavorites, width: 150),
            ),
            SizedBox(height: 20),
            Expanded(
              child: Consumer<DonutFavoritesService>(
                builder: (context, favoritesService, child) {
                  if (favoritesService.favoriteDonuts.isEmpty) {
                    return Center(
                      child: SizedBox(
                        width: 200,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              color: Colors.grey[300],
                              size: 50,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'You don\'t have any favorite donuts yet!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: favoritesService.favoriteDonuts.length,
                    itemBuilder: (context, index) {
                      DonutModel donut = favoritesService.favoriteDonuts[index];
                      return DonutFavoriteCard(donut: donut);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget card untuk favorites
class DonutFavoriteCard extends StatelessWidget {
  final DonutModel donut;

  const DonutFavoriteCard({super.key, required this.donut});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        var donutService = Provider.of<DonutService>(context, listen: false);
        donutService.onDonutSelected(donut);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0.0, 4.0),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Hero(
                tag: donut.name!,
                child: Image.network(
                  donut.imgUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: Icon(Icons.error),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    donut.name!,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Utils.mainColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '\$${donut.price!.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Consumer<DonutFavoritesService>(
                        builder: (context, favService, child) {
                          return GestureDetector(
                            onTap: () {
                              favService.removeFromFavorites(donut);
                            },
                            child: Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 20,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DonutPager extends StatefulWidget {
  const DonutPager({super.key});

  @override
  State<DonutPager> createState() => _DonutPagerState();
}

class _DonutPagerState extends State<DonutPager> {
  List<DonutPage> pages = [
    DonutPage(imgUrl: Utils.donutPromo1, logoImgUrl: Utils.donutLogoWhiteText),
    DonutPage(imgUrl: Utils.donutPromo2, logoImgUrl: Utils.donutLogoWhiteText),
    DonutPage(imgUrl: Utils.donutPromo3, logoImgUrl: Utils.donutLogoRedText),
  ];

  int currentPage = 0;
  PageController? controller;

  @override
  void initState() {
    controller = PageController(initialPage: 0);
    super.initState();
  }

  @override
  void dispose() {
    controller!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          // Gunakan Expanded untuk PageView agar fit dalam SizedBox parent
          child: PageView(
            scrollDirection: Axis.horizontal,
            pageSnapping: true,
            controller: controller,
            onPageChanged: (int page) {
              setState(() {
                currentPage = page;
              });
            },
            children: List.generate(pages.length, (index) {
              DonutPage currentPage = pages[index];
              return ClipRect(
                // Tambah ClipRect untuk clip gambar promo jika overflow
                child: Container(
                  alignment: Alignment.bottomLeft,
                  margin: EdgeInsets.all(10), // Kurangi margin dari 20 ke 10
                  padding: EdgeInsets.all(20), // Kurangi padding dari 30 ke 20
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: Offset(0.0, 5.0),
                      ),
                    ],
                    image: DecorationImage(
                      image: NetworkImage(currentPage.imgUrl!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Image.network(
                    currentPage.logoImgUrl!,
                    width: 100,
                    height: 100,
                  ), // Kurangi size logo dari 120 ke 100
                ),
              );
            }),
          ),
        ),
        PageViewIndicator(
          controller: controller,
          numberOfPages: pages.length,
          currentPage: currentPage,
        ),
      ],
    );
  }
}

class PageViewIndicator extends StatelessWidget {
  final PageController? controller;
  final int? numberOfPages;
  final int? currentPage;

  const PageViewIndicator({
    super.key,
    this.controller,
    this.numberOfPages,
    this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(numberOfPages!, (index) {
        return GestureDetector(
          onTap: () {
            controller!.animateToPage(
              index,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: 15,
            height: 15,
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: currentPage == index
                  ? Utils.mainColor
                  // ignore: deprecated_member_use
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }),
    );
  }
}

class DonutSideMenu extends StatelessWidget {
  const DonutSideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Utils.mainDark,
      padding: EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: EdgeInsets.only(top: 40),
            child: Image.network(Utils.donutLogoWhiteNoText, width: 100),
          ),
          Image.network(Utils.donutLogoWhiteText, width: 150),
        ],
      ),
    );
  }
}

class DonutBottomBar extends StatelessWidget {
  const DonutBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(30),
      child: Consumer<DonutBottomBarSelectionService>(
        builder: (context, bottomBarSelectionService, child) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.trip_origin,
                  color: bottomBarSelectionService.tabSelection == 'main'
                      ? Utils.mainDark
                      : Utils.mainColor,
                ),
                onPressed: () {
                  bottomBarSelectionService.setTabSelection('main');
                },
              ),
              // Update icon favorites dengan badge
              Consumer<DonutFavoritesService>(
                builder: (context, favoritesService, child) {
                  int favoriteCount = favoritesService.favoriteDonuts.length;

                  return Stack(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.favorite,
                          color:
                              bottomBarSelectionService.tabSelection ==
                                  'favorites'
                              ? Utils.mainDark
                              : Utils.mainColor,
                        ),
                        onPressed: () {
                          bottomBarSelectionService.setTabSelection(
                            'favorites',
                          );
                        },
                      ),
                      if (favoriteCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            constraints: BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$favoriteCount',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              Consumer<DonutShoppingCartService>(
                builder: (context, cartService, child) {
                  int cartItems = cartService.cartDonuts.length;

                  return GestureDetector(
                    onTap: () {
                      bottomBarSelectionService.setTabSelection('shoppingcart');
                    },
                    child: Container(
                      constraints: BoxConstraints(minHeight: 70),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cartItems > 0
                            ? (bottomBarSelectionService.tabSelection! ==
                                      'shoppingcart'
                                  ? Utils.mainDark
                                  : Utils.mainColor)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          cartItems > 0
                              ? Text(
                                  '$cartItems',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                )
                              : SizedBox(height: 17),
                          SizedBox(height: 10),
                          Icon(
                            Icons.shopping_cart,
                            color: cartItems > 0
                                ? Colors.white
                                : (bottomBarSelectionService.tabSelection! ==
                                          'shoppingcart'
                                      ? Utils.mainDark
                                      : Utils.mainColor),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class DonutFilterBar extends StatelessWidget {
  const DonutFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Consumer<DonutService>(
        builder: (context, donutService, child) {
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(donutService.filterBarItems.length, (
                  index,
                ) {
                  DonutFilterBarItem item = donutService.filterBarItems[index];

                  return GestureDetector(
                    onTap: () {
                      donutService.filteredDonutsByType(item.id!);
                    },
                    child: Text(
                      item.label!,
                      style: TextStyle(
                        color: donutService.selectedDonutType == item.id
                            ? Utils.mainColor
                            : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: 10),
              Stack(
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: alignmentBasedOnTap(
                      donutService.selectedDonutType,
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width / 3 - 20,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Utils.mainColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Alignment alignmentBasedOnTap(filterBarId) {
    switch (filterBarId) {
      case 'classic':
        return Alignment.centerLeft;
      case 'sprinkled':
        return Alignment.center;
      case 'stuffed':
        return Alignment.centerRight;
      default:
        return Alignment.centerLeft;
    }
  }
}

class DonutList extends StatelessWidget {
  final List<DonutModel>? donuts;

  const DonutList({super.key, this.donuts});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: donuts?.length ?? 0,
      itemBuilder: (context, index) {
        DonutModel currentDonut = donuts![index];
        return SizedBox(width: 170, child: DonutCard(donutInfo: currentDonut));
      },
    );
  }
}

class DonutCard extends StatelessWidget {
  final DonutModel? donutInfo;
  const DonutCard({super.key, this.donutInfo});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        var donutService = Provider.of<DonutService>(context, listen: false);
        donutService.onDonutSelected(donutInfo!);
      },
      child: SizedBox(
        height: 180, // Sesuaikan dengan SizedBox parent (180)
        child: ClipRect(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 0,
                left: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.all(12), // Kurangi padding dari 15 ke 12
                  alignment: Alignment.bottomLeft,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0.0, 4.0),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          '${donutInfo!.name}',
                          style: TextStyle(
                            color: Utils.mainDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14, // Kurangi font size dari 15 ke 14
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(height: 8), // Kurangi dari 10 ke 8
                      Container(
                        decoration: BoxDecoration(
                          color: Utils.mainColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.only(
                          left: 10,
                          right: 10,
                          top: 5,
                          bottom: 5,
                        ),
                        child: Text(
                          '\$${donutInfo!.price!.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: Hero(
                  tag: donutInfo!.name!,
                  child: Image.network(
                    donutInfo!.imgUrl!,
                    width: 140, // Kurangi width dari 150 ke 140
                    height: 100, // Kurangi height dari 120 ke 100
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 140,
                        height: 100,
                        color: Colors.grey[300],
                        child: Icon(Icons.error),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DonutBottomBarSelectionService extends ChangeNotifier {
  String? tabSelection = 'main';

  void setTabSelection(String selection) {
    Utils.mainListNav.currentState!.pushReplacementNamed('/$selection');
    tabSelection = selection;
    notifyListeners();
  }
}

class DonutService extends ChangeNotifier {
  List<DonutFilterBarItem> filterBarItems = [
    DonutFilterBarItem(id: 'classic', label: 'Classic'),
    DonutFilterBarItem(id: 'sprinkled', label: 'Sprinkled'),
    DonutFilterBarItem(id: 'stuffed', label: 'Stuffed'),
  ];

  String? selectedDonutType;
  List<DonutModel> filteredDonuts = [];

  late DonutModel selectedDonut;

  DonutModel getSelecteDonut() {
    return selectedDonut;
  }

  void onDonutSelected(DonutModel donut) {
    selectedDonut = donut;
    Utils.mainAppNav.currentState!.pushNamed('/details');
  }

  DonutService() {
    selectedDonutType = filterBarItems.first.id;
    filteredDonutsByType(selectedDonutType!);
  }

  void filteredDonutsByType(String type) {
    selectedDonutType = type;
    filteredDonuts = Utils.donuts
        .where((d) => d.type == selectedDonutType)
        .toList();

    notifyListeners();
  }
}

class DonutShoppingCartService extends ChangeNotifier {
  List<DonutModel> cartDonuts = [];

  void addToCart(DonutModel donut) {
    cartDonuts.add(donut);
    notifyListeners();
  }

  void removeFromCart(DonutModel donut) {
    cartDonuts.removeWhere((d) => d.name == donut.name);
    notifyListeners();
  }

  void clearCart() {
    cartDonuts.clear();
    notifyListeners();
  }

  double getTotal() {
    double cartTotal = 0.0;
    for (var element in cartDonuts) {
      cartTotal += element.price!;
    }

    return cartTotal;
  }

  bool isDonutInCart(DonutModel donut) {
    return cartDonuts.any((d) => d.name == donut.name);
  }
}

// Service baru untuk mengelola favorites
class DonutFavoritesService extends ChangeNotifier {
  List<DonutModel> favoriteDonuts = [];

  void addToFavorites(DonutModel donut) {
    if (!isDonutInFavorites(donut)) {
      favoriteDonuts.add(donut);
      notifyListeners();
    }
  }

  void removeFromFavorites(DonutModel donut) {
    favoriteDonuts.removeWhere((d) => d.name == donut.name);
    notifyListeners();
  }

  bool isDonutInFavorites(DonutModel donut) {
    return favoriteDonuts.any((d) => d.name == donut.name);
  }

  void toggleFavorite(DonutModel donut) {
    if (isDonutInFavorites(donut)) {
      removeFromFavorites(donut);
    } else {
      addToFavorites(donut);
    }
  }
}

class DonutShopDetails extends StatefulWidget {
  const DonutShopDetails({super.key});

  @override
  State<DonutShopDetails> createState() => _DonutShopDetailsState();
}

class _DonutShopDetailsState extends State<DonutShopDetails>
    with SingleTickerProviderStateMixin {
  DonutModel? selectedDonut;
  AnimationController? controller;
  Animation<double>? rotationAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: controller!, curve: Curves.linear));
  }

  @override
  void dispose() {
    controller!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DonutService donutService = Provider.of<DonutService>(
      context,
      listen: false,
    );
    selectedDonut = donutService.getSelecteDonut();

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Utils.mainDark),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: SizedBox(
          width: 120,
          child: Image.network(Utils.donutLogoRedText),
        ),
        actions: [DonutShoppingCartBadge()],
      ),
      body: SafeArea(
        // Tambah SafeArea
        child: Column(
          children: [
            SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.35, // Kurangi lagi dari 0.4 ke 0.35 untuk gambar lebih kecil
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    top:
                        0, // Hilangkan negative top untuk hindari overflow atas
                    left: 0,
                    right: 0,
                    child: Hero(
                      tag: selectedDonut!.name!,
                      child: RotationTransition(
                        turns: rotationAnimation!,
                        child: Image.network(
                          selectedDonut!.imgUrl!,
                          width:
                              MediaQuery.of(context).size.width *
                              0.6, // Kurangi dari 0.7 ke 0.6 untuk gambar lebih kecil
                          height:
                              150, // Tambah fixed height untuk kontrol ukuran
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: MediaQuery.of(context).size.width * 0.6,
                              height: 150,
                              color: Colors.grey[300],
                              child: Icon(Icons.error),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(
                  20,
                ), // Kurangi padding dari 30 ke 20
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            selectedDonut!.name!,
                            style: TextStyle(
                              color: Utils.mainDark,
                              fontSize: 24, // Kurangi dari 30 ke 24
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 20), // Kurangi dari 50 ke 20
                        // Update tombol favorite untuk berfungsi
                        Consumer<DonutFavoritesService>(
                          builder: (context, favoritesService, child) {
                            bool isFavorite = favoritesService
                                .isDonutInFavorites(selectedDonut!);

                            return IconButton(
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_outline,
                                color: isFavorite ? Colors.red : Utils.mainDark,
                              ),
                              onPressed: () {
                                favoritesService.toggleFavorite(selectedDonut!);

                                // Tampilkan snackbar untuk feedback
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isFavorite
                                          ? 'Removed from favorites!'
                                          : 'Added to favorites!',
                                    ),
                                    duration: Duration(seconds: 1),
                                    backgroundColor: isFavorite
                                        ? Colors.grey[600]
                                        : Utils.mainColor,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.only(
                        top: 10,
                        bottom: 10,
                        left: 20,
                        right: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Utils.mainDark,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '\$${selectedDonut!.price!.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    SizedBox(height: 15), // Kurangi dari 20 ke 15
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(selectedDonut!.description!),
                      ),
                    ),

                    Consumer<DonutShoppingCartService>(
                      builder: (context, cartService, child) {
                        if (!cartService.isDonutInCart(selectedDonut!)) {
                          return GestureDetector(
                            onTap: () {
                              cartService.addToCart(selectedDonut!);
                            },
                            child: Container(
                              margin: EdgeInsets.only(
                                top: 15,
                              ), // Kurangi dari 20 ke 15
                              alignment: Alignment.center,
                              padding: EdgeInsets.only(
                                left: 20,
                                right: 20,
                                top: 10,
                                bottom: 10,
                              ),
                              decoration: BoxDecoration(
                                // ignore: deprecated_member_use
                                color: Utils.mainDark.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_cart,
                                    color: Utils.mainDark,
                                  ),
                                  SizedBox(width: 20),
                                  Text(
                                    'Add To Cart',
                                    style: TextStyle(color: Utils.mainDark),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Padding(
                          padding: EdgeInsets.only(
                            top: 20,
                            bottom: 20,
                          ), // Kurangi dari 30 ke 20
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_rounded, color: Utils.mainDark),
                              SizedBox(width: 20),
                              Text(
                                'Added to Cart',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Utils.mainDark,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DonutShoppingCartBadge extends StatelessWidget {
  const DonutShoppingCartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DonutShoppingCartService>(
      builder: (context, cartService, child) {
        if (cartService.cartDonuts.isEmpty) {
          return SizedBox();
        }

        return Transform.scale(
          scale: 0.7,
          child: Container(
            margin: EdgeInsets.only(right: 10),
            padding: EdgeInsets.only(left: 20, right: 20),
            decoration: BoxDecoration(
              color: Utils.mainColor,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              children: [
                Text(
                  '${cartService.cartDonuts.length}',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.shopping_cart, size: 25, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}

class DonutShoppingCartPage extends StatefulWidget {
  const DonutShoppingCartPage({super.key});

  @override
  State<DonutShoppingCartPage> createState() => _DonutShoppingCartPageState();
}

class _DonutShoppingCartPageState extends State<DonutShoppingCartPage>
    with SingleTickerProviderStateMixin {
  AnimationController? titleAnimation;

  @override
  void initState() {
    super.initState();

    titleAnimation = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    titleAnimation!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // Tambah SafeArea
      child: Padding(
        padding: EdgeInsets.all(20), // Kurangi dari 40 ke 20
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: Tween(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: titleAnimation!,
                  curve: Curves.easeInOut,
                ),
              ),
              child: Image.network(
                Utils.donutTitleMyDonuts,
                width: 150,
              ), // Kurangi dari 170 ke 150
            ),
            SizedBox(height: 20), // Tambah spacing
            Expanded(
              child: Consumer<DonutShoppingCartService>(
                builder: (context, cartService, child) {
                  if (cartService.cartDonuts.isEmpty) {
                    return Center(
                      child: SizedBox(
                        width: 200,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart,
                              color: Colors.grey[300],
                              size: 50,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'You don\'t have any items on your cart yet!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return DonutShoppingList(
                    donutCart: cartService.cartDonuts,
                    cartService: cartService,
                  );
                },
              ),
            ),
            Consumer<DonutShoppingCartService>(
              builder: (context, cartService, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    cartService.cartDonuts.isEmpty
                        ? SizedBox()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(color: Utils.mainDark),
                              ),
                              Text(
                                '\$${cartService.getTotal().toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: Utils.mainDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                ), // Kurangi dari 30 ke 24
                              ),
                            ],
                          ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Material(
                        color: cartService.cartDonuts.isEmpty
                            ? Colors.grey[200]
                            // ignore: deprecated_member_use
                            : Utils.mainColor.withOpacity(0.2),
                        child: InkWell(
                          // ignore: deprecated_member_use
                          splashColor: Utils.mainDark.withOpacity(0.2),
                          // ignore: deprecated_member_use
                          highlightColor: Utils.mainDark.withOpacity(0.5),
                          onTap: cartService.cartDonuts.isEmpty
                              ? null
                              : () {
                                  cartService.clearCart();
                                },
                          child: Container(
                            padding: EdgeInsets.only(
                              top: 10,
                              bottom: 10,
                              left: 15,
                              right: 15, // Kurangi padding
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.delete_forever,
                                  color: cartService.cartDonuts.isEmpty
                                      ? Colors.grey
                                      : Utils.mainDark,
                                ),
                                SizedBox(width: 8), // Tambah spacing kecil
                                Text(
                                  'Clear Cart',
                                  style: TextStyle(
                                    color: cartService.cartDonuts.isEmpty
                                        ? Colors.grey
                                        : Utils.mainDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DonutShoppingListRow extends StatelessWidget {
  final DonutModel? donut;
  final Function? onDeleteRow;

  const DonutShoppingListRow({
    super.key,
    this.donut,
    required this.onDeleteRow,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10, right: 20),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              '${donut!.imgUrl}',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[300],
                  child: Icon(Icons.error),
                );
              },
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    '${donut!.name}',
                    style: TextStyle(
                      color: Utils.mainDark,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                SizedBox(height: 5),
                Container(
                  padding: EdgeInsets.only(
                    top: 5,
                    bottom: 5,
                    left: 10,
                    right: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      width: 2,
                      // ignore: deprecated_member_use
                      color: Utils.mainDark.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    '\${donut!.price!.toStringAsFixed(2)}',
                    style: TextStyle(
                      // ignore: deprecated_member_use
                      color: Utils.mainDark.withOpacity(0.4),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          IconButton(
            onPressed: () {
              onDeleteRow!();
            },
            icon: Icon(
              Icons.delete_forever,
              color: Utils.mainColor,
              size: 24,
            ), // Fixed size icon
          ),
        ],
      ),
    );
  }
}

class DonutShoppingList extends StatefulWidget {
  final List<DonutModel>? donutCart;
  final DonutShoppingCartService? cartService;
  const DonutShoppingList({super.key, this.donutCart, this.cartService});

  @override
  State<DonutShoppingList> createState() => _DonutShoppingListState();
}

class _DonutShoppingListState extends State<DonutShoppingList> {
  final GlobalKey<AnimatedListState> _key = GlobalKey();
  List<DonutModel> insertedItems = [];

  @override
  void initState() {
    super.initState();

    var future = Future(() {});
    for (var i = 0; i < widget.donutCart!.length; i++) {
      future = future.then((_) {
        return Future.delayed(const Duration(milliseconds: 125), () {
          insertedItems.add(widget.donutCart![i]);
          _key.currentState!.insertItem(
            insertedItems.length - 1,
          ); // Fix insert index
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _key,
      initialItemCount: insertedItems.length,
      itemBuilder: (context, index, animation) {
        DonutModel currentDonut =
            insertedItems[index]; // Gunakan insertedItems untuk konsistensi

        return SlideTransition(
          position:
              Tween(
                begin: const Offset(0.0, 0.2),
                end: const Offset(0.0, 0.0),
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
          child: FadeTransition(
            opacity: Tween(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            ),
            child: DonutShoppingListRow(
              donut: currentDonut,
              onDeleteRow: () {
                int removeIndex = insertedItems.indexOf(currentDonut);
                if (removeIndex != -1) {
                  insertedItems.removeAt(removeIndex);
                  widget.cartService!.removeFromCart(currentDonut);
                  _key.currentState!.removeItem(
                    removeIndex,
                    (context, animation) => SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0.0, 0.0),
                            end: const Offset(-0.5, 0.0),
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeInOut,
                            ),
                          ),
                      child: FadeTransition(
                        opacity: Tween<double>(begin: 1.0, end: 0.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          ),
                        ),
                        child: DonutShoppingListRow(
                          donut: currentDonut,
                          onDeleteRow: () {}, // Dummy
                        ),
                      ),
                    ),
                    duration: const Duration(milliseconds: 250),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }
}

class DonutFilterBarItem {
  String? id;
  String? label;

  DonutFilterBarItem({this.id, this.label});
}

class DonutPage {
  String? imgUrl;
  String? logoImgUrl;

  DonutPage({this.imgUrl, this.logoImgUrl});
}

class DonutModel {
  String? imgUrl;
  String? name;
  String? description;
  double? price;
  String? type;

  DonutModel({this.imgUrl, this.name, this.description, this.price, this.type});
}

class Utils {
  static GlobalKey<NavigatorState> mainListNav = GlobalKey();
  static GlobalKey<NavigatorState> mainAppNav = GlobalKey();

  static const Color mainColor = Color(0xFFFF0F7E);
  static const Color mainDark = Color(0xFF980346);
  static const String donutLogoWhiteNoText =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_shop_logowhite_notext.png';
  static const String donutLogoWhiteText =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_shop_text_reversed.png';
  static const String donutLogoRedText =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_shop_text.png';
  static const String donutTitleFavorites =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_favorites_title.png';
  static const String donutTitleMyDonuts =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_mydonuts_title.png';
  static const String donutPromo1 =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_promo1.png';
  static const String donutPromo2 =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_promo2.png';
  static const String donutPromo3 =
      'https://romanejaquez.github.io/flutter-codelab4/assets/donut_promo3.png';

  static List<DonutModel> donuts = [
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutclassic/donut_classic1.png',
      name: 'Strawberry Sprinkled Glazed',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'classic',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutclassic/donut_classic2.png',
      name: 'Chocolate Glazed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'classic',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutclassic/donut_classic3.png',
      name: 'Chocolate Dipped Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'classic',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutclassic/donut_classic4.png',
      name: 'Cinamon Glazed Glazed',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'classic',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutclassic/donut_classic5.png',
      name: 'Sugar Glazed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'classic',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutsprinkled/donut_sprinkled1.png',
      name: 'Halloween Chocolate Glazed',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'sprinkled',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutsprinkled/donut_sprinkled2.png',
      name: 'Party Sprinkled Cream',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'sprinkled',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutsprinkled/donut_sprinkled3.png',
      name: 'Chocolate Glazed Sprinkled',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'sprinkled',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutsprinkled/donut_sprinkled4.png',
      name: 'Strawbery Glazed Sprinkled',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'sprinkled',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutsprinkled/donut_sprinkled5.png',
      name: 'Reese\'s Sprinkled',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 3.99,
      type: 'sprinkled',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutstuffed/donut_stuffed1.png',
      name: 'Brownie Cream Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'stuffed',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutstuffed/donut_stuffed2.png',
      name: 'Jelly Stuffed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.99,
      type: 'stuffed',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutstuffed/donut_stuffed3.png',
      name: 'Caramel Stuffed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 2.59,
      type: 'stuffed',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutstuffed/donut_stuffed4.png',
      name: 'Maple Stuffed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.99,
      type: 'stuffed',
    ),
    DonutModel(
      imgUrl:
          'https://romanejaquez.github.io/flutter-codelab4/assets/donutstuffed/donut_stuffed5.png',
      name: 'Glazed Jelly Stuffed Doughnut',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce blandit, tellus condimentum cursus gravida, lorem augue venenatis elit, sit amet bibendum quam neque id sapien.',
      price: 1.59,
      type: 'stuffed',
    ),
  ];
}