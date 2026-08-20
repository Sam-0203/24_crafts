import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/model/artistmodel/org_detailed_post_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:casting/utils/safe_area_route.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:casting/widgets/artist_login_required_alert_box.dart';
import 'package:flutter/material.dart';

class OrgPostDetails extends StatefulWidget with SafeAreaPreference {
  final int artistId;

  const OrgPostDetails({Key? key, required this.artistId}) : super(key: key);

  @override
  bool get safeAreaTop => true;

  @override
  bool get safeAreaBottom => false;

  @override
  State<OrgPostDetails> createState() => _OrgPostDetailsState();
}

class _OrgPostDetailsState extends State<OrgPostDetails>
    with SingleTickerProviderStateMixin {
  late Future<OrgDetailedPostData?> futurePostDetails = Future(() => null);
  bool _isClicked = false;
  bool? _isConnected;

  final ScrollController _scrollController = ScrollController();

  /// 0.0 = AppBar fully transparent/hidden, 1.0 = fully visible
  double _appBarOpacity = 0.0;

  /// The pixel height of the hero image section.
  /// Computed once from MediaQuery after the first build.
  double? _imageHeight;

  /// The scroll distance (in px) over which the AppBar fades in/out.
  static const double _transitionZone = 60.0;

  @override
  void initState() {
    super.initState();
    fetchOrgDetails();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  // ── Scroll handler ─────────────────────────────────────────────────────────

  void _onScroll() {
    double offset = _scrollController.offset;

    double opacity = offset > 0 ? (offset / 100) : 0;
    opacity = opacity.clamp(0.0, 1.0);

    setState(() => _appBarOpacity = opacity);
  }

  // ── Data / actions ─────────────────────────────────────────────────────────

  void fetchOrgDetails() async {
    final artistToken = await StorageUtil.getToken('artist');
    setState(() {
      futurePostDetails = ApiServicesArtist()
          .orgDetailedPost('Token $artistToken', widget.artistId);
    });
  }

  Future<void> artistConnect(int id) async {
    final artistToken = await StorageUtil.getToken('artist');

    // ✅ CHECK TOKEN FIRST
    if (artistToken == null || artistToken.trim().isEmpty) {
      if (!mounted) return;

      await LoginRequiredAlertBox.show(context);

      return;
    }

    // ✅ API CALL
    try {
      setState(() {
        _isClicked = true;
        _isConnected = true;
      });

      await ApiServicesArtist().artistOrgConnect(
        context,
        'Token $artistToken',
        id,
      );

      if (!mounted) return;

      setState(() {
        _isClicked = false;
        _isConnected = true;
      });
    } catch (e) {
      debugPrint("Connect error: $e");

      if (mounted) {
        setState(() => _isClicked = false);
      }
    }
  }

  void _openWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      SafeAreaRoute(builder: (_) => WebViewScreen(url: url)),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // ── Animated AppBar ─────────────────────────────────────────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: FutureBuilder<OrgDetailedPostData?>(
          future: futurePostDetails,
          builder: (context, snapshot) {
            final organization = snapshot.data?.data.organization;

            return AnimatedBuilder(
                // Re-runs the builder every time the scroll controller notifies,
                // which ensures perfectly smooth, frame-accurate repaints.
                animation: _scrollController,
                builder: (context, _) {
                  return AppBar(
                    backgroundColor: Colors.white.withOpacity(_appBarOpacity),
                    toolbarHeight: 75,
                    titleSpacing: 0,
                    elevation: _appBarOpacity * 3,
                    surfaceTintColor: Colors.transparent,
                    automaticallyImplyLeading: false,

                    // Backdrop blur for that frosted glass effect
                    flexibleSpace: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 10 * _appBarOpacity,
                          sigmaY: 10 * _appBarOpacity,
                        ),
                        child: Container(
                          color: Colors.white.withOpacity(_appBarOpacity * 0.9),
                        ),
                      ),
                    ),

                    // Back button with dynamic background for better visibility on different images
                    leadingWidth: 50,
                    leading: GestureDetector(
                      onTap: () => Navigator.pop(context, true),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _appBarOpacity < 0.5
                                ? Colors.black12.withOpacity(0.4)
                                : null,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_back_ios_new,
                              size: _appBarOpacity < 0.5 ? 20 : 25,
                              color: _appBarOpacity < 0.5
                                  ? Colors.white
                                  : Colors.black),
                        ),
                      ),
                    ),
                    title: organization != null
                        ? AnimatedOpacity(
                            opacity: _appBarOpacity,
                            duration: Duration(milliseconds: 200),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.grey[300],
                                  backgroundImage: organization
                                          .profilePic.isNotEmpty
                                      ? NetworkImage(organization.profilePic)
                                      : null,
                                  child: organization.profilePic.isEmpty
                                      ? const Icon(Icons.person,
                                          color: Colors.grey)
                                      : null,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        organization?.fullname ?? '',
                                        style: TextStyle(
                                          color: Colors.black
                                              .withOpacity(_appBarOpacity),
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        organization?.location ?? '',
                                        style: TextStyle(
                                          color: Colors.black
                                              .withOpacity(_appBarOpacity),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                    organization.isVerified == true
                                        ? Icons.verified
                                        : null,
                                    color: organization.isVerified == true
                                        ? Colors.blue
                                        : null),
                                SizedBox(width: 25),
                              ],
                            ),
                          )
                        : SizedBox.shrink(),
                  );
                });
          },
        ),
      ),

      // ── Body ────────────────────────────────────────────────────────────
      body: FutureBuilder<OrgDetailedPostData?>(
        future: futurePostDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: AppLoadbar());
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No data available'));
          }

          final orgDetails = snapshot.data!;
          final organization = orgDetails.data.organization;
          final profilePic = organization.profilePic;

          return SingleChildScrollView(
            controller: _scrollController, // ← attach controller here
            child: Column(
              children: [
                Stack(
                  children: [
                    // Hero image — no back button here; it lives in the AppBar
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height / 2.5,
                      child: CachedNetworkImage(
                        imageUrl: profilePic.isNotEmpty ? profilePic : '',
                        fit: BoxFit.fill,
                        placeholder: (_, __) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.person,
                                size: 50, color: Colors.grey),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.person,
                                size: 50, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),

                    // White card that overlaps the bottom of the image
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).size.height / 3),
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                organization.fullname,
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                organization.location,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w400),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                organization.bio,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal),
                              ),
                              const SizedBox(height: 10),

                              // Languages
                              const Row(
                                children: [
                                  Icon(Icons.language,
                                      color: Colors.amberAccent),
                                  SizedBox(width: 6),
                                  Text('Languages',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 35,
                                child: organization.languages.isNotEmpty
                                    ? ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            organization.languages.length,
                                        itemBuilder: (_, index) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4),
                                          child: Chip(
                                            backgroundColor: Colors.black,
                                            label: Text(
                                              organization
                                                  .languages[index].name,
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      )
                                    : const Center(
                                        child: Text('No Languages available',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey)),
                                      ),
                              ),
                              const SizedBox(height: 20),

                              // Platforms
                              const Row(
                                children: [
                                  Icon(Icons.language,
                                      color: Colors.amberAccent),
                                  SizedBox(width: 6),
                                  Text('Platforms',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 35,
                                child: organization.platforms.isNotEmpty
                                    ? ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            organization.platforms.length,
                                        itemBuilder: (_, index) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4),
                                          child: Chip(
                                            backgroundColor: Colors.black,
                                            label: Text(
                                              organization
                                                  .platforms[index].name,
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      )
                                    : const Center(
                                        child: Text('No platforms available',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey)),
                                      ),
                              ),
                              const SizedBox(height: 20),

                              // References
                              _buildSectionTitle(
                                  'References', Icons.link_sharp),
                              const SizedBox(height: 10),
                              organization.references.isNotEmpty
                                  ? GestureDetector(
                                      onTap: () => _openWebView(context,
                                          organization.references.trim()),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          organization.references.trim(),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.blue,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const Text('No references available',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 20),

                              // Info card
                              Card(
                                color: const Color.fromRGBO(208, 170, 43, 1),
                                elevation: 10,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        orgDetails.data.characterTitle ??
                                            'No name available',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        orgDetails.data.lookingFor ??
                                            'No data available',
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                      const SizedBox(height: 15),
                                      _infoRow(
                                          Icons.calendar_today,
                                          'Last date:',
                                          orgDetails.data.lastDate),
                                      const SizedBox(height: 8),
                                      _infoRow(Icons.person, 'Gender:',
                                          orgDetails.data.gender),
                                      const SizedBox(height: 8),
                                      _infoRow(Icons.cake, 'Age range:',
                                          orgDetails.data.age),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Connect button
                              Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          orgDetails.data.isConnected
                                              ? Colors.green
                                              : Colors.black,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15, horizontal: 40),
                                    ),
                                    onPressed: ((_isConnected ?? false) ||
                                            _isClicked ||
                                            orgDetails.data.isConnected)
                                        ? null
                                        : () =>
                                            artistConnect(orgDetails.data.id),
                                    child: _isClicked
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation(
                                                      Colors.white),
                                            ),
                                          )
                                        : AnimatedSwitcher(
                                            duration: const Duration(
                                                milliseconds: 300),
                                            child: ((_isConnected ?? false) ||
                                                    orgDetails.data.isConnected)
                                                ? const Text('Connected',
                                                    key: ValueKey('Connected'))
                                                : const Text('Connect',
                                                    key: ValueKey('Connect')),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value ?? 'No data available',
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
