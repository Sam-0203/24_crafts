import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/screens/artistscreens/login_screen.dart';
import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/pages/screens/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/screens/artistscreens/notifications_artist.dart';
import 'package:casting/pages/screens/artistscreens/org_post_details.dart';
import 'package:casting/service/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/model/artistmodel/org_post_list_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/artist_login_required_alert_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget with SafeAreaPreference {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  @override
  bool get safeAreaBottom => true;

  @override
  bool get safeAreaTop => true;
}

class _HomeScreenState extends State<HomeScreen> {
  String? artistName;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Data> originalList = [];
  List<Data> filteredList = [];
  Set<int> connectedPostIds = <int>{};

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

  // ✅ Token null safe ga build cheyyadam
  Future<String?> _getTokenHeader() async {
    final artistToken = await StorageUtil.getToken('artist');
    if (artistToken == null ||
        artistToken.trim().isEmpty ||
        artistToken == 'null') {
      return null;
    }
    return 'Token $artistToken';
  }

  Future<void> fetchList() async {
    if (mounted) setState(() => isLoading = true);

    try {
      final tokenHeader = await _getTokenHeader(); // ✅ null safe token
      debugPrint("fetchList token: $tokenHeader");

      final apiService = ApiServicesArtist();
      final data = await apiService.orgPostList(context, tokenHeader);

      if (!mounted) return;

      setState(() {
        originalList = List<Data>.from(data.data);
        filteredList = List<Data>.from(data.data);

        connectedPostIds =
            data.data.where((e) => e.isConnected).map((e) => e.id).toSet();

        _showNoDataMessage = filteredList.isEmpty;
      });
    } catch (e) {
      debugPrint("Error fetching list: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<bool> artistConnect(int id) async {
    try {
      final tokenHeader = await _getTokenHeader();

      // ✅ Token lekunte login alert show cheyyi
      if (tokenHeader == null) {
        if (!mounted) return false;
        await LoginRequiredAlertBox.show(context);
        return false;
      }

      final apiService = ApiServicesArtist();
      await apiService.artistOrgConnect(context, tokenHeader, id);

      if (!mounted) return false;

      setState(() {
        connectedPostIds.add(id);
      });

      return true;
    } catch (e) {
      debugPrint("Connect error: $e");
      return false;
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      final trimmedQuery = query.trim().toLowerCase();

      List<Data> results;

      if (trimmedQuery.isEmpty) {
        results = List<Data>.from(originalList);
      } else {
        results = originalList.where((e) {
          return e.organization.fullname.toLowerCase().contains(trimmedQuery);
        }).toList();
      }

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
      filteredList = List.from(originalList);
      _showNoDataMessage = originalList.isEmpty;
    });
  }

  Future<void> _onRefresh() async {
    isSearching = false;
    searchController.clear();
    await fetchList();
  }

  Future<void> _retryLoadData() async {
    _debounce?.cancel();
    _focusNode.unfocus();
    searchController.clear();

    if (mounted) {
      setState(() {
        isSearching = false;
        _showNoDataMessage = false;
      });
    }

    await fetchList();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final statusBar = MediaQuery.of(context).padding.top;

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
        return exit == true;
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
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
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
                                    setState(() => isSearching = true);
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.notifications,
                                    color: Colors.white),
                                onPressed: () async {
                                  final tokenHeader = await _getTokenHeader();

                                  if (tokenHeader == null) {
                                    if (!mounted) return;
                                    await LoginRequiredAlertBox.show(context);
                                    return;
                                  }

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
                          ),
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
                            ? const Center(child: AppLoadbar())
                            : _showNoDataMessage
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.search_off,
                                            size: 65, color: Colors.black38),
                                        const SizedBox(height: 12),
                                        const Text(
                                          "No Results",
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          "We couldn't find anything",
                                          style:
                                              TextStyle(color: Colors.black54),
                                        ),
                                        const SizedBox(height: 25),
                                        GestureDetector(
                                          onTap: () async {
                                            await _retryLoadData();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 30, vertical: 12),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [
                                                  Colors.black,
                                                  Colors.grey
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.refresh,
                                                    color: Colors.white),
                                                SizedBox(width: 8),
                                                Text(
                                                  "Try Again",
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    itemCount: filteredList.length,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    itemBuilder: (_, index) {
                                      final orgPost = filteredList[index];
                                      return _OrgPostCard(
                                        key: ValueKey(orgPost.id),
                                        orgPost: orgPost,
                                        isConnected: connectedPostIds
                                                .contains(orgPost.id) ||
                                            orgPost.isConnected,
                                        onConnect: artistConnect,
                                        onRefresh: fetchList,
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

class _OrgPostCard extends StatefulWidget {
  final Data orgPost;
  final bool isConnected;
  final Future<bool> Function(int) onConnect;
  final VoidCallback onRefresh;

  const _OrgPostCard({
    Key? key,
    required this.orgPost,
    required this.isConnected,
    required this.onConnect,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<_OrgPostCard> createState() => _OrgPostCardState();
}

class _OrgPostCardState extends State<_OrgPostCard> {
  bool isConnecting = false;

  Future<void> _handleConnect() async {
    if (isConnecting || widget.isConnected) return;

    setState(() => isConnecting = true);

    try {
      await widget.onConnect(widget.orgPost.id);
    } catch (e) {
      debugPrint("Card connect error: $e");
    } finally {
      if (mounted) setState(() => isConnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orgPost = widget.orgPost;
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
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrgPostDetails(artistId: orgPost.id),
            ),
          ).then((value) {
            if (value == true) {
              widget.onRefresh();
            }
          });
        },
        child: Stack(
          children: [
            /// BACKGROUND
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

            /// ORG NAME + PROFILE PIC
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
                        child:
                            Icon(Icons.person, color: Colors.white, size: 16),
                      ),
                      errorWidget: (_, __, ___) => const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.grey,
                        child:
                            Icon(Icons.person, color: Colors.white, size: 16),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        organizationName.length > 17
                            ? '${organizationName.substring(0, 17)}...'
                            : organizationName,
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
                  minimumSize: const Size(100, 30),
                  backgroundColor: widget.isConnected
                      ? Colors.green
                      : isConnecting
                          ? Colors.grey.shade400
                          : const Color.fromRGBO(208, 170, 43, 1),
                ),
                onPressed: (widget.isConnected || isConnecting)
                    ? null
                    : _handleConnect,
                child: isConnecting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.isConnected ? 'Connected' : 'Connect',
                        style:
                            const TextStyle(fontSize: 11, color: Colors.white),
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
