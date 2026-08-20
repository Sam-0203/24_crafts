import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/model/orgmodel/artist_list_Data.dart';
import 'package:casting/pages/screens/organization/artist_details_screen.dart';
import 'package:casting/pages/screens/organization/filter_screen.dart';
import 'package:casting/pages/screens/organization/my_drawer_org.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/organization_login_required_alert_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreenOrg extends StatefulWidget {
  const HomeScreenOrg({super.key});

  @override
  _HomeScreenOrgState createState() => _HomeScreenOrgState();
}

class _HomeScreenOrgState extends State<HomeScreenOrg> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<ArtistListData> futureArtistList;
  final FocusNode _focusNode = FocusNode();
  late Set<int> likedProfiles;
  String? orgName;
  bool _isRetrying = false;

  Map<String, List<String>> selectedFilters = {
    'Interest': [],
    'Gender': [],
    'Language': [],
  };

  @override
  void initState() {
    super.initState();
    OrgNavigationState.current = "home";
    futureArtistList = fetchArtistList();
    likedProfiles = <int>{};
    fetchOrgName();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> fetchOrgName() async {
    String? newOrgName = await StorageUtil.getOrgName();
    if (newOrgName != orgName) {
      setState(() {
        orgName = newOrgName;
      });
    }
  }

  void openFilterScreen() async {
    final orgToken = await StorageUtil.getToken('organization');

    // ❌ NO TOKEN
    if (orgToken == null || orgToken.isEmpty) {
      if (!mounted) return;

      await LoginRequiredAlertBox.show(context);

      return;
    }

    // ✅ TOKEN EXISTS
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilterScreen(selectedFilters: selectedFilters),
      ),
    );

    if (result != null) {
      setState(() {
        selectedFilters = result;
        futureArtistList = fetchArtistList(filters: selectedFilters);
      });
    }
  }

  Future<ArtistListData> fetchArtistList(
      {Map<String, List<String>>? filters}) async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      final apiServices = ApiServiceOrg();
      return await apiServices.artistList(context, 'Token $orgToken', filters);
    } catch (e) {
      print("Error fetching artist list: $e");
      throw e;
    }
  }

  Future<void> likeUnlikeAction(int artistId) async {
    try {
      final orgToken = await StorageUtil.getToken('organization');

      // ❌ NO TOKEN
      if (orgToken == null || orgToken.isEmpty) {
        if (!mounted) return;

        await LoginRequiredAlertBox.show(context);

        return;
      }

      // ✅ TOKEN EXISTS
      final apiServices = ApiServiceOrg();

      await apiServices.like_unlike_action(
        context,
        'Token $orgToken',
        artistId,
      );

      setState(() {
        likedProfiles.contains(artistId)
            ? likedProfiles.remove(artistId)
            : likedProfiles.add(artistId);
      });

      await fetchOrgName();
    } catch (e) {
      print("Error in like/unlike action: $e");
    }
  }

  Future<void> fetchLikedProfiles() async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      final apiServices = ApiServiceOrg();
      final likedList = await apiServices.likedList(context, 'Token $orgToken');
      setState(() {
        likedProfiles.clear();
        likedProfiles.addAll(likedList.data.map((item) => item.id));
      });
      await fetchOrgName();
    } catch (e) {
      print("Error fetching liked profiles: $e");
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    fetchLikedProfiles();
  }

  Future<void> _onRefresh() async {
    await fetchOrgName();
    setState(() {
      futureArtistList = fetchArtistList();
    });
  }

  Future<void> _reloadArtistList() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    try {
      await fetchOrgName();
      await fetchLikedProfiles();

      if (!mounted) return;
      setState(() {
        selectedFilters = {
          'Interest': [],
          'Gender': [],
          'Language': [],
        };
        futureArtistList = fetchArtistList();
      });
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_focusNode.hasFocus || FocusScope.of(context).hasFocus) {
          FocusScope.of(context).unfocus();
          return false;
        }

        final exit = await AppDialog.confirm(
          context: context,
          title: 'Exit App',
          message: 'Are you sure you want to exit?',
          cancelText: 'No',
          confirmText: 'Yes',
          confirmColor: Colors.black,
          cancelColor: Colors.black,
        );

        return exit == true; // true = exit app
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
        body: Stack(
          children: [
            buildBackgroundImage(),
            buildBodyContent(),
          ],
        ),
      ),
    );
  }

  Widget buildBackgroundImage() {
    return SvgPicture.asset(
      'assets/images/home_bg.svg',
      fit: BoxFit.cover,
      height: MediaQuery.of(context).size.height / 1.8,
      width: double.infinity,
    );
  }

  Widget buildBodyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildAppBar(),
        buildWelcomeText(),
        const SizedBox(height: 18),
        buildArtistGrid(),
      ],
    );
  }

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      leading: IconButton(
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        icon: const Icon(Icons.menu, color: Colors.white),
      ),
      actions: [
        IconButton(
          onPressed: openFilterScreen,
          icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
          padding: const EdgeInsets.only(right: 25),
        ),
      ],
    );
  }

  Padding buildWelcomeText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome',
            style: TextStyle(fontSize: 25, color: Colors.white),
          ),
          Text(
            orgName ?? '',
            style: const TextStyle(
                fontSize: 18, letterSpacing: 1, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Expanded buildArtistGrid() {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: FutureBuilder<ArtistListData>(
          future: futureArtistList,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: const AppLoadbar());
            } else if (snapshot.hasError) {
              return _buildEmptyState(
                title: 'Something went wrong',
                subtitle: 'Unable to load artists',
              );
            } else if (snapshot.hasData) {
              final listResponse = snapshot.data!.data;
              if (listResponse.isEmpty) {
                return _buildEmptyState(
                  title: 'No data available',
                  subtitle: "We couldn't find anything",
                );
              } else {
                return buildArtistGridView(listResponse);
              }
            } else {
              return _buildEmptyState(
                title: 'No data available',
                subtitle: "We couldn't find anything",
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState({required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _isRetrying ? null : () => _reloadArtistList(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: _isRetrying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh),
              label: Text(_isRetrying ? 'Reloading...' : 'Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  GridView buildArtistGridView(List<Data> listResponse) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 1,
        childAspectRatio: 0.75,
      ),
      itemCount: listResponse.length,
      itemBuilder: (context, index) {
        final artist = listResponse[index];
        bool isLiked = likedProfiles.contains(artist.id);
        return buildArtistCard(artist, isLiked);
      },
    );
  }

  Column buildArtistCard(Data artist, bool isLiked) {
    final interestsList = artist.intersts;
    String interestToShow =
        interestsList.isNotEmpty && interestsList[0].name.isNotEmpty
            ? interestsList[0].name
            : interestsList.length > 1 && interestsList[1].name.isNotEmpty
                ? interestsList[1].name
                : 'Role not mentioned';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildArtistImage(artist, isLiked),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 0, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                artist.fullname,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 1, // ✅ prevent overflow
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                interestToShow,
                style: const TextStyle(color: Colors.grey),
                maxLines: 1, // ✅ prevent overflow
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Stack buildArtistImage(Data artist, bool isLiked) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfileScreenArtist(artistId: artist.id),
            ),
          ),
          child: Card(
            elevation: 5,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl: artist.profilePic ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => buildShimmerGridItem(),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.person, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        buildLikeButton(artist, isLiked),
      ],
    );
  }

  Positioned buildLikeButton(Data artist, bool isLiked) {
    return Positioned(
      bottom: 8,
      left: 8,
      child: IconButton(
        onPressed: () => likeUnlikeAction(artist.id),
        icon: Icon(
          isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
          color:
              isLiked ? const Color.fromARGB(255, 53, 107, 55) : Colors.white,
        ),
        iconSize: 30,
      ),
    );
  }

  Widget buildShimmerGridItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(color: Colors.white),
    );
  }
}
