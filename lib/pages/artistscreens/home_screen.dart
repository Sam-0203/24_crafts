import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/artistscreens/notifications_artist.dart';
import 'package:casting/pages/artistscreens/org_post_details.dart';
import 'package:casting/pages/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/pages/model/artistmodel/org_post_list_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<OrgPostListData>? futureOrgListData;
  String? artistName;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Data> originalList = [];
  List<Data> filteredList = [];

  Timer? _debounce;
  bool isSearching = false;
  bool _showNoDataMessage = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchList();
    fetchOrgName();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> fetchOrgName() async {
    artistName = await StorageUtil.getArtistName();
    if (mounted) setState(() {});
  }

  Future<void> fetchList() async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();

    setState(() => isLoading = true);

    try {
      final data = await apiService.orgPostList(context, 'Token $artistToken');

      if (!mounted) return;

      originalList = data.data;
      filteredList = originalList;
      _showNoDataMessage = originalList.isEmpty;
    } catch (e) {
      debugPrint("Error fetching data: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> artistConnect(int id) async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    await apiService.artistOrgConnect(context, 'Token $artistToken', id);
    await fetchList();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted || !isSearching) return;

      final results = query.isEmpty
          ? originalList
          : originalList
              .where((e) => e.organization.fullname
                  .toLowerCase()
                  .contains(query.toLowerCase()))
              .toList();

      setState(() {
        filteredList = results;
        _showNoDataMessage = results.isEmpty;
      });
    });
  }

  void _clearSearchAndRestoreList() {
    _debounce?.cancel();
    _focusNode.unfocus();
    searchController.clear();
    setState(() {
      isSearching = false;
      filteredList = originalList;
      _showNoDataMessage = originalList.isEmpty;
    });
  }

  Future<void> _onRefresh() async => fetchList();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final statusBar = MediaQuery.of(context).padding.top;

    return WillPopScope(
      onWillPop: () async {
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
      child: ConnectivityBaseWidget(
        child: GestureDetector(
          onTap: () => _focusNode.unfocus(),
          child: Scaffold(
            key: _scaffoldKey,
            extendBodyBehindAppBar: true,
            drawer: const MyDrawerArtist(),
            body: Stack(
              children: [
                SvgPicture.asset(
                  'assets/images/home_bg.svg',
                  fit: BoxFit.cover,
                  height: size.height / 1.8,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// HEADER
                    Padding(
                      padding: EdgeInsets.only(
                        top: statusBar + 10,
                        left: 5,
                        right: 5,
                        bottom: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                          ),
                          Row(
                            children: [
                              if (isSearching)
                                Container(
                                  width: size.width * 0.55,
                                  height: 42,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(
                                        0.15), // 🔹 background color
                                    borderRadius: BorderRadius.circular(
                                        20), // 🔹 rounded look
                                  ),
                                  child: Center(
                                    child: TextField(
                                      controller: searchController,
                                      focusNode: _focusNode,
                                      autofocus: true,
                                      onChanged: _onSearchChanged,
                                      style:
                                          const TextStyle(color: Colors.white),
                                      decoration: const InputDecoration(
                                        hintText: "Search for studios",
                                        hintStyle:
                                            TextStyle(color: Colors.white70),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ),
                              IconButton(
                                icon: Icon(
                                  isSearching ? Icons.close : Icons.search,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  if (isSearching) {
                                    _clearSearchAndRestoreList();
                                  } else {
                                    setState(() {
                                      isSearching = true;
                                    });
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.notifications,
                                    color: Colors.white),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const NotificationsArtist(
                                        fromHome: true,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    /// WELCOME
                    const Padding(
                      padding: EdgeInsets.only(left: 16, top: 16),
                      child: Text(
                        'Welcome',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        artistName ?? '',
                        style:
                            const TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),

                    /// LIST
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: isLoading
                            ? const Center(child: const AppLoadbar())
                            : _showNoDataMessage
                                ? const Center(
                                    child: Text("No Data Found",
                                        style: TextStyle(fontSize: 18)),
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    itemCount: filteredList.length,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    itemBuilder: (_, index) {
                                      final orgPost = filteredList[index];

                                      return _OrgPostCard(
                                        orgPost: orgPost,
                                        onConnect: artistConnect,
                                      );
                                    },
                                  ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrgPostCard extends StatelessWidget {
  final Data orgPost;
  final Function(int) onConnect;

  const _OrgPostCard({
    Key? key,
    required this.orgPost,
    required this.onConnect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final orgProfilePic = orgPost.organization.profilePic;
    final organizationName = orgPost.organization.fullname ?? 'Unknown';
    final characterTitle = orgPost.characterTitle ?? 'No Title';
    final lastDate = orgPost.lastDate ?? 'No Date';
    final age = orgPost.age ?? 'No Age';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrgPostDetails(artistId: orgPost.id),
            ),
          );
        },
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Container(
                  width: size.width,
                  height: size.height * 0.30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: SvgPicture.asset(
                    'assets/images/bg_post.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            Positioned(
              top: size.height * 0.050,
              left: size.width * 0.45,
              child: SizedBox(
                width: size.width * 0.7,
                child: Row(
                  children: [
                    CachedNetworkImage(
                      imageUrl: orgProfilePic.isNotEmpty ? orgProfilePic : '',
                      imageBuilder: (_, imageProvider) => CircleAvatar(
                        radius: 14,
                        backgroundImage: imageProvider,
                      ),
                      placeholder: (_, __) => const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.grey,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      errorWidget: (_, __, ___) => const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.grey,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        (organizationName.isNotEmpty
                                        ? organizationName
                                        : 'No Name')
                                    .length >
                                17
                            ? '${(organizationName.isNotEmpty ? organizationName : 'No Name').substring(0, 17)}...'
                            : (organizationName.isNotEmpty
                                ? organizationName
                                : 'No Name'),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// DETAILS
            Positioned(
              top: size.height * 0.11,
              left: size.width * 0.4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row(Icons.message, characterTitle),
                  _row(Icons.date_range_outlined, lastDate),
                  _row(Icons.person, age),
                ],
              ),
            ),

            /// GENDER
            Positioned(
              top: size.height * 0.14,
              right: size.width * 0.08,
              child: Row(
                children: [
                  if (orgPost.gender.contains('Male'))
                    _genderIcon('assets/icons/male.svg'),
                  if (orgPost.gender.contains('Female'))
                    _genderIcon('assets/icons/female.svg'),
                  if (orgPost.gender.contains('Other'))
                    _genderIcon('assets/icons/other.svg'),
                ],
              ),
            ),

            /// CONNECT BUTTON
            Positioned(
              bottom: size.height * 0.045,
              right: size.width * 0.1,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(10, 30),
                  backgroundColor: orgPost.isConnected
                      ? Colors.green
                      : const Color.fromRGBO(208, 170, 43, 1),
                ),
                onPressed:
                    orgPost.isConnected ? null : () => onConnect(orgPost.id),
                child: Text(
                  orgPost.isConnected ? 'Connected' : 'Connect',
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _genderIcon(String asset) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: CircleAvatar(
        radius: 14,
        backgroundColor: Colors.transparent,
        child: SvgPicture.asset(asset),
      ),
    );
  }
}
