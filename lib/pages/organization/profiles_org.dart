import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/pages/organization/edit_atributes_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:share/share.dart';

class ProfilesOrg extends StatefulWidget {
  const ProfilesOrg({super.key});

  @override
  State<ProfilesOrg> createState() => _ProfilesOrgState();
}

class _ProfilesOrgState extends State<ProfilesOrg> {
  Future<GetOrgProfileData>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<GetOrgProfileData> _loadProfile() async {
    final token = await StorageUtil.getToken('organization');
    if (token == null) {
      throw Exception('Organization token not found');
    }
    return ApiServiceOrg().getOrgProfile('Token $token');
  }

  void _openWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebViewScreen(url: url)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: FutureBuilder<GetOrgProfileData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No profile data available'));
          }

          final profile = snapshot.data!.data;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Stack(
              children: [
                /// PROFILE IMAGE
                Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: profile.profilePic,
                      height: size.height / 2,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),

                    // subtle gradient hides crop
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.35),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // SafeArea(
                //   bottom: false,
                //   child: SizedBox(
                //     width: size.width,
                //     height: size.height / 2.5,
                //     child: CachedNetworkImage(
                //         imageUrl: profile.profilePic,
                //         fit: BoxFit.cover,
                //         placeholder: (_, __) => Container(
                //               color: Colors.grey.shade200,
                //               child: const Center(
                //                 child: Icon(Icons.person_outline,
                //                     size: 100, color: Colors.grey),
                //               ),
                //             ),
                //         errorWidget: (_, __, ___) => Container(
                //               color: Colors.grey.shade200,
                //               alignment: Alignment.center,
                //               child: const Icon(
                //                 Icons.person_outline,
                //                 size: 100,
                //                 color: Colors.grey,
                //               ),
                //             )),
                //   ),
                // ),

                /// BACK BUTTON
                Positioned(
                  top: 50,
                  left: 12,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => HomeScreenOrg()),
                        (_) => false,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.75), // glass effect
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),

                /// EDIT BUTTON
                Positioned(
                  top: 50,
                  right: 10,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const EditAtributesOrg()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.75),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),

                // CONTENT CARD
                Padding(
                  padding: EdgeInsets.only(top: size.height / 3),
                  child: Container(
                    width: size.width,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.fullname,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(profile.location,
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 10),
                        Text(profile.bio),
                        const SizedBox(height: 20),

                        /// EMAIL
                        _infoTile(Icons.email, profile.email),

                        const SizedBox(height: 15),

                        /// MOBILE
                        _infoTileSvg(
                            'assets/icons/contact.svg', profile.mobile),

                        const SizedBox(height: 20),

                        /// LANGUAGES
                        _sectionTitle(Icons.language, 'Languages'),
                        SizedBox(
                          height: 8.0,
                        ),
                        _chipList(profile.languages.map((e) => e.name).toList(),
                            'No languages available'),

                        const SizedBox(height: 20),

                        /// PLATFORMS
                        _sectionTitle(
                          Icons.star,
                          'Platforms',
                        ),
                        SizedBox(
                          height: 8.0,
                        ),
                        _chipList(profile.platforms.map((e) => e.name).toList(),
                            'No platforms available'),

                        const SizedBox(height: 20),

                        /// REFERENCES
                        Row(
                          children: [
                            SvgPicture.asset('assets/icons/references.svg'),
                            const SizedBox(width: 6),
                            const Text('References',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        profile.references.isNotEmpty
                            ? GestureDetector(
                                onTap: () =>
                                    _openWebView(context, profile.references),
                                child: Text(
                                  profile.references,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              )
                            : Center(
                                child: const Text('Add a link',
                                    style: TextStyle(color: Colors.grey)),
                              ),

                        const SizedBox(height: 30),

                        /// SHARE
                        Center(
                          child: GestureDetector(
                            onTap: () => Share.share('from studio'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 35, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.share_rounded,
                                      size: 28, color: Colors.black),
                                  SizedBox(height: 6),
                                  Text(
                                    'Share',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ----------- REUSABLE WIDGETS -------------

  Widget _infoTile(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _infoTileSvg(String asset, String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          SvgPicture.asset(asset),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _chipList(List<String> items, String emptyMessage) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return Wrap(
      spacing: 8, // horizontal gap
      runSpacing: 8, // vertical gap
      children: items.map((item) {
        return Chip(
          backgroundColor: Colors.black,
          label: Text(
            item,
            style: const TextStyle(color: Colors.white),
          ),
        );
      }).toList(),
    );
  }
}
